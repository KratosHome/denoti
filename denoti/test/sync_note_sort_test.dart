import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

void main() {
  late JournalTestClient mac, phone;
  JournalTestClient open(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)
        ..noteFolders = true
        ..noteSort = true;
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = open(a, b);
    phone = open(b, a);
  });

  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  Map<String, NoteSort> modes(JournalTestClient client) => client.store
      .noteSortPreferences()
      .map((key, pref) => MapEntry(key, pref.sort));
  JournalRecord packet(String key, String mode) => JournalRecord(
    journalId(JournalTestClient.profile, 'noteSort', key),
    'noteSort',
    {},
  ).edit(mac.id, {'scope': key, 'mode': mode});

  test('All valid +89 modes transfer independently, never including local ID lists', () async {
    final folder = mac.store.createNoteFolder('Work');
    final choices = {
      'folders:-': NoteSort.name,
      'folders:$folder': NoteSort.oldest,
      'notes:-': NoteSort.manual,
      'notes:$folder': NoteSort.newest,
      'all': NoteSort.reverseName,
      'day': NoteSort.name,
      'dates': NoteSort.oldest,
    };
    for (final entry in choices.entries) {
      mac.store.setNoteSort(
        entry.key,
        entry.value,
        folderOrder: ['do-not-send'],
      );
    }
    await enable();
    expect(phone.records, isEmpty);
    final sorts = mac.records.where((r) => r.kind == 'noteSort');
    expect(sorts, hasLength(choices.length));
    for (final row in sorts) {
      expect(
        row.id,
        journalId(
          JournalTestClient.profile,
          'noteSort',
          row.values()['scope']!,
        ),
      );
      expect(row.encode(), isNot(contains('do-not-send')));
    }
    await mac.send(phone);
    expect(modes(phone), choices);
    expect(
      phone.store.noteSortPreferences().values.every((p) => p.order.isEmpty),
      isTrue,
    );
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.store.setNoteSort('dates', NoteSort.newest);
    await phone.send(mac);
    expect(modes(mac), {...choices, 'dates': NoteSort.newest});
    expect(mac.store.noteSortPreferences()['dates']?.order, ['do-not-send']);
  });

  test('Switching modes preserves ranks and repeated dragging only sends changed positions', () async {
    final a = mac.store.createNoteFolder('A');
    final b = mac.store.createNoteFolder('B');
    int add(String title) => mac.store
        .saveNote(
          title: title,
          body: '',
          links: const NoteLinks(),
          initialFolderId: a,
        )
        .id;
    final x = add('X'), y = add('Y');
    mac.store.orderNoteFolders(null, [b, a]);
    mac.store.orderFolderNotes(a, [y, x]);
    await enable();
    await mac.send(phone);
    phone.store.setNoteSort('folders:-', NoteSort.name);
    phone.store.setNoteSort('notes:$a', NoteSort.reverseName);
    await phone.sync.prepare();
    expect(phone.records.map((e) => e.kind), ['noteSort', 'noteSort']);
    await phone.send(mac);
    expect(modes(mac), {
      'folders:-': NoteSort.name,
      'notes:$a': NoteSort.reverseName,
    });
    expect(mac.store.orderedFolderNotes(a), [y, x]);
    expect(mac.store.noteFolders().map((f) => f.id), [b, a]);
    mac.store.orderNoteFolders(null, [a, b]);
    mac.store.orderFolderNotes(a, [x, y]);
    await mac.send(phone);
    expect(modes(phone), {
      'folders:-': NoteSort.manual,
      'notes:$a': NoteSort.manual,
    });
    mac.store.orderNoteFolders(null, [b, a]);
    mac.store.orderFolderNotes(a, [y, x]);
    await mac.sync.prepare();
    expect(
      mac.records.map((r) => r.kind),
      unorderedEquals(['noteFiling', 'noteFiling', 'noteFolder', 'noteFolder']),
    );
  });

  test('A delayed sort waits for its folder across restart, deletion wins over a stale packet', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-sort-');
    addTearDown(() => dir.deleteSync(recursive: true));
    phone.close();
    phone = open(phone.id, mac.id, dir);
    final id = mac.store.createNoteFolder('Future');
    mac.store.setNoteSort('notes:$id', NoteSort.name);
    await enable();
    final early = mac.records.singleWhere((r) => r.kind == 'noteSort');
    Future<bool> replay() =>
        phone.sync.receive(mac.id, SyncChange.uuid(), early.bytes());
    expect(await replay(), isTrue);
    expect(modes(phone), isEmpty);
    phone.close();
    phone = open(phone.id, mac.id, dir);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    await mac.send(phone);
    expect(modes(phone), {'notes:$id': NoteSort.name});
    mac.store.deleteNoteFolder(id);
    await mac.send(phone);
    expect(await replay(), isTrue);
    for (final client in [mac, phone]) {
      expect(modes(client), isEmpty);
      expect(client.store.noteFolders(), isEmpty);
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test(
    'Concurrent sort changes disappear only with their deleted folder',
    () async {
      final id = mac.store.createNoteFolder('Work');
      mac.store.setNoteSort('folders:$id', NoteSort.oldest);
      mac.store.setNoteSort('notes:$id', NoteSort.manual);
      mac.store.setNoteSort('notes:-', NoteSort.name);
      await enable();
      await mac.send(phone);
      phone.store.setNoteSort('notes:$id', NoteSort.oldest);
      phone.store.setNoteSort('folders:$id', NoteSort.name);
      mac.store.deleteNoteFolder(id);
      await mac.sync.prepare();
      await phone.sync.prepare();
      // The scoped tombstones arrive first, before their parent deletion.
      mac.packets.sort((x, y) => y.$2.kind.compareTo(x.$2.kind));
      await mac.send(phone);
      await phone.send(mac);
      await mac.send(phone);
      for (final client in [mac, phone]) {
        expect(client.sync.conflicts, isEmpty);
        expect(modes(client), {'notes:-': NoteSort.name});
        expect(client.store.noteFolders(), isEmpty);
      }
    },
  );

  test(
    'Offline disagreement is explicit and resolvable separately for each view',
    () async {
      await enable();
      mac.store.setNoteSort('all', NoteSort.name);
      phone.store.setNoteSort('all', NoteSort.oldest);
      phone.store.setNoteSort('day', NoteSort.reverseName);
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final conflict = mac.sync.conflicts.single;
      expect(conflict.title, 'all');
      expect(conflict.field, 'mode');
      expect(conflict.kind, 'noteSort');
      await mac.sync.resolve(
        conflict,
        conflict.variants.singleWhere((v) => v.value == 'oldest').operationId,
      );
      await mac.send(phone);
      expect(modes(mac), {'all': NoteSort.oldest, 'day': NoteSort.reverseName});
      expect(modes(phone), modes(mac));
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'No extra packets for older clients, disabled Notes blocks both directions',
    () async {
      mac.noteSort = false;
      mac.store.setNoteSort('day', NoteSort.name);
      await enable();
      expect(mac.records, isEmpty);
      mac.noteSort = true;
      mac.noteFolders = false;
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.noteFolders = true;
      await mac.sync.prepare();
      final first = mac.records.single;
      expect(first.kind, 'noteSort');
      final blocked = SyncCategory.values.toSet()..remove(SyncCategory.notes);
      phone.sync.setCategories(blocked);
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), first.bytes()),
        isFalse,
      );
      phone.sync.setCategories(SyncCategory.values.toSet());
      await mac.send(phone);
      expect(modes(phone), {'day': NoteSort.name});
      mac.sync.setCategories(blocked);
      mac.store.setNoteSort('day', NoteSort.oldest);
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
    },
  );

  test('Rejects unknown scope, invalid mode, forged ID, deletion and mutable scope', () async {
    await enable();
    final valid = packet('all', 'name');
    for (final record in [
      packet('all', 'manual'),
      packet('day', 'manual'),
      packet('dates', 'name'),
      packet('notes:', 'manual'),
      packet('folders:not-id', 'newest'),
      packet('folders', 'name'),
      packet('notes:-', 'invalid'),
      packet('private', 'name'),
      valid.edit(mac.id, {}, deleted: true),
      valid.edit(mac.id, {'scope': 'day'}),
      JournalRecord(SyncChange.uuid(), 'noteSort', valid.heads),
      valid.edit(mac.id, {'ids': 'forbidden'}),
    ]) {
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), record.bytes()),
        isFalse,
        reason: record.encode(),
      );
    }
    expect(modes(phone), isEmpty);
    expect(
      await phone.sync.receive(mac.id, SyncChange.uuid(), valid.bytes()),
      isTrue,
    );
  });

  test(
    'Invalid legacy rows and orphaned scopes cannot leave the device',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-sort-legacy-');
      addTearDown(() => dir.deleteSync(recursive: true));
      mac.close();
      mac = open(mac.id, phone.id, dir);
      mac.store.setNoteSort('day', NoteSort.newest);
      mac.close();
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      db.execute("""
      INSERT INTO note_sort VALUES ('all','manual',''),('dates','name',''),
        ('notes:${SyncChange.uuid()}','manual',''),('folders','name',''),
        ('private','oldest',''),('folders:-','unknown',''),('notes:-','oldest','secret');
    """);
      db.close();
      mac = open(mac.id, phone.id, dir);
      await enable();
      expect(mac.records, hasLength(2));
      expect(modes(mac).keys, unorderedEquals(['folders', 'day', 'notes:-']));
      await mac.send(phone);
      expect(modes(phone), {
        'day': NoteSort.newest,
        'notes:-': NoteSort.oldest,
      });
    },
  );
}
