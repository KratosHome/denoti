import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'sync_exchange.dart';

const _maxChange = 64 * 1024;
const _frameLimit = 96 * 1024;
const _overhead = 12 + 16;
final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
final _bearer = RegExp(r'^[a-zA-Z0-9_-]{43}$');

/// A single trusted device pair. A caller must supply a unique pair key and
/// never reuse an operation ID. [saveIncoming] must be idempotent and resolve
/// true only after the operation has been committed locally.
final class RelayClient implements TrustedSyncPeer {
  RelayClient({
    required this.localDeviceId,
    required String peerDeviceId,
    required Uint8List pairKey,
    required this.saveIncoming,
    this.timeout = const Duration(seconds: 10),
  }) : deviceId = peerDeviceId,
       _key = SecretKey(Uint8List.fromList(pairKey)) {
    if (!_uuid.hasMatch(localDeviceId) ||
        !_uuid.hasMatch(peerDeviceId) ||
        localDeviceId == peerDeviceId ||
        pairKey.length != 32 ||
        timeout <= Duration.zero) {
      throw ArgumentError('Invalid relay configuration');
    }
  }

  final String localDeviceId;
  @override
  final String deviceId;
  final Future<bool> Function(String operationId, Uint8List plaintext)
  saveIncoming;
  final Duration timeout;
  final SecretKey _key;
  final _cipher = AesGcm.with256bits();
  _Session? _session;

  bool get connected =>
      _session?.active != false &&
      _session?.ready.isCompleted == true &&
      _session?.socket?.readyState == WebSocket.open;

  @override
  bool get isOnline => connected && _session!.online.contains(deviceId);

  Future<void> connect({
    required Uri endpoint,
    required String token,
    required BackupDecision backup,
    bool allowInsecureLoopback = false,
    List<RelayClient> peers = const [],
    bool Function()? active,
    void Function()? onPresence,
  }) async {
    // One socket per installation, one authenticated key and in-flight
    // receipt per pair. A peer becoming online never creates a new trust.
    final routes = {
      deviceId: this,
      for (final peer in peers) peer.deviceId: peer,
    };
    if (!backup.allowsConnection ||
        active?.call() == false ||
        routes.length != peers.length + 1 ||
        routes.values.any(
          (p) => p._session != null || p.localDeviceId != localDeviceId,
        )) {
      throw StateError('Cannot start a relay session');
    }
    final loopback =
        allowInsecureLoopback &&
        endpoint.scheme == 'ws' &&
        const {'127.0.0.1', '::1'}.contains(endpoint.host);
    if ((!loopback && endpoint.scheme != 'wss') ||
        endpoint.host.isEmpty ||
        (endpoint.hasPort && (endpoint.port < 1 || endpoint.port > 65535)) ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.path != '/v1/sync' ||
        endpoint.hasQuery ||
        endpoint.hasFragment ||
        !_bearer.hasMatch(token)) {
      throw ArgumentError('Invalid relay endpoint or credentials');
    }

    // Uri.port defaults to zero for ws/wss on some Dart SDKs.
    final address = endpoint.hasPort
        ? endpoint
        : endpoint.replace(port: loopback ? 80 : 443);
    final session = _Session(backup, routes, active, onPresence);
    for (final route in routes.values) {
      route._session = session;
    }
    try {
      final socket = await WebSocket.connect(
        address.toString(),
        headers: {HttpHeaders.authorizationHeader: 'Bearer $token'},
        customClient: session.http,
        compression: CompressionOptions.compressionOff,
        maxPayloadLength: _frameLimit,
      ).timeout(timeout);
      if (session != _session || !session.active) {
        await socket.close();
        throw StateError('Cancelled');
      }
      session.socket = socket;
      if (session.automatic) socket.pingInterval = const Duration(seconds: 20);
      unawaited(_receive(session, socket));
      if (!await session.ready.future.timeout(timeout) || session != _session) {
        throw StateError('Rejected');
      }
    } on Object {
      if (session == _session) await close();
      throw StateError('Relay connection failed');
    } finally {
      session.http.close(force: true);
    }
  }

