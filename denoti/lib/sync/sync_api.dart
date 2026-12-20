import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'relay_client.dart';
import 'sync_exchange.dart';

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

  Future<Map<String, dynamic>> _request(String method, String path) async {
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    Future<Map<String, dynamic>> run() async {
      final request = await client.openUrl(method, _origin.resolve(path));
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
      client.close(force: true);
    }
  }

  Future<SyncProfile> profile() async {
    final data = await _request('GET', '/v1/me');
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

  Future<List<SyncDevice>> devices() async {
    final data = await _request('GET', '/v1/devices');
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

  /// Caller supplies a trusted pair and the result of the local backup offer.
  /// A known profile or a listed device is insufficient proof of trust.
  Future<void> connect(
    RelayClient relay, {
    required BackupDecision backup,
    bool queuedDelivery = false,
    List<RelayClient> peers = const [],
    bool Function()? active,
    void Function()? onPresence,
  }) async {
    if (!backup.allowsConnection || active?.call() == false) {
      throw StateError('Backup decision required');
    }
    final profileData = await profile();
    if (profileData.deviceId != relay.localDeviceId) {
      throw SyncFailure.unauthorized;
    }
    final live = (await devices()).map((device) => device.id).toSet();
    if (!live.contains(relay.deviceId) ||
        peers.any((peer) => !live.contains(peer.deviceId)) ||
        active?.call() == false) {
      // An approved recipient may have disappeared during the upgrade.
      // The automatic worker must refresh its roster without signing out.
      throw active == null ? SyncFailure.unauthorized : SyncFailure.unavailable;
    }
    await relay.connect(
      endpoint: _origin.replace(
        scheme: _origin.scheme == 'https' ? 'wss' : 'ws',
        path: queuedDelivery ? '/v2/sync' : '/v1/sync',
      ),
      token: _token,
      backup: backup,
      queuedDelivery: queuedDelivery,
      peers: peers,
      active: active,
      onPresence: onPresence,
      allowInsecureLoopback: _origin.scheme == 'http',
    );
  }

  Future<void> signOut() async {
    await _request('DELETE', '/v1/session');
  }
}
