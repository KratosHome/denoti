import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final day = DateTime(2027, 1, 2);
  final links = NoteLinks(days: [day]);
  late Directory root;
  late JournalTestClient phone, mac;
  late String folder;

  JournalTestClient open(String id, String peer) =>
      JournalTestClient(id, peer, directory: Directory('${root.path}/$id'))
        ..noteFolders = true;

  void restart() {
    phone.close();
    mac.close();
    phone = open(phone.id, mac.id);
    mac = open(mac.id, phone.id);
  }

  Future<void> exchange() async {
    await phone.send(mac, confirm: true);
    await mac.send(phone, confirm: true);
    await phone.send(mac, confirm: true);
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('denoti-note-resolution-');
    addTearDown(() => root.deleteSync(recursive: true));
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    phone = open(a, b);
    mac = open(b, a);
    await phone.sync.enable();
    await mac.sync.enable();
    folder = phone.store.createNoteFolder('Review');
    phone.store.saveNote(
      title: 'A',
      body: 'Original',
      links: links,
      initialFolderId: folder,
    );
    await exchange();
  });

  Future<JournalRecord> edit(JournalTestClient client, String body) async {
    final note = client.store.notes().single;
    client.store.saveNote(id: note.id, title: 'A', body: body, links: links);
    await client.sync.prepare();
    return client.records.singleWhere((r) => r.kind == 'note');
  }

  Future<void> choose(JournalTestClient client, String value) async {
    final conflict = client.sync.conflicts.single;
    final choice = conflict.variants.singleWhere((v) => v.value == value);
    await client.sync.resolve(conflict, choice.operationId);
    expect(client.sync.conflicts, isEmpty);
  }

  void checkConflict(String field, List<String> values) {
    for (final client in [phone, mac]) {
      final conflict = client.sync.conflicts.single;
      expect((conflict.kind, conflict.field), ('note', field));
      expect(conflict.variants.map((v) => v.value), unorderedEquals(values));
    }
  }

  void checkResult(List<String> bodies) {
    for (final client in [phone, mac]) {
      final notes = client.store.notes();
      expect(notes.map((n) => n.body), unorderedEquals(bodies));
      expect(notes.map((n) => n.links), everyElement(links));
      expect(
        client.store.notes(day: day).map((n) => n.body),
        unorderedEquals(bodies),
      );
      expect(client.store.noteFolderIds(), {
        for (final n in notes) n.id: folder,
      });
      expect(client.sync.conflicts, isEmpty);
      expect(client.sync.pendingCount, 0);
      expect(client.sync.settlementCount, 0);
    }
  }

  // A stale version can also arrive in a new envelope after reconnecting.
  Future<void> replay(
    List<JournalRecord> stale,
    List<String> bodies, {
    bool fromPhone = false,
  }) async {
    await exchange();
    checkResult(bodies);
    restart();
    final (source, target) = fromPhone ? (phone, mac) : (mac, phone);
    for (final record in stale) {
      expect(
        await target.sync.receive(source.id, SyncChange.uuid(), record.bytes()),
        isTrue,
      );
    }
    await exchange();
    checkResult(bodies);
  }

  test(
    'Opposite offline decisions survive restart and require a fresh choice',
    () async {
      await edit(phone, 'Phone');
      await edit(mac, 'Mac');
      await exchange();
      checkConflict('body', ['Phone', 'Mac']);
      final previous = phone.sync.conflicts.single;
      await choose(phone, 'Phone');
      await choose(mac, 'Mac');
      final stale = mac.records.singleWhere((r) => r.kind == 'note');
      await exchange();
      restart();
      checkConflict('body', ['Phone', 'Mac']);
      await expectLater(
        phone.sync.resolve(previous, previous.variants.first.operationId),
        throwsStateError,
      );
      await choose(phone, 'Phone');
      await replay([stale], ['Phone']);
    },
  );

  for (final keep in [false, true]) {
    for (final onPhone in [true, false]) {
      test('Concurrent deletion and edit survive restart (keep: $keep, '
          'resolve on ${onPhone ? 'deleting' : 'editing'} side)', () async {
        phone.store.deleteNote(phone.store.notes().single.id);
        await phone.sync.prepare();
        final deletion = phone.records.toList();
        expect(deletion.singleWhere((r) => r.kind == 'note').deleted, isTrue);
        final edited = await edit(mac, 'Revised');
        await exchange();
        restart();
        checkConflict('deleted', ['1', '0']);
        expect(mac.store.notes(day: day).single.body, 'Revised');
        await choose(onPhone ? phone : mac, keep ? '0' : '1');
        await replay(keep ? deletion : [edited], [
          if (keep) 'Revised',
        ], fromPhone: keep);
      });
    }
  }

  test('Keep can arrive before the original filing deletion', () async {
    phone.store.deleteNote(phone.store.notes().single.id);
    await phone.sync.prepare();
    final (op, removal) = phone.packets.singleWhere((p) => p.$2.kind == 'note');
    final filing = phone.records.singleWhere((r) => r.kind == 'noteFiling');
    expect(filing.deleted, isTrue);
    await edit(mac, 'Revised');
    expect(await mac.sync.receive(phone.id, op, removal.bytes()), isTrue);
    await choose(mac, '0');
    await mac.send(phone, confirm: true);
    await replay([filing], ['Revised'], fromPhone: true);
  });

  test('Keeping the note does not restore a deleted folder', () async {
    phone.store.deleteNote(phone.store.notes().single.id);
    await edit(mac, 'Revised');
    await exchange();
    phone.store.deleteNoteFolder(folder);
    await exchange();
    await choose(mac, '0');
    await exchange();
    restart();
    await exchange();
    for (final client in [phone, mac]) {
      expect(client.store.notes(day: day).single.body, 'Revised');
      expect(client.store.noteFolders(), isEmpty);
      expect(client.store.noteFolderIds(), isEmpty);
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test(
    'Keep both survives restart before sending without a third copy',
    () async {
      await edit(phone, 'Phone');
      final edited = await edit(mac, 'Mac');
      await exchange();
      checkConflict('body', ['Phone', 'Mac']);
      await phone.sync.keepBothNotes(
        phone.sync.previewNote(phone.sync.conflicts.single)!,
      );
      restart();
      await replay([edited], ['Phone', 'Mac']);
    },
  );
}
