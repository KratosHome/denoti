part of 'journal_store.dart';

// A null lead time keeps existing tasks silent. On an edited day the whole
// draft is replaced, so a null lead time explicitly mutes just that date.
const _reminderSchema =
    '''
  ALTER TABLE plan_schedules ADD COLUMN notify_before INTEGER
    CHECK (notify_before IN (0, 5, 10, 30, 60));
  ALTER TABLE plan_days ADD COLUMN notify_before INTEGER
    CHECK (notify_before IN (0, 5, 10, 30, 60) AND title IS NOT NULL
           OR notify_before IS NULL);

  CREATE TABLE notification_sounds (
    id TEXT NOT NULL PRIMARY KEY,
    label TEXT CHECK (length(trim(label)) > 0)
  );
  INSERT INTO notification_sounds(id) VALUES
    ('system'), ('silent'), ('dew'), ('orbit'), ('chime'), ('tide');
  CREATE TABLE sound_settings (
    group_id TEXT NOT NULL PRIMARY KEY,
    sound TEXT NOT NULL REFERENCES notification_sounds(id) ON DELETE CASCADE
  );

  CREATE TABLE reminders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL CHECK (length(trim(title)) > 0),
    start TEXT NOT NULL,
    first_minute INTEGER NOT NULL CHECK (first_minute BETWEEN 0 AND 1439),
    second_minute INTEGER CHECK (second_minute > first_minute AND second_minute <= 1439),
    third_minute INTEGER CHECK (third_minute IS NULL OR
      (second_minute IS NOT NULL AND third_minute > second_minute AND third_minute <= 1439)),
    area_id TEXT REFERENCES areas(id) CHECK (area_id <> 'cycle'),
    sound TEXT REFERENCES notification_sounds(id) ON DELETE SET NULL,
    paused INTEGER NOT NULL DEFAULT 0 CHECK (paused IN (0, 1)),
    $_ruleColumns,
    $_ruleConstraints,
    CHECK (repeat_unit <> 'once' OR
      (repeat_interval = 1 AND until_day IS NULL AND repeat_count IS NULL))
  );
''';

final class ReminderDraft {
  ReminderDraft({
    required String title,
    required DateTime start,
    required List<int> times,
    required this.rule,
    this.areaId,
    this.sound,
  }) : title = title.trim(),
       start = _planDay(start),
       times = List.unmodifiable(times.toList()..sort()) {
    if (areaId == 'cycle') throw ArgumentError('The cycle is private');
    RangeError.checkValueInInterval(start.year, 1, 9999, 'start.year');
    RangeError.checkValueInInterval(times.length, 1, 3, 'times.length');
    for (final time in times) {
      RangeError.checkValueInInterval(time, 0, 1439, 'time');
    }
    if (times.toSet().length != times.length) {
      throw ArgumentError('Choose distinct notification times');
    }
    if (rule.onOrAfter(this.start, this.start) == null) {
      throw ArgumentError('No occurrence within the schedule');
    }
  }

  static const maxTitleLength = 120;
  final String title;
  final DateTime start;
  final List<int> times;
  final Recurrence rule;
  final String? areaId;
  final String? sound;

  factory ReminderDraft._read(Row row) => ReminderDraft(
    title: row['title'] as String,
    start: DateTime.parse(row['start'] as String),
    times: [
      row['first_minute'] as int,
      if (row['second_minute'] case final int time) time,
      if (row['third_minute'] case final int time) time,
    ],
    areaId: row['area_id'] as String?,
    sound: row['sound'] as String?,
    rule: _readRule(row),
  );

  List<Object?> get _values => [
    title,
    JournalStore._key(start),
    times.first,
    times.elementAtOrNull(1),
    times.elementAtOrNull(2),
    areaId,
    sound,
    ..._ruleValues(rule),
  ];
}

final class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.draft,
    this.paused = false,
  });

  final int id;
  final ReminderDraft draft;
  final bool paused;

  factory ReminderItem._read(Row row) => ReminderItem(
    id: row['id'] as int,
    draft: ReminderDraft._read(row),
    paused: row['paused'] == 1,
  );
}

extension ReminderStore on JournalStore {
  List<ReminderItem> reminders() => [
    for (final row in _db.select(
      'SELECT * FROM reminders ORDER BY first_minute, id',
    ))
      ReminderItem._read(row),
  ];

  ReminderItem? reminderById(int id) {
    final row = _db.select('SELECT * FROM reminders WHERE id = ?', [
      id,
    ]).singleOrNull;
    return row == null ? null : ReminderItem._read(row);
  }

  void _checkReminder(ReminderDraft draft, [String? previousArea]) {
    if (draft.title.isEmpty || draft.title.contains('\u0000')) {
      throw ArgumentError('A reminder needs a title');
    }
    if (draft.areaId != previousArea) _checkScheduleArea(draft.areaId);
    if (draft.sound != null) _checkSound(draft.sound!);
  }

