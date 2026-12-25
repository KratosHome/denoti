import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/area_settings.dart' show AreaCreatedNotice;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<Finder> reveal(String name) async {
    final control = _key(name);
    expect(control, findsOneWidget, reason: name);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: name);
    return control;
  }

  Future<void> choose(String name) async {
    await tap(await reveal(name));
    await pumpAndSettle();
  }

  Future<void> fill(String name, String text) async {
    await enterText(await reveal(name), text);
    await pumpAndSettle();
  }

  String input(String name) => widget<EditableText>(
    find.descendant(of: _key(name), matching: find.byType(EditableText)),
  ).controller.text;

  Future<void> addField(String name, AreaFieldKind kind, {String? unit}) async {
    await choose('area-add-field');
    await choose('field-kind-${kind.name}');
    await fill('area-field', name);
    if (unit != null) await fill('area-unit', unit);
    await choose('field-save');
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
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
    today = DateUtils.dateOnly(DateTime.now());
  });

  Future<void> open(WidgetTester t, {bool compact = false}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = compact ? const Size(320, 568) : const Size(402, 874);
    addTearDown(t.view.reset);
    if (compact) {
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  AreaEntry saved(String id) =>
      store.readAreasBetween(today, today)[today]![id]!;

  testWidgets(
    'Reading appears immediately and retains its original rating and unit in history',
    (t) async {
      const title = 'Читання';
      const prompt = 'Що запам’яталося з книги?';
      const pages = 'Кількість сторінок';
      const note = 'Сьогодні дочитав перший розділ.';
      await open(t);
      await t.choose('add-area');
      await t.choose('area-custom');
      await t.fill('area-name', title);
      await t.choose('area-icon');
      await t.choose('area-icon-book');
      await t.choose('area-scale-points');
      await t.fill('area-question', prompt);
      await t.addField(pages, AreaFieldKind.number, unit: 'стор.');
      await t.addField('Автор', AreaFieldKind.text);
      await t.addField('Дочитав книгу', AreaFieldKind.yesNo);
      expect(_key('area-preview'), findsOneWidget);
      await t.choose('area-save');
      expect(find.byType(AreaCreatedNotice), findsOneWidget);

      Area reading() => store.listAreas().singleWhere((a) => a.name == title);
      final area = reading();
      final id = area.id;
      expect(area.icon, 'book');
      expect(area.question, prompt);
      expect(area.scale, AreaScale.points);
      expect(
        area.allFields.map((f) => f.kind),
        unorderedEquals(AreaFieldKind.values),
      );
      final pageField = area.allFields.singleWhere((f) => f.name == pages);
      expect(pageField.unit, 'стор.');
      expect(_key('area-$id-field-${pageField.id}'), findsOneWidget);
      expect(find.text(prompt), findsWidgets);
      await t.choose('area-$id-expand');
      await t.choose('area-$id-full-rate-4');
      await t.fill('area-$id-full-note', note);
      await t.fill('area-$id-full-field-${pageField.id}', '24');
      expect(store.readAreasBetween(today, today), isEmpty);
      await t.choose('area-$id-apply');
      expect(store.readDraft(today), isNull);
      expect(t.input('area-$id-note'), note);

      void expectOriginal() {
        final entry = saved(id);
        expect(entry.scale, AreaScale.points);
        expect(entry.rating, 4);
        expect(entry.note, note);
        expect(
          entry.allAnswers.single,
          AreaAnswer(field: pageField, value: '24'),
        );
      }

      expectOriginal();
      await t.choose('day-1');
      await t.choose('area-$id-edit');
      await t.choose('area-scale-hearts');
      await t.choose('remove-field-${pageField.id}');
      await t.choose('confirm-remove-field');
      await t.choose('area-save');
      expect(reading().scale, AreaScale.hearts);
      expect(reading().allFields, hasLength(2));
      expect(_key('area-$id-field-${pageField.id}'), findsNothing);
      expect(_key('area-$id-rate-4'), findsNothing);
      await t.choose('area-$id-rate-2');
      await t.choose('day-0');
      await t.fill('day-note', 'Ще одна думка про день');
      expectOriginal();

      await t.choose('tab-3');
      await t.choose('stats-calendar');
      final card = _key('calendar-area-$id');
      Finder detail(String text) =>
          find.descendant(of: card, matching: find.textContaining(text));
      expect(detail('4 / 5'), findsOneWidget);
      expect(detail('24 стор.'), findsOneWidget);
      expect(detail(note), findsOneWidget);
    },
  );

  testWidgets('Zero and No are answers, and clearing both removes them', (
    t,
  ) async {
    store.putArea(
      const Area(
        id: 'books',
        name: 'Читання',
        scale: AreaScale.points,
        fields: [
          AreaField(id: 'pages', name: 'Сторінок', kind: AreaFieldKind.number),
          AreaField(id: 'title', name: 'Книга', kind: AreaFieldKind.text),
          AreaField(id: 'done', name: 'Дочитав', kind: AreaFieldKind.yesNo),
        ],
      ),
    );
    await open(t, compact: true);
    await t.fill('area-books-field-pages', '0');
    await t.choose('area-books-field-done-yes');
    await t.choose('area-books-field-done-no');
    Map<String, String> answers() => {
      for (final a in saved('books').allAnswers) a.field.id: a.value,
    };
    expect(answers(), {'pages': '0', 'done': 'no'});
    await t.fill('area-books-field-title', 'Записки');
    await t.fill('area-books-field-pages', '');
    await t.choose('area-books-field-done-no');
    expect(answers(), {'title': 'Записки'});
    await t.fill('area-books-field-title', '');
    expect(store.readAreasBetween(today, today), isEmpty);
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readDraft(today), isNull);
    expect(_key('confirm-delete-day'), findsNothing);
  });

  testWidgets(
    'Editing a pre-existing long note does not truncate the remaining text',
    (t) async {
      final original = '${'т' * 2100}🌙';
      store.saveDay(
        today,
        (mood: null, note: ''),
        {'work': AreaEntry(scale: AreaScale.points, note: original)},
      );
      await open(t);
      await t.choose('area-work-expand');
      expect(t.input('area-work-full-note'), original);
      await t.fill('area-work-full-note', original.substring(1));
      await t.choose('area-work-apply');
      expect(saved('work').note, original.substring(1));
    },
  );

  testWidgets(
    'Full editor cancels independently and limits notes to 2,000 graphemes',
    (t) async {
      await open(t, compact: true);
      await t.fill('area-work-note', 'План');
      await t.choose('area-work-expand');
      await t.fill('area-work-full-note', 'Тимчасовий текст');
      await t.choose('area-work-full-rate-1');
      await t.choose('area-work-cancel');
      expect(t.input('area-work-note'), 'План');
      expect(saved('work').note, 'План');
      expect(saved('work').rating, isNull);
      await t.choose('area-work-expand');
      expect(t.input('area-work-full-note'), 'План');
      final limit = '${'а' * 1999}👩‍💻';
      await t.fill('area-work-full-note', 'Початок');
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isTrue);
      t.testTextInput.enterText('$limit!');
      await t.pumpAndSettle();
      expect(t.input('area-work-full-note'), limit);
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      await t.choose('area-work-apply');
      expect(saved('work').rating, isNull);
      expect(saved('work').note, limit);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Duplicate field names are rejected before editing the day', (
    t,
  ) async {
    await open(t, compact: true);
    await t.choose('area-sport-edit');
    await t.addField('Вправи', AreaFieldKind.number);
    await t.addField(' Вправи ', AreaFieldKind.text);
    expect(find.text(StringsUk().areaFieldDuplicate), findsOneWidget);
    await t.fill('area-field', 'Місце');
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pumpAndSettle();
    await t.choose('field-save');
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    await t.choose('area-save');
    final sport = store.listAreas().singleWhere((a) => a.id == 'sport');
    final place = sport.allFields.singleWhere((f) => f.name == 'Місце');
    expect(place.kind, AreaFieldKind.text);
    expect(_key('area-sport-field-${place.id}'), findsOneWidget);
    expect(store.readAreasBetween(today, today), isEmpty);
  });

  testWidgets('Working hours accept fractions but never exceed 24', (t) async {
    await open(t);
    await t.choose('area-work-expand');
    await t.fill('area-work-full-field-focus', '25');
    expect(t.widget<FilledButton>(_key('area-work-apply')).onPressed, isNull);
    await t.fill('area-work-full-field-focus', '1,5');
    await t.choose('area-work-apply');
    final answer = saved('work').allAnswers.single;
    expect(answer.field.id, 'focus');
    expect(answer.value.replaceAll(',', '.'), '1.5');
  });
}
