import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final body = StringsUk().timerEndedBody;
  final now = DateTime.now();
  final later = DateTime(now.year, now.month, now.day + 1, 12);
  final area = WorkTarget.area('work', now);
  late JournalStore store;
  late AlertSession session;
  late List<MethodCall> calls;
  late String status;

  setUp(() {
    store = JournalStore.memory()..setLanguage('uk');
    session = alertsFor(store);
    calls = [];
    status = 'ok';
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      calls.add(call);
      if (call.method == 'installSounds') return true;
      return status;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(alertsChannel, null);
    store.close();
  });

  List<Map> latest() => (calls.last.arguments['alerts'] as List).cast<Map>();

  test('Task, child and area timers keep independent private deadlines', () {
    final day = DateTime(2026, 12, 18);
    final end = DateTime(2026, 12, 19, 0, 15, 23, 100);
    final plan = store.addPlan(
      PlanDraft(
        title: 'Private plan',
        start: day,
        minutes: 720,
        notifyBefore: 0,
      ),
    );
    final child = store.addSubtask(plan, day, title: 'Private child');
    const id = 'ID.Зал/1';
    store.putArea(
      const Area(id: id, name: 'Private area', scale: AreaScale.faces),
    );
    final parent = WorkTarget.plan(plan, day);
    final subtask = WorkTarget.subtask(child);
    final custom = WorkTarget.area(id, day);
    for (final (target, sound) in [
      (parent, 'system'),
      (subtask, 'silent'),
      (custom, 'orbit'),
    ]) {
      store.startWorkTimer(
        target,
        now: day,
        endsAt: end,
        notify: true,
        sound: sound,
      );
    }
    store.startWorkTimer(WorkTarget.area('sport', day), now: day, endsAt: end);
    final queue = plannedAlerts(store, day.toUtc(), timerBody: body);
    expect(queue, hasLength(4));
    expect(queue.first.id, 'denoti.plan.$plan.20261218');
    expect(queue[1].id, 'denoti.timer.$plan.20261218');
    expect(queue[2].id, 'denoti.timer.$plan.20261218.$child');
    expect(
      queue.last.id,
      matches(RegExp(r'^denoti\.timer\.area\.20261218\.[A-Za-z0-9_-]+$')),
    );
    expect(queue.skip(1).map((a) => a.sound), ['system', 'silent', 'orbit']);
    for (final alert in queue.skip(1)) {
      expect(alert.toMap(), {
        'id': alert.id,
        'deadline': end.millisecondsSinceEpoch ~/ 1000 + 1,
        'body': body,
        'sound': alert.sound,
      });
    }
    expect(plannedAlerts(store, end, timerBody: body), isEmpty);
    expect(store.plansBetween(day, day).single.done, isFalse);
    expect(store.subtaskById(child), isNotNull);
    expect(store.workTimer(subtask)!.expiredAt(end), isTrue);
  });

  test(
    'Refresh replaces the same slot, including on restart, then cancels it',
    () async {
      store.startWorkTimer(
        area,
        now: now,
        endsAt: later,
        notify: true,
        sound: 'tide',
      );
      final receipt = await session.syncWorkTimer(area, ask: true);
      expect(receipt, (status: 'ok', scheduled: later));
      expect(calls.first.method, 'installSounds');
      expect(calls.first.arguments.keys, unorderedEquals(builtInSounds));
      expect(calls.last.arguments['requestPermission'], isTrue);
      final initial = latest().single;
      expect(initial['sound'], 'tide');
      expect(initial['body'], body);

      final edited = later.add(const Duration(minutes: 5));
      store.startWorkTimer(
        area,
        now: now,
        endsAt: edited,
        notify: true,
        sound: 'silent',
      );
      final restarted = AlertSession(store);
      await restarted.refresh(timerBody: 'Updated');
      expect(calls.last.arguments['requestPermission'], isFalse);
      expect(latest().single, {
        'id': initial['id'],
        'deadline': edited.millisecondsSinceEpoch ~/ 1000,
        'body': 'Updated',
        'sound': 'silent',
      });
      store.pauseWorkTimer(area, now: now);
      await restarted.refresh();
      expect(latest(), isEmpty);
      expect(restarted.state.value.needed, isFalse);
    },
  );

  test(
    'A task reminder or another timer cannot confirm an unscheduled timer',
    () async {
      final plan = store.addPlan(
        PlanDraft(title: 'Task', start: later, minutes: 600, notifyBefore: 0),
      );
      final child = store.addSubtask(plan, later, title: 'Child');
      final parent = WorkTarget.plan(plan, later);
      final subtask = WorkTarget.subtask(child);
      final early = later.subtract(const Duration(minutes: 10));
      store
        ..startWorkTimer(parent, now: now, endsAt: later, notify: true)
        ..startWorkTimer(subtask, now: now, endsAt: early, notify: true);
      session.limit = 2;
      expect(
        (await session.syncWorkTimer(parent, ask: true)).scheduled,
        isNull,
      );
      expect(
        (await session.syncWorkTimer(subtask, ask: false)).scheduled,
        early,
      );
      store.removeSubtask(child);
      expect(
        (await session.syncWorkTimer(parent, ask: false)).scheduled,
        later,
      );
      expect(
        (await session.syncTask(plan, ask: false)).scheduled,
        later.subtract(const Duration(hours: 2)),
      );
      store.setPlanDone(store.plansBetween(later, later).single, true);
      await session.refresh();
      expect(latest(), isEmpty);
    },
  );

  test('Muting timer alerts keeps task reminders and running timers', () async {
    final plan = store.addPlan(
      PlanDraft(title: 'Plan', start: later, minutes: 600, notifyBefore: 0),
    );
    store.startWorkTimer(area, now: now, endsAt: later, notify: true);
    await session.refresh(timerBody: body);
    final timerId = latest().singleWhere(
      (item) => (item['id'] as String).startsWith('denoti.timer.'),
    )['id'];
    session.timerNotifications = false;
    await session.refresh();
    expect(latest().single['id'], startsWith('denoti.plan.$plan.'));
    expect(store.workTimer(area)!.runningAt(now), isTrue);
    expect(store.workTimer(area)!.notify, isTrue);
    session.timerNotifications = true;
    await session.refresh();
    expect(latest().map((item) => item['id']), contains(timerId));
    expect(latest(), hasLength(2));
  });

  test(
    'Unavailable alerts never claim success or stop the local timer',
    () async {
      store.startWorkTimer(area, now: now, endsAt: later, notify: true);
      for (status in ['denied', 'unset', 'error']) {
        final receipt = await session.syncWorkTimer(area, ask: true);
        expect(receipt, (status: status, scheduled: null));
      }
      debugAppleServicesOverride = false;
      final receipt = await session.syncWorkTimer(area, ask: true);
      expect(receipt, (status: 'unset', scheduled: null));
      expect(calls, hasLength(3));
      expect(store.workTimer(area)!.runningAt(now), isTrue);
    },
  );
}
