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
  CREATE TABLE IF NOT EXISTS health_workouts(
    profile TEXT NOT NULL, day TEXT NOT NULL, summary TEXT NOT NULL,
    PRIMARY KEY(profile,day)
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

HealthDaySummary _workoutValue(String raw) {
  if (raw.length > 32 * 1024) throw _badSnapshot;
  try {
    final item = HealthDaySummary.fromWorkoutJson(jsonDecode(raw));
    if (jsonEncode(item.workoutJson()) != raw) throw _badSnapshot;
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
    DateTime last, {
    bool includeWorkoutSessions = true,
  }) {
    final tables = _db
        .select(
          "SELECT name FROM sqlite_schema WHERE type='table' AND name IN ('health_days','health_workouts')",
        )
        .map((row) => row['name'])
        .toSet();
    if (!tables.contains('health_days')) return const {};
    final detailed =
        includeWorkoutSessions && tables.contains('health_workouts');
    final result = <DateTime, HealthDaySummary>{};
    for (final row in _db.select(
      '''
      SELECT h.day,h.area,h.summary,${detailed ? 'w.summary' : 'NULL'} AS sessions
      FROM health_days h
      ${detailed ? "LEFT JOIN health_workouts w ON h.area='sport' AND w.profile=h.profile AND w.day=h.day" : ''}
      WHERE h.profile=? AND h.day BETWEEN ? AND ?
      ''',
      [profile, JournalStore._key(first), JournalStore._key(last)],
    )) {
      final day = _linkedDate(row['day'] as String);
      var value = _healthValue(row['area'] as String, row['summary'] as String);
      // Either projection may arrive first. Never add sessions to the total
      // or display stale details alongside a newer daily summary.
      if (row['sessions'] case final String raw) {
        final sessions = _workoutValue(raw);
        if (value.sameWorkoutTotals(sessions)) value = sessions;
      }
      final previous = result[day] ?? const HealthDaySummary();
      result[day] = value.workouts.isEmpty
          ? previous.copyWith(night: value.night, nap: value.nap)
          : value.copyWith(night: previous.night, nap: previous.nap);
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
    final details = <String, String>{};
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
        if (item.workoutJson() case final sessions?) {
          details[day] = jsonEncode(sessions);
        }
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
      if (workouts) {
        for (final row in _db.select(
          'SELECT day,summary FROM health_workouts WHERE profile=? AND day BETWEEN ? AND ?',
          [profile, from, to],
        )) {
          final day = row['day'] as String;
          if (details[day] == row['summary']) {
            details.remove(day);
          } else if (!details.containsKey(day)) {
            _writeWorkoutDay(profile, day, null);
            changed = true;
          }
        }
        for (final entry in details.entries) {
          _workoutValue(entry.value);
          _writeWorkoutDay(profile, entry.key, entry.value);
          changed = true;
        }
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

  void _writeWorkoutDay(String profile, String day, String? raw) {
    if (raw == null) {
      _db.execute('DELETE FROM health_workouts WHERE profile=? AND day=?', [
        profile,
        day,
      ]);
    } else {
      _db.execute(
        '''
        INSERT INTO health_workouts(profile,day,summary) VALUES(?,?,?)
        ON CONFLICT(profile,day) DO UPDATE SET summary=excluded.summary
        WHERE summary<>excluded.summary
        ''',
        [profile, day, raw],
      );
    }
  }
}

extension _HealthExchange on _ExchangeData {
  // The pre-session importer may have published a timer without its daily
  // measurement. Repair recent gaps once on upgrade, only from the importing
  // profile, preserving record IDs and clocks. Normal delivery checks still
  // enforce both peers' category choices and capabilities.
  void recoverRecentHealth() {
    final config = store.healthImportSettings();
    if (config == null ||
        config.profile != owner._healthProfile ||
        !localAllows('healthDay')) {
      return;
    }
    for (final area in [
      if (config.sleep) 'sleep',
      if (config.workouts) 'sport',
    ]) {
      for (final row in db.select(
        '''
        SELECT record_id FROM sync_items
        WHERE scope=? AND kind='healthDay' AND local_id GLOB ? AND removed=0
        ORDER BY local_id DESC LIMIT 7
        ''',
        [scope, '$area:*'],
      )) {
        _enqueueRecord('healthDay', row['record_id'] as String);
      }
    }
  }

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

  Map<String, JournalFields> readWorkoutDays() => {
    for (final row in db.select(
      'SELECT day,summary FROM health_workouts WHERE profile=?',
      [owner._healthProfile],
    ))
      row['day'] as String: {
        'day': row['day'] as String,
        'summary': row['summary'] as String,
      },
  };

  String workoutKey(JournalFields values) => values['day']!;

  void validateWorkoutDay(JournalRecord record) {
    if (record.conflicting('day')) throw _badSnapshot;
    final day = workoutKey(record.values());
    _linkedDate(day);
    if (record.id != journalId(owner.profileId, record.kind, day)) {
      throw _badSnapshot;
    }
    _validateSummaries(record, _workoutValue);
  }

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
    _validateSummaries(record, (raw) => _healthValue(area, raw));
  }

  void _validateSummaries(JournalRecord record, void Function(String) check) {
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
      if (summary.value != null) check(summary.value!);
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

  String applyWorkoutDay(JournalFields values, bool removed) {
    final day = workoutKey(values);
    store._writeWorkoutDay(
      owner._healthProfile,
      day,
      removed ? null : values['summary']!,
    );
    return day;
  }
}
