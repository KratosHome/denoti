part of 'journal_store.dart';

// Occurrences are normally computed from a rule, without a plan_days row.
// The day here is the occurrence's calendar date, independent of the clock.
const _workSchema = '''
  CREATE TABLE plan_subtasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
    day TEXT NOT NULL,
    title TEXT NOT NULL CHECK (length(trim(title)) > 0),
    details TEXT NOT NULL
  );
  CREATE INDEX subtasks_by_date ON plan_subtasks(plan_id, day);

  CREATE TABLE work_timers (
    area_id TEXT REFERENCES areas(id) ON DELETE CASCADE CHECK (area_id <> 'cycle'),
    plan_id INTEGER REFERENCES plans(id) ON DELETE CASCADE,
    subtask_id INTEGER UNIQUE REFERENCES plan_subtasks(id) ON DELETE CASCADE,
    day TEXT,
    elapsed_us INTEGER NOT NULL CHECK (elapsed_us >= 0),
    started_us INTEGER,
    ends_us INTEGER,
    notify INTEGER NOT NULL CHECK (notify IN (0,1)),
    sound TEXT NOT NULL DEFAULT 'system' REFERENCES notification_sounds(id) ON DELETE SET DEFAULT,
    UNIQUE (area_id, day),
    UNIQUE (plan_id, day),
    CHECK ((area_id IS NOT NULL) + (plan_id IS NOT NULL) + (subtask_id IS NOT NULL) = 1),
    CHECK ((day IS NULL) = (subtask_id IS NOT NULL)),
    CHECK (ends_us IS NULL OR (started_us IS NOT NULL AND ends_us > started_us)),
    CHECK (notify = 0 OR ends_us IS NOT NULL)
  );
  CREATE INDEX work_notifications ON work_timers(ends_us) WHERE notify = 1;
''';

final class WorkTarget {
  WorkTarget.area(String id, DateTime date)
    : this._(areaId: id, day: _planDay(date));

  WorkTarget.plan(int id, DateTime date)
    : this._(planId: id, day: _planDay(date));

  const WorkTarget.subtask(int id) : this._(subtaskId: id);

  const WorkTarget._({this.areaId, this.planId, this.day, this.subtaskId});

  final String? areaId;
  final int? planId;
  final DateTime? day;
  final int? subtaskId;

  String? get _date => day == null ? null : JournalStore._key(day!);

  String get key => subtaskId != null
      ? 'subtask:$subtaskId'
      : areaId != null
      ? 'area:$areaId:$_date'
      : 'plan:$planId:$_date';

  String get _where => subtaskId != null
      ? 'subtask_id = ?'
      : areaId != null
      ? 'area_id = ? AND day = ?'
      : 'plan_id = ? AND day = ?';

  List<Object> get _args => [subtaskId ?? areaId ?? planId!, ?_date];

  @override
  bool operator ==(Object other) =>
      other is WorkTarget &&
      areaId == other.areaId &&
      planId == other.planId &&
      day == other.day &&
      subtaskId == other.subtaskId;

  @override
  int get hashCode => Object.hash(areaId, planId, day, subtaskId);
}

final class PlanSubtask {
  PlanSubtask._read(Row row)
    : id = row['id'] as int,
      planId = row['plan_id'] as int,
      day = DateTime.parse(row['day'] as String),
      title = row['title'] as String,
      details = row['details'] as String;

  static const maxTitleLength = PlanDraft.maxTitleLength;
  static const maxDetailsLength = 4000;

  final int id;
  final int planId;
  final DateTime day;
  final String title;
  final String details;
}

final class WorkTimer {
  WorkTimer._read(Row row)
    : target = WorkTarget._(
        areaId: row['area_id'] as String?,
        planId: row['plan_id'] as int?,
        subtaskId: row['subtask_id'] as int?,
        day: row['day'] == null ? null : DateTime.parse(row['day'] as String),
      ),
      _elapsed = Duration(microseconds: row['elapsed_us'] as int),
      startedAt = _instant(row['started_us'] as int?),
      endsAt = _instant(row['ends_us'] as int?),
      notify = row['notify'] == 1,
      sound = row['sound'] as String;

  static DateTime? _instant(int? us) =>
      us == null ? null : DateTime.fromMicrosecondsSinceEpoch(us);

