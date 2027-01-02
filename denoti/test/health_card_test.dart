import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/area_card.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/work_timer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final target = _key(key);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  final run = HealthDaySummary(
    workouts: const {WorkoutKind.running: Duration(minutes: 40)},
  );
  late ValueNotifier<HealthDaySummary?> imported;
  late AreaEntry saved;

  Future<void> open(
    WidgetTester t,
    String id, {
    HealthDaySummary? initial,
    int? manual,
    JournalStore? store,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 700);
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    imported = ValueNotifier(initial);
    addTearDown(imported.dispose);
    saved = AreaEntry(scale: AreaScale.faces, duration: manual);
    await t.pumpWidget(
      ThemeScope(
        selected: theme,
        onChange: (_) {},
        child: MaterialApp(
          locale: const Locale('uk'),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          theme: theme.material,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: StatefulBuilder(
                builder: (_, update) => ValueListenableBuilder(
                  valueListenable: imported,
                  builder: (_, summary, _) => AreaCard(
                    store: store,
                    area: Area(id: id, scale: AreaScale.faces),
                    day: DateTime(2026, 12, 29),
                    entry: saved,
                    healthSummary: summary,
                    onChanged: (next) => update(() => saved = next),
                    onEdit: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final day = DateTime(2026, 12, 29);

  testWidgets('sleep uses the timer even with a paused manual second', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final now = day.add(const Duration(hours: 11));
    JournalClock.debugNow = now;
    addTearDown(() => JournalClock.debugNow = null);
    store.restoreArea('sleep');
    final target = WorkTarget.area('sleep', day);
    store.startWorkTimer(target, now: now.subtract(const Duration(seconds: 1)));
    store.pauseWorkTimer(target, now: now);
    await open(t, 'sleep', store: store);
    expect(find.text('00:00:01'), findsOneWidget);
    await t.enterText(_key('area-sleep-note'), 'Ранок');
    imported.value = const HealthDaySummary(
      night: Duration(hours: 7, minutes: 57),
    );
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(WorkTimerButton),
        matching: find.text('07:57:00'),
      ),
      findsOneWidget,
    );
    expect(find.text('Нічний сон'), findsOneWidget);
    expect(find.text('Нічний сон · 7 год 57 хв'), findsNothing);
    expect(
      t.getBottomLeft(find.text('07:57:00')).dy,
      lessThan(t.getTopLeft(_key('area-sleep-note')).dy),
    );
    expect(t.testTextInput.isVisible, isTrue);
    expect(saved.note, 'Ранок');
    await t.choose('work-toggle-${target.key}');
    expect(store.workTimer(target)!.runningAt(now), isTrue);
    JournalClock.debugNow = now.add(const Duration(seconds: 4));
    await t.pump(const Duration(seconds: 4));
    expect(find.text('00:00:05'), findsOneWidget);
    await t.choose('work-toggle-${target.key}');
    expect(find.text('07:57:00'), findsOneWidget);
    expect(saved.duration, isNull);
    imported.value = null;
    await t.pumpAndSettle();
    expect(find.text('00:00:05'), findsOneWidget);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('same-kind workouts remain separate next to the daily timer', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final sessions = HealthDaySummary.fromWorkouts(const [
      (kind: WorkoutKind.running, duration: Duration(minutes: 20)),
      (kind: WorkoutKind.walking, duration: Duration(minutes: 15)),
      (kind: WorkoutKind.running, duration: Duration(minutes: 20)),
      (kind: WorkoutKind.hiit, duration: Duration(minutes: 10)),
    ]);
    await open(
      t,
      'sport',
      store: store,
      initial: sessions,
      manual: 5,
      theme: AppTheme.porcelain,
    );
    for (final size in [const Size(320, 700), const Size(1040, 780)]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      expect(find.text('01:10:00'), findsOneWidget);
      expect(find.text('Біг · 20 хв'), findsNWidgets(2));
      expect(find.text('Ходьба · 15 хв'), findsOneWidget);
      final hiit = find.text('Високоінтенсивні інтервали · 10 хв');
      expect(
        t.getBottomLeft(hiit).dy,
        lessThan(t.getTopLeft(_key('area-sport-note')).dy),
      );
      expect(t.takeException(), isNull);
    }
    await t.choose('area-sport-expand');
    expect(find.text('Біг · 20 хв'), findsWidgets);
    await t.choose('area-sport-cancel');
    imported.value = run;
    await t.pumpAndSettle();
    expect(find.text('00:45:00'), findsOneWidget);
    expect(find.text('Біг · 20 хв'), findsNothing);
    expect(store.workTimer(WorkTarget.area('sport', day)), isNull);
    expect(saved.duration, 5);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'workouts replace the empty input without creating a manual copy',
    (t) async {
      await open(t, 'sport', initial: run);
      expect(_key('sport-health'), findsNothing);
      expect(_key('area-sport-duration'), findsNothing);
      expect(find.text('Біг · 40 хв'), findsOneWidget);
      await t.enterText(_key('area-sport-note'), 'Мій запис');
      imported.value = HealthDaySummary(
        workouts: const {
          WorkoutKind.hiit: Duration(minutes: 25),
          WorkoutKind.walking: Duration(minutes: 35),
        },
      );
      await t.pumpAndSettle();
      expect(find.text('Біг · 40 хв'), findsNothing);
      expect(find.text('Високоінтенсивні інтервали · 25 хв'), findsOneWidget);
      expect(find.text('Ходьба · 35 хв'), findsOneWidget);
      expect(find.text('Разом · 1 год'), findsOneWidget);
      expect(t.testTextInput.isVisible, isTrue);
      expect(saved.note, 'Мій запис');
      expect(saved.duration, isNull);
      expect(saved.walk, isFalse);
      imported.value = null;
      await t.pumpAndSettle();
      expect(_key('area-sport-duration'), findsOneWidget);
      expect(find.text('Разом · 1 год'), findsNothing);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('arrival while entering manual sport preserves focus and draft', (
    t,
  ) async {
    await open(t, 'sport');
    await t.showKeyboard(_key('area-sport-duration'));
    imported.value = run;
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue);
    t.testTextInput.enterText('1441');
    await t.pumpAndSettle();
    expect(saved.duration, 1441);
    expect(find.text('Біг · 40 хв'), findsOneWidget);
    expect(find.textContaining('Разом ·'), findsNothing);
    t.testTextInput.enterText('15');
    await t.pumpAndSettle();
    expect(find.text('Разом · 55 хв'), findsOneWidget);
    expect(saved.duration, 15);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('expanded editor keeps live imports separate from manual edits', (
    t,
  ) async {
    await open(t, 'sport', initial: run, theme: AppTheme.porcelain);
    await t.choose('area-sport-expand');
    final field = _key('area-sport-full-duration');
    await t.enterText(field, '20');
    await t.pumpAndSettle();
    expect(find.text('Разом · 1 год'), findsWidgets);
    imported.value = HealthDaySummary(
      workouts: const {WorkoutKind.swimming: Duration(minutes: 45)},
    );
    t.view.physicalSize = const Size(1040, 780);
    await t.pumpAndSettle();
    expect(find.text('Разом · 1 год 5 хв'), findsOneWidget);
    expect(t.testTextInput.isVisible, isTrue);
    await t.choose('area-sport-apply');
    expect(saved.duration, 20);
    expect(find.text('Плавання · 45 хв'), findsOneWidget);
    expect(find.text('Разом · 1 год 5 хв'), findsOneWidget);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'sleep retains minutes and does not sum manual and measured hours',
    (t) async {
      await open(
        t,
        'sleep',
        initial: HealthDaySummary(
          night: const Duration(hours: 7, minutes: 40),
          nap: const Duration(minutes: 25),
        ),
        manual: 6,
        theme: AppTheme.porcelain,
      );
      expect(_key('sleep-health'), findsNothing);
      expect(find.text('Нічний сон · 7 год 40 хв'), findsOneWidget);
      expect(find.text('Денний сон · 25 хв'), findsOneWidget);
      expect(find.text('Разом · 8 год 5 хв'), findsOneWidget);
      expect(find.textContaining('Ручний запис'), findsOneWidget);
      expect(saved.duration, 6);
      imported.value = run;
      await t.pumpAndSettle();
      expect(_key('area-sleep-health-summary'), findsNothing);
      expect(find.text('6'), findsOneWidget);
      expect(find.textContaining('Біг'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
