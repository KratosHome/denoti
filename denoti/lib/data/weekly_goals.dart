part of 'journal_store.dart';

// stop_monday is the first inactive week, still available in history.
const _weeklyGoalsSchema = '''
  CREATE TABLE goals (
    id INTEGER PRIMARY KEY,
    stop_monday TEXT
  );
  CREATE TABLE goal_versions (
    goal_id INTEGER NOT NULL REFERENCES goals(id),
    monday TEXT NOT NULL,
    name TEXT NOT NULL CHECK (length(name) <= 80),
    area_id TEXT NOT NULL REFERENCES areas(id) CHECK (area_id <> 'cycle'),
    target INTEGER NOT NULL CHECK (target BETWEEN 1 AND 7),
    minimum INTEGER NOT NULL CHECK (
      minimum = 0 OR (area_id = 'sport' AND minimum IN (10, 20, 30, 45))
    ),
    preferences INTEGER NOT NULL CHECK (preferences BETWEEN 0 AND 7),
    weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 0 AND 127),
    reminder_minutes INTEGER NOT NULL CHECK (reminder_minutes BETWEEN 0 AND 1439),
    sound TEXT REFERENCES notification_sounds(id) ON DELETE SET NULL,
    PRIMARY KEY (goal_id, monday)
  );
  CREATE TABLE goal_rewards (
    id INTEGER PRIMARY KEY CHECK (id = 1),
    goal_id INTEGER NOT NULL REFERENCES goals(id),
    monday TEXT NOT NULL
  );
''';

final class GoalRule {
  const GoalRule({
    required this.name,
    required this.areaId,
    required this.target,
    this.minimum = 0,
    this.preferences = const {},
    this.weekdays = 0,
    this.reminderMinutes = 1260,
    this.sound,
  });

  static const maxNameLength = 80;
  static const preferenceKeys = ['park', 'music', 'friends'];

  final String name, areaId;
  final int target;

  /// Zero counts a nonempty area note. Positive values count marked walks.
  final int minimum;
  final Set<String> preferences;

  /// Monday is bit zero. An empty mask turns reminders off.
  final int weekdays;
  final int reminderMinutes;
  final String? sound;

  bool _matches(AreaEntry entry) => minimum == 0
      ? entry.note.trim().isNotEmpty
      : entry.walk && (entry.duration ?? 0) >= minimum;

  factory GoalRule._read(Row row) => GoalRule(
    name: row['goal_name'] as String,
    areaId: row['area_id'] as String,
    target: row['target'] as int,
    minimum: row['minimum'] as int,
    preferences: Set.unmodifiable({
      for (final (bit, key) in preferenceKeys.indexed)
        if ((row['preferences'] as int) & (1 << bit) != 0) key,
    }),
    weekdays: row['weekdays'] as int,
    reminderMinutes: row['reminder_minutes'] as int,
    sound: row['sound'] as String?,
  );

  int get _preferenceMask => preferences.fold(
    0,
    (mask, key) => mask | (1 << preferenceKeys.indexOf(key)),
  );

  void _validate() {
    final title = name.trim();
    final template = name.isEmpty && (areaId == 'work' || minimum > 0);
    if ((!template && title.isEmpty) ||
        title.contains('\u0000') ||
        title.runes.length > maxNameLength) {
      throw ArgumentError('Invalid goal name');
    }
    if (areaId == 'cycle') throw ArgumentError('The cycle is private');
    RangeError.checkValueInInterval(target, 1, 7, 'target');
    if (minimum != 0 &&
        (areaId != 'sport' || !DayGoal.thresholds.contains(minimum))) {
      throw ArgumentError.value(minimum, 'minimum');
    }
    if (!preferences.every(preferenceKeys.contains)) {
      throw ArgumentError.value(preferences, 'preferences');
    }
    RangeError.checkValueInInterval(weekdays, 0, 127, 'weekdays');
    RangeError.checkValueInInterval(
      reminderMinutes,
      0,
      1439,
      'reminderMinutes',
    );
  }
}

final class WeeklyGoal {
  const WeeklyGoal({
    required this.id,
    required this.rule,
    required this.area,
    required this.monday,
    required this.entries,
    required this.ended,
  });

  final int id;
  final GoalRule rule;
  final Area area;
  final DateTime monday;
  final Map<DateTime, AreaEntry> entries;
  final bool ended;
  bool get complete => entries.length >= rule.target;
  int get minutes => rule.minimum == 0
      ? 0
      : entries.values.fold(0, (sum, entry) => sum + entry.duration!);
}

extension WeeklyGoals on JournalStore {
  /// Read one rule per goal, then resolve all progress from the same saved week.
  List<WeeklyGoal> weeklyGoals(
    DateTime day, {
    bool includeEnded = false,
    DateTime? through,
  }) => _weeklyGoals(
    day,
    includeEnded: includeEnded,
    includeHidden: includeEnded,
    through: through,
  );

