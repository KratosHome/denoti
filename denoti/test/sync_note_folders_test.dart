import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

void main() {
  late JournalTestClient mac, phone;
  final day = DateTime(2026, 12, 25);
  JournalTestClient open(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)..noteFolders = true;
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = open(a, b);
    phone = open(b, a);
  });
  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  int add(String title, [String? folder]) => mac.store
      .saveNote(
        title: title,
        body: 'Text $title',
        links: NoteLinks(days: [day], areas: ['work', 'love']),
        initialFolderId: folder,
      )
      .id;
  List<String> titles(JournalTestClient client, String? folder) => [
    for (final key in client.store.orderedFolderNotes(folder))
      client.store.noteById(key)!.title,
  ];
  Map<String, int?> ranks(JournalTestClient client) => {
    for (final f in client.store.noteFolders()) f.id: f.position,
  };

  test('Sibling order travels both ways and merges with renames, without changing notes', () async {
    final top = mac.store.createNoteFolder('Work');
    final other = mac.store.createNoteFolder('Other');
    final a = mac.store.createNoteFolder('A', parentId: top);
    final b = mac.store.createNoteFolder('B', parentId: top);
    add('Plan', a);
    await enable();
    await mac.send(phone);
    mac.store.orderNoteFolders(null, [top, other]);
    mac.store.orderNoteFolders(top, [b, a]);
    phone.store.renameNoteFolder(b, 'Renamed');
    await phone.sync.prepare();
    await mac.sync.prepare();
    expect(mac.records.map((r) => r.kind), List.filled(4, 'noteFolder'));
    await mac.send(phone);
    await phone.send(mac);
    for (final client in [mac, phone]) {
      expect(ranks(client), {top: 0, other: 1, b: 0, a: 1});
      expect(
        client.store.noteFolders().singleWhere((f) => f.id == b).name,
        'Renamed',
      );
      expect(titles(client, a), ['Plan']);
      expect(client.sync.conflicts, isEmpty);
    }
    phone.store.orderNoteFolders(top, [a, b]);
    await phone.send(mac);
    expect(ranks(mac), {top: 0, other: 1, a: 0, b: 1});
    phone.store.moveNoteFolder(a, other);
    phone.store.deleteNoteFolder(top);
    await phone.send(mac);
    expect(ranks(mac), {other: 1, a: null, b: null});
    expect(ranks(mac), ranks(phone));
    expect(titles(mac, a), ['Plan']);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
  });

  test('A rank for the old parent cannot reorder the destination after an offline move', () async {
    final p = mac.store.createNoteFolder('P');
    final q = mac.store.createNoteFolder('Q');
    final a = mac.store.createNoteFolder('A', parentId: p);
    final b = mac.store.createNoteFolder('B', parentId: p);
    final c = mac.store.createNoteFolder('C', parentId: q);
    mac.store.orderNoteFolders(q, [c]);
    await enable();
    await mac.send(phone);
    phone.store.moveNoteFolder(a, q);
    mac.store.orderNoteFolders(p, [a, b]);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    await mac.send(phone);
    for (final client in [mac, phone]) {
      expect(client.sync.conflicts, isEmpty);
      expect(ranks(client), {a: null, b: 1, c: 0, p: null, q: null});
      expect(
        client.store.noteFolders().singleWhere((f) => f.id == a).parentId,
        q,
      );
      await client.sync.prepare();
      expect(client.records, isEmpty);
    }
  });

  for (final ranked in [false, true]) {
    test(
      'An offline note move discards the old folder rank even on replay (ranked: $ranked)',
      () async {
        final p = mac.store.createNoteFolder('P');
        final q = mac.store.createNoteFolder('Q');
        final z = add('Z', p), b = add('B', p);
        add('C', q);
        if (ranked) mac.store.orderFolderNotes(p, [b, z]);
        await enable();
        await mac.send(phone);
        final remote = phone.store.notes().singleWhere((n) => n.title == 'Z');
        phone.store.moveNoteToFolder(remote.id, q);
        mac.store.orderFolderNotes(p, [z, b]);
        await phone.sync.prepare();
        await mac.sync.prepare();
        final stale = mac.records.singleWhere(
          (r) => r.kind == 'noteFiling' && r.values()['position'] == '0',
        );
        await mac.send(phone);
        await phone.send(mac);
        await mac.send(phone);
        expect(
          await phone.sync.receive(mac.id, SyncChange.uuid(), stale.bytes()),
          isTrue,
        );
        for (final client in [mac, phone]) {
          expect(client.sync.conflicts, isEmpty);
          expect(titles(client, p), ['B']);
          expect(titles(client, q), ['C', 'Z']);
          expect(client.store.hasOrderedNotes(q), isFalse);
          await client.sync.prepare();
          expect(client.records, isEmpty);
        }
      },
    );
  }

  test('Parallel folder reorders keep conflicts explicit and break ties by shared ID', () async {
    final a = mac.store.createNoteFolder('A');
    final b = mac.store.createNoteFolder('B');
    final c = mac.store.createNoteFolder('C');
    mac.store.orderNoteFolders(null, [a, b, c]);
    await enable();
    await mac.send(phone);
    expect(phone.store.noteSortPreferences(), isEmpty);
    mac.store.orderNoteFolders(null, [b, a, c]);
    phone.store.orderNoteFolders(null, [a, c, b]);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    final conflict = mac.sync.conflicts.single;
    expect(conflict.field, 'position');
    expect(conflict.title, 'B');
    await mac.sync.resolve(
      conflict,
      conflict.variants.singleWhere((v) => v.value == '0').operationId,
    );
    await mac.send(phone);
    final tied = [a, c]..sort();
    for (final client in [mac, phone]) {
      expect(client.sync.conflicts, isEmpty);
      expect(ranks(client), {a: 1, b: 0, c: 1});
      expect(client.store.noteFolders().map((f) => f.id), [b, ...tied]);
    }
  });

  test('Reopening a +88 sync database preserves its local sort and does not replay folders', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-order-upgrade-');
    addTearDown(() => dir.deleteSync(recursive: true));
    mac.close();
    mac = open(mac.id, phone.id, dir);
    final a = mac.store.createNoteFolder('A');
    final b = mac.store.createNoteFolder('B');
    mac.store.setNoteSort('folders:-', NoteSort.manual, folderOrder: [b, a]);
    await enable();
    await mac.send(phone);
    mac.close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    db.execute('DROP TABLE note_folder_order');
    db.execute(
      "UPDATE sync_items SET projection=json_remove(projection,'\$.position') WHERE kind='noteFolder'",
    );
    db.close();
    mac = open(mac.id, phone.id, dir);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    expect(mac.store.noteSortPreferences()['folders:-']?.order, [b, a]);
    expect(ranks(mac), {a: null, b: null});
    mac.store.orderNoteFolders(null, [b, a]);
    await mac.send(phone);
    expect(ranks(phone), {a: 1, b: 0});
    expect(phone.store.noteSortPreferences(), isEmpty);
  });

  test(
    'A +88 folder can be ranked and a late +88 replay cannot erase that rank',
    () async {
      final id = mac.store.createNoteFolder('Old');
      await enable();
      final record = mac.records.single;
      final old = JournalRecord(
        id,
        record.kind,
        {...record.heads}..remove('position'),
      );
      Future<bool> receive() =>
          phone.sync.receive(mac.id, SyncChange.uuid(), old.bytes());
      expect(await receive(), isTrue);
      expect(ranks(phone), {id: null});
      phone.store.orderNoteFolders(null, [id]);
      expect(await receive(), isTrue);
      expect(ranks(phone), {id: 0});
      await phone.send(mac);
      expect(ranks(mac), {id: 0});
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test('Filing and ordering replay on another device independently of row IDs, dates and private links', () async {
    final top = mac.store.createNoteFolder('Work');
    final child = mac.store.createNoteFolder('Project', parentId: top);
    final a = add('A', child), b = add('B', child), c = add('C', child);
    mac.store.orderFolderNotes(child, [b, c, a]);
    final old = phone.store.saveNote(
      title: 'Old',
      body: '',
      links: const NoteLinks(),
    );
    phone.store.deleteNote(old.id);
    await enable();
    expect(mac.records.where((r) => r.kind == 'noteFolder'), hasLength(2));
    expect(mac.records.where((r) => r.kind == 'noteFiling'), hasLength(3));
    expect(mac.records.any((r) => r.encode().contains('love')), isFalse);
    await mac.send(phone);
    expect(titles(phone, child), ['B', 'C', 'A']);
    expect(
      phone.store.noteFolders().firstWhere((f) => f.id == child).parentId,
      top,
    );
    expect(phone.store.notes(day: day, areaId: 'work'), hasLength(3));
    final row = phone.store.notes().firstWhere((n) => n.title == 'A');
    phone.store.moveNoteToFolder(row.id, top);
    phone.store.renameNoteFolder(top, 'Plans');
    await phone.sync.prepare();
    expect(
      phone.records.map((r) => r.kind),
      orderedEquals(['noteFolder', 'noteFiling']),
    );
    await phone.send(mac);
    expect(mac.store.noteById(a)!.links.areas, contains('love'));
    expect(mac.store.noteFolderIds(), {a: top, b: child, c: child});
    mac.store.deleteNoteFolder(top);
    await mac.send(phone);
    expect(phone.store.noteFolders().single.parentId, isNull);
    expect(titles(phone, null), ['A']);
    expect(titles(phone, child), ['B', 'C']);
    expect(phone.sync.conflicts, isEmpty);
    expect(phone.store.notes(day: day), hasLength(3));
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  test(
    'A filing received before its note and folder survives restart',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-filing-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone.close();
      phone = open(phone.id, mac.id, dir);
      final folder = mac.store.createNoteFolder('Offline');
      add('Saved', folder);
      await enable();
      final filing = mac.records.singleWhere((r) => r.kind == 'noteFiling');
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), filing.bytes()),
        isTrue,
      );
      phone.close();
      phone = open(phone.id, mac.id, dir);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      final note = mac.records.singleWhere((r) => r.kind == 'note');
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), note.bytes()),
        isTrue,
      );
      expect(titles(phone, null), ['Saved']);
      expect(phone.store.noteFolderIds(), isEmpty);
      await mac.send(phone);
      expect(titles(phone, folder), ['Saved']);
      expect(titles(phone, null), isEmpty);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
    },
  );

  test('An old device receives ordinary notes only. Folder support backfills only the new records', () async {
    mac.noteFolders = false;
    final folder = mac.store.createNoteFolder('Tasks');
    add('Text', folder);
    await enable();
    expect(mac.records.single.kind, 'note');
    await mac.send(phone);
    expect(phone.store.noteFolders(), isEmpty);
    mac.noteFolders = true;
    await mac.sync.prepare();
    expect(mac.records.map((r) => r.kind), ['noteFolder', 'noteFiling']);
    await mac.send(phone);
    expect(titles(phone, folder), ['Text']);
    mac.noteFolders = false;
    mac.store.renameNoteFolder(folder, 'New');
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    mac.noteFolders = true;
    await mac.send(phone);
    expect(phone.store.noteFolders().single.name, 'New');
  });

  test('Disabling Notes also blocks folders and filing, including incoming packets', () async {
    final blocked = SyncCategory.values.toSet()..remove(SyncCategory.notes);
    final folder = mac.store.createNoteFolder('Tasks');
    add('Text', folder);
    mac.store.setSyncCategories(blocked);
    phone.store.setSyncCategories(blocked);
    await enable();
    expect(mac.records, isEmpty);
    mac.sync.setCategories(SyncCategory.values.toSet());
    await mac.sync.prepare();
    expect(mac.records.map((r) => r.kind), [
      'note',
      'noteFolder',
      'noteFiling',
    ]);
    for (final (op, record) in mac.packets) {
      expect(await phone.sync.receive(mac.id, op, record.bytes()), isFalse);
    }
    expect(phone.store.notes(), isEmpty);
    expect(phone.store.noteFolders(), isEmpty);
    phone.sync.setCategories(SyncCategory.values.toSet());
    await mac.send(phone);
    expect(titles(phone, folder), ['Text']);
  });

  test('Independent text and placement edits merge. Competing folders require a choice', () async {
    final first = mac.store.createNoteFolder('A');
    final second = mac.store.createNoteFolder('B');
    final key = add('Initial', first);
    await enable();
    await mac.send(phone);
    final received = phone.store.notes().single;
    phone.store.saveNote(
      id: received.id,
      title: 'Edited',
      body: received.body,
      links: received.links,
    );
    mac.store.moveNoteToFolder(key, second);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    expect(titles(mac, second), ['Edited']);
    expect(phone.sync.conflicts, isEmpty);
    phone.store.moveNoteToFolder(received.id, null);
    mac.store.moveNoteToFolder(key, first);
    await phone.sync.prepare();
    await mac.sync.prepare();
    final losingMove = mac.records.singleWhere((r) => r.kind == 'noteFiling');
    await mac.send(phone);
    await phone.send(mac);
    expect(phone.sync.conflicts.single.field, 'folder');
    final conflict = mac.sync.conflicts.single;
    expect(conflict.field, 'folder');
    expect(conflict.title, 'Edited');
    expect(mac.sync.referenceTitle('noteFolder', first), 'A');
    await mac.sync.resolve(
      conflict,
      conflict.variants.singleWhere((v) => v.value == null).operationId,
    );
    await mac.send(phone);
    expect(
      await phone.sync.receive(mac.id, SyncChange.uuid(), losingMove.bytes()),
      isTrue,
    );
    expect(mac.sync.conflicts, isEmpty);
    expect(titles(mac, null), ['Edited']);
    expect(titles(phone, null), ['Edited']);
    expect(phone.sync.conflicts, isEmpty);
  });

  test(
    'Keep both preserves the original folder for the copy on both devices',
    () async {
      final folder = mac.store.createNoteFolder('Personal');
      add('Draft', folder);
      await enable();
      await mac.send(phone);
      for (final client in [mac, phone]) {
        final existing = client.store.notes().single;
        client.store.saveNote(
          id: existing.id,
          title: existing.title,
          body: client == mac ? 'One' : 'Two',
          links: existing.links,
        );
      }
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final preview = mac.sync.previewNote(mac.sync.conflicts.single)!;
      await mac.sync.keepBothNotes(preview);
      await mac.send(phone);
      for (final client in [mac, phone]) {
        expect(
          client.store.notes().map((n) => n.body),
          unorderedEquals(['One', 'Two']),
        );
        expect(titles(client, folder), ['Draft', 'Draft']);
        expect(client.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Deleting a filed note cannot recreate it through late filing packets',
    () async {
      final folder = mac.store.createNoteFolder('Work');
      final note = add('Draft', folder);
      await enable();
      final stale = mac.records.singleWhere((r) => r.kind == 'noteFiling');
      await mac.send(phone);
      mac.store.deleteNote(note);
      await mac.send(phone);
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), stale.bytes()),
        isTrue,
      );
      expect(phone.store.noteFolderIds(), isEmpty);
      expect(phone.store.notes(), isEmpty);
      expect(phone.store.noteFolders().single.id, folder);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  for (final firstPacket in ['filing', 'note']) {
    test(
      'A concurrent move cannot leave a conflict when the $firstPacket deletion arrives first',
      () async {
        final first = mac.store.createNoteFolder('A');
        final second = mac.store.createNoteFolder('B');
        final row = add('Deleted', first);
        await enable();
        await mac.send(phone);
        mac.store.deleteNote(row);
        phone.store.moveNoteToFolder(phone.store.notes().single.id, second);
        await phone.sync.prepare();
        await mac.sync.prepare();
        if (firstPacket == 'filing') {
          final last = mac.packets.removeLast();
          expect(last.$2.kind, 'noteFiling');
          mac.packets.insert(0, last);
        }
        await mac.send(phone);
        await phone.send(mac);
        await mac.send(phone);
        for (final peer in [mac, phone]) {
          expect(peer.store.notes(), isEmpty);
          expect(peer.store.noteFolderIds(), isEmpty);
          expect(peer.sync.conflicts, isEmpty);
        }
      },
    );
  }

  test(
    'Unranked notes converge even when delivered in reverse order',
    () async {
      final folder = mac.store.createNoteFolder('Shared');
      final a = add('A', folder), b = add('B', folder);
      add('C', folder);
      add('Free A');
      add('Free B');
      await enable();
      Future<void> reverseDelivery() async {
        await mac.sync.prepare();
        mac.packets.sort(
          (x, y) => (y.$2.values()['title'] ?? '').compareTo(
            x.$2.values()['title'] ?? '',
          ),
        );
        await mac.send(phone);
      }

      await reverseDelivery();
      expect(titles(phone, folder), titles(mac, folder));
      expect(titles(phone, null), titles(mac, null));
      expect(phone.store.hasOrderedNotes(folder), isFalse);
      mac.store.orderFolderNotes(folder, [b, a]);
      add('D', folder);
      add('E', folder);
      await reverseDelivery();
      for (final client in [mac, phone]) {
        expect(titles(client, folder), ['B', 'A', 'C', 'D', 'E']);
      }
    },
  );

  test('Repeated titles and bodies use calendar days to break ties', () async {
    for (final d in [24, 25]) {
      mac.store.saveNote(
        title: 'Notes',
        body: 'Daily',
        links: NoteLinks(days: [DateTime(2026, 12, d)]),
      );
    }
    await enable();
    await mac.sync.prepare();
    final reversed = mac.packets.reversed.toList();
    mac.packets
      ..clear()
      ..addAll(reversed);
    await mac.send(phone);
    for (final client in [mac, phone]) {
      expect(
        [
          for (final id in client.store.orderedFolderNotes(null))
            client.store.noteById(id)!.links.days.single.day,
        ],
        [24, 25],
      );
    }
  });

  test('Equal manual ranks converge after concurrent reorders with reversed local row IDs', () async {
    final folder = mac.store.createNoteFolder('Shared');
    final a = add('A', folder), b = add('B', folder), c = add('C', folder);
    mac.store.orderFolderNotes(folder, [a, b, c]);
    await enable();
    // Insert in the reverse of Mac's order, even on a completely clean phone.
    mac.packets.sort(
      (x, y) => (y.$2.values()['title'] ?? '').compareTo(
        x.$2.values()['title'] ?? '',
      ),
    );
    await mac.send(phone);
    final remote = {
      for (final note in phone.store.notes()) note.title: note.id,
    };
    expect(remote['C']!, lessThan(remote['A']!));
    mac.store.orderFolderNotes(folder, [b, a, c]);
    phone.store.orderFolderNotes(folder, [
      remote['A']!,
      remote['C']!,
      remote['B']!,
    ]);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    final conflict = mac.sync.conflicts.single;
    expect(conflict.field, 'position');
    await mac.sync.resolve(
      conflict,
      conflict.variants.singleWhere((v) => v.value == '0').operationId,
    );
    await mac.send(phone);
    expect(mac.sync.conflicts, isEmpty);
    expect(phone.sync.conflicts, isEmpty);
    // B is first, A and C are now both at position 1.
    expect(titles(mac, folder).first, 'B');
    expect(titles(mac, folder), titles(phone, folder));
  });

  test('Two simultaneous parent moves keep every folder reachable and yield the same tree', () async {
    final a = mac.store.createNoteFolder('A');
    final b = mac.store.createNoteFolder('B');
    await enable();
    await mac.send(phone);
    mac.store.moveNoteFolder(a, b);
    phone.store.moveNoteFolder(b, a);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    final tree = {for (final f in mac.store.noteFolders()) f.id: f.parentId};
    expect(tree.values.where((v) => v == null), hasLength(1));
    expect({for (final f in phone.store.noteFolders()) f.id: f.parentId}, tree);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  test(
    'Malformed folder names, references and positions fail before mutation',
    () async {
      final folder = mac.store.createNoteFolder('Tasks');
      add('Text', folder);
      await enable();
      final parent = mac.records.singleWhere((r) => r.kind == 'noteFolder');
      final link = mac.records.singleWhere((r) => r.kind == 'noteFiling');
      for (final record in [
        parent.edit(mac.id, {'parent': folder}),
        parent.edit(mac.id, {'name': ' '}),
        parent.edit(mac.id, {'position': '2147483648'}),
        parent.edit(mac.id, {'position': '01'}),
        link.edit(mac.id, {'note': SyncChange.uuid()}),
        link.edit(mac.id, {'folder': 'private'}),
        link.edit(mac.id, {'position': '-1'}),
      ]) {
        expect(
          await phone.sync.receive(mac.id, SyncChange.uuid(), record.bytes()),
          isFalse,
        );
      }
      expect(phone.store.noteFolders(), isEmpty);
      expect(phone.store.noteFolderIds(), isEmpty);
    },
  );
}