  final WorkTarget target;
  final Duration _elapsed;
  Duration get accumulated => _elapsed;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final bool notify;
  final String sound;

  bool expiredAt(DateTime now) => endsAt != null && !now.isBefore(endsAt!);
  bool runningAt(DateTime now) => startedAt != null && !expiredAt(now);

  // The deadline caps this interval, even when the app was stopped at expiry.
  Duration elapsed(DateTime now) {
    final start = startedAt;
    if (start == null) return _elapsed;
    final end = expiredAt(now) ? endsAt! : now;
    return end.isAfter(start) ? _elapsed + end.difference(start) : _elapsed;
  }
}

typedef PlanTimerInterval = ({int planId, int from, int? to});

/// Read-only data shared by the cards mounted across the first two day frames.
/// Actions still read the live store, as do clocks after a work revision.
final class DayWorkSnapshot {
  DayWorkSnapshot.read(this._store, this._day, Iterable<int> planIds)
    : _revision = _store.workRevision.value {
    final date = JournalStore._key(_day);
    final db = _store._db;
    if (_store._hasAreaClosures) {
      for (final row in db.select(
        'SELECT area_id FROM area_closures WHERE day = ?',
        [date],
      )) {
        _closed.add(row['area_id'] as String);
      }
    }
    void readTimers(String where, List<Object> args) {
      for (final row in db.select(
        'SELECT * FROM work_timers WHERE $where',
        args,
      )) {
        final timer = WorkTimer._read(row);
        _timers[timer.target] = timer;
      }
    }

    readTimers(
      'day = ? AND area_id IN (SELECT id FROM areas WHERE removed = 0 AND visible = 1)',
      [date],
    );
    // Bound the parameter count even for large imported schedules.
    final ids = planIds.toList();
    for (var offset = 0; offset < ids.length; offset += 400) {
      final batch = ids.skip(offset).take(400).toList();
      final filter =
          "day = ? AND plan_id IN (${batch.map((_) => '?').join(',')})";
      final args = [date, ...batch];
      readTimers(filter, args);
      final rows = db.select(
        'SELECT * FROM plan_subtasks WHERE $filter ORDER BY id',
        args,
      );
      if (rows.isEmpty) continue;
      for (final row in rows) {
        final task = PlanSubtask._read(row);
        (_subtasks[task.planId] ??= []).add(task);
      }
      readTimers(
        'subtask_id IN (SELECT id FROM plan_subtasks WHERE $filter)',
        args,
      );
    }
  }

  final JournalStore _store;
  final DateTime _day;
  final int _revision;
  final _closed = <String>{};
  final _timers = <WorkTarget, WorkTimer>{};
  final _subtasks = <int, List<PlanSubtask>>{};

  // Subtask targets are uniquely identified by ID and have no day.
  bool matches(JournalStore store, DateTime? day) =>
      identical(_store, store) &&
      _revision == store.workRevision.value &&
      (day == null ||
          (_day.year == day.year &&
              _day.month == day.month &&
              _day.day == day.day));

  bool isClosed(String id) => _closed.contains(id);
  WorkTimer? timer(WorkTarget target) => _timers[target];
  List<PlanSubtask> subtasks(int id) {
    final items = _subtasks[id];
    return items == null ? const [] : UnmodifiableListView(items);
  }
}

extension WorkStore on JournalStore {
  List<PlanTimerInterval> runningPlanTimers(DateTime now) => [
    for (final row in _db.select(
      '''
      SELECT coalesce(t.plan_id, s.plan_id) AS plan_id,
             t.started_us / 1000 AS started_ms, t.ends_us / 1000 AS ends_ms
      FROM work_timers t LEFT JOIN plan_subtasks s ON t.subtask_id = s.id
      WHERE t.area_id IS NULL AND t.started_us IS NOT NULL
        AND (t.ends_us IS NULL OR t.ends_us > ?)
      ORDER BY t.rowid
    ''',
      [now.microsecondsSinceEpoch],
    ))
      (
        planId: row['plan_id'] as int,
        from: row['started_ms'] as int,
        to: row['ends_ms'] as int?,
      ),
  ];

  PlanSubtask? subtaskById(int id) {
    final row = _db.select('SELECT * FROM plan_subtasks WHERE id = ?', [
      id,
    ]).singleOrNull;
    return row == null ? null : PlanSubtask._read(row);
  }

