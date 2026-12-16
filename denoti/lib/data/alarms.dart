part of 'journal_store.dart';

const _alarmSchema =
    '''
  CREATE TABLE alarms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL CHECK (length(trim(title)) > 0),
    start TEXT NOT NULL,
    minutes INTEGER NOT NULL CHECK (minutes BETWEEN 0 AND 1439),
    sound TEXT REFERENCES notification_sounds(id) ON DELETE SET NULL
      CHECK (sound <> 'silent'),
    snooze INTEGER NOT NULL DEFAULT 1 CHECK (snooze IN (0, 1)),
    paused INTEGER NOT NULL DEFAULT 0 CHECK (paused IN (0, 1)),
    $_ruleColumns,
    $_ruleConstraints,
    CHECK (repeat_unit <> 'once' OR
      (repeat_interval = 1 AND until_day IS NULL AND repeat_count IS NULL))
  );
''';

void _checkAlarmSound(String? sound) {
  if (sound == 'silent') throw ArgumentError('An alarm needs a sound');
}

final class AlarmDraft {
  AlarmDraft({
    required String title,
    required DateTime start,
    required this.minutes,
    required this.rule,
    this.sound,
    this.snooze = true,
  }) : title = title.trim(),
       start = _planDay(start) {
    RangeError.checkValueInInterval(start.year, 1, 9999, 'start.year');
    RangeError.checkValueInInterval(minutes, 0, 1439, 'minutes');
    _checkAlarmSound(sound);
    if (rule.onOrAfter(this.start, this.start) == null) {
      throw ArgumentError('No occurrence within the schedule');
    }
  }

  static const maxTitleLength = 120;
  final String title;
  final DateTime start;
  final int minutes;
  final Recurrence rule;
  final String? sound;
  final bool snooze;

  factory AlarmDraft._read(Row row) => AlarmDraft(
    title: row['title'] as String,
    start: DateTime.parse(row['start'] as String),
    minutes: row['minutes'] as int,
    rule: _readRule(row),
    sound: row['sound'] as String?,
    snooze: row['snooze'] == 1,
  );

  List<Object?> get _values => [
    title,
    JournalStore._key(start),
    minutes,
    sound,
    snooze ? 1 : 0,
    ..._ruleValues(rule),
  ];
}

final class AlarmItem {
  const AlarmItem({required this.id, required this.draft, this.paused = false});

  final int id;
  final AlarmDraft draft;
  final bool paused;
}

extension AlarmStore on JournalStore {
  List<AlarmItem> alarms() => [
    for (final row in _db.select('SELECT * FROM alarms ORDER BY minutes, id'))
      AlarmItem(
        id: row['id'] as int,
        draft: AlarmDraft._read(row),
        paused: row['paused'] == 1,
      ),
  ];

  void _checkAlarm(AlarmDraft draft) {
    if (draft.title.isEmpty || draft.title.contains('\u0000')) {
      throw ArgumentError('An alarm needs a title');
    }
    if (draft.sound case final sound?) _checkSound(sound);
  }

  int addAlarm(AlarmDraft draft) {
    _checkAlarm(draft);
    _db.execute('''
      INSERT INTO alarms(title, start, minutes, sound, snooze, repeat_unit,
        repeat_interval, weekdays, month_day, ordinal, until_day, repeat_count)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', draft._values);
    return _db.lastInsertRowId;
  }

  void updateAlarm(int id, AlarmDraft draft, {bool? paused}) {
    _checkAlarm(draft);
    _db.execute(
      '''
      UPDATE alarms SET title = ?, start = ?, minutes = ?, sound = ?, snooze = ?,
        repeat_unit = ?, repeat_interval = ?, weekdays = ?, month_day = ?,
        ordinal = ?, until_day = ?, repeat_count = ?, paused = COALESCE(?,paused)
      WHERE id = ?
    ''',
      [...draft._values, if (paused == null) null else paused ? 1 : 0, id],
    );
    if (_db.updatedRows == 0) throw StateError('Missing alarm');
  }

  void pauseAlarm(int id, bool paused) {
    _db.execute('UPDATE alarms SET paused = ? WHERE id = ?', [
      paused ? 1 : 0,
      id,
    ]);
    if (_db.updatedRows == 0) throw StateError('Missing alarm');
  }

  void removeAlarm(int id) {
    _db.execute('DELETE FROM alarms WHERE id = ?', [id]);
    if (_db.updatedRows == 0) throw StateError('Missing alarm');
  }
}
