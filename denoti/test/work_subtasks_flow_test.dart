import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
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

  Future<void> startTimer(WorkTarget target) async {
    await tapItem('work-timer-${target.key}');
    await tapItem('work-start');
    expect(_key('work-status-${target.key}'), findsOneWidget);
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
    await t.startTimer(area);
    await t.startTimer(task);
    await t.tapItem('subtask-add-$id');
    await t.tapItem('subtask-save');
    expect(store.subtasks(id, day), isEmpty);
    await t.enterText(_key('subtask-title'), 'Перевірка');
    await t.enterText(_key('subtask-details'), 'Переглянути список');
    await t.tapItem('subtask-save');
    final sub = store.subtasks(id, day).single;
    expect(sub.details, 'Переглянути список');
    final target = WorkTarget.subtask(sub.id);
    await t.startTimer(target);
    for (final timer in [area, task, target]) {
      expect(store.workTimer(timer)!.runningAt(DateTime.now()), isTrue);
    }
    await t.tapItem('tab-1');
    expect(_key('work-status-${task.key}'), findsOneWidget);
    expect(_key('work-status-${target.key}'), findsOneWidget);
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
    expect(store.workTimer(task), isNull);
    expect(store.workTimer(area), isNotNull);
    expect(store.plansBetween(day, day).single.done, isTrue);
    await t.tapItem('tab-1');
    await t.tapItem('plan-toggle-$id');
    await t.tapItem('tab-0');
    expect(_key('area-task-$id'), findsOneWidget);
    expect(store.subtasks(id, day), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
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
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tapItem('plan-toggle-$id');
    await t.tap(find.text('Скасувати'));
    await t.pumpAndSettle();
    expect(_key('subtask-open-$child'), findsOneWidget);
    await t.tapItem('plan-toggle-$id');
    await t.tapItem('subtask-clear-confirm');
    expect(store.subtasks(id, day), isEmpty);
    expect(store.workTimer(target), isNull);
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
