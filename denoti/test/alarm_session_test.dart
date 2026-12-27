import 'dart:async';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final uk = StringsUk();
  late JournalStore store;
  late AlarmDraft daily;
  late List<MethodCall> calls, alerts;
  late Map<String, Object> snapshot;
  late Future<Object?> Function(MethodCall) respond;
  late String alertPermission;

  setUp(() {
    store = JournalStore.memory();
    daily = AlarmDraft(
      title: 'Прокинутися',
      start: DateTime.now(),
      minutes: 450,
      rule: Recurrence(unit: RepeatUnit.day),
    );
    calls = [];
    alerts = [];
    snapshot = {'mode': 'alarm', 'status': 'ok'};
    alertPermission = 'unset';
    respond = (call) async => switch (call.method) {
      'control' || 'settings' => true,
      _ => snapshot,
    };
    messenger.setMockMethodCallHandler(alarmsChannel, (call) {
      calls.add(call);
      return respond(call);
    });
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      alerts.add(call);
      return call.method == 'sync' ? alertPermission : true;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(alarmsChannel, null);
    messenger.setMockMethodCallHandler(alertsChannel, null);
    store.close();
  });

  Map lastSync() => calls.lastWhere((c) => c.method == 'sync').arguments as Map;
  List<Map> slots() => (lastSync()['alarms'] as List).cast<Map>();

  AlarmDraft edit({
    String? title,
    int? minutes,
    Recurrence? rule,
    bool snooze = true,
  }) => AlarmDraft(
    title: title ?? daily.title,
    start: daily.start,
    minutes: minutes ?? daily.minutes,
    rule: rule ?? daily.rule,
    snooze: snooze,
  );

  for (final mode in ['alarm', 'reminder']) {
    test(
      '$mode resets a changed series once and preserves other snoozes',
      () async {
        final changed = store.addAlarm(daily);
        final kept = store.addAlarm(daily);
        final due = DateTime.now().add(const Duration(minutes: 10));
        snapshot['mode'] = mode;
        snapshot['snoozed'] = {
          '$changed': due.millisecondsSinceEpoch,
          '$kept': due.millisecondsSinceEpoch,
        };
        final session = alarmsFor(store);
        await session.refresh(uk);
        expect(session.state.value.snoozed.keys, containsAll([changed, kept]));
        store.updateAlarm(changed, edit(title: 'Renamed'));
        await session.refresh(uk);
        expect(lastSync()['cancelIds'], isEmpty);
        expect(session.state.value.snoozed.keys, containsAll([changed, kept]));

        final moved = edit(minutes: 510);
        store.updateAlarm(changed, moved);
        await session.refresh(uk);
        expect(lastSync()['cancelIds'], [changed]);
        expect(lastSync()['requestPermission'], isFalse);
        expect(lastSync()['activeIds'], containsAll([changed, kept]));
        expect(session.state.value.snoozed.keys, [kept]);
        expect(slots().where((s) => s['id'] == changed).first['date'].skip(3), [
          8,
          30,
        ]);
        snapshot['snoozed'] = {'$kept': due.millisecondsSinceEpoch};
        store.updateAlarm(changed, moved);
        await session.refresh(uk);
        expect(lastSync()['cancelIds'], isEmpty);

        snapshot['ringing'] = [changed, kept];
        snapshot['snoozedRinging'] = [changed];
        store.updateAlarm(
          changed,
          edit(
            minutes: 510,
            rule: Recurrence(unit: RepeatUnit.day, interval: 2),
          ),
        );
        await session.snapshot();
        expect(session.state.value.ringing, {kept});
        expect(session.state.value.snoozedRinging, isEmpty);
        expect(await session.control('snooze', changed), isFalse);
        expect(calls.where((c) => c.method == 'control'), isEmpty);
        await session.refresh(uk);
        expect(lastSync()['cancelIds'], [changed]);
        expect(session.state.value.ringing, {kept});
        store.pauseAlarm(changed, true);
        store.removeAlarm(kept);
        await session.refresh(uk);
        expect(lastSync()['cancelIds'], unorderedEquals([changed, kept]));
        expect(lastSync()['activeIds'], isEmpty);
        expect(slots(), isEmpty);
        expect(session.state.value.ringing, isEmpty);
        expect(session.state.value.snoozed, isEmpty);
        expect(alertsFor(store).limit, 60);
      },
    );
  }

  test('A failed reset survives polling and a restart', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-alarm-retry-');
    addTearDown(() => dir.deleteSync(recursive: true));
    store.close();
    store = JournalStore.open(dir);
    final id = store.addAlarm(daily);
    final due = DateTime.now().add(const Duration(minutes: 10));
    snapshot['snoozed'] = {'$id': due.millisecondsSinceEpoch};
    final session = alarmsFor(store);
    await session.refresh(uk);
    store.updateAlarm(id, edit(snooze: false));
    snapshot['status'] = 'error';
    await session.refresh(uk);
    expect(lastSync()['cancelIds'], [id]);
    expect(session.state.value.status, 'error');
    snapshot['status'] = 'ok';
    await session.snapshot();
    expect(session.state.value.snoozed, isEmpty);
    store.close();
    store = JournalStore.open(dir);
    final reopened = alarmsFor(store);
    await reopened.snapshot();
    expect(reopened.state.value.snoozed, isEmpty);
    await reopened.refresh(uk);
    expect(lastSync()['cancelIds'], [id]);
    await reopened.refresh(uk);
    expect(lastSync()['cancelIds'], isEmpty);
  });

  for (final status in ['denied', 'unset']) {
    test('An AlarmKit reset needs explicit confirmation when $status', () async {
      final id = store.addAlarm(daily);
      store.pauseAlarm(id, true);
      final session = alarmsFor(store);
      snapshot['status'] = status;
      await session.refresh(uk);
      expect(store.pendingAlarmCancellations.keys, [id]);
      snapshot['cancellationsConfirmed'] = false;
      await session.refresh(uk);
      expect(store.pendingAlarmCancellations.keys, [id]);
      snapshot['cancellationsConfirmed'] = true;
      await session.refresh(uk);
      expect(lastSync()['cancelIds'], [id]);
      expect(lastSync()['requestPermission'], isFalse);
      expect(store.pendingAlarmCancellations, isEmpty);
      expect(session.state.value.status, status);
    });

    test('The fallback removes old requests even when $status', () async {
      final id = store.addAlarm(daily);
      store.removeAlarm(id);
      snapshot = {'mode': 'reminder', 'status': status};
      final session = alarmsFor(store);
      await session.refresh(uk);
      expect(lastSync()['cancelIds'], [id]);
      expect(lastSync()['requestPermission'], isFalse);
      expect(store.pendingAlarmCancellations, isEmpty);
      expect(session.state.value.status, status);
    });
  }

  test(
    'A late receipt cannot clear a second change to the same alarm',
    () async {
      final id = store.addAlarm(daily);
      final session = alarmsFor(store);
      await session.refresh(uk);
      final sent = Completer<void>(), release = Completer<void>();
      respond = (call) async {
        if (call.method == 'sync' && !sent.isCompleted) {
          sent.complete();
          await release.future;
        }
        return snapshot;
      };
      store.updateAlarm(id, edit(minutes: 480));
      final first = session.refresh(uk);
      await sent.future;
      expect(lastSync()['cancelIds'], [id]);
      store.updateAlarm(id, edit(minutes: 495));
      snapshot['ringing'] = [id];
      release.complete();
      await first;
      expect(store.pendingAlarmCancellations.keys, [id]);
      expect(session.state.value.ringing, isEmpty);
      await session.refresh(uk);
      expect(lastSync()['cancelIds'], [id]);
      expect(store.pendingAlarmCancellations, isEmpty);
      expect((slots().single['date'] as List).skip(3), [8, 15]);
    },
  );

  test(
    'Removing the last alarm retries a failed native cancellation',
    () async {
      final id = store.addAlarm(daily);
      final session = alarmsFor(store);
      await session.refresh(uk);
      store.removeAlarm(id);
      respond = (_) async => throw PlatformException(code: 'unavailable');
      await session.refresh(uk);
      expect(lastSync()['cancelIds'], [id]);
      expect(session.state.value.status, 'error');
      expect(session.state.value.needed, isTrue);
      expect(store.pendingAlarmCancellations.keys, [id]);
      respond = (_) async => snapshot;
      await session.refresh(uk);
      expect(lastSync()['cancelIds'], [id]);
      expect(slots(), isEmpty);
      expect(session.state.value.needed, isFalse);
      expect(store.pendingAlarmCancellations, isEmpty);
    },
  );

  test('Native weekly alarms keep their own authorization and sound', () async {
    final id = store.addAlarm(daily);
    store.setSound('alarm', 'dew');
    await alarmsFor(store).refresh(uk);
    expect(calls.map((c) => c.method), ['snapshot', 'sync']);
    expect(lastSync()['requestPermission'], isFalse);
    expect(lastSync()['stopLabel'], uk.alarmStop);
    expect(lastSync()['snoozeLabel'], uk.alarmSnooze);
    expect(lastSync()['activeIds'], [id]);
    final slot = slots().single;
    expect(slot['weekdays'], [1, 2, 3, 4, 5, 6, 7]);
    expect(slot['id'], id);
    expect(slot['sound'], 'dew');
    expect(slot['snooze'], isTrue);
    expect((slot['date'] as List).skip(3), [7, 30]);
    expect(alerts, isEmpty);
    expect(alertsFor(store).limit, 60);
    expect(alarmsFor(store).state.value.fallback, isFalse);
    expect(alarmsFor(store).state.value.needed, isTrue);
    expect(alarmsFor(store).state.value.blocked, isFalse);
  });

  test(
    'Fallback shares permission and returns its capacity on disable',
    () async {
      final id = store.addAlarm(daily);
      store.addReminder(
        ReminderDraft(
          title: 'Water',
          start: daily.start,
          times: const [900],
          rule: daily.rule,
        ),
      );
      respond = (call) async {
        if (call.method == 'sync' &&
            call.arguments['requestPermission'] == true) {
          alertPermission = 'ok';
        }
        return {'mode': 'reminder', 'status': alertPermission};
      };
      await alarmsFor(store).refresh(uk, ask: true);
      expect(alarmsFor(store).state.value.fallback, isTrue);
      expect(alarmsFor(store).state.value.status, 'ok');
      expect(lastSync()['reminderLabel'], uk.reminderLabel);
      expect(slots(), hasLength(24));
      expect(slots().map((slot) => slot['weekdays']), everyElement(isEmpty));
      expect(alertsFor(store).limit, 35);
      expect(alertsFor(store).state.value.status, 'ok');
      expect(alerts.last.arguments['alerts'], hasLength(35));
      expect(
        alerts.every((c) => c.arguments['requestPermission'] == false),
        isTrue,
      );
      store.pauseAlarm(id, true);
      await alarmsFor(store).refresh(uk, cancelIds: [id]);
      expect(slots(), isEmpty);
      expect(lastSync()['activeIds'], isEmpty);
      expect(lastSync()['cancelIds'], [id]);
      expect(lastSync()['requestPermission'], isFalse);
      expect(alarmsFor(store).state.value.needed, isFalse);
      expect(alertsFor(store).limit, 60);
      expect(alerts.last.arguments['alerts'], hasLength(60));
    },
  );

  test(
    'Capacity warning survives polling and clears after a successful sync',
    () async {
      snapshot['mode'] = 'reminder';
      alertPermission = 'ok';
      final ids = [for (var i = 0; i < 25; i++) store.addAlarm(daily)];
      await alarmsFor(store).refresh(uk);
      expect(slots().map((slot) => slot['id']), ids.take(24));
      expect(alarmsFor(store).state.value.status, 'limit');
      await alarmsFor(store).snapshot();
      expect(alarmsFor(store).state.value.message(uk), uk.alarmLimit);
      store.removeAlarm(ids.last);
      await alarmsFor(store).refresh(uk, cancelIds: [ids.last]);
      expect(alarmsFor(store).state.value.status, 'ok');
      expect(store.alarms(), hasLength(24));
    },
  );

  testWidgets(
    'A denied alarm keeps its data and opens settings without another prompt',
    (tester) async {
      final id = store.addAlarm(daily);
      snapshot['status'] = 'denied';
      await alarmsFor(store).refresh(uk, ask: true);
      expect(lastSync()['requestPermission'], isTrue);
      expect(alarmsFor(store).state.value.blocked, isTrue);
      expect(alarmsFor(store).state.value.message(uk), uk.alarmDenied);
      expect(store.alarms().single.id, id);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('uk'),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => enableAlarms(context, store),
                child: const Text('Enable'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Enable'));
      await tester.pumpAndSettle();
      expect(calls.map((c) => c.method), ['snapshot', 'sync', 'settings']);
      snapshot['status'] = 'ok';
      await alarmsFor(store).refresh(uk);
      expect(lastSync()['requestPermission'], isFalse);
      expect(slots().single['id'], id);
      expect(alarmsFor(store).state.value.blocked, isFalse);
    },
  );

  test(
    'A late authorization result cannot resurrect a deleted alarm',
    () async {
      final id = store.addAlarm(daily);
      final prompt = Completer<void>(), decision = Completer<void>();
      respond = (call) async {
        if (call.method == 'sync' &&
            call.arguments['requestPermission'] == true) {
          prompt.complete();
          await decision.future;
        }
        return snapshot;
      };
      final initial = alarmsFor(store).refresh(uk, ask: true);
      await prompt.future;
      store.removeAlarm(id);
      final cancel = alarmsFor(store).refresh(uk, cancelIds: [id]);
      await Future<void>.value();
      expect(calls.where((c) => c.method == 'sync'), hasLength(1));
      decision.complete();
      await Future.wait([initial, cancel]);
      expect(slots(), isEmpty);
      expect(lastSync()['cancelIds'], [id]);
      expect(alarmsFor(store).state.value.needed, isFalse);
    },
  );

  test(
    'Snooze and stop read back native state without changing the series',
    () async {
      final id = store.addAlarm(daily);
      final paused = store.addAlarm(daily);
      store.pauseAlarm(paused, true);
      snapshot['ringing'] = [id, paused, 10000];
      await alarmsFor(store).refresh(uk);
      expect(alarmsFor(store).state.value.ringing, {id});
      final until = DateTime.now()
          .add(const Duration(minutes: 10))
          .millisecondsSinceEpoch;
      snapshot = {
        'mode': 'alarm',
        'status': 'ok',
        'snoozed': {'$id': until, '$paused': until, '10000': until},
      };
      expect(await alarmsFor(store).control('snooze', id), isTrue);
      expect(alarmsFor(store).state.value.ringing, isEmpty);
      expect(alarmsFor(store).state.value.snoozed, {
        id: DateTime.fromMillisecondsSinceEpoch(until),
      });
      snapshot = {
        'mode': 'alarm',
        'status': 'ok',
        'ringing': [id],
        'snoozedRinging': [id, paused],
      };
      await alarmsFor(store).snapshot();
      expect(alarmsFor(store).state.value.snoozed, isEmpty);
      expect(alarmsFor(store).state.value.snoozedRinging, {id});
      snapshot = {'mode': 'alarm', 'status': 'ok'};
      expect(await alarmsFor(store).control('stop', id), isTrue);
      expect(await alarmsFor(store).control('invalid', id), isFalse);
      expect(
        calls.where((c) => c.method == 'control').map((c) => c.arguments),
        [
          {'action': 'snooze', 'id': id},
          {'action': 'stop', 'id': id},
        ],
      );
      expect(alarmsFor(store).state.value.ringing, isEmpty);
      expect(alarmsFor(store).state.value.snoozedRinging, isEmpty);
      await alarmsFor(store).refresh(uk);
      expect(slots().single['id'], id);
      expect(store.alarms().first.draft.rule, daily.rule);
    },
  );

  test(
    'Channel failures keep the stored alarm and allow a later retry',
    () async {
      final id = store.addAlarm(daily);
      respond = (call) async {
        if (call.method == 'snapshot') return snapshot;
        throw PlatformException(code: 'schedule_failed');
      };
      await alarmsFor(store).refresh(uk);
      final failed = slots();
      expect(alarmsFor(store).state.value.status, 'error');
      expect(store.alarms().single.id, id);
      expect(store.alarms().single.paused, isFalse);
      await alarmsFor(store).snapshot();
      expect(alarmsFor(store).state.value.status, 'error');
      respond = (_) async => snapshot;
      await alarmsFor(store).refresh(uk);
      expect(alarmsFor(store).state.value.status, 'ok');
      expect(slots(), failed);
      snapshot['ringing'] = [id];
      await alarmsFor(store).snapshot();
      respond = (_) async => throw PlatformException(code: 'unavailable');
      await alarmsFor(store).snapshot();
      expect(alarmsFor(store).state.value.ringing, {id});
      expect(await alarmsFor(store).control('stop', id), isFalse);
      expect(store.alarms().single.id, id);
    },
  );
}
