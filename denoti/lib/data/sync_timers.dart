part of 'journal_store.dart';

// A single transition is indivisible: never combine one start with another
// device's accumulated time or deadline. Calendar keys stay in local dates,
// while timestamps are UTC microseconds regardless of the current time zone.
typedef _TimerStamp = ({
  String key,
  int elapsed,
  int? started,
  int? ends,
  String? origin,
});

const _timerInvalid = FormatException('Invalid synchronized timer');

({String kind, String id, DateTime? day}) _timerAddress(String key) {
  final parts = key.split(':');
  final kind = parts.first;
  if (parts.length == 2 && kind == 'subtask' && isJournalId(parts[1])) {
    return (kind: kind, id: parts[1], day: null);
  }
  if (parts.length != 3 ||
      (kind != 'area' && kind != 'plan') ||
      !(isJournalId(parts[1]) ||
          kind == 'area' && _publicAreas.contains(parts[1]))) {
    throw _timerInvalid;
  }
  final day = DateTime.tryParse(parts[2]);
  if (day == null ||
      day.year < 1 ||
      day.year > 9999 ||
      JournalStore._key(day) != parts[2]) {
    throw _timerInvalid;
  }
  return (kind: kind, id: parts[1], day: day);
}

String _encodeTimer(_TimerStamp value) => jsonEncode({
  'target': value.key,
  'elapsedUs': value.elapsed,
  'startedUs': value.started,
  'endsUs': value.ends,
  'origin': value.origin,
});

_TimerStamp _decodeTimer(Map<String, String?> fields) {
  final raw = fields['timer'];
  if (fields.length != 1 || raw == null || raw.length > 512) {
    throw _timerInvalid;
  }
  try {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final stamp = (
      key: data['target'] as String,
      elapsed: data['elapsedUs'] as int,
      started: data['startedUs'] as int?,
      ends: data['endsUs'] as int?,
      origin: data['origin'] as String?,
    );
    _timerAddress(stamp.key);
    const maxInt = 9007199254740991;
    final start = stamp.started;
    final end = stamp.ends;
    if (stamp.elapsed < 0 ||
        stamp.elapsed > maxInt ||
        (start == null) != (stamp.origin == null) ||
        (start != null &&
            (start < -maxInt ||
                start > maxInt ||
                !isJournalId(stamp.origin!))) ||
        (end != null && (start == null || end <= start || end > maxInt)) ||
        _encodeTimer(stamp) != raw) {
      throw _timerInvalid;
    }
    return stamp;
  } on Object {
    // Never include the original payload in a parse error.
    throw _timerInvalid;
  }
}

extension _SyncTimers on _ExchangeData {
  Map<String, Map<String, String?>> readTimers() {
    final result = <String, Map<String, String?>>{};
    final previous = {
      for (final row in db.select(
        "SELECT local_id, projection FROM sync_items WHERE scope=? AND kind='timer' AND removed=0 AND local_id IS NOT NULL",
        [scope],
      ))
        row['local_id'] as String: row['projection'] as String,
    };
    for (final row in db.select('''
      SELECT area_id, plan_id, subtask_id, day, elapsed_us, started_us, ends_us, notify
      FROM work_timers
      WHERE area_id IS NULL OR area_id NOT IN ('cycle','love')
    ''')) {
      final key = switch (row['area_id']) {
        final String id => 'area:${reference('area', id)}:${row['day']}',
        _ when row['plan_id'] != null =>
          'plan:${reference('plan', row['plan_id'].toString())}:${row['day']}',
        _ => 'subtask:${reference('subtask', row['subtask_id'].toString())}',
      };
      final start = row['started_us'] as int?;
      // Reading an unchanged remote run must not create a fresh start
      // attributed to this device, including after a restart.
      String? source = start == null ? null : deviceId;
      final projection = previous[key];
      if (start != null && row['notify'] == 0 && projection != null) {
        final old = _decodeTimer(
          Map<String, String?>.from(jsonDecode(projection) as Map),
        );
        if (old.started == start &&
            old.ends == row['ends_us'] &&
            old.elapsed == row['elapsed_us']) {
          source = old.origin;
        }
      }
      result[key] = {
        'timer': _encodeTimer((
          key: key,
          elapsed: row['elapsed_us'] as int,
          started: start,
          ends: row['ends_us'] as int?,
          origin: source,
        )),
      };
    }
    return result;
  }

