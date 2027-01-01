import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

class AreasClient {
  AreasClient(
    this.id,
    String peer, {
    bool Function(String)? supported,
    JournalStore? journal,
  }) : store = journal ?? JournalStore.memory() {
    sync = store.openSync(
      profileId: profile,
      deviceId: id,
      peers: () => [peer],
      supportsAreaEntries: supported ?? (_) => true,
      supportsAttachments: (_) => true,
      seal: (target, op, bytes) async {
        expect(target, peer);
        changes.add((op, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(close);
  }

  bool _closed = false;
  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    store.close();
  }

  static final profile = SyncChange.uuid();
  final String id;
  final JournalStore store;
  late final JournalSync sync;
  final changes = <(String, Uint8List)>[];
  Iterable<JournalRecord> get records =>
      changes.map((p) => JournalRecord.decode(utf8.decode(p.$2)));

  Future<void> send(AreasClient other, {bool replay = false}) async {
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
  const blank = (mood: null, note: '');
  const sport = AreaEntry(
    scale: AreaScale.faces,
    note: 'Walk',
    rating: 4,
    duration: 30,
    walk: true,
  );
  const pages = AreaField(
    id: 'pages',
    name: 'Сторінки',
    kind: AreaFieldKind.number,
    unit: 'стор.',
  );
  late AreasClient phone, mac;

  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    phone = AreasClient(a, b);
    mac = AreasClient(b, a);
  });

  Future<void> enable() async {
    await phone.sync.enable();
    await mac.sync.enable();
  }

  Map<String, AreaEntry> entries(AreasClient peer) =>
      peer.store.readAreasBetween(day, day)[day] ?? {};

  Future<void> shareSport() async {
    phone.store.saveDay(day, blank, {'sport': sport});
    await enable();
    await phone.send(mac);
  }

  test(
    'Correcting an invalid number after restart keeps received notes',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-area-draft-');
      addTearDown(() => dir.deleteSync(recursive: true));
      mac = AreasClient(mac.id, phone.id, journal: JournalStore.open(dir));
      await shareSport();
      mac.store.writeDraft(
        day,
        DaySnapshot(
          entry: (mood: null, note: 'Local day'),
          areas: {'sport': sport.copyWith(duration: 1441)},
        ),
      );
      final changed = sport.copyWith(note: 'New text', rating: 2);
      const work = AreaEntry(scale: AreaScale.points, note: 'Work');
      phone.store.saveDay(day, blank, {'sport': changed, 'work': work});
      await phone.send(mac, replay: true);
      mac.close();
      mac = AreasClient(mac.id, phone.id, journal: JournalStore.open(dir));
      final draft = mac.store.readDraft(day)!;
      expect(draft.entry.note, 'Local day');
      expect(draft.valid, isFalse);
      expect(draft.areas, {
        'sport': changed.copyWith(duration: 1441),
        'work': work,
      });
      expect(entries(mac), {'sport': changed, 'work': work});
      mac.store.saveDay(day, draft.entry, {
        ...draft.areas,
        'sport': draft.areas['sport']!.copyWith(duration: 40),
      });
      await mac.send(phone);
      expect(entries(phone), {
        'sport': changed.copyWith(duration: 40),
        'work': work,
      });
      expect(mac.store.readDraft(day), isNull);
    },
  );

  test('Draft edits survive updates and deletion without reviving inherited fields', () async {
    await shareSport();
    final local = sport.copyWith(duration: 1441, note: 'Local text');
    mac.store.writeDraft(day, DaySnapshot(areas: {'sport': local}));
    phone.store.saveDay(day, blank, {
      'sport': sport.copyWith(note: 'Remote text', rating: 1),
    });
    await phone.send(mac);
    expect(mac.store.readDraft(day)!.areas['sport'], local.copyWith(rating: 1));
    phone.store.deleteDay(day);
    await phone.send(mac, replay: true);
    expect(entries(mac), isEmpty);
    expect(
      mac.store.readDraft(day)!.areas['sport'],
      local.copyWith(rating: null, walk: false),
    );
  });

  test(
    'Clearing the last local field keeps an unrelated incoming note',
    () async {
      const start = AreaEntry(scale: AreaScale.points, rating: 4);
      phone.store.saveDay(day, blank, {'work': start});
      await enable();
      await phone.send(mac);
      mac.store.writeDraft(
        day,
        DaySnapshot(areas: {'sport': sport.copyWith(duration: 1441)}),
      );
      phone.store.saveDay(day, blank, {'work': start.copyWith(note: 'New')});
      await phone.send(mac);
      expect(
        mac.store.readDraft(day)!.areas['work'],
        start.copyWith(note: 'New', rating: null),
      );
    },
  );

  test('A pending numeric answer does not replace other incoming answers', () {
    const hours = AreaField(id: 'focus', name: '', kind: AreaFieldKind.number);
    const calls = AreaField(
      id: 'meetings',
      name: '',
      kind: AreaFieldKind.number,
    );
    const invalid = AreaAnswer(field: hours, value: '25');
    const received = AreaAnswer(field: calls, value: '3');
    const work = AreaEntry(scale: AreaScale.points, note: 'Before');
    final local = work.copyWith(answers: [invalid]);
    final incoming = work.copyWith(note: 'New', answers: [received]);
    final result = mergeAreaEdits({'work': local}, {'work': work}, {
      'work': incoming,
    })['work']!;
    expect(result.note, 'New');
    expect(result.answers, unorderedEquals([invalid, received]));
    expect(result.validAnswers, isFalse);
  });

  test(
    'Refreshing a draft area retains links to incoming attachments',
    () async {
      await shareSport();
      phone.sync.setAttachmentsEnabled(true);
      mac.sync.setAttachmentsEnabled(true);
      mac.store.writeDraft(
        day,
        DaySnapshot(areas: {'sport': sport.copyWith(duration: 1441)}),
      );
      final ink = DayAttachment.create(
        AttachmentKind.ink,
        Uint8List.fromList([1, 2, 3]),
      );
      phone.store.saveDay(day, blank, {'sport': sport}, attachments: [ink]);
      await phone.send(mac);
      final received = mac.store.readAttachments(day, day)[day]!.single;
      phone.store.saveDay(day, blank, {
        'sport': sport.copyWith(note: 'New text'),
      });
      await phone.send(mac);
      final draft = mac.store.readDrafts(day, day, forEditing: true)[day]!;
      expect(draft.areas['sport']!.note, 'New text');
      expect(draft.attachments.single, received);
      expect(mac.store.readDraft(day)!.attachments, isEmpty);
    },
  );

  test(
    'Area-only days preserve archived answers and count towards a local goal',
    () async {
      const topic = AreaField(
        id: 'topic',
        name: 'Тема',
        kind: AreaFieldKind.text,
      );
      const done = AreaField(
        id: 'done',
        name: 'Готово?',
        kind: AreaFieldKind.yesNo,
      );
      const area = Area(
        id: 'book',
        name: 'Читання',
        scale: AreaScale.points,
        fields: [pages, topic, done],
      );
      const old = AreaEntry(
        scale: AreaScale.faces,
        rating: 3,
        metric: 0,
        field: 'Глави',
        unit: 'шт.',
        answers: [
          AreaAnswer(field: pages, value: '12'),
          AreaAnswer(field: topic, value: '  Назва\nтеми 🌙'),
          AreaAnswer(field: done, value: 'no'),
        ],
      );
      const sleep = AreaEntry(scale: AreaScale.faces, duration: 8);
      phone.store
        ..putArea(area)
        ..saveDay(day, blank, {'book': old, 'sport': sport, 'sleep': sleep})
        ..removeArea('book');
      mac.store.saveWeeklyGoal(
        day,
        const GoalRule(name: 'Walk', areaId: 'sport', target: 1, minimum: 20),
      );
      await enable();
      expect(phone.records.map((r) => r.kind), isNot(contains('day')));
      await phone.send(mac, replay: true);
      final copy = mac.store.historyAreas().singleWhere(
        (a) => a.name == area.name,
      );
      expect(copy.id, isNot(area.id));
      expect(copy.fields, area.fields);
      expect(mac.store.listAreas(), isNot(contains(copy)));
      expect(mac.store.readBetween(day, day), {day: blank});
      expect(entries(mac), {copy.id: old, 'sport': sport, 'sleep': sleep});
      expect(mac.store.weeklyGoals(day).single.complete, isTrue);
      expect(mac.store.goalReward, isNotNull);
      mac.store
        ..restoreArea(copy.id)
        ..putArea(copy.copyWith(fields: []));
      await mac.send(phone);
      expect(
        phone.store.listAreas().singleWhere((a) => a.id == 'book').fields,
        isEmpty,
      );
      expect(entries(phone)['book'], old);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('Explicitly disabled built-in fields survive reopening and restoring defaults', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-area-fields-');
    addTearDown(() => dir.deleteSync(recursive: true));
    mac = AreasClient(mac.id, phone.id, journal: JournalStore.open(dir));
    const work = Area(id: 'work', scale: AreaScale.points);
    phone.store.putArea(work.copyWith(fields: []));
    await enable();
    await phone.send(mac);
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    Area current() => reopened.listAreas().singleWhere((a) => a.id == 'work');
    expect(current().fields, isEmpty);
    phone.store.putArea(work.copyWith(field: 'Books', unit: 'pcs'));
    await phone.send(mac);
    expect(current().fields, work.fields);
    expect(current().allFields.last.name, 'Books');
    expect(current().allFields.last.unit, 'pcs');
    phone.store.putArea(work);
    await phone.send(mac);
    expect(current(), work);
  });

  test(
    'Concurrent clears cannot project an empty area during conflict resolution',
    () async {
      const start = AreaEntry(scale: AreaScale.points, rating: 3, note: 'Note');
      phone.store.saveDay(day, blank, {'work': start});
      await enable();
      await phone.send(mac);
      phone.store.saveDay(day, blank, {'work': start.copyWith(rating: null)});
      mac.store.saveDay(day, blank, {'work': start.copyWith(note: '')});
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      for (final field in ['note', 'rating']) {
        final conflict = phone.sync.conflicts.singleWhere(
          (c) => c.field == field,
        );
        final choice = conflict.variants.singleWhere(
          (v) => v.deviceId == mac.id,
        );
        await phone.sync.resolve(conflict, choice.operationId);
        await phone.send(mac);
        for (final peer in [phone, mac]) {
          expect(entries(peer)['work'], start.copyWith(note: ''));
        }
      }
      expect(phone.sync.conflicts, isEmpty);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test(
    'A concurrent deletion and edit can restore the edited area and parent',
    () async {
      await shareSport();
      phone.store.deleteDay(day);
      final edited = sport.copyWith(duration: 45);
      mac.store.saveDay(day, blank, {'sport': edited});
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      final conflict = phone.sync.conflicts.single;
      expect(conflict.field, 'deleted');
      final keep = conflict.variants.singleWhere((v) => v.value == '0');
      await phone.sync.resolve(conflict, keep.operationId);
      await phone.send(mac);
      for (final peer in [phone, mac]) {
        expect(peer.store.readBetween(day, day), {day: blank});
        expect(entries(peer), {'sport': edited});
        expect(peer.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Independent offline changes to one area merge in both directions',
    () async {
      await shareSport();
      phone.store.saveDay(day, blank, {'sport': sport.copyWith(duration: 55)});
      mac.store.saveDay(day, blank, {'sport': sport.copyWith(note: 'Run')});
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone, replay: true);
      for (final peer in [phone, mac]) {
        expect(
          entries(peer)['sport'],
          sport.copyWith(duration: 55, note: 'Run'),
        );
        expect(peer.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Clearing and editing the same text retains both choices until resolved',
    () async {
      await shareSport();
      phone.store.saveDay(day, blank, {'sport': sport.copyWith(note: '')});
      mac.store.saveDay(day, blank, {'sport': sport.copyWith(note: 'Edited')});
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      final conflict = phone.sync.conflicts.single;
      expect(conflict.kind, 'areaEntry');
      expect(conflict.field, 'note');
      expect(
        conflict.variants.map((v) => v.value),
        unorderedEquals(['', 'Edited']),
      );
      final choice = conflict.variants.singleWhere((v) => v.value == 'Edited');
      await phone.sync.resolve(conflict, choice.operationId);
      await phone.send(mac);
      for (final peer in [phone, mac]) {
        expect(entries(peer)['sport'], sport.copyWith(note: 'Edited'));
        expect(peer.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Deleting an area-only day preserves unrelated local and private data',
    () async {
      const personal = AreaEntry(scale: AreaScale.hearts, note: 'LOCAL_LOVE');
      const private = TrackDay(count: 9, flow: 2);
      const draft = DaySnapshot(entry: (mood: null, note: 'LOCAL_DRAFT'));
      final clip = DayAttachment.create(
        AttachmentKind.voice,
        utf8.encode('LOCAL_VOICE'),
      );
      phone.store
        ..saveDay(
          day,
          blank,
          {'sport': sport, 'love': personal},
          attachments: [clip],
          tracking: private,
        )
        ..writeDraft(day, draft);
      await enable();
      final encoded = phone.records.single.encode();
      expect(encoded, isNot(contains('LOCAL_')));
      expect(encoded, isNot(contains(clip.id)));
      await phone.send(mac);
      expect(entries(mac), {'sport': sport});
      expect(mac.store.readTracking(day, day), isEmpty);
      expect(mac.store.readAttachments(day, day), isEmpty);
      expect(mac.store.readDraft(day), isNull);
      mac.store.deleteDay(day);
      await mac.send(phone, replay: true);
      expect(entries(phone), {'love': personal});
      expect(phone.store.readBetween(day, day), {day: blank});
      expect(phone.store.readTracking(day, day)[day], private);
      expect(phone.store.readDraft(day)!.sameAs(draft), isTrue);
      final media = phone.store.readAttachments(day, day)[day]!.single;
      expect(phone.store.attachmentBytes(media), utf8.encode('LOCAL_VOICE'));
    },
  );

  test('Only the last detail removes an otherwise empty day, and a new edit restores it', () async {
    await shareSport();
    const work = AreaEntry(scale: AreaScale.points, rating: 2);
    mac.store.saveDay(day, (mood: 5, note: 'Keep'), {'work': work});
    await mac.send(phone);
    expect(entries(phone), {'work': work});
    expect(phone.store.readBetween(day, day)[day], (mood: 5, note: 'Keep'));
    mac.store.saveDay(day, blank, {'work': work});
    await mac.send(phone);
    expect(phone.store.readBetween(day, day), {day: blank});
    mac.store.deleteDay(day);
    await mac.send(phone);
    expect(phone.store.readBetween(day, day), isEmpty);
    phone.store.saveDay(day, blank, {'sport': sport});
    await phone.send(mac);
    expect(entries(mac), {'sport': sport});
  });

  test(
    'Malformed entries including conflicting variants cannot alter saved data',
    () async {
      phone.store.saveDay(day, blank, {'sport': sport});
      await enable();
      final valid = phone.records.single;
      await phone.send(mac);
      Future<void> reject(JournalRecord record) async {
        expect(
          await mac.sync.receive(phone.id, SyncChange.uuid(), record.bytes()),
          isFalse,
        );
        expect(entries(mac), {'sport': sport});
        expect(mac.sync.conflicts, isEmpty);
      }

      for (final patch in <JournalFields>[
        {'day': '2026-02-30'},
        {'day': '2026-12-21'},
        {'duration': '1441'},
        {'duration': '010'},
        {'walk': 'yes'},
        {'rating': '{"scale":"hearts","rating":4}'},
        {'metric': '{"metric":-1,"field":"","unit":""}'},
        {'answers': '[{}]'},
      ]) {
        await reject(valid.edit(phone.id, patch, deleted: true));
      }
      for (final ref in ['love', 'cycle', SyncChange.uuid()]) {
        final key = journalId(
          AreasClient.profile,
          'areaEntry',
          '$ref:2026-12-20',
        );
        await reject(
          JournalRecord(key, 'areaEntry', {}).edit(phone.id, {
            ...valid.values(),
            'area': ref,
            'walk': '0',
            'duration': null,
          }),
        );
      }
      final invalid = valid.edit(SyncChange.uuid(), {'answers': '[{}]'});
      final competing = valid.edit(phone.id, {'answers': '[]'});
      await reject(competing.merge(invalid, mac.id));
    },
  );

  test(
    'Invalid or duplicate field definitions cannot replace the selected fields',
    () async {
      const work = Area(id: 'work', scale: AreaScale.points, fields: [pages]);
      phone.store.putArea(work);
      await enable();
      final definition = phone.records.singleWhere(
        (r) => r.kind == 'areaFields',
      );
      await phone.send(mac);
      for (final invalid in [
        'bad json',
        jsonEncode({
          'field': '',
          'unit': '',
          'fields': [pages, pages],
        }),
      ]) {
        final change = definition.edit(phone.id, {'fields': invalid});
        expect(
          await mac.sync.receive(phone.id, SyncChange.uuid(), change.bytes()),
          isFalse,
        );
        expect(mac.store.listAreas().singleWhere((a) => a.id == 'work'), work);
      }
    },
  );

  test(
    'Upgrade seeds history once and downgrade retires only area packets',
    () async {
      var capable = false;
      phone = AreasClient(phone.id, mac.id, supported: (_) => capable);
      phone.store
        ..saveDay(day, (mood: 3, note: 'Shared'), {'sport': sport})
        ..moveArea('sport', 0)
        ..setAreaClosed('sport', day, true, now: day);
      await enable();
      expect(phone.records.map((r) => r.kind), ['day']);
      phone.changes.clear();
      capable = true;
      await phone.sync.prepare();
      expect(phone.records.map((r) => r.kind), [
        'areaOrder',
        'areaEntry',
        'areaClosure',
      ]);
      phone.changes.clear();
      await phone.sync.prepare();
      expect(phone.changes, isEmpty);
      expect(phone.sync.pendingCount, 4);
      capable = false;
      await phone.sync.prepare();
      expect(phone.sync.pendingCount, 1);
      phone.store.saveDay(day, blank, {'sport': sport.copyWith(duration: 99)});
      await phone.sync.prepare();
      expect(phone.records.map((r) => r.kind), ['day']);
      phone.changes.clear();
      capable = true;
      await phone.sync.prepare();
      expect(
        phone.records
            .singleWhere((r) => r.kind == 'areaEntry')
            .values()['duration'],
        '99',
      );
    },
  );

  test(
    'Ordering and closure use public refs and leave private slots alone',
    () async {
      phone.store
        ..putArea(
          const Area(id: 'books', name: 'Reading', scale: AreaScale.faces),
        )
        ..moveArea('books', 0)
        ..setAreaClosed('books', day, true, now: day)
        ..setAreaClosed('love', day, true, now: day);
      final localSlot = mac.store.listAreas().indexWhere((a) => a.id == 'love');
      await enable();
      expect(phone.records.map((r) => r.kind), [
        'area',
        'areaOrder',
        'areaClosure',
      ]);
      for (final r in phone.records) {
        expect(r.encode(), isNot(contains('love')));
        expect(r.encode(), isNot(contains('cycle')));
      }
      await phone.send(mac, replay: true);
      final items = mac.store.listAreas();
      final ref = items.first.id;
      expect(items.first.name, 'Reading');
      expect(items[localSlot].id, 'love');
      expect(mac.store.isAreaClosed(ref, day), isTrue);
      expect(mac.store.isAreaClosed('love', day), isFalse);
      expect(mac.store.readBetween(day, day), isEmpty);
      mac.store
        ..moveArea('sport', 0)
        ..setAreaClosed(ref, day, false, now: day);
      await mac.send(phone, replay: true);
      expect(phone.store.listAreas().first.id, 'sport');
      expect(phone.store.isAreaClosed('books', day), isFalse);
      expect(phone.store.isAreaClosed('love', day), isTrue);
    },
  );

  test(
    'Independent new areas converge, incompatible reorders require a choice',
    () async {
      phone.store.putArea(
        const Area(id: 'a', name: 'A', scale: AreaScale.points),
      );
      mac.store.putArea(
        const Area(id: 'b', name: 'B', scale: AreaScale.points),
      );
      await enable();
      Future<void> exchange() async {
        await mac.sync.prepare();
        await phone.send(mac);
        await mac.send(phone);
        await phone.send(mac);
        await mac.send(phone);
      }

      List<String> names(AreasClient peer) => peer.store
          .listAreas()
          .where((a) => a.id != 'love')
          .map((a) => a.name.isEmpty ? a.id : a.name)
          .toList();
      await exchange();
      expect(names(mac), names(phone));
      expect(names(mac), containsAll(['A', 'B']));
      expect(mac.sync.conflicts, isEmpty);
      phone.store.moveArea('sport', 0);
      mac.store.moveArea('sleep', 0);
      await exchange();
      final conflict = phone.sync.conflicts.single;
      expect(conflict.field, 'order');
      await phone.sync.resolve(
        conflict,
        conflict.variants.firstWhere((v) => v.deviceId == mac.id).operationId,
      );
      await phone.send(mac);
      expect(names(mac), names(phone));
      expect(names(mac).first, 'sleep');
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test(
    'A previous day closure pauses only the matching remote timer',
    () async {
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final prior = WorkTarget.area('work', yesterday);
      final current = WorkTarget.area('work', now);
      await enable();
      phone.store.setAreaClosed('work', yesterday, true, now: yesterday);
      for (final target in [prior, current]) {
        mac.store.startWorkTimer(
          target,
          now: now.subtract(const Duration(minutes: 2)),
          notify: true,
          endsAt: now.add(const Duration(hours: 1)),
        );
      }
      await phone.send(mac, replay: true);
      expect(mac.store.isAreaClosed('work', yesterday), isTrue);
      expect(mac.store.isAreaClosed('work', now), isFalse);
      expect(mac.store.workTimer(prior)!.runningAt(now), isFalse);
      expect(mac.store.workTimer(prior)!.notify, isFalse);
      expect(mac.store.workTimer(current)!.runningAt(now), isTrue);
      expect(mac.store.workTimer(current)!.notify, isTrue);
    },
  );

  test('An offline start cannot reactivate a closed area', () async {
    final now = DateTime.now();
    final target = WorkTarget.area('work', now);
    await enable();
    phone.store.setAreaClosed('work', now, true, now: now);
    mac.store.startWorkTimer(
      target,
      now: now.subtract(const Duration(minutes: 2)),
      notify: true,
      endsAt: now.add(const Duration(hours: 1)),
    );
    await mac.send(phone);
    await phone.send(mac);
    for (final peer in [phone, mac]) {
      final timer = peer.store.workTimer(target)!;
      expect(timer.startedAt, isNull);
      expect(timer.notify, isFalse);
      expect(
        timer.accumulated,
        greaterThanOrEqualTo(const Duration(minutes: 2)),
      );
      expect(peer.store.isAreaClosed('work', now), isTrue);
    }
  });

  test(
    'Resolving both explicit clears removes the last detail on both peers',
    () async {
      const start = AreaEntry(scale: AreaScale.points, rating: 3, note: 'Note');
      phone.store.saveDay(day, blank, {'work': start});
      await enable();
      await phone.send(mac);
      phone.store.saveDay(day, blank, {'work': start.copyWith(rating: null)});
      mac.store.saveDay(day, blank, {'work': start.copyWith(note: '')});
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      for (final (field, device) in [('note', mac.id), ('rating', phone.id)]) {
        final conflict = phone.sync.conflicts.singleWhere(
          (c) => c.field == field,
        );
        await phone.sync.resolve(
          conflict,
          conflict.variants
              .singleWhere((v) => v.deviceId == device)
              .operationId,
        );
        await phone.send(mac);
      }
      for (final peer in [phone, mac]) {
        expect(peer.sync.conflicts, isEmpty);
        expect(entries(peer), isEmpty);
        expect(peer.store.readBetween(day, day), isEmpty);
      }
    },
  );

  test('Clearing a note does not override a separate duration edit', () async {
    await shareSport();
    phone.store.saveDay(day, blank, {'sport': sport.copyWith(note: '')});
    mac.store.saveDay(day, blank, {'sport': sport.copyWith(duration: 55)});
    await mac.sync.prepare();
    await phone.send(mac);
    await mac.send(phone);
    for (final peer in [phone, mac]) {
      expect(entries(peer)['sport'], sport.copyWith(note: '', duration: 55));
      expect(peer.sync.conflicts, isEmpty);
    }
  });
}
