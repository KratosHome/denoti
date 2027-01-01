part of 'journal_store.dart';

// Keep the v16 appearance row intact, including on journals from older builds.
const _appearanceSchema = '''
  CREATE TABLE IF NOT EXISTS appearance(
    id INTEGER PRIMARY KEY CHECK (id=1), theme TEXT NOT NULL
  );
  CREATE TABLE IF NOT EXISTS local_appearance(
    id INTEGER PRIMARY KEY CHECK (id=1), theme TEXT NOT NULL
  );
''';

const _holidayAppearanceSchema = '''
  CREATE TABLE IF NOT EXISTS holiday_appearance(
    local INTEGER PRIMARY KEY CHECK(local IN (0,1)),
    enabled INTEGER CHECK(enabled IN (0,1)),
    region TEXT
  )
''';

const _statsLayoutSchema = '''
  CREATE TABLE IF NOT EXISTS stats_layout(
    id INTEGER PRIMARY KEY CHECK(id=1), metrics TEXT NOT NULL
  )
''';

enum StatsMetric {
  tasks,
  timer,
  goals,
  mood,
  focus,
  meetings,
  sleep,
  activity,
  distance,
  walks,
  entries,
  notes,
  fields,
  counter;

  static const defaults = [tasks, timer, goals, mood];

  // The shared layout must remain readable on devices without a counter card.
  static List<StatsMetric>? parse(String? raw) {
    if (raw == null || raw.isEmpty || raw.length > 160) return null;
    final result = <StatsMetric>{};
    for (final key in raw.split(',')) {
      final metric = values.where((m) => m.name == key).firstOrNull;
      if (metric == null || metric == counter || !result.add(metric)) {
        return null;
      }
    }
    return List.unmodifiable(result);
  }
}

// Only a deliberate card choice is shared. Time ranges, private views, AI
// prompts and report drafts never enter the preferences projection.
extension StatsLayout on JournalStore {
  String? get _statsLayout => _hasTable('stats_layout')
      ? (_db
                .select('SELECT metrics FROM stats_layout WHERE id=1')
                .firstOrNull?['metrics']
            as String?)
      : null;

  // Only the position is local. Counter values travel via the counter category.
  // A negative position represents a dashboard with just this one card.
  int? get _counterPosition => _hasTable('stats_counter_card')
      ? (_db
                .select('SELECT position FROM stats_counter_card WHERE id=1')
                .firstOrNull?['position']
            as int?)
      : null;

  List<StatsMetric> get statsMetrics {
    final shared = StatsMetric.parse(_statsLayout) ?? StatsMetric.defaults;
    final position = _counterPosition;
    if (position == null || !trackerSettings.counter) return shared;
    if (position < 0) return const [StatsMetric.counter];
    final cards = [...shared]
      ..insert(position.clamp(0, shared.length), StatsMetric.counter);
    return List.unmodifiable(cards);
  }

  void _writeStatsLayout(String raw) => _db.execute(
    'INSERT OR REPLACE INTO stats_layout(id,metrics) VALUES(1,?)',
    [raw],
  );

  void setStatsMetrics(List<StatsMetric> metrics) {
    if (metrics.isEmpty || metrics.toSet().length != metrics.length) {
      throw ArgumentError.value(metrics);
    }
    final index = metrics.indexOf(StatsMetric.counter);
    final position = index < 0
        ? null
        : metrics.length == 1
        ? -1
        : index;
    final shared = metrics.where((m) => m != StatsMetric.counter);
    final raw = shared.map((m) => m.name).join(',');
    final previous = _statsLayout;
    final previousPosition = _counterPosition;
    final writeShared =
        raw.isNotEmpty &&
        raw != previous &&
        !(previous == null &&
            position != previousPosition &&
            raw == StatsMetric.defaults.map((m) => m.name).join(','));
    if (!writeShared && position == previousPosition) return;
    _transaction(() {
      if (writeShared) {
        _db.execute(_statsLayoutSchema);
        _writeStatsLayout(raw);
      }
      if (position == previousPosition) return;
      if (position == null) {
        _db.execute('DELETE FROM stats_counter_card');
      } else {
        _db.execute(
          'CREATE TABLE IF NOT EXISTS stats_counter_card(id INTEGER PRIMARY KEY CHECK(id=1), position INTEGER NOT NULL)',
        );
        _db.execute('INSERT OR REPLACE INTO stats_counter_card VALUES(1,?)', [
          position,
        ]);
      }
    });
    _preferencesRevision.value++;
  }
}

extension _SyncPreferences on _ExchangeData {
  Map<String, JournalFields> readStatsPreferences() {
    final raw = store._statsLayout;
    return {
      if (StatsMetric.parse(raw) != null)
        'metrics': {'key': 'metrics', 'value': raw},
    };
  }

  Map<String, JournalFields> readPreferences(Map<String, Row> previous) {
    final theme = canonicalThemeKey(store._theme(local: false));
    final language = store.language;
    // A fresh device has no vote. An explicit change back to System after a
    // language was shared is a real revision, even though both read as null.
    return {
      if (theme != null)
        'theme': {'key': 'theme', 'value': theme}
      else if (previous['theme'] case final row?)
        'theme': _projection(row),
      if (languageNames.containsKey(language) ||
          language == null && previous.containsKey('language'))
        'language': {'key': 'language', 'value': language}
      else if (previous['language'] case final row?)
        'language': _projection(row),
    };
  }

  Map<String, JournalFields> readHolidayPreferences() {
    final settings = store._holidayPreferences(local: false);
    return {
      if (settings.enabled case final enabled?)
        'holidayEnabled': {
          'key': 'holidayEnabled',
          'value': enabled ? '1' : '0',
        },
      if (settings.hasRegion &&
          (settings.region == null ||
              sharedHolidayRegions.contains(settings.region)))
        'holidayRegion': {'key': 'holidayRegion', 'value': settings.region},
    };
  }

  void validatePreference(JournalRecord state) {
    final key = state.heads['key']!.first.value;
    bool valid(String? value) => switch ((state.kind, key)) {
      ('statsPreference', 'metrics') => StatsMetric.parse(value) != null,
      ('preference', 'theme') => sharedThemeKeys.contains(value),
      ('preference', 'language') =>
        value == null || languageNames.containsKey(value),
      ('holidayPreference', 'holidayEnabled') => value == '0' || value == '1',
      ('holidayPreference', 'holidayRegion') =>
        value == null || sharedHolidayRegions.contains(value),
      _ => false,
    };
    if (key == null ||
        state.conflicting('key') ||
        state.heads['deleted']!.any((v) => v.value != '0') ||
        state.id != journalId(owner.profileId, state.kind, key) ||
        state.heads['value']!.any((v) => !valid(v.value))) {
      throw _badSnapshot;
    }
  }

  String applyPreference(JournalFields values) {
    final key = values['key']!;
    switch (key) {
      case 'metrics':
        store._writeStatsLayout(values['value']!);
      case 'theme':
        store._writeTheme(values['value']!, local: false);
      case 'language':
        store._writeLanguage(values['value']);
      case 'holidayEnabled':
        store._writeHolidayPreference(
          local: false,
          enabled: values['value'] == '1',
        );
      case 'holidayRegion':
        store._writeHolidayPreference(
          local: false,
          region: values['value'] ?? '',
        );
      default:
        throw _badSnapshot;
    }
    return key;
  }
}
