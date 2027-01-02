import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  test('Replaying sleep and workouts after both journals reopen preserves manual entries', () async {
    final root = Directory.systemTemp.createTempSync('denoti-health-replay-');
    addTearDown(() => root.deleteSync(recursive: true));
    JournalTestClient open(String id, String peer) =>
        JournalTestClient(id, peer, directory: Directory('${root.path}/$id'))
          ..healthDays = true
          ..workoutSessions = true;
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    var phone = open(a, b), mac = open(b, a);
    await phone.sync.enable();
    await mac.sync.enable();

    final day = DateTime(2027, 1, 2);
    final profile = JournalTestClient.profile;
    const manual = {
      'sport': AreaEntry(
        scale: AreaScale.faces,
        duration: 15,
        note: 'Stretching',
      ),
      'sleep': AreaEntry(scale: AreaScale.faces, note: 'Rested'),
    };
    mac.store.saveDay(day, (mood: null, note: ''), manual);
    await mac.send(phone, confirm: true);
    expect(phone.store.readAreasBetween(day, day)[day], manual);

    const sessions = [
      (kind: WorkoutKind.running, duration: Duration(minutes: 20)),
      (kind: WorkoutKind.running, duration: Duration(minutes: 20)),
      (kind: WorkoutKind.walking, duration: Duration(minutes: 10)),
    ];
    final summary = HealthDaySummary.fromWorkouts(sessions).copyWith(
      night: const Duration(hours: 7, minutes: 21),
      nap: const Duration(minutes: 19),
    );
    phone.store.updateHealthDays(
      profile,
      day,
      day,
      {day: summary},
      sleep: true,
      workouts: true,
    );
    await phone.sync.prepare();
    final packets = [...phone.packets];
    expect(
      phone.records.map((r) => r.kind),
      unorderedEquals(['healthDay', 'healthDay', 'workoutDay']),
    );
    await phone.send(mac, confirm: true);

    void checkJournals() {
      for (final client in [phone, mac]) {
        final store = client.store;
        final value = store.healthDays(profile, day, day)[day]!;
        expect(value, summary);
        expect(value.sleep, const Duration(hours: 7, minutes: 40));
        expect(value.sport, const Duration(minutes: 50));
        expect(value.workoutSessions, sessions);
        expect(store.readAreasBetween(day, day)[day], manual);
        expect(client.sync.conflicts, isEmpty);
      }
    }

    checkJournals();
    final received = mac.sync.diagnosticCounts.received;
    phone.close();
    mac.close();
    phone = open(a, b);
    mac = open(b, a);
    checkJournals();

    final revision = mac.store.healthChanges.value;
    for (final (operation, record) in packets.reversed) {
      expect(await mac.sync.receive(a, operation, record.bytes()), isTrue);
    }
    expect(mac.sync.diagnosticCounts.received, received);
    // A fresh envelope for an existing version must also be idempotent.
    for (final (_, record) in packets) {
      expect(
        await mac.sync.receive(a, SyncChange.uuid(), record.bytes()),
        isTrue,
      );
    }
    expect(mac.store.healthChanges.value, revision);
    checkJournals();
    for (final client in [phone, mac]) {
      await client.sync.prepare();
      expect(client.records, isEmpty);
      expect(client.sync.pendingCount, 0);
      expect(client.sync.settlementCount, 0);
    }
  });
}
