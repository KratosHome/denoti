import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

void main() {
  test(
    'Offline edits converge after restart and a late start cannot undo a pause',
    () async {
      final root = Directory.systemTemp.createTempSync('denoti-timeline-');
      addTearDown(() => root.deleteSync(recursive: true));
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      JournalTestClient open(String id, String peer) =>
          JournalTestClient(id, peer, directory: Directory('${root.path}/$id'))
            ..noteFolders = true
            ..noteSort = true;
      var mac = open(a, b), phone = open(b, a);
      await mac.sync.enable();
      await phone.sync.enable();

      final start = DateTime(2026, 12, 27, 9);
      final links = NoteLinks(days: [start]);
      final plan = mac.store.addPlan(
        PlanDraft(title: 'Review', start: start, minutes: 540),
      );
      for (final title in ['A', 'B']) {
        mac.store.saveNote(title: title, body: 'Original', links: links);
      }
      await mac.sync.prepare();
      final baseline = [...mac.packets];
      await mac.send(phone); // Keep the original receipts outstanding.

      JournalNote edit(JournalStore store, String title, String body) =>
          store.saveNote(
            id: store.notes().singleWhere((n) => n.title == title).id,
            title: title,
            body: body,
            links: links,
          );
      final first = edit(phone.store, 'A', 'Offline');
      final folder = phone.store.createNoteFolder('Review');
      for (final note in phone.store.notes()) {
        phone.store.moveNoteToFolder(note.id, folder);
      }
      phone.store.setNoteSort('notes:$folder', NoteSort.newest);
      await phone.sync.prepare();
      while (!DateTime.now().isAfter(first.updatedAt)) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      final later = edit(mac.store, 'B', 'Later');
      final target = WorkTarget.plan(plan, start);
      const elapsed = Duration(seconds: 76);
      mac.store.startWorkTimer(
        target,
        now: start,
        endsAt: start.add(const Duration(hours: 1)),
        notify: true,
      );
      await mac.sync.prepare();
      mac.store.pauseWorkTimer(target, now: start.add(elapsed));
      await mac.sync.prepare();
      expect(mac.records.where((r) => r.kind == 'timer'), hasLength(2));

      final toPhone = [...baseline, ...mac.packets];
      final toMac = [...phone.packets];
      mac.close();
      phone.close();
      mac = open(a, b);
      phone = open(b, a);

      final after = start.add(const Duration(minutes: 10));
      // Deliver the pause before the start, then replay in the original order.
      Future<void> deliver(
        String from,
        JournalTestClient to,
        List<(String, JournalRecord)> packets,
      ) async {
        final db = sqlite3.open('${root.path}/$from/denoti.sqlite');
        addTearDown(db.close);
        db.execute('PRAGMA foreign_keys=ON');
        final outbox = SyncOutbox.attached(
          db,
          profileId: JournalTestClient.profile,
          localDeviceId: from,
        );
        addTearDown(outbox.close);
        final route = QueuedDelivery(outbox, to.id, null);
        for (final (op, record) in packets.reversed) {
          expect(await to.sync.receive(from, op, record.bytes()), isTrue);
          if (record.kind == 'timer') {
            expect(to.store.activeWorkTimer(after), isNull);
          }
          expect(route.confirm(op, inFlight: true), isTrue);
          expect(outbox.clearSettlement(to.id, op), isTrue);
        }
        for (final (op, record) in packets) {
          expect(await to.sync.receive(from, op, record.bytes()), isTrue);
        }
      }

      await deliver(a, phone, toPhone);
      await deliver(b, mac, toMac);

      for (final client in [mac, phone]) {
        final store = client.store;
        await client.sync.prepare();
        expect(client.records, isEmpty);
        expect(client.sync.pendingCount, 0);
        expect(client.sync.settlementCount, 0);
        expect(client.sync.conflicts, isEmpty);
        final notes = store.notes(day: start);
        expect(notes.map((n) => (n.title, n.body, n.updatedAt)), [
          ('B', 'Later', later.updatedAt),
          ('A', 'Offline', first.updatedAt),
        ]);
        expect(store.notes(), hasLength(2));
        expect(store.noteFolders().single.id, folder);
        expect(store.noteFolderIds(), {
          for (final note in notes) note.id: folder,
        });
        expect(
          store.noteSortPreferences()['notes:$folder']?.sort,
          NoteSort.newest,
        );
        final task = store.plansBetween(start, start).single;
        final timer = store.workTimer(WorkTarget.plan(task.id, start))!;
        expect(timer.startedAt, isNull);
        expect(timer.elapsed(after), elapsed);
        expect(store.pendingWorkTimers(after), isEmpty);
      }
    },
  );
}
