import 'dart:convert';

import 'journal_store.dart';

/// One local notification. Keep the linked record in Dart only.
final class PlannedAlert {
  const PlannedAlert({
    required this.id,
    required this.date,
    required this.body,
    required this.sound,
    this.plan,
    this.reminder,
    this.timerTarget,
  });

  final String id, body, sound;
  final DateTime date;
  final PlanOccurrence? plan;
  final ReminderItem? reminder;
  final WorkTarget? timerTarget;
  bool get isJournal => id.startsWith('denoti.journal.');

  Map<String, Object> toMap() => {
    'id': id,
    // Countdown deadlines remain fixed instants even after a time-zone change.
    if (timerTarget == null)
      'date': [date.year, date.month, date.day, date.hour, date.minute]
    else
      'deadline': (date.microsecondsSinceEpoch / Duration.microsecondsPerSecond)
          .ceil(),
    'body': body,
    'sound': sound,
  };
}

enum SoundSource { individual, area, group, system }

({String id, SoundSource source}) resolveSound(
  JournalStore store,
  String group, {
  String? areaId,
  String? override,
}) {
  if (override != null) return (id: override, source: SoundSource.individual);
  if (areaId != null) {
    final area = store.soundFor('area:$areaId');
    if (area != null) return (id: area, source: SoundSource.area);
  }
  final sound = store.soundFor(group);
  if (sound != null) return (id: sound, source: SoundSource.group);
  return (id: 'system', source: SoundSource.system);
}

String effectiveSound(
  JournalStore store,
  String group, {
  String? areaId,
  String? override,
}) => resolveSound(store, group, areaId: areaId, override: override).id;

/// Merge all enabled sources before applying the native pending-request limit.
List<PlannedAlert> plannedAlerts(
  JournalStore store,
  DateTime now, {
  int limit = 60,
  String? journalBody,
  String? goalBody,
  String? timerBody,
}) {
  if (limit <= 0) return const [];
  return _soonest([
    if (journalBody != null && journalBody.isNotEmpty)
      ..._journalAlerts(store, now, limit, journalBody),
    if (goalBody != null && goalBody.isNotEmpty)
      ..._goalAlerts(store, now, limit, goalBody),
    if (timerBody != null && timerBody.isNotEmpty)
      ..._timerAlerts(store, now, limit, timerBody),
    ..._taskAlerts(store, now, limit),
    for (final item in store.reminders())
      if (!item.paused)
        ...upcomingReminders(item, now, limit: limit, store: store),
  ], limit);
}

Iterable<PlannedAlert> _timerAlerts(
  JournalStore store,
  DateTime now,
  int limit,
  String body,
) sync* {
  for (final timer in store.pendingWorkTimers(now).take(limit)) {
    final target = timer.target;
    final id = timerNotificationId(store, target);
    if (id == null) continue;
    yield PlannedAlert(
      id: id,
      date: timer.endsAt!,
      body: body,
      sound: timer.sound,
      timerTarget: target,
    );
  }
}

String? timerNotificationId(JournalStore store, WorkTarget target) {
  final subtaskId = target.subtaskId;
  final child = subtaskId == null ? null : store.subtaskById(subtaskId);
  if (subtaskId != null && child == null) return null;
  final day = _dayKey(child?.day ?? target.day!);
  final area = target.areaId;
  // A timer is independent of a scheduled task reminder. Never put names or
  // other user-entered text in its preview or its navigation destination.
  final String id;
  if (area != null) {
    final key = base64Url.encode(utf8.encode(area)).replaceAll('=', '');
    id = 'denoti.timer.area.$day.$key';
  } else {
    final parent = child?.planId ?? target.planId!;
    final suffix = subtaskId == null ? '' : '.$subtaskId';
    id = 'denoti.timer.$parent.$day$suffix';
  }
  return id;
}

Recurrence _weekly(int weekdays) => Recurrence(
  unit: RepeatUnit.week,
  weekdays: {
    for (var i = 0; i < 7; i++)
      if (weekdays & (1 << i) != 0) i + 1,
  },
);