  List<PlanSubtask> subtasks(int planId, DateTime day) => [
    for (final row in _db.select(
      'SELECT * FROM plan_subtasks WHERE plan_id = ? AND day = ? ORDER BY id',
      [planId, JournalStore._key(day)],
    ))
      PlanSubtask._read(row),
  ];

  bool _planIsOpen(int planId, DateTime day) {
    final date = _planDay(day);
    return _occurrences(date, date, id: planId).singleOrNull?.done == false;
  }

  PlanOccurrence? _taskOccurrence(WorkTarget target) {
    final child = target.subtaskId == null
        ? null
        : subtaskById(target.subtaskId!);
    final plan = target.planId ?? child?.planId;
    final day = target.day ?? child?.day;
    if (plan == null || day == null) return null;
    return _occurrences(day, day, id: plan).singleOrNull;
  }

  bool _taskIsOpen(WorkTarget target) => _taskOccurrence(target)?.done == false;

  void _checkSubtask(String title, String details) {
    if (title.trim().isEmpty ||
        title.contains('\u0000') ||
        title.trim().characters.length > PlanSubtask.maxTitleLength ||
        details.contains('\u0000') ||
        details.characters.length > PlanSubtask.maxDetailsLength) {
      throw ArgumentError('Invalid subtask title or details');
    }
  }

  int addSubtask(
    int planId,
    DateTime day, {
    required String title,
    String details = '',
  }) {
    _checkSubtask(title, details);
    late int id;
    _transaction(() {
      if (!_planIsOpen(planId, day)) {
        throw StateError('No open task for this date');
      }
      _db.execute(
        'INSERT INTO plan_subtasks(plan_id, day, title, details) VALUES (?, ?, ?, ?)',
        [planId, JournalStore._key(day), title.trim(), details],
      );
      id = _db.lastInsertRowId;
    });
    _workRevision.value++;
    return id;
  }

  void editSubtask(int id, {required String title, String details = ''}) {
    _checkSubtask(title, details);
    _db.execute(
      'UPDATE plan_subtasks SET title = ?, details = ? WHERE id = ?',
      [title.trim(), details, id],
    );
    if (_db.updatedRows == 0) throw StateError('Missing subtask');
    _workRevision.value++;
  }

  void removeSubtask(int id) {
    _db.execute('DELETE FROM plan_subtasks WHERE id = ?', [id]);
    if (_db.updatedRows == 0) throw StateError('Missing subtask');
    _workRevision.value++;
  }

  WorkTimer? workTimer(WorkTarget target) {
    final row = _db
        .select(
          'SELECT * FROM work_timers WHERE ${target._where}',
          target._args,
        )
        .singleOrNull;
    return row == null ? null : WorkTimer._read(row);
  }

  // A custom area ID can itself contain colons. Always split the date last
  // and reject non-canonical IDs and dates instead of normalizing them.
  WorkTimer? workTimerByKey(String key) {
    final suffix = key.lastIndexOf(':');
    if (suffix <= 0) return null;
    final prefix = key.substring(0, suffix);
    final value = key.substring(suffix + 1);
    WorkTarget target;
    if (prefix == 'subtask') {
      final id = int.tryParse(value);
      if (id == null) return null;
      target = WorkTarget.subtask(id);
    } else {
      final day = DateTime.tryParse(value);
      if (day == null) return null;
      if (prefix.startsWith('area:')) {
        target = WorkTarget.area(prefix.substring(5), day);
      } else if (prefix.startsWith('plan:')) {
        final id = int.tryParse(prefix.substring(5));
        if (id == null) return null;
        target = WorkTarget.plan(id, day);
      } else {
        return null;
      }
    }
    if (target.key != key) return null;
    final timer = workTimer(target);
    return timer != null && _canShowTimer(target) ? timer : null;
  }

  bool _canShowTimer(WorkTarget target) {
    if (target.areaId case final id?) {
      return !isAreaClosed(id, target.day!) &&
          _db.select(
            'SELECT 1 FROM areas WHERE id = ? AND visible = 1 AND removed = 0',
            [id],
          ).isNotEmpty;
    }
    return _taskIsOpen(target);
  }

