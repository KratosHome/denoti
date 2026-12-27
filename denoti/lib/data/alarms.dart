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

// A reset must outlive the alarm row and any interrupted system call. Each
// replacement gets a new revision so a late receipt cannot clear a newer edit.
const _alarmCancellationSchema = '''
  CREATE TABLE IF NOT EXISTS alarm_cancellations (
    revision INTEGER PRIMARY KEY AUTOINCREMENT,
    alarm_id INTEGER NOT NULL UNIQUE
  );
  CREATE TRIGGER IF NOT EXISTS alarm_reset_on_edit AFTER UPDATE ON alarms
  WHEN OLD.paused = 0 AND (
    NEW.paused = 1 OR NEW.snooze < OLD.snooze OR
    NEW.start <> OLD.start OR NEW.minutes <> OLD.minutes OR
    NEW.repeat_unit <> OLD.repeat_unit OR NEW.repeat_interval <> OLD.repeat_interval OR
    NEW.weekdays <> OLD.weekdays OR NEW.month_day IS NOT OLD.month_day OR
    NEW.ordinal IS NOT OLD.ordinal OR NEW.until_day IS NOT OLD.until_day OR
    NEW.repeat_count IS NOT OLD.repeat_count
  ) BEGIN
    INSERT INTO alarm_cancellations(alarm_id) VALUES (OLD.id)
      ON CONFLICT(alarm_id) DO UPDATE SET revision = excluded.revision;
  END;
  CREATE TRIGGER IF NOT EXISTS alarm_reset_on_delete AFTER DELETE ON alarms BEGIN
    INSERT INTO alarm_cancellations(alarm_id) VALUES (OLD.id)
      ON CONFLICT(alarm_id) DO UPDATE SET revision = excluded.revision;
  END;
''';

extension AlarmCancellations on JournalStore {
  bool get _hasAlarmCancellations => _db
      .select("SELECT 1 FROM sqlite_schema WHERE name = 'alarm_cancellations'")
      .isNotEmpty;

  void _ensureAlarmCancellations() {
    if (_hasAlarmCancellations) return;
    if (_db.autocommit) {
      _transaction(() => _db.execute(_alarmCancellationSchema));
    } else {
      _db.execute(_alarmCancellationSchema);
    }
  }

  void _cancelAlarm(int id) {
    _ensureAlarmCancellations();
    _db.execute(
      'INSERT INTO alarm_cancellations(alarm_id) VALUES (?) '
      'ON CONFLICT(alarm_id) DO UPDATE SET revision = excluded.revision',
      [id],
    );
  }

  Map<int, int> get pendingAlarmCancellations => {
    if (_hasAlarmCancellations)
      for (final row in _db.select(
        'SELECT alarm_id, revision FROM alarm_cancellations',
      ))
        row['alarm_id'] as int: row['revision'] as int,
  };

  void acknowledgeAlarmCancellations(Map<int, int> sent) {
    if (sent.isEmpty) return;
    _transaction(() {
      for (final entry in sent.entries) {
        _db.execute(
          'DELETE FROM alarm_cancellations WHERE alarm_id = ? AND revision = ?',
          [entry.key, entry.value],
        );
      }
    });
  }
}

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
  const AlarmItem({
    required this.id,
    required this.draft,
    this.paused = false,
    this.ringOn,
    this.transferPending = false,
  });

  final int id;
  final AlarmDraft draft;
  final bool paused;
  final String? ringOn;
  final bool transferPending;
}

extension AlarmStore on JournalStore {
  // Used to skip native scheduling for unrelated incoming batches.
  int get alarmRevision => _alarmRevision;

  bool shouldRingAlarm(AlarmItem item) => !item.paused && item.ringOn == null;

  AlarmItem? alarmById(int id) => _readAlarms(id).firstOrNull;
  List<AlarmItem> alarms() => _readAlarms(null);

  List<AlarmItem> _readAlarms(int? id) {
    final routed = _db
        .select("SELECT 1 FROM sqlite_schema WHERE name='alarm_routes'")
        .isNotEmpty;
    final query = routed
        ? 'SELECT a.*, r.device_id, r.pending FROM alarms a LEFT JOIN alarm_routes r ON r.alarm_id=a.id'
        : 'SELECT a.*, NULL AS device_id, 0 AS pending FROM alarms a';
    return [
      for (final row in _db.select(
        id == null ? '$query ORDER BY a.minutes, a.id' : '$query WHERE a.id=?',
        [?id],
      ))
        AlarmItem(
          id: row['id'] as int,
          draft: AlarmDraft._read(row),
          paused: row['paused'] == 1,
          ringOn: row['device_id'] as String?,
          transferPending: row['pending'] == 1,
        ),
    ];
  }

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
    _alarmRevision++;
    return _db.lastInsertRowId;
  }

  void updateAlarm(int id, AlarmDraft draft, {bool? paused}) {
    _checkAlarm(draft);
    _ensureAlarmCancellations();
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
    _alarmRevision++;
  }

  void pauseAlarm(int id, bool paused) {
    _ensureAlarmCancellations();
    _db.execute('UPDATE alarms SET paused = ? WHERE id = ?', [
      paused ? 1 : 0,
      id,
    ]);
    if (_db.updatedRows == 0) throw StateError('Missing alarm');
    _alarmRevision++;
  }

  void removeAlarm(int id) {
    _ensureAlarmCancellations();
    _db.execute('DELETE FROM alarms WHERE id = ?', [id]);
    if (_db.updatedRows == 0) throw StateError('Missing alarm');
    _alarmRevision++;
  }
}
