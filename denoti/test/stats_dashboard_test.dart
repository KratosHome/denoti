import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/stats_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
    expect(takeException(), isNull, reason: id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);
  final today = DateTime(2026, 12, 27);
  late JournalStore store;
  setUp(() {
    JournalClock.debugNow = today;
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted()
      ..saveDay(
        today,
        (mood: 4, note: 'private text'),
        const {
          'work': AreaEntry(
            scale: AreaScale.points,
            rating: 3,
            answers: [
              AreaAnswer(
                field: AreaField(
                  id: 'focus',
                  name: '',
                  kind: AreaFieldKind.number,
                ),
                value: '2.5',
              ),
            ],
          ),
          'sport': AreaEntry(
            scale: AreaScale.faces,
            rating: 4,
            walk: true,
            duration: 20,
          ),
          'love': AreaEntry(scale: AreaScale.hearts, rating: 1),
        },
      )
      ..addPlan(
        PlanDraft(
          title: 'private title',
          start: today,
          minutes: 540,
          areaId: 'work',
        ),
      )
      ..addPlan(
        PlanDraft(title: 'walk', start: today, minutes: 600, areaId: 'sport'),
      )
      ..addPlan(PlanDraft(title: 'other', start: today, minutes: 660));
    store.setPlanDone(store.plansBetween(today, today).first, true);
    addTearDown(() {
      JournalClock.debugNow = null;
      store.close();
    });
  });
  Future<void> open(
    WidgetTester t, {
    Size size = const Size(390, 844),
    double scale = 1,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    store.setThemeKey(theme.name);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.choose('tab-3');
  }

  testWidgets('A task bar groups the selected day and follows changes', (
    t,
  ) async {
    final yesterday = DateTime(2026, 12, 26);
    store.addPlan(
      PlanDraft(title: 'yesterday', start: yesterday, minutes: 480),
    );
    await open(t);
    await t.choose('stats-trend-2026-12-27');
    Finder group(String status, String title) => find.descendant(
      of: _key('stats-tasks-$status'),
      matching: find.text(title),
    );
    expect(group('done', 'private title'), findsOneWidget);
    expect(group('pending', 'walk'), findsOneWidget);
    expect(group('pending', 'other'), findsOneWidget);
    expect(find.text('yesterday'), findsNothing);
    expect(find.textContaining('Без сфери'), findsOneWidget);
    store.setPlanDone(store.plansBetween(today, today)[1], true);
    await t.pumpAndSettle();
    expect(group('done', 'walk'), findsOneWidget);
    expect(group('pending', 'walk'), findsNothing);
    expect(find.text('Задачі · 2 із 3'), findsOneWidget);
    await t.choose('stats-tasks-close');
    await t.choose('stats-trend-2026-12-25');
    expect(find.text('На цей день задач немає'), findsOneWidget);
    await t.choose('stats-tasks-calendar');
    expect(_key('calendar-day-2026-12-25'), findsOneWidget);
    expect(find.textContaining('25 грудня'), findsWidgets);
  });

  testWidgets('The task list respects occurrence edits and the chosen range', (
    t,
  ) async {
    final first = DateTime(2026, 12, 1);
    final day = DateTime(2026, 12, 3);
    store.addPlan(
      PlanDraft(
        title: 'series',
        start: first,
        minutes: 400,
        areaId: 'love',
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    store.updatePlan(
      store.plansBetween(day, day).single,
      PlanDraft(title: 'training', start: day, minutes: 480, areaId: 'sport'),
      onlyThis: true,
    );
    store.addPlan(PlanDraft(title: 'unassigned', start: day, minutes: 410));
    store.addPlan(
      PlanDraft(title: 'meeting', start: day, minutes: 540, areaId: 'work'),
    );
    await open(t, size: const Size(1064, 804), theme: AppTheme.porcelain);
    await t.choose('stats-period');
    await t.choose('stats-period-month');
    await t.choose('calendar-filter');
    await t.choose('stats-check-work');
    await t.choose('stats-check-sport');
    await t.choose('stats-apply-areas');
    await t.choose('stats-card-tasks');
    await t.choose('stats-range-2');
    await t.choose('stats-trend-2026-12-03');
    expect(find.text('Задачі · 0 із 2'), findsOneWidget);
    expect(find.text('training'), findsOneWidget);
    expect(find.text('meeting'), findsOneWidget);
    expect(find.text('series'), findsNothing);
    expect(find.text('unassigned'), findsNothing);
    expect(_key('stats-tasks-done'), findsNothing);
    await t.choose('stats-tasks-close');
    expect(_key('stats-trend-2026-12-03'), findsOneWidget);
  });

  testWidgets('A long list scrolls with large text on a narrow screen', (
    t,
  ) async {
    const title =
        'Підготувати і перевірити всі матеріали для презентації проєкту';
    for (var i = 0; i < 15; i++) {
      store.addPlan(
        PlanDraft(title: '$title $i', start: today, minutes: 720 + i),
      );
    }
    await open(
      t,
      size: const Size(320, 640),
      scale: 2,
      theme: AppTheme.shchedryk,
    );
    await t.choose('stats-trend-2026-12-27');
    final list = find.descendant(
      of: _key('stats-task-day'),
      matching: find.byType(Scrollable),
    );
    await t.scrollUntilVisible(find.text('$title 14'), 350, scrollable: list);
    await t.pumpAndSettle();
    expect(find.text('$title 14'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'One scope survives overview, areas, calendar and redacted report',
    (t) async {
      await open(t);
      expect(
        find.descendant(
          of: _key('stats-card-tasks'),
          matching: find.text('1 із 3'),
        ),
        findsOneWidget,
      );
      await t.choose('calendar-filter');
      await t.choose('calendar-filter-work');
      await t.choose('stats-card-focus');
      expect(find.textContaining('2 год 30 хв'), findsWidgets);
      await t.choose('calendar-filter');
      await t.choose('stats-check-sport');
      await t.choose('stats-apply-areas');
      expect(
        find.descendant(
          of: _key('stats-card-tasks'),
          matching: find.text('1 із 2'),
        ),
        findsOneWidget,
      );
      await t.choose('stats-areas');
      expect(_key('stats-area-work'), findsOneWidget);
      expect(_key('stats-area-sport'), findsOneWidget);
      expect(_key('stats-area-love'), findsNothing);
      await t.choose('stats-area-work');
      expect(_key('report-work'), findsOneWidget);
      await t.choose('report-back');
      await t.choose('stats-calendar');
      await t.choose('stats-ai');
      final report = t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot;
      expect(report.forExport, isTrue);
      expect(report.first, DateTime(2026, 12, 21));
      expect(report.last, today);
      expect(report.areaIds, {'work', 'sport'});
      expect(report.totals.tasks, 2);
      expect(report.totals.done, 1);
      expect(report.totals.difficultDays, 0);
      await t.choose('ai-preview');
      expect(find.textContaining('private text'), findsNothing);
      expect(find.textContaining('private title'), findsNothing);
    },
  );
  testWidgets(
    'All-time, single day and custom dates preserve exact inclusive bounds',
    (t) async {
      store.save(DateTime(2025, 11, 3), (mood: 1, note: 'first'));
      await open(t);
      await t.choose('stats-period');
      await t.choose('stats-period-all');
      await t.choose('stats-ai');
      StatsSnapshot report() =>
          t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot;
      expect(report().first, DateTime(2025, 11, 3));
      expect(report().previous, isNull);
      await t.choose('stats-period');
      await t.choose('stats-period-custom');
      Navigator.of(t.element(find.byType(DateRangePickerDialog)))
          .pop(DateTimeRange(start: DateTime(2026, 12, 24), end: today));
      await t.pumpAndSettle();
      expect(report().first, DateTime(2026, 12, 24));
      expect(report().dayCount, 4);
      expect(report().previous!.dayCount, 4);
      expect(report().previous!.last, DateTime(2026, 12, 23));
      await t.choose('stats-period');
      await t.choose('stats-period-day');
      Navigator.of(t.element(find.byType(DatePickerDialog))).pop(today);
      await t.pumpAndSettle();
      expect(report().dayCount, 1);
      await t.choose('stats-period');
      await t.choose('stats-compare');
      await t.choose('stats-apply-period');
      expect(report().previous, isNull);
    },
  );
  testWidgets(
    'Order and visibility persist across remount and incoming preferences',
    (t) async {
      await open(t, size: const Size(1064, 804), theme: AppTheme.porcelain);
      await t.choose('stats-customize');
      await t.choose('stats-up-timer');
      await t.choose('stats-hide-goals');
      await t.choose('stats-add-sleep');
      await t.choose('stats-apply-cards');
      expect(store.statsMetrics, [
        StatsMetric.timer,
        StatsMetric.tasks,
        StatsMetric.mood,
        StatsMetric.sleep,
      ]);
      expect(_key('stats-card-goals'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      await t.choose('tab-3');
      expect(_key('stats-card-sleep'), findsOneWidget);
      expect(
        t.getTopLeft(_key('stats-card-timer')).dx,
        lessThan(t.getTopLeft(_key('stats-card-tasks')).dx),
      );
      store.setStatsMetrics([StatsMetric.tasks, StatsMetric.notes]);
      await t.pumpAndSettle();
      expect(_key('stats-card-timer'), findsNothing);
      expect(_key('stats-card-notes'), findsOneWidget);
    },
  );
  testWidgets(
    'A partial month shows missing days and opens the chosen calendar date',
    (t) async {
      store.save(DateTime(2026, 12, 3), (mood: 5, note: 'first'));
      await open(t);
      await t.choose('stats-period');
      await t.choose('stats-period-month');
      expect(_key('stats-range-26'), findsOneWidget);
      expect(_key('stats-range-27'), findsNothing);
      await t.choose('stats-range-2');
      await t.choose('stats-trend-2026-12-03');
      expect(find.text('first'), findsOneWidget);
      await t.choose('calendar-mode-hearts');
      expect(_key('calendar-area-work'), findsNothing);
      expect(find.textContaining('Складно · 1'), findsOneWidget);
    },
  );
  testWidgets(
    'Explicit week and multi-area calendar do not leak other journal content',
    (t) async {
      await open(t, size: const Size(1064, 804));
      await t.choose('stats-period');
      await t.choose('stats-period-week');
      await t.choose('stats-calendar');
      await t.choose('calendar-filter');
      await t.choose('stats-check-sport');
      await t.choose('stats-check-work');
      await t.choose('stats-apply-areas');
      await t.choose('calendar-mode-scores');
      expect(_key('calendar-day-2026-12-20'), findsNothing);
      expect(_key('calendar-day-2026-12-21'), findsOneWidget);
      expect(_key('calendar-area-sport'), findsOneWidget);
      expect(_key('calendar-area-work'), findsOneWidget);
      expect(_key('calendar-area-love'), findsNothing);
      expect(find.text('private text'), findsNothing);
      final marks = _key('calendar-mark-2026-12-27');
      for (final score in ['3', '4']) {
        expect(
          find.descendant(of: marks, matching: find.text(score)),
          findsOneWidget,
        );
      }
      await t.choose('stats-ai');
      expect(
        t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot.totals.tasks,
        2,
      );
    },
  );
  testWidgets(
    'Narrow screen with large text and holiday palette keeps filters readable',
    (t) async {
      await open(
        t,
        size: const Size(320, 640),
        scale: 2,
        theme: AppTheme.shchedryk,
      );
      await t.choose('stats-period');
      await t.choose('stats-period-month');
      await t.choose('calendar-filter');
      await t.choose('calendar-filter-work');
      await t.choose('stats-areas');
      await t.choose('stats-overview');
      await t.choose('stats-customize');
      await t.choose('stats-apply-cards');
    },
  );
}
