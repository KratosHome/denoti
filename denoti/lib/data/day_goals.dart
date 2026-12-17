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
  /// Each visible template has at most one rule and one contribution per date.
  /// Progress is derived from saved area entries, never from drafts.
  List<DayGoal> dayGoals(DateTime day) {
    final monday = DayGoal.monday(day);
    final rows = _db.select(
      '''
      SELECT a.*, g.target, g.minutes
      FROM areas a LEFT JOIN day_goals g
        ON g.area_id = a.id AND g.monday = (
          SELECT MAX(monday) FROM day_goals WHERE area_id = a.id AND monday <= ?
        )
      WHERE a.id IN ('sport', 'work') AND a.removed = 0 AND a.visible = 1
      ORDER BY a.id
    ''',
      [JournalStore._key(monday)],
    );
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final entries = rows.any((r) => (r['target'] as int? ?? 0) > 0)
        ? readAreasBetween(monday, sunday)
        : const <DateTime, Map<String, AreaEntry>>{};
    return rows.map((row) {
      final area = JournalStore._area(row);
      final kind = DayGoalKind.values.firstWhere((k) => k.areaId == area.id);
      final target = row['target'] as int? ?? 0;
      final minimum =
          row['minutes'] as int? ?? (kind == DayGoalKind.walk ? 20 : 0);
      var minutes = 0;
      final dates = <DateTime>[];
      if (target > 0) {
        for (final record in entries.entries) {
          final entry = record.value[area.id];
          if (entry == null) continue;
          if (kind == DayGoalKind.walk) {
            final duration = entry.duration ?? 0;
            if (!entry.walk || duration < minimum) continue;
            minutes += duration;
          } else if (entry.note.trim().isEmpty) {
            continue;
          }
          dates.add(record.key);
        }
      }
      return DayGoal(
        kind: kind,
        area: area,
        target: target,
        minimum: minimum,
        dates: List.unmodifiable(dates),
        minutes: minutes,
      );
    }).toList();
  }

  void saveDayGoal(
    DateTime day,
    DayGoalKind kind,
    int target, {
    int minutes = 20,
  }) {
    RangeError.checkValueInInterval(target, 1, 7, 'target');
    if (kind == DayGoalKind.walk && !DayGoal.thresholds.contains(minutes)) {
      throw ArgumentError.value(minutes, 'minutes');
    }
    _setGoal(day, kind, target, minutes);
  }

  void removeDayGoal(DateTime day, DayGoalKind kind) =>
      _setGoal(day, kind, 0, 20);

  void _setGoal(DateTime day, DayGoalKind kind, int target, int minutes) {
    _db.execute(
      '''
      INSERT INTO day_goals(area_id, monday, target, minutes)
      SELECT id, ?, ?, ? FROM areas WHERE id = ? AND removed = 0 AND visible = 1
      ON CONFLICT(area_id, monday) DO UPDATE SET
        target = excluded.target, minutes = excluded.minutes
    ''',
      [
        JournalStore._key(DayGoal.monday(day)),
        target,
        kind == DayGoalKind.walk ? minutes : 0,
        kind.areaId,
      ],
    );
    if (_db.updatedRows == 0) throw StateError('Goal area unavailable');
  }
}
