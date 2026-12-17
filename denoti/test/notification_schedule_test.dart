import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime dec(int day, [int hour = 0, int minute = 0]) =>
      DateTime(2026, 12, day, hour, minute);

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  PlanDraft plan({
    DateTime? start,
    int minutes = 540,
    int? before = 0,
    String? area,
    Recurrence? rule,
    String title = 'Run',
  }) => PlanDraft(
    title: title,
    start: start ?? dec(16),
    minutes: minutes,
    areaId: area,
    notifyBefore: before,
    rule: rule,
  );

  ReminderDraft reminder({
    DateTime? start,
    List<int> times = const [540],
    String? area,
    String? sound,
    Recurrence? rule,
  }) => ReminderDraft(
    title: 'Read',
    start: start ?? dec(16),
    times: times,
    areaId: area,
    sound: sound,
    rule: rule ?? Recurrence(unit: RepeatUnit.once),
  );

  test('Two slots and six firings stop on the third evening', () {
    store.addReminder(
      reminder(
        times: [1080, 540],
        rule: Recurrence(unit: RepeatUnit.day, count: 6),
      ),
    );
    final alerts = plannedAlerts(store, dec(15));
    expect(alerts.map((a) => a.date), [
      for (int day = 16; day <= 18; day++) ...[dec(day, 9), dec(day, 18)],
    ]);
    expect(alerts.first.toMap(), {
      'id': 'denoti.reminder.1.20261216.540',
      'date': [2026, 12, 16, 9, 0],
      'body': 'Read',
      'sound': 'system',
    });
    expect(plannedAlerts(store, dec(18, 18)), isEmpty);
  });

  test(
    'Pause keeps the preview, resume never backfills or restarts the count',
    () {
      final id = store.addReminder(
        reminder(
          times: [540, 720, 1080],
          rule: Recurrence(unit: RepeatUnit.day, interval: 2, count: 5),
        ),
      );
      store.pauseReminder(id, true);
      expect(plannedAlerts(store, dec(16)), isEmpty);
      final preview = upcomingReminders(store.reminders().single, dec(16, 12));
      expect(preview.map((a) => a.date), [
        dec(16, 18),
        dec(18, 9),
        dec(18, 12),
      ]);
      store.pauseReminder(id, false);
      final queue = plannedAlerts(store, dec(18, 10));
      expect(queue.single.date, dec(18, 12));
      expect(queue.single.id, preview.last.id);
      expect(plannedAlerts(store, dec(19)), isEmpty);
    },
  );

  test('Once keeps all times on its one date. Editing and deleting leave no stale slots', () {
    final id = store.addReminder(reminder(times: [510, 630, 1440 - 1]));
    final original = plannedAlerts(store, dec(16, 9));
    expect(original.map((a) => a.date), [dec(16, 10, 30), dec(16, 23, 59)]);
    store.updateReminder(id, reminder(times: [630, 780]));
    final edited = plannedAlerts(store, dec(16));
    expect(edited.first.id, original.first.id);
    expect(edited.last.date, dec(16, 13));
    expect(edited.last.id, isNot(original.last.id));
    store.removeReminder(id);
    expect(plannedAlerts(store, dec(16)), isEmpty);
  });

  test('Custom weeks retain the last date and every time on it', () {
    store.addReminder(
      reminder(
        times: [0, 1439],
        rule: Recurrence(
          unit: RepeatUnit.week,
          interval: 2,
          weekdays: {1, 3, 4},
          until: dec(30),
        ),
      ),
    );
    expect(plannedAlerts(store, dec(16)).map((a) => a.date), [
      dec(16, 23, 59),
      for (final day in [17, 28, 30]) ...[dec(day), dec(day, 23, 59)],
    ]);
  });

  test(
    'A task offset crosses midnight without changing the occurrence identity',
    () {
      store.addPlan(plan(start: dec(17), minutes: 15, before: 30));
      final alert = plannedAlerts(store, dec(16, 23)).single;
      expect(alert.id, 'denoti.plan.1.20261217');
      expect(alert.date, dec(16, 23, 45));
      expect(alert.plan!.date, dec(17));
      expect(plannedAlerts(store, dec(16, 23, 45)), isEmpty);
      expect(upcomingTasks(store, dec(17)), isEmpty);
    },
  );

  test(
    'Use the earliest trigger even when adjacent task days reverse order',
    () {
      store.addPlan(
        plan(minutes: 1435, rule: Recurrence(unit: RepeatUnit.day)),
      );
      final next = store.plansBetween(dec(17), dec(17)).single;
      store.updatePlan(
        next,
        plan(start: dec(17), minutes: 5, before: 60),
        onlyThis: true,
      );
      expect(upcomingTasks(store, dec(16, 23)).single.plan!.date, dec(17));
      expect(
        plannedAlerts(store, dec(16, 23), limit: 1).single.date,
        dec(16, 23, 5),
      );
      expect(
        upcomingTasks(store, dec(16, 23, 30)).single.date,
        dec(16, 23, 55),
      );
      expect(plannedAlerts(store, dec(17), limit: 2).map((a) => a.date), [
        dec(18, 23, 55),
        dec(19, 23, 55),
      ]);
    },
  );

  test(
    'Completing, muting, skipping and editing affect the intended dates only',
    () {
      store.addPlan(plan(rule: Recurrence(unit: RepeatUnit.day, count: 6)));
      final original = plannedAlerts(store, dec(16));
      final days = store.plansBetween(dec(16), dec(21));
      store
        ..setPlanDone(days[0], true)
        ..updatePlan(days[1], plan(before: null), onlyThis: true)
        ..removePlan(days[2], onlyThis: true)
        ..updatePlan(
          days[3],
          plan(minutes: 750, before: 10, title: 'Run later'),
          onlyThis: true,
        );
      final scheduled = plannedAlerts(store, dec(16));
      expect(scheduled.map((a) => a.id), original.skip(3).map((a) => a.id));
      expect(scheduled.first.date, dec(19, 12, 20));
      expect(scheduled.first.body, 'Run later');
      expect(upcomingTasks(store, dec(16)).single.id, original[3].id);
      store.setPlanDone(days[0], false);
      expect(upcomingTasks(store, dec(16)).single.id, original.first.id);
      store.removePlan(days[3], onlyThis: false);
      expect(plannedAlerts(store, dec(16)).single.id, original.first.id);
    },
  );

  test('Disabled notifications do not hide a single far future override', () {
    store.addPlan(plan(before: null, rule: Recurrence(unit: RepeatUnit.day)));
    expect(plannedAlerts(store, dec(16)), isEmpty);
    final later = DateTime(2125, 4, 8);
    final original = store.plansBetween(later, later).single;
    store.updatePlan(original, plan(before: 5), onlyThis: true);
    expect(
      upcomingTasks(store, dec(16)).single.date,
      DateTime(2125, 4, 8, 8, 55),
    );
  });

  test(
    'A sparse recurring task is listed once, even beyond a full native queue',
    () {
      final annual = store.addPlan(
        plan(rule: Recurrence(unit: RepeatUnit.year, interval: 99)),
      );
      store.addReminder(reminder(rule: Recurrence(unit: RepeatUnit.day)));
      final now = dec(16, 10);
      final queue = plannedAlerts(store, now);
      expect(queue, hasLength(60));
      expect(queue.every((a) => a.plan == null), isTrue);
      final task = upcomingTasks(store, now).single;
      expect(task.plan!.id, annual);
      expect(task.date, DateTime(2125, 12, 16, 9));
    },
  );

  test('Simultaneous events have distinct stable IDs; capacity is shared', () {
    store
      ..addPlan(plan(rule: Recurrence(unit: RepeatUnit.day)))
      ..addReminder(reminder(rule: Recurrence(unit: RepeatUnit.day)))
      ..addReminder(reminder(times: [480, 540]));
    final today = dec(16);
    final all = plannedAlerts(store, today);
    expect(all.map((a) => a.id).toSet(), hasLength(60));
    expect(all.where((a) => a.date == dec(16, 9)), hasLength(3));
    expect(all.first.date, dec(16, 8));
    expect(
      plannedAlerts(store, today, limit: 3).map((a) => a.id),
      all.take(3).map((a) => a.id),
    );
    expect(plannedAlerts(store, today, limit: 0), isEmpty);
    expect(upcomingTasks(store, today, limit: 0), isEmpty);
    expect(
      upcomingReminders(store.reminders().first, today, limit: 0),
      isEmpty,
    );
  });

  test('Sounds resolve per item, then area, then group; deletion restores inheritance', () {
    const clip = 'custom_bc70cff1-c228-46dc-8991-1caa248b4602.wav';
    store
      ..addSound(clip, 'Birdsong')
      ..setSound('task', 'tide')
      ..setSound('reminder', 'orbit')
      ..setSound('cycle', 'chime')
      ..setSound('area:work', clip)
      ..addPlan(plan(area: 'work', minutes: 420))
      ..addPlan(plan(area: 'sport', minutes: 455))
      ..addReminder(reminder(area: 'work', times: [510]))
      ..addReminder(reminder(area: 'work', times: [520], sound: 'silent'))
      ..addReminder(reminder(times: [530], sound: clip));
    List<String> sounds() =>
        plannedAlerts(store, dec(16)).map((a) => a.sound).toList();
    expect(sounds(), [clip, 'tide', clip, 'silent', clip]);
    expect(effectiveSound(store, 'cycle'), 'chime');
    store.removeSound(clip);
    expect(sounds(), ['tide', 'tide', 'orbit', 'silent', 'orbit']);
    store.setSound('task', null);
    expect(sounds().first, 'system');
    expect(effectiveSound(store, 'cycle'), 'chime');
  });

  test('Wall clock slots follow the local zone across clock changes without duplicate minutes', () {
    // Enumerate elapsed minutes independently to find each real, first wall
    // clock occurrence, even if the test runner switches by half an hour.
    for (final day in [
      DateTime(2026, 3, 8),
      DateTime(2026, 3, 29),
      DateTime(2026, 10, 25),
      DateTime(2026, 11, 1),
    ]) {
      final tomorrow = DateTime(day.year, day.month, day.day + 1);
      final expected = <int, DateTime>{};
      const times = [90, 150, 210];
      for (
        var instant = day;
        instant.isBefore(tomorrow);
        instant = instant.add(const Duration(minutes: 1))
      ) {
        final wall = instant.hour * 60 + instant.minute;
        if (times.contains(wall)) expected.putIfAbsent(wall, () => instant);
      }
      final item = ReminderItem(
        id: 1,
        draft: reminder(start: day, times: times),
      );
      final actual = upcomingReminders(item, day.toUtc());
      expect(actual.map((a) => a.date), expected.values);
      expect(upcomingReminders(item, actual.last.date), isEmpty);
      for (final minute in times) {
        final rule = JournalReminder(custom: true, customMinutes: minute);
        final slots = upcomingJournalTimes(rule, day.toUtc(), limit: 2);
        expect(slots.where((date) => date.isBefore(tomorrow)), [
          ?expected[minute],
        ]);
        expect(slots, contains(localScheduleTime(tomorrow, minute)));
      }
    }
  });
}
