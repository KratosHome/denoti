part of 'journal_store.dart';

// Each change takes effect on Monday of the selected week. A zero target
// stops a goal without rewriting its rules for earlier weeks.
const _dayGoalsSchema = '''
CREATE TABLE day_goals (
  area_id TEXT NOT NULL REFERENCES areas(id),
  monday TEXT NOT NULL,
  target INTEGER NOT NULL CHECK (target BETWEEN 0 AND 7),
  minutes INTEGER NOT NULL,
  CHECK ((area_id = 'sport' AND minutes IN (10, 20, 30, 45)) OR
         (area_id = 'work' AND minutes = 0)),
  PRIMARY KEY (area_id, monday)
);
''';

enum DayGoalKind {
  walk('sport'),
  work('work');

  const DayGoalKind(this.areaId);
  final String areaId;
}

class DayGoal {
  const DayGoal({
    required this.kind,
    required this.area,
    required this.target,
    required this.minimum,
    required this.dates,
    required this.minutes,
  });

  static const thresholds = [10, 20, 30, 45];
  static DateTime monday(DateTime day) =>
      DateTime(day.year, day.month, day.day + 1 - day.weekday);

  final DayGoalKind kind;
  final Area area;
  final int target, minimum;
  final List<DateTime> dates;
  final int minutes;
  bool get active => target > 0;
}

extension DayGoals on JournalStore {
  // A v13 stop marker applies from that Monday. Re-adding the template later
  // starts a separate goal and keeps the previous run's last week intact.
  void _upgradeWeeklyGoals() {
    _db.execute(_weeklyGoalsSchema);
    final running = <String, int>{};
    final rows = _db.select('SELECT * FROM day_goals ORDER BY monday, area_id');
    for (final row in rows) {
      final areaId = row['area_id'] as String;
      final monday = row['monday'] as String;
      final target = row['target'] as int;
      if (target == 0) {
        final id = running.remove(areaId);
        if (id != null) {
          _db.execute('UPDATE goals SET stop_monday = ? WHERE id = ?', [
            monday,
            id,
          ]);
        }
        continue;
      }
      _writeGoalVersion(
        running.putIfAbsent(areaId, _newGoal),
        monday,
        GoalRule(
          name: '',
          areaId: areaId,
          target: target,
          minimum: row['minutes'] as int,
        ),
      );
    }
    if (rows.isNotEmpty) _awardExistingProgress();
    _db.execute('DROP TABLE day_goals');
  }

  // The original two-slot card still reads and updates the first matching
  // template, without changing unrelated personal goals.
  List<DayGoal> dayGoals(DateTime day) {
    final goals = weeklyGoals(day);
    final areas = {
      for (final a in listAreas())
        if (a.visible) a.id: a,
    };
    final slots = <DayGoal>[];
    for (final kind in DayGoalKind.values) {
      final area = areas[kind.areaId];
      if (area == null) continue;
      final goal = _template(goals, kind);
      slots.add(
        DayGoal(
          kind: kind,
          area: area,
          target: goal?.rule.target ?? 0,
          minimum: goal?.rule.minimum ?? (kind == DayGoalKind.walk ? 20 : 0),
          dates: List.unmodifiable(goal?.entries.keys ?? const <DateTime>[]),
          minutes: goal?.minutes ?? 0,
        ),
      );
    }
    return slots;
  }

  WeeklyGoal? _template(List<WeeklyGoal> goals, DayGoalKind kind) => goals
      .where(
        (goal) =>
            goal.rule.areaId == kind.areaId &&
            (kind == DayGoalKind.work || goal.rule.minimum > 0),
      )
      .firstOrNull;

  void saveDayGoal(
    DateTime day,
    DayGoalKind kind,
    int target, {
    int minutes = 20,
  }) {
    if (kind == DayGoalKind.walk && !DayGoal.thresholds.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes');
    }
    final goal = _template(weeklyGoals(day), kind);
    final rule = goal?.rule;
    saveWeeklyGoal(
      day,
      GoalRule(
        name: rule?.name ?? '',
        areaId: kind.areaId,
        target: target,
        minimum: kind == DayGoalKind.walk ? minutes : 0,
        preferences: rule?.preferences ?? const {},
        weekdays: rule?.weekdays ?? 0,
        reminderMinutes: rule?.reminderMinutes ?? 1260,
        sound: rule?.sound,
      ),
      id: goal?.id,
    );
  }

  void removeDayGoal(DateTime day, DayGoalKind kind) {
    final goal = _template(weeklyGoals(day), kind);
    if (goal != null) endWeeklyGoal(day, goal.id);
  }
}
