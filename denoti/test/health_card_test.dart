import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/area_card.dart';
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
      expect(find.text('Прогулянка · 35 хв'), findsOneWidget);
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
