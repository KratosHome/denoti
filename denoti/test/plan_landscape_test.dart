import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> resizeTo(Size size, {double keyboard = 0}) async {
    final portrait = size.height > size.width;
    final notch = size.width == 844 ? 47.0 : 0.0;
    final bottom = portrait
        ? 34.0
        : notch > 0
        ? 21.0
        : 0.0;
    view.physicalSize = size;
    view.viewPadding = FakeViewPadding(
      left: notch,
      right: notch,
      top: portrait ? 47 : 0,
      bottom: bottom,
    );
    view.padding = FakeViewPadding(
      left: notch,
      right: notch,
      top: portrait ? 47 : 0,
      bottom: keyboard == 0 ? bottom : 0,
    );
    view.viewInsets = FakeViewPadding(bottom: keyboard);
    await pumpAndSettle();
  }

  Future<void> select(String id) async {
    final control = _key(id);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: id);
    await tap(control);
    await pumpAndSettle();
  }

  Rect expectSaveAtBottom() {
    final save = _key('plan-save');
    expect(save.hitTestable(), findsOneWidget);
    final bounds = getRect(save);
    final bottom =
        (view.physicalSize.height -
            view.viewInsets.bottom -
            view.padding.bottom) /
        view.devicePixelRatio;
    expect(bottom - bounds.bottom, inInclusiveRange(0, 8));
    expect(bounds.height, greaterThanOrEqualTo(44));
    return bounds;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const portrait = Size(390, 844);
  const wide = Size(844, 390);
  const small = Size(667, 375);
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });
  Future<void> launch(WidgetTester t, Size size) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.resizeTo(size);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  for (final edit in [true, false]) {
    testWidgets(
      '${edit ? 'Edit' : 'New'} task keeps Save at the safe edge on rotation',
      (t) async {
        final today = DateUtils.dateOnly(DateTime.now());
        await launch(t, const Size(430, 932));
        if (edit) {
          final id = store.addPlan(
            PlanDraft(title: 'Книга', minutes: 720, start: today),
          );
          await t.select('tab-1');
          await t.select('plan-open-$id');
          await t.select('plan-action-edit');
        } else {
          await t.select('tab-1');
          await t.select('plan-add');
        }
        t.expectSaveAtBottom();
        expect(_key('hide-keyboard'), findsNothing);
        await t.enterText(_key('plan-title'), 'Прочитати книгу');
        await t.resizeTo(portrait, keyboard: 336);
        final save = t.expectSaveAtBottom();
        final dismiss = _key('hide-keyboard');
        expect(dismiss, findsOneWidget);
        final hide = t.getRect(dismiss);
        expect(hide.center.dy, closeTo(save.center.dy, 1));
        expect(hide.left, greaterThan(save.right));
        expect(hide.shortestSide, greaterThanOrEqualTo(44));
        await t.resizeTo(wide, keyboard: 260);
        expect(dismiss, findsOneWidget);
        expect(dismiss.hitTestable(), findsOneWidget);
        expect(_key('plan-title').hitTestable(), findsOneWidget);
        await t.ensureVisible(_key('plan-save'));
        await t.pumpAndSettle();
        t.expectSaveAtBottom();
        await t.select('hide-keyboard');
        expect(t.testTextInput.isVisible, isFalse);
        await t.resizeTo(wide);
        expect(dismiss, findsNothing);
        t.expectSaveAtBottom();
        await t.resizeTo(small);
        t.expectSaveAtBottom();
        await t.select('plan-save');
        expect(
          store.plansBetween(today, today).single.plan.title,
          'Прочитати книгу',
        );
      },
      variant: ios,
    );
  }

  testWidgets('Time input and task title each show one dismiss button', (
    t,
  ) async {
    await launch(t, portrait);
    await t.select('tab-1');
    await t.select('plan-add');
    await t.select('plan-time');
    await t.tap(find.byIcon(Icons.keyboard_outlined));
    await t.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(EditableText),
    );
    await t.enterText(fields.first, '10');
    await t.resizeTo(portrait, keyboard: 300);
    expect(_key('hide-keyboard'), findsOneWidget);
    await t.select('hide-keyboard');
    await t.resizeTo(portrait);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.enterText(_key('plan-title'), 'Книга');
    await t.resizeTo(portrait, keyboard: 300);
    expect(_key('hide-keyboard'), findsOneWidget);
    t.expectSaveAtBottom();
    await t.select('hide-keyboard');
    expect(t.testTextInput.isVisible, isFalse);
  }, variant: ios);

  testWidgets('Plans can receive a keyboard inset during a tab change', (
    t,
  ) async {
    await launch(t, small);
    await t.select('tab-1');
    alertsFor(store).state.value = (status: 'denied', needed: true);
    await t.pumpAndSettle();
    await t.resizeTo(small, keyboard: 260);
    expect(_key('plan-add').hitTestable(), findsOneWidget);
    await t.resizeTo(small);
    await t.select('plans-reminders');
    await t.select('plans-tasks');
    expect(_key('plans-notifications-warning'), findsOneWidget);
    await t.select('plan-add');
    await t.select('plan-back');
  }, variant: ios);

  testWidgets('Large type goal details stay intact while editing', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final id = store.saveWeeklyGoal(
      DateTime.now(),
      GoalRule(
        name: 'Ранкова прогулянка з друзями у парку',
        areaId: 'sport',
        minimum: 10,
        target: 1,
      ),
    );
    await launch(t, small);
    await t.select('tab-3');
    await t.select('stats-goals');
    await t.select('goal-current-$id');
    await t.select('goal-edit');
    await t.enterText(_key('day-goal-name'), 'Прогулянка');
    await t.resizeTo(small, keyboard: 260);
    expect(_key('day-goal-name').hitTestable(), findsOneWidget);
    await t.resizeTo(small);
    await t.select('day-goal-save');
    expect(store.weeklyGoals(DateTime.now()).single.rule.name, 'Прогулянка');
  }, variant: ios);

  for (final (size, keyboard) in [(wide, 260.0), (small, 226.0)]) {
    testWidgets('Task editor keeps text and caret visible at $size', (t) async {
      await launch(t, portrait);
      await t.select('tab-2');
      await t.select('tab-1');
      alertsFor(store).state.value = (status: 'denied', needed: true);
      await t.pumpAndSettle();
      await t.select('plan-add');
      await t.enterText(_key('plan-title'), 'Зустріч');
      await t.resizeTo(portrait, keyboard: 300);
      await t.resizeTo(size, keyboard: keyboard);
      expect(t.takeException(), isNull);
      final field = _key('plan-title');
      expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      expect(
        t.getRect(field).bottom,
        lessThanOrEqualTo(size.height - keyboard),
      );
      expect(t.getRect(field).top, greaterThanOrEqualTo(0));
      expect(field.hitTestable(), findsOneWidget);
      await t.enterText(field, 'Зустріч з друзями');
      await t.select('hide-keyboard');
      expect(t.testTextInput.isVisible, isFalse);
      await t.resizeTo(size);
      await t.select('plan-daily');
      await t.select('plan-save');
      final day = DateTime.now();
      expect(
        store.plansBetween(day, day).single.plan.title,
        'Зустріч з друзями',
      );
    }, variant: ios);
    testWidgets('Weekly goal editor in landscape with keyboard at $size', (
      t,
    ) async {
      await launch(t, size);
      await t.select('tab-1');
      await t.select('tab-0');
      await t.select('tab-3');
      await t.select('stats-goals');
      await t.select('goals-add');
      final field = _key('day-goal-name');
      await t.enterText(field, 'Моя ціль');
      await t.resizeTo(size, keyboard: keyboard);
      expect(t.takeException(), isNull);
      expect(
        t.getRect(field).bottom,
        lessThanOrEqualTo(size.height - keyboard),
      );
      expect(t.getRect(field).top, greaterThanOrEqualTo(0));
      expect(field.hitTestable(), findsOneWidget);
      await t.resizeTo(portrait, keyboard: 300);
      expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      await t.resizeTo(size);
      await t.select('day-goal-save');
      expect(store.weeklyGoals(DateTime.now()).single.rule.name, 'Моя ціль');
    }, variant: ios);
  }
}
