import 'dart:convert';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter_test/flutter_test.dart';

const _profile = '4c73d4ce-0f95-49a9-84d6-dd9bfa245289';
const _phone = '03a99f29-22ac-47ec-afda-871c4b3f854a';
const _desktop = '2cd120be-7121-4680-b84c-b7dc6db11762';

class _Peer {
  _Peer(this.id, String destination) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [destination],
      seal: (peer, operation, bytes) async {
        expect(peer, destination);
        packets.add((operation, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
  }

  final String id;
  final store = JournalStore.memory();
  final packets = <(String, Uint8List)>[];
  late final JournalSync sync;

  Future<void> sendTo(_Peer other, {bool twice = false}) async {
    await sync.prepare();
    for (final (operation, bytes) in packets) {
      expect(await other.sync.receive(id, operation, bytes), isTrue);
      if (twice) expect(await other.sync.receive(id, operation, bytes), isTrue);
    }
    packets.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 20, 23, 59, 13, 240, 476);
  DateTime after(int minutes) => now.add(Duration(minutes: minutes));
  final area = WorkTarget.area('work', now);
  late _Peer phone, mac;

  setUp(() async {
    phone = _Peer(_phone, _desktop);
    mac = _Peer(_desktop, _phone);
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.sendTo(mac);
    await mac.sendTo(phone);
  });

  test('Only the origin schedules an alert; a remote pause clears it and preserves elapsed time', () async {
    phone.store.startWorkTimer(
      area,
      now: now,
      endsAt: after(9),
      notify: true,
      sound: 'dew',
    );
    await phone.sendTo(mac, twice: true);
    final copy = mac.store.workTimer(area)!;
    expect(copy.startedAt, now);
    expect(copy.endsAt, after(9));
    expect(copy.elapsed(after(30)), const Duration(minutes: 9));
    expect(copy.sound, 'system');
    expect(copy.notify, isFalse);
    expect(mac.store.pendingWorkTimers(after(1)), isEmpty);
    expect(phone.store.pendingWorkTimers(after(1)).single.sound, 'dew');
    final alerts = plannedAlerts(phone.store, after(1), timerBody: 'Time');
    expect(alerts.single.timerTarget, area);
    mac.store.saveNote(title: 'Reading', body: '', links: const NoteLinks());
    await mac.sync.prepare();
    final kinds = mac.packets.map(
      (packet) => JournalRecord.decode(utf8.decode(packet.$2)).kind,
    );
    expect(kinds, contains('note'));
    expect(kinds, isNot(contains('timer')));
    await mac.sendTo(phone);
    mac.store.pauseWorkTimer(area, now: after(3));
    await mac.sendTo(phone, twice: true);
    expect(plannedAlerts(phone.store, after(4), timerBody: 'Time'), isEmpty);
    for (final peer in [phone, mac]) {
      final paused = peer.store.workTimer(area)!;
      expect(paused.elapsed(after(7)), const Duration(minutes: 3));
      expect(paused.startedAt, isNull);
      expect(paused.endsAt, isNull);
      expect(paused.notify, isFalse);
      expect(peer.sync.conflicts, isEmpty);
    }
    expect(phone.store.workTimer(area)!.sound, 'dew');
    mac.store.startWorkTimer(
      area,
      now: after(4),
      endsAt: after(12),
      notify: true,
    );
    await mac.sendTo(phone);
    expect(
      phone.store.workTimer(area)!.elapsed(after(9)),
      const Duration(minutes: 8),
    );
    expect(phone.store.pendingWorkTimers(after(9)), isEmpty);
    expect(mac.store.pendingWorkTimers(after(9)), hasLength(1));
    phone.store.resetWorkTimer(area);
    await phone.sendTo(mac, twice: true);
    expect(mac.store.workTimer(area), isNull);
  });

  test('An incoming pause removes only its own alert on the originating installation', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final batches = <List<String>>[];
    debugAppleServicesOverride = true;
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'installSounds') return true;
      if (call.method == 'sync') {
        batches.add([
          for (final item in call.arguments['alerts'] as List)
            item['id'] as String,
        ]);
      }
      return 'ok';
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      debugAppleServicesOverride = null;
    });
    final start = DateTime.now();
    final other = WorkTarget.area('sport', start);
    for (final target in [area, other]) {
      phone.store.startWorkTimer(
        target,
        now: start,
        endsAt: start.add(const Duration(hours: 1)),
        notify: true,
      );
    }
    final session = alertsFor(phone.store);
    await session.refresh();
    expect(batches.last, hasLength(2));
    await phone.sendTo(mac);
    final updates = <Future<void>>[];
    void refresh() => updates.add(session.refresh());
    phone.store.workRevision.addListener(refresh);
    addTearDown(() => phone.store.workRevision.removeListener(refresh));
    mac.store.pauseWorkTimer(area, now: start.add(const Duration(minutes: 5)));
    await mac.sendTo(phone);
    await Future.wait(updates);
    expect(batches.last, [timerNotificationId(phone.store, other)]);
  });

  for (final simultaneous in [true, false]) {
    test(
      'Concurrent starts converge without duplicate elapsed time or alerts (identical clocks: $simultaneous)',
      () async {
        final start = simultaneous ? now : after(1);
        phone.store.startWorkTimer(
          area,
          now: now,
          endsAt: after(15),
          notify: true,
        );
        mac.store.startWorkTimer(
          area,
          now: start,
          endsAt: after(15),
          notify: true,
        );
        await phone.sync.prepare();
        await mac.sync.prepare();
        await phone.sendTo(mac, twice: true);
        await mac.sendTo(phone, twice: true);
        for (final peer in [phone, mac]) {
          final timer = peer.store.workTimer(area)!;
          expect(timer.startedAt, start);
          expect(timer.elapsed(after(7)), after(7).difference(start));
          expect(peer.sync.conflicts, isEmpty);
        }
        expect(mac.store.pendingWorkTimers(after(7)), hasLength(1));
        expect(phone.store.pendingWorkTimers(after(7)), isEmpty);
        phone.store.pauseWorkTimer(area, now: after(8));
        await phone.sendTo(mac);
        expect(mac.store.pendingWorkTimers(after(8)), isEmpty);
        expect(
          mac.store.workTimer(area)!.accumulated,
          after(8).difference(start),
        );
      },
    );
  }

  test(
    'Concurrent pause wins over a restart, then a deliberate resume works',
    () async {
      phone.store.startWorkTimer(area, now: now);
      await phone.sendTo(mac);
      mac.store.pauseWorkTimer(area, now: after(1));
      phone.store.startWorkTimer(
        area,
        now: after(2),
        endsAt: after(7),
        notify: true,
      );
      await mac.sync.prepare();
      await phone.sync.prepare();
      await mac.sendTo(phone);
      await phone.sendTo(mac);
      for (final peer in [phone, mac]) {
        final timer = peer.store.workTimer(area)!;
        expect(timer.startedAt, isNull);
        expect(timer.elapsed(after(5)), const Duration(minutes: 1));
        expect(peer.store.pendingWorkTimers(after(5)), isEmpty);
      }
      phone.store.startWorkTimer(area, now: after(6));
      await phone.sendTo(mac);
      expect(
        mac.store.workTimer(area)!.elapsed(after(8)),
        const Duration(minutes: 3),
      );
    },
  );

  test('Custom area, occurrence and child use stable references; private trackers stay local', () async {
    const custom = Area(
      id: 'private:local',
      name: 'Read',
      scale: AreaScale.points,
    );
    phone.store.putArea(custom);
    final id = phone.store.addPlan(
      PlanDraft(
        title: 'Read a book',
        start: now,
        minutes: 720,
        rule: Recurrence(unit: RepeatUnit.day),
        areaId: custom.id,
      ),
    );
    final child = phone.store.addSubtask(id, now, title: 'Chapter 1');
    final targets = [
      WorkTarget.area(custom.id, now),
      WorkTarget.plan(id, now),
      WorkTarget.subtask(child),
    ];
    final hidden = WorkTarget.area('love', now);
    phone.store.startWorkTimer(hidden, now: now);
    for (final target in targets) {
      phone.store.startWorkTimer(
        target,
        now: now,
        endsAt: after(6),
        notify: true,
      );
    }
    await phone.sendTo(mac);
    final plan = mac.store.plansBetween(now, now).single;
    final remoteChild = mac.store.subtasks(plan.id, now).single.id;
    final copies = [
      WorkTarget.area(plan.plan.areaId!, now),
      WorkTarget.plan(plan.id, now),
      WorkTarget.subtask(remoteChild),
    ];
    expect(mac.store.workTimer(hidden), isNull);
    for (final target in copies) {
      expect(
        mac.store.workTimer(target)!.elapsed(after(9)),
        const Duration(minutes: 6),
      );
      expect(mac.store.workTimer(target)!.notify, isFalse);
    }
    mac.store.pauseWorkTimer(copies.last, now: after(2));
    await mac.sendTo(phone);
    expect(phone.store.pendingWorkTimers(after(3)), hasLength(2));
    expect(
      phone.store.workTimer(targets.last)!.accumulated,
      const Duration(minutes: 2),
    );
    phone.store.setPlanDone(
      phone.store.plansBetween(now, now).single,
      true,
      now: after(3),
    );
    await phone.sendTo(mac, twice: true);
    await mac.sendTo(phone, twice: true);
    for (final peer in [phone, mac]) {
      final list = peer == phone ? targets : copies;
      expect(peer.store.plansBetween(now, now).single.done, isTrue);
      expect(
        peer.store.workTimer(list[1])!.elapsed(after(20)),
        const Duration(minutes: 3),
      );
      expect(
        peer.store.workTimer(list[2])!.elapsed(after(20)),
        const Duration(minutes: 2),
      );
      expect(peer.store.workTimer(list.first)!.startedAt, now);
      expect(peer.sync.conflicts, isEmpty);
    }
    mac.store.setPlanDone(plan, false);
    await mac.sendTo(phone);
    expect(phone.store.plansBetween(now, now).single.done, isFalse);
    expect(phone.store.subtasks(id, now).single.id, targets.last.subtaskId);
    expect(phone.store.workTimer(targets[1])!.startedAt, isNull);
    expect(phone.store.workTimer(targets.last)!.startedAt, isNull);
  });

  test(
    'An offline start arriving after completion is paused on both devices',
    () async {
      final id = phone.store.addPlan(
        PlanDraft(title: 'Read', start: now, minutes: 720),
      );
      await phone.sendTo(mac);
      final item = mac.store.plansBetween(now, now).single;
      final target = WorkTarget.plan(id, now);
      phone.store.startWorkTimer(
        target,
        now: now,
        endsAt: after(10),
        notify: true,
      );
      await phone.sync.prepare();
      mac.store.setPlanDone(item, true);
      await mac.sync.prepare();
      await phone.sendTo(mac, twice: true);
      final stopped = mac.store.workTimer(WorkTarget.plan(item.id, now))!;
      expect(stopped.startedAt, isNull);
      expect(
        stopped.accumulated,
        lessThanOrEqualTo(const Duration(minutes: 10)),
      );
      await mac.sendTo(phone, twice: true);
      await phone.sendTo(mac, twice: true);
      expect(phone.store.plansBetween(now, now).single.done, isTrue);
      expect(phone.store.workTimer(target)!.startedAt, isNull);
      expect(
        phone.store.workTimer(target)!.accumulated,
        mac.store.workTimer(WorkTarget.plan(item.id, now))!.accumulated,
      );
      expect(phone.store.pendingWorkTimers(after(1)), isEmpty);
    },
  );

  test(
    'Old completion cleanup does not erase work or echo until undo',
    () async {
      final id = phone.store.addPlan(
        PlanDraft(title: 'Read', start: now, minutes: 720),
      );
      final child = phone.store.addSubtask(id, now, title: 'First');
      final targets = [WorkTarget.plan(id, now), WorkTarget.subtask(child)];
      for (final target in targets) {
        phone.store.startWorkTimer(target, now: now);
        phone.store.pauseWorkTimer(target, now: after(4));
      }
      await phone.sync.prepare();
      final work =
          [
                for (final packet in phone.packets)
                  JournalRecord.decode(utf8.decode(packet.$2)),
              ]
              .where(
                (record) => record.kind == 'timer' || record.kind == 'subtask',
              )
              .toList();
      expect(work, hasLength(3));
      await phone.sendTo(mac);
      final item = phone.store.plansBetween(now, now).single;
      phone.store.setPlanDone(item, true, now: after(5));
      await phone.sendTo(mac);

      for (final row in work) {
        // Historical v2 tombstones used a random revision ID for automatic cleanup.
        final deleted = row.edit(_desktop, const {}, deleted: true);
        final revision = deleted.heads['deleted']!.single;
        final legacy = JournalRecord(row.id, row.kind, {
          ...deleted.heads,
          'deleted': [
            FieldRevision(SyncChange.uuid(), _desktop, revision.clock, '1'),
          ],
        });
        for (var retry = 0; retry < 2; ++retry) {
          expect(
            await phone.sync.receive(
              _desktop,
              SyncChange.uuid(),
              legacy.bytes(),
            ),
            isTrue,
          );
        }
      }
      await phone.sync.prepare();
      expect(phone.packets, isEmpty);
      expect(phone.sync.conflicts, isEmpty);
      expect(phone.store.subtaskById(child)!.title, 'First');
      for (final target in targets) {
        expect(
          phone.store.workTimer(target)!.accumulated,
          const Duration(minutes: 4),
        );
      }

      phone.store.setPlanDone(item, false);
      await phone.sync.prepare();
      final restored = phone.packets.map(
        (p) => JournalRecord.decode(utf8.decode(p.$2)),
      );
      for (final row in work) {
        final live = restored.singleWhere((r) => r.id == row.id);
        expect(live.deleted, isFalse);
        expect(live.heads['deleted']!.single.clock[_desktop], 1);
      }
    },
  );

  test(
    'Explicit removal before completion still reaches a closed task',
    () async {
      final id = phone.store.addPlan(
        PlanDraft(title: 'Read', start: now, minutes: 720),
      );
      final child = phone.store.addSubtask(id, now, title: 'First');
      final parent = WorkTarget.plan(id, now);
      phone.store.startWorkTimer(parent, now: now);
      phone.store.startWorkTimer(WorkTarget.subtask(child), now: now);
      await phone.sendTo(mac);
      final item = mac.store.plansBetween(now, now).single;
      final target = WorkTarget.plan(item.id, now);
      final copy = mac.store.subtasks(item.id, now).single;
      phone.store.resetWorkTimer(parent);
      phone.store.removeSubtask(child);
      phone.store.setPlanDone(phone.store.plansBetween(now, now).single, true);
      await phone.sendTo(mac, twice: true);
      await mac.sendTo(phone, twice: true);
      expect(mac.store.workTimer(target), isNull);
      expect(mac.store.subtaskById(copy.id), isNull);
      expect(mac.store.workTimer(WorkTarget.subtask(copy.id)), isNull);
      expect(phone.store.workTimer(parent), isNull);
      expect(phone.store.subtaskById(child), isNull);
      expect(phone.sync.conflicts, isEmpty);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test(
    'A concurrent reset beats a paused version and a subsequent start works',
    () async {
      phone.store.startWorkTimer(
        area,
        now: now,
        endsAt: after(12),
        notify: true,
      );
      await phone.sendTo(mac);
      phone.store.resetWorkTimer(area);
      mac.store.pauseWorkTimer(area, now: after(2));
      await phone.sync.prepare();
      await mac.sync.prepare();
      await phone.sendTo(mac);
      await mac.sendTo(phone);
      expect(phone.store.workTimer(area), isNull);
      expect(mac.store.workTimer(area), isNull);
      mac.store.startWorkTimer(area, now: after(4));
      await mac.sendTo(phone);
      expect(
        phone.store.workTimer(area)!.elapsed(after(6)),
        const Duration(minutes: 2),
      );
    },
  );

  test(
    'Malformed snapshots cannot create a timer or enable an alert',
    () async {
      const key = 'area:work:2026-12-20';
      final payload = {
        'target': key,
        'elapsedUs': 0,
        'startedUs': now.microsecondsSinceEpoch,
        'endsUs': after(10).microsecondsSinceEpoch,
        'origin': _phone,
      };
      for (final change in [
        {'elapsedUs': -1},
        {'elapsedUs': 1.2},
        {'target': 'area:work:2026-02-29'},
        {'target': 'area:love:2026-12-20'},
        {'target': 'area:cycle:2026-12-20'},
        {'target': 'area:sport:2026-12-20'},
        {'origin': null},
        {'origin': 'desktop'},
        {'startedUs': null},
        {'endsUs': now.microsecondsSinceEpoch},
        {'notify': true},
        {'sound': 'dew'},
      ]) {
        final updated = {...payload, ...change};
        final record = JournalRecord(
          journalId(_profile, 'timer', key),
          'timer',
          {},
        ).edit(_phone, {'timer': jsonEncode(updated)});
        expect(
          await mac.sync.receive(_phone, SyncChange.uuid(), record.bytes()),
          isFalse,
        );
        expect(mac.store.workTimer(area), isNull);
        expect(mac.store.pendingWorkTimers(now), isEmpty);
      }
    },
  );
}
