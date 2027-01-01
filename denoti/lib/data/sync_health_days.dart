part of 'journal_store.dart';

// Manual area entries and their historical units never absorb an import.
// Each area owns a separate version, even when both are read in one query.
const _healthSchema = '''
  CREATE TABLE IF NOT EXISTS health_days(
    profile TEXT NOT NULL, day TEXT NOT NULL,
    area TEXT NOT NULL CHECK(area IN ('sleep','sport')),
    summary TEXT NOT NULL,
    PRIMARY KEY(profile,day,area)
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS health_import_settings(
    profile TEXT PRIMARY KEY, sleep INTEGER NOT NULL, workouts INTEGER NOT NULL
  ) WITHOUT ROWID;
''';

HealthDaySummary _healthValue(String area, String raw) {
  if (raw.length > 4096) throw _badSnapshot;
  try {
    final item = HealthDaySummary.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    if (item.isEmpty ||
        (area == 'sleep'
            ? item.workouts.isNotEmpty
            : item.sleep != Duration.zero) ||
        jsonEncode(item.toJson()) != raw) {
      throw _badSnapshot;
    }
    return item;
  } on Object {
    throw _badSnapshot;
  }
}

extension HealthDayStore on JournalStore {
  bool get _hasHealthSchema => _db
      .select(
        "SELECT 1 FROM sqlite_schema WHERE type='table' AND name='health_days'",
      )
      .isNotEmpty;

  ({String profile, bool sleep, bool workouts})? healthImportSettings() {
    if (!_hasHealthSchema) return null;
    final row = _db.select('SELECT * FROM health_import_settings').firstOrNull;
    return row == null
        ? null
        : (
            profile: row['profile'] as String,
            sleep: row['sleep'] == 1,
            workouts: row['workouts'] == 1,
          );
  }

  // The device only follows one profile. Switching accounts never grants
  // permission to read this phone's history for a different journal.
  void setHealthImportSettings(
    String profile, {
    required bool sleep,
    required bool workouts,
  }) {
    _transaction(() {
      _db.execute(_healthSchema);
      _db.execute('DELETE FROM health_import_settings');
      _db.execute('INSERT INTO health_import_settings VALUES(?,?,?)', [
        profile,
        sleep ? 1 : 0,
        workouts ? 1 : 0,
      ]);
    });
  }

  Map<DateTime, HealthDaySummary> healthDays(
    String profile,
    DateTime first,
    DateTime last,
  ) {
    if (!_hasHealthSchema) return const {};
    final result = <DateTime, HealthDaySummary>{};
    for (final row in _db.select(
      'SELECT day,area,summary FROM health_days WHERE profile=? AND day BETWEEN ? AND ?',
      [profile, JournalStore._key(first), JournalStore._key(last)],
    )) {
      final day = _linkedDate(row['day'] as String);
      final value = _healthValue(
        row['area'] as String,
        row['summary'] as String,
      );
      final previous = result[day];
      result[day] = previous == null
          ? value
          : HealthDaySummary(
              night: previous.night + value.night,
              nap: previous.nap + value.nap,
              workouts: value.workouts.isEmpty
                  ? previous.workouts
                  : value.workouts,
            );
    }
    return result;
  }

  // Replace only the requested areas inside this inclusive local calendar
  // window. Replaying an identical snapshot must not wake the sync channel.
  void updateHealthDays(
    String profile,
    DateTime first,
    DateTime last,
    Map<DateTime, HealthDaySummary> days, {
    required bool sleep,
    required bool workouts,
  }) {
    if (!sleep && !workouts) return;
    final from = JournalStore._key(first), to = JournalStore._key(last);
    if (from.compareTo(to) > 0) throw ArgumentError('Invalid health range');
    final next = <(String, String), String>{};
    for (final entry in days.entries) {
      final day = JournalStore._key(entry.key);
      if (day.compareTo(from) < 0 || day.compareTo(to) > 0) continue;
      final item = entry.value;
      if (sleep && item.sleep > Duration.zero) {
        next[(day, 'sleep')] = jsonEncode(
          HealthDaySummary(night: item.night, nap: item.nap).toJson(),
        );
      }
      if (workouts && item.workouts.isNotEmpty) {
        next[(day, 'sport')] = jsonEncode(
          HealthDaySummary(workouts: item.workouts).toJson(),
        );
      }
    }

    var changed = false;
    _transaction(() {
      _db.execute(_healthSchema);
      for (final row in _db.select(
        'SELECT day,area,summary FROM health_days WHERE profile=? AND day BETWEEN ? AND ?',
        [profile, from, to],
      )) {
        final day = row['day'] as String, area = row['area'] as String;
        if (area == 'sleep' ? !sleep : !workouts) continue;
        final key = (day, area);
        if (next[key] == row['summary']) {
          next.remove(key);
        } else if (!next.containsKey(key)) {
          _writeHealthDay(profile, day, area, null);
          changed = true;
        }
      }
      for (final entry in next.entries) {
        final (day, area) = entry.key;
        _linkedDate(day);
        _healthValue(area, entry.value);
        _writeHealthDay(profile, day, area, entry.value);
        changed = true;
      }
    });
    if (changed) _healthRevision.value++;
  }

  void _writeHealthDay(String profile, String day, String area, String? raw) {
    if (raw == null) {
      _db.execute(
        'DELETE FROM health_days WHERE profile=? AND day=? AND area=?',
        [profile, day, area],
      );
    } else {
      _db.execute(
        '''
        INSERT INTO health_days(profile,day,area,summary) VALUES(?,?,?,?)
        ON CONFLICT(profile,day,area) DO UPDATE SET summary=excluded.summary
        WHERE summary<>excluded.summary
      ''',
        [profile, day, area, raw],
      );
    }
  }
}

extension _HealthExchange on _ExchangeData {
  Map<String, JournalFields> readHealthDays() => {
    for (final row in db.select(
      'SELECT day,area,summary FROM health_days WHERE profile=?',
      [owner._healthProfile],
    ))
      '${row["area"]}:${row["day"]}': {
        'day': row['day'] as String,
        'area': row['area'] as String,
        'summary': row['summary'] as String,
      },
  };

  String healthKey(JournalFields values) =>
      '${values["area"]}:${values["day"]}';

  void validateHealthDay(JournalRecord record) {
    if (record.conflicting('area') || record.conflicting('day')) {
      throw _badSnapshot;
    }
    final values = record.values();
    _linkedDate(values['day']!);
    final area = values['area']!;
    if (area != 'sleep' && area != 'sport' ||
        record.id !=
            journalId(owner.profileId, record.kind, healthKey(values))) {
      throw _badSnapshot;
    }
    final deletions = record.heads['deleted']!;
    final summaries = record.heads['summary']!;
    if (summaries.length != deletions.length) throw _badSnapshot;
    for (final (index, summary) in summaries.indexed) {
      final deletion = deletions[index];
      if (summary.id != deletion.id ||
          summary.device != deletion.device ||
          (summary.value == null) != (deletion.value == '1')) {
        throw _badSnapshot;
      }
      if (summary.value != null) _healthValue(area, summary.value!);
    }
  }

  String applyHealthDay(JournalFields values, bool removed) {
    store._writeHealthDay(
      owner._healthProfile,
      values['day']!,
      values['area']!,
      removed ? null : values['summary']!,
    );
    return healthKey(values);
  }
}
