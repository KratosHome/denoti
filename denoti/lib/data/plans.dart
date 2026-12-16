part of 'journal_store.dart';

// through_day bounds the effective segment. A later edit can cut it short
// without changing the user's original until_day or repeat_count.
const _scheduleSchema = '''
  CREATE TABLE plan_schedules (
    plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
    start TEXT NOT NULL,
    through_day TEXT CHECK (through_day IS NULL OR through_day >= start),
    title TEXT NOT NULL CHECK (length(trim(title)) > 0),
    minutes INTEGER NOT NULL CHECK (minutes BETWEEN 0 AND 1439),
    area_id TEXT REFERENCES areas(id) CHECK (area_id <> 'cycle'),
    repeat_unit TEXT NOT NULL CHECK (repeat_unit IN ('once','day','week','month','year')),
    repeat_interval INTEGER NOT NULL CHECK (repeat_interval BETWEEN 1 AND 99),
    weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 0 AND 127),
    month_day INTEGER CHECK (month_day BETWEEN 1 AND 31),
    ordinal INTEGER CHECK (ordinal IN (1,2,3,4,-1)),
    until_day TEXT CHECK (until_day >= start),
    repeat_count INTEGER CHECK (repeat_count BETWEEN 1 AND 99),
    PRIMARY KEY (plan_id, start),
    CHECK (repeat_unit <> 'once' OR (through_day IS start AND repeat_interval = 1
      AND until_day IS NULL AND repeat_count IS NULL)),
    CHECK ((repeat_unit = 'week' OR ordinal IS NOT NULL) = (weekdays <> 0)),
    CHECK (month_day IS NULL OR repeat_unit IN ('month','year')),
    CHECK (ordinal IS NULL OR (repeat_unit = 'month' AND month_day IS NULL)),
    CHECK (until_day IS NULL OR repeat_count IS NULL)
  );
  CREATE INDEX plan_end ON plan_schedules(through_day);
''';

// The v5 CHECK constrained every zero weekday mask to a single day.
// Rebuild just the segments, retaining task ids and all date exceptions.
const _upgradePlanSchedules =
    '''
  ALTER TABLE plan_schedules RENAME TO plan_schedules_v5;
  DROP INDEX IF EXISTS plan_end;
  $_scheduleSchema
  INSERT INTO plan_schedules(plan_id, start, through_day, title, minutes,
    area_id, repeat_unit, repeat_interval, weekdays)
  SELECT plan_id, start, through_day, title, minutes, area_id,
    CASE weekdays WHEN 0 THEN 'once' WHEN 127 THEN 'day' ELSE 'week' END,
    1, CASE weekdays WHEN 127 THEN 0 ELSE weekdays END
  FROM plan_schedules_v5;
  DROP TABLE plan_schedules_v5;
''';

// Only completed, edited or skipped occurrences require a plan_days row.
const _planSchema =
    '''
  CREATE TABLE plans (id INTEGER PRIMARY KEY AUTOINCREMENT);
  $_scheduleSchema
  CREATE TABLE plan_days (
    plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
    day TEXT NOT NULL,
    done INTEGER NOT NULL DEFAULT 0 CHECK (done IN (0,1)),
    skipped INTEGER NOT NULL DEFAULT 0 CHECK (skipped IN (0,1)),
    title TEXT CHECK (length(trim(title)) > 0),
    minutes INTEGER CHECK (minutes BETWEEN 0 AND 1439),
    area_id TEXT REFERENCES areas(id) CHECK (area_id <> 'cycle'),
    PRIMARY KEY (plan_id, day),
    CHECK (skipped = 0 OR (done = 0 AND title IS NULL)),
    CHECK ((title IS NOT NULL AND minutes IS NOT NULL) OR
           (title IS NULL AND minutes IS NULL AND area_id IS NULL))
  );
  CREATE INDEX plan_days_date ON plan_days(day);
''';

DateTime _planDay(DateTime date, [int offset = 0]) =>
    DateTime(date.year, date.month, date.day + offset);

