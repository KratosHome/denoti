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

  final day = DateTime(2026, 12, 20);
  void saveSport(JournalTestClient client, int offset, String text) {
    client.store.saveDay(
      day.add(Duration(days: offset)),
      (mood: null, note: ''),
      {'sport': AreaEntry(scale: AreaScale.faces, note: text, rating: 4)},
    );
  }

  void reopen({bool legacy = false, bool available = true}) {
    mac.close();
    if (legacy) {
      // +95 dropped a family's target and jobs when the roster temporarily
      // omitted its capability. sync_known survived even without a receipt.
      db.execute('DELETE FROM sync_area_targets');
      db.execute('DROP TABLE sync_paused_kinds');
    }
    mac = JournalTestClient(mac.id, phone.id, directory: directory);
    _formats(mac, available);
  }

  test(
    'Upgrade recovers missing targets without echoing the peer archive',
    () async {
      for (var i = 0; i < 575; i++) {
        saveSport(phone, i, 'Shared $i');
      }
      await phone.send(mac);
      expect(mac.sync.diagnosticCounts.received, 575);
      expect(await deliver(), isEmpty);
      // One day is already queued. The server accepted it but the recipient
      // has not confirmed it yet. A reconnect must reuse this operation ID.
      mac.store.save(day, (mood: 3, note: 'Pending'));
      await mac.sync.prepare();
      final (id, record) = mac.packets.single;
      final submitted = <String>[];
      Future<void> submit({bool confirm = false}) async {
        final channel = QueuedDelivery(outbox, phone.id, null);
        await channel.flush(
          connected: () => true,
          settle: () async => true,
          schedule: () {},
          submit: (op, bytes) async {
            submitted.add(op);
            if (!confirm) {
              return SubmissionResult.queued(
                DateTime.now().add(const Duration(days: 1)),
              );
            }
            expect(op, id);
            expect(
              await phone.sync.receive(mac.id, op, record.bytes()),
              isTrue,
            );
            expect(channel.confirm(op, inFlight: true), isTrue);
            return const SubmissionResult.delivered();
          },
        );
      }

      await submit();
      int committed() =>
          db
                  .select(
                    "SELECT seq FROM sqlite_sequence WHERE name='sync_pending'",
                  )
                  .single['seq']
              as int;
      final before = committed();
      reopen(legacy: true, available: false);
      await mac.sync.prepare();
      reopen();
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      expect(committed(), before);
      expect(mac.sync.pendingCount, 1);
      await submit(confirm: true);
      expect(submitted, [id, id]);
      expect(phone.sync.diagnosticCounts.received, 1);
      expect(await deliver(), isEmpty);
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'Recovery uses exact versions from this peer and preserves offline edits',
    () async {
      for (var i = 0; i < 5; i++) {
        saveSport(phone, i, 'Shared $i');
      }
      await phone.sync.prepare();
      final (other, _) = phone.packets.singleWhere(
        (p) => p.$2.values()['note'] == 'Shared 0',
      );
      await phone.send(mac);
      db.execute('UPDATE sync_inbox SET peer=? WHERE operation=?', [
        SyncChange.uuid(),
        other,
      ]);
      // +95 sealed these two changes before dropping the capability. Both
      // appear in sync_known, even though the receiver never got them.
      saveSport(mac, 1, 'Changed revision');
      saveSport(mac, 6, 'Mac only');
      await mac.sync.prepare();
      expect(mac.packets, hasLength(2));
      db.execute('DELETE FROM sync_pending');
      // A further local save has not yet made it into sync_items.
      saveSport(mac, 2, 'Offline');
      reopen(legacy: true);
      await mac.sync.prepare();
      expect(
        mac.records.map((r) => r.values()['note']),
        unorderedEquals([
          'Shared 0',
          'Changed revision',
          'Mac only',
          'Offline',
        ]),
      );
      expect(await deliver(), hasLength(4));
      expect(await deliver(), isEmpty);
      expect(phone.sync.conflicts, isEmpty);
      final last = day.add(const Duration(days: 7));
      expect(
        phone.store.readAreasBetween(day, last),
        mac.store.readAreasBetween(day, last),
      );
    },
  );

  test(
    'With no matching version the old route keeps its full baseline',
    () async {
      saveSport(mac, 0, 'Sent only');
      saveSport(mac, 1, 'Not received');
      await mac.sync.prepare();
      db.execute('DELETE FROM sync_pending');
      reopen(legacy: true);
      expect(await deliver(), ['areaEntry', 'areaEntry']);
      expect(await deliver(), isEmpty);
      expect(phone.sync.diagnosticCounts.received, 2);
    },
  );

  test(
    'Recovered targets respect category withdrawal and explicit reseeding',
    () async {
      saveSport(phone, 0, 'Shared');
      saveSport(phone, 1, 'Before');
      await phone.send(mac);
      reopen(legacy: true, available: false);
      saveSport(mac, 1, 'After');
      await mac.sync.prepare();
      mac.sync.setCategories(
        SyncCategory.values.toSet()..remove(SyncCategory.entries),
      );
      _formats(mac, true);
      expect(await deliver(), isEmpty);
      mac.sync.setCategories(SyncCategory.values.toSet());
      expect(await deliver(), ['areaEntry', 'areaEntry']);
      expect(await deliver(), isEmpty);
    },
  );

  test(
    'A fresh pairing still gets the archive after legacy recovery',
    () async {
      saveSport(phone, 0, 'Shared');
      await phone.send(mac);
      reopen(legacy: true);
      expect(await deliver(), isEmpty);
      mac.sync.cancelDelivery(revokedPeer: phone.id);
      _formats(mac, false);
      expect(await deliver(), isEmpty);
      _formats(mac, true);
      expect(await deliver(), ['areaEntry']);
    },
  );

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
