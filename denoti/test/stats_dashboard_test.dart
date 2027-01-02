import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/stats_ai.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';
import 'journal_test_client.dart';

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
    JournalStore? journal,
    Size size = const Size(390, 844),
    double scale = 1,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    final source = journal ?? store;
    source.setThemeKey(theme.name);
    await t.pumpWidget(Denoti(store: source));
    await t.pumpAndSettle();
    await t.choose('tab-3');
  }

  testWidgets('Task comparison uses the previous completion rate and sample', (
    t,
  ) async {
    // The same number completed can mean 100% last week and 33% now.
    final prior = DateTime(2026, 12, 20);
    store.addPlan(PlanDraft(title: 'Previous', start: prior, minutes: 510));
    store.setPlanDone(store.plansBetween(prior, prior).single, true);
    await open(t);
    expect(find.text('33%'), findsOneWidget);
    final caption = t.widget<Text>(_key('stats-trend-caption')).data!;
    expect(caption, contains('100%'));
    expect(caption, contains('1 із 1'));
    expect(caption, contains('14–20'));
  });

  testWidgets(
    'Checking and reopening a task updates the chart and both peers',
    (t) async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = JournalTestClient(a, b), mac = JournalTestClient(b, a);
      final first = DateTime(2026, 12, 26);
      phone.store
        ..setLanguage('uk')
        ..markStarted();
      final id = phone.store.addPlan(
        PlanDraft(
          title: 'Розминка',
          start: first,
          minutes: 510,
          areaId: 'sport',
          rule: Recurrence(unit: RepeatUnit.day),
        ),
      );
      await phone.sync.enable();
      await mac.sync.enable();
      await phone.send(mac);
      await mac.send(phone);
      var refreshes = 0;
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(alertsChannel, (call) async {
        if (call.method == 'sync') refreshes++;
        return 'ok';
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(alertsChannel, null),
      );

      await open(t, journal: phone.store);
      await t.choose('stats-trend-2026-12-26');
      final toggle = _key('stats-task-toggle-$id');
      void check(bool done) {
        final n = done ? 1 : 0;
        expect(
          t.getSemantics(toggle),
          isSemantics(
            hasTapAction: true,
            hasCheckedState: true,
            isChecked: done,
          ),
        );
        expect(find.text('Задачі · $n із 1'), findsOneWidget);
        expect(
          find.descendant(
            of: _key(done ? 'stats-tasks-done' : 'stats-tasks-pending'),
            matching: find.text('Розминка'),
          ),
          findsOneWidget,
        );
        for (final (key, text) in [
          ('stats-trend-2026-12-26', '$n/1'),
          ('stats-trend-2026-12-27', '0/1'),
          ('stats-card-tasks', '$n із 2'),
        ]) {
          expect(
            find.descendant(of: _key(key), matching: find.text(text)),
            findsOneWidget,
          );
        }
      }

      check(false);
      for (final done in [true, false]) {
        final revision = phone.sync.revision.value;
        final before = refreshes;
        await t.tap(toggle);
        await t.pump();
        check(done);
        await t.pumpAndSettle();
        expect(phone.sync.revision.value, greaterThan(revision));
        expect(refreshes, greaterThan(before));
        await phone.send(mac);
        expect(mac.store.plansBetween(first, today).map((p) => p.done), [
          done,
          false,
        ]);
      }
      for (final done in [true, false]) {
        mac.store.setPlanDone(
          mac.store.plansBetween(first, first).single,
          done,
        );
        await mac.send(phone);
        await t.pumpAndSettle();
        check(done);
      }
      expect(phone.sync.conflicts, isEmpty);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  testWidgets(
    'Plans and the daily chart agree after reopening completion and undo',
    (t) async {
      final profile = AuditFixture();
      final id = profile.store.plansBetween(today, today).single.id;
      final size = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(1080, 740);
      profile.store.addSubtask(id, today, title: 'Підготуватись');
      await open(t, journal: profile.store, size: size);
      await t.choose('tab-1');
      await t.choose('plan-toggle-$id');
      await t.choose('subtask-clear-confirm');

      for (final done in [true, false]) {
        await t.pumpWidget(const SizedBox.shrink());
        profile.reopen();
        await open(t, journal: profile.store, size: size);
        final count = done ? 1 : 0;
        await t.choose('tab-1');
        expect(t.widget<Text>(_key('plan-progress')).data, '$count / 1');
        final planToggle = _key('plan-toggle-$id');
        expect(planToggle, findsOneWidget);
        expect(
          find.descendant(
            of: planToggle,
            matching: find.byIcon(Icons.check_rounded),
          ),
          done ? findsOneWidget : findsNothing,
        );

        await t.choose('tab-3');
        const bar = 'stats-trend-2026-12-27';
        expect(
          find.descendant(of: _key(bar), matching: find.text('$count/1')),
          findsOneWidget,
        );
        await t.choose(bar);
        expect(find.text('Задачі · $count із 1'), findsOneWidget);
        final toggle = 'stats-task-toggle-$id';
        expect(
          t.getSemantics(_key(toggle)),
          isSemantics(hasCheckedState: true, isChecked: done),
        );
        if (done) await t.choose(toggle);
      }
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets(
    'Completing from a chart retains subtasks and pauses timers through undo',
    (t) async {
      final task = store.plansBetween(today, today)[1];
      final child = store.addSubtask(task.id, today, title: 'Підготуватись');
      final toggle = 'stats-task-toggle-${task.id}';
      await open(t);
      await t.choose('stats-trend-2026-12-27');
      await t.choose(toggle);
      await t.tap(find.text('Скасувати'));
      await t.pumpAndSettle();
      expect(store.subtaskById(child), isNotNull);
      expect(find.text('Задачі · 1 із 3'), findsOneWidget);
      await t.choose(toggle);
      await t.choose('subtask-clear-confirm');
      expect(store.subtaskById(child)?.title, 'Підготуватись');
      expect(find.text('Задачі · 2 із 3'), findsOneWidget);
      await t.choose(toggle);
      expect(find.text('Задачі · 1 із 3'), findsOneWidget);
      final timer = WorkTarget.plan(task.id, today);
      store.startWorkTimer(
        timer,
        now: today.subtract(const Duration(minutes: 8)),
      );
      await t.pumpAndSettle();
      await t.choose(toggle);
      expect(find.textContaining('зберігається'), findsOneWidget);
      await t.tap(find.text('Скасувати'));
      await t.pumpAndSettle();
      expect(store.workTimer(timer), isNotNull);
      expect(store.plansBetween(today, today)[1].done, isFalse);
      await t.choose(toggle);
      await t.choose('subtask-clear-confirm');
      expect(store.plansBetween(today, today)[1].done, isTrue);
      for (final undo in [false, true]) {
        if (undo) await t.choose(toggle);
        expect(store.plansBetween(today, today)[1].done, !undo);
        expect(store.subtaskById(child)?.title, 'Підготуватись');
        expect(store.workTimer(timer)!.startedAt, isNull);
        expect(
          store.statsSnapshot(today, today, now: today).totals.timer,
          const Duration(minutes: 8),
        );
      }
    },
  );

  testWidgets('Short timers never round to zero on the daily chart', (t) async {
    for (final (day, elapsed) in [
      (21, const Duration(seconds: 62)),
      (22, const Duration(seconds: 25)),
      (23, const Duration(minutes: 2)),
      (24, const Duration(minutes: 90)),
      (26, const Duration(minutes: 3)),
      (27, const Duration(milliseconds: 500)),
    ]) {
      final start = DateTime(2026, 12, day, 9);
      final target = WorkTarget.area('work', start);
      store
        ..startWorkTimer(target, now: start)
        ..pauseWorkTimer(target, now: start.add(elapsed));
    }
    await open(t, size: const Size(320, 700), scale: 1.3);
    await t.choose('stats-card-timer');
    for (final (day, label) in [
      (21, '1 хв'),
      (22, '< 1 хв'),
      (23, '2 хв'),
      (24, '1,5'),
      (25, '—'),
      (26, '3 хв'),
      (27, '< 1 хв'),
    ]) {
      expect(
        find.descendant(
          of: _key('stats-trend-2026-12-$day'),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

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
    await t.tap(find.text('training'));
    await t.pumpAndSettle();
    expect(find.text('Задачі · 1 із 2'), findsOneWidget);
    expect(
      store.plansBetween(day, day).singleWhere((p) => p.done).plan.title,
      'training',
    );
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
    'My AI explains the report and includes note counts only on request',
    (t) async {
      final note = store.saveNote(
        title: 'private title',
        body: 'private note',
        links: NoteLinks(days: [today], areas: ['work']),
      );
      await open(t);
      await t.choose('stats-ai');
      final intro = find.textContaining('Обери період, сфери');
      expect(intro, findsOneWidget);
      expect(
        t.getTopLeft(intro).dy,
        lessThan(t.getTopLeft(_key('stats-period')).dy),
      );
      await t.choose('ai-preview');
      expect(find.text('Кількість нотаток'), findsNothing);
      await t.choose('ai-edit');
      await t.choose('ai-metric-notes');
      await t.choose('ai-mode-daily');
      await t.choose('ai-days-with-data');
      await t.choose('ai-preview');
      expect(find.text('Кількість нотаток'), findsWidgets);
      expect(find.text('2026-12-26'), findsNothing);
      expect(find.text('2026-12-27'), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      StatsSnapshot snapshot() =>
          t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot;
      expect(snapshot().totals.notes, 2);
      store.setNoteArea(note.id, 'love', linked: true);
      await t.pumpAndSettle();
      expect(snapshot().totals.notes, 1);
    },
  );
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
      store
        ..setHolidayBirthday((month: today.month, day: today.day))
        ..setHolidayThemesEnabled(true);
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
      final palette = holidayPalettes[Holiday.birthday]!;
      expect(t.element(marks).palette, same(palette));
      Color? scoreColor(String score) => t
          .widget<Text>(find.descendant(of: marks, matching: find.text(score)))
          .style
          ?.color;
      expect(scoreColor('3'), palette.onAccent);
      expect(scoreColor('4'), palette.onAccent);
      await t.choose('calendar-day-2026-12-26');
      expect(scoreColor('3'), palette.blue);
      expect(scoreColor('4'), palette.mint);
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
