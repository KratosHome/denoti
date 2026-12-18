import 'package:denoti/data/alarm_schedule.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late DateTime tomorrow;
  late Map<String, Object> snapshot;
  final syncs = <Map>[];
  final actions = <Map>[];

  setUp(() {
    final now = DateTime.now();
    tomorrow = DateTime(now.year, now.month, now.day + 1);
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    syncs.clear();
    actions.clear();
    snapshot = {'mode': 'alarm', 'status': 'ok'};
    messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
      if (call.method == 'sync') syncs.add(call.arguments as Map);
      if (call.method == 'control') {
        actions.add(call.arguments as Map);
        snapshot.remove('ringing');
        snapshot.remove('snoozedRinging');
        return true;
      }
      return snapshot;
    });
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      return call.method == 'sync' ? snapshot['status'] : true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alarmsChannel, null);
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  int schedule(int hour, {String? sound, DateTime? start}) => store.addAlarm(
    AlarmDraft(
      title: 'Підйом $hour',
      start: start ?? tomorrow,
      minutes: hour * 60,
      rule: Recurrence(unit: RepeatUnit.day),
      sound: sound,
    ),
  );

  Future<void> tap(WidgetTester tester, String id) async {
    final control = _key(id);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(tester.element(control), alignment: .5);
      await tester.pumpAndSettle();
    }
    await tester.tap(control);
    await tester.pumpAndSettle();
  }

  Future<Strings> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    await tap(tester, 'tab-1');
    await tap(tester, 'plans-alarms');
    return Strings.of(tester.element(_key('plans-alarms')));
  }

  Finder header(String time) =>
      find.descendant(of: _key('alarm-header'), matching: find.text(time));

  testWidgets('07:00 preview offers 07:10 once and never writes a snooze', (
    tester,
  ) async {
    schedule(7);
    await open(tester);
    expect(header('07:00'), findsOneWidget);
    final before = syncs.length;
    await tap(tester, 'alarm-check');
    expect(find.text('07:00'), findsOneWidget);
    await tap(tester, 'alarm-ring-snooze');
    expect(find.text('07:10'), findsOneWidget);
    expect(_key('alarm-ring-snooze'), findsNothing);
    await tap(tester, 'alarm-ring-stop');
    expect(header('07:00'), findsOneWidget);
    expect(actions, isEmpty);
    expect(syncs, hasLength(before));
  });

  for (final mode in ['alarm', 'reminder']) {
    testWidgets(
      '$mode ignores stale deferred signals after disabling one alarm',
      (tester) async {
        final waking = schedule(7);
        final later = schedule(8);
        final deferred = DateTime.now().add(const Duration(minutes: 10));
        snapshot['mode'] = mode;
        snapshot['snoozed'] = {'$waking': deferred.millisecondsSinceEpoch};
        final s = await open(tester);
        expect(find.text(s.alarmSnoozed), findsOneWidget);
        expect(_key('alarm-cancel-snooze-$waking'), findsOneWidget);
        await tap(tester, 'alarm-toggle-$waking');
        final request = syncs.last;
        expect(request['cancelIds'], [waking]);
        expect(request['activeIds'], [later]);
        expect(request['requestPermission'], isFalse);
        expect(
          (request['alarms'] as List).map((a) => a['id']),
          everyElement(later),
        );
        snapshot['ringing'] = [waking];
        snapshot['snoozedRinging'] = [waking];
        await alarmsFor(store).snapshot();
        await tester.pumpAndSettle();
        expect(alarmsFor(store).state.value.snoozed, isEmpty);
        expect(_key('alarm-ring-stop'), findsNothing);
        expect(_key('alarm-cancel-snooze-$waking'), findsNothing);
        expect(header('08:00'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'After settings restore access the fallback keeps the custom sound',
    (tester) async {
      const sound = 'custom_bc70cff1-c228-46dc-8991-1caa248b4602.wav';
      store.addSound(sound, 'Ранок');
      final id = schedule(7, sound: sound);
      snapshot = {'mode': 'reminder', 'status': 'denied'};
      final s = await open(tester);
      expect(find.text(s.alertDenied), findsOneWidget);
      expect(header('07:00'), findsNothing);
      final before = syncs.length;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      snapshot['status'] = 'ok';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(syncs.length, greaterThan(before));
      expect(syncs.last['requestPermission'], isFalse);
      final slots = syncs.last['alarms'] as List;
      expect(slots, isNotEmpty);
      expect(slots.first['id'], id);
      expect(slots.first['sound'], sound);
      expect(find.text(s.alertDenied), findsNothing);
      expect(header('07:00'), findsOneWidget);
    },
  );

  testWidgets('A failed status check retries until an external stop arrives', (
    tester,
  ) async {
    final id = schedule(7);
    snapshot['ringing'] = [id];
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    expect(_key('alarm-ring-stop'), findsOneWidget);

    var attempts = 0;
    snapshot.remove('ringing');
    messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
      if (call.method == 'snapshot' && ++attempts == 1) return null;
      return snapshot;
    });
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(attempts, 1);
    expect(_key('alarm-ring-stop'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(_key('alarm-ring-stop'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(attempts, 2);
  });

  testWidgets(
    'A native time zone change rebuilds the schedule without prompting',
    (t) async {
      final id = schedule(7);
      await open(t);
      syncs.clear();
      await messenger.handlePlatformMessage(
        alarmsChannel.name,
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('timeZoneChanged'),
        ),
        null,
      );
      await t.pumpAndSettle();
      expect(syncs.single['requestPermission'], isFalse);
      expect(syncs.single['activeIds'], [id]);
      expect((syncs.single['alarms'] as List).single['date'], [
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        7,
        0,
      ]);
    },
  );

  test(
    'A failed notification sound install cannot replace an alarm melody',
    () async {
      final paused = schedule(7);
      final kept = schedule(8, sound: 'dew');
      store.pauseAlarm(paused, true);
      messenger.setMockMethodCallHandler(alertsChannel, (call) async {
        if (call.method == 'installSounds') return false;
        return 'ok';
      });
      final session = alarmsFor(store);
      await session.refresh(
        lookupStrings(const Locale('uk')),
        cancelIds: [paused],
      );
      expect(syncs.last['cancelIds'], [paused]);
      expect(syncs.last['activeIds'], [kept]);
      expect((syncs.last['alarms'] as List).single['sound'], 'dew');
      expect(session.state.value.status, 'ok');
      expect(session.state.value.soundFallback, isFalse);
      snapshot['soundFallback'] = true;
      await session.refresh(lookupStrings(const Locale('uk')));
      expect((syncs.last['alarms'] as List).single['sound'], 'dew');
      expect(session.state.value.soundFallback, isTrue);
      await session.snapshot();
      expect(session.state.value.soundFallback, isTrue);
      snapshot['soundFallback'] = false;
      await session.refresh(lookupStrings(const Locale('uk')));
      expect((syncs.last['alarms'] as List).single['sound'], 'dew');
      expect(session.state.value.soundFallback, isFalse);
    },
  );

  for (final mode in ['alarm', 'reminder']) {
    test('All four melodies reach $mode with independent overrides', () async {
      snapshot['mode'] = mode;
      store.setSound('alarm', 'orbit');
      final inherited = schedule(5);
      final ids = {
        for (final (i, name) in builtInSounds.indexed)
          schedule(6 + i, sound: name): name,
        schedule(10, sound: 'system'): 'system',
      };
      final session = alarmsFor(store);
      for (final group in ['orbit', 'dew']) {
        store.setSound('alarm', group);
        await session.refresh(lookupStrings(const Locale('uk')));
        final rows = (syncs.last['alarms'] as List).cast<Map>();
        final selected = {inherited: group, ...ids};
        expect(rows.map((row) => row['id']).toSet(), selected.keys.toSet());
        for (final row in rows) {
          expect(row['sound'], selected[row['id']]);
        }
      }
    });
  }

  testWidgets('Stopping a deferred signal preserves the next local 07:00', (
    tester,
  ) async {
    final id = schedule(7, start: DateTime(2026));
    snapshot['ringing'] = [id];
    snapshot['snoozedRinging'] = [id];
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    expect(_key('alarm-ring-snooze'), findsNothing);
    await tap(tester, 'alarm-ring-stop');
    expect(actions.single, {'action': 'stop', 'id': id});
    final item = store.alarms().single;
    expect(item.paused, isFalse);
    // Cross both spring and autumn clock changes in Europe and North America.
    for (final at in [
      DateTime(2026, 3, 7, 7, 10),
      DateTime(2026, 3, 28, 7, 10),
      DateTime(2026, 10, 24, 7, 10),
      DateTime(2026, 10, 31, 7, 10),
    ]) {
      final next = DateTime(at.year, at.month, at.day + 1, 7);
      expect(nextAlarm(item.draft, at.toUtc()), next);
      for (final native in [true, false]) {
        final queue = plannedAlarms(store, at.toUtc(), nativeWeekly: native);
        expect(queue.first['date'], [next.year, next.month, next.day, 7, 0]);
        expect(
          queue.map((slot) => (slot['date'] as List).skip(3)),
          everyElement([7, 0]),
        );
      }
    }
  });
}
