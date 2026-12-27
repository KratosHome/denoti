part of 'journal_store.dart';

const _journalReminderSchema = '''
  CREATE TABLE journal_reminder (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    morning INTEGER NOT NULL CHECK (morning IN (0, 1)),
    noon INTEGER NOT NULL CHECK (noon IN (0, 1)),
    evening INTEGER NOT NULL CHECK (evening IN (0, 1)),
    custom INTEGER NOT NULL CHECK (custom IN (0, 1)),
    custom_minutes INTEGER NOT NULL CHECK (custom_minutes BETWEEN 0 AND 1439),
    weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 1 AND 127),
    skip_saved INTEGER NOT NULL CHECK (skip_saved IN (0, 1))
  );
''';

final class JournalReminder {
  const JournalReminder({
    this.morning = false,
    this.noon = false,
    this.evening = false,
    this.custom = false,
    this.customMinutes = 1110,
    this.weekdays = 127,
    this.skipSaved = false,
  });

  final bool morning, noon, evening, custom, skipSaved;
  final int customMinutes;

  /// Monday is bit 0 and Sunday is bit 6, as in plan schedules.
  final int weekdays;

  bool get enabled => morning || noon || evening || custom;

  // Keep both switches even when the custom time matches a preset.
  List<int> get times => {
    if (morning) 480,
    if (noon) 780,
    if (evening) 1260,
    if (custom) customMinutes,
  }.toList()..sort();

  JournalReminder copyWith({
    bool? morning,
    bool? noon,
    bool? evening,
    bool? custom,
    int? customMinutes,
    int? weekdays,
    bool? skipSaved,
  }) => JournalReminder(
    morning: morning ?? this.morning,
    noon: noon ?? this.noon,
    evening: evening ?? this.evening,
    custom: custom ?? this.custom,
    customMinutes: customMinutes ?? this.customMinutes,
    weekdays: weekdays ?? this.weekdays,
    skipSaved: skipSaved ?? this.skipSaved,
  );

  @override
  bool operator ==(Object other) =>
      other is JournalReminder &&
      morning == other.morning &&
      noon == other.noon &&
      evening == other.evening &&
      custom == other.custom &&
      customMinutes == other.customMinutes &&
      weekdays == other.weekdays &&
      skipSaved == other.skipSaved;

  @override
  int get hashCode => Object.hash(
    morning,
    noon,
    evening,
    custom,
    customMinutes,
    weekdays,
    skipSaved,
  );
}

extension JournalReminderStore on JournalStore {
  JournalReminder get journalReminder {
    final row = _db.select('SELECT * FROM journal_reminder').singleOrNull;
    if (row == null) return const JournalReminder();
    return JournalReminder(
      morning: row['morning'] == 1,
      noon: row['noon'] == 1,
      evening: row['evening'] == 1,
      custom: row['custom'] == 1,
      customMinutes: row['custom_minutes'] as int,
      weekdays: row['weekdays'] as int,
      skipSaved: row['skip_saved'] == 1,
    );
  }

  void setJournalReminder(JournalReminder value, {required String sound}) {
    RangeError.checkValueInInterval(
      value.customMinutes,
      0,
      1439,
      'customMinutes',
    );
    RangeError.checkValueInInterval(value.weekdays, 1, 127, 'weekdays');
    _transaction(() {
      _writeJournalReminder(value);
      setSound('journal', sound);
    });
  }

  void _writeJournalReminder(JournalReminder value) {
    _db.execute(
      '''
        INSERT OR REPLACE INTO journal_reminder (
          id, morning, noon, evening, custom, custom_minutes, weekdays, skip_saved
        ) VALUES (1, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        value.morning ? 1 : 0,
        value.noon ? 1 : 0,
        value.evening ? 1 : 0,
        value.custom ? 1 : 0,
        value.customMinutes,
        value.weekdays,
        value.skipSaved ? 1 : 0,
      ],
    );
  }

  // Drafts and private tracker-only days do not create journal entries.
  bool hasJournalEntry(DateTime day) => _db.select(
    'SELECT 1 FROM entries WHERE day = ?',
    [JournalStore._key(day)],
  ).isNotEmpty;
}
