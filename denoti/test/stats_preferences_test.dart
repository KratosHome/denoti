import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  test(
    'A counter card stays local without breaking shared card order',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final mac = JournalTestClient(a, b);
      final phone = JournalTestClient(b, a);
      for (final device in [mac, phone]) {
        device
          ..preferences = true
          ..statsPreferences = true;
        device.store.setTrackerSettings(const TrackerSettings(counter: true));
        await device.sync.enable();
      }
      mac.store.setStatsMetrics([...StatsMetric.defaults, StatsMetric.counter]);
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.store.setStatsMetrics([
        StatsMetric.timer,
        StatsMetric.counter,
        StatsMetric.tasks,
      ]);
      await mac.send(phone);
      expect(phone.store.statsMetrics, [StatsMetric.timer, StatsMetric.tasks]);
      phone.store.setStatsMetrics([StatsMetric.notes]);
      await phone.send(mac);
      expect(mac.store.statsMetrics, [StatsMetric.notes, StatsMetric.counter]);
      mac.store.setStatsMetrics([StatsMetric.counter]);
      expect(mac.store.statsMetrics, [StatsMetric.counter]);
      mac.store.setTrackerSettings(const TrackerSettings());
      expect(mac.store.statsMetrics, [StatsMetric.notes]);
      mac.store.setTrackerSettings(const TrackerSettings(counter: true));
      expect(mac.store.statsMetrics, [StatsMetric.counter]);
      mac.store.setStatsMetrics([StatsMetric.notes]);
      expect(mac.store.statsMetrics, [StatsMetric.notes]);
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test('Only explicit card order reaches compatible peers, without filters or journal data', () async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final mac = JournalTestClient(a, b)..preferences = true;
    final phone = JournalTestClient(b, a)
      ..preferences = true
      ..statsPreferences = true;
    await mac.sync.enable();
    await phone.sync.enable();
    expect(mac.records, isEmpty);
    expect(phone.records, isEmpty);
    const cards = [StatsMetric.entries, StatsMetric.timer, StatsMetric.tasks];
    mac.store.setStatsMetrics(cards);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    mac.statsPreferences = true;
    await mac.sync.prepare();
    expect(mac.records.single.kind, 'statsPreference');
    expect(mac.records.single.values(), {
      'key': 'metrics',
      'value': 'entries,timer,tasks',
    });
    await mac.send(phone);
    expect(phone.store.statsMetrics, cards);
    phone.store.setStatsMetrics(StatsMetric.defaults);
    await phone.send(mac);
    expect(mac.store.statsMetrics, StatsMetric.defaults);
    expect(phone.sync.conflicts, isEmpty);
  });
  test(
    'A peer must advertise both the base and the statistics extension',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final mac = JournalTestClient(a, b)..statsPreferences = true;
      final phone = JournalTestClient(b, a)..preferences = true;
      mac.store.setStatsMetrics([StatsMetric.sleep]);
      await mac.sync.enable();
      await phone.sync.enable();
      expect(mac.records, isEmpty);
      mac.preferences = true;
      await mac.sync.prepare();
      final (op, record) = mac.packets.single;
      expect(await phone.sync.receive(mac.id, op, record.bytes()), isFalse);
      expect(phone.store.statsMetrics, StatsMetric.defaults);
      phone.statsPreferences = true;
      await mac.send(phone);
      expect(phone.store.statsMetrics, [StatsMetric.sleep]);
    },
  );

  test(
    'Offline card changes conflict independently of the current theme',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final mac = JournalTestClient(a, b);
      final phone = JournalTestClient(b, a);
      for (final client in [mac, phone]) {
        client
          ..preferences = true
          ..statsPreferences = true;
        await client.sync.enable();
      }
      mac.store
        ..setStatsMetrics([StatsMetric.focus])
        ..setThemeKey('matcha');
      phone.store.setStatsMetrics([StatsMetric.sleep]);
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final conflict = mac.sync.conflicts.single;
      expect(conflict.title, 'metrics');
      expect(phone.store.themeKey, 'matcha');
      await mac.sync.resolve(
        conflict,
        conflict.variants.singleWhere((v) => v.value == 'sleep').operationId,
      );
      await mac.send(phone);
      for (final client in [mac, phone]) {
        expect(client.sync.conflicts, isEmpty);
        expect(client.store.statsMetrics, [StatsMetric.sleep]);
      }
    },
  );

  test('Malformed, empty and repeated metric identifiers are rejected', () {
    for (final value in [
      '',
      'tasks,tasks',
      'notes,',
      'counter',
      'name,my journal',
      'timer, timer',
    ]) {
      expect(StatsMetric.parse(value), isNull);
    }
  });
}
