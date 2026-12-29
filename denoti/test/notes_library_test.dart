import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

Finder _key(String name) => find.byKey(ValueKey(name));
final _today = DateUtils.dateOnly(DateTime.now());

extension on WidgetTester {
  Future<void> open(JournalStore store, {double width = 390}) async {
    store
      ..markStarted()
      ..setLanguage('uk');
    view.devicePixelRatio = 1;
    view.physicalSize = Size(width, 844);
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await go('tab-2');
  }

  Future<void> go(String name) async {
    final target = _key(name);
    expect(target, findsOneWidget, reason: name);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> moveAbove(String from, String before) async {
    final handle = _key(from);
    final dy = getCenter(_key(before)).dy - getCenter(handle).dy;
    await timedDrag(
      handle,
      Offset(0, dy - 16),
      const Duration(milliseconds: 600),
    );
    await pumpAndSettle();
  }

  Future<void> nameFolder(String text) async {
    await enterText(_key('folder-name'), text);
    await pump();
    await go('folder-save');
  }
}

void main() {
  for (final (width, order) in [
    (1080.0, ['A', 'B', 'C']),
    (390.0, ['C', 'B', 'A']),
    (430.0, ['A', 'C', 'B']),
  ]) {
    testWidgets('Edit-time ties ignore local insertion order $order', (
      t,
    ) async {
      final root = Directory.systemTemp.createTempSync('notes-time-');
      addTearDown(() => root.deleteSync(recursive: true));
      final store = JournalStore.open(root);
      addTearDown(store.close);
      for (final body in order) {
        store.saveNote(title: 'Звіт', body: body, links: const NoteLinks());
      }
      final db = sqlite3.open('${root.path}/denoti.sqlite');
      addTearDown(db.close);
      // A and B share the exact same edit time. C is one microsecond newer.
      db.execute("UPDATE notes SET updated_at = ? + (body = 'C')", [
        DateTime.utc(2026, 12, 29).microsecondsSinceEpoch,
      ]);
      await t.open(store, width: width);
      await t.go('notes-tab-all');
      double y(String body) => t.getTopLeft(find.text(body)).dy;
      expect(y('C'), lessThan(y('A')));
      expect(y('A'), lessThan(y('B')));
      await t.go('notes-sort');
      await t.go('sort-oldest');
      expect(y('A'), lessThan(y('B')));
      expect(y('B'), lessThan(y('C')));
    });
  }

  testWidgets('Folders opens first. A direct drag saves the displayed order', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final folder = store.createNoteFolder('Альбом');
    final second = store.createNoteFolder('Бібліотека');
    final notes = [
      for (final name in ['Бірюза', 'Аметист', 'Цитрин'])
        store.saveNote(
          title: name,
          body: '',
          links: const NoteLinks(),
          initialFolderId: folder,
        ),
    ];
    await t.open(store);
    final x = [
      for (final tab in ['folders', 'day', 'all'])
        t.getCenter(_key('notes-tab-$tab')).dx,
    ];
    expect(x, orderedEquals([...x]..sort()));
    expect(_key('folder-dates'), findsNothing);
    expect(find.text('За датами'), findsNothing);
    expect(_key('folder-menu-$second'), findsOneWidget);
    expect(_key('folder-drag-none'), findsNothing);
    expect(find.text('Власний порядок'), findsOneWidget);
    expect(store.noteSortPreferences(), isEmpty);
    await t.moveAbove('folder-drag-$second', 'folder-drag-$folder');
    expect(
      t.getTopLeft(_key('folder-$second')).dy,
      lessThan(t.getTopLeft(_key('folder-$folder')).dy),
    );
    expect(store.noteSortPreferences()['folders:-']?.sort, NoteSort.manual);
    await t.go('folder-$folder');
    expect(find.text('Власний порядок'), findsOneWidget);
    expect(store.noteSortPreferences()['notes:$folder'], isNull);
    final initial = store.orderedFolderNotes(folder);
    await t.moveAbove('note-drag-${initial.last}', 'note-drag-${initial[1]}');
    expect(store.orderedFolderNotes(folder), [
      initial.first,
      initial.last,
      initial[1],
    ]);
    expect(store.noteSortPreferences()['notes:$folder']?.sort, NoteSort.manual);
    expect(find.text('Власний порядок'), findsOneWidget);
    await t.enterText(_key('note-search'), 'и');
    await t.pumpAndSettle();
    expect(_key('note-row-${notes.last.id}'), findsOneWidget);
    expect(_key('note-drag-${notes.last.id}'), findsNothing);
    await t.enterText(_key('note-search'), '');
    await t.pumpAndSettle();
    expect(_key('note-drag-${notes.last.id}'), findsOneWidget);
    await t.go('notes-tab-folders');
    await t.enterText(_key('note-search'), 'б');
    await t.pumpAndSettle();
    expect(_key('folder-drag-$folder'), findsNothing);
    expect(_key('folder-menu-$folder'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Sidebar reorders subfolders independently of their parent', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final parent = store.createNoteFolder('Робота');
    final other = store.createNoteFolder('Особисте');
    final first = store.createNoteFolder('А', parentId: parent);
    final second = store.createNoteFolder('Б', parentId: parent);
    await t.open(store, width: 1100);
    await t.go('tree-toggle-$parent');
    await t.moveAbove('tree-drag-$second', 'tree-drag-$first');
    expect(
      store.noteFolders().singleWhere((f) => f.id == second).parentId,
      parent,
    );
    expect(
      store.noteSortPreferences()['folders:$parent']?.sort,
      NoteSort.manual,
    );
    expect(store.noteSortPreferences()['folders:-'], isNull);
    await t.moveAbove('tree-drag-$parent', 'tree-drag-$other');
    expect(
      t.getTopLeft(_key('tree-$second')).dy,
      lessThan(t.getTopLeft(_key('tree-$first')).dy),
    );
    expect(
      t.getTopLeft(_key('folder-$parent')).dy,
      lessThan(t.getTopLeft(_key('folder-$other')).dy),
    );
    await t.go('tree-$parent');
    expect(
      t.getTopLeft(_key('folder-$second')).dy,
      lessThan(t.getTopLeft(_key('folder-$first')).dy),
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('Automatic sorting locks only its own list and sidebar rows', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final parent = store.createNoteFolder('Робота');
    store.createNoteFolder('Дім');
    final children = [
      for (final name in ['А', 'Б'])
        store.createNoteFolder(name, parentId: parent),
    ];
    final notes = [
      for (final title in ['Огляд', 'Підсумки'])
        store
            .saveNote(
              title: title,
              body: '',
              links: const NoteLinks(),
              initialFolderId: parent,
            )
            .id,
    ];
    await t.open(store, width: 1100);
    await t.go('tree-$parent');

    void checkHandles({required bool folders, required bool files}) {
      expect(_key('tree-drag-$parent'), findsOneWidget);
      for (final id in children) {
        final match = folders ? findsOneWidget : findsNothing;
        expect(_key('folder-drag-$id'), match);
        expect(_key('tree-drag-$id'), match);
        expect(_key('tree-target-$id'), match);
      }
      for (final id in notes) {
        expect(_key('note-drag-$id'), files ? findsOneWidget : findsNothing);
      }
    }

    expect(find.text('Власний порядок'), findsNWidgets(2));
    checkHandles(folders: true, files: true);
    await t.enterText(_key('note-search'), 'д');
    await t.pumpAndSettle();
    expect(_key('tree-drag-$parent'), findsNothing);
    expect(_key('tree-target-${children.first}'), findsNothing);
    expect(_key('note-drag-${notes.first}'), findsNothing);
    await t.enterText(_key('note-search'), '');
    await t.pumpAndSettle();
    checkHandles(folders: true, files: true);
    for (final mode in NoteSort.values.where((m) => m != NoteSort.manual)) {
      await t.go('folders-sort');
      await t.go('sort-${mode.name}');
      checkHandles(folders: false, files: true);
      await t.go('notes-sort');
      await t.go('sort-${mode.name}');
      checkHandles(folders: false, files: false);
      expect(find.byType(ReorderableDragStartListener), findsNothing);
      await t.go('folders-sort');
      await t.go('sort-manual');
      checkHandles(folders: true, files: false);
      await t.go('notes-sort');
      await t.go('sort-manual');
      checkHandles(folders: true, files: true);
    }
    expect(store.noteSortPreferences()['folders:-'], isNull);
    expect(store.hasOrderedNotes(parent), isFalse);
  });

  testWidgets('Single rows stay fixed and unfiled notes have their own order', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final folder = store.createNoteFolder('Подорожі');
    int create(String title, {String? folderId}) => store
        .saveNote(
          title: title,
          body: '',
          links: NoteLinks(days: [_today]),
          initialFolderId: folderId,
        )
        .id;
    final filed = create('Поїздка', folderId: folder);
    final first = create('План');
    final second = create('Список');
    await t.open(store, width: 1080);
    expect(_key('folder-drag-$folder'), findsNothing);
    expect(_key('tree-drag-$folder'), findsNothing);
    await t.go('tree-$folder');
    expect(_key('note-row-$filed'), findsOneWidget);
    expect(_key('note-drag-$filed'), findsNothing);
    await t.go('tree-none');
    expect(find.text('Власний порядок'), findsOneWidget);
    expect(_key('note-drag-$first'), findsOneWidget);
    expect(_key('note-drag-$second'), findsOneWidget);
    await t.go('notes-sort');
    await t.go('sort-name');
    expect(_key('note-drag-$first'), findsNothing);
    expect(store.noteSortPreferences()['notes:-']?.sort, NoteSort.name);
    expect(store.noteSortPreferences()['notes:$folder'], isNull);
    for (final tab in ['all', 'day']) {
      await t.go('notes-tab-$tab');
      expect(_key('note-row-$first'), findsOneWidget);
      expect(_key('note-drag-$first'), findsNothing);
      await t.go('notes-sort');
      expect(_key('sort-manual'), findsNothing);
      await t.go('sort-newest');
    }
  });

  testWidgets(
    'Nested filing, search, move and removal preserve calendar links',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final note = store.saveNote(
        title: 'Аркуш',
        body: 'перший запис',
        links: NoteLinks(days: [_today], areas: ['sport']),
      );
      await t.open(store);
      await t.go('notes-tab-folders');
      await t.go('folder-create');
      await t.nameFolder('Проєкти');
      final parent = store.noteFolders().single.id;
      await t.go('folder-create');
      await t.nameFolder('Перший');
      final id = store
          .noteFolders()
          .singleWhere((e) => e.parentId == parent)
          .id;
      await t.go('folder-menu-$id');
      await t.go('folder-rename-action');
      await t.nameFolder('Книга');
      expect(store.noteFolders().singleWhere((e) => e.id == id).name, 'Книга');
      await t.go('notes-tab-all');
      await t.go('note-menu-${note.id}');
      await t.go('note-move');
      await t.go('folder-destination-$id');
      expect(store.noteFolderIds()[note.id], id);
      await t.go('notes-tab-folders');
      expect(
        find.descendant(of: _key('folder-$parent'), matching: find.text('1')),
        findsOneWidget,
      );
      await t.enterText(_key('note-search'), 'КНИГ');
      await t.pumpAndSettle();
      await t.go('folder-$id');
      await t.enterText(_key('note-search'), 'перший');
      await t.pumpAndSettle();
      expect(_key('note-row-${note.id}'), findsOneWidget);
      await t.go('folder-menu-$id');
      await t.go('folder-move-action');
      expect(_key('folder-destination-$id'), findsNothing);
      await t.go('folder-destination-none');
      expect(
        store.noteFolders().singleWhere((e) => e.id == id).parentId,
        isNull,
      );
      await t.go('folder-menu-$id');
      await t.go('folder-delete-action');
      await t.go('folder-confirm-delete');
      expect(find.text('Без папки'), findsOneWidget);
      expect(store.noteFolderIds(), isEmpty);
      expect(store.notes().single.links, note.links);
      expect(store.notes().single.body, note.body);
      await t.go('notes-tab-day');
      expect(_key('note-row-${note.id}'), findsOneWidget);
    },
  );

  testWidgets('A calendar link adds a day, never moves or duplicates a note', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final folder = store.createNoteFolder('Зустрічі');
    final past = DateTime(2020, 2, 29);
    final first = store.saveNote(
      title: 'Виступ',
      body: '',
      links: NoteLinks(days: [past]),
      initialFolderId: folder,
    );
    await t.open(store);
    await t.go('notes-tab-day');
    await t.go('notes-attach-here');
    await t.go('note-open-${first.id}');
    expect(store.notes().single.links.days, containsAll([_today, past]));
    expect(store.noteFolderIds()[first.id], folder);
    await t.go('notes-area-filter');
    await t.go('notes-filter-work');
    expect(find.text('Виступ'), findsNothing);
    await t.go('note-create');
    await t.go('note-folder');
    await t.go('folder-destination-$folder');
    await t.enterText(_key('note-body'), 'Підсумок');
    await t.go('note-back');
    final created = store.notes().singleWhere((n) => n.id != first.id);
    expect(created.links.days, [_today]);
    expect(created.links.areas, ['work']);
    expect(store.noteFolderIds()[created.id], folder);
    await t.go('notes-tab-folders');
    expect(_key('notes-by-date'), findsNothing);
    await t.go('notes-tab-day');
    await t.go('notes-by-date');
    expect(_key('notes-archive-year-2020'), findsOneWidget);
    expect(_key('notes-pick-date'), findsNothing);
    await t.go('folder-back');
    expect(_key('notes-pick-date'), findsOneWidget);
    expect(_key('notes-archive-year-2020'), findsNothing);
    await t.go('notes-by-date');
    await t.go('notes-archive-year-2020');
    if (_key('notes-archive-day-2020-02-29').evaluate().isEmpty) {
      await t.go('notes-archive-month-2020-2');
    }
    await t.go('notes-archive-day-2020-02-29');
    expect(_key('note-row-${first.id}'), findsOneWidget);
    expect(_key('note-row-${created.id}'), findsNothing);
    await t.go('note-menu-${first.id}');
    await t.go('note-unlink');
    await t.go('day-notes-unlink-confirm');
    expect(store.noteById(first.id)!.links.days, [_today]);
    expect(store.noteFolderIds()[first.id], folder);
  });

  testWidgets(
    'Manual order survives alphabetical sorting and reopening a folder',
    (t) async {
      final root = Directory.systemTemp.createTempSync('notes-sort-');
      addTearDown(() => root.deleteSync(recursive: true));
      final store = JournalStore.open(root);
      final folder = store.createNoteFolder('Ідеї');
      final names = ['Інше', 'Ґанок', 'Єнот', 'Екран'];
      final notes = [
        for (final name in names)
          store.saveNote(
            title: name,
            body: '',
            links: const NoteLinks(),
            initialFolderId: folder,
          ),
      ];
      await t.open(store, width: 1080);
      await t.go('tree-$folder');
      await t.go('notes-sort');
      await t.go('sort-name');
      final order = notes.map((n) => n.title).toList()
        ..sort(
          (a, b) => t
              .getTopLeft(find.text(a))
              .dy
              .compareTo(t.getTopLeft(find.text(b)).dy),
        );
      expect(order, ['Ґанок', 'Екран', 'Єнот', 'Інше']);
      await t.go('notes-sort');
      await t.go('sort-manual');
      final before = store.orderedFolderNotes(folder);
      expect(before, [notes[1].id, notes[3].id, notes[2].id, notes[0].id]);
      await t.moveAbove('note-drag-${notes[2].id}', 'note-drag-${notes[1].id}');
      final ids = store.orderedFolderNotes(folder);
      expect(ids, [notes[2].id, notes[1].id, notes[3].id, notes[0].id]);
      await t.go('notes-sort');
      await t.go('sort-oldest');
      await t.go('notes-sort');
      await t.go('sort-manual');
      await t.pumpWidget(const SizedBox());
      store.close();
      final reopened = JournalStore.open(root);
      addTearDown(reopened.close);
      expect(reopened.orderedFolderNotes(folder), ids);
      await t.open(reopened);
      await t.go('notes-tab-folders');
      await t.go('folder-$folder');
      expect(
        t.getTopLeft(_key('note-row-${ids.first}')).dy,
        lessThan(t.getTopLeft(_key('note-row-${ids[1]}')).dy),
      );
      await t.go('note-create');
      await t.enterText(_key('note-title'), 'Прямо тут');
      await t.go('note-back');
      expect(reopened.noteFolderIds()[reopened.notes().first.id], folder);
    },
  );

  testWidgets(
    'Large text, deep folders and window resize preserve the chosen folder',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final root = store.createNoteFolder('Робота');
      store.createNoteFolder('Нотатки команди з довгою назвою', parentId: root);
      final folder = store.createNoteFolder(
        'Надзвичайно довга назва папки для наступних зустрічей',
        parentId: root,
      );
      store.saveNote(
        title: 'Назва',
        body: 'перший рядок',
        links: NoteLinks(days: [_today]),
        initialFolderId: folder,
      );
      final extra = store.saveNote(
        title: 'Ще одна нотатка з дуже довгою назвою',
        body: 'Підсумки зустрічі команди',
        links: NoteLinks(days: [_today], areas: ['work']),
        initialFolderId: folder,
      );
      await t.open(store, width: 1080);
      await t.go('tree-toggle-$root');
      await t.go('tree-$folder');
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      final list = find.byWidget(
        t.widget<CustomScrollView>(
          find
              .ancestor(
                of: _key('notes-tab-folders'),
                matching: find.byType(CustomScrollView),
              )
              .first,
        ),
      );
      await t.dragUntilVisible(find.text('Назва'), list, const Offset(0, -170));
      await t.pumpAndSettle();
      expect(find.text('Назва'), findsOneWidget);
      await t.dragUntilVisible(
        _key('note-drag-${extra.id}'),
        list,
        const Offset(0, -170),
      );
      await t.pumpAndSettle();
      expect(_key('note-drag-${extra.id}').hitTestable(), findsOneWidget);
      expect(_key('note-menu-${extra.id}'), findsOneWidget);
      await t.dragUntilVisible(
        _key('notes-tab-folders'),
        list,
        const Offset(0, 190),
      );
      await t.pumpAndSettle();
      await t.go('notes-tab-folders');
      await t.go('folder-$root');
      expect(_key('folder-$folder'), findsOneWidget);
      expect(_key('folder-drag-$folder'), findsOneWidget);
      expect(_key('folder-menu-$folder'), findsOneWidget);
      expect(find.text('Папка порожня'), findsNothing);
      await t.go('notes-tab-day');
      expect(_key('notes-selected-date'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'Dragging folders leaves Unfiled last and restores manual order after a switch',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final a = store.createNoteFolder('Альбом');
      final b = store.createNoteFolder('Бібліотека');
      await t.open(store);
      await t.go('notes-tab-folders');
      await t.go('folders-sort');
      await t.go('sort-manual');
      await t.timedDrag(
        _key('folder-drag-$b'),
        const Offset(0, -82),
        const Duration(milliseconds: 500),
      );
      await t.pumpAndSettle();
      expect(store.noteSortPreferences()['folders:-']!.sort, NoteSort.manual);
      expect(store.noteFolders().singleWhere((f) => f.id == b).position, 0);
      expect(store.noteFolders().singleWhere((f) => f.id == a).position, 1);
      await t.go('folders-sort');
      await t.go('sort-name');
      expect(
        t.getTopLeft(_key('folder-$b')).dy,
        greaterThan(t.getTopLeft(_key('folder-$a')).dy),
      );
      await t.go('folders-sort');
      await t.go('sort-manual');
      expect(
        t.getTopLeft(_key('folder-$b')).dy,
        lessThan(t.getTopLeft(_key('folder-$a')).dy),
      );
      expect(
        t.getTopLeft(_key('folder-none')).dy,
        greaterThan(t.getTopLeft(_key('folder-$a')).dy),
      );
    },
  );
}
