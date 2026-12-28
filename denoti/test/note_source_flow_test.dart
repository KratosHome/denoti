import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> launch(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }

  Future<void> choose(String id) async {
    final button = _key(id);
    expect(button, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(button), alignment: .5);
    await pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget, reason: id);
    await tap(button);
    await pumpAndSettle();
  }

  Future<void> write(String id, String text) async {
    final field = _key(id);
    await Scrollable.ensureVisible(element(field), alignment: .5);
    await pumpAndSettle();
    await enterText(field, text);
    await pumpAndSettle();
  }
}

void main() {
  late JournalStore store;
  final today = DateUtils.dateOnly(DateTime.now());
  final iso = today.toIso8601String().split('T').first;
  final daySource = 'note-source-day:$iso';
  final workSource = 'note-source-area:$iso:work';

  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  void badge(String key, int count) => expect(
    find.descendant(of: _key(key), matching: find.text('$count')),
    findsOneWidget,
  );

  testWidgets(
    'Day and area cards reflect edits and clearing without duplicate notes',
    (t) async {
      await t.launch(store);
      await t.write('day-note', 'Та сама думка');
      await t.write('area-work-note', 'Та сама думка');
      badge('area-notes-count-work', 1);
      badge('day-notes-count-$iso', 2);
      await t.choose('day-notes-$iso');
      expect(_key(workSource), findsOneWidget);
      await t.choose(daySource);
      await t.write('note-source-body', 'Оновлено в нотатках');
      await t.choose('note-source-save');
      expect(_key('note-source-dialog'), findsNothing);
      expect(find.text('Оновлено в нотатках'), findsOneWidget);
      await t.choose('day-notes-back');
      expect(find.text('Оновлено в нотатках'), findsOneWidget);
      await t.choose('area-notes-work');
      expect(_key(daySource), findsNothing);
      await t.choose(workSource);
      await t.write('note-source-body', 'Підсумки роботи');
      await t.choose('note-source-save');
      await t.choose('area-notes-back');
      expect(find.text('Підсумки роботи'), findsOneWidget);
      await t.choose('tab-2');
      await t.choose('notes-tab-all');
      await t.write('note-search', 'підсумки');
      expect(_key(daySource), findsNothing);
      await t.choose(workSource);
      await t.write('note-source-body', '');
      await t.choose('note-source-save');
      expect(_key(workSource), findsNothing);
      await t.choose('tab-0');
      badge('area-notes-count-work', 0);
      badge('day-notes-count-$iso', 1);
      expect(find.text('Підсумки роботи'), findsNothing);
      expect(store.notes(), isEmpty);
      expect(store.noteSources().single.body, 'Оновлено в нотатках');
      expect(store.readDraft(today), isNull);
    },
  );

  testWidgets('Nested area picker cannot overwrite an expanded edit', (
    t,
  ) async {
    store.saveDay(
      today,
      (mood: 3, note: ''),
      const {'work': AreaEntry(scale: AreaScale.points, note: 'Перша версія')},
    );
    await t.launch(store, size: const Size(320, 568));
    await t.choose('area-work-expand');
    await t.write('area-work-full-note', 'Наступна версія');
    final open = find.descendant(
      of: find.byType(BottomSheet),
      matching: _key('area-notes-work'),
    );
    await Scrollable.ensureVisible(t.element(open), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(open);
    await t.pumpAndSettle();
    await t.choose(workSource);
    expect(t.widget<TextField>(_key('note-source-body')).readOnly, isTrue);
    expect(_key('note-source-save'), findsNothing);
    await t.tap(find.text('Закрити'));
    await t.pumpAndSettle();
    await t.choose('area-notes-back');
    await t.choose('area-work-apply');
    expect(store.noteSources().single.body, 'Наступна версія');
    expect(store.notes(), isEmpty);
  });

  testWidgets('A stale source stays open with its unsaved text', (t) async {
    store.save(today, (mood: null, note: 'Текст'));
    await t.launch(store, size: const Size(1100, 720));
    await t.choose('tab-2');
    await t.choose('notes-tab-all');
    await t.choose(daySource);
    await t.write('note-source-body', 'Мій варіант');
    store.save(today, (mood: 4, note: 'Отримана зміна'));
    await t.choose('note-source-save');
    expect(_key('note-source-dialog'), findsOneWidget);
    expect(find.text('Мій варіант'), findsOneWidget);
    expect(store.noteSources().single.body, 'Отримана зміна');
    await t.tap(find.text('Скасувати'));
    await t.pumpAndSettle();
    expect(_key('note-source-dialog'), findsNothing);
  });

  testWidgets('Keyboard and rotation retain both lines and a visible input', (
    t,
  ) async {
    const first = 'Три ескізи для листівки';
    const edited = '$first\nДень показу в четвер';
    store.save(today, (mood: 4, note: first));
    await t.launch(store, size: const Size(320, 568));
    await t.choose('tab-2');
    await t.choose('notes-tab-all');
    await t.choose(daySource);
    await t.write('note-source-body', edited);
    t.platformDispatcher.textScaleFactorTestValue = 1.75;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    t.view.viewInsets = const FakeViewPadding(bottom: 230);
    for (final size in [const Size(320, 568), const Size(680, 375)]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      final body = _key('note-source-body');
      final editable = find.descendant(
        of: body,
        matching: find.byType(EditableText),
      );
      expect(t.widget<EditableText>(editable).focusNode.hasFocus, isTrue);
      expect(t.getRect(editable).bottom, lessThan(size.height - 230));
      expect(t.getRect(editable).top, greaterThanOrEqualTo(0));
      expect(t.widget<TextField>(body).controller!.text, edited);
      expect(_key('note-source-save').hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    await t.enterText(_key('note-source-body'), '$edited.');
    await t.pumpAndSettle();
    await t.choose('note-source-save');
    expect(store.noteSources().single.body, '$edited.');
  });

  testWidgets('Returning from Notes refreshes the open archive day', (t) async {
    store.save(today, (mood: 4, note: 'Початковий запис'));
    await t.launch(store);
    await t.choose('tab-3');
    await t.choose('stats-calendar');
    await t.choose('calendar-details');
    store.save(today, (mood: 4, note: 'Надійшло з іншого пристрою'));
    syncUpdates(store).value++;
    await t.pumpAndSettle();
    expect(find.text('Надійшло з іншого пристрою'), findsOneWidget);
    await t.choose('day-notes-$iso');
    await t.choose(daySource);
    await t.write('note-source-body', 'Змінено у списку');
    await t.choose('note-source-save');
    await t.choose('day-notes-back');
    expect(find.text('Змінено у списку'), findsOneWidget);
    expect(find.text('Початковий запис'), findsNothing);
    await t.choose('archive-close');
    await t.choose('tab-0');
    expect(find.text('Змінено у списку'), findsOneWidget);
  });
}