  int addReminder(ReminderDraft draft) {
    _checkReminder(draft);
    return _insertReminder(draft);
  }

  int _insertReminder(ReminderDraft draft) {
    _db.execute('''
      INSERT INTO reminders(title, start, first_minute, second_minute, third_minute,
        area_id, sound, repeat_unit, repeat_interval, weekdays, month_day, ordinal,
        until_day, repeat_count)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', draft._values);
    return _db.lastInsertRowId;
  }

  void updateReminder(int id, ReminderDraft draft) {
    final row = _db.select('SELECT area_id FROM reminders WHERE id = ?', [
      id,
    ]).singleOrNull;
    if (row == null) throw StateError('Missing reminder');
    _checkReminder(draft, row['area_id'] as String?);
    _replaceReminder(id, draft);
  }

  void _replaceReminder(int id, ReminderDraft draft) {
    _db.execute(
      '''
      UPDATE reminders SET title = ?, start = ?, first_minute = ?, second_minute = ?,
        third_minute = ?, area_id = ?, sound = ?, repeat_unit = ?, repeat_interval = ?,
        weekdays = ?, month_day = ?, ordinal = ?, until_day = ?, repeat_count = ?
      WHERE id = ?
    ''',
      [...draft._values, id],
    );
  }

  void pauseReminder(int id, bool paused) {
    _db.execute('UPDATE reminders SET paused = ? WHERE id = ?', [
      paused ? 1 : 0,
      id,
    ]);
    if (_db.updatedRows == 0) throw StateError('Missing reminder');
  }

  void removeReminder(int id) {
    _db.execute('DELETE FROM reminders WHERE id = ?', [id]);
    if (_db.updatedRows == 0) throw StateError('Missing reminder');
  }

  int get changedSoundCount =>
      _db.select('''
    SELECT COUNT(*) AS count FROM sound_settings
    WHERE (group_id NOT LIKE 'area:%' AND sound <> 'system')
      OR group_id IN (SELECT 'area:' || id FROM areas WHERE visible = 1 AND removed = 0 AND id <> 'cycle')
  ''').single['count']
          as int;

  String? soundFor(String group) =>
      _db.select('SELECT sound FROM sound_settings WHERE group_id = ?', [
            group,
          ]).singleOrNull?['sound']
          as String?;

  void _checkSound(String id) {
    if (_db.select('SELECT 1 FROM notification_sounds WHERE id = ?', [
      id,
    ]).isEmpty) {
      throw ArgumentError.value(id, 'sound', 'Unknown sound');
    }
  }

  void setSound(String group, String? sound) {
    if (sound == null) {
      _db.execute('DELETE FROM sound_settings WHERE group_id = ?', [group]);
      return;
    }
    if (group.startsWith('area:')) {
      _checkScheduleArea(group.substring(5));
    } else if (!const {
      'task',
      'reminder',
      'journal',
      'goal',
      'cycle',
      'alarm',
    }.contains(group)) {
      throw ArgumentError.value(group, 'group', 'Unknown sound group');
    }
    if (group == 'alarm') _checkAlarmSound(sound);
    _checkSound(sound);
    _db.execute(
      '''
      INSERT INTO sound_settings(group_id, sound) VALUES (?, ?)
      ON CONFLICT(group_id) DO UPDATE SET sound = excluded.sound
    ''',
      [group, sound],
    );
  }

  // A localized title comes from the app for built-ins. Only custom files
  // have a stored label, and deleting one restores inheritance via SQLite.
  Map<String, String> get customSounds => {
    for (final row in _db.select(
      'SELECT id, label FROM notification_sounds WHERE label IS NOT NULL ORDER BY rowid',
    ))
      row['id'] as String: row['label'] as String,
  };

  static final _customId = RegExp(
    r'^custom_[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}\.wav$',
  );

  void addSound(String id, String label) {
    if (!_customId.hasMatch(id)) throw ArgumentError.value(id, 'id');
    if (label.trim().isEmpty || label.contains('\u0000')) {
      throw ArgumentError('A sound needs a name');
    }
    _db.execute('INSERT INTO notification_sounds(id, label) VALUES (?, ?)', [
      id,
      label.trim(),
    ]);
  }

  void removeSound(String id) {
    if (!_customId.hasMatch(id)) throw ArgumentError.value(id, 'id');
    _db.execute(
      'DELETE FROM notification_sounds WHERE id = ? AND label IS NOT NULL',
      [id],
    );
    // SQLite also resets this sound on running and paused timer snapshots.
    if (_db.updatedRows > 0) _workRevision.value++;
  }
}
