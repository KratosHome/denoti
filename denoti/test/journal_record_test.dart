import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final profile = SyncChange.uuid(),
      a = SyncChange.uuid(),
      b = SyncChange.uuid(),
      c = SyncChange.uuid();
  final day = DateTime(2026, 12, 20);
  const reading = Area(id: 'reading', name: 'Reading', scale: AreaScale.points);
  final id = journalId(profile, 'day', '2026-12-20');
  JournalRecord saved() => JournalRecord(
    id,
    'day',
    {},
  ).edit(a, {'day': '2026-12-20', 'note': 'saved', 'mood': '4'});

  test('Note revisions preserve every microsecond in a v2 snapshot', () {
    final base = DateTime.utc(2026, 12, 29).microsecondsSinceEpoch;
    final note = JournalRecord(SyncChange.uuid(), 'note', {}).edit(a, {
      'title': 'Title',
      'body': 'Before',
      'pinned': '0',
      'days': '[]',
      'areas': '[]',
      'tasks': '[]',
    }, noteEditMicros: base);
    for (var us = 0; us < 1000; us++) {
      final next = note.edit(b, {'body': 'After'}, noteEditMicros: base + us);
      final received = JournalRecord.decode(next.encode());
      expect(received.heads['title']!.single.noteEditMicros, base);
      expect(received.heads['body']!.single.noteEditMicros, base + us);
    }
    final pin = note.edit(b, {'pinned': '1'});
    expect(pin.heads['pinned']!.single.noteEditMicros, isNull);
    expect(saved().heads['note']!.single.noteEditMicros, isNull);
  });

  test(
    'Causal delivery is idempotent and order independent on three replicas',
    () {
      final initial = saved();
      final left = initial.edit(a, {'note': 'first'});
      final right = initial.edit(b, {'note': 'second'});
      final third = initial.edit(c, {'mood': '5'});
      final one = left.merge(right, a).merge(third, a);
      final two = right.merge(third, b).merge(left, b);
      final three = third.merge(left, c).merge(right, c);
      expect(one.encode(), two.encode());
      expect(two.encode(), three.encode());
      expect(one.conflicts, ['note']);
      expect(one.values()['mood'], '5');
      final result = one.edit(a, {'note': 'second'}, resolving: true);
      expect(
        three.merge(result, c).merge(initial, c).encode(),
        result.encode(),
      );
      expect(two.merge(result, b).conflicts, isEmpty);
      expect(JournalRecord.decode(result.encode()).encode(), result.encode());
    },
  );

  test(
    'Rejects unknown fields, duplicated wire keys and invented local versions',
    () {
      final original = saved();
      final raw = original.encode();
      expect(
        () => JournalRecord.decode(raw.replaceFirst('"v":2', '"v":2,"v":2')),
        throwsFormatException,
      );
      expect(
        () => JournalRecord.decode(raw.replaceFirst('"note":', '"voice":')),
        throwsFormatException,
      );
      final extra = original.edit(b, {'tracking': 'private'});
      expect(() => JournalRecord.decode(extra.encode()), throwsFormatException);
      final forged = original.edit(a, {'note': 'forged'}).edit(b, {
        'note': 'forged again',
      });
      expect(() => original.merge(forged, a), throwsFormatException);
      expect(
        () => original.merge(JournalRecord(id, 'plan', {}), a),
        throwsFormatException,
      );
    },
  );

  test('Snapshot seeds dependencies once and never includes a deleted note for a new peer', () async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final peers = [b];
    final packets = <(String, JournalRecord)>[];
    final sync = store.openSync(
      profileId: profile,
      deviceId: a,
      peers: () => peers,
      seal: (peer, _, bytes) async {
        packets.add((peer, JournalRecord.decode(utf8.decode(bytes))));
        return Uint8List(40);
      },
    );
    addTearDown(sync.close);
    final gone = store.saveNote(
      title: 'Removed',
      body: 'old',
      links: const NoteLinks(),
    );
    await sync.prepare();
    expect(packets, isEmpty);
    await sync.enable();
    store.deleteNote(gone.id);
    store.putArea(reading);
    final task = store.addPlan(
      PlanDraft(title: 'Read', start: day, minutes: 300, areaId: reading.id),
    );
    final sub = store.addSubtask(task, day, title: 'One chapter');
    store.saveNote(
      title: 'Live',
      body: 'new',
      links: NoteLinks(tasks: [(planId: task, day: null)]),
    );
    store.save(day, (mood: 3, note: 'ok'));
    store.startWorkTimer(WorkTarget.subtask(sub), now: day);
    await sync.prepare();
    expect(packets.where((e) => e.$1 == b && e.$2.deleted), hasLength(1));
    peers.add(c);
    await sync.prepare();
    final baseline = packets.where((e) => e.$1 == c).map((e) => e.$2);
    expect(baseline.map((e) => e.kind), [
      'area',
      'plan',
      'subtask',
      'note',
      'day',
      'timer',
    ]);
    expect(
      baseline.where((e) => e.kind == 'note').single.values()['title'],
      'Live',
    );
    expect(baseline.any((e) => e.deleted), isFalse);
    final count = packets.length;
    await sync.prepare();
    expect(packets, hasLength(count));
    peers.remove(b);
    sync.pruneRevokedPeers();
    expect(sync.pendingFor(b), 0);
    expect(sync.pendingFor(c), 6);
  });

  test('Dirty marker participates in SQL rollback and survives exit before encryption', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-edits-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    final packets = <JournalRecord>[];
    JournalSync attach(JournalStore store) => store.openSync(
      profileId: profile,
      deviceId: a,
      peers: () => [b],
      seal: (_, _, bytes) async {
        packets.add(JournalRecord.decode(utf8.decode(bytes)));
        return Uint8List(40);
      },
    );
    final first = JournalStore.open(dir);
    final session = attach(first);
    await session.enable();
    db.execute("""
      CREATE TRIGGER reject_dirty BEFORE UPDATE ON sync_consent
      WHEN NEW.dirty != 0 BEGIN SELECT RAISE(ABORT,'disk full'); END
    """);
    expect(() => first.putArea(reading), throwsA(isA<SqliteException>()));
    expect(first.listAreas(), isNot(contains(reading)));
    db.execute('DROP TRIGGER reject_dirty');
    first.putArea(reading);
    session.close();
    first.close();
    expect(packets, isEmpty);
    final second = JournalStore.open(dir);
    addTearDown(second.close);
    final resumed = attach(second);
    addTearDown(resumed.close);
    expect(resumed.enabled, isTrue);
    await resumed.prepare();
    expect(packets.single.values()['name'], 'Reading');
    expect(resumed.pendingCount, 1);
    await resumed.disable();
    expect(second.hasSyncEnabled, isFalse);
    expect(second.listAreas(), contains(reading));
    second.putArea(reading.copyWith(name: 'Still local'));
    await resumed.prepare();
    expect(packets, hasLength(1));
    expect(resumed.pendingCount, 0);
  });

  test(
    'A changed dependency during sealing forces a fresh ordered batch',
    () async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final packets = <JournalRecord>[];
      late JournalSync sync;
      var injected = false;
      sync = store.openSync(
        profileId: profile,
        deviceId: a,
        peers: () => [b],
        seal: (_, _, bytes) async {
          final record = JournalRecord.decode(utf8.decode(bytes));
          if (!injected) {
            injected = true;
            final changed = record.edit(b, {'name': 'From B'});
            expect(
              await sync.receive(b, SyncChange.uuid(), changed.bytes()),
              isTrue,
            );
            store.putArea(reading.copyWith(name: 'From A'));
          } else {
            packets.add(record);
          }
          return Uint8List(40);
        },
      );
      addTearDown(sync.close);
      store.putArea(reading);
      store.addPlan(
        PlanDraft(title: 'Task', start: day, minutes: 345, areaId: reading.id),
      );
      await sync.enable();
      expect(packets, isEmpty);
      await sync.prepare();
      expect(packets.map((p) => p.kind), ['area', 'plan']);
      expect(packets.first.values()['name'], 'From A');
    },
  );
}
