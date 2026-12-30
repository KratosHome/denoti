import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'sync_exchange.dart';
import 'sync_traffic.dart';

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

  RelayConnection? get connection => _session?.connection;
  bool get connected => connection?.connected ?? false;

  @override
  bool get isOnline => connected && _session!.online.contains(deviceId);

  bool get queuedDelivery => _session?.queuedDelivery ?? false;
  bool get canDeliver => connected && (queuedDelivery || isOnline);
  bool get stalled => _session?.deliveries[deviceId]?.stalled ?? false;

  Future<void> connect({
    required Uri endpoint,
    required String token,
    bool allowInsecureLoopback = false,
    bool queuedDelivery = false,
    List<RelayClient> peers = const [],
    bool Function()? active,
    void Function()? onPresence,
  }) =>
      RelayConnection(
        localDeviceId: localDeviceId,
        routes: [this, ...peers],
        timeout: timeout,
      ).connect(
        endpoint: endpoint,
        token: token,
        allowInsecureLoopback: allowInsecureLoopback,
        queuedDelivery: queuedDelivery,
        active: active,
        onPresence: onPresence,
      );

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

  Future<int> flush(SyncOutbox outbox, {void Function()? onDelivered}) {
    final session = _session;
    if (session == null || !_owns(outbox)) return Future.value(0);
    if (session.queuedDelivery) {
      final previous = session.deliveries[deviceId];
      if (previous != null && previous.outbox != outbox) {
        throw StateError('Different sync outbox');
      }
      // A returning peer may have saved a change whose receipt never reached
      // us. Replay this route's pending IDs without dropping the shared socket.
      if (isOnline && session.replayOnReturn.remove(deviceId)) {
        session.deliveries.remove(deviceId);
      }
      final delivery = session.deliveries[deviceId] ??= QueuedDelivery(
        outbox,
        deviceId,
        onDelivered,
      );
      return delivery.flush(
        connected: () => _session == session && canDeliver,
        settle: () => _settle(session, delivery),
        submit: _submit,
        schedule: () => session.onPresence?.call(),
      );
    }
    return outbox.flush(
      this,
      senderOnline: () => session == _session && connected,
      maxPackets: session.automatic ? 8 : null,
    );
  }

  // Keep one cleanup request in flight per peer. A receipt can arrive while
  // another change is being submitted, so this never blocks the receive loop.
  Future<bool> _settle(_Session session, QueuedDelivery delivery) =>
      session.cleaning[deviceId] ??= _drainSettlements(session, delivery)
          .whenComplete(() {
            session.cleaning.remove(deviceId);
          });

  Future<bool> _drainSettlements(
    _Session session,
    QueuedDelivery delivery,
  ) async {
    bool active() => _session == session && canDeliver;
    try {
      final outbox = delivery.outbox;
      for (var i = 0; i < 8 && active(); i++) {
        // Retire stale envelopes before clearing receipts or sending new data.
        final replacement = outbox.nextReplacement(deviceId);
        final id = replacement ?? outbox.nextSettlement(deviceId);
        if (id == null) return true;
        if (!_uuid.hasMatch(id)) throw const FormatException();
        await session.pace();
        if (!active()) return false;
        final pending = session.settlements[deviceId] = _Settlement(
          id,
          supersede: replacement != null,
        );
        session.send(
          jsonEncode({
            'type': pending.supersede ? 'supersede' : 'settled',
            'to': deviceId,
            'operationId': id,
            if (!pending.supersede) 'confirm': true,
          }),
        );
        if (!await pending.cleared.future.timeout(timeout)) return false;
      }
      if (active()) session.onPresence?.call();
      return active();
    } on Object {
      // The durable marker survives a timeout, failed write or socket loss.
      return false;
    } finally {
      session.settlements.remove(deviceId);
    }
  }

  @override
  Future<SavedChange?> save(String operationId, Uint8List ciphertext) async {
    // A v2 ACK can arrive long after submission and requires a bound outbox.
    if (queuedDelivery) return null;
    final result = await _submit(operationId, ciphertext);
    return result?.delivered == true
        ? (deviceId: deviceId, operationId: operationId)
        : null;
  }

  Future<SubmissionResult?> _submit(
    String operationId,
    Uint8List ciphertext,
  ) async {
    final session = _session;
    if (session == null ||
        !canDeliver ||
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
      if (session.automatic || session.queuedDelivery) await session.pace();
      if (session != _session || !canDeliver) return null;
      if (session.pending[deviceId] != pending) {
        return await pending.saved.future;
      }
      pending.sent = true;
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
    session.send(
      jsonEncode({
        'type': type,
        'to': deviceId,
        'operationId': id,
        'ciphertext': base64Encode(bytes),
      }),
    );
  }

  Future<void> _accept(
    _Session session,
    Map<String, dynamic> message,
    String type,
    String id,
  ) async {
    final pending = session.pending[deviceId];
    final delivery = session.deliveries[deviceId];
    if (type == 'ack' && pending?.id != id && delivery == null) return;
    final text = message['ciphertext'] as String;
    final bytes = base64Decode(text);
    if (base64Encode(bytes) != text) throw const FormatException();
    final plaintext = await _open(type, id, bytes);
    if (_session != session || !canDeliver) return;
    if (type == 'ack') {
      if (delivery != null) {
        final current = session.pending[deviceId];
        if (!delivery.confirm(
          id,
          inFlight: current != null && current.id == id && current.sent,
        )) {
          return;
        }
        if (_session != session || !canDeliver) return;
        unawaited(_settle(session, delivery));
      }
      if (session.pending[deviceId]?.id == id) {
        session.finish(deviceId, const SubmissionResult.delivered());
      }
      return;
    }
    if (!await saveIncoming(id, Uint8List.fromList(plaintext))) return;
    final receipt = await _seal('ack', id, const []);
    if (_session == session && canDeliver) _send(session, 'ack', id, receipt);
  }

  Future<void> close() async {
    await connection?.close();
  }

  /// Unlike [close], permanently releases the pair key.
  Future<void> dispose() async {
    await close();
    _key.destroy();
  }
}

