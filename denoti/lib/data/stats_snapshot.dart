part of 'journal_store.dart';

/// A local, read-only projection. Days without measurements are absent, never
/// filled with artificial zeroes. Dates are civil dates, including across DST.
final class StatsSnapshot {
  StatsSnapshot._({
    required this.first,
    required this.last,
    required this.areaIds,
    required this.areas,
    required this.totals,
    required this.days,
    required this.byArea,
    required this.dailyAreas,
    required this.goalProgress,
    required this.forExport,
    required this.previous,
  });

  final DateTime first, last;
  int get dayCount => dayDistance(first, last) + 1;

  /// Empty means all areas, including tasks without an assigned area.
  final Set<String> areaIds;
  final List<Area> areas;
  final StatsTotals totals;
  final Map<DateTime, StatsTotals> days;
  final Map<String, StatsTotals> byArea;
  final Map<DateTime, Map<String, StatsTotals>> dailyAreas;
  final List<StatsGoal> goalProgress;
  final StatsSnapshot? previous;

  /// Only this projection is suitable for building a report. IDs are for
  /// lookup only, never for display or serialization.
  final bool forExport;
}

final class StatsGoal {
  const StatsGoal._({
    required this.areaId,
    required this.monday,
    required this.name,
    required this.target,
    required this.progress,
    required this.minimum,
  });

  final String areaId, name;
  final DateTime monday;
  final int target, progress, minimum;
  bool get complete => progress >= target;
}

/// Yes/no answers contribute 1 or 0. A missing response does not contribute.
final class StatsField {
  StatsField._();

  double _total = 0;
  int _count = 0;
  double get total => _total;
  int get count => _count;
  double get average => _total / _count;

  void _add(num value) {
    _total += value;
    _count++;
  }
}

final class StatsTotals {
  StatsTotals._();

  int _tasks = 0, _done = 0, _goals = 0, _achieved = 0;
  int _entries = 0, _activeDays = 0, _notes = 0, _walks = 0;
  int _togetherDays = 0, _difficultDays = 0, _timerSessions = 0;
  int? _counter;
  Duration _timer = Duration.zero;
  double? _minSleep, _maxSleep;
  StatsField? _ratings,
      _focus,
      _meetings,
      _sleep,
      _distance,
      _activity,
      _together;
  final _fields = <AreaField, StatsField>{};

  int? get counter => _counter;
  int get tasks => _tasks;
  int get done => _done;
  int get goals => _goals;
  int get achieved => _achieved;
  int get entries => _entries;
  int get activeDays => _activeDays;
  int get notes => _notes;
  int get walks => _walks;
  int get togetherDays => _togetherDays;
  int get difficultDays => _difficultDays;
  Duration get timer => _timer;
  int get timerSessions => _timerSessions;

  /// Mood for all areas, points/faces for a single area. Never average hearts
  /// or combine different areas' scales under a multiple-area filter.
  double? get rating => _ratings?.average;
  int get ratedDays => _ratings?.count ?? 0;

  /// Focus and sleep are in hours. Activity and time together are in minutes.
  double? get focus => _focus?.total;
  double? get sleep => _sleep?.average;
  double? get minSleep => _minSleep;
  double? get maxSleep => _maxSleep;
  double? get activity => _activity?.total;
  double? get together => _together?.total;
  double? get distance => _distance?.total;
  int? get meetings => _meetings?.total.toInt();
  int get focusDays => _focus?.count ?? 0;
  int get sleepDays => _sleep?.count ?? 0;
  int get activityDays => _activity?.count ?? 0;
  int get togetherTimeDays => _together?.count ?? 0;
  int get distanceDays => _distance?.count ?? 0;
  int get meetingDays => _meetings?.count ?? 0;
  Map<AreaField, StatsField> get fields => UnmodifiableMapView(_fields);

  void _duration(String id, num duration) {
    if (id == 'sport') {
      (_activity ??= StatsField._())._add(duration);
    } else if (id == 'sleep') {
      (_sleep ??= StatsField._())._add(duration);
      if (_minSleep == null || duration < _minSleep!) {
        _minSleep = duration.toDouble();
      }
      if (_maxSleep == null || duration > _maxSleep!) {
        _maxSleep = duration.toDouble();
      }
    }
  }

