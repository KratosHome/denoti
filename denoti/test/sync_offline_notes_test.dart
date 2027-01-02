import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  for (final editOriginal in [true, false]) {
    test('Offline create, edit twice and delete survive restart and replay '
        '(edit original: $editOriginal)', () async {
      final root = Directory.systemTemp.createTempSync('denoti-offline-notes-');
      addTearDown(() => root.deleteSync(recursive: true));
      JournalTestClient open(String id, String peer) =>
          JournalTestClient(id, peer, directory: Directory('${root.path}/$id'))
            ..noteFolders = true;
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final origin = open(a, b), replica = open(b, a);
      await origin.sync.enable();
      await replica.sync.enable();

      final day = DateTime(2027, 1, 2);
      final links = NoteLinks(days: [day]);
      final folder = origin.store.createNoteFolder('Review');
      void add(JournalStore store, String title) => store.saveNote(
        title: title,
        body: 'Text $title',
        links: links,
        initialFolderId: folder,
      );
      void check(JournalStore store, {required bool edited}) {
        final notes = store.notes();
        expect(
          notes.map((n) => (n.title, n.body, n.links)),
          unorderedEquals([
            ('A', edited ? 'Final' : 'Text A', links),
            if (edited) ('C', 'Text C', links) else ('B', 'Text B', links),
          ]),
        );
        expect(store.noteFolders().single.id, folder);
        expect(store.noteFolderIds(), {for (final n in notes) n.id: folder});
        expect(
          store.notes(day: day).map((n) => n.id),
          unorderedEquals(notes.map((n) => n.id)),
        );
      }

      add(origin.store, 'A');
      add(origin.store, 'B');
      await origin.send(replica, confirm: true);
      final offline = editOriginal ? origin : replica;
      final peer = editOriginal ? replica : origin;
      for (final client in [offline, peer]) {
        check(client.store, edited: false);
        expect(client.sync.pendingCount, 0);
      }

      final store = offline.store;
      final original = store.notes().singleWhere((n) => n.title == 'A');
      add(store, 'C');
      for (final body in ['First edit', 'Final']) {
        store.saveNote(id: original.id, title: 'A', body: body, links: links);
      }
      store.deleteNote(store.notes().singleWhere((n) => n.title == 'B').id);
      offline.close(); // No preparation or delivery before closing SQLite.

      final reopened = open(offline.id, peer.id);
      expect(reopened.sync.enabled, isTrue);
      check(reopened.store, edited: true);
      check(peer.store, edited: false);
      await reopened.send(peer, confirm: true);
      for (final client in [reopened, peer]) {
        await client.sync.prepare();
        check(client.store, edited: true);
        expect(client.records, isEmpty);
        expect(client.sync.conflicts, isEmpty);
        expect(client.sync.pendingCount, 0);
        expect(client.sync.queuedCount, 0);
        expect(client.sync.settlementCount, 0);
      }
    });
  }
}
