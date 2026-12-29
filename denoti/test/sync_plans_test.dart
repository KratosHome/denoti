import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _blue = 0xff3557fe;
const _pink = 0xffffbbdd;
final _first = DateTime(2026, 12, 20),
    _second = DateTime(2026, 12, 21),
    _third = DateTime(2026, 12, 22);
PlanDraft _draft(
  DateTime start, {
  int? color,
  String title = 'Task',
  String? areaId,
  int? notify,
}) => PlanDraft(
  title: title,
  start: start,
  minutes: 480,
  color: color,
  areaId: areaId,
  notifyBefore: notify,
  rule: Recurrence(unit: RepeatUnit.day),
);

final _profile = SyncChange.uuid();

class _Peer {
  _Peer(this.id, String other, {Directory? dir})
    : store = dir == null ? JournalStore.memory() : JournalStore.open(dir) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [other],
      seal: (peer, op, bytes) async {
        expect(peer, other);
        packets.add((op, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(close);
  }
  final JournalStore store;
  final String id;
  final packets = <(String, Uint8List)>[];
  late final JournalSync sync;
  bool _closed = false;

  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    store.close();
  }

  List<PlanOccurrence> get days => store.plansBetween(_first, _third);

  JournalRecord get planPacket => packets
      .map((p) => JournalRecord.decode(utf8.decode(p.$2)))
      .singleWhere((r) => r.kind == 'plan');

  Future<void> send(_Peer other) async {
    await sync.prepare();
    for (final packet in packets) {
      expect(
        await other.sync.receive(id, packet.$1, packet.$2),
        isTrue,
        reason: 'Should accept ${jsonDecode(utf8.decode(packet.$2))['kind']}',
      );
      expect(await other.sync.receive(id, packet.$1, packet.$2), isTrue);
    }
    packets.clear();
  }
}

void main() {
  test(
    'Identically named offline tasks keep distinct identities on replay',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = _Peer(a, b), mac = _Peer(b, a);
      final draft = PlanDraft(title: 'Read', start: _first, minutes: 480);
      for (final peer in [phone, mac]) {
        await peer.sync.enable();
        final id = peer.store.addPlan(draft);
        peer.store.addSubtask(id, _first, title: peer.id);
        await peer.sync.prepare();
      }
      await phone.send(mac);
      await mac.send(phone);
      for (final peer in [phone, mac]) {
        final plans = peer.store.plansBetween(_first, _first);
        expect(plans.map((p) => p.plan.title), ['Read', 'Read']);
        expect(plans.map((p) => p.id).toSet(), hasLength(2));
        expect(
          plans.map((p) => peer.store.subtasks(p.id, _first).single.title),
          unorderedEquals([a, b]),
        );
        expect(peer.sync.conflicts, isEmpty);
      }
    },
  );

