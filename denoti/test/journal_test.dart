import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/notes_page.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  testWidgets(
    'Draft survives tab navigation, saved mood and note survive restart',
    (tester) async {
      final directory = Directory.systemTemp.createTempSync('denoti_stage2_');
      addTearDown(() => directory.deleteSync(recursive: true));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      var db = JournalStore.open(directory)..setLanguage('uk');
      await tester.pumpWidget(Denoti(store: db));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Почати'));
      await tester.pumpAndSettle();
      expect(find.text('Мій день'), findsOneWidget);
      expect(db.started, isTrue);
      Future<void> tab(int index) async {
        await tester.tap(find.byKey(ValueKey('tab-$index')));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const ValueKey('mood-4')));
      await tester.pumpAndSettle();
      expect(find.text('Добре'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('day-note')),
        'Вечірня прогулянка',
      );
      await tester.pumpAndSettle();
      await tab(1);
      expect(find.text('На цей день задач немає'), findsOneWidget);
      final notes = find.byType(NotesPage, skipOffstage: false);
      expect(notes, findsNothing);
      await tab(2);
      final tabs = tester.widget<JournalTabs>(find.byType(JournalTabs));
      expect(tabs.labels, [
        'День',
        'Плани',
        'Нотатки',
        'Статистика',
        'Застосунки',
        'Налаштування',
      ]);
      expect(tabs.selected, 2);
      expect(tester.widget<NotesPage>(notes).active, isTrue);
      await tab(3);
      expect(tester.widget<NotesPage>(notes).active, isFalse);
      await tester.tap(find.byKey(const ValueKey('stats-calendar')));
      await tester.pumpAndSettle();
      expect(find.text('Тут будуть твої записи'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('calendar-first-action')));
      await tester.pumpAndSettle();
      expect(find.text('Мій день'), findsOneWidget);
      expect(find.text('Вечірня прогулянка'), findsOneWidget);
      await tester.ensureVisible(find.text('Зберегти'));
      await tester.tap(find.text('Зберегти'));
      await tester.pumpAndSettle();
      expect(find.text('Запис збережено'), findsOneWidget);
      final now = DateTime.now();
      expect(db.readBetween(now, now).values.single, (
        mood: 4,
        note: 'Вечірня прогулянка',
      ));
      await tab(3);
      expect(find.text('Вечірня прогулянка'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('stats-overview')));
      await tester.pumpAndSettle();
      expect(find.text('Вечірня прогулянка'), findsOneWidget);
      await tab(4);
      final language = find.byKey(const ValueKey('settings-language'));
      await Scrollable.ensureVisible(tester.element(language), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(language);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-en')));
      await tester.pumpAndSettle();
      expect(find.text('Language'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      db.close();

      db = JournalStore.open(directory);
      addTearDown(db.close);
      await tester.pumpWidget(Denoti(store: db));
      await tester.pumpAndSettle();
      expect(find.text('My day'), findsOneWidget);
      expect(find.text('Вечірня прогулянка'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