  WorkTimer? activeWorkTimer(DateTime now) {
    for (final row in _db.select(
      '''
      SELECT * FROM work_timers WHERE started_us IS NOT NULL
        AND (ends_us IS NULL OR ends_us > ?)
      ORDER BY started_us DESC, rowid DESC
      ''',
      [now.microsecondsSinceEpoch],
    )) {
      final timer = WorkTimer._read(row);
      if (_canShowTimer(timer.target)) return timer;
    }
    return null;
  }

  WorkTarget? nextWorkTarget(WorkTarget current, DateTime now) {
    final day = _planDay(now.toLocal());
    final date = JournalStore._key(day);
    final visited = <int>{
      if (current.planId != null && current.day == day) current.planId!,
      for (final row in _db.select(
        '''
        SELECT plan_id FROM work_timers WHERE day = ?1 AND plan_id IS NOT NULL
        UNION ALL
        SELECT s.plan_id FROM plan_subtasks s JOIN work_timers t ON t.subtask_id = s.id
        WHERE s.day = ?1
        ''',
        [date],
      ))
        row['plan_id'] as int,
    };
    if (current.subtaskId case final id?) {
      final child = subtaskById(id);
      if (child != null && child.day == day) visited.add(child.planId);
    }
    for (final item in plansBetween(day, day)) {
      if (!item.done && !visited.contains(item.id)) {
        return WorkTarget.plan(item.id, day);
      }
    }
    return null;
  }

  // A Live Activity button can outlive the timer or the queue it displayed.
  // Recheck both under the same write lock as the actual transition.
  bool applyTimerCommand({
    required String action,
    required String key,
    required int? startedUs,
    required int elapsedUs,
    required DateTime now,
    String? nextKey,
  }) {
    var changed = false;
    _transaction(() {
      if (requiresProtection) return;
      final timer = workTimerByKey(key);
      if (timer == null ||
          timer.startedAt?.microsecondsSinceEpoch != startedUs ||
          timer.accumulated.inMicroseconds != elapsedUs ||
          timer.expiredAt(now)) {
        return;
      }
      final active = activeWorkTimer(now);
      if (active != null && active.target != timer.target) return;
      switch (action) {
        case 'pause':
          if (timer.startedAt == null) return;
          _pauseTimer(timer, now);
        case 'resume':
          if (timer.startedAt != null) return;
          _startTimer(timer.target, now, sound: timer.sound);
        case 'next':
          final next = nextWorkTarget(timer.target, now);
          if (next == null || next.key != nextKey) return;
          if (timer.startedAt != null) _pauseTimer(timer, now);
          _startTimer(next, now);
        default:
          return;
      }
      changed = true;
    });
    if (changed) _workRevision.value++;
    return changed;
  }

  List<WorkTimer> pendingWorkTimers(DateTime now) => [
    for (final row in _db.select(
      'SELECT * FROM work_timers WHERE notify = 1 AND ends_us > ? ORDER BY ends_us, rowid',
      [now.microsecondsSinceEpoch],
    ))
      WorkTimer._read(row),
  ];

  void startWorkTimer(
    WorkTarget target, {
    required DateTime now,
    DateTime? endsAt,
    bool notify = false,
    String sound = 'system',
  }) {
    if (endsAt == null ? notify : !endsAt.isAfter(now)) {
      throw ArgumentError('A timer alert requires a future deadline');
    }
    _transaction(() {
      if (target.areaId case final id?) {
        _checkScheduleArea(id, requireVisible: true);
        if (isAreaClosed(id, target.day!)) throw StateError('Area is closed');
        if (target.day == _planDay(now.toLocal()) &&
            isAreaClosed(id, target.day!)) {
          throw StateError('Area already closed for today');
        }
      } else if (!_taskIsOpen(target)) {
        throw StateError('No open task for this date');
      }
      _startTimer(target, now, endsAt: endsAt, notify: notify, sound: sound);
    });
    _workRevision.value++;
  }

  void _startTimer(
    WorkTarget target,
    DateTime now, {
    DateTime? endsAt,
    bool notify = false,
    String sound = 'system',
  }) {
    _checkSound(sound);
    final elapsed = workTimer(target)?.elapsed(now) ?? Duration.zero;
    _db.execute(
      '''
        INSERT INTO work_timers(area_id, plan_id, subtask_id, day,
          elapsed_us, started_us, ends_us, notify, sound)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT DO UPDATE SET
          elapsed_us = excluded.elapsed_us, started_us = excluded.started_us,
          ends_us = excluded.ends_us, notify = excluded.notify, sound = excluded.sound
        ''',
      [
        target.areaId,
        target.planId,
        target.subtaskId,
        target._date,
        elapsed.inMicroseconds,
        now.microsecondsSinceEpoch,
        endsAt?.microsecondsSinceEpoch,
        notify ? 1 : 0,
        sound,
      ],
    );
  }

