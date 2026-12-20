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
/// never journal rows, backup contents or keys. A relay queue is temporary.
final class SyncOutbox {
  SyncOutbox._(this._db, {this.profileId, this.localDeviceId});

  final Database _db;
  final String? profileId;
  final String? localDeviceId;
  static final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
  // Multiple controllers can attach to the same journal connection.
  static final _sending = Expando<Set<(String?, String?, String)>>();
  bool _closed = false;

  bool get _attached => profileId != null;
  String get _table => _attached ? 'sync_pending' : 'pending';
  String get _scope =>
      _attached ? 'profile_id = ? AND local_device_id = ?' : '1';
  List<String> get _ids => _attached ? [profileId!, localDeviceId!] : const [];

  /// Share the journal connection and its transaction. Schema version, pragmas
  /// and the connection lifetime belong to the journal, including on errors.
  factory SyncOutbox.attached(
    Database db, {
    required String profileId,
    required String localDeviceId,
  }) {
    if (!_uuid.hasMatch(profileId) || !_uuid.hasMatch(localDeviceId)) {
      throw ArgumentError('Invalid sync scope');
    }
    final queue = SyncOutbox._(
      db,
      profileId: profileId,
      localDeviceId: localDeviceId,
    );
    queue._storage(() {
      db.execute('''
        CREATE TABLE IF NOT EXISTS sync_pending (
          sequence INTEGER PRIMARY KEY AUTOINCREMENT,
          profile_id TEXT NOT NULL,
          local_device_id TEXT NOT NULL,
          device_id TEXT NOT NULL CHECK(device_id <> local_device_id),
          operation_id TEXT NOT NULL,
          ciphertext BLOB NOT NULL CHECK (
            typeof(ciphertext) = 'blob' AND length(ciphertext) BETWEEN 29 AND 65564
          ),
          UNIQUE(profile_id, local_device_id, device_id, operation_id)
        )
      ''');
      _ensureExpiry(db, 'sync_pending');
      db.execute('''
        CREATE INDEX IF NOT EXISTS sync_pending_delivery
        ON sync_pending(profile_id, local_device_id, device_id, sequence)
      ''');
    });
    return queue;
  }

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
      _ensureExpiry(db, 'pending');
      db.execute('COMMIT');
      return SyncOutbox._(db);
    } catch (_) {
      if (!db.autocommit) db.execute('ROLLBACK');
      db.close();
      rethrow;
    }
  }

  static void _ensureExpiry(Database db, String table) {
    if (!db
        .select('PRAGMA table_info($table)')
        .any((row) => row['name'] == 'queued_until')) {
      db.execute('ALTER TABLE $table ADD COLUMN queued_until INTEGER');
    }
  }

  void enqueue({
    required String deviceId,
    required String operationId,
    required Uint8List ciphertext,
  }) {
    _checkPeer(deviceId);
    if (!_validPacket(operationId, ciphertext)) {
      throw ArgumentError('Invalid sync packet');
    }
    _storage(
      () => _db.execute(
        _attached
            ? '''
          INSERT INTO sync_pending(
            profile_id, local_device_id, device_id, operation_id, ciphertext
          ) VALUES (?, ?, ?, ?, ?)
          ON CONFLICT(profile_id, local_device_id, device_id, operation_id) DO NOTHING
        '''
            : '''
          INSERT INTO pending(device_id, operation_id, ciphertext)
          VALUES (?, ?, ?)
          ON CONFLICT(device_id, operation_id) DO NOTHING
        ''',
        [..._ids, deviceId, operationId, ciphertext],
      ),
    );
    if (_db.updatedRows == 0) throw StateError('Operation already pending');
  }

  bool _validPacket(String operationId, Uint8List ciphertext) => _attached
      ? _uuid.hasMatch(operationId) &&
            ciphertext.length >= 29 &&
            ciphertext.length <= 65564
      : operationId.trim().isNotEmpty && ciphertext.isNotEmpty;

  void _checkPeer(String deviceId) {
    if (deviceId.trim().isEmpty ||
        (_attached &&
            (!_uuid.hasMatch(deviceId) || deviceId == localDeviceId))) {
      throw ArgumentError('Invalid sync recipient');
    }
  }

  int get pendingCount => _count();

  int get queuedCount => _storage(
    () =>
        _db.select(
              'SELECT count(*) AS total FROM $_table WHERE $_scope AND queued_until > ?',
              [..._ids, DateTime.now().millisecondsSinceEpoch],
            ).single['total']
            as int,
  );

  int pendingFor(String deviceId) {
    _checkPeer(deviceId);
    return _count(deviceId);
  }

  int _count([String? deviceId]) => _storage(() {
    final filter = deviceId == null ? '' : ' AND device_id = ?';
    final result = _db.select(
      'SELECT count(*) AS total FROM $_table WHERE $_scope$filter',
      [..._ids, ?deviceId],
    );
    return result.single['total'] as int;
  });

  void discardPeer(String deviceId) {
    _checkPeer(deviceId);
    _storage(
      () => _db.execute('DELETE FROM $_table WHERE $_scope AND device_id = ?', [
        ..._ids,
        deviceId,
      ]),
    );
  }

  void clear() =>
      _storage(() => _db.execute('DELETE FROM $_table WHERE $_scope', _ids));

  // SqliteException retains bound values, including packet bytes and IDs.
  T _storage<T>(T Function() action) {
    if (_closed) throw StateError('Sync outbox closed');
    try {
      return action();
    } on SqliteException catch (error) {
      throw SqliteException(
        extendedResultCode: error.extendedResultCode,
        message: 'Local sync queue operation failed',
      );
    }
  }

  ({int sequence, String id, Uint8List ciphertext, int? until})? _next(
    String deviceId,
    int after,
  ) => _storage(() {
    final row = _db
        .select(
          '''
      SELECT sequence, operation_id, ciphertext, queued_until FROM $_table
      WHERE $_scope AND device_id = ? AND sequence > ? ORDER BY sequence LIMIT 1
    ''',
          [..._ids, deviceId, after],
        )
        .firstOrNull;
    if (row == null) return null;
    final id = row['operation_id'];
    final ciphertext = row['ciphertext'];
    if (id is! String ||
        ciphertext is! Uint8List ||
        !_validPacket(id, ciphertext)) {
      throw StateError('Invalid stored sync packet');
    }
    return (
      sequence: row['sequence'] as int,
      id: id,
      ciphertext: ciphertext,
      until: row['queued_until'] as int?,
    );
  });

  /// Drain one device in order, holding no SQLite transaction over the wire.
  /// Lost, mismatched or failed receipts leave the packet available for retry.
  Future<int> flush(
    TrustedSyncPeer peer, {
    required bool Function() senderOnline,
    required BackupDecision backup,
    int? maxPackets,
  }) async {
    final deviceId = peer.deviceId;
    bool connected() =>
        !_closed &&
        _db.autocommit &&
        senderOnline() &&
        peer.isOnline &&
        peer.deviceId == deviceId;

    if (!backup.allowsConnection || !connected()) return 0;
    _checkPeer(deviceId);
    final sending = _sending[_db] ??= {};
    final route = (profileId, localDeviceId, deviceId);
    if (!sending.add(route)) return 0;
    try {
      final queued = pendingFor(deviceId);
      final count = maxPackets != null && maxPackets < queued
          ? maxPackets
          : queued;
      var saved = 0;
      while (saved < count && connected()) {
        final packet = _next(deviceId, 0);
        if (packet == null) break;
        final (:id, :ciphertext, :sequence, until: _) = packet;
        final ack = await peer.save(id, ciphertext);
        if (!connected() || ack != (deviceId: deviceId, operationId: id)) {
          break;
        }
        _storage(
          () => _db.execute(
            '''
            DELETE FROM $_table WHERE $_scope AND device_id = ?
              AND sequence = ? AND operation_id = ? AND ciphertext = ?
          ''',
            [..._ids, deviceId, sequence, id, ciphertext],
          ),
        );
        if (_db.updatedRows == 0) break;
        saved++;
      }
      return saved;
    } finally {
      sending.remove(route);
    }
  }

  void close() {
    if (_closed) return;
    _closed = true;
    if (!_attached) _db.close();
  }
}

