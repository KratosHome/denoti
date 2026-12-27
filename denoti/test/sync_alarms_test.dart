import 'dart:io';

import 'package:denoti/data/alarm_schedule.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final monday = DateTime(2026, 12, 21);
  late JournalTestClient mac, phone;
  JournalTestClient client(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)
        ..reminders = true
        ..alarms = true;

  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = client(a, b);
    phone = client(b, a);
  });

  Future<void> start() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  AlarmDraft alarm({
    int at = 420,
    String? sound,
    bool snooze = true,
    Recurrence? rule,
  }) => AlarmDraft(
    title: 'Morning',
    start: monday,
    minutes: at,
    rule: rule ?? Recurrence(unit: RepeatUnit.week, weekdays: {1, 3, 5}),
    snooze: snooze,
    sound: sound,
  );
  List<Map<String, Object>> queue(JournalTestClient c) =>
      plannedAlarms(c.store, monday);

  test(
    'A +73 peer gets no alarm until all dependencies are supported',
    () async {
      mac.alarms = false;
      mac.store.addAlarm(alarm(sound: 'chime'));
      await start();
      expect(mac.records, isEmpty);
      mac
        ..alarms = true
        ..reminders = false;
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.reminders = true;
      await mac.sync.prepare();
      final record = mac.records.single;
      expect(record.kind, 'alarm');
      expect(record.values()['ringOn'], mac.id);
      expect(record.encode(), isNot(contains('chime')));
      await mac.send(phone);
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      expect(phone.store.alarms().single.draft.sound, isNull);
      expect(queue(phone), isEmpty);
      expect(queue(mac).single['weekdays'], [1, 3, 5]);
      expect(
        () => phone.sync.sendAlarmTo(
          mac.id,
          alarm(),
          id: phone.store.alarms().single.id,
        ),
        throwsStateError,
      );
    },
  );

  test(
    'Repeat, edit, local sound, pause, re-enable and delete survive replay',
    () async {
      await start();
      final id = mac.store.addAlarm(alarm(sound: 'dew'));
      await mac.send(phone);
      final peer = phone.store.alarms().single.id;
      mac.store.updateAlarm(id, alarm(sound: 'chime'));
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      phone.store.updateAlarm(
        peer,
        alarm(
          at: 500,
          snooze: false,
          rule: Recurrence(unit: RepeatUnit.day, interval: 2, count: 3),
        ),
      );
      await phone.send(mac);
      expect(queue(phone), isEmpty);
      final slots = queue(mac);
      expect(slots.map((s) => s['date']), [
        [2026, 12, 21, 8, 20],
        [2026, 12, 23, 8, 20],
        [2026, 12, 25, 8, 20],
      ]);
      expect(slots.map((s) => s['snooze']), everyElement(isFalse));
      expect(slots.map((s) => s['sound']), everyElement('chime'));
      final old = mac.store.pendingAlarmCancellations;
      expect(old.keys, [id]);
      phone.store.pauseAlarm(peer, true);
      await phone.send(mac);
      expect(queue(mac), isEmpty);
      mac.store.acknowledgeAlarmCancellations(old);
      expect(mac.store.pendingAlarmCancellations.keys, [id]);
      phone.store.pauseAlarm(peer, false);
      await phone.send(mac);
      expect(queue(mac), hasLength(3));
      phone.store.removeAlarm(peer);
      await phone.send(mac);
      expect(mac.store.alarms(), isEmpty);
      expect(mac.store.pendingAlarmCancellations.keys, [id]);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test(
    'Transfer waits for OS cancellation across restart and concurrent edits',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-alarm-');
      addTearDown(() => dir.deleteSync(recursive: true));
      mac.close();
      mac = client(mac.id, phone.id, dir);
      final id = mac.store.addAlarm(alarm());
      await start();
      await mac.send(phone);
      final peer = phone.store.alarms().single.id;
      expect(
        () => mac.sync.sendAlarmTo(SyncChange.uuid(), alarm(), id: id),
        throwsStateError,
      );
      mac.sync.sendAlarmTo(phone.id, alarm(), id: id);
      expect(queue(mac), isEmpty);
      await mac.send(phone);
      expect(queue(phone), isEmpty);
      phone.store.updateAlarm(peer, alarm(at: 510));
      await phone.send(mac);
      expect(mac.store.alarms().single.transferPending, isTrue);
      mac.close();
      mac = client(mac.id, phone.id, dir);
      await mac.sync.enable();
      expect(queue(mac), isEmpty);
      await mac.send(phone);
      expect(queue(phone), isEmpty);
      mac.store.acknowledgeAlarmCancellations(
        mac.store.pendingAlarmCancellations,
      );
      await mac.send(phone);
      expect(queue(mac), isEmpty);
      expect(queue(phone).single['date'], [2026, 12, 21, 8, 30]);
      expect(phone.sync.conflicts, isEmpty);
      phone.sync.sendAlarmTo(mac.id, alarm(), id: peer);
      phone.store.acknowledgeAlarmCancellations(
        phone.store.pendingAlarmCancellations,
      );
      await phone.send(mac);
      expect(queue(phone), isEmpty);
      expect(queue(mac), hasLength(1));
    },
  );

  test('Two different alarms in the same minute remain independent', () async {
    await start();
    mac.store.addAlarm(alarm());
    phone.store.addAlarm(alarm());
    await mac.send(phone);
    await phone.send(mac);
    for (final c in [mac, phone]) {
      expect(c.store.alarms(), hasLength(2));
      expect(queue(c), hasLength(1));
    }
    await mac.sync.disable();
    expect(queue(mac), hasLength(1));
  });

  test(
    'Malformed schedules, destinations and flags do not overwrite an alarm',
    () async {
      mac.store.addAlarm(alarm());
      await start();
      final original = mac.records.single;
      await mac.send(phone);
      for (final bad in <String, String?>{
        'schedule': '["2026-12-21",1440,"day",1,0,null,null,null,null]',
        'title': ' ',
        'snooze': '2',
        'paused': null,
        'ringOn': 'not-a-device',
      }.entries) {
        final edited = original.edit(mac.id, {bad.key: bad.value});
        expect(
          await phone.sync.receive(mac.id, SyncChange.uuid(), edited.bytes()),
          isFalse,
          reason: bad.key,
        );
      }
      expect(phone.store.alarms().single.draft.minutes, 420);
      expect(queue(phone), isEmpty);
    },
  );

  test(
    'Concurrent schedule choices are atomic and keep one ringing device',
    () async {
      final id = mac.store.addAlarm(alarm());
      await start();
      await mac.send(phone);
      mac.store.updateAlarm(id, alarm(at: 600));
      phone.store.updateAlarm(
        phone.store.alarms().single.id,
        alarm(at: 700, rule: Recurrence(unit: RepeatUnit.once)),
      );
      await mac.send(phone);
      await phone.send(mac);
      final conflict = mac.sync.conflicts.single;
      expect(conflict.field, 'schedule');
      await mac.sync.resolve(
        conflict,
        conflict.variants
            .singleWhere((v) => v.deviceId == phone.id)
            .operationId,
      );
      await mac.send(phone);
      expect(queue(phone), isEmpty);
      expect(queue(mac).single['date'], [2026, 12, 21, 11, 40]);
      expect(mac.store.alarms().single.draft.rule.unit, RepeatUnit.once);
      expect(phone.sync.conflicts, isEmpty);
    },
  );
}