  void pauseWorkTimer(WorkTarget target, {required DateTime now}) {
    var changed = false;
    _transaction(() {
      final timer = workTimer(target);
      if (timer == null || !timer.runningAt(now)) return;
      _pauseTimer(timer, now);
      changed = true;
    });
    if (changed) _workRevision.value++;
  }

  void _pauseTimer(WorkTimer timer, DateTime now) {
    final target = timer.target;
    _db.execute(
      'UPDATE work_timers SET elapsed_us = ?, started_us = NULL, '
      'ends_us = NULL, notify = 0 WHERE ${target._where}',
      [timer.elapsed(now).inMicroseconds, ...target._args],
    );
  }

  void resetWorkTimer(WorkTarget target) {
    _db.execute('DELETE FROM work_timers WHERE ${target._where}', target._args);
    if (_db.updatedRows > 0) _workRevision.value++;
  }

  // Hiding the card removes its controls. Keep all accrued work for restore,
  // and leave timers reachable in Plans alone.
  bool _pauseAreaTimers(String areaId, DateTime now) =>
      _pauseTimers('area_id = ?2', [areaId], now);

  // Completion stops clocks without discarding the work counted by statistics.
  // A subtask has no day of its own in work_timers.
  void _pausePlanWork(int planId, String day, DateTime now) {
    _pauseTimers(
      '(plan_id = ?2 AND day = ?3) OR subtask_id IN '
      '(SELECT id FROM plan_subtasks WHERE plan_id = ?2 AND day = ?3)',
      [planId, day],
      now,
    );
  }

  bool _pauseTimers(String filter, List<Object> args, DateTime now) {
    _db.execute(
      '''
      UPDATE work_timers SET
        elapsed_us = elapsed_us + max(0, min(coalesce(ends_us, ?1), ?1) - started_us),
        started_us = NULL, ends_us = NULL, notify = 0
      WHERE started_us IS NOT NULL AND ($filter)
      ''',
      [now.microsecondsSinceEpoch, ...args],
    );
    return _db.updatedRows > 0;
  }

  void _removePlanWork(int planId, String day, {bool onward = false}) {
    final operator = onward ? '>=' : '=';
    for (final table in ['work_timers', 'plan_subtasks']) {
      _db.execute('DELETE FROM $table WHERE plan_id = ? AND day $operator ?', [
        planId,
        day,
      ]);
    }
  }

  /// Preflight a series edit before discarding timers or subtask details.
  bool wouldRemovePlanWork(PlanOccurrence current, PlanDraft draft) =>
      _invalidPlanWorkDays(current, draft).isNotEmpty;

  Iterable<String> _invalidPlanWorkDays(
    PlanOccurrence current,
    PlanDraft draft,
  ) sync* {
    if (!current.series.repeating) return;
    final dates = _db.select(
      '''
      SELECT day FROM work_timers WHERE plan_id = ?1 AND day >= ?2
      UNION SELECT day FROM plan_subtasks WHERE plan_id = ?1 AND day >= ?2
      ''',
      [current.id, JournalStore._key(current.date)],
    );
    for (final row in dates) {
      final day = row['day'] as String;
      if (!draft.rule.matches(draft.start, DateTime.parse(day))) yield day;
    }
  }

  void _reconcilePlanWork(PlanOccurrence current, PlanDraft draft) {
    if (current.series.repeating) {
      for (final day in _invalidPlanWorkDays(current, draft)) {
        _removePlanWork(current.id, day);
      }
      return;
    }
    // A rescheduled one-off is the same task, even if its date changed.
    final from = JournalStore._key(current.date);
    final first = JournalStore._key(draft.firstDate);
    if (first == from) return;
    for (final table in ['work_timers', 'plan_subtasks']) {
      _db.execute('UPDATE $table SET day = ? WHERE plan_id = ? AND day = ?', [
        first,
        current.id,
        from,
      ]);
    }
  }
}
