import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'relay_client.dart';

typedef SyncProfile = ({
  String profileId,
  String deviceId,
  String sessionId,
  List<String> providers,
});
typedef SyncDevice = ({String id, String platform});

enum SyncFailure implements Exception {
  unauthorized,
  unavailable,
  invalidResponse,
}

/// One connection attempt, including HTTP checks before the WebSocket is ready.
/// The owner can stop it before the channel has any established routes to close.
final class SyncHandshake {
  bool _cancelled = false;
  HttpClient? _request;
  RelayConnection? _relay;

  void cancel() {
    _cancelled = true;
    _request?.close(force: true);
    final relay = _relay;
    if (relay != null) unawaited(relay.close());
  }

  void _check() {
    if (_cancelled) throw SyncFailure.unavailable;
  }
}

/// Native client for an already authenticated session. There is no implicit
/// account, automatic network access at launch, or journal upload endpoint.
final class SyncApi {
  SyncApi({
    required Uri origin,
    required String token,
    bool allowInsecureLoopback = false,
    this.timeout = const Duration(seconds: 10),
  }) : _origin = origin,
       _token = token {
    final loopback =
        allowInsecureLoopback &&
        origin.scheme == 'http' &&
        const {'127.0.0.1', '::1'}.contains(origin.host);
    if ((!loopback && origin.scheme != 'https') ||
        origin.host.isEmpty ||
        (origin.hasPort && (origin.port < 1 || origin.port > 65535)) ||
        origin.userInfo.isNotEmpty ||
        (origin.path != '' && origin.path != '/') ||
        origin.hasQuery ||
        origin.hasFragment ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(token) ||
        timeout <= Duration.zero) {
      throw ArgumentError('Invalid sync origin or credentials');
    }
  }

  final Uri _origin;
  final String _token;
  final Duration timeout;
  static final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');

  String _id(Object? value) {
    if (value is! String || !_uuid.hasMatch(value)) {
      throw SyncFailure.invalidResponse;
    }
    return value;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, [
    SyncHandshake? handshake,
  ]) async {
    handshake?._check();
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    handshake?._request = client;
    Future<Map<String, dynamic>> run() async {
      final request = await client.openUrl(method, _origin.resolve(path));
      handshake?._check();
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
      final response = await request.close();
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw SyncFailure.unauthorized;
      }
      if (method == 'DELETE' && response.statusCode == 204) return {};
      if (method != 'GET' || response.statusCode != 200) {
        throw SyncFailure.unavailable;
      }
      final body = BytesBuilder(copy: false);
      await for (final part in response) {
        if (body.length + part.length > 65536) {
          throw SyncFailure.invalidResponse;
        }
        body.add(part);
      }
      final data = jsonDecode(utf8.decode(body.takeBytes()));
      if (data is! Map<String, dynamic>) throw SyncFailure.invalidResponse;
      return data;
    }

    try {
      return await run().timeout(timeout);
    } on SyncFailure {
      rethrow;
    } on FormatException {
      throw SyncFailure.invalidResponse;
    } on Object {
      throw SyncFailure.unavailable;
    } finally {
      handshake?._request = null;
      client.close(force: true);
    }
  }

  Future<SyncProfile> profile({SyncHandshake? handshake}) async {
    final data = await _request('GET', '/v1/me', handshake);
    final providers = data['providers'];
    if (providers is! List ||
        providers.toSet().length != providers.length ||
        !providers.every(const {'apple', 'google', 'microsoft'}.contains)) {
      throw SyncFailure.invalidResponse;
    }
    return (
      profileId: _id(data['profileId']),
      deviceId: _id(data['deviceId']),
      sessionId: _id(data['sessionId']),
      providers: List<String>.unmodifiable(providers),
    );
  }

  Future<List<SyncDevice>> devices({SyncHandshake? handshake}) async {
    final data = await _request('GET', '/v1/devices', handshake);
    final entries = data['devices'];
    if (entries is! List) throw SyncFailure.invalidResponse;
    return entries
        .map<SyncDevice>((entry) {
          if (entry is! Map<String, dynamic> ||
              !const {
                'ios',
                'macos',
                'windows',
                'linux',
                'android',
              }.contains(entry['platform'])) {
            throw SyncFailure.invalidResponse;
          }
          return (id: _id(entry['id']), platform: entry['platform'] as String);
        })
        .toList(growable: false);
  }

  /// Caller supplies a trusted pair.
  /// A known profile or a listed device is insufficient proof of trust.
  Future<void> connect(
    RelayClient relay, {
    bool queuedDelivery = false,
    List<RelayClient> peers = const [],
    bool Function()? active,
    void Function()? onPresence,
    SyncHandshake? handshake,
  }) => connectRoutes(
    RelayConnection(
      localDeviceId: relay.localDeviceId,
      routes: [relay, ...peers],
      timeout: relay.timeout,
    ),
    queuedDelivery: queuedDelivery,
    active: active,
    onPresence: onPresence,
    handshake: handshake,
  );

  Future<void> connectRoutes(
    RelayConnection relay, {
    required bool queuedDelivery,
    bool Function()? active,
    void Function()? onPresence,
    void Function()? onRoster,
    SyncHandshake? handshake,
  }) async {
    if (active?.call() == false) throw SyncFailure.unavailable;
    final profileData = await profile(handshake: handshake);
    if (active?.call() == false) throw SyncFailure.unavailable;
    if (profileData.deviceId != relay.localDeviceId) {
      throw SyncFailure.unauthorized;
    }
    final live = (await devices(handshake: handshake))
        .map((device) => device.id)
        .toSet();
    if (relay.routes.any((peer) => !live.contains(peer.deviceId)) ||
        active?.call() == false) {
      // An approved recipient may have disappeared during the upgrade.
      // The automatic worker must refresh its roster without signing out.
      throw active == null ? SyncFailure.unauthorized : SyncFailure.unavailable;
    }
    handshake?._check();
    handshake?._relay = relay;
    try {
      await relay.connect(
        endpoint: _origin.replace(
          scheme: _origin.scheme == 'https' ? 'wss' : 'ws',
          path: queuedDelivery ? '/v2/sync' : '/v1/sync',
        ),
        token: _token,
        queuedDelivery: queuedDelivery,
        onRoster: onRoster,
        active: active,
        onPresence: onPresence,
        allowInsecureLoopback: _origin.scheme == 'http',
      );
    } finally {
      handshake?._relay = null;
    }
  }

  Future<void> signOut() async {
    await _request('DELETE', '/v1/session');
  }
}
