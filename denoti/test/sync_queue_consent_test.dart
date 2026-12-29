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
    'A new enrollment reuses only this profile’s journal history after opt-in',
    () async {
      final note = store.saveNote(
        title: 'Keep',
        body: 'Local',
        links: const NoteLinks(),
      );
      final removed = store.saveNote(
        title: 'Remove',
        body: 'Old',
        links: const NoteLinks(),
      );
      final first = attach();
      await first.enable();
      store.deleteNote(removed.id);
      await first.prepare();
      first.close();

      String record(String owner, String device) =>
          db
                  .select(
                    '''
      SELECT record_id FROM sync_items WHERE scope=? AND kind='note' AND local_id=?
    ''',
                    ['$owner/$device', note.id.toString()],
                  )
                  .single['record_id']
              as String;

      final original = record(profile, phone);
      final unrelated = SyncChange.uuid();
      final other = attach(profileId: unrelated);
      await other.enable();
      expect(record(unrelated, phone), isNot(original));
      other.close();

      final fresh = SyncChange.uuid();
      final resumed = attach(deviceId: fresh);
      addTearDown(resumed.close);
      expect(resumed.enabled, isFalse);
      expect(resumed.pendingCount, 0);
      final oldIds = sealed.toSet();
      sealed.clear();
      await resumed.prepare();
      expect(sealed, isEmpty);
      await resumed.enable();
      expect(record(profile, fresh), original);
      // No peer history is carried over to the new relationship.
      expect(sealed, hasLength(1));
      expect(oldIds, isNot(contains(sealed.single)));
      expect(db.userVersion, 16);
    },
  );

  test(
    'Recovery follows the earliest effective lease among approved peers',
    () async {
      final tablet = SyncChange.uuid();
      final peers = [mac, tablet];
      final sync = store.openSync(
        profileId: profile,
        deviceId: phone,
        peers: () => peers,
        seal: (_, _, _) async => Uint8List(40),
      );
      addTearDown(sync.close);
      store.save(DateTime(2026, 12, 20), (mood: 4, note: 'Day'));
      await sync.enable();
      expect(sync.pendingCount, 2);
      expect(sync.nextRecoveryAt, isNull);

      final now = DateTime.now().millisecondsSinceEpoch;
      final first = now + 60000;
      final later = now + 120000;
      // A confirmed lease replaces the local attempt deadline. A lost
      // response on a different route must still schedule its own recovery.
      db.execute(
        'UPDATE sync_pending SET attempt_until=?, queued_until=? WHERE device_id=?',
        [now - 1, later, mac],
      );
      db.execute('UPDATE sync_pending SET attempt_until=? WHERE device_id=?', [
        first,
        tablet,
      ]);
      expect(sync.needsRecovery, isFalse);
      expect(
        sync.nextRecoveryAt,
        DateTime.fromMillisecondsSinceEpoch(first, isUtc: true),
      );
      peers.remove(tablet);
      expect(sync.nextRecoveryAt?.millisecondsSinceEpoch, later);
      sync.cancelDelivery(revokedPeer: mac);
      expect(sync.nextRecoveryAt, isNull);
      peers.add(tablet);
      expect(sync.nextRecoveryAt?.millisecondsSinceEpoch, first);
      await sync.disable();
      expect(sync.nextRecoveryAt, isNull);
    },
  );

  test(
    'Expiry rebuilds a fragmented record and re-reads all local edits',
    () async {
      final packets = <(String, Uint8List)>[];
      final sync = store.openSync(
        profileId: profile,
        deviceId: phone,
        peers: () => [mac],
        seal: (_, operation, data) async {
          packets.add((operation, data));
          return Uint8List(40);
        },
      );
      addTearDown(sync.close);
      final remote = JournalStore.memory();
      addTearDown(remote.close);
      final receiver = remote.openSync(
        profileId: profile,
        deviceId: mac,
        peers: () => [phone],
        seal: (_, _, _) async => Uint8List(40),
      );
      addTearDown(receiver.close);
      await receiver.enable();
      final note = store.saveNote(
        title: 'Old',
        body: 'a' * 140000,
        links: const NoteLinks(),
      );
      await sync.enable();
      expect(packets, hasLength(3));
      final first = packets.first;
      expect(await receiver.receive(phone, first.$1, first.$2), isTrue);
      expect(remote.notes(), isEmpty);
      db.execute('DELETE FROM sync_pending WHERE operation_id=?', [first.$1]);
      db.execute(
        'UPDATE sync_pending SET queued_until=0 WHERE operation_id=?',
        [packets[1].$1],
      );
      // This connection does not have the editor's temporary dirty triggers.
      db.execute('UPDATE notes SET title=? WHERE id=?', ['Edited', note.id]);
      final previous = packets.map((p) => p.$1).toSet();
      packets.clear();
      expect(sync.needsRecovery, isTrue);
      expect(sync.nextRecoveryAt?.millisecondsSinceEpoch, 0);
      await sync.prepare();
      expect(sync.needsRecovery, isFalse);
      expect(sync.nextRecoveryAt, isNull);
      expect(packets, hasLength(3));
      expect(db.select('SELECT 1 FROM sync_replacements'), hasLength(2));
      for (final (op, data) in packets) {
        expect(previous, isNot(contains(op)));
        expect(await receiver.receive(phone, op, data), isTrue);
      }
      expect(remote.notes().single.title, 'Edited');
      expect(remote.notes().single.body, note.body);
      await sync.prepare();
      expect(packets, hasLength(3));
      sync.cancelDelivery(revokedPeer: mac);
      expect(db.select('SELECT 1 FROM sync_replacements'), isEmpty);
      expect(sync.pendingCount, 0);
    },
  );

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
      db.execute('UPDATE sync_pending SET attempt_until=0');
      expect(legacy.nextRecoveryAt, isNull);
      db.execute('UPDATE sync_pending SET attempt_until=NULL');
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
