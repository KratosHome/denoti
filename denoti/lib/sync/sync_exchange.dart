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
      queue._ensureSettlements();
      db.execute('''
        CREATE TABLE IF NOT EXISTS sync_delivery_status (
          profile_id TEXT NOT NULL, local_device_id TEXT NOT NULL,
          last_exchange_at INTEGER NOT NULL,
          PRIMARY KEY(profile_id, local_device_id)
        ) WITHOUT ROWID;
        CREATE INDEX IF NOT EXISTS sync_pending_delivery
        ON sync_pending(profile_id, local_device_id, device_id, sequence);
        CREATE INDEX IF NOT EXISTS sync_pending_expiry
        ON sync_pending(profile_id, local_device_id, device_id,
                        COALESCE(queued_until,attempt_until))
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
      final queue = SyncOutbox._(db).._ensureSettlements();
      db.execute('COMMIT');
      return queue;
    } catch (_) {
      if (!db.autocommit) db.execute('ROLLBACK');
      db.close();
      rethrow;
    }
  }

  static void _ensureExpiry(Database db, String table) {
    final columns = db
        .select('PRAGMA table_info($table)')
        .map((r) => r['name']);
    for (final name in ['queued_until', 'attempt_until']) {
      if (!columns.contains(name)) {
        db.execute('ALTER TABLE $table ADD COLUMN $name INTEGER');
      }
    }
    db.execute('''
      CREATE TABLE IF NOT EXISTS sync_replacements (
        profile_id TEXT NOT NULL,
        local_device_id TEXT NOT NULL,
        device_id TEXT NOT NULL,
        operation_id TEXT NOT NULL,
        PRIMARY KEY(profile_id, local_device_id, device_id, operation_id)
      ) WITHOUT ROWID
    ''');
  }

  void _ensureSettlements() {
    _db.execute('''
      CREATE TABLE IF NOT EXISTS sync_settlements (
        profile_id TEXT NOT NULL,
        local_device_id TEXT NOT NULL,
        device_id TEXT NOT NULL,
        operation_id TEXT NOT NULL,
        expires_at INTEGER NOT NULL,
        PRIMARY KEY(profile_id, local_device_id, device_id, operation_id)
      ) WITHOUT ROWID
    ''');
    _db.execute(
      'DELETE FROM sync_settlements WHERE $_settlementScope AND expires_at <= ?',
      [..._settlementIds, DateTime.now().millisecondsSinceEpoch],
    );
  }

  // Standalone outboxes have their own database, with one implicit scope.
  static const _settlementScope = 'profile_id = ? AND local_device_id = ?';
  List<String> get _settlementIds => [profileId ?? '', localDeviceId ?? ''];

  int get settlementCount => _storage(() {
    final row = _db
        .select(
          'SELECT count(*) AS total FROM sync_settlements WHERE $_settlementScope',
          _settlementIds,
        )
        .single;
    return row['total'] as int;
  });

  String? nextSettlement(String deviceId) =>
      _nextCleanup('sync_settlements', deviceId);

  String? nextReplacement(String deviceId) =>
      _nextCleanup('sync_replacements', deviceId);

  String? _nextCleanup(String table, String deviceId) => _storage(() {
    _checkPeer(deviceId);
    if (!_db.autocommit) return null;
    final row = _db
        .select(
          '''
      SELECT operation_id FROM $table
      WHERE $_settlementScope AND device_id = ? LIMIT 1
    ''',
          [..._settlementIds, deviceId],
        )
        .firstOrNull;
    return row?['operation_id'] as String?;
  });

  bool clearSettlement(String deviceId, String id) =>
      _clearCleanup('sync_settlements', deviceId, id);

  bool clearReplacement(String deviceId, String id) =>
      _clearCleanup('sync_replacements', deviceId, id);

  bool _clearCleanup(String table, String deviceId, String id) => _storage(() {
    if (!_db.autocommit) return false;
    _db.execute(
      '''
      DELETE FROM $table
      WHERE $_settlementScope AND device_id = ? AND operation_id = ?
    ''',
      [..._settlementIds, deviceId, id],
    );
    return _db.updatedRows == 1;
  });

  /// Part of the same commit as accepting a change or its verified receipt.
  void recordExchange() => _storage(() {
    if (!_attached) return;
    if (_db.autocommit) throw StateError('Expected a journal transaction');
    _db.execute(
      '''
      INSERT INTO sync_delivery_status(profile_id,local_device_id,last_exchange_at)
      VALUES(?,?,?) ON CONFLICT(profile_id,local_device_id)
      DO UPDATE SET last_exchange_at=excluded.last_exchange_at
    ''',
      [..._ids, DateTime.now().millisecondsSinceEpoch],
    );
    if (_db.updatedRows != 1) throw StateError('Missing exchange timestamp');
  });

  bool _acceptReceipt(bool Function() retire) => _storage(() {
    if (!_db.autocommit) return false;
    _db.execute('BEGIN IMMEDIATE');
    try {
      if (!retire()) {
        _db.execute('ROLLBACK');
        return false;
      }
      recordExchange();
      _db.execute('COMMIT');
      return true;
    } catch (_) {
      if (!_db.autocommit) _db.execute('ROLLBACK');
      rethrow;
    }
  });

  /// Replace a delivered envelope with a cleanup request in one commit.
  /// Neither the journal content nor the encrypted receipt is retained here.
  bool _confirm(String deviceId, String id, bool inFlight) =>
      _acceptReceipt(() {
        final keys = [..._ids, deviceId, id];
        final fallbackExpiry = DateTime.now()
            .add(const Duration(days: 30))
            .millisecondsSinceEpoch;
        _db.execute(
          '''
      INSERT INTO sync_settlements
        (profile_id, local_device_id, device_id, operation_id, expires_at)
      SELECT ?, ?, device_id, operation_id, COALESCE(queued_until, ?)
        FROM $_table WHERE $_scope AND device_id = ? AND operation_id = ?
          AND (queued_until IS NOT NULL OR ? = 1)
    ''',
          [..._settlementIds, fallbackExpiry, ...keys, inFlight ? 1 : 0],
        );
        if (_db.updatedRows != 1) return false;
        _db.execute('''
      DELETE FROM $_table WHERE $_scope AND device_id = ? AND operation_id = ?
    ''', keys);
        if (_db.updatedRows != 1) throw StateError('Missing sync packet');
        return true;
      });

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
    _discard(deviceId);
  }

  void clear() => _discard(null);

  void _discard(String? deviceId) => _storage(() {
    final filter = deviceId == null ? '' : ' AND device_id = ?';
    _db.execute('DELETE FROM $_table WHERE $_scope$filter', [
      ..._ids,
      ?deviceId,
    ]);
    for (final table in ['sync_settlements', 'sync_replacements']) {
      _db.execute('DELETE FROM $table WHERE $_settlementScope$filter', [
        ..._settlementIds,
        ?deviceId,
      ]);
    }
  });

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
      SELECT sequence, operation_id, ciphertext,
        COALESCE(queued_until,attempt_until) AS deadline FROM $_table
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
      until: row['deadline'] as int?,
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
        if (packet == null || packet.until != null) break;
        final (:id, :ciphertext, :sequence, until: _) = packet;
        final ack = await peer.save(id, ciphertext);
        if (!connected() || ack != (deviceId: deviceId, operationId: id)) {
          break;
        }
        final confirmed = _acceptReceipt(() {
          _db.execute(
            '''
            DELETE FROM $_table WHERE $_scope AND device_id = ?
              AND sequence = ? AND operation_id = ? AND ciphertext = ?
          ''',
            [..._ids, deviceId, sequence, id, ciphertext],
          );
          return _db.updatedRows == 1;
        });
        if (!confirmed) break;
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
    if (outbox._closed || !outbox._confirm(deviceId, id, inFlight)) {
      return false;
    }
    _confirmed++;
    onDelivered?.call();
    return true;
  }

  Future<int> flush({
    required bool Function() connected,
    required Future<bool> Function() settle,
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
      // Free server space first, including after a restart with no edits.
      if (outbox.nextReplacement(deviceId) != null ||
          outbox.nextSettlement(deviceId) != null) {
        if (!await settle()) {
          stalled = active();
          return 0;
        }
        // Never interleave the new baseline with an obsolete fragment.
        if (!active() || outbox.nextReplacement(deviceId) != null) return 0;
      }
      // Bound each turn so a large baseline cannot monopolize the socket.
      for (var i = 0; i < 8 && active(); i++) {
        final packet = outbox._next(deviceId, _cursor);
        if (packet == null) break;
        final (:id, :sequence, :ciphertext, :until) = packet;
        // Expired changes require reconciliation, not another 30-day lease.
        if (until != null && until <= DateTime.now().millisecondsSinceEpoch) {
          schedule();
          break;
        }
        if (until == null) {
          // A disconnect may lose the first queued reply after the server
          // committed. Bound that retry too, without counting it as queued.
          outbox._storage(
            () => db.execute(
              '''
            UPDATE ${outbox._table} SET attempt_until = ?
            WHERE ${outbox._scope} AND device_id = ? AND sequence = ?
              AND operation_id = ? AND attempt_until IS NULL
          ''',
              [
                DateTime.now()
                    .add(const Duration(days: 30))
                    .millisecondsSinceEpoch,
                ...outbox._ids,
                deviceId,
                sequence,
                id,
              ],
            ),
          );
          if (db.updatedRows != 1) break;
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
