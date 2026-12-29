import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'A v16 journal gains folders on first edit without rewriting its notes',
    () {
      final root = Directory.systemTemp.createTempSync('denoti-folders-');
      addTearDown(() => root.deleteSync(recursive: true));
      var store = JournalStore.open(root);
      addTearDown(() => store.close());
      final day = DateTime(2026, 12, 25);
      final plan = store.addPlan(
        PlanDraft(title: 'Walk', start: day, minutes: 600),
      );
      final links = NoteLinks(
        days: [day],
        areas: ['sport'],
        tasks: [(planId: plan, day: null)],
      );
      final original = store.saveNote(
        title: 'Walk',
        body: '**Morning**',
        links: links,
      );
      store.setNotePinned(original.id, true);
      store.close();
      final db = sqlite3.open('${root.path}/denoti.sqlite');
      expect(db.userVersion, 16);
      expect(
        db.select("SELECT 1 FROM sqlite_schema WHERE name='note_folders'"),
        isEmpty,
      );
      db.close();
      store = JournalStore.open(root);
      expect(store.noteFolders(), isEmpty);
      expect(store.noteFolderIds(), isEmpty);
      expect(store.noteFolderLabel(original.id), isNull);
      expect(store.orderedFolderNotes(null), [original.id]);
      final parent = store.createNoteFolder('  Plans ');
      final middle = store.createNoteFolder('Work', parentId: parent, color: 2);
      final child = store.createNoteFolder('Morning', parentId: middle);
      final inside = store.saveNote(
        title: 'Another',
        body: '',
        links: const NoteLinks(),
        initialFolderId: child,
      );
      store.moveNoteToFolder(original.id, middle);
      store.setNoteSort(
        'folders',
        NoteSort.manual,
        folderOrder: [middle, parent],
      );
      store.setNoteSort('folders', NoteSort.name);
      store.setNoteSort('all', NoteSort.oldest);
      store.close();
      store = JournalStore.open(root);
      expect(
        store.noteFolders().firstWhere((f) => f.id == parent).name,
        'Plans',
      );
      final saved = store.noteSortPreferences();
      expect(saved['all']!.sort, NoteSort.oldest);
      expect(saved['folders']!.sort, NoteSort.name);
      expect(saved['folders']!.order, [middle, parent]);
      expect(store.noteFolderIds(), {original.id: middle, inside.id: child});
      expect(store.noteFolderLabel(original.id)?.color, 2);
      store.renameNoteFolder(middle, 'Важливе');
      expect(store.noteFolderLabel(original.id)?.name, 'Важливе');
      expect(
        store.noteFolders().firstWhere((f) => f.id == middle).name,
        'Важливе',
      );
      store.deleteNoteFolder(middle);
      expect(
        store.noteFolders().firstWhere((f) => f.id == child).parentId,
        parent,
      );
      expect(store.noteFolderIds(), {inside.id: child});
      expect(store.noteFolderLabel(original.id), isNull);
      expect(store.orderedFolderNotes(null), [original.id]);
      final after = store.notes(day: day, areaId: 'sport').single;
      expect(after.id, original.id);
      expect(after.links, original.links);
      expect(after.pinned, isTrue);
      expect(after.body, original.body);
      expect(after.updatedAt, original.updatedAt);
      store.deleteNote(inside.id);
      expect(store.noteFolderIds(), isEmpty);
    },
  );

  test(
    'Invalid or stale actions cannot partially change a folder or a note',
    () {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final top = store.createNoteFolder('Top');
      final nested = store.createNoteFolder('Nested', parentId: top);
      for (final name in ['   ', '\t', 'a\nb', 'a\x00b', '🙂' * 121]) {
        expect(() => store.createNoteFolder(name), throwsArgumentError);
        expect(() => store.renameNoteFolder(top, name), throwsArgumentError);
      }
      expect(() => store.moveNoteFolder(top, top), throwsArgumentError);
      expect(() => store.moveNoteFolder(top, nested), throwsArgumentError);
      expect(() => store.moveNoteFolder(nested, 'missing'), throwsStateError);
      expect(
        () => store.createNoteFolder('Ghost', parentId: 'missing'),
        throwsStateError,
      );
      expect(() => store.moveNoteToFolder(999, nested), throwsStateError);
      expect(store.noteFolders(), hasLength(2));
      store.moveNoteFolder(nested, null);
      store.moveNoteFolder(top, nested);
      expect(
        store.noteFolders().firstWhere((f) => f.id == top).parentId,
        nested,
      );
      store.deleteNoteFolder(top);
      expect(
        () => store.saveNote(
          title: 'Draft',
          body: '',
          links: const NoteLinks(),
          initialFolderId: top,
        ),
        throwsStateError,
      );
      expect(store.notes(), isEmpty);
    },
  );

  test(
    'A +88 journal acquires sibling ranks without rewriting folders or notes',
    () {
      final root = Directory.systemTemp.createTempSync('denoti-folder-order-');
      addTearDown(() => root.deleteSync(recursive: true));
      var store = JournalStore.open(root);
      addTearDown(() => store.close());
      final top = store.createNoteFolder('Top');
      final other = store.createNoteFolder('Other');
      final a = store.createNoteFolder('A', parentId: top);
      final b = store.createNoteFolder('B', parentId: top);
      final note = store.saveNote(
        title: 'Filed',
        body: '',
        links: const NoteLinks(),
        initialFolderId: b,
      );
      store.close();
      final db = sqlite3.open('${root.path}/denoti.sqlite');
      db.execute('DROP TABLE IF EXISTS note_folder_order');
      db.close();
      store = JournalStore.open(root);
      Map<String, int?> ranks() => {
        for (final folder in store.noteFolders()) folder.id: folder.position,
      };
      expect(ranks().values, everyElement(isNull));
      store.setNoteSort('folders:-', NoteSort.name);
      expect(() => store.orderNoteFolders(null, [top, b]), throwsArgumentError);
      expect(store.noteSortPreferences()['folders:-']?.sort, NoteSort.name);
      store.orderNoteFolders(null, [top, other]);
      store.orderNoteFolders(top, [b, a]);
      expect(store.noteSortPreferences()['folders:-']?.sort, NoteSort.manual);
      expect(
        store.noteSortPreferences()['folders:$top']?.sort,
        NoteSort.manual,
      );
      expect(() => store.orderNoteFolders(top, [a, a]), throwsArgumentError);
      expect(
        () => store.orderNoteFolders(top, [a, other]),
        throwsArgumentError,
      );
      expect(() => store.orderNoteFolders('missing', []), throwsStateError);
      store.renameNoteFolder(b, 'Renamed');
      store.moveNoteFolder(b, top);
      store.close();
      store = JournalStore.open(root);
      expect(ranks(), {top: 0, other: 1, b: 0, a: 1});
      store.moveNoteFolder(a, other);
      expect(ranks()[a], isNull);
      store.deleteNoteFolder(top);
      expect(ranks(), {other: 1, b: null, a: null});
      expect(store.noteFolderIds(), {note.id: b});
    },
  );

  test(
    'Manual order survives text edits and rejects wrong and duplicate row IDs',
    () {
      final store = JournalStore.memory();
      addTearDown(store.close);
      expect(store.hasOrderedNotes(null), isFalse);
      final folder = store.createNoteFolder('A');
      final ids = [
        for (var i = 0; i < 4; i++)
          store
              .saveNote(
                title: 'N$i',
                body: '',
                links: const NoteLinks(),
                initialFolderId: i == 3 ? null : folder,
              )
              .id,
      ];
      store.orderFolderNotes(folder, [ids[0], ids[2], ids[1]]);
      expect(
        store.noteSortPreferences()['notes:$folder']?.sort,
        NoteSort.manual,
      );
      expect(store.hasOrderedNotes(folder), isTrue);
      expect(store.hasOrderedNotes(null), isFalse);
      store.saveNote(
        id: ids[1],
        title: 'Edited',
        body: '',
        links: const NoteLinks(),
      );
      store.moveNoteToFolder(ids[1], folder);
      expect(
        () => store.orderFolderNotes(folder, [ids[2], ids[3]]),
        throwsArgumentError,
      );
      expect(
        () => store.orderFolderNotes(folder, [ids[2], ids[2]]),
        throwsArgumentError,
      );
      expect(store.orderedFolderNotes(folder), [ids[0], ids[2], ids[1]]);
      store.moveNoteToFolder(ids[2], null);
      store.orderFolderNotes(null, [ids[3]]);
      expect(store.hasOrderedNotes(null), isTrue);
      expect(store.orderedFolderNotes(null), [ids[3], ids[2]]);
      expect(store.orderedFolderNotes(folder), [ids[0], ids[1]]);
    },
  );
}