  void _measurement(String id, AreaField field, double value, bool forExport) {
    if (!forExport) (_fields[field] ??= StatsField._())._add(value);
    if (field.kind != AreaFieldKind.number ||
        field.name.isNotEmpty ||
        field.unit.isNotEmpty) {
      return;
    }
    switch ((id, field.id)) {
      case ('work', 'focus'):
        (_focus ??= StatsField._())._add(value);
      case ('work', 'meetings'):
        (_meetings ??= StatsField._())._add(value);
      case ('sport', 'distance'):
        (_distance ??= StatsField._())._add(value);
      case ('love', 'together'):
        (_together ??= StatsField._())._add(value);
    }
  }
}

bool _inStatsArea(Set<String> ids, String? id) =>
    id != 'cycle' && (ids.isEmpty || ids.contains(id));

extension JournalStatistics on JournalStore {
  /// Read titles locally only when a day is opened. Keep snapshots anonymous.
  Iterable<PlanOccurrence> statsTasksOn(
    DateTime day, {
    required Set<String> areaIds,
  }) => plansBetween(
    day,
    day,
  ).where((item) => _inStatsArea(areaIds, item.plan.areaId));

  /// Only an explicit counter selection can extend the period to counter-only dates.
  DateTime firstStatsDay(DateTime today, {bool includeCounter = false}) {
    final counts = includeCounter && trackerSettings.counter;
    final day =
        _db
                .select(
                  '''
      SELECT MIN(day) AS day FROM (
        SELECT MIN(day) AS day FROM entries
        UNION ALL SELECT MIN(start) FROM plan_schedules
        UNION ALL SELECT MIN(day) FROM note_days
        UNION ALL SELECT MIN(day) FROM work_timers
        UNION ALL SELECT MIN(monday) FROM goal_versions
        ${counts ? 'UNION ALL SELECT MIN(day) FROM tracking WHERE count>0' : ''}
      ) WHERE day <= ?
    ''',
                  [JournalStore._key(today)],
                )
                .single['day']
            as String?;
    return day == null ? _planDay(today) : DateTime.parse(day);
  }

  /// Both intervals and all metrics use the same database revision and clock.
  /// Health maps contain confirmed, local measurements keyed by civil day.
  /// Walks are a subset of sport. Reports only use the original journal.
  /// Export snapshots omit notes unless anonymous counts are requested.
  StatsSnapshot statsSnapshot(
    DateTime first,
    DateTime last, {
    Set<String> areaIds = const {},
    bool compare = false,
    bool forExport = false,
    bool includeNoteCounts = false,
    bool includeCounter = false,
    Map<DateTime, Duration> healthSleep = const {},
    Map<DateTime, Duration> healthSport = const {},
    Map<DateTime, Duration> healthWalks = const {},
    DateTime? now,
  }) {
    first = _planDay(first);
    last = _planDay(last);
    if (first.isAfter(last) || first.year < 1 || last.year > 9999) {
      throw ArgumentError('Invalid statistics interval');
    }
    final clock = now ?? DateTime.now();
    final selected = Set<String>.unmodifiable(areaIds);
    StatsSnapshot read() {
      final counter =
          !forExport &&
          includeCounter &&
          _inStatsArea(selected, 'love') &&
          trackerSettings.counter;
      final areas = historyAreas().where(
        (a) => selected.isEmpty || selected.contains(a.id),
      );
      final available = List<Area>.unmodifiable(
        forExport ? areas.map((a) => Area(id: a.id, scale: a.scale)) : areas,
      );
      // Archived definitions can retain their old visibility in historyAreas.
      final visible = <String>{
        if (!forExport && (healthSleep.isNotEmpty || healthSport.isNotEmpty))
          for (final area in listAreas())
            if (area.visible && _inStatsArea(selected, area.id)) area.id,
      };
      final _HealthMeasurements health = (
        sleep: visible.contains('sleep') ? healthSleep : const {},
        sport: visible.contains('sport') ? healthSport : const {},
        walks: visible.contains('sport') ? healthWalks : const {},
      );
      StatsSnapshot period(
        DateTime start,
        DateTime end, [
        StatsSnapshot? previous,
      ]) => _StatsReader(
        this,
        start,
        end,
        selected,
        clock,
        forExport,
        !forExport || includeNoteCounts,
        counter,
        health,
      ).read(available, previous);
      final prior = _planDay(first, -dayDistance(first, last) - 1);
      return period(
        first,
        last,
        compare && prior.year >= 1 ? period(prior, _planDay(first, -1)) : null,
      );
    }

    return _db.autocommit ? readSnapshot(read) : read();
  }
}

