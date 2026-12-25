import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<Finder> _reveal(String name) async {
    final item = _key(name);
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    expect(item.hitTestable(), findsOneWidget, reason: name);
    return item;
  }

  Future<void> tapControl(String name) async {
    await tap(await _reveal(name));
    await pumpAndSettle();
  }

  Future<void> fillControl(String name, String value) async {
    await enterText(await _reveal(name), value);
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

  late JournalStore store;
  late DateTime today, yesterday;

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
    today = DateUtils.dateOnly(DateTime.now());
    yesterday = DateTime(today.year, today.month, today.day - 1);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  Map<String, AreaEntry> saved(DateTime day) =>
      store.readAreasBetween(day, day)[day] ?? {};

  for (final size in const [
    Size(320, 568),
    Size(466, 678),
    Size(951, 669),
    Size(940, 650),
  ]) {
    testWidgets('Day and area notes autosave while typing on $size', (
      tester,
    ) async {
      await open(tester);
      tester.view.physicalSize = size;
      if (size.width == 951) {
        tester.view.padding = const FakeViewPadding(top: 35, right: 80);
      }
      if (size.width == 320) {
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      await tester.pumpAndSettle();
      for (final name in ['day-note', 'area-love-note']) {
        await tester.fillControl(name, 'Текст');
        expect(tester.testTextInput.isVisible, isTrue, reason: 'typing $name');
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue, reason: 'insets $name');
        expect(_key('save-day'), findsNothing);
        expect(_key('edit-day'), findsNothing);
        expect(_key('tab-0'), findsNothing);
        tester.testTextInput.enterText('Текст $name');
        final note = name == 'day-note'
            ? store.readBetween(today, today)[today]?.note
            : saved(today)['love']?.note;
        expect(note, 'Текст $name');
        expect(store.readDraft(today), isNull);
        await tester.pumpAndSettle();
        expect(find.text('Текст $name'), findsOneWidget);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
      }
      expect(saved(today)['love']!.note, 'Текст area-love-note');
      expect(store.readBetween(today, today)[today]!.note, 'Текст day-note');
    });
  }

  testWidgets('Duration accepts localized digits and checks the daily limit', (
    tester,
  ) async {
    await open(tester);
    await tester.fillControl('area-sport-duration', '١٤٤١');
    expect(saved(today), isEmpty);
    expect(store.readDraft(today)?.areas['sport']?.duration, 1441);
    await tester.fillControl('area-sport-duration', '٣٥');
    expect(saved(today)['sport']!.duration, 35);
    expect(store.readDraft(today), isNull);
  });

  testWidgets('Hiding an invalid field restores its saved number only', (
    tester,
  ) async {
    await open(tester);
    await tester.fillControl('area-sport-duration', '40');
    await tester.fillControl('area-sport-duration', '1500');
    await tester.fillControl('area-sport-note', 'Парк');
    expect(saved(today)['sport']!.duration, 40);
    expect(saved(today)['sport']!.note, isEmpty);
    final pending = store.readDraft(today)!.areas['sport']!;
    expect(pending.duration, 1500);
    expect(pending.note, 'Парк');
    await tester.tapControl('area-sport-edit');
    await tester.tapControl('area-visible');
    await tester.tapControl('area-save');
    expect(saved(today)['sport']!.duration, 40);
    expect(saved(today)['sport']!.note, 'Парк');
    expect(store.readDraft(today), isNull);
  });

  testWidgets('Area edits autosave on their own date without a mood', (
    tester,
  ) async {
    await open(tester);
    await tester.tapControl('area-work-rate-4');
    await tester.fillControl('area-work-note', 'Новий план');
    expect(saved(today)['work']!.rating, 4);
    expect(saved(today)['work']!.note, 'Новий план');
    expect(store.readDraft(today), isNull);
    await tester.tapControl('day-1');
    expect(find.text('Новий план'), findsNothing);
    await tester.fillControl('area-work-note', 'Перший крок');
    expect(saved(yesterday)['work']!.note, 'Перший крок');
    expect(saved(yesterday)['work']!.rating, isNull);
    expect(saved(today)['work']!.note, 'Новий план');
    expect(store.readDraft(yesterday), isNull);

    await tester.tapControl('day-0');
    expect(find.text('Новий план'), findsOneWidget);
    expect(saved(today)['work']!.rating, 4);
    expect(store.readBetween(today, today)[today], (mood: null, note: ''));
    await tester.tapControl('area-work-rate-4');
    expect(saved(today)['work']!.rating, isNull);
    expect(saved(today)['work']!.note, 'Новий план');
    expect(saved(yesterday)['work']!.note, 'Перший крок');
  });

  testWidgets(
    'New ratings use the edited scale while past ratings keep theirs',
    (tester) async {
      await open(tester);
      await tester.tapControl('day-1');
      await tester.tapControl('area-work-rate-5');
      await tester.tapControl('day-0');
      await tester.tapControl('area-work-edit');
      await tester.tapControl('area-scale-hearts');
      await tester.tapControl('area-save');
      expect(_key('area-work-rate-5'), findsNothing);
      await tester.tapControl('area-work-rate-2');
      expect(saved(today)['work']!.scale, AreaScale.hearts);
      expect(saved(today)['work']!.rating, 2);
      await tester.tapControl('day-1');
      expect(_key('area-work-rate-5'), findsOneWidget);
      await tester.fillControl('area-work-note', 'Усе готово');
      expect(saved(yesterday)['work']!.scale, AreaScale.points);
      expect(saved(yesterday)['work']!.rating, 5);
    },
  );

  testWidgets(
    'Hiding an area keeps its data when editing the same day and in the calendar',
    (tester) async {
      await open(tester);
      expect(_key('area-sleep-duration'), findsNothing);
      await tester.tapControl('manage-areas');
      await tester.timedDrag(
        _key('area-drag-sport'),
        const Offset(0, -92),
        const Duration(milliseconds: 400),
      );
      await tester.pumpAndSettle();
      expect(store.listAreas().first.id, 'sport');
      await tester.tapControl('manage-sleep');
      await tester.tapControl('area-visible');
      await tester.tapControl('area-save');
      await tester.tapControl('area-done');
      await tester.fillControl('area-sleep-duration', '8');
      await tester.fillControl('area-sleep-note', 'Без будильника');
      await tester.tapControl('area-sleep-edit');
      await tester.tapControl('area-visible');
      await tester.tapControl('area-save');
      expect(_key('area-sleep-duration'), findsNothing);
      await tester.fillControl('area-sport-duration', '45');
      await tester.tapControl('area-sport-walk');
      await tester.tapControl('area-sport-rate-4');
      await tester.tapControl('area-love-rate-2');
      final areas = saved(today);
      expect(areas['sleep']!.duration, 8);
      expect(areas['sleep']!.note, 'Без будильника');
      expect(areas['sport']!.duration, 45);
      expect(areas['sport']!.walk, isTrue);
      expect(areas['sport']!.scale, AreaScale.faces);
      expect(areas['sport']!.rating, 4);
      expect(areas['love']!.scale, AreaScale.hearts);
      expect(areas['love']!.rating, 2);
      await tester.tapControl('tab-3');
      await tester.tapControl('stats-calendar');
      expect(
        find.descendant(
          of: _key('calendar-area-sleep'),
          matching: find.text('Без будильника'),
        ),
        findsOneWidget,
      );
      await tester.tapControl('stats-overview');
      expect(_key('weekly-area-sport'), findsOneWidget);
      expect(_key('weekly-area-work'), findsNothing);
    },
  );

  testWidgets(
    'Custom area rejects a duplicate name and saves a named measurement',
    (tester) async {
      await open(tester);
      await tester.tapControl('add-area');
      await tester.tapControl('area-custom');
      await tester.fillControl('area-name', ' Робота ');
      await tester.tapControl('area-save');
      expect(store.listAreas(), hasLength(4));
      expect(find.text('Сфера з такою назвою вже є'), findsOneWidget);
      await tester.fillControl('area-name', 'Читання');
      await tester.tapControl('area-add-field');
      await tester.tapControl('field-kind-number');
      await tester.fillControl('area-field', 'Сторінки');
      await tester.fillControl('area-unit', 'стор.');
      await tester.tapControl('field-save');
      await tester.tapControl('area-save');
      final area = store.listAreas().singleWhere((a) => a.name == 'Читання');
      final field = area.allFields.single;
      await tester.fillControl('area-${area.id}-field-${field.id}', '12');
      final answer = saved(today)[area.id]!.allAnswers.single;
      expect(answer.value, '12');
      expect(answer.field.name, 'Сторінки');
      expect(answer.field.unit, 'стор.');
      expect(answer.field.kind, AreaFieldKind.number);
    },
  );
}
