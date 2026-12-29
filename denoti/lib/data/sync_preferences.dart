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
  fields;

  static const defaults = [tasks, timer, goals, mood];

  static List<StatsMetric>? parse(String? raw) {
    if (raw == null || raw.isEmpty || raw.length > 160) return null;
    final result = <StatsMetric>{};
    for (final key in raw.split(',')) {
      final metric = values.where((m) => m.name == key).firstOrNull;
      if (metric == null || !result.add(metric)) return null;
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
  List<StatsMetric> get statsMetrics =>
      StatsMetric.parse(_statsLayout) ?? StatsMetric.defaults;

  void _writeStatsLayout(String raw) => _db.execute(
    'INSERT OR REPLACE INTO stats_layout(id,metrics) VALUES(1,?)',
    [raw],
  );

  void setStatsMetrics(List<StatsMetric> metrics) {
    final raw = metrics.map((m) => m.name).join(',');
    if (StatsMetric.parse(raw) == null) throw ArgumentError.value(metrics);
    if (_statsLayout == raw) return;
    _transaction(() {
      _db.execute(_statsLayoutSchema);
      _writeStatsLayout(raw);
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