typedef _HealthMeasurements = ({
  Map<DateTime, Duration> sleep,
  Map<DateTime, Duration> sport,
  Map<DateTime, Duration> walks,
});

typedef _StatsPair = ({StatsTotals day, StatsTotals period, bool area});

/// Each accepted event updates its day and range, both overall and per area.
/// Cycle, attachments, drafts and application usage are never read.
final class _StatsReader {
  _StatsReader(
    this.store,
    this.first,
    this.last,
    this.ids,
    this.now,
    this.forExport,
    this.includeNoteCounts,
    this.includeCounter,
    this.health,
  );

  final JournalStore store;
  final DateTime first, last, now;
  final Set<String> ids;
  final bool forExport, includeNoteCounts, includeCounter;
  final _HealthMeasurements health;
  final totals = StatsTotals._();
  final days = SplayTreeMap<DateTime, StatsTotals>();
  final byArea = <String, StatsTotals>{};
  final dailyAreas = SplayTreeMap<DateTime, Map<String, StatsTotals>>();
  final goals = <StatsGoal>[];
  late final bounds = [JournalStore._key(first), JournalStore._key(last)];

  bool _accept(String? id) => _inStatsArea(ids, id);

  Iterable<_StatsPair> _buckets(DateTime date, String? id) sync* {
    yield (
      day: days.putIfAbsent(date, StatsTotals._),
      period: totals,
      area: false,
    );
    if (id != null) {
      yield (
        day: (dailyAreas[date] ??= {}).putIfAbsent(id, StatsTotals._),
        period: byArea.putIfAbsent(id, StatsTotals._),
        area: true,
      );
    }
  }

  StatsSnapshot read(List<Area> areas, StatsSnapshot? previous) {
    for (final area in areas) {
      byArea[area.id] = StatsTotals._();
    }
    _journal();
    if (includeCounter) {
      totals._counter = 0;
      for (final row in store._db.select(
        'SELECT day, count FROM tracking WHERE day BETWEEN ? AND ? AND count>0',
        bounds,
      )) {
        final date = DateTime.parse(row['day'] as String);
        final amount = row['count'] as int;
        for (final bucket in _buckets(date, 'love')) {
          bucket.day._counter = amount;
          bucket.period._counter = (bucket.period._counter ?? 0) + amount;
        }
      }
    }
    _plansAndTimers();
    _weeklyGoals();
    if (includeNoteCounts) _linkedNotes();
    void count(StatsTotals day, StatsTotals total) {
      total._entries += day.entries;
      if (day.entries + day.tasks + day.timerSessions + day.notes > 0 ||
          day.sleep != null ||
          day.activity != null ||
          day.counter != null) {
        day._activeDays = 1;
        total._activeDays++;
      }
    }

    for (final day in days.values) {
      count(day, totals);
    }
    for (final records in dailyAreas.values) {
      records.forEach((id, day) => count(day, byArea[id]!));
    }
    return StatsSnapshot._(
      first: first,
      last: last,
      areaIds: ids,
      areas: areas,
      totals: totals,
      days: UnmodifiableMapView(days),
      byArea: UnmodifiableMapView(byArea),
      dailyAreas: Map.unmodifiable(
        dailyAreas.map(
          (day, records) => MapEntry(day, UnmodifiableMapView(records)),
        ),
      ),
      goalProgress: List.unmodifiable(goals),
      forExport: forExport,
      previous: previous,
    );
  }