  List<WeeklyGoal> _weeklyGoals(
    DateTime day, {
    required bool includeEnded,
    required bool includeHidden,
    DateTime? through,
  }) {
    final monday = DayGoal.monday(day);
    final week = JournalStore._key(monday);
    final rows = _db.select(
      '''
      SELECT a.*, v.goal_id, v.name AS goal_name, v.area_id, v.target,
        v.minimum, v.preferences, v.weekdays, v.reminder_minutes, v.sound,
        g.stop_monday = ?1 OR a.removed = 1 OR a.visible = 0 AS ended
      FROM goals g JOIN goal_versions v ON g.id = v.goal_id
      JOIN areas a ON a.id = v.area_id
      WHERE v.monday = (
        SELECT MAX(monday) FROM goal_versions WHERE goal_id = g.id AND monday <= ?1
      ) AND (g.stop_monday IS NULL OR g.stop_monday > ?1
             OR (?2 AND g.stop_monday = ?1))
        AND (?3 OR (a.removed = 0 AND a.visible = 1))
      ORDER BY g.id
    ''',
      [week, includeEnded ? 1 : 0, includeHidden ? 1 : 0],
    );
    if (rows.isEmpty) return const [];
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final saved = readAreasBetween(
      monday,
      through != null && through.isBefore(sunday) ? through : sunday,
    );
    return rows.map((row) {
      final rule = GoalRule._read(row);
      return WeeklyGoal(
        id: row['goal_id'] as int,
        rule: rule,
        area: JournalStore._area(row),
        monday: monday,
        ended: row['ended'] == 1,
        entries: Map.unmodifiable({
          for (final record in saved.entries)
            if (record.value[rule.areaId] case final entry?
                when rule._matches(entry))
              record.key: entry,
        }),
      );
    }).toList();
  }

  Iterable<DateTime> get goalReminderWeeks => _db
      .select('''
    SELECT monday FROM goal_versions
    UNION SELECT stop_monday FROM goals WHERE stop_monday IS NOT NULL
    ORDER BY 1
  ''')
      .map((row) => DateTime.parse(row['monday'] as String));

  int saveWeeklyGoal(DateTime day, GoalRule rule, {int? id}) {
    rule._validate();
    final week = JournalStore._key(DayGoal.monday(day));
    late final int goalId;
    _transaction(() {
      if (_db.select(
        'SELECT 1 FROM areas WHERE id = ? AND visible = 1 AND removed = 0',
        [rule.areaId],
      ).isEmpty) {
        throw StateError('Goal area unavailable');
      }
      if (rule.sound case final String sound) _checkSound(sound);
      if (id != null) _requireActiveGoal(id, week);
      goalId = id ?? _newGoal();
      _writeGoalVersion(goalId, week, rule);
      _awardExistingProgress(id: goalId, since: week);
    });
    return goalId;
  }

  int _newGoal() {
    _db.execute('INSERT INTO goals DEFAULT VALUES');
    return _db.lastInsertRowId;
  }

  void _requireActiveGoal(int id, String week) {
    if (_db
        .select(
          '''
      SELECT 1 FROM goals g JOIN goal_versions v ON g.id = v.goal_id
      WHERE g.id = ? AND v.monday <= ?
        AND (g.stop_monday IS NULL OR g.stop_monday > ?)
      LIMIT 1
    ''',
          [id, week, week],
        )
        .isEmpty) {
      throw StateError('Goal unavailable for this week');
    }
  }

  void _writeGoalVersion(int id, String week, GoalRule rule) {
    _db.execute(
      '''
      INSERT INTO goal_versions(goal_id, monday, name, area_id, target, minimum,
        preferences, weekdays, reminder_minutes, sound)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(goal_id, monday) DO UPDATE SET name = excluded.name,
        area_id = excluded.area_id, target = excluded.target, minimum = excluded.minimum,
        preferences = excluded.preferences, weekdays = excluded.weekdays,
        reminder_minutes = excluded.reminder_minutes, sound = excluded.sound
    ''',
      [
        id,
        week,
        rule.name.trim(),
        rule.areaId,
        rule.target,
        rule.minimum,
        rule._preferenceMask,
        rule.weekdays,
        rule.reminderMinutes,
        rule.sound,
      ],
    );
  }

  void endWeeklyGoal(DateTime day, int id) {
    final week = JournalStore._key(DayGoal.monday(day));
    _transaction(() {
      _requireActiveGoal(id, week);
      _db.execute('UPDATE goals SET stop_monday = ? WHERE id = ?', [week, id]);
    });
  }

  ({int id, DateTime monday})? get goalReward {
    final row = _db.select('SELECT * FROM goal_rewards').singleOrNull;
    if (row == null) return null;
    return (
      id: row['goal_id'] as int,
      monday: DateTime.parse(row['monday'] as String),
    );
  }

  void _awardSavedWeek(DateTime day) {
    if (goalReward == null) _awardFirst(weeklyGoals(day));
  }

  // A new rule can apply to weeks which already contain saved entries. During
  // migration include hidden and archived goals that were active at the time.
  void _awardExistingProgress({int? id, String since = ''}) {
    if (goalReward != null) return;
    final weeks = _db.select(
      '''
      SELECT DISTINCT date(day, '-6 days', 'weekday 1') AS monday
      FROM area_entries e WHERE day >= ? AND (walk = 1 OR note <> '')
        AND EXISTS (
          SELECT 1 FROM goal_versions v WHERE v.area_id = e.area_id
            AND v.monday <= e.day AND (? IS NULL OR v.goal_id = ?)
        )
      ORDER BY monday
    ''',
      [since, id, id],
    );
    for (final row in weeks) {
      final day = DateTime.parse(row['monday'] as String);
      final goals = _weeklyGoals(
        day,
        includeEnded: false,
        includeHidden: id == null,
      );
      if (_awardFirst(goals.where((g) => id == null || g.id == id))) break;
    }
  }

  bool _awardFirst(Iterable<WeeklyGoal> goals) {
    WeeklyGoal? first;
    for (final goal in goals.where((g) => g.complete)) {
      if (first == null ||
          goal.entries.keys
              .elementAt(goal.rule.target - 1)
              .isBefore(first.entries.keys.elementAt(first.rule.target - 1))) {
        first = goal;
      }
    }
    if (first == null) return false;
    _db.execute(
      'INSERT INTO goal_rewards(id, goal_id, monday) VALUES (1, ?, ?)',
      [first.id, JournalStore._key(first.monday)],
    );
    return true;
  }
}
