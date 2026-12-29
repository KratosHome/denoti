import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _profile = 'ace9b7c8-b68d-457d-9122-17248335568c';
const _phone = 'e624381b-037e-435c-bacc-401ecf590970';
const _mac = '086ce72b-28b9-43d5-a469-e2551168ac6d';

class _Client {
  _Client(this.id, String peer, {Directory? directory})
    : store = directory == null
          ? JournalStore.memory()
          : JournalStore.open(directory) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [peer],
      seal: (target, op, bytes) async {
        expect(target, peer);
        if (offline) throw const SocketException('Offline');
        changes.add((op, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
  }

  bool offline = false;
  final String id;
  final JournalStore store;
  late final JournalSync sync;
  final changes = <(String, Uint8List)>[];

  Future<void> send(_Client other, {bool replay = false}) async {
    await sync.prepare();
    for (final (op, bytes) in changes) {
      expect(await other.sync.receive(id, op, bytes), isTrue);
      if (replay) expect(await other.sync.receive(id, op, bytes), isTrue);
    }
    changes.clear();
  }
}

void main() {
  final day = DateTime(2026, 12, 20);
  final next = DateTime(2026, 12, 21);
  late _Client phone, mac;
  setUp(() {
    phone = _Client(_phone, _mac);
    mac = _Client(_mac, _phone);
  });

  Future<void> enable() async {
    await phone.sync.enable();
    await mac.sync.enable();
  }

  Future<void> editBoth({
    bool titles = false,
    NoteLinks links = const NoteLinks(),
  }) async {
    final original = phone.store.saveNote(
      title: 'Title',
      body: 'First',
      links: links,
    );
    phone.store.setNotePinned(original.id, true);
    await enable();
    await phone.send(mac);
    for (final client in [phone, mac]) {
      final note = client.store.notes().single;
      final name = client == phone ? 'Phone' : 'Mac';
      client.store.saveNote(
        id: note.id,
        title: titles ? name : note.title,
        body: '**$name**',
        links: note.links,
      );
    }
    await mac.sync.prepare();
    await phone.send(mac);
    await mac.send(phone);
  }

  SyncNotePreview preview(_Client client, [String field = 'body']) => client
      .sync
      .previewNote(client.sync.conflicts.singleWhere((v) => v.field == field))!;

  test(
    'Legacy snapshots stay readable without a timestamp-only rewrite',
    () async {
      await enable();
      final record = SyncChange.uuid();
      final v4 = SyncChange.uuid();
      final legacy = JournalRecord(record, 'note', {
        for (final field in const {
          'title': 'Old',
          'body': 'Body',
          'pinned': '0',
          'areas': '[]',
          'tasks': '[]',
          'days': '[]',
          'deleted': '0',
        }.entries)
          field.key: [
            FieldRevision(v4, _phone, {_phone: 1}, field.value),
          ],
      });
      Future<void> receive(JournalRecord note) async {
        expect(
          await mac.sync.receive(_phone, SyncChange.uuid(), note.bytes()),
          isTrue,
        );
      }

      await receive(legacy);
      final initial = mac.store.notes().single;
      expect(initial.title, 'Old');
      await mac.sync.prepare();
      expect(mac.changes, isEmpty);
      final pinned = legacy.edit(_phone, {'pinned': '1'});
      await receive(pinned);
      expect(mac.store.notes().single.updatedAt, initial.updatedAt);

      final editedAt = DateTime.utc(2021, 1, 2).microsecondsSinceEpoch + 123987;
      final titled = pinned.edit(_phone, {
        'title': 'New',
      }, noteEditMicros: editedAt);
      await receive(titled);
      expect(
        mac.store.notes().single.updatedAt.microsecondsSinceEpoch,
        editedAt,
      );

      // A later edit from +99 has a v4 body and an unchanged, dated title.
      final id = SyncChange.uuid();
      final body = JournalRecord(record, 'note', {
        ...titled.heads,
        'body': [
          FieldRevision(id, _phone, {_phone: 2}, 'Older app'),
        ],
        'deleted': [
          FieldRevision(id, _phone, {_phone: 4}, '0'),
        ],
      });
      await receive(body);
      final after = mac.store.notes().single;
      expect(after.body, 'Older app');
      expect(after.updatedAt.microsecondsSinceEpoch, isNot(editedAt));
      await receive(body.edit(_phone, {'pinned': '0'}));
      expect(mac.store.notes().single.updatedAt, after.updatedAt);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test(
    'Manual merge changes only the reviewed field and survives replay',
    () async {
      await editBoth(titles: true, links: NoteLinks(days: [day]));
      final body = preview(phone);
      final title = preview(phone, 'title');
      const merged = '## Підсумок\n**Mac**\n**Phone** 🌿\n';
      await expectLater(
        phone.sync.mergeNote(body, 'bad\u0000'),
        throwsFormatException,
      );
      await phone.sync.mergeNote(body, merged);
      await expectLater(phone.sync.keepBothNotes(title), throwsStateError);
      await phone.send(mac, replay: true);
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts.single.field, 'title');
        expect(preview(client, 'title').body, merged);
      }
      await mac.sync.mergeNote(preview(mac, 'title'), 'Merged');
      await mac.send(phone, replay: true);
      expect(
        phone.store.notes().single.updatedAt,
        mac.store.notes().single.updatedAt,
      );
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts, isEmpty);
        final note = client.store.notes().single;
        expect(note.title, 'Merged');
        expect(note.body, merged);
        expect(note.pinned, isTrue);
        expect(note.links.days, [day]);
      }
    },
  );

