import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> tapItem(String key) async {
    final control = _key(key);
    expect(control, findsOneWidget, reason: key);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    expect(control.hitTestable(), findsOneWidget, reason: key);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> toggleTimer(
    JournalStore store,
    WorkTarget target, {
    required bool running,
  }) async {
    final readout = _key('work-status-${target.key}');
    if (store.workTimer(target) == null) {
      expect(
        find.descendant(
          of: readout,
          matching: find.text('00:00:00'),
          matchRoot: true,
        ),
        findsOneWidget,
      );
    }
    await tapItem('work-toggle-${target.key}');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(Dialog), findsNothing);
    expect(readout, findsOneWidget);
    expect(store.workTimer(target)!.runningAt(DateTime.now()), running);
  }
}

void main() {
  late JournalStore store;
  late DateTime day;
  late int id;

  setUp(() {
    day = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    id = store.addPlan(
      PlanDraft(title: 'Запуск', areaId: 'work', start: day, minutes: 540),
    );
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  testWidgets('Day, plans and details share a task and independent timers', (
    t,
  ) async {
    await open(t, size: const Size(320, 568));
    expect(
      find.descendant(of: _key('card-work'), matching: _key('area-task-$id')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _key('card-sport'), matching: _key('area-task-$id')),
      findsNothing,
    );
    final area = WorkTarget.area('work', day);
    final task = WorkTarget.plan(id, day);
    await t.toggleTimer(store, area, running: true);
    await t.toggleTimer(store, task, running: true);
    await t.tapItem('subtask-add-$id');
    await t.tapItem('subtask-save');
    expect(store.subtasks(id, day), isEmpty);
    await t.enterText(_key('subtask-title'), 'Перевірка');
    await t.enterText(_key('subtask-details'), 'Переглянути список');
    await t.tapItem('subtask-save');
    final sub = store.subtasks(id, day).single;
    expect(sub.details, 'Переглянути список');
    final target = WorkTarget.subtask(sub.id);
    await t.toggleTimer(store, target, running: true);
    await t.toggleTimer(store, area, running: false);
    expect(store.workTimer(task)!.runningAt(DateTime.now()), isTrue);
    expect(store.workTimer(target)!.runningAt(DateTime.now()), isTrue);
    await t.toggleTimer(store, area, running: true);
    for (final timer in [area, task, target]) {
      expect(store.workTimer(timer)!.runningAt(DateTime.now()), isTrue);
    }
    await t.tapItem('tab-1');
    expect(_key('work-status-${task.key}'), findsOneWidget);
    expect(_key('work-status-${target.key}'), findsOneWidget);
    await t.toggleTimer(store, task, running: false);
    expect(store.workTimer(target)!.runningAt(DateTime.now()), isTrue);
    await t.toggleTimer(store, task, running: true);
    await t.toggleTimer(store, target, running: false);
    expect(store.workTimer(task)!.runningAt(DateTime.now()), isTrue);
    await t.toggleTimer(store, target, running: true);
    await t.tapItem('subtask-open-${sub.id}');
    expect(find.text(sub.details), findsOneWidget);
    await t.enterText(_key('subtask-title'), 'Перевірити доступ');
    await t.tapItem('subtask-save');
    await t.tapItem('tab-0');
    expect(find.text('Перевірити доступ'), findsOneWidget);
    await t.tapItem('subtask-close-${sub.id}');
    expect(store.subtasks(id, day), isEmpty);
    expect(store.workTimer(target), isNull);
    expect(store.workTimer(task), isNotNull);
    expect(store.workTimer(area), isNotNull);
    expect(store.plansBetween(day, day).single.done, isFalse);
    await t.tapItem('area-task-close-$id');
    expect(_key('area-task-$id'), findsNothing);
    expect(store.workTimer(task)!.startedAt, isNull);
    expect(store.workTimer(area), isNotNull);
    expect(store.plansBetween(day, day).single.done, isTrue);
    await t.tapItem('tab-1');
    await t.tapItem('plan-toggle-$id');
    await t.tapItem('tab-0');
    expect(_key('area-task-$id'), findsOneWidget);
    expect(store.subtasks(id, day), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Area task opens on platforms without native notifications', (
    t,
  ) async {
    debugAppleServicesOverride = false;
    await open(t);
    await t.tapItem('area-task-$id');
    expect(_key('plan-action-edit'), findsOneWidget);
  });

  testWidgets('Changing recurrence warns before removing future work', (
    t,
  ) async {
    final recurring = store.addPlan(
      PlanDraft(
        title: 'Серія',
        areaId: 'work',
        start: day,
        minutes: 500,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    final next = DateUtils.addDaysToDate(day, 1);
    final child = store.addSubtask(recurring, next, title: 'Зберегти');
    await open(t);
    await t.tapItem('tab-1');
    await t.tapItem('plan-open-$recurring');
    await t.tapItem('plan-action-edit');
    await t.tapItem('plan-scope-future');
    await t.tapItem('plan-once');
    await t.tapItem('plan-save');
    await t.tapItem('work-schedule-cancel');
    expect(store.subtaskById(child), isNotNull);
    expect(store.plansBetween(next, next), hasLength(1));
    await t.tapItem('plan-save');
    await t.tapItem('work-schedule-confirm');
    expect(store.subtaskById(child), isNull);
    expect(store.plansBetween(next, next), isEmpty);
  });

  testWidgets('Expired tasks stay visible until explicit completion', (
    t,
  ) async {
    final child = store.addSubtask(id, day, title: 'Перевірка');
    final target = WorkTarget.subtask(child);
    final now = DateTime.now();
    store.startWorkTimer(
      target,
      now: now.subtract(const Duration(minutes: 6)),
      endsAt: now.subtract(const Duration(minutes: 1)),
      notify: true,
    );
    await open(t);
    expect(_key('work-status-${target.key}'), findsOneWidget);
    expect(store.workTimer(target)!.elapsed(now), const Duration(minutes: 5));
    expect(store.pendingWorkTimers(now), isEmpty);
    await t.tapItem('area-task-$id');
    expect(_key('plan-action-edit'), findsOneWidget);
    final childInSheet = find.descendant(
      of: find.byType(BottomSheet),
      matching: _key('subtask-open-$child'),
    );
    expect(childInSheet, findsOneWidget);
    await t.tap(childInSheet);
    await t.pumpAndSettle();
    expect(_key('subtask-title'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tapItem('plan-toggle-$id');
    await t.tap(find.text('Скасувати'));
    await t.pumpAndSettle();
    expect(_key('subtask-open-$child'), findsOneWidget);
    await t.tapItem('plan-toggle-$id');
    await t.tapItem('subtask-clear-confirm');
    expect(store.subtasks(id, day).single.id, child);
    expect(store.workTimer(target)!.accumulated, const Duration(minutes: 5));
    expect(store.workTimer(target)!.startedAt, isNull);
    expect(store.plansBetween(day, day).single.done, isTrue);
    await t.tapItem('tab-0');
    expect(_key('area-task-$id'), findsNothing);
  });

  testWidgets(
    'Subtask editor keeps its fields in landscape with the keyboard',
    (t) async {
      await open(t, size: const Size(667, 375));
      await t.tapItem('tab-1');
      await t.tapItem('subtask-add-$id');
      await t.enterText(_key('subtask-title'), 'Перевірити збірку');
      t.view.viewInsets = const FakeViewPadding(bottom: 216);
      await t.pumpAndSettle();
      await t.enterText(_key('subtask-details'), 'Опис');
      await t.pumpAndSettle();
      expect(_key('hide-keyboard'), findsOneWidget);
      await t.tapItem('subtask-save');
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      final task = store.subtasks(id, day).single;
      expect(task.title, 'Перевірити збірку');
      expect(task.details, 'Опис');
      expect(t.takeException(), isNull);
    },
  );
}