  void _journal() {
    if (ids.isEmpty) {
      final note = includeNoteCounts ? '($_hasNoteText)' : '0';
      for (final row in store._db.select('''
        SELECT day, mood, $note AS has_note FROM entries WHERE day BETWEEN ? AND ?
      ''', bounds)) {
        final mood = row['mood'] as int?;
        if (forExport && mood == null && row['has_note'] != 1) continue;
        final date = DateTime.parse(row['day'] as String);
        final day = days.putIfAbsent(date, StatsTotals._).._entries = 1;
        for (final target in [day, totals]) {
          if (mood != null) (target._ratings ??= StatsField._())._add(mood);
          if (row['has_note'] == 1) target._notes++;
        }
      }
    }

    // Use the original definitions from each answer. Renamed fields and units
    // stay separate, and the text of an answer never enters StatsTotals.
    final entries = store.readAreasBetween(first, last);
    for (final record in entries.entries) {
      for (final area in record.value.entries) {
        final id = area.key, entry = area.value;
        if (!_accept(id) || entry.isEmpty) continue;
        final hearts = entry.scale == AreaScale.hearts;
        final private = forExport && id == 'love';
        if (private && (!hearts || entry.rating == null)) continue;
        final values = <AreaField, double>{};
        if (!private) {
          for (final answer in entry.allAnswers) {
            final field = answer.field;
            if (field.kind == AreaFieldKind.text || !answer.valid) continue;
            if (forExport &&
                !(field.kind == AreaFieldKind.number &&
                    field.name.isEmpty &&
                    field.unit.isEmpty &&
                    ((id == 'work' &&
                            (field.id == 'focus' || field.id == 'meetings')) ||
                        (id == 'sport' && field.id == 'distance')))) {
              continue;
            }
            values[field] = field.kind == AreaFieldKind.yesNo
                ? (answer.value == 'yes' ? 1 : 0)
                : double.parse(answer.value.replaceAll(',', '.'));
          }
        }
        final hasNote =
            includeNoteCounts && !private && entry.note.trim().isNotEmpty;
        if (forExport &&
            !hasNote &&
            entry.rating == null &&
            entry.duration == null &&
            !entry.walk &&
            values.isEmpty) {
          continue;
        }
        for (final bucket in _buckets(record.key, id)) {
          bucket.day._entries = 1;
          for (final target in [bucket.day, bucket.period]) {
            if (entry.rating case final score?) {
              if (hearts && (bucket.area || id == 'love' || ids.length == 1)) {
                if (score == 2) {
                  target._togetherDays++;
                } else {
                  target._difficultDays++;
                }
              } else if (!hearts && (bucket.area || ids.length == 1)) {
                (target._ratings ??= StatsField._())._add(score);
              }
            }
            if (private) continue;
            if (hasNote) target._notes++;
            values.forEach(
              (field, value) =>
                  target._measurement(id, field, value, forExport),
            );
          }
        }
      }
    }
    _goalEntries = entries;
    _durations('sleep', health.sleep);
    _durations('sport', health.sport);
  }

  // Combine once per day before aggregation. Goals keep the original entries.
  void _durations(String id, Map<DateTime, Duration> imported) {
    if (!_accept(id)) return;
    final dates = imported.isEmpty
        ? _goalEntries.keys
        : {..._goalEntries.keys, ...imported.keys};
    for (final date in dates) {
      if (date.isBefore(first) || date.isAfter(last)) continue;
      final entry = _goalEntries[date]?[id];
      num? duration = entry?.duration;
      var walk = entry?.walk ?? false;
      final sample = imported[date];
      if (sample != null && sample > Duration.zero) {
        if (id == 'sleep') {
          duration = sample.inMicroseconds / Duration.microsecondsPerHour;
        } else {
          duration =
              (duration ?? 0) +
              sample.inMicroseconds / Duration.microsecondsPerMinute;
          walk |= (health.walks[date] ?? Duration.zero) > Duration.zero;
        }
      }
      if (duration == null && !walk) continue;
      for (final bucket in _buckets(date, id)) {
        for (final target in [bucket.day, bucket.period]) {
          if (duration != null) target._duration(id, duration);
          if (walk) target._walks++;
        }
      }
    }
  }

  late final Map<DateTime, Map<String, AreaEntry>> _goalEntries;

  void _plansAndTimers() {
    // Attribute task and subtask timers to the occurrence's effective area,
    // including single-date changes to a repeating schedule.
    final timers = <(DateTime, int), List<Duration>>{};
    void addTime(DateTime day, String? id, Duration elapsed) {
      for (final bucket in _buckets(day, id)) {
        for (final target in [bucket.day, bucket.period]) {
          target._timer += elapsed;
          target._timerSessions++;
        }
      }
    }

    for (final row in store._db.select('''
      SELECT t.*, s.day AS sub_day, s.plan_id AS sub_plan FROM work_timers t
      LEFT JOIN plan_subtasks s ON s.id = t.subtask_id
      WHERE COALESCE(t.day, s.day) BETWEEN ? AND ?
    ''', bounds)) {
      final timer = WorkTimer._read(row);
      final day = timer.target.day ?? DateTime.parse(row['sub_day'] as String);
      final elapsed = timer.elapsed(now);
      if (timer.target.areaId case final id?) {
        if (_accept(id) && !(forExport && id == 'love')) {
          addTime(day, id, elapsed);
        }
      } else {
        final plan = timer.target.planId ?? row['sub_plan'] as int;
        (timers[(day, plan)] ??= []).add(elapsed);
      }
    }
    for (final item in store.plansBetween(first, last)) {
      final id = item.plan.areaId;
      if (!_accept(id) || (forExport && id == 'love')) continue;
      for (final bucket in _buckets(item.date, id)) {
        for (final target in [bucket.day, bucket.period]) {
          target._tasks++;
          if (item.done) target._done++;
        }
      }
      for (final elapsed
          in timers[(item.date, item.id)] ?? const <Duration>[]) {
        addTime(item.date, id, elapsed);
      }
    }
  }