/// Shared by the editor preview and the native queue.
List<DateTime> upcomingJournalTimes(
  JournalReminder rule,
  DateTime now, {
  int limit = 4,
  bool todaySaved = false,
}) {
  if (limit <= 0 || !rule.enabled || rule.weekdays == 0) return const [];
  final local = now.toLocal();
  final skip = rule.skipSaved && todaySaved;
  final first = DateTime(local.year, local.month, local.day + (skip ? 1 : 0));
  final weekly = _weekly(rule.weekdays);
  final times = rule.times;
  final result = <DateTime>[];
  for (final day in weekly.datesBetween(first, first, DateTime(9999, 12, 31))) {
    for (final minutes in times) {
      final date = localScheduleTime(day, minutes);
      if (date == null || !date.isAfter(now)) continue;
      result.add(date);
      if (result.length == limit) return result;
    }
  }
  return result;
}

Iterable<PlannedAlert> _goalAlerts(
  JournalStore store,
  DateTime now,
  int limit,
  String body,
) sync* {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day);
  // Re-read rules only on Mondays with a scheduled change. Between changes
  // only the current week's saved progress can affect upcoming slots.
  final changes = [today, ...store.goalReminderWeeks.where(today.isBefore)];
  var queued = 0;
  for (var i = 0; i < changes.length && queued < limit; i++) {
    final first = changes[i];
    final next = changes.elementAtOrNull(i + 1);
    final last = next == null
        ? DateTime(9999, 12, 31)
        : DateTime(next.year, next.month, next.day - 1);
    final remaining = limit - queued;
    for (final goal in store.weeklyGoals(first)) {
      final rule = goal.rule;
      if (rule.weekdays == 0) continue;
      final monday = goal.monday;
      final from = goal.complete
          ? DateTime(monday.year, monday.month, monday.day + 7)
          : first;
      final sound = effectiveSound(store, 'goal', override: rule.sound);
      var count = 0;
      for (final day in _weekly(rule.weekdays).datesBetween(from, from, last)) {
        if (goal.entries.containsKey(day)) continue;
        final date = localScheduleTime(day, rule.reminderMinutes);
        if (date == null || !date.isAfter(now)) continue;
        yield PlannedAlert(
          id: 'denoti.goal.${goal.id}.${_dayKey(day)}',
          date: date,
          body: body,
          sound: sound,
        );
        queued++;
        if (++count == remaining) break;
      }
    }
  }
}

Iterable<PlannedAlert> _journalAlerts(
  JournalStore store,
  DateTime now,
  int limit,
  String body,
) sync* {
  final rule = store.journalReminder;
  if (!rule.enabled) return;
  final sound = effectiveSound(store, 'journal');
  final dates = upcomingJournalTimes(
    rule,
    now,
    limit: limit,
    todaySaved: rule.skipSaved && store.hasJournalEntry(now.toLocal()),
  );
  for (final date in dates) {
    yield PlannedAlert(
      id: 'denoti.journal.${_dayKey(date)}.${date.hour * 60 + date.minute}',
      date: date,
      body: body,
      sound: sound,
    );
  }
}

/// One row per task series, even if many dates are queued on the device.
List<PlannedAlert> upcomingTasks(
  JournalStore store,
  DateTime now, {
  int limit = 100,
}) {
  if (limit <= 0) return const [];
  final next = <int, PlannedAlert>{};
  for (final alert in _taskAlerts(store, now, 1)) {
    final id = alert.plan!.id;
    final previous = next[id];
    if (previous == null || _compare(alert, previous) < 0) next[id] = alert;
  }
  return _soonest(next.values.toList(), limit);
}

Iterable<PlannedAlert> _taskAlerts(
  JournalStore store,
  DateTime now,
  int limit,
) sync* {
  final local = now.toLocal();
  final today = DateTime(local.year, local.month, local.day);
  // A single-day override at 00:00 can fire before the preceding day's
  // late task. Include one extra date per series before sorting by alert.
  final tasks = store.notifiedPlans(
    today,
    limit + 1,
    include: (item) => _taskTime(item)?.isAfter(now) ?? false,
  );
  final sounds = <String?, String>{};
  for (final item in tasks) {
    final task = item.plan;
    yield PlannedAlert(
      id: 'denoti.plan.${item.id}.${_dayKey(item.date)}',
      date: _taskTime(item)!,
      body: task.title,
      sound: sounds.putIfAbsent(
        task.areaId,
        () => effectiveSound(store, 'task', areaId: task.areaId),
      ),
      plan: item,
    );
  }
}

