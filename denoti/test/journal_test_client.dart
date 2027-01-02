import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class JournalTestClient {
  JournalTestClient(this.id, String peer, {this.directory})
    : store = directory == null
          ? JournalStore.memory()
          : JournalStore.open(directory) {
    sync = store.openSync(
      profileId: profile,
      deviceId: id,
      peers: () => [peer],
      supportsAreaEntries: (_) => areas,
      supportsGoals: (_) => goals,
      supportsReminders: (_) => reminders,
      supportsAlarms: (_) => alarms,
      supportsCounter: (_) => counter,
      supportsRelationships: (_) => relationships,
      supportsPreferences: (_) => preferences,
      supportsHolidayPreferences: (_) => holidayPreferences,
      supportsStatsPreferences: (_) => statsPreferences,
      supportsHealthDays: (_) => healthDays,
      supportsWorkoutSessions: (_) => workoutSessions,
      supportsNoteFolders: (_) => noteFolders,
      supportsNoteSort: (_) => noteSort,
      supportsNoteFolderColors: (_) => noteFolderColors,
      seal: (target, op, bytes) async {
        expect(target, peer);
        packets.add((op, JournalRecord.decode(utf8.decode(bytes))));
        return Uint8List(40);
      },
    );
    addTearDown(close);
  }

  static final profile = SyncChange.uuid();
  final String id;
  final Directory? directory;
  bool areas = true, goals = true, reminders = false, alarms = false;
  bool counter = false, relationships = false, preferences = false;
  bool holidayPreferences = false;
  bool statsPreferences = false;
  bool healthDays = false;
  bool workoutSessions = false;
  bool noteFolders = false;
  bool noteSort = false;
  bool noteFolderColors = false;
  final JournalStore store;
  bool _closed = false;
  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    store.close();
  }

  late final JournalSync sync;
  final packets = <(String, JournalRecord)>[];
  Iterable<JournalRecord> get records => packets.map((p) => p.$2);

  Future<void> send(JournalTestClient other, {bool confirm = false}) async {
    await sync.prepare();
    for (final (op, record) in packets) {
      for (var i = 0; i < 2; i++) {
        expect(
          await other.sync.receive(id, op, record.bytes()),
          isTrue,
          reason: record.kind,
        );
      }
    }
    if (confirm) _confirmDelivery(other.id);
    packets.clear();
  }

  // Disk-backed clients can settle receipts after both copies were accepted.
  void _confirmDelivery(String peer) {
    if (packets.isNotEmpty) {
      final db = sqlite3.open('${directory!.path}/denoti.sqlite');
      SyncOutbox? outbox;
      try {
        db.execute('PRAGMA foreign_keys=ON');
        outbox = SyncOutbox.attached(db, profileId: profile, localDeviceId: id);
        final route = QueuedDelivery(outbox, peer, null);
        for (final (op, _) in packets) {
          expect(route.confirm(op, inFlight: true), isTrue);
          expect(outbox.clearSettlement(peer, op), isTrue);
        }
      } finally {
        outbox?.close();
        db.close();
      }
    }
    expect(sync.pendingFor(peer), 0);
    expect(sync.needsSettlement(peer), isFalse);
  }
}
