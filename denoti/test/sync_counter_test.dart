import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final day = DateTime(2025, 12, 12);
  const on = TrackerSettings(counter: true, emoji: '🍒');
  const cycle = TrackerSettings(
    cycle: true,
    cycleLength: 27,
    periodLength: 4,
    reminders: true,
    reminderMinutes: 545,
  );
  late JournalTestClient mac, phone;
  JournalTestClient open(String local, String peer, [Directory? path]) =>
      JournalTestClient(local, peer, directory: path)
        ..reminders = true
        ..counter = true;
  setUp(() {
    final left = SyncChange.uuid(), right = SyncChange.uuid();
    mac = open(left, right);
    phone = open(right, left);
  });
  Future<void> enable() async {
    await phone.sync.enable();
    await mac.sync.enable();
  }

  test(
    'Existing enabled counter seeds a +74 phone without a default-off race',
    () async {
      mac.counter = false;
      mac.store
        ..setTrackerSettings(on)
        ..saveCounter(day, 3);
      phone.store
        ..setTrackerSettings(cycle)
        ..saveCycleDay(day, const TrackDay(flow: 2, pain: true));
      await enable();
      expect(mac.records, isEmpty);
      expect(phone.records, isEmpty);
      mac.counter = true;
      await mac.sync.prepare();
      final record = mac.records.single;
      expect(record.kind, 'counterSettings');
      expect(record.values(), {'enabled': '1', 'emoji': on.emoji});
      expect(
        record.heads.keys,
        unorderedEquals(['enabled', 'emoji', 'deleted']),
      );
      await mac.send(phone);
      expect(
        phone.store.trackerSettings,
        cycle.copyWith(counter: true, emoji: on.emoji),
      );
      expect(
        phone.store.readTracking(day, day).values.single,
        const TrackDay(flow: 2, pain: true),
      );
      phone.store.saveCounter(day, 1);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      expect(
        mac.store.readTracking(day, day).values.single,
        const TrackDay(count: 3),
      );
      expect(mac.sync.conflicts, isEmpty);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'Turning off and back on preserves local history after reopening SQLite',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-settings-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone.close();
      phone = open(phone.id, mac.id, dir);
      mac.store.setTrackerSettings(on);
      await enable();
      await mac.send(phone);
      phone.store
        ..saveCounter(day, 7)
        ..setTrackerSettings(on.copyWith(counter: false));
      await phone.send(mac);
      expect(mac.store.trackerSettings.counter, isFalse);
      phone.close();
      phone = open(phone.id, mac.id, dir);
      await phone.sync.enable();
      expect(phone.store.trackerSettings.counter, isFalse);
      mac.store.setTrackerSettings(on.copyWith(emoji: '🔥'));
      await mac.send(phone);
      expect(phone.store.trackerSettings, on.copyWith(emoji: '🔥'));
      expect(phone.store.readTracking(day, day).values.single.count, 7);
      expect(mac.store.readTracking(day, day), isEmpty);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
    },
  );

  test(
    'Cycle-only edits, private days and unknown symbols stay local',
    () async {
      await enable();
      mac.store
        ..setTrackerSettings(cycle)
        ..saveCycleDay(day, const TrackDay(flow: 3, feeling: 2));
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.store.setTrackerSettings(
        cycle.copyWith(counter: true, emoji: 'custom local'),
      );
      await mac.sync.prepare();
      expect(mac.records.single.values(), {'enabled': '1', 'emoji': null});
      await mac.send(phone);
      expect(phone.store.trackerSettings, const TrackerSettings(counter: true));
      expect(phone.store.readTracking(day, day), isEmpty);
      mac.store.setTrackerSettings(
        mac.store.trackerSettings.copyWith(cycleLength: 31, reminders: false),
      );
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
    },
  );

  test('Counter does not override an intentionally hidden area or accept arbitrary text', () async {
    mac.store.setTrackerSettings(on);
    phone.store.removeArea('love');
    await enable();
    final record = mac.records.single;
    for (final bad in [
      record.edit(mac.id, {'enabled': 'true'}),
      record.edit(mac.id, {'emoji': 'arbitrary text'}),
      record.edit(mac.id, {}, deleted: true),
      JournalRecord(SyncChange.uuid(), record.kind, record.heads),
    ]) {
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), bad.bytes()),
        isFalse,
      );
    }
    expect(phone.store.trackerSettings.counter, isFalse);
    await mac.send(phone);
    expect(phone.store.trackerSettings.counter, isTrue);
    expect(
      phone.store.listAreas().any((area) => area.id == 'love' && area.visible),
      isFalse,
    );
  });

  test(
    'Independent offline changes to the symbol and visibility merge',
    () async {
      mac.store.setTrackerSettings(on);
      await enable();
      await mac.send(phone);
      mac.store.setTrackerSettings(on.copyWith(counter: false));
      phone.store.setTrackerSettings(on.copyWith(emoji: '✨'));
      await mac.send(phone);
      await phone.send(mac);
      for (final side in [mac, phone]) {
        expect(side.sync.conflicts, isEmpty);
        expect(
          side.store.trackerSettings,
          on.copyWith(counter: false, emoji: '✨'),
        );
      }
    },
  );
}