  /// No I/O. The caller can commit this envelope and the edit in one transaction.
  Future<Uint8List> sealChange(String operationId, Uint8List plaintext) async {
    if (!_uuid.hasMatch(operationId) ||
        plaintext.isEmpty ||
        plaintext.length > _maxChange) {
      throw ArgumentError('Invalid relay change');
    }
    return _seal('change', operationId, plaintext);
  }

  bool _owns(SyncOutbox outbox) =>
      outbox.localDeviceId == null || outbox.localDeviceId == localDeviceId;

  Future<void> enqueue(
    SyncOutbox outbox, {
    required String operationId,
    required Uint8List plaintext,
  }) async {
    if (!_owns(outbox)) throw StateError('Incorrect sender for this queue');
    outbox.enqueue(
      deviceId: deviceId,
      operationId: operationId,
      ciphertext: await sealChange(operationId, plaintext),
    );
  }

  Future<int> flush(SyncOutbox outbox) {
    final session = _session;
    if (session == null || !_owns(outbox)) return Future.value(0);
    return outbox.flush(
      this,
      senderOnline: () => session == _session && connected,
      backup: session.backup,
      maxPackets: session.automatic ? 8 : null,
    );
  }

  @override
  Future<SavedChange?> save(String operationId, Uint8List ciphertext) async {
    final session = _session;
    if (session == null ||
        !isOnline ||
        session.pending[deviceId] != null ||
        !_uuid.hasMatch(operationId)) {
      return null;
    }
    final pending = session.pending[deviceId] = _Pending(operationId);
    try {
      // Fail closed if an outbox is corrupt, contains plaintext, or belongs
      // to another pairing. Send the original bytes, including on retry.
      final bytes = Uint8List.fromList(ciphertext);
      await _open('change', operationId, bytes, outgoing: true);
      // Pace initial transfers below the server's per-socket frame limit.
      if (session.automatic) await session.pace();
      if (session != _session ||
          !isOnline ||
          session.pending[deviceId] != pending) {
        return null;
      }
      _send(session, 'change', operationId, bytes);
      return await pending.saved.future.timeout(timeout, onTimeout: () => null);
    } on Object {
      return null;
    } finally {
      if (session.pending[deviceId] == pending) {
        session.pending.remove(deviceId);
      }
    }
  }

  Future<Uint8List> _seal(String type, String id, List<int> plaintext) async {
    final box = await _cipher.encrypt(
      plaintext,
      secretKey: _key,
      aad: utf8.encode('denoti-v1/$type/$localDeviceId/$deviceId/$id'),
    );
    return box.concatenation();
  }

  Future<List<int>> _open(
    String type,
    String id,
    Uint8List bytes, {
    bool outgoing = false,
  }) {
    final size = bytes.length - _overhead;
    if (type == 'ack' ? size != 0 : size < 1 || size > _maxChange) {
      throw const FormatException();
    }
    final from = outgoing ? localDeviceId : deviceId;
    final to = outgoing ? deviceId : localDeviceId;
    return _cipher.decrypt(
      SecretBox.fromConcatenation(bytes, nonceLength: 12, macLength: 16),
      secretKey: _key,
      aad: utf8.encode('denoti-v1/$type/$from/$to/$id'),
    );
  }

  void _send(_Session session, String type, String id, Uint8List bytes) {
    session.socket!.add(
      jsonEncode({
        'type': type,
        'to': deviceId,
        'operationId': id,
        'ciphertext': base64Encode(bytes),
      }),
    );
  }

  Future<void> _receive(_Session session, WebSocket socket) async {
    try {
      await for (final frame in socket) {
        if (_session != session || !session.active) break;
        if (frame is! String || frame.length > _frameLimit) {
          throw const FormatException();
        }
        await _handle(session, jsonDecode(frame) as Map<String, dynamic>);
      }
    } on Object {
      // Never log frames, callback errors or authenticated request details.
    } finally {
      if (session == _session) await close();
    }
  }

