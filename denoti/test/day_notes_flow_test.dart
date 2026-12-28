import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key<T extends Object>(T key) => find.byKey(ValueKey(key));
String _iso(DateTime date) => date.toIso8601String().split('T').first;

extension on WidgetTester {
  Future<void> choose<T extends Object>(T key) async {
    final target = _key(key);
    expect(target, findsOneWidget, reason: '$key');
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: '$key');
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> start(
    JournalStore store, [
    Size size = const Size(390, 844),
  ]) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final yesterday = DateUtils.addDaysToDate(today, -1);
  final todayKey = 'day-notes-${_iso(today)}';
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  testWidgets(
    'Create on yesterday without changing the journal draft and edit from the collection',
    (t) async {
      const draft = DaySnapshot(entry: (mood: 2, note: 'Справи'));
      store.writeDraft(yesterday, draft);
      await t.start(store, const Size(940, 680));
      await t.choose('day-1');
      await t.choose('day-notes-${_iso(yesterday)}');
      await t.choose('note-create');
      expect(_key(('note-day', yesterday)), findsOneWidget);
      await t.enterText(_key('note-body'), 'Перший текст');
      await t.choose('note-back');
      final id = store.notes(day: yesterday).single.id;
      expect(store.notes(day: today), isEmpty);
      await t.choose('day-notes-back');
      expect(_key('day-notes-marker-1'), findsOneWidget);
      expect(_key('day-notes-marker-0'), findsNothing);
      expect(store.readDraft(yesterday)!.sameAs(draft), isTrue);
      expect(store.hasEntriesThrough(today), isFalse);
      await t.choose('tab-2');
      await t.choose('notes-tab-all');
      await t.choose('note-open-$id');
      await t.choose('note-edit');
      await t.enterText(_key('note-body'), 'Оновлений текст');
      await t.choose('note-done');
      await t.choose(('note-day', yesterday));
      expect(find.text('Оновлений текст'), findsOneWidget);
      await t.choose('note-open-$id');
      expect(_key('note-edit'), findsOneWidget);
      await t.choose('note-back');
      expect(_key('day-notes-page'), findsNothing);
      await t.choose('tab-0');
      await t.choose('day-notes-${_iso(yesterday)}');
      expect(find.text('Оновлений текст'), findsOneWidget);
      expect(store.notes(), hasLength(1));
    },
  );

  testWidgets('Find an existing note and remove just the new date', (t) async {
    final first = store.saveNote(
      title: 'Вже тут',
      body: '',
      links: NoteLinks(days: [today]),
    );
    final original = store.saveNote(
      title: 'Поїздка',
      body: 'Біля озера',
      links: NoteLinks(days: [yesterday], areas: ['sport']),
    );
    await t.start(store);
    await t.choose(todayKey);
    expect(_key('note-open-${original.id}'), findsNothing);
    await t.choose('day-notes-existing');
    expect(_key('note-open-${first.id}'), findsNothing);
    await t.enterText(_key('note-search'), 'ОЗЕРА');
    await t.pumpAndSettle();
    await t.choose('note-open-${original.id}');
    expect(store.notes(day: today), hasLength(2));
    await t.choose('day-notes-existing');
    expect(find.text('Немає інших нотаток для прив’язки'), findsOneWidget);
    await t.choose('day-notes-back');
    await t.choose('note-menu-${original.id}');
    await t.choose('note-unlink');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(store.notes(day: today), hasLength(2));
    await t.choose('note-menu-${original.id}');
    await t.choose('note-unlink');
    await t.choose('day-notes-unlink-confirm');
    expect(store.notes(day: today).single.id, first.id);
    expect(store.noteById(original.id)!.links, original.links);
    expect(_key('note-open-${original.id}'), findsNothing);
    await t.choose('day-notes-all');
    await t.choose('note-open-${original.id}');
    await t.choose(('note-day', yesterday));
    expect(_key('note-open-${first.id}'), findsNothing);
    expect(_key('note-open-${original.id}'), findsOneWidget);
    await t.choose('day-notes-back');
    expect(_key(todayKey), findsOneWidget);
  });

  testWidgets('Reader never restores a removed day on subsequent autosave', (
    t,
  ) async {
    final id = store
        .saveNote(
          title: 'План',
          body: '',
          links: NoteLinks(days: [today, yesterday]),
        )
        .id;
    await t.start(store);
    await t.choose('tab-2');
    await t.choose('notes-tab-all');
    await t.choose('note-open-$id');
    await t.choose(('note-day', today));
    await t.choose('note-menu-$id');
    await t.choose('note-unlink');
    await t.choose('day-notes-unlink-confirm');
    await t.choose('day-notes-back');
    expect(_key(('note-day', today)), findsNothing);
    await t.choose('note-edit');
    await t.enterText(_key('note-body'), 'Запис');
    await t.choose('note-done');
    expect(store.noteById(id)!.links.days, [yesterday]);
    await t.choose(('note-day', yesterday));
    await t.choose('note-menu-$id');
    await t.choose('note-delete');
    await t.choose('note-delete-confirm');
    await t.choose('day-notes-back');
    expect(_key('note-edit'), findsNothing);
    expect(_key('notes-calendar'), findsOneWidget);
    expect(store.notes(), isEmpty);
    await t.choose('tab-0');
    expect(_key('day-notes-marker-1'), findsNothing);
  });

  testWidgets('All notes leaves new notes undated and keeps the filter', (
    t,
  ) async {
    await t.start(store);
    await t.choose('tab-2');
    await t.choose('notes-tab-all');
    await t.choose('notes-calendar');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    await t.choose('day-notes-all');
    await t.choose('note-create');
    expect(_key(('note-day', today)), findsNothing);
    await t.enterText(_key('note-body'), 'Без дати');
    await t.choose('note-back');
    final id = store.notes().single.id;
    expect(store.notes(day: today), isEmpty);
    expect(_key('note-open-$id'), findsOneWidget);
    await t.choose('day-notes-filter');
    expect(_key('note-open-$id'), findsNothing);
    await t.choose('day-notes-back');
    expect(_key('note-open-$id'), findsOneWidget);
  });

  testWidgets('Blank linked notes leave no markers, even on small screens', (
    t,
  ) async {
    store.setLanguage('ar');
    await t.start(store, const Size(320, 568));
    await t.choose(todayKey);
    await t.choose('note-create');
    await t.enterText(_key('note-body'), '  ');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.choose('day-notes-back');
    expect(_key('day-notes-marker-0'), findsNothing);
    expect(store.notes(), isEmpty);
  });
}
