import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late DateTime now;
  late WorkTarget work, sport;
  late List<Map> pending;
  late int failuresLeft;
  late int installs;

  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    now = DateTime.now();
    final day = DateUtils.dateOnly(now);
    work = WorkTarget.area('work', day);
    sport = WorkTarget.area('sport', day);
    pending = [];
    failuresLeft = 0;
    installs = 0;
    const activity = MethodChannel('app.denoti.journal/timer-activity');
    messenger.setMockMethodCallHandler(activity, (call) async {
      if (call.method != 'settings') return null;
      return {'notifications': true, 'notificationsAllowed': true};
    });
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'installSounds') {
        installs++;
        if (installs == 1) {
          throw PlatformException(code: 'sound-install-failed');
        }
        return true;
      }
      if (call.method != 'sync') throw UnsupportedError(call.method);
      if (failuresLeft > 0) {
        failuresLeft--;
        throw PlatformException(code: 'queue-not-replaced');
      }
      pending = (call.arguments['alerts'] as List).cast<Map>();
      return 'ok';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(activity, null);
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  void start(WorkTarget target, int hours, {String sound = 'system'}) {
    store.startWorkTimer(
      target,
      now: now,
      endsAt: now.add(Duration(hours: hours)),
      notify: true,
      sound: sound,
    );
  }

  test(
    'A failed melody install preserves the timer and permits recovery',
    () async {
      final session = alertsFor(store);
      start(work, 2);
      start(sport, 3, sound: 'dew');
      await session.refresh();
      expect(installs, 1);
      expect(store.workTimer(sport)!.sound, 'dew');
      final firstBatch = pending;
      await session.refresh();
      expect(installs, 2);
      expect(pending.last['sound'], 'dew');
      store.pauseWorkTimer(sport, now: now.add(const Duration(minutes: 3)));
      await session.refresh();
      expect(session.state.value.status, 'ok');
      final unaffected = pending.single;
      expect(unaffected['sound'], 'system');
      expect(firstBatch, hasLength(2));
      expect(firstBatch.first, unaffected);
      expect(firstBatch.last['sound'], 'system');
    },
  );

  test(
    'Losing the native channel cannot confirm the last cancellation',
    () async {
      final session = alertsFor(store);
      start(work, 2);
      await session.refresh();
      expect(pending, hasLength(1));
      store.pauseWorkTimer(work, now: now.add(const Duration(minutes: 3)));
      messenger.setMockMethodCallHandler(alertsChannel, null);
      await session.refresh();
      expect(session.state.value, (status: 'error', needed: true));
    },
  );

  for (final keepSecond in [true, false]) {
    testWidgets(
      'Failed cancellation recovers with ${keepSecond ? 'one timer' : 'no timers'} left',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        start(work, 2);
        if (keepSecond) start(sport, 3);
        await tester.pumpWidget(Denoti(store: store));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('tab-1')));
        await tester.pumpAndSettle();
        expect(pending, hasLength(keepSecond ? 2 : 1));
        final remaining = pending.skip(1).toList();
        final warning = find.byKey(
          const ValueKey('plans-notifications-warning'),
        );
        expect(warning, findsNothing);

        store.pauseWorkTimer(work, now: now.add(const Duration(minutes: 3)));
        failuresLeft = 2;
        await alertsFor(store).refresh();
        await tester.pumpAndSettle();
        expect(failuresLeft, 1);
        expect(store.workTimer(work)!.startedAt, isNull);
        expect(warning, findsOneWidget);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(failuresLeft, 0);
        expect(warning, findsOneWidget);
        expect(pending, hasLength(keepSecond ? 2 : 1));
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        expect(pending, remaining);
        expect(warning, findsNothing);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(pending, remaining);
        expect(warning, findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }
}
