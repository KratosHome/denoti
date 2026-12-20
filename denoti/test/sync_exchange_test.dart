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
}
