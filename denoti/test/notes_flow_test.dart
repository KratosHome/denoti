import 'dart:io';
import 'dart:ui' show AppExitResponse;

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

Finder k(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> tapNote(String name) async {
    final target = k(name);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    await tap(target);
    await pumpAndSettle();
  }

  Future<JournalStore> openNotes({
    Directory? directory,
    String locale = 'uk',
    Size size = const Size(390, 844),
  }) async {
    final store = directory == null
        ? JournalStore.memory()
        : JournalStore.open(directory);
    addTearDown(store.close);
    store
      ..markStarted()
      ..setLanguage(locale);
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await tapNote('tab-2');
    return store;
  }
}

void main() {
  testWidgets('Read mode follows remote changes and reopens the latest text', (
    t,
  ) async {
    final store = await t.openNotes();
    await t.tapNote('notes-tab-all');
    await t.tapNote('note-create');
    await t.enterText(k('note-body'), 'Чернетка');
    await t.pump();
    await t.tapNote('note-mode-read');
    expect(k('note-edit'), findsOneWidget);
    expect(syncEditors(store).value, 0);
    final id = store.notes().single.id;
    final folder = store.createNoteFolder('Робочі');
    const links = NoteLinks(areas: ['sport']);
    store.saveNote(
      id: id,
      title: 'Новий заголовок',
      body: 'З телефона',
      links: links,
    );
    store.moveNoteToFolder(id, folder);
    syncUpdates(store).value++;
    await t.pumpAndSettle();
    expect(find.text('Новий заголовок'), findsOneWidget);
    expect(find.text('З телефона'), findsOneWidget);
    expect(find.text('Робочі'), findsOneWidget);
    expect(k('note-area-sport'), findsOneWidget);

    // The next edit can arrive before the shell broadcasts its batch.
    store.saveNote(
      id: id,
      title: 'Новіший',
      body: 'Останній текст',
      links: links,
    );
    await t.tapNote('note-mode-markdown');
    expect(syncEditors(store).value, 1);
    expect(t.widget<TextField>(k('note-title')).controller!.text, 'Новіший');
    expect(
      t.widget<TextField>(k('note-body')).controller!.text,
      'Останній текст',
    );
    expect(t.widget<IconButton>(k('note-undo')).onPressed, isNull);
    await t.enterText(k('note-body'), 'Моя правка');
    syncUpdates(store).value++;
    await t.pump();
    expect(t.widget<TextField>(k('note-body')).controller!.text, 'Моя правка');
    await t.tapNote('note-done');
    expect(syncEditors(store).value, 0);
    expect(store.noteById(id)!.links, links);
    await t.tapNote('note-back');
    await t.tapNote('note-open-$id');
    expect(find.text('Моя правка'), findsOneWidget);
    expect(syncEditors(store).value, 0);
    store.deleteNote(id);
    syncUpdates(store).value++;
    await t.pumpAndSettle();
    expect(k('note-create'), findsOneWidget);
    expect(k('note-open-$id'), findsNothing);
    expect(syncEditors(store).value, 0);
  });

  testWidgets('Leaving a note releases only its own editing pause', (t) async {
    final store = await t.openNotes();
    await withSyncEditor(store, () async {
      await t.tapNote('note-create');
      expect(syncEditors(store).value, 2);
      await t.enterText(k('note-body'), 'Текст');
      await t.tapNote('note-done');
      expect(syncEditors(store).value, 1);
      await t.tapNote('note-edit');
      await t.tapNote('note-mode-markdown');
      await t.tapNote('note-mode-text');
      expect(syncEditors(store).value, 2);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(syncEditors(store).value, 1);
    });
    expect(syncEditors(store).value, 0);
  });

  testWidgets('Remote deletion leaves the linked list on top', (t) async {
    final store = await t.openNotes();
    final note = store.saveNote(
      title: 'Спорт',
      body: 'Заняття',
      links: const NoteLinks(areas: ['sport']),
    );
    await t.tapNote('notes-tab-all');
    await t.tapNote('note-open-${note.id}');
    await t.tapNote('note-area-sport');
    expect(k('area-notes-back'), findsOneWidget);
    store.deleteNote(note.id);
    syncUpdates(store).value++;
    await t.pumpAndSettle();
    expect(k('area-notes-back'), findsOneWidget);
    await t.tapNote('area-notes-back');
    expect(k('note-edit'), findsNothing);
    expect(k('note-open-${note.id}'), findsNothing);
    expect(k('note-create'), findsOneWidget);
  });

  testWidgets('An open link picker cannot replace newer links', (t) async {
    final store = await t.openNotes();
    await t.tapNote('note-create');
    await t.enterText(k('note-body'), 'Початок');
    await t.tapNote('note-done');
    final note = store.notes().single;
    await t.tapNote('note-link');
    await t.tapNote('note-link-area');
    await t.tapNote('note-link-area-sport');
    const links = NoteLinks(areas: ['work']);
    store.saveNote(id: note.id, title: 'Зміна', body: 'Оновлено', links: links);
    syncUpdates(store).value++;
    await t.pumpAndSettle();
    await t.tapNote('note-link-save');
    expect(store.notes().single.links, links);
    expect(store.notes().single.body, 'Оновлено');
    expect(k('note-area-work'), findsOneWidget);
    expect(syncEditors(store).value, 0);
  });

  testWidgets('Ignore blank or erased new drafts, preserve an existing note', (
    t,
  ) async {
    final db = await t.openNotes();
    await t.tapNote('notes-tab-all');
    await t.tapNote('note-create');
    await t.enterText(k('note-body'), ' \n ');
    await t.tapNote('note-back');
    expect(db.notes(), isEmpty);
    await t.tapNote('note-create');
    await t.enterText(k('note-body'), 'Спроба');
    await t.pump(const Duration(milliseconds: 420));
    expect(db.notes(), hasLength(1));
    await t.enterText(k('note-body'), '');
    await t.tapNote('note-done');
    expect(db.notes(), isEmpty);
    await t.tapNote('note-create');
    await t.enterText(k('note-body'), 'Збережений текст');
    await t.tapNote('note-done');
    await t.tapNote('note-edit');
    await t.enterText(k('note-body'), '');
    await t.tapNote('note-back');
    expect(db.notes().single.body, 'Збережений текст');
    await t.tapNote('note-discard');
    expect(find.text('Збережений текст'), findsOneWidget);
  });

  testWidgets(
    'Save on back, edit and link the same note, search and confirm removal',
    (t) async {
      final db = await t.openNotes();
      await t.tapNote('note-create');
      await t.enterText(k('note-body'), '\n  Похід у гори\nМаршрут до озера');
      await t.tapNote('note-back');
      final id = db.notes().single.id;
      expect(
        find.descendant(of: k('folder-none'), matching: find.text('1')),
        findsOneWidget,
      );
      await t.tapNote('folder-none');
      expect(k('note-open-$id'), findsOneWidget);
      await t.tapNote('notes-tab-all');
      expect(find.text('Похід у гори'), findsOneWidget);
      await t.tapNote('note-open-$id');
      await t.tapNote('note-edit');
      await t.enterText(k('note-title'), 'Карпати');
      await t.tapNote('note-link');
      await t.tapNote('note-link-area');
      await t.tapNote('note-link-area-sport');
      await t.tapNote('note-link-save');
      expect(db.noteById(id)!.links.areas, ['sport']);
      await t.tapNote('note-done');
      await t.tapNote('note-back');
      await t.tapNote('note-menu-$id');
      await t.tapNote('note-pin');
      expect(db.notes().single.pinned, isTrue);
      await t.enterText(k('note-search'), 'ОЗЕРА');
      await t.pumpAndSettle();
      expect(k('note-open-$id'), findsOneWidget);
      await t.enterText(k('note-search'), 'море');
      await t.pumpAndSettle();
      expect(k('note-open-$id'), findsNothing);
      await t.enterText(k('note-search'), '');
      await t.pumpAndSettle();
      await t.tapNote('note-menu-$id');
      await t.tapNote('note-pin');
      expect(db.notes().single.pinned, isFalse);
      await t.tapNote('note-menu-$id');
      await t.tapNote('note-delete');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(db.notes().single.title, 'Карпати');
      await t.tapNote('note-menu-$id');
      await t.tapNote('note-delete');
      await t.tapNote('note-delete-confirm');
      expect(db.notes(), isEmpty);
      expect(k('note-create'), findsOneWidget);
    },
  );

  testWidgets(
    'Autosave error keeps text and supports retry without duplicate notes',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('denoti_editor_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final db = await t.openNotes(directory: dir);
      final sql = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(sql.close);
      sql.execute(
        "CREATE TRIGGER reject_note BEFORE INSERT ON notes BEGIN SELECT RAISE(ABORT, 'test write failed'); END",
      );
      await t.tapNote('note-create');
      await t.enterText(k('note-body'), 'Моя думка');
      await t.pump(const Duration(milliseconds: 500));
      await t.pumpAndSettle();
      expect(db.notes(), isEmpty);
      expect(await t.binding.handleRequestAppExit(), AppExitResponse.cancel);
      await t.tapNote('note-done');
      expect(syncEditors(db).value, 1);
      syncUpdates(db).value++;
      await t.tapNote('note-back');
      expect(t.widget<TextField>(k('note-body')).controller!.text, 'Моя думка');
      sql.execute('DROP TRIGGER reject_note');
      await t.tapNote('note-retry');
      expect(db.notes().single.body, 'Моя думка');
      expect(syncEditors(db).value, 1);
      await t.enterText(k('note-body'), 'Останні зміни');
      expect(await t.binding.handleRequestAppExit(), AppExitResponse.exit);
      expect(db.notes().single.body, 'Останні зміни');
      await t.tapNote('note-back');
      expect(db.notes(), hasLength(1));
      expect(syncEditors(db).value, 0);
    },
  );

  testWidgets(
    'Compact editor flushes pending text on background and system back',
    (t) async {
      final db = await t.openNotes(locale: 'de', size: const Size(320, 610));
      await t.tapNote('notes-tab-all');
      await t.tapNote('note-create');
      t.view.viewInsets = const FakeViewPadding(bottom: 258);
      await t.pumpAndSettle();
      await t.enterText(k('note-body'), 'Gedanken');
      await t.pump();
      expect(db.notes(), isEmpty);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      expect(db.notes().single.body, 'Gedanken');
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      await t.enterText(k('note-body'), 'Neue Gedanken');
      await t.pump();
      t.view.resetViewInsets();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(db.notes().single.body, 'Neue Gedanken');
      expect(k('note-search'), findsOneWidget);
    },
  );
}
