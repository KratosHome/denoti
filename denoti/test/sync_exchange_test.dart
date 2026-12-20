import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _Peer implements TrustedSyncPeer {
  @override
  String deviceId = 'mac';
  @override
  bool isOnline = true;

  final received = <String>[];
  final packets = <Uint8List>[];
  Future<SavedChange?> Function(SavedChange)? respond;

  @override
  Future<SavedChange?> save(String operationId, Uint8List ciphertext) async {
    received.add(operationId);
    packets.add(ciphertext);
    final ack = (deviceId: deviceId, operationId: operationId);
    return respond == null ? ack : await respond!(ack);
  }
}

void main() {
  late SyncOutbox outbox;
  late _Peer peer;
  late bool senderOnline;
  setUp(() {
    outbox = SyncOutbox.memory();
    addTearDown(() => outbox.close());
    peer = _Peer();
    senderOnline = true;
  });

  void enqueue(String id, {String target = 'mac', int byte = 42}) {
    outbox.enqueue(
      deviceId: target,
      operationId: id,
      ciphertext: Uint8List.fromList([byte]),
    );
  }

  Future<int> flush([BackupDecision backup = BackupDecision.verified]) =>
      outbox.flush(peer, senderOnline: () => senderOnline, backup: backup);

  test('the backup offer must be resolved before delivery', () async {
    enqueue('a');
    expect(await flush(BackupDecision.pending), 0);
    expect(await flush(BackupDecision.failed), 0);
    expect(peer.received, isEmpty);
    expect(outbox.pendingFor('mac'), 1);
    expect(await flush(BackupDecision.declined), 1);
  });

  test(
    'offline packets survive restart and drain in order per device',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti_outbox_');
      addTearDown(() => dir.deleteSync(recursive: true));
      void reopen() {
        outbox.close();
        outbox = SyncOutbox.open(dir);
      }

      reopen();
      enqueue('z', byte: 1);
      enqueue('z', target: 'tablet', byte: 2);
      enqueue('a', byte: 3);
      senderOnline = false;
      expect(await flush(), 0);
      senderOnline = true;
      peer.isOnline = false;
      expect(await flush(), 0);
      expect(peer.received, isEmpty);

      reopen();
      expect(outbox.pendingFor('mac'), 2);
      peer.isOnline = true;
      expect(await flush(), 2);
      expect(peer.received, ['z', 'a']);
      expect(peer.packets, [
        [1],
        [3],
      ]);
      reopen();
      expect(outbox.pendingFor('mac'), 0);
      expect(outbox.pendingFor('tablet'), 1);
      peer.deviceId = 'tablet';
      expect(await flush(), 1);
      expect(peer.packets.last, [2]);
      expect(
        dir.listSync().where((f) => f.path.endsWith('/denoti.sqlite')),
        isEmpty,
      );
    },
  );

  test('unconfirmed saves block subsequent changes, preserving IDs', () async {
    enqueue('a');
    enqueue('b');
    for (final invalid in <SavedChange?>[
      null,
      (deviceId: 'tablet', operationId: 'a'),
      (deviceId: 'mac', operationId: 'b'),
    ]) {
      peer.respond = (_) async => invalid;
      expect(await flush(), 0);
      expect(outbox.pendingFor('mac'), 2);
    }
    peer.respond = (_) async => throw const SocketException('offline');
    await expectLater(flush(), throwsA(isA<SocketException>()));
    peer.respond = null;
    expect(await flush(), 2);
    expect(peer.received, ['a', 'a', 'a', 'a', 'a', 'b']);
  });

  test(
    'losing either endpoint or changing peers invalidates an in-flight ACK',
    () async {
      enqueue('a');
      for (final disconnect in <void Function()>[
        () => senderOnline = false,
        () => peer.isOnline = false,
        () => peer.deviceId = 'tablet',
      ]) {
        peer = _Peer();
        senderOnline = true;
        peer.respond = (ack) async {
          disconnect();
          return ack;
        };
        expect(await flush(), 0);
        expect(outbox.pendingFor('mac'), 1);
      }
    },
  );

  test('overlapping flushes never send the same packet twice', () async {
    enqueue('a');
    final saved = Completer<SavedChange?>();
    peer.respond = (_) => saved.future;
    final first = flush();
    expect(await flush(), 0);
    expect(peer.received, ['a']);
    saved.complete((deviceId: 'mac', operationId: 'a'));
    expect(await first, 1);
    expect(outbox.pendingFor('mac'), 0);
  });

  test(
    'closing the sender ignores a late receipt and preserves its packet',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti_outbox_late_');
      addTearDown(() => dir.deleteSync(recursive: true));
      outbox.close();
      outbox = SyncOutbox.open(dir);
      enqueue('a');
      final saved = Completer<SavedChange?>();
      peer.respond = (_) => saved.future;
      final first = flush();
      outbox.close();
      outbox = SyncOutbox.open(dir);
      saved.complete((deviceId: 'mac', operationId: 'a'));
      expect(await first, 0);
      expect(outbox.pendingFor('mac'), 1);
    },
  );

  test('storage errors do not expose packet parameters', () {
    final dir = Directory.systemTemp.createTempSync('denoti_outbox_error_');
    addTearDown(() => dir.deleteSync(recursive: true));
    outbox.close();
    outbox = SyncOutbox.open(dir);
    final db = sqlite3.open('${dir.path}/denoti-outbox.sqlite');
    addTearDown(db.close);
    db.execute('''
      CREATE TRIGGER fail BEFORE INSERT ON pending BEGIN
        SELECT RAISE(ABORT, 'cannot write');
      END
    ''');
    expect(
      () => enqueue('private-operation'),
      throwsA(
        isA<SqliteException>().having(
          (e) => e.parametersToStatement,
          'bound parameters',
          isNull,
        ),
      ),
    );
    expect(outbox.pendingFor('mac'), 0);
  });

  test(
    'invalid or duplicate packets cannot replace pending ciphertext',
    () async {
      enqueue('a', byte: 7);
      expect(() => enqueue('a', byte: 8), throwsStateError);
      expect(() => enqueue(''), throwsArgumentError);
      expect(() => enqueue('b', target: '  '), throwsArgumentError);
      expect(
        () => outbox.enqueue(
          deviceId: 'mac',
          operationId: 'empty',
          ciphertext: Uint8List(0),
        ),
        throwsArgumentError,
      );
      expect(await flush(), 1);
      expect(peer.packets.single, [7]);
    },
  );

  test('a newer queue format is left untouched', () {
    final dir = Directory.systemTemp.createTempSync('denoti_outbox_future_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final db = sqlite3.open('${dir.path}/denoti-outbox.sqlite');
    addTearDown(db.close);
    db.userVersion = 2;
    expect(() => SyncOutbox.open(dir), throwsStateError);
    expect(db.userVersion, 2);
    expect(db.select('SELECT name FROM sqlite_master'), isEmpty);
  });

  group('journal outbox', () {
    const profile = '00000000-0000-4000-8000-000000000001';
    const phone = '00000000-0000-4000-8000-000000000002';
    const mac = '00000000-0000-4000-8000-000000000003';
    const tablet = '00000000-0000-4000-8000-000000000004';
    const operation = '00000000-0000-4000-8000-000000000005';
    const second = '00000000-0000-4000-8000-000000000006';
    late Database db;

    SyncOutbox attach({String owner = profile, String sender = phone}) =>
        SyncOutbox.attached(db, profileId: owner, localDeviceId: sender);

    void stage(
      SyncOutbox queue, {
      String device = mac,
      String id = operation,
      int size = 29,
      int byte = 1,
    }) {
      queue.enqueue(
        deviceId: device,
        operationId: id,
        ciphertext: Uint8List(size)..[0] = byte,
      );
    }

    setUp(() {
      db = sqlite3.openInMemory()..userVersion = 16;
      addTearDown(db.close);
      db.execute('CREATE TABLE journal(id INTEGER PRIMARY KEY)');
      outbox.close();
      outbox = attach();
      peer.deviceId = mac;
    });

    test(
      'commits and rolls back in the caller’s transaction without sending',
      () async {
        expect(outbox.profileId, profile);
        expect(outbox.localDeviceId, phone);
        db.execute('BEGIN IMMEDIATE');
        db.execute('INSERT INTO journal VALUES (1)');
        stage(outbox);
        expect(outbox.pendingCount, 1);
        expect(await flush(), 0);
        expect(peer.received, isEmpty);
        expect(db.autocommit, isFalse);
        db.execute('ROLLBACK');
        expect(outbox.pendingCount, 0);
        expect(db.select('SELECT * FROM journal'), isEmpty);
        db.execute('BEGIN IMMEDIATE');
        db.execute('INSERT INTO journal VALUES (2)');
        stage(outbox);
        db.execute('COMMIT');
        outbox.close();
        expect(db.userVersion, 16);
        expect(db.select('SELECT * FROM journal').single['id'], 2);
        expect(() => outbox.clear(), throwsStateError);
        outbox = attach();
        expect(await flush(), 1);
        expect(outbox.pendingCount, 0);
      },
    );

    test(
      'a failed recipient insert can roll back the journal and all packets',
      () {
        db.execute('''
        CREATE TRIGGER limit_queue BEFORE INSERT ON sync_pending
        WHEN (SELECT count(*) FROM sync_pending) > 0 BEGIN
          SELECT RAISE(ABORT, 'cannot write');
        END
      ''');
        db.execute('BEGIN');
        db.execute('INSERT INTO journal VALUES (1)');
        stage(outbox);
        expect(
          () => stage(outbox, device: tablet),
          throwsA(
            isA<SqliteException>().having(
              (e) => e.parametersToStatement,
              'redacted',
              isNull,
            ),
          ),
        );
        expect(db.autocommit, isFalse);
        db.execute('ROLLBACK');
        expect(outbox.pendingCount, 0);
        expect(db.select('SELECT * FROM journal'), isEmpty);
      },
    );

    test(
      'a failed ACK commit preserves the packet and rolls back the marker',
      () {
        stage(outbox);
        var delivered = 0;
        final route = QueuedDelivery(outbox, mac, () => delivered++);
        db.execute('''
        CREATE TRIGGER interrupt_cleanup BEFORE DELETE ON sync_pending BEGIN
          SELECT RAISE(ABORT, 'write failed');
        END
      ''');
        expect(
          () => route.confirm(operation, inFlight: true),
          throwsA(
            isA<SqliteException>().having(
              (e) => e.parametersToStatement,
              'redacted',
              isNull,
            ),
          ),
        );
        expect(db.autocommit, isTrue);
        expect(delivered, 0);
        expect(outbox.pendingCount, 1);
        expect(outbox.settlementCount, 0);
        db.execute('DROP TRIGGER interrupt_cleanup');
        expect(route.confirm(operation, inFlight: false), isFalse);
        expect(route.confirm(operation, inFlight: true), isTrue);
        expect(route.confirm(operation, inFlight: true), isFalse);
        expect(delivered, 1);
        expect(outbox.pendingCount, 0);
        expect(outbox.settlementCount, 1);
        expect(outbox.nextSettlement(mac), operation);
        expect(db.userVersion, 16);
      },
    );

    test(
      'settlements respect profile, sender, recipient and original expiry',
      () {
        final other = attach(owner: second);
        final otherSender = attach(sender: tablet);
        addTearDown(other.close);
        addTearDown(otherSender.close);
        for (final queue in [outbox, other, otherSender]) {
          stage(queue);
          expect(
            QueuedDelivery(queue, mac, null).confirm(operation, inFlight: true),
            isTrue,
          );
        }
        stage(outbox, device: tablet);
        expect(
          QueuedDelivery(
            outbox,
            tablet,
            null,
          ).confirm(operation, inFlight: true),
          isTrue,
        );
        expect(outbox.settlementCount, 2);
        expect(outbox.clearSettlement(mac, second), isFalse);
        outbox.discardPeer(tablet);
        expect(outbox.nextSettlement(tablet), isNull);
        expect(outbox.nextSettlement(mac), operation);
        outbox.clear();
        expect(outbox.settlementCount, 0);
        expect(other.settlementCount, 1);
        expect(otherSender.settlementCount, 1);
        db.execute('UPDATE sync_settlements SET expires_at = 0');
        final reopened = attach(owner: second);
        addTearDown(reopened.close);
        expect(reopened.settlementCount, 0);
        expect(otherSender.settlementCount, 1);
        expect(otherSender.clearSettlement(mac, operation), isTrue);
        expect(otherSender.clearSettlement(mac, operation), isFalse);
      },
    );

    test(
      'ACK, discard and clear are scoped by profile, sender and recipient',
      () async {
        final other = attach(owner: second);
        final otherSender = attach(sender: tablet);
        stage(outbox);
        stage(outbox, device: tablet, byte: 2);
        stage(other, byte: 3);
        stage(otherSender, byte: 4);
        expect(outbox.pendingCount, 2);
        expect(outbox.pendingFor(mac), 1);
        peer.respond = (_) async => (deviceId: tablet, operationId: operation);
        expect(await flush(), 0);
        expect(outbox.pendingCount, 2);
        peer.respond = null;
        expect(await flush(), 1);
        expect(peer.packets.map((p) => p.first), [1, 1]);
        expect(outbox.pendingFor(tablet), 1);
        expect(outbox.pendingFor(mac), 0);
        stage(outbox, id: second);
        outbox.discardPeer(tablet);
        expect(outbox.pendingCount, 1);
        outbox.clear();
        expect(outbox.pendingCount, 0);
        expect(other.pendingCount, 1);
        expect(otherSender.pendingCount, 1);
        other.close();
        otherSender.close();
      },
    );

    test(
      'an ACK cannot remove a replacement or join an unrelated transaction',
      () async {
        stage(outbox);
        final pending = Completer<SavedChange?>();
        peer.respond = (_) => pending.future;
        final first = flush();
        outbox.discardPeer(mac);
        stage(outbox, byte: 2);
        pending.complete((deviceId: mac, operationId: operation));
        expect(await first, 0);
        peer.respond = (ack) async {
          db.execute('BEGIN');
          return ack;
        };
        expect(await flush(), 0);
        db.execute('COMMIT');
        expect(outbox.pendingCount, 1);
        peer.respond = null;
        expect(await flush(), 1);
        expect(peer.packets.map((p) => p.first), [1, 2, 2]);
      },
    );

    test('two handles cannot deliver the same route at once', () async {
      final duplicate = attach();
      addTearDown(duplicate.close);
      stage(outbox);
      final pending = Completer<SavedChange?>();
      peer.respond = (_) => pending.future;
      final first = flush();
      expect(
        await duplicate.flush(
          peer,
          senderOnline: () => true,
          backup: BackupDecision.verified,
        ),
        0,
      );
      expect(peer.received, [operation]);
      pending.complete((deviceId: mac, operationId: operation));
      expect(await first, 1);
      expect(duplicate.pendingCount, 0);
    });

    test('a malformed row is never handed to the network', () async {
      stage(outbox);
      db.execute("UPDATE sync_pending SET operation_id = 'invalid'");
      await expectLater(flush(), throwsStateError);
      expect(peer.received, isEmpty);
      expect(outbox.pendingCount, 1);
    });

    test(
      'attached queues accept only valid IDs and bounded sealed packets',
      () async {
        for (final bad in [
          'local',
          "x' OR 1=1--",
          ' $operation',
          operation.replaceFirst('0', 'A'),
        ]) {
          expect(() => attach(owner: bad), throwsArgumentError);
          expect(() => attach(sender: bad), throwsArgumentError);
          expect(() => stage(outbox, id: bad), throwsArgumentError);
          expect(() => stage(outbox, device: bad), throwsArgumentError);
          expect(() => outbox.discardPeer(bad), throwsArgumentError);
        }
        expect(() => stage(outbox, device: phone), throwsArgumentError);
        expect(() => stage(outbox, size: 28), throwsArgumentError);
        expect(() => stage(outbox, size: 65565), throwsArgumentError);
        expect(outbox.pendingCount, 0);
        stage(outbox);
        expect(() => stage(outbox, byte: 7), throwsStateError);
        stage(outbox, id: second, size: 65564);
        expect(await flush(), 2);
        expect(peer.received, [operation, second]);
        expect(peer.packets.map((p) => p.length), [29, 65564]);
        expect(peer.packets.first.first, 1);
      },
    );
  });
}
