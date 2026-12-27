import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/track_reminder.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const cycleChannel = MethodChannel('app.denoti.journal/reminder');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late JournalStore store;
  late DateTime today, tomorrow;
  late List<MethodCall> calls;
  late List<Map> cycle;

  setUp(() {
    store = JournalStore.memory();
    final now = DateTime.now();
    today = DateTime(now.year, now.month, now.day);
    tomorrow = DateTime(now.year, now.month, now.day + 1);
    calls = [];
    cycle = [];
    messenger.setMockMethodCallHandler(cycleChannel, (call) async {
      cycle.add(call.arguments as Map);
      return true;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(cycleChannel, null);
    messenger.setMockMethodCallHandler(alertsChannel, null);
    store.close();
  });

  void respond(Future<Object?> Function(MethodCall) handler) {
    messenger.setMockMethodCallHandler(alertsChannel, (call) {
      calls.add(call);
      return handler(call);
    });
  }

  List<Map> alerts(MethodCall call) =>
      ((call.arguments as Map)['alerts'] as List).cast<Map>();

  PlanDraft exercise({int? before = 10, int minutes = 540}) => PlanDraft(
    title: 'Тренування',
    start: tomorrow,
    minutes: minutes,
    notifyBefore: before,
    rule: Recurrence(unit: RepeatUnit.day, count: 3),
  );

  testWidgets(
    'Launch and resume refresh both queues without asking for access',
    (tester) async {
      store
        ..setLanguage('uk')
        ..markStarted()
        ..addPlan(exercise());
      respond((_) async => 'unset');
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      expect(calls, isNotEmpty);
      expect(cycle, isNotEmpty);
      final launches = calls.length;
      final cycleLaunches = cycle.length;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(calls.length, greaterThan(launches));
      expect(cycle.length, greaterThan(cycleLaunches));
      expect(cycle.every((m) => m['requestPermission'] == false), isTrue);
      for (final call in calls) {
        expect(call.method, 'sync');
        expect(call.arguments['requestPermission'], isFalse);
        expect(alerts(call), hasLength(3));
      }
    },
  );

  testWidgets(
    'Incoming batches rebuild the local queue across denial, resume, edits and stops',
    (tester) async {
      final remote = JournalStore.memory();
      addTearDown(remote.close);
      final profile = SyncChange.uuid();
      final here = SyncChange.uuid(), there = SyncChange.uuid();
      final packets = <(String, Uint8List)>[];
      JournalSync connect(JournalStore db, String id, String peer) {
        final sync = db.openSync(
          profileId: profile,
          deviceId: id,
          peers: () => [peer],
          supportsAreaEntries: (_) => true,
          supportsGoals: (_) => true,
          supportsReminders: (_) => true,
          seal: (_, op, bytes) async {
            if (id == there) packets.add((op, Uint8List.fromList(bytes)));
            return Uint8List(40);
          },
        );
        addTearDown(sync.close);
        return sync;
      }

      final receiver = connect(store, here, there);
      final sender = connect(remote, there, here);
      await receiver.enable();
      await sender.enable();
      store
        ..setLanguage('uk')
        ..markStarted();
      for (final group in ['task', 'reminder', 'journal', 'goal']) {
        store.setSound(group, 'silent');
      }
      var status = 'denied';
      respond((_) async => status);
      const timerActivity = MethodChannel('app.denoti.journal/timer-activity');
      messenger.setMockMethodCallHandler(timerActivity, (call) async {
        if (call.method != 'settings') return null;
        return {'notifications': true, 'notificationsAllowed': status == 'ok'};
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(timerActivity, null),
      );
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tab-4')));
      await tester.pumpAndSettle();
      final account = tester
          .widget<SettingsPage>(find.byType(SettingsPage))
          .account;
      final incoming = account.onIncoming!;
      receiver.incomingRevision.addListener(incoming);
      addTearDown(() => receiver.incomingRevision.removeListener(incoming));

      Future<void> deliver() async {
        final before = calls.length;
        await sender.prepare();
        expect(packets, isNotEmpty);
        for (final (op, bytes) in packets) {
          expect(await receiver.receive(there, op, bytes), isTrue);
          expect(await receiver.receive(there, op, bytes), isTrue);
        }
        packets.clear();
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(calls, hasLength(before + 1));
      }

      PlanDraft task(int minutes, int offset) => PlanDraft(
        title: 'Move',
        start: tomorrow,
        minutes: minutes,
        notifyBefore: offset,
      );
      remote.addPlan(task(600, 10));
      final id = remote.addReminder(
        ReminderDraft(
          title: 'Water',
          start: tomorrow,
          times: [480],
          rule: Recurrence(unit: RepeatUnit.once),
          sound: 'system',
        ),
      );
      remote.setJournalReminder(
        const JournalReminder(evening: true),
        sound: 'system',
      );
      final goal = remote.saveWeeklyGoal(
        today,
        const GoalRule(
          name: 'Read',
          areaId: 'work',
          target: 1,
          weekdays: 127,
          sound: 'system',
        ),
      );
      await deliver();
      expect(alertsFor(store).state.value, (needed: true, status: 'denied'));
      status = 'ok';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(alertsFor(store).state.value, (needed: true, status: 'ok'));
      final queued = alerts(calls.last);
      expect(queued.map((a) => a['sound']), everyElement('silent'));
      final ids = queued.map((a) => a['id'] as String).toSet();
      expect(ids, hasLength(queued.length));
      for (final kind in ['plan', 'reminder', 'goal', 'journal']) {
        expect(ids, contains(startsWith('denoti.$kind.')));
      }

      PlanOccurrence plan() => remote.plansBetween(tomorrow, tomorrow).single;
      remote.updatePlan(plan(), task(720, 30), onlyThis: false);
      remote.pauseReminder(id, true);
      await deliver();
      final edited = alerts(calls.last);
      expect(edited.where((a) => a['body'] == 'Water'), isEmpty);
      expect(edited.singleWhere((a) => a['body'] == 'Move')['date'], [
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        11,
        30,
      ]);
      remote.setPlanDone(plan(), true);
      remote.setJournalReminder(const JournalReminder(), sound: 'system');
      remote.endWeeklyGoal(today, goal);
      remote.pauseReminder(id, false);
      await deliver();
      expect(alerts(calls.last).single['body'], 'Water');
      remote.removeReminder(id);
      remote.removePlan(plan(), onlyThis: false);
      await deliver();
      expect(alerts(calls.last), isEmpty);
      for (final call in calls) {
        expect(call.method, 'sync');
        expect(call.arguments['requestPermission'], isFalse);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  test('A full queue exposes the journal cutoff until a slot opens', () async {
    respond((_) async => 'ok');
    final id = store.addPlan(exercise());
    final session = alertsFor(store)..limit = 1;
    await session.refresh();
    expect(
      session.journalCutoff.value,
      DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 8, 50),
    );
    final task = store.plansBetween(tomorrow, tomorrow).single;
    expect(task.id, id);
    store.removePlan(task, onlyThis: false);
    await session.refresh();
    expect(session.journalCutoff.value, isNull);
  });

  test(
    'Saving while the initial sync is pending still updates journal alerts',
    () async {
      final started = Completer<void>(), resume = Completer<void>();
      respond((_) async {
        if (!started.isCompleted) {
          started.complete();
          await resume.future;
        }
        return 'ok';
      });
      store.setJournalReminder(
        const JournalReminder(evening: true, skipSaved: true),
        sound: 'silent',
      );
      final session = alertsFor(store);
      final initial = session.refresh(
        journalBody: StringsUk().journalPromptBody,
      );
      await started.future;
      store.save(today, (mood: 3, note: ''));
      final after = session.refresh(dayChanged: true);
      resume.complete();
      await Future.wait([initial, after]);
      expect(calls, hasLength(2));
      expect(alerts(calls.last).first['date'], [
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        21,
        0,
      ]);
    },
  );

  test('A burst of silent refreshes reads the newest schedule once after a slow write', () async {
    final started = Completer<void>(), finish = Completer<void>();
    respond((_) async {
      if (!started.isCompleted) {
        started.complete();
        await finish.future;
      }
      return 'ok';
    });
    final session = alertsFor(store);
    final initial = session.refresh();
    await started.future;
    store.addPlan(exercise());
    final changed = session.refresh();
    store.removePlan(
      store.plansBetween(tomorrow, tomorrow).single,
      onlyThis: false,
    );
    final cancelled = session.refresh();
    finish.complete();
    await Future.wait([initial, changed, cancelled]);
    expect(calls, hasLength(2));
    expect(alerts(calls.last), isEmpty);
    expect(calls.last.arguments['requestPermission'], isFalse);
  });

  test(
    'Editing and completing one occurrence replaces only its alert',
    () async {
      respond((_) async => 'ok');
      store.addPlan(exercise());
      await alertsFor(store).refresh();
      final initial = alerts(calls.single);
      expect(initial, hasLength(3));
      expect(calls.single.arguments['requestPermission'], isFalse);
      final item = store.plansBetween(tomorrow, tomorrow).single;
      store.updatePlan(
        item,
        exercise(minutes: 720, before: 30),
        onlyThis: true,
      );
      await alertsFor(store).refresh();
      final edited = alerts(calls.last);
      expect(edited.first['id'], initial.first['id']);
      expect(edited.first['date'], [
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        11,
        30,
      ]);
      expect(edited.skip(1), initial.skip(1));
      store.setPlanDone(item, true);
      await alertsFor(store).refresh();
      expect(alerts(calls.last), initial.skip(1));
      store.removePlan(item, onlyThis: false);
      await alertsFor(store).refresh();
      expect(alerts(calls.last), isEmpty);
      expect(alertsFor(store).state.value, (needed: false, status: 'ok'));
      expect(cycle, isEmpty);
    },
  );

  test(
    'A late permission reply cannot overwrite a newer cancellation',
    () async {
      final entered = Completer<void>(), reply = Completer<String>();
      respond((call) async {
        if (call.arguments['requestPermission'] == true) {
          entered.complete();
          return reply.future;
        }
        return 'ok';
      });
      store.addPlan(exercise());
      final first = alertsFor(store).refresh(ask: true);
      await entered.future;
      store.removePlan(
        store.plansBetween(tomorrow, tomorrow).single,
        onlyThis: false,
      );
      final newer = alertsFor(store).refresh();
      await Future<void>.value();
      expect(calls, hasLength(1));
      reply.complete('denied');
      await Future.wait([first, newer]);
      expect(calls, hasLength(2));
      expect(alerts(calls.first), hasLength(3));
      expect(calls.last.arguments['requestPermission'], isFalse);
      expect(alerts(calls.last), isEmpty);
      expect(alertsFor(store).state.value, (needed: false, status: 'ok'));
    },
  );

  test(
    'A platform error does not lose data or poison later refreshes',
    () async {
      respond((_) async => throw PlatformException(code: 'schedule_failed'));
      store.addPlan(exercise());
      await alertsFor(store).refresh();
      expect(alertsFor(store).state.value, (needed: true, status: 'error'));
      respond((_) async => 'ok');
      await alertsFor(store).refresh();
      expect(alertsFor(store).state.value, (needed: true, status: 'ok'));
      expect(alerts(calls.last), alerts(calls.first));
    },
  );

  testWidgets(
    'Denial retains the task and links to settings without asking twice',
    (tester) async {
      store.addPlan(exercise());
      respond((call) async => call.method == 'settings' ? true : 'denied');
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('uk'),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: Scaffold(body: AlertsWarning(store: store)),
        ),
      );
      await alertsFor(store).refresh(ask: true);
      await tester.pumpAndSettle();
      expect(alertsFor(store).state.value, (needed: true, status: 'denied'));
      expect(
        store.plansBetween(tomorrow, tomorrow).single.plan.notifyBefore,
        10,
      );
      final warning = find.byKey(const ValueKey('plans-notifications-warning'));
      expect(find.text(StringsUk().alertDenied), findsOneWidget);
      await tester.tap(warning);
      await tester.pumpAndSettle();
      expect(calls.map((c) => c.method), ['sync', 'settings']);
      respond((_) async => 'ok');
      await alertsFor(store).refresh();
      await tester.pumpAndSettle();
      expect(calls.last.arguments['requestPermission'], isFalse);
      expect(warning, findsNothing);
    },
  );

  test(
    'Plan and cycle share local WAV installation and use separate queues',
    () async {
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      store
        ..setTrackerSettings(
          const TrackerSettings(cycle: true, cycleLength: 28, reminders: true),
        )
        ..putPeriod(Period(start: yesterday, end: today))
        ..setSound('cycle', 'tide')
        ..setSound('task', 'dew')
        ..addPlan(exercise());
      respond((call) async => call.method == 'installSounds' ? true : 'ok');
      final syncCycle = syncTrackReminder(store, StringsUk());
      await alertsFor(store).refresh();
      expect(await syncCycle, isTrue);
      expect(calls.map((call) => call.method), ['installSounds', 'sync']);
      final files = calls.first.arguments as Map;
      expect(files.keys, unorderedEquals(['dew', 'orbit', 'chime', 'tide']));
      for (final bytes in files.values.cast<Uint8List>()) {
        expect(String.fromCharCodes(bytes.take(4)), 'RIFF');
        expect(String.fromCharCodes(bytes.skip(8).take(4)), 'WAVE');
      }
      expect(cycle.single['body'], StringsUk().reminderBody);
      expect(cycle.single['date'], isNotNull);
      expect(cycle.single['sound'], 'tide');
      expect(cycle.single['requestPermission'], isFalse);
      final taskAlerts = alerts(calls.last);
      expect(taskAlerts, hasLength(3));
      expect(taskAlerts.map((a) => a['sound']), everyElement('dew'));
      expect(
        taskAlerts.map((a) => a['id']),
        everyElement(startsWith('denoti.plan.')),
      );
      store.removePlan(
        store.plansBetween(tomorrow, tomorrow).single,
        onlyThis: false,
      );
      await alertsFor(store).refresh();
      expect(alerts(calls.last), isEmpty);
      expect(cycle, hasLength(1));
    },
  );
}