  Future<void> _handle(_Session session, Map<String, dynamic> message) async {
    final type = message['type'];
    if (!session.ready.isCompleted) {
      final online = message['onlineDeviceIds'];
      if (type != 'ready' ||
          message.length != 3 ||
          message['deviceId'] != localDeviceId ||
          online is! List ||
          !online.every((id) => id is String && _uuid.hasMatch(id)) ||
          online.contains(localDeviceId) ||
          online.toSet().length != online.length) {
        throw const FormatException();
      }
      session.online.addAll(
        online.cast<String>().where(session.routes.containsKey),
      );
      session.ready.complete(true);
      return;
    }

    if (type == 'presence') {
      if (message.length != 3) throw const FormatException();
      final peer = message['deviceId'] as String;
      if (session.routes.containsKey(peer)) {
        final online = message['online'] as bool;
        final changed = online
            ? session.online.add(peer)
            : session.online.remove(peer);
        if (!online) session.finish(peer, null);
        if (changed) session.onPresence?.call();
      }
      return;
    }

    final id = message['operationId'] as String;
    if (!_uuid.hasMatch(id)) throw const FormatException();
    if (type == 'unavailable') {
      if (message.length != 3) throw const FormatException();
      final peer = message['deviceId'] as String;
      if (session.pending[peer]?.id == id) session.finish(peer, null);
      return;
    }
    if (message.length != 4 || (type != 'change' && type != 'ack')) {
      throw const FormatException();
    }
    final route = session.routes[message['from']];
    if (route == null || !route.isOnline) return;
    await route._accept(session, message, type as String, id);
  }

  Future<void> _accept(
    _Session session,
    Map<String, dynamic> message,
    String type,
    String id,
  ) async {
    final pending = session.pending[deviceId];
    if (type == 'ack' && pending?.id != id) return;
    final text = message['ciphertext'] as String;
    final bytes = base64Decode(text);
    if (base64Encode(bytes) != text) throw const FormatException();
    final plaintext = await _open(type, id, bytes);
    if (_session != session || !isOnline) return;
    if (type == 'ack') {
      if (pending == session.pending[deviceId]) {
        session.finish(deviceId, (deviceId: deviceId, operationId: id));
      }
      return;
    }
    if (!await saveIncoming(id, Uint8List.fromList(plaintext))) return;
    final receipt = await _seal('ack', id, const []);
    if (_session == session && isOnline) _send(session, 'ack', id, receipt);
  }

  Future<void> close() async {
    final session = _session;
    if (session == null) return;
    for (final route in session.routes.values) {
      route._session = null;
      session.finish(route.deviceId, null);
    }
    session.http.close(force: true);
    if (!session.ready.isCompleted) {
      session.ready.complete(false);
    } else if (session.active) {
      session.onPresence?.call();
    }
    try {
      await session.socket
          ?.close(WebSocketStatus.normalClosure)
          .timeout(timeout);
    } on Object {
      // The session is already invalid, including any late receipts.
    }
  }

  /// Unlike [close], permanently releases the pair key.
  Future<void> dispose() async {
    await close();
    _key.destroy();
  }
}

final class _Pending {
  _Pending(this.id);
  final String id;
  final saved = Completer<SavedChange?>();
}

final class _Session {
  _Session(this.backup, this.routes, this._active, this.onPresence);
  final BackupDecision backup;
  final Map<String, RelayClient> routes;
  final bool Function()? _active;
  final void Function()? onPresence;
  final http = _UpgradeClient();
  final ready = Completer<bool>();
  WebSocket? socket;
  final online = <String>{};
  final pending = <String, _Pending>{};
  final _clock = Stopwatch()..start();
  int _nextSend = 0;

  bool get active => _active?.call() ?? true;
  bool get automatic => _active != null;

  Future<void> pace() async {
    final now = _clock.elapsedMilliseconds;
    final delay = _nextSend - now;
    _nextSend = (delay > 0 ? _nextSend : now) + 40;
    if (delay > 0) await Future<void>.delayed(Duration(milliseconds: delay));
  }

  void finish(String peer, SavedChange? receipt) {
    pending.remove(peer)?.saved.complete(receipt);
  }
}

// WebSocket.connect delegates the upgrade to openUrl. Disable redirects on
// that request itself, before an HTTP response can forward the bearer token.
final class _UpgradeClient implements HttpClient {
  final _client = HttpClient()..findProxy = (_) => 'DIRECT';

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    final request = await _client.openUrl(method, url);
    request.followRedirects = false;
    return request;
  }

  @override
  void close({bool force = false}) => _client.close(force: force);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Only WebSocket upgrades are permitted');
}
