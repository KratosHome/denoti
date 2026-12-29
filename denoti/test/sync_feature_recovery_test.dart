import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

// Use the real outbox receipt path. The test client records the plaintext
// during sealing, so only transport and encryption are simulated here.
class _Peer implements TrustedSyncPeer {
  _Peer(this.sender, this.receiver);
  final JournalTestClient sender, receiver;

  @override
  String get deviceId => receiver.id;
  @override
  bool get isOnline => true;

  @override
  Future<SavedChange?> save(String operationId, Uint8List ciphertext) async {
    final record = sender.packets.singleWhere((p) => p.$1 == operationId).$2;
    expect(
      await receiver.sync.receive(sender.id, operationId, record.bytes()),
      isTrue,
    );
    return (deviceId: deviceId, operationId: operationId);
  }
}

void _formats(JournalTestClient client, bool enabled) {
  client
    ..areas = enabled
    ..preferences = enabled
    ..holidayPreferences = enabled
    ..noteFolders = enabled
    ..noteSort = enabled
    ..noteFolderColors = enabled;
}

void main() {
  late Directory directory;
  late JournalTestClient mac, phone;
  late Database db;
  late SyncOutbox outbox;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('denoti-recovery-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = JournalTestClient(a, b, directory: directory);
    phone = JournalTestClient(b, a);
    _formats(mac, true);
    _formats(phone, true);
    await mac.sync.enable();
    await phone.sync.enable();
    db = sqlite3.open('${directory.path}/denoti.sqlite');
    addTearDown(db.close);
    db.execute('PRAGMA foreign_keys=ON');
    outbox = SyncOutbox.attached(
      db,
      profileId: JournalTestClient.profile,
      localDeviceId: a,
    );
    addTearDown(outbox.close);
  });

  Future<List<String>> deliver() async {
    await mac.sync.prepare();
    final kinds = mac.records.map((r) => r.kind).toList();
    final saved = await outbox.flush(
      _Peer(mac, phone),
      senderOnline: () => true,
    );
    expect(saved, kinds.length);
    expect(mac.sync.pendingCount, 0);
    mac.packets.clear();
    return kinds;
  }

  test(
    'A new format seeds once and restoring known formats replays nothing',
    () async {
      mac.holidayPreferences = false;
      final day = DateTime(2026, 12, 20);
      const sport = AreaEntry(
        scale: AreaScale.faces,
        note: 'Walk',
        rating: 4,
        duration: 30,
        walk: true,
      );
      mac.store
        ..saveDay(day, (mood: 3, note: 'Shared'), {'sport': sport})
        ..moveArea('sport', 0)
        ..setAreaClosed('sport', day, true, now: day)
        ..createNoteFolder('Work', color: 2)
        ..setNoteSort('all', NoteSort.oldest)
        ..setThemeKey('matcha')
        ..setHolidayThemesEnabled(true)
        ..setHolidayCalendarRegion('GB-WLS');
      expect(await deliver(), hasLength(8));
      mac.holidayPreferences = true;
      expect(await deliver(), ['holidayPreference', 'holidayPreference']);
      expect(phone.sync.diagnosticCounts.received, 10);

      // Reopen the sender with the pre-96 schema and existing targets.
      mac.close();
      db.execute('DROP TABLE sync_paused_kinds');
      mac = JournalTestClient(mac.id, phone.id, directory: directory);
      _formats(mac, false);
      expect(await deliver(), isEmpty);
      _formats(mac, true);
      expect(await deliver(), isEmpty);
      expect(phone.sync.diagnosticCounts.received, 10);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('A lost receipt and offline edits survive restart without replaying the rest', () async {
    mac.store
      ..setThemeKey('matcha')
      ..setLanguage('uk')
      ..setHolidayCalendarRegion('UA');
    expect(await deliver(), hasLength(3));
    mac.store.setLanguage('pl');
    await mac.send(phone); // Applied, but the receipt did not reach the sender.
    expect(mac.sync.pendingCount, 1);
    _formats(mac, false);
    expect(await deliver(), isEmpty);
    mac.store.setHolidayCalendarRegion('IT');
    final folder = mac.store.createNoteFolder('Temporary');
    expect(await deliver(), isEmpty);
    mac.store.deleteNoteFolder(folder);
    mac.store.setHolidayCalendarRegion('PL');
    expect(await deliver(), isEmpty);
    mac.close();
    mac = JournalTestClient(mac.id, phone.id, directory: directory);
    _formats(mac, false);
    expect(await deliver(), isEmpty);
    _formats(mac, true);
    expect(
      await deliver(),
      unorderedEquals(['preference', 'holidayPreference']),
    );
    expect(phone.store.language, 'pl');
    expect(phone.store.holidayPreferences.region, 'PL');
    expect(phone.store.noteFolders(), isEmpty);
    expect(phone.sync.conflicts, isEmpty);
    expect(await deliver(), isEmpty);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  });

  for (final legacy in [true, false]) {
    test(
      'An ${legacy ? "unindexed" : "expired"} packet resets only its own format',
      () async {
        mac.store
          ..setLanguage('uk')
          ..setThemeKey('matcha')
          ..setHolidayCalendarRegion('UA');
        expect(await deliver(), hasLength(3));
        mac.store.setLanguage('pl');
        await mac.sync.prepare();
        mac.packets.clear();
        db.execute(
          legacy
              ? 'DELETE FROM sync_category_records'
              : 'UPDATE sync_pending SET attempt_until=1',
        );
        expect(db.updatedRows, 1);
        _formats(mac, false);
        expect(await deliver(), isEmpty);
        _formats(mac, true);
        expect(await deliver(), ['preference', 'preference']);
        expect(phone.store.language, 'pl');
        expect(await deliver(), isEmpty);
      },
    );
  }

  test(
    'Revocation forgets paused work and a new pairing gets a full baseline',
    () async {
      mac.store
        ..setLanguage('uk')
        ..setThemeKey('matcha');
      expect(await deliver(), hasLength(2));
      _formats(mac, false);
      mac.store.setLanguage('pl');
      expect(await deliver(), isEmpty);
      mac.sync.cancelDelivery(revokedPeer: phone.id);
      expect(db.select('SELECT 1 FROM sync_jobs'), isEmpty);
      expect(db.select('SELECT 1 FROM sync_paused_kinds'), isEmpty);
      _formats(mac, true);
      expect(await deliver(), ['preference', 'preference']);
      expect(phone.store.language, 'pl');
    },
  );
}
