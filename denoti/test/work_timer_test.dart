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
  String button() => 'work-timer-${target.key}';
  Finder readout() => _key('work-status-${target.key}');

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WorkTimerButton(
                  store: store,
                  target: target,
                  title: 'Робота ' * 20,
                ),
                SizedBox(
                  width: 90,
                  child: WorkTimerStatus(store: store, target: target),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Stopwatch survives pause, resume and app switches. Reset is explicit.',
    (tester) async {
      await open(tester);
      expect(readout(), findsNothing);
      await tester.follow([button(), 'work-start']);
      expect(readout(), findsOneWidget);
      final timer = store.workTimer(target)!;
      expect(timer.runningAt(DateTime.now()), isTrue);
      expect(timer.endsAt, isNull);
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
      expect(find.text('01:04:07'), findsOneWidget);
      await tester.follow([button()]);
      expect(find.text(s.paused), findsOneWidget);
      await tester.follow(['work-start', button(), 'work-pause']);
      final paused = store.workTimer(target)!;
      expect(paused.elapsed(DateTime.now()), greaterThanOrEqualTo(elapsed));
      expect(paused.startedAt, isNull);
      await tester.follow([button(), 'work-reset']);
      await tester.tap(find.text(s.cancel));
      await tester.pumpAndSettle();
      expect(store.workTimer(target), isNotNull);
      await tester.follow(['work-reset', 'work-reset-confirm']);
      expect(store.workTimer(target), isNull);
      expect(readout(), findsNothing);
      expect(syncs, isEmpty);
    },
  );

  testWidgets('Set and edit a deadline and sound, then cancel on pause', (
    tester,
  ) async {
    store.setSound('area:work', 'tide');
    await open(tester);
    await tester.follow([button(), 'work-end-toggle', 'plan-time-cancel']);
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
    await tester.follow([button(), 'work-end']);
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
    await tester.follow([button(), 'work-notify', 'work-save']);
    expect(store.workTimer(target)!.notify, isFalse);
    expect(syncs.last['requestPermission'], isFalse);
    expect(syncs.last['alerts'], isEmpty);
    await tester.follow([button(), 'work-notify', 'work-save']);
    expect(syncs.last['alerts'], hasLength(1));
    await tester.follow([button(), 'work-pause']);
    expect(syncs.last['alerts'], isEmpty);
    expect(store.workTimer(target)!.startedAt, isNull);
  });

  testWidgets(
    'Midnight means tomorrow and resetting cancels the pending alert',
    (tester) async {
      await open(tester);
      await tester.follow([button(), 'work-end-toggle']);
      tester
          .widget<CupertinoDatePicker>(_key('plan-time-picker'))
          .onDateTimeChanged(DateTime(2000, 1, 1));
      final tomorrow = DateUtils.addDaysToDate(DateTime.now(), 1);
      await tester.follow(['plan-time-done', 'work-notify', 'work-start']);
      expect(store.workTimer(target)!.endsAt, tomorrow);
      expect((syncs.single['alerts'] as List).single['sound'], 'system');
      await tester.follow([button(), 'work-reset', 'work-reset-confirm']);
      expect(syncs.last['requestPermission'], isFalse);
      expect(syncs.last['alerts'], isEmpty);
      expect(readout(), findsNothing);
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
      expect(find.text('00:25:00'), findsOneWidget);
      await tester.follow([button()]);
      expect(find.text(s.workTimerExpired), findsOneWidget);
      expect(_key('work-end'), findsNothing);
      await tester.follow(['work-start']);
      expect(store.workTimer(target)!.runningAt(DateTime.now()), isTrue);
      expect(store.workTimer(target)!.endsAt, isNull);
      await tester.follow([button(), 'work-reset', 'work-reset-confirm']);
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
        button(),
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
      await tester.follow([button(), 'work-end-toggle', 'plan-time-done']);
      expect(_key('work-notify'), findsNothing);
      expect(_key('work-sound'), findsNothing);
      await tester.follow(['work-start']);
      expect(store.workTimer(target)!.endsAt, isNotNull);
      expect(store.workTimer(target)!.notify, isFalse);
      expect(syncs, isEmpty);
    },
  );
}
