import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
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

  Future<void> newTask(String title) async {
    await follow(['plan-add']);
    await enterText(_key('plan-title'), title);
    await pumpAndSettle();
    await follow(['plan-repeat-row']);
  }

  Future<void> editSeries(int id) =>
      follow(['plan-open-$id', 'plan-action-edit', 'plan-scope-future']);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  final monday = DateTime(2026, 12, 14);
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  Future<void> openPlans(
    WidgetTester tester, {
    Size size = const Size(402, 874),
    String language = 'uk',
    DateTime? today,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: PlansPage(
            store: store,
            today: today ?? monday,
            active: true,
            areaRevision: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<PlanOccurrence> series() =>
      store.plansBetween(monday, DateTime(2027, 3));

  Future<void> editMondayToFriday(WidgetTester tester) async {
    final id = store.addPlan(
      PlanDraft(
        title: 'Книга',
        start: monday,
        minutes: 600,
        rule: Recurrence(unit: RepeatUnit.day, until: DateTime(2026, 12, 18)),
      ),
    );
    await openPlans(tester);
    await tester.editSeries(id);
    await tester.follow(['plan-repeat-row']);
  }

  testWidgets('A counted fortnight keeps its end after editing future tasks', (
    tester,
  ) async {
    await openPlans(tester);
    await tester.newTask('Прогулянка');
    await tester.follow([
      'repeat-custom',
      'repeat-unit-week',
      'repeat-interval-plus',
      'repeat-weekday-2',
      'repeat-weekday-5',
      'repeat-end',
      'repeat-end-count',
      'repeat-count-minus',
      'repeat-end-done',
      'repeat-apply',
    ]);
    expect(find.text('Прогулянка'), findsOneWidget);
    expect(series(), isEmpty);
    await tester.follow(['plan-save']);
    final items = series();
    final first = items.first;
    expect(first.plan.rule.interval, 2);
    expect(first.plan.rule.weekdays, {1, 2, 5});
    expect(first.plan.rule.count, 9);
    expect(items.map((item) => item.date), [
      for (final day in [14, 15, 18, 28, 29]) DateTime(2026, 12, day),
      for (final day in [1, 11, 12, 15]) DateTime(2027, 1, day),
    ]);

    await tester.follow(['plan-toggle-${first.id}', 'plan-next-repeat']);
    await tester.editSeries(first.id);
    await tester.enterText(_key('plan-title'), 'Пробіжка');
    await tester.follow(['plan-save']);
    final renamed = series();
    expect(renamed.map((item) => item.date), items.map((item) => item.date));
    expect(renamed.first.done, isTrue);
    expect(renamed.first.plan.title, 'Прогулянка');
    expect(
      renamed.skip(1).map((item) => item.plan.title),
      everyElement('Пробіжка'),
    );
  });

  testWidgets(
    'An empty weekday selection blocks applying on a compact screen',
    (tester) async {
      await openPlans(tester, size: const Size(320, 568));
      await tester.newTask('Настільний теніс');
      await tester.follow([
        'repeat-custom',
        'repeat-unit-week',
        'repeat-weekday-1',
      ]);
      expect(
        tester.widget<FilledButton>(_key('repeat-apply')).enabled,
        isFalse,
      );
      expect(find.text('Вибери хоча б один день тижня'), findsOneWidget);
      await tester.follow(['repeat-weekday-3', 'repeat-apply', 'plan-save']);
      expect(series().first.date, DateTime(2026, 12, 16));
      expect(series().first.plan.rule.weekdays, {3});
    },
  );

  testWidgets('The last Friday picker keeps ISO weekdays in RTL', (
    tester,
  ) async {
    await openPlans(tester, language: 'ar', size: const Size(360, 712));
    await tester.newTask('استراحة');
    await tester.follow([
      'repeat-custom',
      'repeat-unit-month',
      'repeat-by-weekday',
      'repeat-ordinal--1',
      'repeat-month-weekday-1',
    ]);
    expect(
      tester.widget<FilledButton>(_key('repeat-ordinal-done')).enabled,
      isFalse,
    );
    await tester.follow([
      'repeat-month-weekday-5',
      'repeat-ordinal-done',
      'repeat-apply',
      'plan-save',
    ]);
    final items = series();
    expect(items.first.plan.rule.ordinal, -1);
    expect(items.first.plan.rule.weekdays, {DateTime.friday});
    expect(items.map((item) => item.date), [
      DateTime(2026, 12, 25),
      DateTime(2027, 1, 29),
      DateTime(2027, 2, 26),
    ]);
    expect(_key('plan-open-${items.first.id}'), findsOneWidget);
  });

  testWidgets('First Monday, Wednesday and Thursday are ordered by date', (
    tester,
  ) async {
    await openPlans(tester);
    await tester.newTask('Заняття');
    await tester.follow([
      'repeat-custom',
      'repeat-unit-month',
      'repeat-by-weekday',
      'repeat-ordinal-1',
      'repeat-month-weekday-4',
      'repeat-month-weekday-3',
      'repeat-ordinal-done',
      'repeat-apply',
      'plan-save',
    ]);
    final items = store.plansBetween(monday, DateTime(2027, 4, 30));
    expect(items.map((item) => item.date), [
      for (final day in [4, 6, 7]) DateTime(2027, 1, day),
      for (final day in [1, 3, 4]) DateTime(2027, 2, day),
      for (final day in [1, 3, 4]) DateTime(2027, 3, day),
      for (final day in [1, 5, 7]) DateTime(2027, 4, day),
    ]);
  });

  testWidgets('The 31st falls back to month end and returns in March', (
    tester,
  ) async {
    final start = DateTime(2027, 1, 30);
    await openPlans(tester, today: start);
    await tester.newTask('Підсумки місяця');
    await tester.follow([
      'repeat-custom',
      'repeat-unit-month',
      'repeat-month-day-plus',
    ]);
    final expected = [
      DateTime(2027, 1, 31),
      DateTime(2027, 2, 28),
      DateTime(2027, 3, 31),
      DateTime(2027, 4, 30),
    ];
    final format = DateFormat.MMMd('uk');
    for (final date in expected) {
      expect(find.textContaining(format.format(date)), findsOneWidget);
    }
    await tester.follow(['repeat-apply', 'plan-save']);
    final items = store.plansBetween(start, expected.last);
    expect(items.map((item) => item.date), expected);
  });

  testWidgets('Back cancels changes to the previously applied preset', (
    tester,
  ) async {
    await openPlans(tester);
    await tester.newTask('На природу');
    await tester.follow([
      'repeat-preset-weekends',
      'repeat-apply',
      'plan-repeat-row',
      'repeat-preset-workdays',
      'repeat-back',
      'plan-save',
    ]);
    final items = store.plansBetween(monday, DateTime(2026, 12, 25));
    expect(items.map((item) => item.date), [
      DateTime(2026, 12, 19),
      DateTime(2026, 12, 20),
    ]);
  });

  testWidgets(
    'A weekend rule needs an end date that includes at least one weekend',
    (tester) async {
      await editMondayToFriday(tester);
      await tester.follow(['repeat-preset-weekends']);
      expect(
        tester.widget<FilledButton>(_key('repeat-apply')).enabled,
        isFalse,
      );
      expect(series(), hasLength(5));
      await tester.follow([
        'repeat-end',
        'repeat-end-never',
        'repeat-end-done',
        'repeat-apply',
        'plan-save',
      ]);
      final first = series().first;
      expect(first.date, DateTime(2026, 12, 19));
      expect(first.plan.rule.until, isNull);
    },
  );

  testWidgets(
    'A changed end date includes the selected day and no later days',
    (tester) async {
      await editMondayToFriday(tester);
      await tester.follow(['repeat-end', 'repeat-until-date']);
      final calendar = find.byType(CalendarDatePicker);
      await tester.tap(
        find.descendant(of: calendar, matching: find.text('16')),
      );
      await tester.pumpAndSettle();
      final bounds = find.byKey(const ValueKey('repeat-date-bounds'));
      for (final day in [monday, DateTime(2026, 12, 16)]) {
        expect(
          find.descendant(
            of: bounds,
            matching: find.text(DateFormat.yMMMMd('uk').format(day)),
          ),
          findsOneWidget,
        );
      }
      await tester.follow(['repeat-date-save']);
      await tester.follow(['repeat-end-done', 'repeat-apply', 'plan-save']);
      expect(series().map((item) => item.date), [
        monday,
        DateTime(2026, 12, 15),
        DateTime(2026, 12, 16),
      ]);
    },
  );
}
