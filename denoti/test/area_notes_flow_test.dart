import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key<T extends Object>(T id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> openNotes(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    await choose('notes-tab-all');
  }

  Future<void> choose<T extends Object>(T id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: '$id');
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: '$id');
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> unlinkArea(int id) async {
    await choose('note-menu-$id');
    await choose('note-unlink');
    await choose('area-notes-unlink-confirm');
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final yesterday = DateUtils.addDaysToDate(today, -1);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
  });

  testWidgets('Search a custom area and create without an implicit date', (
    t,
  ) async {
    store.putArea(
      const Area(id: 'books', name: 'Читання', scale: AreaScale.faces),
    );
    await t.openNotes(store);
    await t.choose('notes-areas');
    expect(_key('notes-area-sleep'), findsNothing);
    expect(_key('notes-area-cycle'), findsNothing);
    await t.enterText(_key('notes-areas-search'), 'ЧИТА');
    await t.pumpAndSettle();
    expect(_key('notes-area-sport'), findsNothing);
    await t.choose('notes-area-books');
    await t.choose('note-create');
    expect(_key('note-area-books'), findsOneWidget);
    expect(_key(('note-day', today)), findsNothing);
    await t.enterText(_key('note-body'), 'Почати нову книжку');
    await t.choose('note-back');
    final note = store.notes().single;
    expect(note.links, const NoteLinks(areas: ['books']));
    expect(_key('note-open-${note.id}'), findsOneWidget);
    await t.choose('area-notes-filter');
    expect(_key('note-open-${note.id}'), findsNothing);
    await t.choose('area-notes-all');
    await t.choose('area-notes-change');
    await t.choose('notes-area-work');
    expect(_key('note-open-${note.id}'), findsNothing);
    await t.choose('area-notes-back');
    expect(_key('note-open-${note.id}'), findsOneWidget);
  });

  testWidgets(
    'Dated attachment preserves other links and excludes exact matches',
    (t) async {
      final note = store.saveNote(
        title: 'План',
        body: 'Спільна поїздка',
        links: NoteLinks(areas: ['work'], days: [yesterday]),
      );
      final existing = store.saveNote(
        title: 'Сьогодні',
        body: '',
        links: NoteLinks(areas: ['sport'], days: [today]),
      );
      await t.openNotes(store, size: const Size(940, 680));
      await t.choose('notes-areas');
      await t.choose('notes-area-sport');
      await t.choose('area-notes-date');
      await t.tap(find.text('Готово'));
      await t.pumpAndSettle();
      await t.choose('area-notes-existing');
      expect(_key('note-open-${existing.id}'), findsNothing);
      expect(
        find.textContaining('і до сфери, і до вибраного дня'),
        findsOneWidget,
      );
      await t.enterText(_key('note-search'), 'ПОЇЗДКА');
      await t.pumpAndSettle();
      await t.choose('note-open-${note.id}');
      expect(store.notes(areaId: 'sport', day: today), hasLength(2));
      expect(store.notes(), hasLength(2));
      await t.choose('area-notes-existing');
      expect(find.text('Немає інших нотаток для прив’язки'), findsOneWidget);
      await t.choose('area-notes-back');
      await t.unlinkArea(note.id);
      final saved = store.noteById(note.id)!;
      expect(saved.links.areas, ['work']);
      expect(saved.links.days, [yesterday, today]);
      expect(saved.body, note.body);
      expect(saved.updatedAt, note.updatedAt);
      expect(_key('note-open-${note.id}'), findsNothing);
    },
  );

  testWidgets(
    'An existing area note can be linked to the day without copying',
    (t) async {
      final note = store.saveNote(
        title: 'Біг',
        body: '',
        links: const NoteLinks(areas: ['sport']),
      );
      await t.openNotes(store);
      await t.choose('note-open-${note.id}');
      await t.choose('note-area-sport');
      expect(_key('note-open-${note.id}'), findsOneWidget);
      await t.choose('area-notes-filter');
      await t.choose('area-notes-existing');
      await t.choose('note-open-${note.id}');
      await t.choose('note-open-${note.id}');
      expect(_key(('note-day', today)), findsOneWidget);
      await t.choose(('note-day', today));
      await t.choose('note-open-${note.id}');
      await t.choose('note-edit');
      await t.choose('note-area-sport');
      await t.choose('note-link-area-work');
      await t.choose('note-link-save');
      await t.choose('note-done');
      expect(
        store.notes().single.links,
        NoteLinks(areas: ['work'], days: [today]),
      );
    },
  );

  testWidgets('A reader reloads area changes before autosaving again', (
    t,
  ) async {
    final note = store.saveNote(
      title: 'Минуле',
      body: '',
      links: NoteLinks(areas: ['work', 'sport'], days: [yesterday]),
    );
    await t.openNotes(store);
    await t.choose('note-open-${note.id}');
    await t.choose('note-area-sport');
    expect(_key('note-open-${note.id}'), findsOneWidget);
    await t.unlinkArea(note.id);
    await t.choose('area-notes-back');
    expect(_key('note-area-sport'), findsNothing);
    await t.choose('note-edit');
    await t.enterText(_key('note-body'), 'Новий текст');
    await t.choose('note-done');
    expect(
      store.notes().single.links,
      NoteLinks(areas: ['work'], days: [yesterday]),
    );
    await t.choose('note-area-work');
    await t.choose('note-menu-${note.id}');
    await t.choose('note-delete');
    await t.choose('note-delete-confirm');
    await t.choose('area-notes-back');
    expect(_key('notes-areas'), findsOneWidget);
    expect(store.notes(), isEmpty);
  });

  testWidgets(
    'Retained links stay readable and removable for an archived area',
    (t) async {
      final note = store.saveNote(
        title: 'План',
        body: '',
        links: const NoteLinks(areas: ['sport']),
      );
      store.removeArea('sport');
      await t.openNotes(store);
      await t.choose('note-open-${note.id}');
      await t.choose('note-area-sport');
      expect(_key('note-create'), findsNothing);
      expect(_key('area-notes-existing'), findsNothing);
      expect(find.textContaining('Сферу приховано'), findsOneWidget);
      await t.unlinkArea(note.id);
      await t.choose('area-notes-back');
      expect(store.noteById(note.id)!.links.isEmpty, isTrue);
      expect(_key('note-area-sport'), findsNothing);
    },
  );

  testWidgets(
    'A multi-date note never supplies an arbitrary date to the next note',
    (t) async {
      final note = store.saveNote(
        title: 'План',
        body: '',
        links: NoteLinks(areas: ['sport'], days: [yesterday, today]),
      );
      final other = store.saveNote(
        title: 'Без дати',
        body: '',
        links: const NoteLinks(areas: ['sport']),
      );
      await t.openNotes(store);
      await t.choose('note-open-${note.id}');
      await t.choose('note-area-sport');
      expect(_key('note-open-${other.id}'), findsOneWidget);
      expect(t.widget<Text>(_key('area-total')).data, '2');
      expect(t.widget<Text>(_key('area-for-day')).data, '1');
      await t.choose('note-create');
      expect(_key(('note-day', yesterday)), findsNothing);
      expect(_key(('note-day', today)), findsNothing);
      await t.choose('note-back');
      expect(store.notes(), hasLength(2));
    },
  );

  testWidgets('Changing from a day to an area reuses a single list in RTL', (
    t,
  ) async {
    store.setLanguage('ar');
    final note = store.saveNote(
      title: 'فكرة',
      body: '',
      links: NoteLinks(areas: ['work'], days: [today]),
    );
    await t.openNotes(store, size: const Size(320, 568));
    await t.choose('tab-0');
    await t.choose('day-notes-${today.toIso8601String().split('T').first}');
    await t.choose('note-open-${note.id}');
    await t.choose('note-area-work');
    expect(_key('area-notes-page'), findsOneWidget);
    await t.choose('note-open-${note.id}');
    await t.choose(('note-day', today));
    expect(_key('day-notes-page'), findsOneWidget);
    await t.choose('day-notes-back');
    expect(_key('area-notes-page'), findsNothing);
    expect(_key('tab-0'), findsOneWidget);
  });
}
