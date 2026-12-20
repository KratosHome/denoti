import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

/// Applies to the current pairing attempt. Only a successful restore check
/// or an explicit choice to skip the backup permits exchange.
enum BackupDecision {
  pending,
  failed,
  verified,
  declined;

  bool get allowsConnection => this == verified || this == declined;
}

typedef SavedChange = ({String deviceId, String operationId});

/// One authenticated session with the receiving device. A relay accepting a
/// packet is never a receipt. Return an ACK only after a durable local save,
/// including when retrying an operation the receiver has already applied.
abstract interface class TrustedSyncPeer {
  String get deviceId;
  bool get isOnline;
  Future<SavedChange?> save(String operationId, Uint8List ciphertext);
}

/// Sender-side exchange model. Only recipient-sealed packets belong here,
/// never journal rows, backup contents or keys. There is no relay queue.
final class SyncOutbox {
  SyncOutbox._(this._db);

  final Database _db;
  final _sending = <String>{};
  bool _closed = false;

  static SyncOutbox open(Directory directory) {
    directory.createSync(recursive: true);
    return _initialize(sqlite3.open('${directory.path}/denoti-outbox.sqlite'));
  }

  static SyncOutbox memory() => _initialize(sqlite3.openInMemory());

  static SyncOutbox _initialize(Database db) {
    try {
      db.execute('PRAGMA busy_timeout = 1500');
      db.execute('BEGIN IMMEDIATE');
      if (db.userVersion == 0) {
        db.execute('''
          CREATE TABLE pending (
            sequence INTEGER PRIMARY KEY AUTOINCREMENT,
            device_id TEXT NOT NULL,
            operation_id TEXT NOT NULL,
            ciphertext BLOB NOT NULL CHECK(length(ciphertext) > 0),
            UNIQUE(device_id, operation_id)
          )
        ''');
        db.execute(
          'CREATE INDEX delivery_order ON pending(device_id, sequence)',
        );
        db.userVersion = 1;
      } else if (db.userVersion != 1) {
        throw StateError('Unsupported sync outbox version');
      }
      db.execute('COMMIT');
      return SyncOutbox._(db);
    } catch (_) {
      if (!db.autocommit) db.execute('ROLLBACK');
      db.close();
      rethrow;
    }
  }

  void enqueue({
    required String deviceId,
    required String operationId,
    required Uint8List ciphertext,
  }) {
    if (deviceId.trim().isEmpty ||
        operationId.trim().isEmpty ||
        ciphertext.isEmpty) {
      throw ArgumentError('Missing sync packet data');
    }
    _storage(
      () => _db.execute(
        '''
      INSERT INTO pending(device_id, operation_id, ciphertext)
      VALUES (?, ?, ?)
      ON CONFLICT(device_id, operation_id) DO NOTHING
    ''',
        [deviceId, operationId, ciphertext],
      ),
    );
    if (_db.updatedRows == 0) throw StateError('Operation already pending');
  }

  int pendingFor(String deviceId) => _storage(() {
    final result = _db.select(
      'SELECT count(*) AS total FROM pending WHERE device_id = ?',
      [deviceId],
    );
    return result.single['total'] as int;
  });

  // SqliteException retains bound values, including packet bytes and IDs.
  T _storage<T>(T Function() action) {
    try {
      return action();
    } on SqliteException catch (error) {
      throw SqliteException(
        extendedResultCode: error.extendedResultCode,
        message: 'Local sync queue operation failed',
      );
    }
  }

  /// Drain one device in order, holding no SQLite transaction over the wire.
  /// Lost, mismatched or failed receipts leave the packet available for retry.
  Future<int> flush(
    TrustedSyncPeer peer, {
    required bool Function() senderOnline,
    required BackupDecision backup,
  }) async {
    final deviceId = peer.deviceId;
    bool connected() =>
        !_closed &&
        senderOnline() &&
        peer.isOnline &&
        peer.deviceId == deviceId;

    if (!backup.allowsConnection || !connected() || !_sending.add(deviceId)) {
      return 0;
    }
    try {
      final count = pendingFor(deviceId);
      var saved = 0;
      while (saved < count && connected()) {
        final rows = _storage(
          () => _db.select(
            '''
          SELECT sequence, operation_id, ciphertext FROM pending
          WHERE device_id = ? ORDER BY sequence LIMIT 1
        ''',
            [deviceId],
          ),
        );
        if (rows.isEmpty) break;
        final packet = rows.single;
        final id = packet['operation_id'] as String;
        final ack = await peer.save(id, packet['ciphertext'] as Uint8List);
        if (!connected() || ack != (deviceId: deviceId, operationId: id)) {
          break;
        }
        _storage(
          () => _db.execute('DELETE FROM pending WHERE sequence = ?', [
            packet['sequence'],
          ]),
        );
        if (_db.updatedRows == 0) break;
        saved++;
      }
      return saved;
    } finally {
      _sending.remove(deviceId);
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _db.close();
  }
}
