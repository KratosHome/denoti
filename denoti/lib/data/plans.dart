part of 'journal_store.dart';

const _ruleColumns = '''
    repeat_unit TEXT NOT NULL CHECK (repeat_unit IN ('once','day','week','month','year')),
    repeat_interval INTEGER NOT NULL CHECK (repeat_interval BETWEEN 1 AND 99),
    weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 0 AND 127),
    month_day INTEGER CHECK (month_day BETWEEN 1 AND 31),
    ordinal INTEGER CHECK (ordinal IN (1,2,3,4,-1)),
    until_day TEXT CHECK (until_day >= start),
    repeat_count INTEGER CHECK (repeat_count BETWEEN 1 AND 99)
''';

const _ruleConstraints = '''
    CHECK ((repeat_unit = 'week' OR ordinal IS NOT NULL) = (weekdays <> 0)),
    CHECK (month_day IS NULL OR repeat_unit IN ('month','year')),
    CHECK (ordinal IS NULL OR (repeat_unit = 'month' AND month_day IS NULL)),
    CHECK (until_day IS NULL OR repeat_count IS NULL)
''';

// through_day bounds the effective segment. A later edit can cut it short
// without changing the user's original until_day or repeat_count.
const _scheduleSchema =
    '''
  CREATE TABLE plan_schedules (
    plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
    start TEXT NOT NULL,
    through_day TEXT CHECK (through_day IS NULL OR through_day >= start),
    title TEXT NOT NULL CHECK (length(trim(title)) > 0),
    minutes INTEGER NOT NULL CHECK (minutes BETWEEN 0 AND 1439),
    area_id TEXT REFERENCES areas(id) CHECK (area_id <> 'cycle'),
    $_ruleColumns,
    PRIMARY KEY (plan_id, start),
    CHECK (repeat_unit <> 'once' OR (through_day IS start AND repeat_interval = 1
      AND until_day IS NULL AND repeat_count IS NULL)),
    $_ruleConstraints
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

Recurrence _readRule(Row row) {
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

List<Object?> _ruleValues(Recurrence rule) => [
  rule.unit.name,
  rule.interval,
  rule.weekdays.fold<int>(0, (mask, day) => mask | (1 << (day - 1))),
  rule.monthDay,
  rule.ordinal,
  rule.until == null ? null : JournalStore._key(rule.until!),
  rule.count,
];

final class PlanDraft {
  PlanDraft({
    required String title,
    required DateTime start,
    required this.minutes,
    this.areaId,
    this.notifyBefore,
    this.color,
    Recurrence? rule,
    Set<int> weekdays = const {},
  }) : title = title.trim(),
       start = _planDay(start),
       rule = rule ?? _fromWeekdays(weekdays) {
    if (rule != null && weekdays.isNotEmpty) {
      throw ArgumentError('Choose either rule or weekdays');
    }
    if (areaId == 'cycle') throw ArgumentError('The cycle is private');
    if (notifyBefore != null && !notificationOffsets.contains(notifyBefore)) {
      throw ArgumentError.value(notifyBefore, 'notifyBefore');
    }
    if (color case final value?) {
      RangeError.checkValueInInterval(value, 0xff000000, 0xffffffff, 'color');
    }
    RangeError.checkValueInInterval(minutes, 0, 1439, 'minutes');
    RangeError.checkValueInInterval(start.year, 1, 9999, 'start.year');
    firstDate =
        this.rule.onOrAfter(this.start, this.start) ??
        (throw ArgumentError('No occurrence within the schedule'));
  }

  static const maxTitleLength = 120;
  static const notificationOffsets = [0, 5, 10, 30, 60];
  final String title;
  final DateTime start;
  final int minutes;
  final String? areaId;

  /// Opaque ARGB. Null follows the area or the default task accent.
  final int? color;

  /// Minutes before the task. Zero means at start, null disables the alert.
  final int? notifyBefore;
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

  factory PlanDraft._read(Row row, [PlanDraft? series]) => PlanDraft(
    title: row['title'] as String,
    start: series?.start ?? DateTime.parse(row['start'] as String),
    minutes: row['minutes'] as int,
    areaId: row['area_id'] as String?,
    notifyBefore: row['notify_before'] as int?,
    color: row['plan_color'] as int?,
    rule: series?.rule ?? _readRule(row),
  );
}

final class PlanOccurrence {
  const PlanOccurrence._(
    this.id,
    this.date,
    this.series,
    this.plan,
    this.done,
    this.supportsNoteOccurrences,
  );

  final int id;
  final DateTime date;

  /// The underlying schedule, before any edit specific to this day.
  final PlanDraft series;
  final PlanDraft plan;
  int? get color => plan.color;
  final bool done;

  /// A final one-off after a series edit still shares its historical plan ID.
  /// A note just for this last date must not become a whole-series note.
  final bool supportsNoteOccurrences;
}

extension PlanStore on JournalStore {
  // Optional on v16. Keep colors tied to the corresponding segment or
  // override even when a series is split, skipped, or deleted.
  bool get _hasPlanColors => _db
      .select(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'plan_colors'",
      )
      .isNotEmpty;

  void _ensurePlanColors() => _db.execute('''
    CREATE TABLE IF NOT EXISTS plan_colors (
      plan_id INTEGER NOT NULL,
      start TEXT,
      day TEXT,
      argb INTEGER NOT NULL CHECK(argb BETWEEN 4278190080 AND 4294967295),
      CHECK ((start IS NULL) <> (day IS NULL)),
      UNIQUE(plan_id, start), UNIQUE(plan_id, day),
      FOREIGN KEY(plan_id, start) REFERENCES plan_schedules(plan_id, start) ON DELETE CASCADE,
      FOREIGN KEY(plan_id, day) REFERENCES plan_days(plan_id, day) ON DELETE CASCADE
    )
  ''');

  void _writePlanColor(int id, String date, int? color, {bool single = false}) {
    if (color == null) {
      // Segments are always inserted, while exceptions can be updated in place.
      if (single && _hasPlanColors) {
        _db.execute('DELETE FROM plan_colors WHERE plan_id=? AND day=?', [
          id,
          date,
        ]);
      }
      return;
    }
    _ensurePlanColors();
    _db.execute(
      '''
      INSERT INTO plan_colors(plan_id,start,day,argb) VALUES(?,?,?,?)
      ON CONFLICT DO UPDATE SET argb=excluded.argb
    ''',
      [id, single ? null : date, single ? date : null, color],
    );
  }

  static String _colorColumn(bool enabled, {bool single = false}) {
    if (!enabled) return '';
    final source = single ? 'plan_days.day' : 's.start';
    final key = single ? 'day' : 'start';
    final owner = single ? 'plan_days.plan_id' : 's.plan_id';
    return ', (SELECT argb FROM plan_colors c WHERE c.plan_id = $owner AND c.$key = $source) AS plan_color';
  }

  PlanDraft? latestPlan(int id) {
    final row = _db.select(
      'SELECT s.*${_colorColumn(_hasPlanColors)} FROM plan_schedules AS s WHERE plan_id = ? ORDER BY start DESC LIMIT 1',
      [id],
    ).singleOrNull;
    return row == null ? null : PlanDraft._read(row);
  }

  int addPlan(PlanDraft draft) {
    late int id;
    _transaction(() {
      _checkDraft(draft);
      _db.execute('INSERT INTO plans DEFAULT VALUES');
      id = _db.lastInsertRowId;
      _insertSchedule(id, draft);
    });
    _workRevision.value++;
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
    _checkScheduleArea(area);
  }

  void _insertSchedule(int id, PlanDraft draft) {
    final rule = draft.rule;
    final through = rule.lastDate(draft.start);
    _db.execute(
      '''
      INSERT INTO plan_schedules(plan_id, start, through_day, title, minutes,
        area_id, repeat_unit, repeat_interval, weekdays, month_day, ordinal,
        until_day, repeat_count, notify_before)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        id,
        JournalStore._key(draft.start),
        through == null ? null : JournalStore._key(through),
        draft.title,
        draft.minutes,
        draft.areaId,
        ..._ruleValues(rule),
        draft.notifyBefore,
      ],
    );
    _writePlanColor(id, JournalStore._key(draft.start), draft.color);
  }

  List<PlanOccurrence> plansBetween(DateTime first, DateTime last) =>
      _occurrences(_planDay(first), _planDay(last));

  /// Up to [limit] open occurrences per plan, starting on [from]'s calendar
  /// day. [include] filters individual alert times before applying the limit.
  List<PlanOccurrence> notifiedPlans(
    DateTime from,
    int limit, {
    bool Function(PlanOccurrence)? include,
  }) {
    if (limit <= 0) return [];
    return _occurrences(
      _planDay(from),
      DateTime(9999, 12, 31),
      notificationLimit: limit,
      include: include,
    );
  }

  List<PlanOccurrence> _occurrences(
    DateTime first,
    DateTime last, {
    int? id,
    int? notificationLimit,
    bool Function(PlanOccurrence)? include,
  }) {
    if (last.isBefore(first)) return [];
    final from = JournalStore._key(first), to = JournalStore._key(last);
    final whereId = id == null ? '' : ' AND plan_id = ?';
    final colors = _hasPlanColors;
    final schedules = _db.select(
      '''
      SELECT s.*${_colorColumn(colors)}, CASE WHEN s.repeat_unit <> 'once' THEN 1 ELSE EXISTS (
        SELECT 1 FROM plan_schedules AS h
        WHERE h.plan_id = s.plan_id AND h.repeat_unit <> 'once'
      ) END AS note_occurrences
      FROM plan_schedules AS s WHERE start <= ?
        AND (through_day IS NULL OR through_day >= ?)$whereId
      ORDER BY plan_id, start
    ''',
      [to, from, ?id],
    );
    if (schedules.isEmpty) return [];
    final changes = _db.select(
      'SELECT *${_colorColumn(colors, single: true)} FROM plan_days WHERE day BETWEEN ? AND ?$whereId ORDER BY day',
      [from, to, ?id],
    );
    final overrides = <(int, String), Row>{};
    final enabledDays = <int, List<DateTime>>{};
    for (final row in changes) {
      final planId = row['plan_id'] as int;
      final day = row['day'] as String;
      overrides[(planId, day)] = row;
      if (notificationLimit != null && row['notify_before'] != null) {
        (enabledDays[planId] ??= []).add(DateTime.parse(day));
      }
    }
    final result = <PlanOccurrence>[];
    int? current;
    var count = 0;
    for (final row in schedules) {
      final planId = row['plan_id'] as int;
      if (current != planId) {
        current = planId;
        count = 0;
      }
      if (count == notificationLimit) continue;
      final overridesOnly =
          notificationLimit != null && row['notify_before'] == null;
      if (overridesOnly && !enabledDays.containsKey(planId)) continue;
      final series = PlanDraft._read(row);
      final through = row['through_day'] as String?;
      final end = through == null || through.compareTo(to) >= 0
          ? last
          : DateTime.parse(through);
      // An unbounded silent series may have a single enabled date years
      // later. Look at its overrides instead of expanding the entire series.
      final dates = overridesOnly
          ? enabledDays[planId]!.where(
              (day) =>
                  !day.isBefore(series.start) &&
                  !day.isAfter(end) &&
                  series.rule.matches(series.start, day),
            )
          : series.rule.datesBetween(series.start, first, end);
      for (final day in dates) {
        final change = overrides[(planId, JournalStore._key(day))];
        if (change?['skipped'] == 1) continue;
        final done = change?['done'] == 1;
        final plan = change?['title'] == null
            ? series
            : PlanDraft._read(change!, series);
        if (notificationLimit != null && (done || plan.notifyBefore == null)) {
          continue;
        }
        final item = PlanOccurrence._(
          planId,
          day,
          series,
          plan,
          done,
          row['note_occurrences'] == 1,
        );
        if (include != null && !include(item)) continue;
        result.add(item);
        if (++count == notificationLimit) break;
      }
    }
    return result..sort((a, b) {
      final date = a.date.compareTo(b.date);
      if (date != 0) return date;
      final time = a.plan.minutes.compareTo(b.plan.minutes);
      return time == 0 ? a.id.compareTo(b.id) : time;
    });
  }

  /// Open dates of an unsaved edit. As in [updatePlan], a series edit
  /// replaces the selected exception but retains matching later exceptions.
  Iterable<(DateTime, PlanDraft)> previewPlan(
    PlanDraft draft,
    DateTime from, {
    PlanOccurrence? item,
    bool onlyThis = false,
  }) sync* {
    final first = _planDay(from);
    if (item != null && onlyThis && item.series.repeating) {
      if (!item.done && !item.date.isBefore(first)) yield (item.date, draft);
      return;
    }

    final last = draft.rule.lastDate(draft.start) ?? DateTime(9999, 12, 31);
    if (first.isAfter(last)) return;
    final changes = <String, Row>{};
    DateTime? completed;
    if (item != null) {
      if (item.done) {
        completed = item.series.repeating ? item.date : draft.firstDate;
      }
      final rows = _db.select(
        'SELECT *${_colorColumn(_hasPlanColors, single: true)} FROM plan_days WHERE plan_id = ? AND day > ? AND day BETWEEN ? AND ?',
        [
          item.id,
          JournalStore._key(item.date),
          JournalStore._key(first),
          JournalStore._key(last),
        ],
      );
      for (final row in rows) {
        changes[row['day'] as String] = row;
      }
    }
    for (final day in draft.rule.datesBetween(draft.start, first, last)) {
      if (day == completed) continue;
      final change = changes[JournalStore._key(day)];
      if (change?['done'] == 1 || change?['skipped'] == 1) continue;
      yield (
        day,
        change?['title'] == null ? draft : PlanDraft._read(change!, draft),
      );
    }
  }

  DateTime? nextPlanDate(PlanOccurrence item, {bool openOnly = false}) {
    final after = JournalStore._key(item.date);
    final schedules = _db.select(
      '''
      SELECT * FROM plan_schedules WHERE plan_id = ?
        AND (through_day IS NULL OR through_day > ?) ORDER BY start
    ''',
      [item.id, after],
    );
    if (schedules.isEmpty) return null;
    final excluded = _db
        .select(
          'SELECT day FROM plan_days WHERE plan_id = ? AND day > ? '
          'AND (skipped = 1 OR (done = 1 AND ?))',
          [item.id, after, openOnly ? 1 : 0],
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
        if (!excluded.contains(day)) return next;
      }
    }
    return null;
  }

  PlanOccurrence _currentPlan(PlanOccurrence item) =>
      _occurrences(item.date, item.date, id: item.id).singleOrNull ??
      (throw StateError('This occurrence no longer exists'));

  void setPlanDone(PlanOccurrence item, bool done, {DateTime? now}) {
    var changed = false;
    _transaction(() {
      final current = _currentPlan(item);
      if (current.done == done) return;
      changed = true;
      final key = JournalStore._key(item.date);
      if (done) _pausePlanWork(item.id, key, now ?? DateTime.now());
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
    if (changed) _workRevision.value++;
  }

  bool _affectsNoteTasks(PlanOccurrence current, bool onlyThis) {
    final operator = onlyThis && current.series.repeating ? '=' : '>=';
    return _db.select(
      'SELECT 1 FROM note_tasks WHERE plan_id = ? '
      'AND (occurrence_day IS NULL OR occurrence_day $operator ?) LIMIT 1',
      [current.id, JournalStore._key(current.date)],
    ).isNotEmpty;
  }

  void updatePlan(
    PlanOccurrence item,
    PlanDraft draft, {
    required bool onlyThis,
  }) {
    late bool linked;
    _transaction(() {
      final current = _currentPlan(item);
      linked = _affectsNoteTasks(current, onlyThis);
      _checkDraft(draft, current);
      final key = JournalStore._key(item.date);
      if (onlyThis && current.series.repeating) {
        _db.execute(
          '''
          INSERT INTO plan_days(plan_id, day, title, minutes, area_id, notify_before)
          VALUES (?, ?, ?, ?, ?, ?)
          ON CONFLICT(plan_id, day) DO UPDATE SET
            title = excluded.title, minutes = excluded.minutes,
            area_id = excluded.area_id, notify_before = excluded.notify_before
        ''',
          [
            item.id,
            key,
            draft.title,
            draft.minutes,
            draft.areaId,
            draft.notifyBefore,
          ],
        );
        _writePlanColor(item.id, key, draft.color, single: true);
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
      _reconcilePlanWork(current, draft);
      if (linked) _reconcileNoteOccurrences(current, draft);
      // Keep later completions, skips and individual edits only on matching dates.
      final exceptions = _db.select(
        'SELECT day, skipped FROM plan_days WHERE plan_id = ? AND day >= ?',
        [item.id, key],
      );
      for (final row in exceptions) {
        final day = row['day'] as String;
        if (day == key ||
            (!draft.repeating && row['skipped'] == 1) ||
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
    if (linked) _noteTasksRevision.value++;
    _workRevision.value++;
  }

  void removePlan(PlanOccurrence item, {required bool onlyThis}) {
    late bool linked;
    _transaction(() {
      final current = _currentPlan(item);
      linked = _affectsNoteTasks(current, onlyThis);
      final key = JournalStore._key(item.date);
      final args = [item.id, key];
      final oneOccurrence = onlyThis && current.series.repeating;
      _removePlanWork(item.id, key, onward: !oneOccurrence);
      if (oneOccurrence) {
        _db.execute(
          'INSERT OR REPLACE INTO plan_days(plan_id, day, skipped) VALUES (?, ?, 1)',
          args,
        );
        _db.execute(
          'DELETE FROM note_tasks WHERE plan_id = ? AND occurrence_day = ?',
          args,
        );
        return;
      }
      _cutSeries(current);
      _db.execute('DELETE FROM plan_days WHERE plan_id = ? AND day >= ?', args);
      _db.execute(
        'DELETE FROM note_tasks WHERE plan_id = ? AND occurrence_day >= ?',
        args,
      );
      _db.execute(
        '''
        DELETE FROM plans WHERE id = ? AND NOT EXISTS (
          SELECT 1 FROM plan_schedules WHERE plan_id = plans.id
        )
      ''',
        [item.id],
      );
    });
    if (linked) _noteTasksRevision.value++;
    _workRevision.value++;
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