  test(
    'Two offline keep-both decisions preserve paired text, links and privacy',
    () async {
      final plan = phone.store.addPlan(
        PlanDraft(
          title: 'Read',
          start: day,
          minutes: 900,
          rule: Recurrence(unit: RepeatUnit.day),
        ),
      );
      await editBoth(
        titles: true,
        links: NoteLinks(
          days: [day],
          areas: ['love', 'work'],
          tasks: [(planId: plan, day: next)],
        ),
      );
      final body = preview(phone);
      final title = preview(mac, 'title');
      expect(body.canKeepBoth, isTrue);
      expect(body.versions, title.versions);
      expect(body.versions, [
        (title: 'Mac', body: '**Mac**'),
        (title: 'Phone', body: '**Phone**'),
      ]);
      expect(body.links['days'], '["2026-12-20"]');
      expect(body.links['areas'], '["work"]');
      expect(body.links['tasks'], contains('2026-12-21'));
      expect(body.hasLocalRelationship, isTrue);
      expect(title.hasLocalRelationship, isFalse);
      await phone.sync.keepBothNotes(body);
      await mac.sync.keepBothNotes(title);
      await expectLater(phone.sync.keepBothNotes(body), throwsStateError);
      await phone.send(mac, replay: true);
      await mac.send(phone, replay: true);
      await phone.send(mac, replay: true);
      expect(
        {for (final n in phone.store.notes()) n.title: n.updatedAt},
        {for (final n in mac.store.notes()) n.title: n.updatedAt},
      );
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts, isEmpty);
        final notes = client.store.notes();
        expect(
          notes.map((n) => (title: n.title, body: n.body)),
          unorderedEquals(body.versions),
        );
        expect(notes.map((n) => n.id).toSet(), hasLength(2));
        for (final note in notes) {
          expect(note.pinned, isTrue);
          expect(note.links.days, [day]);
          expect(note.links.tasks.single.day, next);
          expect(
            note.links.areas,
            unorderedEquals(client == phone ? ['work', 'love'] : ['work']),
          );
        }
      }
    },
  );

  test(
    'Failure to prepare delivery cannot undo a confirmed note choice',
    () async {
      await editBoth();
      phone.offline = true;
      await phone.sync.keepBothNotes(preview(phone));
      expect(phone.sync.conflicts, isEmpty);
      expect(phone.store.notes(), hasLength(2));
      await expectLater(phone.sync.prepare(), throwsA(isA<SocketException>()));
      expect(phone.sync.pendingCount, greaterThan(0));
      phone.offline = false;
      await phone.send(mac, replay: true);
      expect(mac.sync.conflicts, isEmpty);
      expect(
        mac.store.notes().map((n) => n.body),
        unorderedEquals(['**Mac**', '**Phone**']),
      );
    },
  );

  test(
    'Out-of-order copy is reused when resolving the original offline',
    () async {
      await editBoth();
      final original = phone.sync.conflicts.single.recordId;
      final choice = preview(mac);
      await phone.sync.keepBothNotes(preview(phone));
      await phone.sync.prepare();
      final (op, bytes) = phone.changes.singleWhere((packet) {
        final record = JournalRecord.decode(utf8.decode(packet.$2));
        return record.kind == 'note' && record.id != original;
      });
      expect(await mac.sync.receive(_phone, op, bytes), isTrue);
      expect(mac.store.notes(), hasLength(2));
      await mac.sync.keepBothNotes(choice);
      expect(await mac.sync.receive(_phone, SyncChange.uuid(), bytes), isTrue);
      await phone.send(mac, replay: true);
      await mac.send(phone, replay: true);
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts, isEmpty);
        expect(
          client.store.notes().map((n) => n.body),
          unorderedEquals(['**Phone**', '**Mac**']),
        );
      }
    },
  );

  test(
    'Unsent changes to private and public links invalidate the preview',
    () async {
      await editBoth();
      final note = phone.store.notes().single;
      final initial = preview(phone);
      phone.store.setNoteArea(note.id, 'love', linked: true);
      await expectLater(phone.sync.keepBothNotes(initial), throwsStateError);
      final updated = preview(phone);
      expect(updated.hasLocalRelationship, isTrue);
      phone.store.setNoteDay(note.id, day, linked: true);
      await expectLater(phone.sync.mergeNote(updated, 'Old'), throwsStateError);
      expect(phone.sync.previewNote(phone.sync.conflicts.single), isNull);
      await phone.sync.prepare();
      expect(preview(phone).links['days'], '["2026-12-20"]');
      expect(phone.store.notes().single.body, note.body);
    },
  );

  test('A separate link conflict survives a manual merge and prevents unsafe copying', () async {
    await editBoth();
    phone.store.setNoteDay(phone.store.notes().single.id, day, linked: true);
    mac.store.setNoteDay(mac.store.notes().single.id, next, linked: true);
    await mac.sync.prepare();
    await phone.send(mac);
    await mac.send(phone);
    final choice = preview(phone);
    expect(choice.canKeepBoth, isFalse);
    await expectLater(phone.sync.keepBothNotes(choice), throwsStateError);
    await phone.sync.mergeNote(choice, 'Both');
    await phone.send(mac, replay: true);
    for (final client in [phone, mac]) {
      final note = client.store.notes().single;
      expect(note.body, 'Both');
      expect(note.links.days.single, client == phone ? day : next);
      expect(client.sync.conflicts.single.field, 'days');
    }
  });

  test(
    'Failed original update rolls back the new note, links and sync jobs',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-note-conflict-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone = _Client(_phone, _mac, directory: dir);
      await editBoth(
        links: NoteLinks(days: [day], areas: ['work']),
      );
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      final choice = preview(phone);
      final pending = phone.sync.pendingCount;
      db.execute("""
        CREATE TRIGGER reject_update BEFORE UPDATE ON notes
        BEGIN SELECT RAISE(ABORT, 'rollback'); END
      """);
      await expectLater(
        phone.sync.keepBothNotes(choice),
        throwsA(isA<SqliteException>()),
      );
      expect(phone.store.notes().single.body, choice.body);
      expect(phone.sync.pendingCount, pending);
      for (final table in ['note_areas', 'note_days']) {
        expect(db.select('SELECT * FROM $table'), hasLength(1));
      }
      expect(
        db.select("SELECT * FROM sync_items WHERE kind = 'note'"),
        hasLength(1),
      );
      db.execute('DROP TRIGGER reject_update');
      await phone.sync.keepBothNotes(choice);
      expect(phone.store.notes(), hasLength(2));
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('A remote edit, disabled category or different device rejects a prior decision', () async {
    await editBoth();
    final conflict = phone.sync.conflicts.single;
    final choice = preview(phone);
    await expectLater(mac.sync.keepBothNotes(choice), throwsStateError);
    final note = mac.store.notes().single;
    mac.store.saveNote(
      id: note.id,
      title: note.title,
      body: 'Revised',
      links: note.links,
    );
    await mac.send(phone);
    expect(phone.sync.previewNote(conflict), isNull);
    await expectLater(phone.sync.mergeNote(choice, 'Old'), throwsStateError);
    final fresh = preview(phone);
    expect(fresh.versions.map((v) => v.body), contains('Revised'));
    phone.sync.setCategories(
      SyncCategory.values.toSet()..remove(SyncCategory.notes),
    );
    expect(phone.sync.previewNote(conflict), isNull);
    await expectLater(phone.sync.keepBothNotes(fresh), throwsStateError);
    expect(phone.store.notes(), hasLength(1));
  });

  test(
    'Large restart reconciles offline edits, links and competing writers',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-archive-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = JournalStore.open(dir);
      addTearDown(store.close);
      final packets = <JournalRecord>[];
      JournalSync connect() => store.openSync(
        profileId: _profile,
        deviceId: _phone,
        peers: () => [_mac],
        seal: (_, _, bytes) async {
          packets.add(JournalRecord.decode(utf8.decode(bytes)));
          return Uint8List(40);
        },
      );
      final plan = store.addPlan(
        PlanDraft(title: 'Task', start: day, minutes: 480),
      );
      final links = NoteLinks(
        days: [day, next],
        tasks: [(planId: plan, day: null)],
        areas: ['work'],
      );
      final notes = [
        for (var i = 0; i < 520; i++)
          store.saveNote(title: 'Note $i', body: 'Saved', links: links),
      ];
      var sync = connect();
      addTearDown(() => sync.close());
      await sync.enable();
      final original = {
        for (final item in packets.where((item) => item.kind == 'note'))
          item.values()['title']: item.id,
      };
      expect(original, hasLength(notes.length));
      sync.close();
      packets.clear();

      void edit(JournalStore writer, int index, String body) {
        final note = notes[index];
        writer.saveNote(
          id: note.id,
          title: note.title,
          body: body,
          links: links,
        );
      }

      edit(store, 0, 'Offline');
      store.deleteNote(notes[1].id);
      store.saveNote(title: 'New', body: 'New offline note', links: links);
      sync = connect();
      final first = sync.prepare();
      expect(sync.prepare(), same(first));
      await first;
      expect(packets, hasLength(3));
      expect(packets.singleWhere((p) => p.deleted).id, original['Note 1']);
      final edited = packets.singleWhere((p) => p.id == original['Note 0']);
      expect(edited.values()['body'], 'Offline');
      expect(
        edited.heads['body']!.single.noteEditMicros,
        store.noteById(notes.first.id)!.updatedAt.microsecondsSinceEpoch,
      );
      expect(edited.values()['days'], '["2026-12-20","2026-12-21"]');
      expect(packets.any((p) => p.values()['title'] == 'New'), isTrue);
      packets.clear();
      sync.close();

      // No time gap is required. Both writes happen before the first await
      // returns, regardless of how far the background reader has progressed.
      final other = JournalStore.open(dir);
      addTearDown(other.close);
      sync = connect();
      final checking = sync.prepare();
      edit(store, 2, 'Local');
      edit(other, 3, 'External');
      await checking;
      expect(
        packets.map((p) => p.values()['body']),
        unorderedEquals(['Local', 'External']),
      );
      packets.clear();
      sync.close();

      // A different connection cannot trigger this connection's TEMP triggers.
      sync = connect();
      final external = sync.prepare();
      edit(other, 4, 'Other connection only');
      await external;
      expect(packets.single.values()['body'], 'Other connection only');
      packets.clear();
      sync.close();

      sync = connect();
      final cancelled = sync.prepare();
      sync.close();
      await cancelled;
      expect(packets, isEmpty);

      sync = connect();
      final old = sync.prepare();
      await sync.disable();
      edit(store, 5, 'After re-enabling');
      await sync.enable();
      await old;
      expect(
        packets.where(
          (record) => record.values()['body'] == 'After re-enabling',
        ),
        hasLength(1),
      );
      packets.clear();
      await sync.prepare();
      expect(packets, isEmpty);
    },
  );

  test('Restart distinguishes a note and a plan with the same local ID and sends only offline changes', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-sync-restart-');
    addTearDown(() => dir.deleteSync(recursive: true));

    Future<List<JournalRecord>> restart({bool enroll = false}) async {
      final packets = <JournalRecord>[];
      final store = JournalStore.open(dir);
      final sync = store.openSync(
        profileId: _profile,
        deviceId: _phone,
        peers: () => [_mac],
        seal: (_, _, bytes) async {
          packets.add(JournalRecord.decode(utf8.decode(bytes)));
          return Uint8List(40);
        },
      );
      try {
        if (enroll) await sync.enable();
        expect(sync.enabled, isTrue);
        await sync.prepare();
        return packets;
      } finally {
        sync.close();
        store.close();
      }
    }

    final seed = JournalStore.open(dir);
    final plan = seed.addPlan(
      PlanDraft(title: 'Task', start: day, minutes: 480),
    );
    final note = seed.saveNote(
      title: 'Note',
      body: 'Before',
      links: const NoteLinks(),
    );
    seed.save(day, (mood: 3, note: 'Unchanged'));
    seed.close();
    expect(note.id, plan);
    final initial = await restart(enroll: true);
    expect(
      initial.map((r) => r.kind),
      unorderedEquals(['note', 'plan', 'day']),
    );
    final original = initial.singleWhere((r) => r.kind == 'note');
    final task = initial.singleWhere((r) => r.kind == 'plan');
    expect(original.id, isNot(task.id));
    expect(await restart(), isEmpty);

    final offline = JournalStore.open(dir);
    offline.saveNote(
      id: note.id,
      title: note.title,
      body: 'After',
      links: note.links,
    );
    offline.removePlan(offline.plansBetween(day, day).single, onlyThis: false);
    offline.close();

    final changes = await restart();
    expect(
      changes.map((r) => (r.kind, r.id, r.deleted)),
      unorderedEquals([('note', original.id, false), ('plan', task.id, true)]),
    );
    final edited = changes.singleWhere((r) => r.kind == 'note');
    expect(edited.values()['body'], 'After');
    expect(
      edited.heads['title']!.single.id,
      original.heads['title']!.single.id,
    );
    expect(await restart(), isEmpty);
  });

  test(
    'Legacy peers receive area descriptions without daily answers or goals',
    () async {
      const field = AreaField(
        id: 'topic',
        name: 'LOCAL_FIELD',
        kind: AreaFieldKind.text,
      );
      const entries = {
        'reading': AreaEntry(
          scale: AreaScale.points,
          rating: 4,
          note: 'LOCAL_NOTE',
          answers: [AreaAnswer(field: field, value: 'LOCAL_ANSWER')],
        ),
        'sport': AreaEntry(scale: AreaScale.faces, walk: true, duration: 30),
      };
      phone.store
        ..putArea(
          const Area(
            id: 'reading',
            name: 'Reading',
            scale: AreaScale.points,
            fields: [field],
          ),
        )
        ..saveWeeklyGoal(
          day,
          const GoalRule(
            name: 'LOCAL_GOAL',
            areaId: 'sport',
            target: 1,
            minimum: 20,
          ),
        )
        ..saveDay(day, (mood: null, note: ''), entries);
      expect(phone.store.setAreaClosed('reading', day, true, now: day), isTrue);
      expect(phone.store.weeklyGoals(day).single.complete, isTrue);
      expect(phone.store.readAreasBetween(day, day)[day], entries);

      await enable();
      await phone.sync.prepare();
      final payload = utf8.decode(phone.changes.single.$2);
      expect(JournalRecord.decode(payload).kind, 'area');
      expect(payload, isNot(contains('LOCAL_')));
      await phone.send(mac, replay: true);
      final area = mac.store.listAreas().singleWhere(
        (a) => a.name == 'Reading',
      );
      expect(area.fields, isEmpty);
      expect(mac.store.isAreaClosed(area.id, day), isFalse);
      expect(mac.store.weeklyGoals(day), isEmpty);
      expect(mac.store.readBetween(day, day), isEmpty);
      expect(mac.store.readAreasBetween(day, day), isEmpty);

      const saved = (mood: null, note: 'Shared daily text');
      phone.store.saveDay(day, saved, entries);
      await phone.send(mac);
      expect(mac.store.readBetween(day, day), {day: saved});
      expect(mac.store.readAreasBetween(day, day), isEmpty);
      phone.store.saveDay(day, saved, {'sport': entries['sport']!});
      await phone.sync.prepare();
      expect(phone.changes, isEmpty);
    },
  );

  test('Legacy peers receive no alarms, reminders or preferences', () async {
    final once = Recurrence(unit: RepeatUnit.once);
    phone.store
      ..setThemeKey('moon')
      ..setLanguage('uk')
      ..setJournalReminder(
        const JournalReminder(morning: true),
        sound: 'system',
      )
      ..addAlarm(
        AlarmDraft(title: 'Alarm', start: day, minutes: 420, rule: once),
      )
      ..addReminder(
        ReminderDraft(title: 'Break', start: day, times: [500], rule: once),
      );
    expect(phone.store.themeKey, 'moon');
    expect(phone.store.language, 'uk');
    expect(phone.store.journalReminder.enabled, isTrue);
    expect(phone.store.alarms(), hasLength(1));
    expect(phone.store.reminders(), hasLength(1));
    await enable();
    await phone.sync.prepare();
    expect(phone.changes, isEmpty);
    phone.store.save(day, (mood: 4, note: ''));
    await phone.send(mac);
    expect(mac.store.readBetween(day, day)[day]?.mood, 4);
    expect(mac.store.themeKey, isNull);
    expect(mac.store.language, isNull);
    expect(mac.store.journalReminder.enabled, isFalse);
    expect(mac.store.alarms(), isEmpty);
    expect(mac.store.reminders(), isEmpty);
  });

  test(
    'Console totals exclude journal content and count a replay once',
    () async {
      const secret = 'private text not for logs';
      phone.store.saveNote(
        title: secret,
        body: secret,
        links: const NoteLinks(),
      );
      expect(mac.sync.diagnosticCounts.received, 0);
      await enable();
      expect(mac.sync.diagnosticCounts.live.values, everyElement(0));
      await phone.send(mac, replay: true);
      final counts = mac.sync.diagnosticCounts;
      expect(counts.received, 1);
      expect(counts.live['note'], 1);
      expect(counts.live.keys, orderedEquals(journalFields.keys));
      expect(counts.conflicts, 0);
      for (final value in [secret, _profile, _phone, _mac]) {
        expect(counts.toString(), isNot(contains(value)));
      }
    },
  );

  test('First transfer maps note links to the receiving journal and preserves local-only links', () async {
    final existing = mac.store.saveNote(
      title: 'Mac',
      body: 'Local',
      links: const NoteLinks(),
    );
    final occupied = mac.store.addPlan(
      PlanDraft(title: 'Other', start: day, minutes: 90),
    );
    phone.store.putArea(
      const Area(id: 'reader', name: 'Reading', scale: AreaScale.points),
    );
    final plan = phone.store.addPlan(
      PlanDraft(
        title: 'Read',
        start: day,
        minutes: 900,
        areaId: 'reader',
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    const body = '## Heading\r\n- [ ] First\n- [x] Другий 🌿\n';
    final original = phone.store.saveNote(
      title: 'Books',
      body: body,
      links: NoteLinks(
        days: [next, day],
        areas: ['reader', 'work', 'love'],
        tasks: [(planId: plan, day: next), (planId: plan, day: null)],
      ),
    );
    phone.store.setNotePinned(original.id, true);
    await enable();
    await phone.send(mac, replay: true);

    final received = mac.store.notes(query: 'Books').single;
    expect(received.id, isNot(existing.id));
    expect(received.body, body);
    expect(received.pinned, isTrue);
    expect(received.links.days, unorderedEquals([day, next]));
    final area = mac.store.listAreas().singleWhere((a) => a.name == 'Reading');
    expect(received.links.areas, unorderedEquals([area.id, 'work']));
    final linked = mac.store
        .plansBetween(day, day)
        .singleWhere((item) => item.plan.title == 'Read');
    expect(linked.id, isNot(occupied));
    expect(
      received.links.tasks,
      unorderedEquals([
        (planId: linked.id, day: next),
        (planId: linked.id, day: null),
      ]),
    );
    expect(mac.store.noteById(existing.id)!.body, 'Local');
    mac.store.setNoteDay(received.id, next, linked: false);
    mac.store.setNoteArea(received.id, 'work', linked: false);
    mac.store.setNoteTask(received.id, (
      planId: linked.id,
      day: next,
    ), linked: false);
    mac.store.setNotePinned(received.id, false);
    await mac.send(phone);
    final updated = phone.store.noteById(original.id)!;
    expect(updated.pinned, isFalse);
    expect(updated.links.days, [day]);
    expect(updated.links.areas, unorderedEquals(['reader', 'love']));
    expect(updated.links.tasks, [(planId: plan, day: null)]);
    expect(phone.sync.conflicts, isEmpty);
    phone.store.deleteNote(original.id);
    await phone.send(mac);
    expect(mac.store.noteById(received.id), isNull);
    expect(mac.store.noteById(existing.id)!.body, 'Local');
  });

  test('Independent title and Markdown edits converge without overwriting either field', () async {
    await enable();
    final initial = phone.store.saveNote(
      title: 'Before',
      body: 'First',
      links: const NoteLinks(),
    );
    await phone.send(mac);
    final copy = mac.store.notes().single;
    final title = phone.store.saveNote(
      id: initial.id,
      title: 'After',
      body: initial.body,
      links: initial.links,
    );
    final body = mac.store.saveNote(
      id: copy.id,
      title: copy.title,
      body: '**Edited**',
      links: copy.links,
    );
    await mac.sync.prepare();
    await phone.send(mac, replay: true);
    await mac.send(phone, replay: true);
    final expected = title.updatedAt.isAfter(body.updatedAt)
        ? title.updatedAt
        : body.updatedAt;
    for (final client in [phone, mac]) {
      final note = client.store.notes().single;
      expect(note.updatedAt, expected);
      expect(note.title, 'After');
      expect(note.body, '**Edited**');
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test(
    'Large utf8 Markdown survives packet boundaries and duplicate delivery',
    () async {
      await enable();
      final body = '🌱 Замітка *для читання*\n' * 5000;
      expect(utf8.encode(body).length, greaterThan(200000));
      phone.store.saveNote(title: '', body: body, links: const NoteLinks());
      await phone.send(mac, replay: true);
      expect(mac.store.notes().single.body, body);
    },
  );

  test(
    'Only the saved mood and text travel, including clearing mood',
    () async {
      const saved = (mood: 5, note: 'Visible');
      const draft = DaySnapshot(entry: (mood: 1, note: 'DRAFT_SEND_NEVER'));
      const private = TrackDay(count: 999, flow: 2, feeling: 3, pain: true);
      const sport = AreaEntry(
        scale: AreaScale.faces,
        note: 'PRIVATE_AREA',
        rating: 4,
        duration: 35,
      );
      final voice = DayAttachment.create(
        AttachmentKind.voice,
        utf8.encode('LOCAL_AUDIO'),
      );
      final ink = DayAttachment.create(
        AttachmentKind.ink,
        utf8.encode('LOCAL_DRAWING'),
      );
      phone.store
        ..setProtectionRequired(true)
        ..saveDay(
          day,
          saved,
          {'sport': sport},
          tracking: private,
          attachments: [voice],
        )
        ..writeDraft(day, draft)
        ..saveDay(
          next,
          (mood: null, note: ''),
          {},
          tracking: private,
          attachments: [ink],
        );
      await enable();
      await phone.sync.prepare();
      final plaintext = phone.changes
          .map((p) => utf8.decode(p.$2, allowMalformed: true))
          .join();
      for (final text in [
        'DRAFT_SEND_NEVER',
        'PRIVATE_AREA',
        'LOCAL_AUDIO',
        'LOCAL_DRAWING',
        voice.id,
        ink.id,
        '2026-12-21',
      ]) {
        expect(plaintext, isNot(contains(text)));
      }
      await phone.send(mac, replay: true);
      expect(mac.store.readBetween(day, next), {day: saved});
      expect(mac.store.readAreasBetween(day, next), isEmpty);
      expect(mac.store.readTracking(day, next), isEmpty);
      expect(mac.store.readAttachments(day, next), isEmpty);
      expect(mac.store.readDraft(day), isNull);
      expect(mac.store.requiresProtection, isFalse);
      mac.store.save(day, (mood: null, note: 'Revised'));
      await mac.send(phone);
      expect(phone.store.readBetween(day, day)[day], (
        mood: null,
        note: 'Revised',
      ));
      expect(phone.store.readDraft(day)!.sameAs(draft), isTrue);
      expect(phone.store.readAreasBetween(day, day)[day], {'sport': sport});
      expect(phone.store.readTracking(day, day)[day], private);
      final attachment = phone.store.readAttachments(day, day)[day]!.single;
      expect(
        phone.store.attachmentBytes(attachment),
        utf8.encode('LOCAL_AUDIO'),
      );
    },
  );

  for (final phoneFirst in [true, false]) {
    final sender = phoneFirst ? 'phone' : 'Mac';
    test(
      'First sync from $sender merges two populated journals on replay',
      () async {
        final date = DateTime(2026, 12, 25);
        final journals = [(phone, 'Phone'), (mac, 'Mac')];
        for (final (client, label) in journals) {
          client.store
            ..saveDay(
              date,
              (mood: 4, note: 'Day $label'),
              {
                'sport': AreaEntry(
                  scale: AreaScale.faces,
                  note: 'Local $label',
                ),
              },
            )
            ..saveNote(
              title: 'Shared title',
              body: 'Note $label',
              links: NoteLinks(days: [date]),
            )
            ..addPlan(
              PlanDraft(title: 'Task $label', start: date, minutes: 90),
            );
        }

        await enable();
        final (first, second) = phoneFirst ? (phone, mac) : (mac, phone);
        await first.send(second, replay: true);
        await second.send(first, replay: true);

        for (final (client, label) in journals) {
          expect(
            client.store.notes(day: date).map((note) => note.body),
            unorderedEquals(['Note Phone', 'Note Mac']),
          );
          expect(
            client.store
                .plansBetween(date, date)
                .map((item) => item.plan.title),
            unorderedEquals(['Task Phone', 'Task Mac']),
          );
          expect(
            client.store.readAreasBetween(date, date)[date]!['sport']!.note,
            'Local $label',
          );
          final conflict = client.sync.conflicts.single;
          expect(conflict.field, 'note');
          expect(
            conflict.variants.map((variant) => variant.value),
            unorderedEquals(['Day Phone', 'Day Mac']),
          );
        }
      },
    );
  }

  test('Only inherited day fields follow incoming edits and deletions in a local draft', () async {
    await enable();
    phone.store.save(day, (mood: null, note: 'Title'));
    await phone.send(mac);
    const draft = DaySnapshot(
      entry: (mood: 1, note: 'Title'),
      areas: {'sport': AreaEntry(scale: AreaScale.faces, duration: 1441)},
      tracking: TrackDay(count: 2),
    );
    mac.store.writeDraft(day, draft);
    phone.store.save(day, (mood: 5, note: 'Updated'));
    await phone.send(mac, replay: true);
    expect(mac.store.readBetween(day, day)[day], (mood: 5, note: 'Updated'));
    expect(
      mac.store
          .readDraft(day)!
          .sameAs(draft.copyWith(entry: (mood: 1, note: 'Updated'))),
      isTrue,
    );
    phone.store.deleteDay(day);
    await phone.send(mac, replay: true);
    expect(mac.store.readBetween(day, day), isEmpty);
    expect(
      mac.store
          .readDraft(day)!
          .sameAs(draft.copyWith(entry: (mood: 1, note: ''))),
      isTrue,
    );
    await mac.sync.prepare();
    expect(mac.changes, isEmpty);
    expect(phone.store.readDraft(day), isNull);
  });

  test(
    'Two offline edits to the same calendar text retain both versions',
    () async {
      await enable();
      phone.store.save(day, (mood: 4, note: 'Початок'));
      await phone.send(mac);
      phone.store.save(day, (mood: 5, note: 'З телефона'));
      phone.store.writeDraft(
        day,
        const DaySnapshot(entry: (mood: 2, note: 'З телефона')),
      );
      mac.store.save(day, (mood: 4, note: 'З комп’ютера'));
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      for (final client in [phone, mac]) {
        expect(client.store.readBetween(day, day).values.single.mood, 5);
        final conflict = client.sync.conflicts.single;
        expect(conflict.field, 'note');
        expect(
          conflict.variants.map((v) => v.value),
          unorderedEquals(['З телефона', 'З комп’ютера']),
        );
      }
      final conflict = phone.sync.conflicts.single;
      final selected = conflict.variants.singleWhere((v) => v.deviceId == _mac);
      await phone.sync.resolve(conflict, selected.operationId);
      await phone.send(mac, replay: true);
      expect(phone.store.readDraft(day)!.entry, (
        mood: 2,
        note: 'З комп’ютера',
      ));
      expect(mac.store.readDraft(day), isNull);
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts, isEmpty);
        expect(client.store.readBetween(day, day)[day], (
          mood: 5,
          note: 'З комп’ютера',
        ));
      }
    },
  );

  test(
    'Malformed note changes do not replace or remove a valid note',
    () async {
      await enable();
      final valid = JournalRecord(SyncChange.uuid(), 'note', {}).edit(_phone, {
        'title': 'Keep',
        'body': 'Text',
        'pinned': '1',
        'areas': '["work"]',
        'days': '["2026-12-20"]',
        'tasks': '[]',
      });
      expect(
        await mac.sync.receive(_phone, SyncChange.uuid(), valid.bytes()),
        isTrue,
      );
      for (final patch in [
        {'areas': '["cycle"]'},
        {'areas': '["love"]'},
        {'areas': '["work","work"]'},
        {'days': '["2026-02-31"]'},
        {'days': '["2026-12-21","2026-12-20"]'},
        {'tasks': '[["1",null]]'},
        {'body': 'bad\u0000'},
        {'pinned': 'yes'},
      ]) {
        for (final deleted in [false, true]) {
          final bad = valid.edit(_phone, patch, deleted: deleted);
          expect(
            await mac.sync.receive(_phone, SyncChange.uuid(), bad.bytes()),
            isFalse,
          );
          final note = mac.store.notes().single;
          expect(note.body, 'Text');
          expect(note.links.areas, ['work']);
          expect(note.links.days, [day]);
        }
      }
      final remove = valid.edit(_phone, {}, deleted: true);
      expect(
        await mac.sync.receive(_phone, SyncChange.uuid(), remove.bytes()),
        isTrue,
      );
      expect(mac.store.notes(), isEmpty);
    },
  );

  for (final separate in [false, true]) {
    test(
      'Choosing both empty day fields on ${separate ? "two devices" : "one device"} keeps drafts and clears the shared entry',
      () async {
        await enable();
        phone.store.save(day, (mood: 4, note: 'Initial'));
        await phone.send(mac);
        phone.store.save(day, (mood: null, note: 'Initial'));
        mac.store.save(day, (mood: 4, note: ''));
        await mac.sync.prepare();
        await phone.send(mac);
        await mac.send(phone);
        const draft = DaySnapshot(entry: (mood: 3, note: 'Unfinished'));
        mac.store.writeDraft(day, draft);
        for (final client in [phone, mac]) {
          expect(
            client.sync.conflicts.map((c) => c.field),
            unorderedEquals(['mood', 'note']),
          );
        }
        Future<void> clear(_Client client, String field) async {
          final choice = client.sync.conflicts.singleWhere(
            (c) => c.field == field,
          );
          final empty = choice.variants.singleWhere(
            (v) => (v.value ?? '').isEmpty,
          );
          await client.sync.resolve(choice, empty.operationId);
        }

        await clear(phone, 'mood');
        expect(phone.store.readBetween(day, day)[day]?.note, 'Initial');
        await clear(separate ? mac : phone, 'note');
        await phone.send(mac, replay: true);
        await mac.send(phone, replay: true);
        await phone.send(mac, replay: true);
        for (final client in [phone, mac]) {
          expect(client.sync.conflicts, isEmpty);
          expect(client.store.readBetween(day, day), isEmpty);
        }
        expect(mac.store.readDraft(day)!.sameAs(draft), isTrue);
        expect(phone.store.readDraft(day), isNull);
        phone.store.save(day, (mood: 5, note: 'New entry'));
        await phone.send(mac, replay: true);
        expect(mac.store.readBetween(day, day)[day], (
          mood: 5,
          note: 'New entry',
        ));
        expect(mac.store.readDraft(day)!.sameAs(draft), isTrue);
        expect(mac.sync.conflicts, isEmpty);
      },
    );
  }

  test('Invalid live days and tombstones leave saved data and attachments untouched', () async {
    await enable();
    final valid = JournalRecord(
      journalId(_profile, 'day', '2026-12-20'),
      'day',
      {},
    ).edit(_phone, {'day': '2026-12-20', 'mood': '4', 'note': 'Saved'});
    expect(
      await mac.sync.receive(_phone, SyncChange.uuid(), valid.bytes()),
      isTrue,
    );
    final clip = DayAttachment.create(
      AttachmentKind.voice,
      Uint8List.fromList([5, 7]),
    );
    mac.store.saveDay(day, (mood: 4, note: 'Saved'), {}, attachments: [clip]);
    final empty = valid.edit(_phone, {'mood': null, 'note': ' '});
    expect(
      await mac.sync.receive(_phone, SyncChange.uuid(), empty.bytes()),
      isFalse,
    );
    for (final patch in <JournalFields>[
      {'day': null},
      {'day': '2026-12-21'},
      {'mood': '10'},
      {'note': null},
    ]) {
      final bad = valid.edit(_phone, patch, deleted: true);
      expect(
        await mac.sync.receive(_phone, SyncChange.uuid(), bad.bytes()),
        isFalse,
      );
      expect(mac.store.readBetween(day, day)[day], (mood: 4, note: 'Saved'));
      final media = mac.store.readAttachments(day, day)[day]!.single;
      expect(mac.store.attachmentBytes(media), [5, 7]);
    }
  });

  for (final action in ['skip', 'remove', 'collapse', 'move']) {
    test(
      'A concurrent series $action preserves the note and surviving links',
      () async {
        await enable();
        final plan = phone.store.addPlan(
          PlanDraft(
            title: 'Daily',
            start: day,
            minutes: 540,
            rule: Recurrence(unit: RepeatUnit.day),
          ),
        );
        await phone.send(mac);
        final remote = mac.store.plansBetween(day, day).single.id;
        mac.store.saveNote(
          title: 'From Mac',
          body: 'Keep this note',
          links: NoteLinks(
            days: [day],
            areas: ['work'],
            tasks: [
              (planId: remote, day: null),
              (planId: remote, day: day),
              (planId: remote, day: next),
            ],
          ),
        );
        await mac.sync.prepare();
        final occurrences = phone.store.plansBetween(day, next);
        switch (action) {
          case 'skip':
            phone.store.setPlanDone(occurrences.first, true);
            phone.store.removePlan(occurrences.last, onlyThis: true);
          case 'remove':
            phone.store.removePlan(occurrences.first, onlyThis: false);
          case 'collapse':
          case 'move':
            phone.store.updatePlan(
              occurrences.first,
              PlanDraft(
                title: 'Once',
                start: action == 'collapse' ? day : DateTime(2026, 12, 22),
                minutes: 540,
              ),
              onlyThis: false,
            );
        }
        await phone.sync.prepare();
        await mac.send(phone, replay: true);
        await phone.send(mac, replay: true);
        await mac.send(phone);
        for (final client in [phone, mac]) {
          final note = client.store.notes().single;
          expect(note.body, 'Keep this note');
          expect(note.links.days, [day]);
          expect(note.links.areas, ['work']);
          final id = client == phone ? plan : remote;
          expect(
            note.links.tasks,
            unorderedEquals(<NoteTaskLink>[
              if (action != 'remove') (planId: id, day: null),
              if (action == 'skip') (planId: id, day: day),
            ]),
          );
          expect(client.sync.conflicts, isEmpty);
        }
      },
    );
  }

  test('A day tombstone preserves drafts, private state, media and local area values', () async {
    await enable();
    phone.store.save(day, (mood: 3, note: 'First'));
    phone.store.save(next, (mood: 5, note: 'Remove'));
    await phone.send(mac);
    const private = TrackDay(count: 4, flow: 1, tired: true);
    const area = AreaEntry(scale: AreaScale.points, note: 'Local only');
    const draft = DaySnapshot(entry: (mood: 1, note: 'Not yet saved'));
    final drawing = DayAttachment.create(
      AttachmentKind.ink,
      Uint8List.fromList([1, 2, 3]),
    );
    mac.store.saveDay(
      day,
      (mood: 3, note: 'First'),
      {'work': area},
      tracking: private,
      attachments: [drawing],
    );
    mac.store.writeDraft(day, draft);
    mac.store.writeDraft(next, draft);
    await mac.sync.prepare();
    phone.store.deleteDay(day);
    phone.store.deleteDay(next);
    await phone.send(mac, replay: true);
    expect(mac.store.readBetween(day, next), {day: (mood: null, note: '')});
    expect(mac.store.readTracking(day, next)[day], private);
    expect(mac.store.readAreasBetween(day, next)[day], {'work': area});
    final media = mac.store.readAttachments(day, day)[day]!.single;
    expect(mac.store.attachmentBytes(media), [1, 2, 3]);
    expect(mac.store.readDraft(day)!.sameAs(draft), isTrue);
    expect(mac.store.readDraft(next)!.sameAs(draft), isTrue);
  });
}
