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
        ..noteFolderColors = true;
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = open(a, b);
    phone = open(b, a);
  });
  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  NoteFolder folder(JournalTestClient client, String id) =>
      client.store.noteFolders().singleWhere((f) => f.id == id);

  test(
    'A +90 journal keeps ranks through upgrade, edit, rename, move and restart',
    () {
      final root = Directory.systemTemp.createTempSync('denoti-color-upgrade-');
      addTearDown(() => root.deleteSync(recursive: true));
      var store = JournalStore.open(root);
      addTearDown(() => store.close());
      final rootId = store.createNoteFolder('Root');
      final child = store.createNoteFolder('Child', parentId: rootId);
      store.orderNoteFolders(rootId, [child]);
      store.close();
      final db = sqlite3.open('${root.path}/denoti.sqlite');
      db.execute('DROP TABLE IF EXISTS note_folder_colors');
      db.close();
      store = JournalStore.open(root);
      NoteFolder current() =>
          store.noteFolders().singleWhere((f) => f.id == child);
      expect(current().color, isNull);
      store.editNoteFolder(child, '  Renamed  ', color: 0);
      expect(current().name, 'Renamed');
      expect(current().color, 0);
      expect(current().position, 0);
      expect(current().parentId, rootId);
      for (final bad in [-1, 4]) {
        expect(
          () => store.editNoteFolder(child, 'Changed', color: bad),
          throwsArgumentError,
        );
        expect(
          () => store.createNoteFolder('Invalid', color: bad),
          throwsArgumentError,
        );
        expect(current().name, 'Renamed');
        expect(current().color, 0);
        expect(store.noteFolders(), hasLength(2));
      }
      expect(
        () => store.editNoteFolder(child, ' ', color: 3),
        throwsArgumentError,
      );
      store.renameNoteFolder(child, 'Again');
      store.moveNoteFolder(child, null);
      store.close();
      store = JournalStore.open(root);
      expect(current().name, 'Again');
      expect(current().color, 0);
      expect(current().position, isNull);
      store.editNoteFolder(child, 'Again', color: null);
      expect(current().color, isNull);
      store.deleteNoteFolder(child);
      expect(
        () => store.editNoteFolder(child, 'Gone', color: 1),
        throwsStateError,
      );
    },
  );

  test('Defaults stay silent and explicit overrides, rename and reset merge independently', () async {
    final id = mac.store.createNoteFolder('A');
    await enable();
    expect(mac.records.single.kind, 'noteFolder');
    await mac.send(phone);
    mac.store.editNoteFolder(id, 'A', color: null);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    mac.store.editNoteFolder(id, 'A', color: 3);
    phone.store.renameNoteFolder(id, 'Remote');
    await mac.sync.prepare();
    await phone.sync.prepare();
    final packet = mac.records.single;
    expect(packet.kind, 'noteFolderColor');
    expect(
      packet.id,
      journalId(JournalTestClient.profile, 'noteFolderColor', id),
    );
    expect(packet.values(), {'folder': id, 'color': '3'});
    await mac.send(phone);
    await phone.send(mac);
    for (final client in [mac, phone]) {
      expect(folder(client, id).name, 'Remote');
      expect(folder(client, id).color, 3);
      expect(client.sync.conflicts, isEmpty);
    }
    phone.store.editNoteFolder(id, 'Remote', color: null);
    await phone.sync.prepare();
    expect(phone.records.single.values(), {'folder': id, 'color': null});
    expect(phone.records.single.deleted, isFalse);
    await phone.send(mac);
    expect(folder(mac, id).color, isNull);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
  });

  test('Color waits for a late folder across restart and never resurrects a deleted one', () async {
    final root = Directory.systemTemp.createTempSync('denoti-colors-');
    addTearDown(() => root.deleteSync(recursive: true));
    phone.close();
    phone = open(phone.id, mac.id, root);
    final id = mac.store.createNoteFolder('First', color: 2);
    await enable();
    final color = mac.records.singleWhere((r) => r.kind == 'noteFolderColor');
    Future<bool> replay() =>
        phone.sync.receive(mac.id, SyncChange.uuid(), color.bytes());
    expect(await replay(), isTrue);
    expect(phone.store.noteFolders(), isEmpty);
    phone.close();
    phone = open(phone.id, mac.id, root);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    await mac.send(phone);
    expect(folder(phone, id).color, 2);
    phone.store.editNoteFolder(id, 'First', color: 1);
    await phone.sync.prepare();
    mac.store.deleteNoteFolder(id);
    await mac.sync.prepare();
    mac.packets.sort((x, y) => y.$2.kind.compareTo(x.$2.kind));
    await mac.send(phone);
    await phone.send(mac);
    await mac.send(phone);
    expect(await replay(), isTrue);
    for (final client in [mac, phone]) {
      expect(client.store.noteFolders(), isEmpty);
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test(
    'Competing colors require a choice, including automatic color',
    () async {
      final id = mac.store.createNoteFolder('Project', color: 0);
      await enable();
      await mac.send(phone);
      mac.store.editNoteFolder(id, 'Project', color: null);
      phone.store.editNoteFolder(id, 'Project', color: 2);
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final conflict = mac.sync.conflicts.single;
      expect(conflict.kind, 'noteFolderColor');
      expect(conflict.title, 'Project');
      expect(conflict.field, 'color');
      await mac.sync.resolve(
        conflict,
        conflict.variants.singleWhere((v) => v.value == '2').operationId,
      );
      await mac.send(phone);
      for (final client in [mac, phone]) {
        expect(folder(client, id).color, 2);
        expect(client.sync.conflicts, isEmpty);
      }
    },
  );

  test('Older clients receive folders only, capability backfills colors and Notes blocks them', () async {
    mac.noteFolderColors = false;
    final id = mac.store.createNoteFolder('Older', color: 1);
    await enable();
    expect(mac.records.single.kind, 'noteFolder');
    await mac.send(phone);
    expect(folder(phone, id).color, isNull);
    mac.noteFolders = false;
    mac.noteFolderColors = true;
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    mac.noteFolders = true;
    await mac.sync.prepare();
    final color = mac.records.singleWhere((r) => r.kind == 'noteFolderColor');
    final blocked = SyncCategory.values.toSet()..remove(SyncCategory.notes);
    phone.sync.setCategories(blocked);
    expect(
      await phone.sync.receive(mac.id, SyncChange.uuid(), color.bytes()),
      isFalse,
    );
    phone.sync.setCategories(SyncCategory.values.toSet());
    await mac.send(phone);
    expect(folder(phone, id).color, 1);
    mac.sync.setCategories(blocked);
    mac.store.editNoteFolder(id, 'Older', color: 2);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
  });

  test(
    'Forged identities and non-canonical palette choices fail before any write',
    () async {
      final id = mac.store.createNoteFolder('Color', color: 0);
      await enable();
      final record = mac.records.singleWhere(
        (r) => r.kind == 'noteFolderColor',
      );
      await mac.send(phone);
      for (final invalid in [
        for (final raw in ['-1', '4', '01', 'red', '1.0'])
          record.edit(mac.id, {'color': raw}),
        record.edit(mac.id, {'folder': SyncChange.uuid()}),
        record.edit(mac.id, {'folder': null}),
        JournalRecord(SyncChange.uuid(), record.kind, record.heads),
      ]) {
        expect(
          await phone.sync.receive(mac.id, SyncChange.uuid(), invalid.bytes()),
          isFalse,
        );
      }
      expect(folder(phone, id).color, 0);
      expect(phone.sync.conflicts, isEmpty);
    },
  );
}