/// A queued response is temporary. Only a peer receipt is final.
final class SubmissionResult {
  const SubmissionResult.delivered() : expiresAt = null;
  const SubmissionResult.queued(DateTime expiry) : expiresAt = expiry;
  final DateTime? expiresAt;
  bool get delivered => expiresAt == null;
}

/// One v2 connection to a recipient. A reconnect starts at the head so that
/// unchanged envelopes recover receipts issued while the sender was offline.
final class QueuedDelivery {
  QueuedDelivery(this.outbox, this.deviceId, this.onDelivered) {
    outbox._checkPeer(deviceId);
  }

  final SyncOutbox outbox;
  final String deviceId;
  final void Function()? onDelivered;
  int _cursor = 0;
  int _confirmed = 0;
  bool stalled = false;

  /// Called only after authenticating the recipient's receipt. Late ACKs
  /// must not resolve a different operation currently being submitted.
  bool confirm(String id, {required bool inFlight}) {
    final db = outbox._db;
    if (outbox._closed || !db.autocommit) return false;
    outbox._storage(
      () => db.execute(
        '''
        DELETE FROM ${outbox._table}
        WHERE ${outbox._scope} AND device_id = ? AND operation_id = ?
          AND (queued_until IS NOT NULL OR ? = 1)
    ''',
        [...outbox._ids, deviceId, id, inFlight ? 1 : 0],
      ),
    );
    if (db.updatedRows != 1) return false;
    _confirmed++;
    onDelivered?.call();
    return true;
  }

  Future<int> flush({
    required bool Function() connected,
    required Future<SubmissionResult?> Function(String, Uint8List) submit,
    required void Function() schedule,
  }) async {
    final db = outbox._db;
    bool active() => !outbox._closed && db.autocommit && connected();
    if (!active()) return 0;
    final sending = SyncOutbox._sending[db] ??= {};
    final route = (outbox.profileId, outbox.localDeviceId, deviceId);
    if (!sending.add(route)) return 0;
    final before = _confirmed;
    stalled = false;
    try {
      // Bound each turn so a large baseline cannot monopolize the socket.
      for (var i = 0; i < 8 && active(); i++) {
        final packet = outbox._next(deviceId, _cursor);
        if (packet == null) break;
        final (:id, :sequence, :ciphertext, :until) = packet;
        // Expired changes require reconciliation, not another 30-day lease.
        if (until != null && until <= DateTime.now().millisecondsSinceEpoch) {
          break;
        }
        final result = await submit(id, ciphertext);
        if (!active()) break;
        if (result == null) {
          stalled = true;
          break;
        }
        if (result.expiresAt case final expires?) {
          outbox._storage(
            () => db.execute(
              '''
            UPDATE ${outbox._table} SET queued_until = ?
            WHERE ${outbox._scope} AND device_id = ? AND sequence = ?
              AND operation_id = ? AND ciphertext = ?
          ''',
              [
                expires.millisecondsSinceEpoch,
                ...outbox._ids,
                deviceId,
                sequence,
                id,
                ciphertext,
              ],
            ),
          );
        }
        _cursor = sequence;
        if (i == 7) schedule();
      }
      return _confirmed - before;
    } finally {
      sending.remove(route);
    }
  }
}