  // A version is effective from its Monday until the next version or stop.
  // Count each applicable goal once per week, with day rows showing progress
  // through that date. Partial weeks never borrow entries outside the filter.
  void _weeklyGoals() {
    final public = forExport ? 'AND $_publicGoal' : '';
    final rows = store._db.select('''
      SELECT v.*, v.name AS goal_name, g.stop_monday, (
        SELECT MIN(n.monday) FROM goal_versions n
        WHERE n.goal_id = v.goal_id AND n.monday > v.monday
      ) AS next_monday
      FROM goal_versions v JOIN goals g ON g.id=v.goal_id
      WHERE v.monday <= ?2 AND (g.stop_monday IS NULL OR g.stop_monday > ?1)
        $public
      ORDER BY v.monday, v.goal_id
    ''', bounds);
    final start = DayGoal.monday(first);
    for (final row in rows) {
      final rule = GoalRule._read(row);
      final id = rule.areaId;
      if (!_accept(id)) continue;
      final from = DateTime.parse(row['monday'] as String);
      var until = last;
      for (final value in [row['next_monday'], row['stop_monday']]) {
        if (value == null) continue;
        final end = _planDay(DateTime.parse(value as String), -1);
        if (end.isBefore(until)) until = end;
      }
      for (
        var monday = from.isAfter(start) ? from : start;
        !monday.isAfter(until);
        monday = _planDay(monday, 7)
      ) {
        var progress = 0;
        for (var i = 0; i < 7; i++) {
          final day = _planDay(monday, i);
          if (day.isBefore(first) || day.isAfter(until)) continue;
          final entry = _goalEntries[day]?[id];
          if (entry != null && rule._matches(entry)) progress++;
          for (final bucket in _buckets(day, id)) {
            bucket.day._goals++;
            if (progress >= rule.target) bucket.day._achieved++;
          }
        }
        for (final target in [totals, byArea[id]!]) {
          target._goals++;
          if (progress >= rule.target) target._achieved++;
        }
        if (!forExport) {
          goals.add(
            StatsGoal._(
              areaId: id,
              monday: monday,
              name: rule.name,
              target: rule.target,
              progress: progress,
              minimum: rule.minimum,
            ),
          );
        }
      }
    }
  }

  void _linkedNotes() {
    // A note can have several dates and several areas. Count it once in
    // each applicable day, and only once in the range.
    // Exclude the whole note if another link or a task version is private.
    const publicNotes = '''
      AND NOT EXISTS (
        SELECT 1 FROM note_areas p
        WHERE p.note_id = d.note_id AND p.area_id IN ('love', 'cycle')
      )
      AND d.note_id NOT IN (
        SELECT t.note_id FROM note_tasks t WHERE t.plan_id IN (
          SELECT plan_id FROM plan_schedules WHERE area_id IN ('love', 'cycle')
          UNION ALL SELECT plan_id FROM plan_days WHERE area_id IN ('love', 'cycle')
        )
      )
    ''';
    final seen = <(int, String?)>{};
    final seenOnDay = <(int, String?)>{};
    DateTime? previous;
    for (final row in store._db.select('''
      SELECT d.day, d.note_id, a.area_id FROM note_days d
      LEFT JOIN note_areas a ON a.note_id = d.note_id
      WHERE d.day BETWEEN ? AND ?
      ${forExport ? publicNotes : ''}
      ORDER BY d.day
    ''', bounds)) {
      final id = row['area_id'] as String?;
      if (!_accept(id)) continue;
      final day = DateTime.parse(row['day'] as String);
      if (previous != day) seenOnDay.clear();
      previous = day;
      final note = row['note_id'] as int;
      for (final bucket in _buckets(day, id)) {
        final key = (note, bucket.area ? id : null);
        if (seenOnDay.add(key)) bucket.day._notes++;
        if (seen.add(key)) bucket.period._notes++;
      }
    }
  }
}
