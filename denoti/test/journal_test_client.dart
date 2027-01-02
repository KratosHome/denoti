import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

class JournalTestClient {
  JournalTestClient(this.id, String peer, {Directory? directory})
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

  Future<void> send(JournalTestClient other) async {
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
    packets.clear();
  }
}
