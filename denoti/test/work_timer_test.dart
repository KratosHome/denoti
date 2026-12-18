import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/work_timer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> follow(List<String> keys) async {
    for (final name in keys) {
      final control = _key(name);
      expect(control, findsOneWidget, reason: name);
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
      expect(control.hitTestable(), findsOneWidget, reason: name);
      await tap(control);
      await pumpAndSettle();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final s = StringsUk();
  final day = DateUtils.dateOnly(DateTime.now());
  late JournalStore store;
  late WorkTarget target;
  late List<Map> syncs;
  late String status;
  String settings() => 'work-timer-${target.key}';
  Finder readout() => _key('work-status-${target.key}');

  void expectElapsed(String value) {
    expect(
      find.descendant(
        of: readout(),
        matching: find.text(value),
        matchRoot: true,
      ),
      findsOneWidget,
    );
  }

  Future<WorkTimer> toggle(WidgetTester tester, {required bool running}) async {
    final control = _key('work-toggle-${target.key}');
    void expectIcon(bool active) {
      expect(
        find.descendant(
          of: control,
          matching: find.byIcon(
            active ? Icons.pause_rounded : Icons.play_arrow_rounded,
          ),
        ),
        findsOneWidget,
      );
    }

    expectIcon(!running);
    expect(control.hitTestable(), findsOneWidget);
    await tester.tap(control);
    await tester.pumpAndSettle();
    expectIcon(running);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(control.hitTestable(), findsOneWidget);
    expect(_key(settings()).hitTestable(), findsOneWidget);
    final timer = store.workTimer(target)!;
    expect(timer.runningAt(DateTime.now()), running);
    return timer;
  }

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  setUp(() {
    store = JournalStore.memory()..setLanguage('uk');
    target = WorkTarget.area('work', day);
    syncs = [];
    status = 'ok';
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'installSounds') return true;
      if (call.method == 'sync') {
        syncs.add(call.arguments as Map);
        return status;
      }
      throw UnsupportedError(call.method);
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(320, 568),
    bool rtl = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    if (rtl) {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(rtl ? 'ar' : 'uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        theme: ThemeData(fontFamily: 'Manrope', brightness: Brightness.dark),
        home: Scaffold(
          body: Center(
            child: WorkTimerButton(
              store: store,
              target: target,
              title: 'Робота ' * 20,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'A single tap starts, pauses or resumes, with no blocking popup',
    (tester) async {
      await open(tester);
      expect(store.workTimer(target), isNull);
      expectElapsed('00:00:00');
      final timer = await toggle(tester, running: true);
      expect(timer.endsAt, isNull);
      final paused = await toggle(tester, running: false);
      expect(paused.startedAt, isNull);
      final held = paused.elapsed(DateTime.now());
      final resumed = await toggle(tester, running: true);
      expect(resumed.elapsed(resumed.startedAt!), held);
      expect(syncs, isEmpty);
    },
  );

  testWidgets('Two taps before the next frame start and pause exactly once', (
    tester,
  ) async {
    await open(tester);
    final button = _key('work-toggle-${target.key}');
    await tester.tap(button);
    expect(store.workTimer(target)!.runningAt(DateTime.now()), isTrue);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(store.workTimer(target)!.startedAt, isNull);
    expect(button.hitTestable(), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(syncs, isEmpty);
  });

  testWidgets(
    'Stopwatch survives app switches and external updates. Reset is explicit.',
    (tester) async {
      await open(tester);
      final timer = await toggle(tester, running: true);
      final lifecycle = tester.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(store.workTimer(target)!.startedAt, timer.startedAt);
      const elapsed = Duration(hours: 1, minutes: 4, seconds: 7);
      store.pauseWorkTimer(target, now: timer.startedAt!.add(elapsed));
      await tester.pumpAndSettle();
      expectElapsed('01:04:07');
      await tester.follow([settings()]);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(s.paused), findsOneWidget);
      await tester.follow(['work-start', settings(), 'work-pause']);
      final paused = store.workTimer(target)!;
      expect(paused.elapsed(DateTime.now()), greaterThanOrEqualTo(elapsed));
      expect(paused.startedAt, isNull);
      await tester.follow([settings(), 'work-reset']);
      await tester.tap(find.text(s.cancel));
      await tester.pumpAndSettle();
      expect(store.workTimer(target), isNotNull);
      await tester.follow(['work-reset', 'work-reset-confirm']);
      expect(store.workTimer(target), isNull);
      expectElapsed('00:00:00');
      expect(syncs, isEmpty);
    },
  );

  testWidgets('Set and edit a deadline and sound, then cancel on pause', (
    tester,
  ) async {
    store.setSound('area:work', 'tide');
    await open(tester);
    await tester.follow([settings(), 'work-end-toggle', 'plan-time-cancel']);
    expect(_key('work-notify'), findsNothing);
    await tester.follow(['work-end-toggle', 'plan-time-done', 'work-notify']);
    expect(find.text(s.soundTide), findsOneWidget);
    await tester.follow(['work-sound', 'sound-item-dew', 'work-start']);
    final first = store.workTimer(target)!;
    expect(first.notify, isTrue);
    expect(first.sound, 'dew');
    expect(first.endsAt!.isAfter(DateTime.now()), isTrue);
    expect(syncs.single['requestPermission'], isTrue);
    expect((syncs.single['alerts'] as List).single['sound'], 'dew');
    await tester.follow([settings(), 'work-end']);
    final later = first.endsAt!.add(const Duration(minutes: 8));
    tester
        .widget<CupertinoDatePicker>(_key('plan-time-picker'))
        .onDateTimeChanged(later);
    await tester.follow(['plan-time-done', 'work-save']);
    expect(store.workTimer(target)!.endsAt, later);
    expect(
      (syncs.last['alerts'] as List).single['deadline'],
      later.millisecondsSinceEpoch ~/ 1000,
    );
    await tester.follow([settings(), 'work-notify', 'work-save']);
    expect(store.workTimer(target)!.notify, isFalse);
    expect(syncs.last['requestPermission'], isFalse);
    expect(syncs.last['alerts'], isEmpty);
    await tester.follow([settings(), 'work-notify', 'work-save']);
    expect(syncs.last['alerts'], hasLength(1));
    final activeAlert = find.descendant(
      of: _key(settings()),
      matching: find.byIcon(Icons.notifications_active_outlined),
    );
    expect(activeAlert, findsOneWidget);
    final paused = await toggle(tester, running: false);
    expect(activeAlert, findsNothing);
    expect(syncs.last['requestPermission'], isFalse);
    expect(syncs.last['alerts'], isEmpty);
    expect(paused.endsAt, isNull);
    expect(paused.notify, isFalse);
    final resumed = await toggle(tester, running: true);
    expect(resumed.sound, 'dew');
    expect(resumed.endsAt, isNull);
    expect(store.pendingWorkTimers(DateTime.now()), isEmpty);
    expect(syncs.last['alerts'], isEmpty);
  });

  testWidgets(
    'Midnight means tomorrow and resetting cancels the pending alert',
    (tester) async {
      await open(tester);
      await tester.follow([settings(), 'work-end-toggle']);
      tester
          .widget<CupertinoDatePicker>(_key('plan-time-picker'))
          .onDateTimeChanged(DateTime(2000, 1, 1));
      final tomorrow = DateUtils.addDaysToDate(DateTime.now(), 1);
      await tester.follow(['plan-time-done', 'work-notify', 'work-start']);
      expect(store.workTimer(target)!.endsAt, tomorrow);
      expect((syncs.single['alerts'] as List).single['sound'], 'system');
      await tester.follow([settings(), 'work-reset', 'work-reset-confirm']);
      expect(syncs.last['requestPermission'], isFalse);
      expect(syncs.last['alerts'], isEmpty);
      expectElapsed('00:00:00');
    },
  );

  testWidgets(
    'An expired subtask is retained with capped elapsed time and can resume',
    (tester) async {
      final plan = store.addPlan(
        PlanDraft(title: 'Тиждень', start: day, minutes: 840),
      );
      final subtask = store.addSubtask(plan, day, title: 'План');
      target = WorkTarget.subtask(subtask);
      final end = DateTime.now().subtract(const Duration(hours: 1));
      store.startWorkTimer(
        target,
        now: end.subtract(const Duration(minutes: 25)),
        endsAt: end,
      );
      await open(tester, size: const Size(568, 320));
      expectElapsed('00:25:00');
      await tester.follow([settings()]);
      expect(find.text(s.workTimerExpired), findsOneWidget);
      expect(_key('work-end'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final resumed = await toggle(tester, running: true);
      expect(resumed.elapsed(resumed.startedAt!), const Duration(minutes: 25));
      expect(resumed.endsAt, isNull);
      await tester.follow([settings(), 'work-reset', 'work-reset-confirm']);
      expect(store.subtasks(plan, day).single.id, subtask);
      expect(store.plansBetween(day, day).single.done, isFalse);
    },
  );

  testWidgets(
    'System permission refusal warns while preserving a running task',
    (tester) async {
      final plan = store.addPlan(
        PlanDraft(title: 'Книга', start: day, minutes: 840),
      );
      target = WorkTarget.plan(plan, day);
      status = 'denied';
      await open(tester);
      await tester.follow([
        settings(),
        'work-end-toggle',
        'plan-time-done',
        'work-notify',
        'work-start',
      ]);
      expect(find.text(s.alertDenied), findsOneWidget);
      expect(store.workTimer(target)!.runningAt(DateTime.now()), isTrue);
      expect(store.plansBetween(day, day).single.done, isFalse);
    },
  );

  testWidgets(
    'Without native notifications the deadline works in RTL landscape',
    (tester) async {
      debugAppleServicesOverride = false;
      await open(tester, size: const Size(568, 320), rtl: true);
      await tester.follow([settings(), 'work-end-toggle', 'plan-time-done']);
      expect(_key('work-notify'), findsNothing);
      expect(_key('work-sound'), findsNothing);
      await tester.follow(['work-start']);
      expect(store.workTimer(target)!.endsAt, isNotNull);
      expect(store.workTimer(target)!.notify, isFalse);
      expect(syncs, isEmpty);
    },
  );
}
