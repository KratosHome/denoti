import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _LivePeer implements TrustedSyncPeer {
  _LivePeer(this.deviceId);
  @override
  final String deviceId;
  @override
  bool get isOnline => true;
  bool acknowledge = false;

  @override
  Future<SavedChange?> save(String operationId, Uint8List ciphertext) async =>
      acknowledge ? (deviceId: deviceId, operationId: operationId) : null;
}

const SyncDeliveryStats _empty = (
  lastExchangeAt: null,
  pending: 0,
  queued: 0,
  expiresAt: null,
  recovering: false,
);
const _reading = Area(id: 'reading', name: 'Reading', scale: AreaScale.points);

void main() {
  final profile = SyncChange.uuid();
  final phone = SyncChange.uuid();
  final mac = SyncChange.uuid();
  final tomorrow = DateTime.fromMillisecondsSinceEpoch(
    DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch,
    isUtc: true,
  );
  late Directory dir;
  late Database db;
  late JournalStore store;
  late JournalSync sync;
  late SyncOutbox outbox;
  late bool failSeal;

  JournalSync attach({String? owner, String? device}) => store.openSync(
    profileId: owner ?? profile,
    deviceId: device ?? phone,
    peers: () => [mac],
    seal: (_, _, _) async {
      if (failSeal) throw StateError('Temporarily unavailable');
      return Uint8List(40);
    },
  );

  void rejectTimestamp() => db.execute('''
    CREATE TRIGGER fail_status BEFORE INSERT ON sync_delivery_status
    BEGIN SELECT RAISE(ABORT, 'sensitive data'); END
  ''');
  final redacted = throwsA(
    isA<SqliteException>()
        .having((e) => e.parametersToStatement, 'parameters', isNull)
        .having((e) => e.message, 'message', isNot(contains('sensitive data'))),
  );

  setUp(() {
    failSeal = false;
    dir = Directory.systemTemp.createTempSync('denoti-status-');
    store = JournalStore.open(dir);
    db = sqlite3.open('${dir.path}/denoti.sqlite');
    outbox = SyncOutbox.attached(db, profileId: profile, localDeviceId: phone);
    sync = attach();
  });
  tearDown(() {
    sync.close();
    outbox.close();
    db.close();
    store.close();
    dir.deleteSync(recursive: true);
  });

  test(
    'Pending includes durable jobs even while sealing is unavailable',
    () async {
      expect(sync.deliveryStats, _empty);
      store.putArea(_reading);
      failSeal = true;
      await expectLater(sync.enable(), throwsStateError);
      expect(outbox.pendingCount, 0);
      expect(sync.deliveryStats.pending, 1);
      expect(sync.deliveryStats.pending, sync.pendingCount);
      failSeal = false;
      await sync.prepare();
      expect(outbox.pendingCount, 1);
      expect(sync.deliveryStats.pending, 1);
      expect(sync.deliveryStats.lastExchangeAt, isNull);
      expect(sync.deliveryStats.queued, 0);
      expect(sync.deliveryStats.expiresAt, isNull);
      await sync.disable();
      expect(sync.deliveryStats, _empty);
    },
  );

  test(
    'Only unexpired server leases count, until recovery retires stale packets',
    () async {
      store.putArea(_reading);
      await sync.enable();
      final first = db
          .select('SELECT operation_id FROM sync_pending')
          .single['operation_id'];
      db.execute('UPDATE sync_pending SET attempt_until = 1');
      expect(sync.deliveryStats.recovering, isTrue);
      expect(sync.deliveryStats.expiresAt, isNull);
      final later = tomorrow.add(const Duration(hours: 2));
      db.execute('UPDATE sync_pending SET queued_until = ?', [
        later.millisecondsSinceEpoch,
      ]);
      expect(sync.deliveryStats.recovering, isFalse);
      expect(sync.deliveryStats.expiresAt, later);
      for (final lease in [tomorrow.millisecondsSinceEpoch, null]) {
        final id = SyncChange.uuid();
        outbox.enqueue(
          deviceId: mac,
          operationId: id,
          ciphertext: Uint8List(40),
        );
        db.execute(
          '''
        UPDATE sync_pending SET queued_until=?, attempt_until=? WHERE operation_id=?
      ''',
          [lease, tomorrow.millisecondsSinceEpoch - 1000, id],
        );
      }
      expect(sync.deliveryStats, (
        lastExchangeAt: null,
        pending: 3,
        queued: 2,
        expiresAt: tomorrow,
        recovering: false,
      ));
      db.execute(
        'UPDATE sync_pending SET queued_until=1 WHERE operation_id=?',
        [first],
      );
      expect(sync.deliveryStats, (
        lastExchangeAt: null,
        pending: 3,
        queued: 1,
        expiresAt: tomorrow,
        recovering: true,
      ));
      await sync.prepare();
      expect(sync.deliveryStats.recovering, isTrue);
      expect(sync.deliveryStats.expiresAt, isNull);
      expect(sync.deliveryStats.pending, 1);
      expect(sync.deliveryStats.queued, 0);
      for (final row in db.select(
        'SELECT operation_id FROM sync_replacements',
      )) {
        expect(
          outbox.clearReplacement(mac, row['operation_id'] as String),
          isTrue,
        );
      }
      expect(sync.deliveryStats.recovering, isFalse);
      expect(sync.deliveryStats.lastExchangeAt, isNull);
    },
  );

  test('Only a committed receipt updates last exchange, scoped across restart and disable', () async {
    store.putArea(_reading);
    await sync.enable();
    final route = QueuedDelivery(outbox, mac, null);
    late String operation;
    await route.flush(
      connected: () => true,
      settle: () async => true,
      schedule: () {},
      submit: (id, _) async {
        operation = id;
        return SubmissionResult.queued(tomorrow);
      },
    );
    expect(sync.deliveryStats.lastExchangeAt, isNull);
    expect(sync.deliveryStats.expiresAt?.isUtc, isTrue);
    expect(route.confirm(SyncChange.uuid(), inFlight: false), isFalse);
    rejectTimestamp();
    expect(() => route.confirm(operation, inFlight: false), redacted);
    expect(sync.deliveryStats.lastExchangeAt, isNull);
    expect(sync.deliveryStats.queued, 1);
    expect(sync.settlementCount, 0);
    db.execute('DROP TRIGGER fail_status');
    expect(route.confirm(operation, inFlight: false), isTrue);
    final at = sync.deliveryStats.lastExchangeAt!;
    expect(at.isUtc, isTrue);
    expect(sync.deliveryStats.pending, 0);
    expect(sync.deliveryStats.recovering, isFalse);
    expect(sync.settlementCount, 1);
    expect(outbox.clearSettlement(mac, operation), isTrue);
    sync.close();
    store.close();
    store = JournalStore.open(dir);
    sync = attach();
    expect(sync.deliveryStats.lastExchangeAt, at);
    expect(sync.deliveryStats.expiresAt, isNull);
    for (final other in [
      attach(owner: SyncChange.uuid()),
      attach(device: SyncChange.uuid()),
    ]) {
      expect(other.deliveryStats, _empty);
      await other.enable();
      await other.disable();
      other.close();
      expect(sync.deliveryStats.lastExchangeAt, at);
    }
    await sync.disable();
    expect(sync.deliveryStats, _empty);
    await sync.enable();
    expect(sync.deliveryStats.lastExchangeAt, isNull);
    expect(db.userVersion, 16);
  });

  test(
    'Live delivery commits the timestamp and packet retirement together',
    () async {
      await sync.saveArea(_reading);
      final peer = _LivePeer(mac);
      Future<int> flush() => outbox.flush(
        peer,
        senderOnline: () => true,
        backup: BackupDecision.verified,
      );
      expect(await flush(), 0);
      expect(sync.deliveryStats.lastExchangeAt, isNull);
      peer.acknowledge = true;
      rejectTimestamp();
      await expectLater(flush(), redacted);
      expect(sync.deliveryStats.pending, 1);
      expect(sync.deliveryStats.lastExchangeAt, isNull);
      db.execute('DROP TRIGGER fail_status');
      expect(await flush(), 1);
      expect(sync.deliveryStats.lastExchangeAt?.isUtc, isTrue);
      expect(sync.deliveryStats.pending, 0);
      await sync.disable();
      expect(sync.deliveryStats, _empty);
    },
  );

  test('Partial, rejected and repeated incoming packets do not advance last exchange', () async {
    await sync.enable();
    final source = JournalStore.memory();
    addTearDown(source.close);
    final packets = <(String, Uint8List)>[];
    final sender = source.openSync(
      profileId: profile,
      deviceId: mac,
      peers: () => [phone],
      seal: (_, id, bytes) async {
        packets.add((id, bytes));
        return Uint8List(40);
      },
    );
    addTearDown(sender.close);
    source.saveNote(
      title: 'Draft',
      body: 'x' * 70000,
      links: const NoteLinks(),
    );
    await sender.enable();
    expect(packets, hasLength(2));
    Future<bool> receive(int i) =>
        sync.receive(mac, packets[i].$1, packets[i].$2);
    expect(await receive(1), isFalse);
    expect(await receive(0), isTrue);
    expect(sync.deliveryStats.lastExchangeAt, isNull);
    rejectTimestamp();
    expect(await receive(1), isFalse);
    expect(store.notes(), isEmpty);
    expect(sync.deliveryStats.lastExchangeAt, isNull);
    db.execute('DROP TRIGGER fail_status');
    expect(await receive(1), isTrue);
    expect(sync.deliveryStats.lastExchangeAt?.isUtc, isTrue);
    expect(store.notes().single.body, 'x' * 70000);
    db.execute('UPDATE sync_delivery_status SET last_exchange_at=1');
    expect(await receive(1), isTrue);
    expect(sync.deliveryStats.lastExchangeAt?.millisecondsSinceEpoch, 1);
    expect(store.notes(), hasLength(1));
  });

  test('Failed status reads redact bound identity values', () {
    db.execute('DROP TABLE sync_delivery_status');
    expect(() => sync.deliveryStats, redacted);
  });
}