/// One authenticated socket per installation. It can listen for the first
/// trusted peer without constructing a pair or accepting journal changes.
final class RelayConnection {
  RelayConnection({
    required this.localDeviceId,
    required List<RelayClient> routes,
    this.timeout = const Duration(seconds: 10),
  }) : routes = List.unmodifiable(routes);

  final String localDeviceId;
  final List<RelayClient> routes;
  final Duration timeout;
  _Session? _session;
  bool get rosterEvents => _session?.rosterRevision != null;

  bool get connected =>
      _session?.active != false &&
      _session?.ready.isCompleted == true &&
      _session?.socket?.readyState == WebSocket.open;

  Future<void> connect({
    required Uri endpoint,
    required String token,
    bool allowInsecureLoopback = false,
    bool queuedDelivery = false,
    void Function()? onRoster,
    bool Function()? active,
    void Function()? onPresence,
  }) async {
    final pairs = {for (final route in routes) route.deviceId: route};
    if (_session != null ||
        !_uuid.hasMatch(localDeviceId) ||
        timeout <= Duration.zero ||
        active?.call() == false ||
        (onRoster != null && !queuedDelivery) ||
        (pairs.isEmpty && onRoster == null) ||
        pairs.length != routes.length ||
        pairs.values.any(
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
        endpoint.path != (queuedDelivery ? '/v2/sync' : '/v1/sync') ||
        endpoint.hasQuery ||
        endpoint.hasFragment ||
        !_bearer.hasMatch(token)) {
      throw ArgumentError('Invalid relay endpoint or credentials');
    }

    // Uri.port defaults to zero for ws/wss on some Dart SDKs.
    final address = endpoint.hasPort
        ? endpoint
        : endpoint.replace(port: loopback ? 80 : 443);
    final session = _session = _Session(
      this,
      pairs,
      active,
      onPresence,
      onRoster,
      queuedDelivery,
    );
    for (final route in routes) {
      route._session = session;
    }
    try {
      SyncTraffic.wsAttempts.record();
      final socket = await WebSocket.connect(
        address.toString(),
        headers: {
          HttpHeaders.authorizationHeader: 'Bearer $token',
          if (onRoster != null) 'X-Denoti-Roster-Events': 'v1',
        },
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

  Future<void> _receive(_Session session, WebSocket socket) async {
    try {
      await for (final frame in socket) {
        if (_session != session || !session.active) break;
        if (frame is! String || frame.length > _frameLimit) {
          throw const FormatException();
        }
        SyncTraffic.framesIn.record();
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
      final events =
          session.onRoster != null &&
          message['rosterRevision'] is int &&
          message['rosterRevision'] == 0;
      if (type != 'ready' ||
          message.length != (events ? 4 : 3) ||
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
      if (events) session.rosterRevision = 0;
      SyncTraffic.wsReady.record();
      if (events) SyncTraffic.eventReady.record();
      session.ready.complete(true);
      return;
    }

    if (type == 'roster') {
      final previous = session.rosterRevision;
      final revision = message['revision'];
      if (previous == null ||
          message.length != 2 ||
          revision is! int ||
          revision < 1 ||
          revision > 9007199254740991) {
        throw const FormatException();
      }
      if (revision <= previous) return;
      // Events are hints. Even a gap only requires one authoritative GET.
      session.rosterRevision = revision;
      session.onRoster!();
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
        if (!online && !session.queuedDelivery) session.finish(peer, null);
        if (changed && !online && session.queuedDelivery) {
          final delivery = session.deliveries[peer];
          if (delivery != null && delivery.outbox.pendingFor(peer) > 0) {
            session.replayOnReturn.add(peer);
          }
        }
        if (changed) session.onPresence?.call();
      }
      return;
    }

    final id = message['operationId'] as String;
    if (!_uuid.hasMatch(id)) throw const FormatException();
    if (type == 'queued') {
      if (!session.queuedDelivery || message.length != 4) {
        throw const FormatException();
      }
      final peer = message['deviceId'] as String;
      final timestamp = message['expiresAt'] as String;
      final expires = DateTime.parse(timestamp);
      if (!expires.isUtc ||
          expires.toIso8601String() != timestamp ||
          !expires.isAfter(DateTime.now())) {
        throw const FormatException();
      }
      final pending = session.pending[peer];
      if (pending != null && pending.id == id && pending.sent) {
        session.finish(peer, SubmissionResult.queued(expires));
      }
      return;
    }
    if (type == 'cleared' || type == 'superseded') {
      if (!session.queuedDelivery || message.length != 3) {
        throw const FormatException();
      }
      final peer = message['deviceId'] as String;
      if (!_uuid.hasMatch(peer)) throw const FormatException();
      final request = session.settlements[peer];
      if (request == null ||
          request.id != id ||
          request.supersede != (type == 'superseded')) {
        return;
      }
      final outbox = session.deliveries[peer]!.outbox;
      final removed = request.supersede
          ? outbox.clearReplacement(peer, id)
          : outbox.clearSettlement(peer, id);
      session.finishSettlement(peer, removed);
      return;
    }
    if (type == 'unavailable') {
      if (message.length != 3) throw const FormatException();
      final peer = message['deviceId'] as String;
      if (session.settlements[peer]?.id == id) {
        session.finishSettlement(peer, false);
      } else if (session.pending[peer]?.id == id) {
        session.finish(peer, null);
      }
      return;
    }
    if (message.length != 4 || (type != 'change' && type != 'ack')) {
      throw const FormatException();
    }
    final from = message['from'] as String;
    if (!_uuid.hasMatch(from) || from == localDeviceId) {
      throw const FormatException();
    }
    final route = session.routes[from];
    if (route == null) {
      // A profile may contain devices whose keys have not been compared on
      // this installation. Release their inbox slots without accepting data.
      if (session.queuedDelivery && type == 'change') {
        await session.pace();
        if (_session == session && connected) {
          session.send(
            jsonEncode({'type': 'defer', 'to': from, 'operationId': id}),
          );
        }
      }
      return;
    }
    if (!route.canDeliver) return;
    await route._accept(session, message, type as String, id);
  }

  Future<void> close() async {
    final session = _session;
    if (session == null) return;
    _session = null;
    for (final route in session.routes.values) {
      route._session = null;
      session.finish(route.deviceId, null);
      session.finishSettlement(route.deviceId, false);
    }
    session.http.close(force: true);
    if (!session.ready.isCompleted) {
      session.ready.complete(false);
    } else if (session.active || session.rosterRevision != null) {
      // The owner may be asleep until renewal. Wake it on socket loss even
      // when changing grants or approvals has already invalidated the routes.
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

  Future<void> dispose() async {
    await close();
    for (final route in routes) {
      route._key.destroy();
    }
  }
}

final class _Settlement {
  _Settlement(this.id, {required this.supersede});
  final String id;
  final bool supersede;
  final cleared = Completer<bool>();
}

final class _Pending {
  _Pending(this.id);
  final String id;
  bool sent = false;
  final saved = Completer<SubmissionResult?>();
}

final class _Session {
  _Session(
    this.connection,
    this.routes,
    this._active,
    this.onPresence,
    this.onRoster,
    this.queuedDelivery,
  );
  final RelayConnection connection;
  final void Function()? onRoster;
  int? rosterRevision;
  final bool queuedDelivery;
  final deliveries = <String, QueuedDelivery>{};
  final replayOnReturn = <String>{};
  final cleaning = <String, Future<bool>>{};
  final settlements = <String, _Settlement>{};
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

  void send(String frame) {
    socket!.add(frame);
    SyncTraffic.framesOut.record();
  }

  Future<void> pace() async {
    final now = _clock.elapsedMilliseconds;
    final delay = _nextSend - now;
    _nextSend = (delay > 0 ? _nextSend : now) + 40;
    if (delay > 0) await Future<void>.delayed(Duration(milliseconds: delay));
  }

  void finishSettlement(String peer, bool cleared) {
    settlements.remove(peer)?.cleared.complete(cleared);
  }

  void finish(String peer, SubmissionResult? receipt) {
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
