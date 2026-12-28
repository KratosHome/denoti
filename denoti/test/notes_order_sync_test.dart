import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/notes_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> go(String key) async {
    await tap(_key(key));
    await pumpAndSettle();
  }

  Future<void> openFolders(JournalStore store, {double width = 390}) async {
    await pumpWidget(const SizedBox());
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

  void expectOrder(String prefix, List<Object> ids) {
    final rows = [for (final id in ids) getCenter(_key('$prefix-$id')).dy];
    for (var i = 1; i < rows.length; i++) {
      expect(rows[i - 1], lessThan(rows[i]), reason: '$prefix $ids');
    }
  }

  Future<void> swapRows(String prefix, Object first, Object second) async {
    final handle = _key('$prefix-drag-$first');
    final distance =
        getCenter(_key('$prefix-drag-$second')).dy - getCenter(handle).dy;
    await timedDrag(
      handle,
      Offset(0, distance + 20),
      const Duration(milliseconds: 600),
    );
    await pumpAndSettle();
  }
}

void main() {
  late JournalTestClient mac, phone;
  late String a, b, c;
  late int x, y, z;
  int note(String name) => mac.store
      .saveNote(
        title: name,
        body: '',
        links: const NoteLinks(),
        initialFolderId: a,
      )
      .id;
  Map<String, int> remoteIds() => {
    for (final n in phone.store.notes()) n.title: n.id,
  };

  setUp(() async {
    final left = SyncChange.uuid(), right = SyncChange.uuid();
    mac = JournalTestClient(left, right)
      ..noteFolders = true
      ..noteSort = true;
    phone = JournalTestClient(right, left)
      ..noteFolders = true
      ..noteSort = true;
    a = mac.store.createNoteFolder('Alpha');
    b = mac.store.createNoteFolder('Beta');
    c = mac.store.createNoteFolder('Gamma');
    x = note('X');
    y = note('Y');
    z = note('Z');
    mac.store.orderNoteFolders(null, [c, a, b]);
    mac.store.orderFolderNotes(a, [y, z, x]);
    await mac.sync.enable();
    await phone.sync.enable();
  });

  testWidgets(
    'Manual lists match before the first drag despite reversed delivery',
    (t) async {
      for (final title in ['Alpha', 'Beta', 'Gamma']) {
        mac.store.saveNote(
          title: title,
          body: '',
          links: const NoteLinks(),
          initialFolderId: c,
        );
      }
      await mac.sync.prepare();
      mac.packets.sort(
        (a, b) => (b.$2.values()['title'] ?? '').compareTo(
          a.$2.values()['title'] ?? '',
        ),
      );
      await mac.send(phone);
      for (final client in [mac, phone]) {
        final ids = {for (final n in client.store.notes()) n.title: n.id};
        await t.openFolders(client.store, width: client == mac ? 1080 : 390);
        await t.go('folder-$c');
        t.expectOrder('note-row', [ids['Alpha']!, ids['Beta']!, ids['Gamma']!]);
        expect(client.store.hasOrderedNotes(c), isFalse);
      }
    },
  );

  testWidgets(
    'The phone shows received ranks and dragging updates the desktop list and tree',
    (t) async {
      await mac.send(phone);
      final ids = remoteIds();
      await t.openFolders(phone.store);
      t.expectOrder('folder', [c, a, b]);
      await t.swapRows('folder', c, a);
      t.expectOrder('folder', [a, c, b]);
      await t.go('folder-$a');
      t.expectOrder('note-row', [ids['Y']!, ids['Z']!, ids['X']!]);
      await t.swapRows('note', ids['Y']!, ids['Z']!);
      t.expectOrder('note-row', [ids['Z']!, ids['Y']!, ids['X']!]);
      await phone.send(mac);
      await t.openFolders(mac.store, width: 1080);
      t.expectOrder('tree', [a, c, b]);
      t.expectOrder('folder', [a, c, b]);
      await t.go('tree-$a');
      t.expectOrder('note-row', [z, y, x]);
    },
  );

  testWidgets('Sort modes sync both ways without replacing manual ranks', (
    t,
  ) async {
    await mac.send(phone);
    final ids = remoteIds();
    await t.openFolders(phone.store);
    await t.go('folders-sort');
    await t.go('sort-name');
    t.expectOrder('folder', [a, b, c]);
    expect(_key('folder-drag-$a'), findsNothing);
    await t.go('folder-$a');
    expect(_key('note-drag-${ids['Y']}'), findsOneWidget);
    await t.go('notes-sort');
    await t.go('sort-reverseName');
    await phone.sync.prepare();
    expect(phone.records.map((record) => record.kind), [
      'noteSort',
      'noteSort',
    ]);
    await phone.send(mac);

    await t.openFolders(mac.store, width: 1080);
    t.expectOrder('folder', [a, b, c]);
    t.expectOrder('tree', [a, b, c]);
    expect(_key('folder-drag-$a'), findsNothing);
    expect(_key('tree-drag-$a'), findsNothing);
    await t.go('tree-$a');
    t.expectOrder('note-row', [z, y, x]);
    expect(_key('note-drag-$z'), findsNothing);
    expect(mac.store.orderedFolderNotes(a), [y, z, x]);
    await t.go('notes-sort');
    await t.go('sort-manual');
    t.expectOrder('note-row', [y, z, x]);
    expect(_key('tree-drag-$a'), findsNothing);
    await t.go('notes-tab-folders');
    await t.go('folders-sort');
    await t.go('sort-manual');
    t.expectOrder('tree', [c, a, b]);
    t.expectOrder('folder', [c, a, b]);
    expect(_key('tree-drag-$c'), findsOneWidget);

    await mac.send(phone);
    await t.openFolders(phone.store);
    t.expectOrder('folder', [c, a, b]);
    expect(_key('folder-drag-$c'), findsOneWidget);
    await t.go('folder-$a');
    t.expectOrder('note-row', [ids['Y']!, ids['Z']!, ids['X']!]);
    expect(_key('note-drag-${ids['Y']}'), findsOneWidget);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  testWidgets('A received mode updates the open folder without navigation', (
    t,
  ) async {
    var revision = 0;
    Future<void> deliver() async {
      await mac.send(phone);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: NotesPage(
              store: phone.store,
              active: true,
              revision: ++revision,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await deliver();
    final ids = remoteIds();
    await t.go('folder-$a');
    final handle = _key('note-drag-${ids['Y']}');
    final manual = [ids['Y']!, ids['Z']!, ids['X']!];
    t.expectOrder('note-row', manual);
    expect(handle, findsOneWidget);

    mac.store.setNoteSort('notes:$a', NoteSort.name);
    await deliver();
    expect(handle, findsNothing);
    t.expectOrder('note-row', [ids['X']!, ids['Y']!, ids['Z']!]);

    mac.store.setNoteSort('notes:$a', NoteSort.manual);
    await deliver();
    expect(handle, findsOneWidget);
    t.expectOrder('note-row', manual);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  testWidgets('A received subfolder mode leaves sibling notes draggable', (
    t,
  ) async {
    final first = mac.store.createNoteFolder('A', parentId: a);
    final last = mac.store.createNoteFolder('Z', parentId: a);
    await t.openFolders(mac.store, width: 1080);
    await t.go('tree-$a');
    await t.go('folders-sort');
    await t.go('sort-reverseName');
    await mac.send(phone);

    final ids = remoteIds();
    await t.openFolders(phone.store);
    expect(_key('folder-drag-$a'), findsOneWidget);
    await t.go('folder-$a');
    t.expectOrder('folder', [last, first]);
    expect(_key('folder-drag-$last'), findsNothing);
    expect(_key('note-drag-${ids['Y']}'), findsOneWidget);
    await t.go('folders-sort');
    await t.go('sort-manual');
    await t.swapRows('folder', first, last);
    await phone.send(mac);

    await t.openFolders(mac.store, width: 1080);
    await t.go('tree-$a');
    t.expectOrder('tree', [last, first]);
    expect(_key('tree-drag-$last'), findsOneWidget);
    expect(_key('folder-drag-$last'), findsOneWidget);
    t.expectOrder('note-row', [y, z, x]);
  });
}
