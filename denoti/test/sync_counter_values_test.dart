import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final day = DateTime(2025, 10, 26), other = DateTime(2025, 10, 25);
  late JournalTestClient mac, phone;
  JournalTestClient client(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)
        ..reminders = true
        ..counter = true
        ..relationships = true;
  int count(JournalTestClient c, DateTime d) =>
      c.store.readTracking(d, d)[d]?.count ?? 0;
  setUp(() async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = client(a, b);
    phone = client(b, a);
    mac.store.setTrackerSettings(const TrackerSettings(counter: true));
    await mac.sync.enable();
    await phone.sync.enable();
    await mac.send(phone);
  });

  test(
    'Joining existing histories adds each value once across re-enrollment',
    () async {
      mac.relationships = phone.relationships = false;
      mac.store.saveCounter(day, 2);
      phone.store.saveCounter(day, 1);
      await mac.send(phone);
      await phone.send(mac);
      expect(count(phone, day), 1);
      expect(count(mac, day), 2);
      mac.relationships = phone.relationships = true;
      await mac.send(phone);
      await phone.send(mac);
      expect(count(phone, day), 3);
      expect(count(mac, day), 3);
      await phone.sync.disable();
      await phone.sync.enable();
      await phone.send(mac);
      await mac.send(phone);
      expect(count(phone, day), 3);
      expect(count(mac, day), 3);
    },
  );

  test('Concurrent taps add once per device and day, including offline decrement and reset', () async {
    mac.store
      ..saveCounter(day, 2)
      ..saveCounter(other, 5);
    await mac.send(phone);
    mac.store.saveCounter(day, 3);
    phone.store.saveCounter(day, 3);
    await mac.send(phone);
    await phone.send(mac);
    for (final c in [mac, phone]) {
      expect(count(c, day), 4);
      expect(count(c, other), 5);
      expect(c.sync.conflicts, isEmpty);
    }
    mac.store.saveCounter(day, 3);
    phone.store.saveCounter(day, 5);
    await phone.send(mac);
    await mac.send(phone);
    for (final c in [mac, phone]) {
      expect(count(c, day), 4);
    }
    phone.store.saveCounter(day, 0);
    await phone.send(mac);
    expect(mac.store.readTracking(day, day), isEmpty);
    mac.store.saveCounter(day, 1);
    await mac.send(phone);
    expect(count(phone, day), 1);
    expect(count(phone, other), 5);
  });

  test(
    'History survives a restart, a cleared row and stale delivery',
    () async {
      final dir = Directory.systemTemp.createTempSync('counter-daily-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone.close();
      phone = client(phone.id, mac.id, dir);
      await phone.sync.enable();
      mac.store.saveCounter(day, 7);
      await mac.sync.prepare();
      final first = mac.records.single;
      mac.packets.clear();
      mac.store.saveCounter(day, 0);
      await mac.send(phone);
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), first.bytes()),
        isTrue,
      );
      expect(count(phone, day), 0);
      mac.store.saveCounter(day, 4);
      await mac.send(phone);
      phone.close();
      phone = client(phone.id, mac.id, dir);
      await phone.sync.enable();
      expect(count(phone, day), 4);
      expect(phone.records, isEmpty);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('An upgrade seeds pre-existing history without exposing private fields or drafts', () async {
    mac.relationships = false;
    mac.store
      ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
      ..saveCounter(day, 6)
      ..saveCycleDay(day, const TrackDay(pain: true, feeling: 2))
      ..saveCycleDay(other, const TrackDay(flow: 2));
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    phone.store
      ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
      ..saveCycleDay(day, const TrackDay(tired: true))
      ..writeDraft(
        day,
        const DaySnapshot(
          entry: (mood: null, note: 'unfinished'),
          tracking: TrackDay(tired: true),
        ),
      );
    mac.relationships = true;
    await mac.sync.prepare();
    final last = mac.records.single;
    expect(last.kind, 'counterValue');
    expect(last.values(), {
      'day': '2025-10-26',
      'source': mac.id,
      'delta': '6',
    });
    await mac.send(phone);
    expect(
      phone.store.readTracking(day, day)[day],
      const TrackDay(tired: true, count: 6),
    );
    expect(
      phone.store.readDraft(day)?.tracking,
      const TrackDay(tired: true, count: 6),
    );
    expect(phone.store.readDraft(day)?.entry.note, 'unfinished');
    expect(phone.store.readBetween(day, day), isEmpty);
    phone.store.saveCycleDay(day, const TrackDay(flow: 1));
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.store.saveCounter(day, 0);
    await phone.send(mac);
    expect(
      mac.store.readTracking(day, day)[day],
      const TrackDay(pain: true, feeling: 2),
    );
    expect(phone.store.readTracking(day, day)[day], const TrackDay(flow: 1));
  });

  test('An incoming count preserves uncommitted taps in a draft', () async {
    mac.store.saveCounter(day, 3);
    await mac.send(phone);
    phone.store.writeDraft(
      day,
      const DaySnapshot(
        entry: (mood: null, note: 'pending'),
        tracking: TrackDay(count: 4),
      ),
    );
    mac.store.saveCounter(day, 4);
    await mac.send(phone);
    expect(count(phone, day), 4);
    expect(phone.store.readDraft(day)?.tracking.count, 5);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  test(
    'Bad contribution, writer, date, key and tombstone are rejected atomically',
    () async {
      mac.store.saveCounter(day, 3);
      await mac.sync.prepare();
      final r = mac.records.single;
      for (final bad in [
        r.edit(mac.id, {'delta': '-0'}),
        r.edit(mac.id, {'delta': '2147483648'}),
        r.edit(mac.id, {'day': '2025-02-29'}),
        r.edit(mac.id, {'day': '2025-10-25'}),
        r.edit(mac.id, {'source': SyncChange.uuid()}),
        r.edit(SyncChange.uuid(), {'delta': '4'}),
        r.edit(mac.id, {}, deleted: true),
        JournalRecord(SyncChange.uuid(), r.kind, r.heads),
      ]) {
        expect(
          await phone.sync.receive(mac.id, SyncChange.uuid(), bad.bytes()),
          isFalse,
        );
      }
      expect(phone.store.readTracking(other, day), isEmpty);
      await mac.send(phone);
      expect(count(phone, day), 3);
    },
  );

  test(
    'Two offline edits at the bounds converge and leave the next tap usable',
    () async {
      mac.store.saveCounter(day, 998);
      await mac.send(phone);
      for (final (a, b, total) in [
        (999, 999, 999),
        (998, null, 998),
        (0, null, 0),
        (1, null, 1),
        (0, 0, 0),
        (1, null, 1),
      ]) {
        mac.store.saveCounter(day, a);
        if (b != null) phone.store.saveCounter(day, b);
        await mac.send(phone);
        await phone.send(mac);
        expect(count(mac, day), total);
        expect(count(phone, day), total);
      }
    },
  );
}