final class PlanDraft {
  PlanDraft({
    required String title,
    required DateTime start,
    required this.minutes,
    this.areaId,
    Recurrence? rule,
    Set<int> weekdays = const {},
  }) : title = title.trim(),
       start = _planDay(start),
       rule = rule ?? _fromWeekdays(weekdays) {
    if (rule != null && weekdays.isNotEmpty) {
      throw ArgumentError('Choose either rule or weekdays');
    }
    if (areaId == 'cycle') throw ArgumentError('The cycle is private');
    RangeError.checkValueInInterval(minutes, 0, 1439, 'minutes');
    RangeError.checkValueInInterval(start.year, 1, 9999, 'start.year');
    firstDate =
        this.rule.onOrAfter(this.start, this.start) ??
        (throw ArgumentError('No occurrence within the schedule'));
  }

  static const maxTitleLength = 120;
  final String title;
  final DateTime start;
  final int minutes;
  final String? areaId;
  final Recurrence rule;
  late final DateTime firstDate;

  static const _allDays = {1, 2, 3, 4, 5, 6, 7};

  static Recurrence _fromWeekdays(Set<int> days) {
    if (days.isEmpty) return Recurrence(unit: RepeatUnit.once);
    if (days.length == 7 && days.containsAll(_allDays)) {
      return Recurrence(unit: RepeatUnit.day);
    }
    return Recurrence(unit: RepeatUnit.week, weekdays: days);
  }

  /// Compatibility for the original once, daily and weekly shortcuts.
  Set<int> get weekdays => rule.unit == RepeatUnit.day && rule.interval == 1
      ? _allDays
      : rule.weekdays;
  bool get repeating => rule.repeating;

  static Recurrence _readRule(Row row) {
    final mask = row['weekdays'] as int;
    final until = row['until_day'] as String?;
    return Recurrence(
      unit: RepeatUnit.values.byName(row['repeat_unit'] as String),
      interval: row['repeat_interval'] as int,
      weekdays: {
        for (var i = 0; i < 7; i++)
          if (mask & (1 << i) != 0) i + 1,
      },
      monthDay: row['month_day'] as int?,
      ordinal: row['ordinal'] as int?,
      until: until == null ? null : DateTime.parse(until),
      count: row['repeat_count'] as int?,
    );
  }

  factory PlanDraft._read(Row row, [PlanDraft? series]) => PlanDraft(
    title: row['title'] as String,
    start: series?.start ?? DateTime.parse(row['start'] as String),
    minutes: row['minutes'] as int,
    areaId: row['area_id'] as String?,
    rule: series?.rule ?? _readRule(row),
  );
}

final class PlanOccurrence {
  const PlanOccurrence._(this.id, this.date, this.series, this.plan, this.done);

  final int id;
  final DateTime date;

  /// The underlying schedule, before any edit specific to this day.
  final PlanDraft series;
  final PlanDraft plan;
  final bool done;
}

extension PlanStore on JournalStore {
  int addPlan(PlanDraft draft) {
    late int id;
    _transaction(() {
      _checkDraft(draft);
      _db.execute('INSERT INTO plans DEFAULT VALUES');
      id = _db.lastInsertRowId;
      _insertSchedule(id, draft);
    });
    return id;
  }

  void _checkDraft(PlanDraft draft, [PlanOccurrence? existing]) {
    if (draft.title.isEmpty || draft.title.contains('\u0000')) {
      throw ArgumentError('A plan needs a title');
    }
    final area = draft.areaId;
    if (area == null ||
        area == existing?.plan.areaId ||
        area == existing?.series.areaId) {
      return;
    }
    if (_db.select('SELECT 1 FROM areas WHERE id = ? AND removed = 0', [
      area,
    ]).isEmpty) {
      throw ArgumentError.value(area, 'areaId', 'Unknown or removed area');
    }
  }