DateTime? _taskTime(PlanOccurrence item) =>
    taskAlertTime(item.date, item.plan.minutes, item.plan.notifyBefore);

/// Apply the offset to the actual local instant so it may cross midnight.
DateTime? taskAlertTime(DateTime day, int minutes, int? lead) {
  if (lead == null) return null;
  return localScheduleTime(day, minutes)?.subtract(Duration(minutes: lead));
}

/// Earliest possible trigger for the edited dates, before queue limits and
/// device permissions. Previewing an occurrence never borrows the next one.
DateTime? nextTaskAlert(
  JournalStore store,
  PlanDraft draft,
  DateTime now, {
  PlanOccurrence? item,
  bool onlyThis = false,
}) {
  if (draft.notifyBefore == null) return null;
  final dates = store.previewPlan(
    draft,
    now.toLocal(),
    item: item,
    onlyThis: onlyThis,
  );
  DateTime? next;
  for (final (day, plan) in dates) {
    final alert = taskAlertTime(day, plan.minutes, plan.notifyBefore);
    if (alert == null || !alert.isAfter(now)) continue;
    // A retained override on the next day can fire first, as in _taskAlerts.
    if (next != null) return alert.isBefore(next) ? alert : next;
    if (item == null || !draft.repeating) return alert;
    next = alert;
  }
  return next;
}

/// Preview the schedule even while paused. Past slots use their original
/// position in a counted series, so resuming never replays missed alerts.
List<PlannedAlert> upcomingReminders(
  ReminderItem item,
  DateTime now, {
  int limit = 4,
  JournalStore? store,
}) {
  if (limit <= 0) return const [];
  final draft = item.draft;
  final count = draft.rule.count;
  final sound = store == null
      ? draft.sound ?? 'system'
      : effectiveSound(
          store,
          'reminder',
          areaId: draft.areaId,
          override: draft.sound,
        );
  // Unbounded series jump straight to today. Counted series have at most
  // 99 slots and must count each selected time, not just each calendar day.
  final first = count == null ? now.toLocal() : draft.start;
  final dates = draft.rule.datesBetween(
    draft.start,
    first,
    DateTime(9999, 12, 31),
  );
  final result = <PlannedAlert>[];
  var elapsedSlots = 0;
  for (final day in dates) {
    for (final minutes in draft.times) {
      if (elapsedSlots == count) return result;
      elapsedSlots++;
      final date = localScheduleTime(day, minutes);
      if (date == null || !date.isAfter(now)) continue;
      result.add(
        PlannedAlert(
          id: 'denoti.reminder.${item.id}.${_dayKey(day)}.$minutes',
          date: date,
          body: draft.title,
          sound: sound,
          reminder: item,
        ),
      );
      if (result.length == limit) return result;
    }
  }
  return result;
}

// Floating local times follow the device's time zone. Skip a nonexistent
// minute in a spring gap and use the first occurrence of a repeated minute.
DateTime? localScheduleTime(DateTime day, int minutes) {
  final hour = minutes ~/ 60, minute = minutes % 60;
  bool matches(DateTime t) =>
      t.day == day.day && t.hour == hour && t.minute == minute;
  final date = DateTime(day.year, day.month, day.day, hour, minute);
  if (!matches(date)) return null;
  final shift = day.timeZoneOffset - date.timeZoneOffset;
  if (shift > Duration.zero) {
    final earlier = date.subtract(shift);
    if (matches(earlier)) return earlier;
  }
  return date;
}

int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

int _compare(PlannedAlert a, PlannedAlert b) {
  final byTime = a.date.compareTo(b.date);
  return byTime == 0 ? a.id.compareTo(b.id) : byTime;
}

List<PlannedAlert> _soonest(List<PlannedAlert> alerts, int limit) {
  alerts.sort(_compare);
  if (alerts.length > limit) alerts.length = limit;
  return alerts;
}
