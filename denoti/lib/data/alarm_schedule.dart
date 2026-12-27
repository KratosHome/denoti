import 'journal_store.dart';
import 'notification_schedule.dart';

DateTime? nextAlarm(AlarmDraft draft, DateTime now) =>
    _dates(draft, now.toLocal()).firstOrNull;

String alarmSound(JournalStore store, AlarmDraft draft) {
  final sound = effectiveSound(store, 'alarm', override: draft.sound);
  return sound == 'silent' ? 'system' : sound;
}

Iterable<DateTime> _dates(AlarmDraft draft, DateTime now) sync* {
  final days = draft.rule.datesBetween(
    draft.start,
    now,
    DateTime(9999, 12, 31),
  );
  for (final day in days) {
    final time = localScheduleTime(day, draft.minutes);
    if (time != null && time.isAfter(now)) yield time;
  }
}

// A native weekly schedule takes effect immediately and has no end condition.
// Only use it when the first wall-clock match agrees with the editor preview.
List<int> _weekly(AlarmDraft draft, DateTime now, DateTime first) {
  final rule = draft.rule;
  if (rule.count != null || rule.until != null) return const [];
  final days = switch ((rule.unit, rule.interval)) {
    (RepeatUnit.day, 1) => const [1, 2, 3, 4, 5, 6, 7],
    (RepeatUnit.day, 7) => [draft.start.weekday],
    (RepeatUnit.week, 1) => rule.weekdays.toList(),
    _ => const <int>[],
  };
  if (days.isEmpty) return const [];
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  if (draft.start.isAfter(tomorrow)) return const [];
  final start = now.hour * 60 + now.minute < draft.minutes ? 0 : 1;
  for (var offset = start; offset <= 7; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    if (days.contains(day.weekday)) {
      return localScheduleTime(day, draft.minutes) == first ? days : const [];
    }
  }
  return const [];
}

typedef _Slot = ({AlarmItem item, DateTime date, List<int> weekdays});

int _compare(_Slot a, _Slot b) {
  final order = a.date.compareTo(b.date);
  return order == 0 ? a.item.id.compareTo(b.item.id) : order;
}

/// Reserve one slot for each active alarm before filling spare capacity with
/// later occurrences. This keeps a frequent series from starving a sparse one.
List<Map<String, Object>> plannedAlarms(
  JournalStore store,
  DateTime now, {
  int limit = 48,
  bool nativeWeekly = true,
}) {
  if (limit <= 0) return const [];
  final local = now.toLocal();
  final first = <_Slot>[];
  final later = <_Slot>[];
  for (final item in store.alarms()) {
    if (!store.shouldRingAlarm(item)) continue;
    final dates = _dates(item.draft, local).iterator;
    if (!dates.moveNext()) continue;
    final weekdays = nativeWeekly
        ? _weekly(item.draft, local, dates.current)
        : const <int>[];
    first.add((item: item, date: dates.current, weekdays: weekdays));
    if (weekdays.isNotEmpty) continue;
    for (var i = first.length; i < limit && dates.moveNext(); i++) {
      later.add((item: item, date: dates.current, weekdays: weekdays));
    }
  }
  if (first.length < limit) {
    later.sort(_compare);
    first.addAll(later.take(limit - first.length));
  }
  first.sort(_compare);
  final sounds = <int, String>{};
  return [
    for (final (:item, :date, :weekdays) in first.take(limit))
      {
        'id': item.id,
        'date': [date.year, date.month, date.day, date.hour, date.minute],
        'body': item.draft.title,
        'sound': sounds.putIfAbsent(
          item.id,
          () => alarmSound(store, item.draft),
        ),
        'snooze': item.draft.snooze,
        'weekdays': weekdays,
      },
  ];
}
