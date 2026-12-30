import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

// Simulate the relay's queued response and optionally withhold the receipt.
// Close this connection too, so both journals fully restart.
Future<void> _deliver(
  Directory root,
  JournalTestClient mac,
  JournalTestClient phone, {
  bool loseReceipt = false,
  String? replaces,
}) async {
  final peer = phone.id;
  final op = mac.packets.single.$1;
  final db = sqlite3.open('${root.path}/${mac.id}/denoti.sqlite');
  try {
    db.execute('PRAGMA foreign_keys=ON');
    final outbox = SyncOutbox.attached(
      db,
      profileId: JournalTestClient.profile,
      localDeviceId: mac.id,
    );
    try {
      final route = QueuedDelivery(outbox, peer, null);
      expect(outbox.nextReplacement(peer), replaces);
      await route.flush(
        connected: () => true,
        settle: () async =>
            replaces != null && outbox.clearReplacement(peer, replaces),
        schedule: () {},
        submit: (id, _) async {
          expect(id, op);
          await mac.send(phone);
          return SubmissionResult.queued(
            DateTime.now().add(const Duration(days: 1)),
          );
        },
      );
      expect(mac.sync.queuedCount, 1);
      if (replaces != null) {
        expect(route.confirm(replaces, inFlight: false), isFalse);
        expect(mac.sync.queuedCount, 1);
      }
      if (!loseReceipt) {
        expect(route.confirm(op, inFlight: false), isTrue);
        expect(outbox.clearSettlement(peer, op), isTrue);
      }
    } finally {
      outbox.close();
    }
  } finally {
    db.close();
  }
}

void main() {
  for (final edited in [false, true]) {
    test(
      'After a lost receipt and a format pause, a restart restores only '
      '${edited ? 'the latest offline card order' : 'the unconfirmed card order'}',
      () async {
        final root = Directory.systemTemp.createTempSync('denoti-stats-sync-');
        addTearDown(() => root.deleteSync(recursive: true));
        final a = SyncChange.uuid(), b = SyncChange.uuid();
        JournalTestClient open(String id, String peer) =>
            JournalTestClient(
                id,
                peer,
                directory: Directory('${root.path}/$id'),
              )
              ..preferences = true
              ..statsPreferences = true;
        var mac = open(a, b), phone = open(b, a);
        await mac.sync.enable();
        await phone.sync.enable();

        mac.store.setThemeKey('matcha');
        await mac.sync.prepare();
        await _deliver(root, mac, phone);

        const initial = [StatsMetric.timer, StatsMetric.tasks];
        const latest = [StatsMetric.entries, StatsMetric.focus];
        mac.store.setStatsMetrics(initial);
        await mac.sync.prepare();
        final (oldId, oldRecord) = mac.packets.single;
        await _deliver(root, mac, phone, loseReceipt: true);
        expect(phone.store.statsMetrics, initial);
        expect(mac.sync.pendingCount, 1);

        mac.statsPreferences = false;
        await mac.sync.prepare();
        if (edited) {
          mac.store.setStatsMetrics([StatsMetric.sleep]);
          await mac.sync.prepare();
          mac.store.setStatsMetrics(latest);
        }
        expect(mac.records, isEmpty);
        mac.close();
        phone.close();
        mac = open(a, b)..statsPreferences = false;
        phone = open(b, a);
        await mac.sync.prepare();
        expect(mac.records, isEmpty);
        expect(mac.sync.queuedCount, 0);
        expect(mac.sync.needsSettlement(b), isTrue);
        expect(phone.store.statsMetrics, initial);

        mac.statsPreferences = true;
        await mac.sync.prepare();
        final record = mac.records.single;
        expect(record.kind, 'statsPreference');
        expect(
          record.values()['value'],
          edited ? 'entries,focus' : 'timer,tasks',
        );
        await _deliver(root, mac, phone, replaces: oldId);
        expect(mac.sync.needsSettlement(b), isFalse);

        // A delayed duplicate must not undo the order saved before restart.
        phone.close();
        phone = open(b, a);
        expect(await phone.sync.receive(a, oldId, oldRecord.bytes()), isTrue);

        for (final client in [mac, phone]) {
          await client.sync.prepare();
          expect(client.records, isEmpty);
          expect(client.sync.pendingCount, 0);
          expect(client.sync.settlementCount, 0);
          expect(client.sync.conflicts, isEmpty);
          expect(client.store.statsMetrics, edited ? latest : initial);
          expect(client.store.themeKey, 'matcha');
        }
      },
    );
  }
}
