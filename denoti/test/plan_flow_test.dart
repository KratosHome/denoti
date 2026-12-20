import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoLocalizations;
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> tapItem(String name) async {
    final control = _key(name);
    expect(control, findsOneWidget, reason: name);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    expect(control.hitTestable(), findsOneWidget, reason: name);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> selectDay(DateTime day) =>
      tapItem('plan-day-${day.toIso8601String().substring(0, 10)}');

  Future<void> setTitle(String title) async {
    await enterText(_key('plan-title'), title);
    await pumpAndSettle();
  }

  Future<void> chooseScope(int id, String action, String scope) async {
    await tapItem('plan-open-$id');
    await tapItem('plan-action-$action');
    await tapItem('plan-scope-$scope');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  late DateTime today;

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  DateTime day(int delta) =>
      DateTime(today.year, today.month, today.day + delta);

  PlanOccurrence occurrence(int delta) =>
      store.plansBetween(day(delta), day(delta)).single;

  int seedDaily() => store.addPlan(
    PlanDraft(
      title: 'Читати',
      start: day(-1),
      minutes: 20 * 60,
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
    ),
  );

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(402, 874),
    String? draft,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    if (draft != null) {
      await tester.enterText(_key('day-note'), draft);
      await tester.pumpAndSettle();
    }
    await tester.tapItem('tab-1');
  }

  testWidgets('Task color follows one occurrence and can revert to automatic', (
    t,
  ) async {
    final id = seedDaily();
    await open(t, size: const Size(320, 568));
    await t.chooseScope(id, 'edit', 'one');
    await t.tapItem('plan-color-${0xff76ddc1}');
    await t.tapItem('plan-save');
    expect(occurrence(0).plan.color, 0xff76ddc1);
    expect(occurrence(1).plan.color, isNull);
    await t.chooseScope(id, 'edit', 'one');
    expect(find.text('Колір задачі · М’ятний'), findsOneWidget);
    await t.tapItem('plan-color-auto');
    await t.tapItem('plan-save');
    expect(occurrence(0).plan.color, isNull);
  });

  testWidgets('One-off completion leaves the diary draft untouched', (
    tester,
  ) async {
    const draft = 'Чернетка дня';
    await open(tester, size: const Size(320, 568), draft: draft);
    await tester.tapItem('plan-add');
    await tester.setTitle('Забрати посилку');
    await tester.tapItem('plan-area');
    await tester.tapItem('plan-area-work');
    await tester.tapItem('plan-save');
    final task = store.plansBetween(today, day(7)).single;
    expect(task.date, today);
    expect(task.plan.areaId, 'work');
    expect(task.plan.repeating, isFalse);
    expect(find.text('Забрати посилку'), findsOneWidget);
    await tester.tapItem('plan-toggle-${task.id}');
    expect(occurrence(0).done, isTrue);
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readAreasBetween(today, today), isEmpty);
    await tester.tapItem('tab-3');
    await tester.tapItem('stats-calendar');
    expect(
      _key('calendar-mark-${today.toIso8601String().substring(0, 10)}'),
      findsNothing,
    );
    await tester.tapItem('tab-0');
    expect(find.text(draft), findsOneWidget);
  });

  testWidgets('Leaving a new task never saves a partial schedule', (
    tester,
  ) async {
    await open(tester);
    await tester.tapItem('plan-add');
    await tester.setTitle('Зустріч');
    await tester.tapItem('plan-daily');
    await tester.tapItem('plan-back');
    expect(store.plansBetween(today, day(7)), isEmpty);
    expect(_key('plan-add'), findsOneWidget);
  });

  testWidgets('Weekly completion applies to just one selected weekday', (
    tester,
  ) async {
    final second = day(2);
    await open(tester);
    await tester.tapItem('plan-add');
    await tester.setTitle('Прогулянка');
    await tester.tapItem('plan-weekly');
    await tester.tapItem('plan-weekday-${second.weekday}');
    await tester.tapItem('plan-save');
    final task = occurrence(0);
    expect(task.plan.weekdays, {today.weekday, second.weekday});
    await tester.tapItem('plan-toggle-${task.id}');
    final week = store.plansBetween(today, day(6));
    expect(store.readBetween(today, day(6)), isEmpty);
    expect(week.map((item) => (item.date, item.done)), [
      (today, true),
      (second, false),
    ]);
    if (second.weekday < today.weekday) {
      await tester.tapItem('plan-next-week');
    }
    await tester.selectDay(second);
    expect(_key('plan-toggle-${task.id}'), findsOneWidget);
    expect(find.text('Заплановано'), findsOneWidget);
    await tester.tapItem('plan-today');
    await tester.tapItem('plan-toggle-${task.id}');
    expect(occurrence(0).done, isFalse);
    expect(occurrence(2).done, isFalse);
  });

  testWidgets('Daily tasks follow the selected start date across weeks', (
    tester,
  ) async {
    await open(tester);
    await tester.tapItem('plan-next-week');
    await tester.selectDay(day(7));
    await tester.tapItem('plan-add');
    await tester.setTitle('Подзвонити');
    await tester.tapItem('plan-daily');
    await tester.tapItem('plan-save');
    final upcoming = store.plansBetween(today, day(13));
    expect(upcoming.map((item) => item.date), [
      for (var i = 7; i <= 13; i++) day(i),
    ]);
    await tester.tapItem('plan-prev-week');
    expect(_key('plan-open-${upcoming.first.id}'), findsNothing);
  });

  testWidgets(
    'Renaming an occurrence and then a later series preserves the past',
    (tester) async {
      final id = seedDaily();
      await open(tester);
      await tester.chooseScope(id, 'edit', 'one');
      await tester.setTitle('Дочитати книгу');
      await tester.tapItem('plan-save');
      expect(occurrence(-1).plan.title, 'Читати');
      expect(occurrence(0).plan.title, 'Дочитати книгу');
      expect(occurrence(1).plan.title, 'Читати');
      await tester.tapItem('plan-next-week');
      await tester.selectDay(day(7));
      await tester.chooseScope(id, 'edit', 'future');
      await tester.setTitle('Читати англійською');
      await tester.tapItem('plan-save');
      expect(occurrence(0).plan.title, 'Дочитати книгу');
      expect(occurrence(6).plan.title, 'Читати');
      expect(occurrence(7).plan.title, 'Читати англійською');
      expect(occurrence(8).plan.title, 'Читати англійською');
    },
  );

  testWidgets('Removing one date and stopping future repeats are distinct', (
    tester,
  ) async {
    final id = seedDaily();
    await open(tester);
    await tester.chooseScope(id, 'remove', 'one');
    expect(occurrence(0).id, id);
    await tester.tapItem('plan-confirm-remove');
    expect(_key('plan-open-$id'), findsNothing);
    expect(store.plansBetween(today, today), isEmpty);
    expect(occurrence(1).id, id);
    await tester.tapItem('plan-next-week');
    await tester.selectDay(day(7));
    await tester.chooseScope(id, 'remove', 'future');
    await tester.tapItem('plan-confirm-remove');
    expect(occurrence(-1).id, id);
    expect(occurrence(6).id, id);
    expect(store.plansBetween(day(7), day(30)), isEmpty);
  });

  testWidgets('A name and at least one weekly day are required', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 568));
    await tester.tapItem('plan-add');
    await tester.setTitle('   ');
    await tester.tapItem('plan-save');
    expect(find.text('Введи назву'), findsOneWidget);
    await tester.setTitle('Велопрогулянка');
    await tester.tapItem('plan-weekly');
    await tester.tapItem('plan-weekday-${today.weekday}');
    expect(find.text('Вибери хоча б один день тижня'), findsOneWidget);
    expect(tester.widget<FilledButton>(_key('plan-save')).onPressed, isNull);
    await tester.tapItem('plan-weekday-${day(2).weekday}');
    await tester.tapItem('plan-save');
    expect(occurrence(2).plan.title, 'Велопрогулянка');
    expect(store.plansBetween(today, day(1)), isEmpty);
    expect(find.text('Велопрогулянка'), findsOneWidget);
  });

  testWidgets(
    'Following the next repeat respects changed time and skipped days',
    (tester) async {
      final id = seedDaily();
      store.removePlan(occurrence(1), onlyThis: true);
      store.updatePlan(
        occurrence(2),
        PlanDraft(title: 'Книга', minutes: 8 * 60 + 45, start: day(2)),
        onlyThis: true,
      );
      await open(tester);
      await tester.tapItem('plan-toggle-$id');
      expect(find.textContaining('8:45'), findsOneWidget);
      await tester.tapItem('plan-next-repeat');
      expect(find.text('Книга'), findsOneWidget);
      expect(find.text('0 / 1'), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-next-repeat')), findsNothing);
    },
  );

  testWidgets(
    'Task wheels support accessibility actions, cancel and midnight in landscape',
    (t) async {
      final id = store.addPlan(
        PlanDraft(title: 'Книга', minutes: 23 * 60 + 58, start: today),
      );
      await open(t, size: const Size(667, 375));
      await t.tapItem('plan-open-$id');
      await t.tapItem('plan-action-edit');
      await t.tapItem('plan-time');
      final picker = _key('plan-time-picker');
      final labels = CupertinoLocalizations.of(t.element(picker));
      final minute = find.semantics.byValue(
        labels.datePickerMinuteSemanticsLabel(58)!,
      );
      expect(t.widget<CupertinoDatePicker>(picker).use24hFormat, isTrue);
      t.semantics.increase(minute);
      await t.pumpAndSettle();
      expect(
        find.semantics.byValue(labels.datePickerMinuteSemanticsLabel(59)!),
        findsOneWidget,
      );
      await t.tapItem('plan-time-cancel');
      await t.tapItem('plan-time');
      expect(minute, findsOneWidget);
      final wheels = find.descendant(
        of: picker,
        matching: find.byType(ListWheelScrollView),
      );
      for (final wheel in [wheels.first, wheels.last]) {
        await t.tapAt(t.getCenter(wheel) + const Offset(0, 36));
        await t.pumpAndSettle();
      }
      await t.tapItem('plan-time-done');
      expect(occurrence(0).plan.minutes, 23 * 60 + 58);
      await t.tapItem('plan-save');
      expect(occurrence(0).plan.minutes, 59);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('A new task follows the 24-hour system override after rotation', (
    t,
  ) async {
    store.setLanguage('en');
    t.platformDispatcher.alwaysUse24HourFormatTestValue = true;
    addTearDown(t.platformDispatcher.clearAlwaysUse24HourTestValue);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(t, size: const Size(320, 568));
    await t.tapItem('plan-add');
    await t.setTitle('Walk');
    await t.tapItem('plan-time');
    final picker = t.widget<CupertinoDatePicker>(_key('plan-time-picker'));
    expect(picker.use24hFormat, isTrue);
    final before = picker.initialDateTime;
    final wheels = find.descendant(
      of: _key('plan-time-picker'),
      matching: find.byType(ListWheelScrollView),
    );
    await t.tapAt(t.getCenter(wheels.last) + const Offset(0, 36));
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(568, 320);
    await t.pumpAndSettle();
    await t.tapItem('plan-time-done');
    await t.tapItem('plan-save');
    expect(
      occurrence(0).plan.minutes,
      before.hour * 60 + (before.minute + 1) % 60,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('The Mac 12-hour picker saves AM separately from PM', (t) async {
    store.setLanguage('en');
    final id = store.addPlan(
      PlanDraft(title: 'Book', minutes: 12 * 60 + 7, start: today),
    );
    await open(t, size: const Size(1050, 740));
    await t.tapItem('plan-open-$id');
    await t.tapItem('plan-action-edit');
    await t.tapItem('plan-time');
    final picker = _key('plan-time-picker');
    expect(t.widget<CupertinoDatePicker>(picker).use24hFormat, isFalse);
    await t.tap(find.descendant(of: picker, matching: find.text('AM')));
    await t.pumpAndSettle();
    await t.tapItem('plan-time-done');
    await t.tapItem('plan-save');
    expect(occurrence(0).plan.minutes, 7);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('Choosing a date and a typed time saves the local schedule', (
    tester,
  ) async {
    await open(tester);
    await tester.tapItem('plan-add');
    await tester.setTitle('Тренування');
    await tester.tapItem('plan-date');
    final target = today.day == 1 ? 2 : 1;
    final calendar = find.byType(DatePickerDialog);
    await tester.tap(
      find.descendant(of: calendar, matching: find.text('$target')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: calendar, matching: find.text('Готово')),
    );
    await tester.pumpAndSettle();
    await tester.tapItem('plan-time');
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(EditableText),
    );
    await tester.enterText(fields.first, '17');
    await tester.enterText(fields.last, '25');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.text('Готово'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapItem('plan-save');
    final date = DateTime(today.year, today.month, target);
    expect(store.plansBetween(date, date).single.plan.minutes, 17 * 60 + 25);
    expect(find.text('Тренування'), findsOneWidget);
  });
}
