import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final profile = SyncChange.uuid();
  final phone = SyncChange.uuid();
  final mac = SyncChange.uuid();
  late Directory dir;
  late JournalStore store;
  late Database db;
  late List<String> sealed;

  JournalSync attach({String? profileId, String? deviceId}) => store.openSync(
    profileId: profileId ?? profile,
    deviceId: deviceId ?? phone,
    peers: () => [mac],
    seal: (_, operation, _) async {
      sealed.add(operation);
      return Uint8List(40);
    },
  );

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti-consent-');
    store = JournalStore.open(dir);
    db = sqlite3.open('${dir.path}/denoti.sqlite');
    sealed = [];
  });

  tearDown(() {
    db.close();
    store.close();
    dir.deleteSync(recursive: true);
  });

  test(
    'Upgrading live sync requires consent and preserves pending changes',
    () async {
      db.execute('''
      CREATE TABLE sync_consent(
        scope TEXT PRIMARY KEY, dirty INTEGER NOT NULL DEFAULT 0
      );
    ''');
      db.execute('INSERT INTO sync_consent(scope) VALUES(?)', [
        '$profile/$phone',
      ]);
      store.save(DateTime(2026, 12, 20), (mood: 4, note: 'Day'));
      final legacy = attach();
      expect(legacy.enabled, isTrue);
      expect(legacy.queuedDelivery, isFalse);
      await legacy.prepare();
      expect(legacy.pendingCount, 1);
      legacy.close();
      store.close();

      store = JournalStore.open(dir);
      final resumed = attach();
      expect(resumed.enabled, isTrue);
      expect(resumed.queuedDelivery, isFalse);
      await resumed.enable();
      expect(resumed.queuedDelivery, isTrue);
      expect(resumed.pendingCount, 1);
      resumed.close();
      store.close();

      store = JournalStore.open(dir);
      final upgraded = attach();
      addTearDown(upgraded.close);
      expect(upgraded.queuedDelivery, isTrue);
      await upgraded.prepare();
      expect(upgraded.pendingCount, 1);
      expect(sealed, hasLength(1));
      expect(db.userVersion, 16);
    },
  );

  test(
    'Queue consent is scoped to one profile and device and cleared on disable',
    () async {
      final sync = attach();
      expect(sync.queuedDelivery, isFalse);
      await sync.enable();
      expect(sync.queuedDelivery, isTrue);
      sync.close();

      for (final (profileId, deviceId) in [
        (SyncChange.uuid(), phone),
        (profile, SyncChange.uuid()),
      ]) {
        db.execute('INSERT INTO sync_consent(scope) VALUES(?)', [
          '$profileId/$deviceId',
        ]);
        final other = attach(profileId: profileId, deviceId: deviceId);
        expect(other.enabled, isTrue);
        expect(other.queuedDelivery, isFalse);
        await other.enable();
        expect(other.queuedDelivery, isTrue);
        await other.disable();
        expect(other.queuedDelivery, isFalse);
        other.close();
      }

      final original = attach();
      expect(original.queuedDelivery, isTrue);
      await original.disable();
      original.close();
      expect(db.select('SELECT * FROM sync_queue_consent'), isEmpty);
      final disabled = attach();
      addTearDown(disabled.close);
      expect(disabled.enabled, isFalse);
      expect(disabled.queuedDelivery, isFalse);
    },
  );
}
