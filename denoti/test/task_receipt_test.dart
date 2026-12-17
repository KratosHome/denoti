import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final now = DateTime.now();
  DateTime day(int offset, [int hour = 0, int minute = 0]) =>
      DateTime(now.year, now.month, now.day + 7 + offset, hour, minute);
  late JournalStore store;
  late AlertSession session;
  late int id;
  late List<MethodCall> calls;
  late Future<String> Function() reply;

  setUp(() {
    store = JournalStore.memory();
    session = alertsFor(store);
    id = store.addPlan(
      PlanDraft(
        title: 'Midnight task',
        start: day(0),
        minutes: 5,
        notifyBefore: 10,
        rule: Recurrence(unit: RepeatUnit.day, count: 3),
      ),
    );
    calls = [];
    reply = () async => 'ok';
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      expect(call.method, 'sync');
      calls.add(call);
      return reply();
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(alertsChannel, null);
    store.close();
  });

  test('The receipt uses the saved occurrence, even across midnight', () async {
    final one = await session.syncTask(id, ask: true, onlyDay: day(1));
    expect(one, (status: 'ok', scheduled: day(0, 23, 55)));
    expect(calls.single.arguments['requestPermission'], isTrue);
    expect(calls.single.arguments['alerts'], hasLength(3));
    final rest = await session.syncTask(id, ask: false, fromDay: day(2));
    expect(rest.scheduled, day(1, 23, 55));
    expect(calls.last.arguments['requestPermission'], isFalse);
    expect(calls, hasLength(2));
  });

  test('No receipt time for denied, unset, or failed requests', () async {
    for (final status in ['denied', 'unset', 'error']) {
      reply = () async => status;
      final receipt = await session.syncTask(id, ask: status != 'unset');
      expect(receipt, (status: status, scheduled: null));
      expect(session.state.value.status, status);
    }
    reply = () async => throw PlatformException(code: 'schedule_failed');
    final failed = await session.syncTask(id, ask: true);
    expect(failed, (status: 'error', scheduled: null));
    expect(calls, hasLength(4));
  });

  test('Only a matching submitted slot counts in a full queue', () async {
    session.limit = 1;
    final other = store.addPlan(
      PlanDraft(
        title: 'Earlier task',
        start: day(-1),
        minutes: 19 * 60,
        notifyBefore: 10,
      ),
    );
    final outside = await session.syncTask(id, ask: true);
    expect(outside, (status: 'ok', scheduled: null));
    expect(calls.single.arguments['alerts'], hasLength(1));
    final first = await session.syncTask(other, ask: false);
    expect(first.scheduled, day(-1, 18, 50));
    session.limit = 2;
    final later = await session.syncTask(id, ask: false, onlyDay: day(1));
    expect(later.scheduled, isNull);
    final next = await session.syncTask(id, ask: false);
    expect(next.scheduled, day(-1, 23, 55));
  });

  test('A completed repeat cannot borrow another repeat’s time', () async {
    store.setPlanDone(store.plansBetween(day(0), day(0)).single, true);
    final one = await session.syncTask(id, ask: false, onlyDay: day(0));
    expect(one.scheduled, isNull);
    final series = await session.syncTask(id, ask: false);
    expect(series.scheduled, day(0, 23, 55));
  });

  test('Concurrent saves keep the receipt of their own sync', () async {
    final started = Completer<void>();
    final decision = Completer<String>();
    reply = () {
      started.complete();
      return decision.future;
    };
    final first = session.syncTask(id, ask: true);
    await started.future;
    store.removePlan(store.plansBetween(day(0), day(0)).single, onlyThis: true);
    reply = () async => 'ok';
    final second = session.syncTask(id, ask: false);
    await Future<void>.value();
    expect(calls, hasLength(1));
    decision.complete('denied');
    expect(await first, (status: 'denied', scheduled: null));
    expect(await second, (status: 'ok', scheduled: day(0, 23, 55)));
    expect(calls, hasLength(2));
    expect(calls.first.arguments['alerts'], hasLength(3));
    expect(calls.last.arguments['alerts'], hasLength(2));
  });
}