  String timerKey(Map<String, String?> fields) => _decodeTimer(fields).key;

  // This ordering only breaks ties between concurrent versions. A causal
  // resume always supersedes a pause. Never sum overlapping intervals.
  Map<String, String?> timerWinner(
    Map<String, String?> a,
    Map<String, String?> b,
  ) {
    final left = _decodeTimer(a);
    final right = _decodeTimer(b);
    if (left.key != right.key) throw _timerInvalid;
    if ((left.started == null) != (right.started == null)) {
      return left.started == null ? a : b;
    }
    if (left.elapsed != right.elapsed) {
      return left.elapsed > right.elapsed ? a : b;
    }
    if (left.started != right.started) {
      return left.started! > right.started! ? a : b;
    }
    if (left.ends != right.ends) {
      if (left.ends == null) return b;
      if (right.ends == null) return a;
      return left.ends! > right.ends! ? a : b;
    }
    return (left.origin ?? '').compareTo(right.origin ?? '') >= 0 ? a : b;
  }

  // If an offline start reaches a device after the task was closed there,
  // supersede it with a reset instead of reactivating an orphaned alert.
  // An unknown parent is different: the missing dependency must arrive first.
  bool obsoleteTimer(String key) {
    final ref = _timerAddress(key);
    if (ref.kind == 'area') return false;
    if (ref.kind == 'plan') return obsoletePlanDay(ref.id, ref.day!);
    final child = _lookup(ref.id);
    if (child == null) return false;
    if (child.record.kind != 'subtask') throw _timerInvalid;
    return child.deleted || obsoleteSubtask(child.values);
  }

  WorkTarget _resolveTimer(String key) {
    final ref = _timerAddress(key);
    final id = local(ref.kind, ref.id);
    switch (ref.kind) {
      case 'area':
        if (id == 'cycle' || id == 'love') throw _timerInvalid;
        return WorkTarget.area(id, ref.day!);
      case 'plan':
        return WorkTarget.plan(int.parse(id), ref.day!);
      case 'subtask':
        return WorkTarget.subtask(int.parse(id));
      default:
        throw _timerInvalid;
    }
  }

  // An offline start can arrive after today's closure. Keep the elapsed
  // time, stop the notification and publish a causal pause to the sender.
  bool pauseIfClosed(String key) {
    final ref = _timerAddress(key);
    if (ref.kind != 'area') return false;
    final target = _resolveTimer(key);
    if (!store.isAreaClosed(target.areaId!, ref.day!)) return false;
    final now = DateTime.now();
    final timer = store.workTimer(target);
    if (timer == null || !timer.runningAt(now)) return false;
    store._pauseTimer(timer, now);
    return true;
  }

  String applyTimer(
    String? localId,
    Map<String, String?> fields,
    bool deleted,
  ) {
    if (deleted && localId == null) return '';
    final state = deleted ? null : _decodeTimer(fields);
    final key = state?.key ?? localId!;
    if (localId != null && localId != key) throw _timerInvalid;
    if (state == null) {
      // Parent removals also delete the timer by foreign-key cascade.
      late final WorkTarget target;
      try {
        target = _resolveTimer(key);
      } on StateError {
        return key;
      }
      db.execute(
        'DELETE FROM work_timers WHERE ${target._where}',
        target._args,
      );
      return key;
    }
    final target = _resolveTimer(key);
    final old = store.workTimer(target);
    final preserveAlert =
        old != null &&
        old.notify &&
        state.origin == deviceId &&
        state.started == old.startedAt?.microsecondsSinceEpoch &&
        state.ends == old.endsAt?.microsecondsSinceEpoch &&
        state.elapsed == old.accumulated.inMicroseconds;
    // Sound IDs and the choice to schedule a system notification belong to
    // the starting installation only. A remote pause clears its pending alert.
    db.execute(
      '''
      INSERT INTO work_timers(area_id,plan_id,subtask_id,day,
          elapsed_us,started_us,ends_us,notify)
      VALUES (?,?,?,?,?,?,?,?)
      ON CONFLICT DO UPDATE SET elapsed_us=excluded.elapsed_us,
        started_us=excluded.started_us, ends_us=excluded.ends_us, notify=excluded.notify
    ''',
      [
        target.areaId,
        target.planId,
        target.subtaskId,
        target._date,
        state.elapsed,
        state.started,
        state.ends,
        preserveAlert ? 1 : 0,
      ],
    );
    return key;
  }
}
