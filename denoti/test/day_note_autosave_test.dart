import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<Finder> reveal(String key) async {
    final field = _key(key);
    await Scrollable.ensureVisible(element(field), alignment: .5);
    await pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget, reason: key);
    return field;
  }

  Future<void> choose(String key) async {
    await tap(await reveal(key));
    await pumpAndSettle();
  }

  String input(String key) => widget<EditableText>(
    find.descendant(of: _key(key), matching: find.byType(EditableText)),
  ).controller.text;
}

void main() {
  final apple = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  final today = DateTime(2026, 12, 28);
  final day = DateTime(2026, 12, 25);
  final nextDay = DateTime(2026, 12, 26);
  late Directory directory;
  late JournalStore store;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('denoti_day_notes_');
    addTearDown(() => directory.deleteSync(recursive: true));
    store = JournalStore.open(directory)
      ..putArea(const Area(id: 'sleep', scale: AreaScale.faces))
      ..putArea(
        const Area(id: 'books', name: 'Читання', scale: AreaScale.faces),
      )
      ..save(nextDay, (mood: 2, note: 'Сусідній день'));
    addTearDown(() => store.close());
  });

  Future<void> open(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = defaultTargetPlatform == TargetPlatform.macOS
        ? const Size(1080, 740)
        : const Size(390, 844);
    addTearDown(t.view.reset);
    var selected = today;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => DayPage(
              store: store,
              today: today,
              selected: selected,
              onSelect: (date) => setState(() => selected = date),
              onProgressChanged: () {},
              areaRevision: 0,
              onAreasChanged: () {},
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.choose('day-3');
  }

  Future<void> restart(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    store.close();
    store = JournalStore.open(directory);
    await open(t);
  }

  Map<String?, String> sources() => {
    for (final source in store.noteSources(day: day, through: today))
      source.areaId: source.body,
  };

  testWidgets(
    'The final edit in every card and expanded area survives a date change and restart',
    (t) async {
      const notes = {
        'work': 'Річний звіт',
        'sport': 'Зимовий забіг',
        'love': 'Розмова',
        'sleep': 'Без будильника',
        'books': 'Остання глава',
      };
      const dayText = 'Мій день 25 грудня';
      await open(t);
      await t.choose('mood-4');
      await t.enterText(await t.reveal('day-note'), dayText);
      // No settling frame between the last keystroke and switching dates.
      await t.tap(_key('day-2'));
      await t.pumpAndSettle();
      expect(t.input('day-note'), 'Сусідній день');
      await t.choose('day-3');
      expect(t.input('day-note'), dayText);

      final expected = <String?, String>{null: dayText};
      for (final MapEntry(key: id, value: text) in notes.entries) {
        final card = 'area-$id-note';
        await t.enterText(await t.reveal(card), text);
        await t.tap(_key('day-2'));
        await t.pumpAndSettle();
        expect(t.input(card), isEmpty);
        await t.choose('day-3');
        expect(t.input(card), text);
        await t.choose('area-$id-expand');
        final full = 'area-$id-full-note';
        expect(t.input(full), text);
        final edited = '$text\nГотово ✓';
        await t.enterText(await t.reveal(full), edited);
        await t.choose('area-$id-apply');
        expect(t.input(card), edited);
        expected[id] = edited;
        expect(sources(), expected);
      }

      await restart(t);
      expect(sources(), expected);
      expect(store.notes(), isEmpty);
      expect(store.readDrafts(day, today), isEmpty);
      expect(store.readBetween(day, today), {
        day: (mood: 4, note: dayText),
        nextDay: (mood: 2, note: 'Сусідній день'),
      });
      expect(store.readAreasBetween(day, today).keys, [day]);
      expect(t.input('day-note'), dayText);
      for (final id in notes.keys) {
        expect(t.input('area-$id-note'), expected[id]);
      }
    },
    variant: apple,
  );

  testWidgets(
    'Explicitly cancelling an expanded edit preserves the stored text on restart',
    (t) async {
      const original = 'Текст у картці';
      await open(t);
      await t.enterText(await t.reveal('area-books-note'), original);
      await t.choose('area-books-expand');
      await t.enterText(await t.reveal('area-books-full-note'), 'Скасовано');
      await t.choose('area-books-cancel');
      await restart(t);
      expect(t.input('area-books-note'), original);
      expect(sources(), {'books': original});
      expect(store.readDraft(day), isNull);
    },
    variant: apple,
  );

  testWidgets(
    'Opening the expanded editor in the same frame includes the last keystroke',
    (t) async {
      await open(t);
      await t.enterText(await t.reveal('area-books-note'), 'План');
      final expand = await t.reveal('area-books-expand');
      t.testTextInput.enterText('План читання');
      await t.tap(expand);
      await t.pumpAndSettle();
      expect(t.input('area-books-full-note'), 'План читання');
      await t.enterText(
        await t.reveal('area-books-full-note'),
        'План читання на рік',
      );
      await t.choose('area-books-apply');
      expect(sources(), {'books': 'План читання на рік'});
    },
    variant: apple,
  );

  testWidgets(
    'Applying a full edit survives moving its card between desktop columns',
    (t) async {
      const edit = 'Остання правка у вузькому вікні';
      await open(t);
      await t.enterText(await t.reveal('area-sport-note'), 'Початок');
      await t.choose('area-sport-expand');
      await t.enterText(await t.reveal('area-sport-full-note'), edit);
      await t.enterText(await t.reveal('area-sport-full-duration'), '35');
      t.view.physicalSize = const Size(680, 740);
      await t.pumpAndSettle();
      expect(t.input('area-sport-full-note'), edit);
      await t.choose('area-sport-apply');
      expect(t.input('area-sport-note'), edit);
      expect(t.input('area-sport-duration'), '35');
      await restart(t);
      expect(sources(), {'sport': edit});
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Back keeps an invalid full edit as a local draft until corrected',
    (t) async {
      const original = 'Ранкова пробіжка';
      const edit = 'Додано вечірню прогулянку';
      await open(t);
      await t.enterText(await t.reveal('area-sport-note'), original);
      await t.choose('area-sport-expand');
      await t.enterText(await t.reveal('area-sport-full-duration'), '1441');
      await t.enterText(await t.reveal('area-sport-full-note'), edit);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      await restart(t);
      expect(sources(), {'sport': original});
      expect(t.input('area-sport-duration'), '1441');
      expect(t.input('area-sport-note'), edit);
      await t.enterText(await t.reveal('area-sport-duration'), '50');
      await restart(t);
      expect(t.input('area-sport-duration'), '50');
      expect(sources(), {'sport': edit});
      expect(store.readDraft(day), isNull);
    },
    variant: apple,
  );

  testWidgets(
    'Dismissing the expanded area by its drag handle retains the last edit',
    (t) async {
      const edit = 'Дописано перед закриттям';
      await open(t);
      await t.enterText(await t.reveal('area-books-note'), 'Чернетка');
      await t.choose('area-books-expand');
      await t.enterText(await t.reveal('area-books-full-note'), edit);
      final sheet = t.getRect(find.byType(BottomSheet));
      await t.dragFrom(
        sheet.topCenter + const Offset(0, 15),
        Offset(0, sheet.height * .8),
      );
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(t.input('area-books-note'), edit);
      await restart(t);
      expect(sources(), {'books': edit});
    },
    variant: apple,
  );
}
