import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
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
  _Peer(this.id, String other) {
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
    addTearDown(store.close);
    addTearDown(sync.close);
  }
  final store = JournalStore.memory();
  final String id;
  final packets = <(String, Uint8List)>[];
  late final JournalSync sync;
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
        expect(mac.store.subtaskById(late), isNull);
        expect(mac.store.pendingWorkTimers(now), isEmpty);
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
        expect(phone.store.subtasks(rows.first.id, _second), isEmpty);
        await phone.send(mac);
        expect(mac.store.subtaskById(late), isNull);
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