  for (final undo in [false, true]) {
    test('Independent series dates merge on replay (undo: $undo)', () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = _Peer(a, b), mac = _Peer(b, a);
      phone.store.addPlan(_draft(_first));
      if (undo) phone.store.setPlanDone(phone.days.first, true);
      await phone.sync.enable();
      await mac.sync.enable();
      await phone.send(mac);
      await mac.send(phone);

      phone.store.setPlanDone(phone.days.first, !undo);
      mac.store.setPlanDone(mac.days[1], true);
      await mac.sync.prepare();
      await phone.send(mac);
      await mac.send(phone);
      await phone.send(mac);
      for (final peer in [phone, mac]) {
        expect(peer.sync.conflicts, isEmpty);
        expect(peer.days.map((p) => p.done), [!undo, true, false]);
        expect(peer.days.map((p) => p.id).toSet(), hasLength(1));
      }
    });
  }

  test(
    'Choosing an override retains both independent dates after restart',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-exceptions-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = _Peer(a, b), mac = _Peer(b, a, dir: dir);
      phone.store.addPlan(_draft(_first));
      await phone.sync.enable();
      await mac.sync.enable();
      await phone.send(mac);
      for (final peer in [phone, mac]) {
        peer.store.setPlanDone(peer.days[peer == phone ? 0 : 1], true);
        peer.store.updatePlan(
          peer.days.last,
          _draft(_third, title: peer.id),
          onlyThis: true,
        );
        await peer.sync.prepare();
      }
      await phone.send(mac);
      expect(mac.sync.conflicts.single.field, 'exceptions');
      mac.close();
      final reopened = _Peer(b, a, dir: dir);
      final conflict = reopened.sync.conflicts.single;
      final winner = conflict.variants.singleWhere((v) => v.deviceId == b);
      final preview = reopened.sync.previewPlanChoice(conflict, winner);
      expect(preview.operationId, winner.operationId);
      expect(preview.deviceId, winner.deviceId);
      expect(jsonDecode(preview.value!), [
        ['2026-12-20', 1, 0],
        ['2026-12-21', 1, 0],
        ['2026-12-22', 0, 0, b, 480, null, null],
      ]);
      expect(reopened.sync.conflicts, hasLength(1));
      await reopened.sync.resolve(conflict, winner.operationId);
      expect(reopened.planPacket.values()['exceptions'], preview.value);
      await reopened.send(phone);
      await phone.send(reopened);
      for (final peer in [phone, reopened]) {
        expect(peer.sync.conflicts, isEmpty);
        expect(peer.days.map((p) => p.done), [true, true, false]);
        expect(peer.days.last.plan.title, b);
      }
    },
  );

  test(
    'A third branch cannot resurrect a checkmark undone after the split',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid(), c = SyncChange.uuid();
      final phone = _Peer(a, b);
      phone.store.addPlan(_draft(_first));
      await phone.sync.enable();
      final initial = phone.planPacket;
      phone.packets.clear();
      phone.store.setPlanDone(phone.days.first, true);
      await phone.sync.prepare();
      final checked = phone.planPacket;
      phone.store.setPlanDone(phone.days.first, false);
      await phone.sync.prepare();
      // B saw A's first mark before changing day two. C never saw that mark.
      final second = checked.edit(b, {
        'exceptions': '[["2026-12-20",1,0],["2026-12-21",1,0]]',
      });
      final third = initial.edit(c, {'exceptions': '[["2026-12-22",1,0]]'});
      final incoming = second.merge(third, b).bytes();
      final fresh = _Peer(SyncChange.uuid(), b);
      await fresh.sync.enable();
      for (final peer in [fresh, phone]) {
        expect(await peer.sync.receive(b, SyncChange.uuid(), incoming), isTrue);
        final conflict = peer.sync.conflicts.single;
        expect(conflict.field, 'exceptions');
        expect(conflict.variants, hasLength(peer == fresh ? 2 : 3));
      }
      expect(phone.days.first.done, isFalse);
    },
  );

  test(
    'Large day lists fall back to a choice without blocking later delivery',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid(), c = SyncChange.uuid();
      final phone = _Peer(a, b), mac = _Peer(b, a);
      phone.store.addPlan(_draft(_first));
      await phone.sync.enable();
      await mac.sync.enable();
      final initial = phone.planPacket;
      await phone.send(mac);
      JournalRecord branch(String id, int year) => initial.edit(id, {
        'exceptions': jsonEncode([
          for (var i = 1; i <= 240; i++)
            [
              DateTime(year, 1, i).toIso8601String().substring(0, 10),
              0,
              0,
              'x' * 120,
              480,
              null,
              null,
            ],
        ]),
      });
      for (final version in [branch(a, 2027), branch(c, 2028)]) {
        expect(
          await mac.sync.receive(a, SyncChange.uuid(), version.bytes()),
          isTrue,
        );
      }
      final conflict = mac.sync.conflicts.single;
      final chosen = conflict.variants.singleWhere((v) => v.deviceId == c);
      expect(mac.sync.previewPlanChoice(conflict, chosen), same(chosen));
      await mac.sync.resolve(conflict, chosen.operationId);
      expect(mac.sync.conflicts, isEmpty);
      final day = DateTime(2028, 1, 1);
      expect(mac.store.plansBetween(day, day).single.plan.title, 'x' * 120);
      mac.packets.clear();
      mac.store.addPlan(_draft(_first, title: 'Another task'));
      await mac.sync.prepare();
      expect(mac.planPacket.values()['title'], 'Another task');
    },
  );

  test(
    'A missing area in an override prevents an unsafe automatic choice',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = _Peer(a, b);
      phone.store.addPlan(_draft(_first));
      await phone.sync.enable();
      final initial = phone.planPacket;
      phone.store.setPlanDone(phone.days.first, true);
      await phone.sync.prepare();
      final incomplete = initial.edit(b, {
        'exceptions': jsonEncode([
          ['2026-12-21', 0, 0, 'Later', 480, SyncChange.uuid(), null],
        ]),
      });
      expect(
        await phone.sync.receive(b, SyncChange.uuid(), incomplete.bytes()),
        isTrue,
      );
      final conflict = phone.sync.conflicts.single;
      expect(conflict.field, 'exceptions');
      expect(phone.days.first.done, isTrue);
      final choice = conflict.variants.singleWhere((v) => v.deviceId == a);
      await phone.sync.resolve(conflict, choice.operationId);
      expect(phone.sync.conflicts, isEmpty);
      expect(phone.days.first.done, isTrue);
    },
  );

  test(
    'Expired series history keeps a conflict and disabling clears the cache',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-plan-history-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = _Peer(a, b, dir: dir), mac = _Peer(b, a);
      phone.store.addPlan(_draft(_first));
      phone.store.setPlanDone(phone.days.first, true);
      phone.store.updatePlan(
        phone.days.last,
        _draft(_third, title: 'Private title'),
        onlyThis: true,
      );
      await phone.sync.enable();
      await mac.sync.enable();
      await phone.send(mac);
      phone.store.setPlanDone(phone.days.first, false);
      await phone.sync.prepare();
      for (var i = 0; i < 10; i++) {
        phone.store.setPlanDone(phone.days.last, i.isEven);
        await phone.sync.prepare();
      }
      final db = sqlite3.open(
        '${dir.path}/denoti.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(db.close);
      final rows = db.select('SELECT days FROM sync_plan_bases');
      expect(rows, hasLength(8));
      expect(
        rows.map((r) => r['days']).join(),
        isNot(contains('Private title')),
      );
      final path = '${dir.path}/snapshot.sqlite';
      db.execute('VACUUM INTO ?', [path]);
      final snapshot = sqlite3.open(path, mode: OpenMode.readOnly);
      addTearDown(snapshot.close);
      expect(snapshot.userVersion, 16);
      expect(
        snapshot.select('PRAGMA integrity_check').single.values.single,
        'ok',
      );
      expect(snapshot.select('PRAGMA foreign_key_check'), isEmpty);
      expect(snapshot.select('SELECT 1 FROM sync_plan_bases'), hasLength(8));
      mac.store.setPlanDone(mac.days[1], true);
      await mac.send(phone);
      expect(phone.sync.conflicts.single.field, 'exceptions');
      expect(phone.days.first.done, isFalse);
      await phone.sync.disable();
      expect(db.select('SELECT * FROM sync_plan_bases'), isEmpty);
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test('Opposite offline choices reopen, stale confirmation cannot overwrite an edit', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final phone = _Peer(a, b), mac = _Peer(b, a);
    phone.store.addPlan(_draft(_first));
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.send(mac);
    void rename(_Peer peer, String title) => peer.store.updatePlan(
      peer.days.first,
      _draft(_first, title: title),
      onlyThis: false,
    );
    for (final peer in [phone, mac]) {
      rename(peer, peer.id);
      await peer.sync.prepare();
    }
    await phone.send(mac);
    await mac.send(phone);
    for (final peer in [phone, mac]) {
      final conflict = peer.sync.conflicts.single;
      expect(conflict.field, 'title');
      final choice = conflict.variants.singleWhere((v) => v.value == peer.id);
      await peer.sync.resolve(conflict, choice.operationId);
      expect(peer.sync.conflicts, isEmpty);
      await peer.sync.prepare();
    }
    await phone.send(mac);
    await mac.send(phone);
    final stale = phone.sync.conflicts.single;
    expect(stale.variants.map((v) => v.value), unorderedEquals([a, b]));
    rename(mac, 'Later');
    await mac.send(phone);
    await expectLater(
      phone.sync.resolve(stale, stale.variants.first.operationId),
      throwsStateError,
    );
    final current = phone.sync.conflicts.single;
    expect(current.variants.map((v) => v.value), unorderedEquals([a, 'Later']));
    final choice = current.variants.singleWhere((v) => v.value == 'Later');
    await phone.sync.resolve(current, choice.operationId);
    await phone.send(mac);
    await mac.send(phone);
    for (final peer in [phone, mac]) {
      expect(peer.sync.conflicts, isEmpty);
      expect(peer.days.map((p) => p.plan.title), ['Later', 'Later', 'Later']);
    }
  });

  test('Color is lazy on v16, scoped to the segment or override, and removed with its owner', () {
    final dir = Directory.systemTemp.createTempSync('denoti-task-colors');
    addTearDown(() => dir.deleteSync(recursive: true));
    final store = JournalStore.open(dir);
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    store.addPlan(_draft(_first));
    expect(store.plansBetween(_first, _first).single.color, isNull);
    expect(
      db.select("SELECT * FROM sqlite_master WHERE name='plan_colors'"),
      isEmpty,
    );
    store.updatePlan(
      store.plansBetween(_first, _first).single,
      _draft(_first, color: _blue),
      onlyThis: false,
    );
    store.updatePlan(
      store.plansBetween(_second, _second).single,
      _draft(_second, color: _pink),
      onlyThis: true,
    );
    store.close();
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    final all = reopened.plansBetween(_first, _third);
    expect(all.map((e) => e.color), [_blue, _pink, _blue]);
    expect(all[1].series.color, _blue);
    expect(reopened.noteTask((planId: all.first.id, day: null))?.color, _blue);
    reopened.updatePlan(all[1], _draft(_second), onlyThis: true);
    expect(reopened.plansBetween(_second, _second).single.plan.color, isNull);
    reopened.updatePlan(all[2], _draft(_third, color: _pink), onlyThis: false);
    expect(reopened.plansBetween(_first, _third).map((e) => e.color), [
      _blue,
      null,
      _pink,
    ]);
    reopened.removePlan(all[0], onlyThis: false);
    expect(db.select('SELECT * FROM plan_colors'), isEmpty);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
    expect(db.userVersion, 16);
    expect(() => _draft(_first, color: 123), throwsRangeError);
  });

  test('Real writes synchronize a series, overrides, stable references and subtasks without local settings', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final phone = _Peer(a, b), mac = _Peer(b, a);
    final localId = mac.store.addPlan(
      PlanDraft(title: 'Local', start: _first, minutes: 50),
    );
    mac.store.addSubtask(localId, _first, title: 'Unrelated');
    await mac.sync.enable();
    await phone.sync.enable();
    phone.store.putArea(
      const Area(id: 'local-key', name: 'Study', scale: AreaScale.points),
    );
    final plan = phone.store.addPlan(
      _draft(_first, color: _blue, areaId: 'local-key', notify: 30),
    );
    final sequence = phone.store.plansBetween(_first, _third);
    phone.store.setPlanDone(sequence.first, true);
    phone.store.updatePlan(
      sequence[1],
      _draft(
        _second,
        color: _pink,
        title: 'Override',
        areaId: 'love',
        notify: 5,
      ),
      onlyThis: true,
    );
    phone.store.removePlan(sequence[2], onlyThis: true);
    final sub = phone.store.addSubtask(
      plan,
      _second,
      title: "Read '); DROP TABLE plans;--",
      details: 'р' * 3900,
    );
    await phone.sync.prepare();
    for (final packet in phone.packets) {
      final wire = utf8.decode(packet.$2);
      expect(wire, isNot(contains('local-key')));
      expect(wire, isNot(contains('love')));
      expect(wire, isNot(contains('notify')));
    }
    await phone.send(mac);
    final items = mac.store
        .plansBetween(_first, _third)
        .where((i) => i.id != localId)
        .toList();
    expect(items, hasLength(2));
    expect(items.first.id, isNot(plan));
    expect(items.first.done, isTrue);
    expect(items.first.color, _blue);
    expect(
      items.first.plan.areaId,
      mac.store.listAreas().singleWhere((e) => e.name == 'Study').id,
    );
    expect(items.first.plan.notifyBefore, isNull);
    expect(items.last.color, _pink);
    expect(items.last.plan.title, 'Override');
    expect(items.last.plan.areaId, isNull);
    expect(items.last.plan.notifyBefore, isNull);
    final received = mac.store.subtasks(items.last.id, _second).single;
    expect(received.id, isNot(sub));
    expect(received.title, "Read '); DROP TABLE plans;--");
    expect(received.details, 'р' * 3900);
    phone.store.editSubtask(sub, title: 'Updated');
    await phone.send(mac);
    expect(mac.store.subtaskById(received.id)?.title, 'Updated');
    phone.store.removeSubtask(sub);
    await phone.send(mac);
    expect(mac.store.subtaskById(received.id), isNull);
    phone.store.removePlan(sequence.first, onlyThis: false);
    await phone.send(mac);
    expect(mac.store.plansBetween(_first, _third).single.id, localId);
    expect(mac.store.subtasks(localId, _first).single.title, 'Unrelated');
  });

  test('A split series retains prior segments and destination reminder preferences', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final phone = _Peer(a, b), mac = _Peer(b, a);
    phone.store.addPlan(_draft(_first, color: _pink, notify: 30));
    final later = phone.store.plansBetween(_second, _second).single;
    phone.store.updatePlan(
      later,
      _draft(_second, color: _blue, title: 'Later', notify: 10),
      onlyThis: false,
    );
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.send(mac);
    final items = mac.store.plansBetween(_first, _third);
    expect(items.map((e) => e.color), [_pink, _blue, _blue]);
    expect(items.map((e) => e.plan.title), ['Task', 'Later', 'Later']);
    expect(items.map((e) => e.plan.notifyBefore), everyElement(isNull));
    mac.store.updatePlan(
      items[1],
      _draft(_second, color: _blue, title: 'Latest'),
      onlyThis: false,
    );
    await mac.send(phone);
    final remote = phone.store.plansBetween(_first, _third);
    expect(remote.map((e) => e.plan.title), ['Task', 'Latest', 'Latest']);
    expect(remote.map((e) => e.plan.notifyBefore), [30, 10, 10]);
  });

  test('Counted ordinal dates survive transfer, and independent schedule title and color edits merge', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final phone = _Peer(a, b), mac = _Peer(b, a);
    final rule = Recurrence(
      unit: RepeatUnit.month,
      interval: 2,
      ordinal: -1,
      weekdays: {1, 3},
      count: 7,
    );
    PlanDraft task(String title, int color, {String? area}) => PlanDraft(
      title: title,
      start: rule.onOrAfter(_first, _first)!,
      minutes: 773,
      color: color,
      areaId: area,
      rule: rule,
    );
    phone.store.addPlan(task('Original', _blue, area: 'love'));
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.send(mac);
    await mac.send(phone);
    final until = DateTime(2028, 1, 1);
    final original = phone.store.plansBetween(_first, until);
    final imported = mac.store.plansBetween(_first, until);
    expect(imported, hasLength(7));
    expect(imported.map((e) => e.date), original.map((e) => e.date));
    expect(imported.first.series.rule, rule);
    expect(imported.first.series.areaId, isNull);
    phone.store.updatePlan(
      original.first,
      task('Changed', _blue, area: 'love'),
      onlyThis: false,
    );
    mac.store.updatePlan(
      imported.first,
      task('Original', _pink),
      onlyThis: false,
    );
    await mac.sync.prepare();
    await phone.send(mac);
    await mac.send(phone);
    for (final peer in [phone, mac]) {
      expect(peer.sync.conflicts, isEmpty);
      final plan = peer.store.plansBetween(_first, until).first.plan;
      expect(plan.title, 'Changed');
      expect(plan.color, _pink);
      expect(plan.areaId, peer == phone ? 'love' : null);
    }
  });

  for (final action in ['complete', 'skip', 'truncate', 'remove']) {
    test(
      'A remote $action clears only invalid dates, including locally created work',
      () async {
        final a = SyncChange.uuid(), b = SyncChange.uuid();
        final phone = _Peer(a, b), mac = _Peer(b, a);
        phone.store.addPlan(_draft(_first));
        await phone.sync.enable();
        await mac.sync.enable();
        await phone.send(mac);
        final rows = phone.store.plansBetween(_first, _third);
        final id = mac.store.plansBetween(_first, _first).single.id;
        final first = mac.store.addSubtask(id, _first, title: 'Earlier');
        final late = mac.store.addSubtask(id, _second, title: 'Local');
        final now = _second.add(const Duration(hours: 9));
        mac.store.startWorkTimer(
          WorkTarget.plan(id, _second),
          now: now,
          endsAt: now.add(const Duration(minutes: 30)),
          notify: true,
        );
        mac.store.startWorkTimer(
          WorkTarget.subtask(late),
          now: now,
          endsAt: now.add(const Duration(minutes: 30)),
          notify: true,
        );
        final note = mac.store.saveNote(
          title: 'Linked locally',
          body: '',
          links: NoteLinks(
            tasks: [(planId: id, day: _second), (planId: id, day: null)],
          ),
        );
        await mac.sync.prepare();
        if (action == 'complete') {
          phone.store.setPlanDone(rows[1], true);
        } else {
          phone.store.removePlan(
            action == 'remove' ? rows.first : rows[1],
            onlyThis: action == 'skip',
          );
        }
        await phone.send(mac);
        final retained = action == 'complete';
        expect(mac.store.subtaskById(late) != null, retained);
        expect(mac.store.pendingWorkTimers(now), isEmpty);
        expect(phone.sync.conflicts, isEmpty);
        expect(mac.sync.conflicts, isEmpty);
        expect(mac.store.subtaskById(first) != null, action != 'remove');
        expect(
          mac.store.noteById(note.id)!.links.tasks,
          hasLength(
            action == 'complete'
                ? 2
                : action == 'remove'
                ? 0
                : 1,
          ),
        );
        await mac.send(phone);
        final children = phone.store.subtasks(rows.first.id, _second);
        expect(children, hasLength(retained ? 1 : 0));
        if (retained) {
          expect(children.single.title, 'Local');
          final target = WorkTarget.subtask(children.single.id);
          expect(phone.store.workTimer(target)!.startedAt, isNull);
        }
        await phone.send(mac);
        expect(mac.store.subtaskById(late) != null, retained);
        expect(mac.store.pendingWorkTimers(now), isEmpty);
      },
    );
  }
  test('Moving a standalone task preserves work created offline on the other device', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final phone = _Peer(a, b), mac = _Peer(b, a);
    PlanDraft draft(DateTime date) =>
        PlanDraft(title: 'Read', start: date, minutes: 540);
    phone.store.addPlan(draft(_first));
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.send(mac);
    final item = phone.store.plansBetween(_first, _first).single;
    final localId = mac.store.plansBetween(_first, _first).single.id;
    final childId = mac.store.addSubtask(
      localId,
      _first,
      title: 'Read first page',
    );
    mac.store.startWorkTimer(WorkTarget.plan(localId, _first), now: _first);
    await mac.sync.prepare();
    phone.store.updatePlan(item, draft(_second), onlyThis: false);
    await phone.send(mac);
    expect(mac.store.subtaskById(childId)?.day, _second);
    expect(mac.store.workTimer(WorkTarget.plan(localId, _first)), isNull);
    expect(mac.store.workTimer(WorkTarget.plan(localId, _second)), isNotNull);
    await mac.send(phone);
    await phone.send(mac);
    expect(phone.store.subtasks(item.id, _second), hasLength(1));
    expect(mac.store.subtaskById(childId)?.day, _second);
    expect(phone.sync.conflicts, isEmpty);
    expect(mac.sync.conflicts, isEmpty);
  });
}