  void _insertSchedule(int id, PlanDraft draft) {
    final rule = draft.rule;
    final through = rule.lastDate(draft.start);
    final until = rule.until;
    _db.execute(
      '''
      INSERT INTO plan_schedules(plan_id, start, through_day, title, minutes,
        area_id, repeat_unit, repeat_interval, weekdays, month_day, ordinal,
        until_day, repeat_count)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        id,
        JournalStore._key(draft.start),
        through == null ? null : JournalStore._key(through),
        draft.title,
        draft.minutes,
        draft.areaId,
        rule.unit.name,
        rule.interval,
        rule.weekdays.fold<int>(0, (mask, day) => mask | (1 << (day - 1))),
        rule.monthDay,
        rule.ordinal,
        until == null ? null : JournalStore._key(until),
        rule.count,
      ],
    );
  }

  List<PlanOccurrence> plansBetween(DateTime first, DateTime last) =>
      _occurrences(_planDay(first), _planDay(last));

  List<PlanOccurrence> _occurrences(DateTime first, DateTime last, {int? id}) {
    if (last.isBefore(first)) return [];
    final from = JournalStore._key(first), to = JournalStore._key(last);
    final whereId = id == null ? '' : ' AND plan_id = ?';
    final schedules = _db.select(
      '''
      SELECT * FROM plan_schedules WHERE start <= ?
        AND (through_day IS NULL OR through_day >= ?)$whereId
    ''',
      [to, from, ?id],
    );
    if (schedules.isEmpty) return [];
    final changes = _db.select(
      'SELECT * FROM plan_days WHERE day BETWEEN ? AND ?$whereId',
      [from, to, ?id],
    );
    final overrides = {
      for (final row in changes) (row['plan_id'], row['day']): row,
    };
    final result = <PlanOccurrence>[];
    for (final row in schedules) {
      final planId = row['plan_id'] as int;
      final series = PlanDraft._read(row);
      final through = row['through_day'] as String?;
      final end = through == null || through.compareTo(to) >= 0
          ? last
          : DateTime.parse(through);
      for (final day in series.rule.datesBetween(series.start, first, end)) {
        final change = overrides[(planId, JournalStore._key(day))];
        if (change?['skipped'] != 1) {
          final plan = change?['title'] == null
              ? series
              : PlanDraft._read(change!, series);
          result.add(
            PlanOccurrence._(planId, day, series, plan, change?['done'] == 1),
          );
        }
      }
    }
    return result..sort((a, b) {
      final date = a.date.compareTo(b.date);
      if (date != 0) return date;
      final time = a.plan.minutes.compareTo(b.plan.minutes);
      return time == 0 ? a.id.compareTo(b.id) : time;
    });
  }

  DateTime? nextPlanDate(PlanOccurrence item) {
    final after = JournalStore._key(item.date);
    final schedules = _db.select(
      '''
      SELECT * FROM plan_schedules WHERE plan_id = ?
        AND (through_day IS NULL OR through_day > ?) ORDER BY start
    ''',
      [item.id, after],
    );
    if (schedules.isEmpty) return null;
    final skipped = _db
        .select(
          'SELECT day FROM plan_days WHERE plan_id = ? AND day > ? AND skipped = 1',
          [item.id, after],
        )
        .map((r) => r['day'])
        .toSet();
    for (final row in schedules) {
      final series = PlanDraft._read(row);
      final through = row['through_day'] as String?;
      final end = through == null
          ? DateTime(9999, 12, 31)
          : DateTime.parse(through);
      for (final next in series.rule.datesBetween(
        series.start,
        _planDay(item.date, 1),
        end,
      )) {
        final day = JournalStore._key(next);
        if (!skipped.contains(day)) return next;
      }
    }
    return null;
  }

  PlanOccurrence _currentPlan(PlanOccurrence item) =>
      _occurrences(item.date, item.date, id: item.id).singleOrNull ??
      (throw StateError('This occurrence no longer exists'));

  void setPlanDone(PlanOccurrence item, bool done) {
    _transaction(() {
      final current = _currentPlan(item);
      if (current.done == done) return;
      final key = JournalStore._key(item.date);
      if (!done && identical(current.plan, current.series)) {
        _db.execute('DELETE FROM plan_days WHERE plan_id = ? AND day = ?', [
          item.id,
          key,
        ]);
      } else {
        _db.execute(
          '''
          INSERT INTO plan_days(plan_id, day, done) VALUES (?, ?, ?)
          ON CONFLICT(plan_id, day) DO UPDATE SET done = excluded.done
        ''',
          [item.id, key, done ? 1 : 0],
        );
      }
    });
  }

  void updatePlan(
    PlanOccurrence item,
    PlanDraft draft, {
    required bool onlyThis,
  }) {
    _transaction(() {
      final current = _currentPlan(item);
      _checkDraft(draft, current);
      final key = JournalStore._key(item.date);
      if (onlyThis && current.series.repeating) {
        _db.execute(
          '''
          INSERT INTO plan_days(plan_id, day, title, minutes, area_id) VALUES (?, ?, ?, ?, ?)
          ON CONFLICT(plan_id, day) DO UPDATE SET
            title = excluded.title, minutes = excluded.minutes, area_id = excluded.area_id
        ''',
          [item.id, key, draft.title, draft.minutes, draft.areaId],
        );
        return;
      }

      _cutSeries(current);
      if (draft.start.isBefore(item.date) &&
          (current.series.repeating ||
              _db.select(
                'SELECT 1 FROM plan_schedules WHERE plan_id = ? AND through_day >= ?',
                [item.id, JournalStore._key(draft.start)],
              ).isNotEmpty)) {
        throw ArgumentError('The new schedule overlaps the previous series');
      }
      _insertSchedule(item.id, draft);
      // Keep later completions, skips and individual edits only on matching dates.
      final exceptions = _db.select(
        'SELECT day FROM plan_days WHERE plan_id = ? AND day >= ?',
        [item.id, key],
      );
      for (final row in exceptions) {
        final day = row['day'] as String;
        if (day == key ||
            !draft.rule.matches(draft.start, DateTime.parse(day))) {
          _db.execute('DELETE FROM plan_days WHERE plan_id = ? AND day = ?', [
            item.id,
            day,
          ]);
        }
      }
      if (current.done &&
          (!current.series.repeating ||
              draft.rule.matches(draft.start, item.date))) {
        _db.execute(
          'INSERT INTO plan_days(plan_id, day, done) VALUES (?, ?, 1)',
          [
            item.id,
            JournalStore._key(
              current.series.repeating ? item.date : draft.firstDate,
            ),
          ],
        );
      }
    });
  }

  void removePlan(PlanOccurrence item, {required bool onlyThis}) {
    _transaction(() {
      final current = _currentPlan(item);
      final args = [item.id, JournalStore._key(item.date)];
      if (onlyThis && current.series.repeating) {
        _db.execute(
          'INSERT OR REPLACE INTO plan_days(plan_id, day, skipped) VALUES (?, ?, 1)',
          args,
        );
        return;
      }
      _cutSeries(current);
      _db.execute('DELETE FROM plan_days WHERE plan_id = ? AND day >= ?', args);
      _db.execute(
        '''
        DELETE FROM plans WHERE id = ? AND NOT EXISTS (
          SELECT 1 FROM plan_schedules WHERE plan_id = plans.id
        )
      ''',
        [item.id],
      );
    });
  }

  // Close the current segment and discard any later segments atomically.
  void _cutSeries(PlanOccurrence item) {
    final cut = JournalStore._key(item.date);
    _db.execute('DELETE FROM plan_schedules WHERE plan_id = ? AND start >= ?', [
      item.id,
      JournalStore._key(
        item.series.firstDate == item.date ? item.series.start : item.date,
      ),
    ]);
    _db.execute(
      '''
      UPDATE plan_schedules SET through_day = ? WHERE plan_id = ?
        AND start < ? AND (through_day IS NULL OR through_day >= ?)
    ''',
      [JournalStore._key(_planDay(item.date, -1)), item.id, cut, cut],
    );
  }
}
