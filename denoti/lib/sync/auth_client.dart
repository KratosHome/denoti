import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';

import 'sync_api.dart';

enum AuthFailure implements Exception {
  cancelled,
  unavailable,
  invalid,
  conflict,
  unauthorized,
}

// Only fixed categories cross the web sign-in boundary. Never forward native
// exception messages, URLs or callback parameters.
enum WebAuthIssue implements Exception {
  webSession,
  webTimeout,
  callbackAddress,
  callbackState,
  callbackFragment,
  callbackFields,
  callbackCode,
  providerRejected,
}

/// Ephemeral proof for one sign-in or linking attempt, never written to SQLite.
class AuthFlow {
  const AuthFlow({
    required this.provider,
    required this._flowId,
    required this._verifier,
    this._token,
    this.url,
    this._nonce,
    this._clientId,
    this._appState,
  });

  final String provider;
  final Uri? url;
  final String _flowId, _verifier;
  final String? _token, _nonce, _clientId, _appState;
  bool get returnsToApp => _appState != null;
}

/// A successful link proof carries a confirmation, never a replacement session.
class AuthResult {
  const AuthResult({
    this.token,
    this.expiresAt,
    this.profileId,
    this.deviceId,
    this.sessionId,
    this.confirmation,
  });

  final String? token, profileId, deviceId, sessionId, confirmation;
  final DateTime? expiresAt;
}

class AuthClient {
  AuthClient({
    required Uri origin,
    String? platform,
    bool allowInsecureLoopback = false,
    this.timeout = const Duration(seconds: 15),
  }) : _origin = origin,
       _platform = platform ?? Platform.operatingSystem {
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
        timeout <= Duration.zero ||
        !const {
          'ios',
          'android',
          'macos',
          'linux',
          'windows',
        }.contains(_platform)) {
      throw ArgumentError('Invalid authentication configuration');
    }
  }

  static AuthClient? configured() {
    const value = String.fromEnvironment('DENOTI_API_ORIGIN');
    if (value.isEmpty) return null;
    final origin = Uri.tryParse(value);
    if (origin == null) return null;
    try {
      return AuthClient(origin: origin);
    } on ArgumentError {
      return null;
    }
  }

  static const _channel = MethodChannel('app.denoti.journal/sign_in');
  static const _webAuth = MethodChannel('app.denoti.journal/web_auth');
  static const _providers = {'apple', 'google', 'microsoft'};
  static final _opaque = RegExp(r'^[A-Za-z0-9_-]{43}$');
  static final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
  final Uri _origin;
  Uri get origin => _origin;
  final String _platform;
  String get platform => _platform;
  final Duration timeout;

  bool _canReturnToApp(String? provider) =>
      provider == 'google' && (_platform == 'macos' || _platform == 'ios');

  SyncApi session(String token) => SyncApi(
    origin: _origin,
    token: token,
    allowInsecureLoopback: _origin.scheme == 'http',
    timeout: timeout,
  );

  Future<Set<String>> linkedProviders(String token) async =>
      Set.unmodifiable((await session(token).profile()).providers);

  Future<void> signOut(String token) async {
    await session(token).signOut();
    if (_platform != 'android') return;
    try {
      await _channel.invokeMethod<void>('clearGoogle').timeout(timeout);
    } on Object {
      // A device provider failure cannot undo server-side revocation.
    }
  }

  Future<Map<String, dynamic>> _request(
    String path, {
    Map<String, String>? body,
    String? token,
    bool noContent = false,
  }) async {
    if (token != null && !_opaque.hasMatch(token)) {
      throw AuthFailure.unauthorized;
    }
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    Future<Map<String, dynamic>> run() async {
      final request = await client.openUrl(
        body == null ? 'GET' : 'POST',
        _origin.resolve(path),
      );
      request.followRedirects = false;
      if (path == '/v1/auth/providers') {
        request.headers.set('X-Denoti-Platform', _platform);
      }
      if (path == '/v1/auth/start' && _canReturnToApp(body?['provider'])) {
        request.headers.set('X-Denoti-Return', 'app');
      }
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close();
      switch (response.statusCode) {
        case 400:
          throw AuthFailure.invalid;
        case 401 || 403:
          throw AuthFailure.unauthorized;
        case 409:
          throw AuthFailure.conflict;
        case 204 when noContent:
          return const {};
        case 200 when !noContent:
          break;
        default:
          throw AuthFailure.unavailable;
      }
      final bytes = BytesBuilder(copy: false);
      await for (final part in response) {
        if (bytes.length + part.length > 32768) throw AuthFailure.invalid;
        bytes.add(part);
      }
      final data = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (data is! Map<String, dynamic>) throw AuthFailure.invalid;
      return data;
    }

    try {
      return await run().timeout(timeout);
    } on AuthFailure {
      rethrow;
    } on FormatException {
      throw AuthFailure.invalid;
    } on Object {
      // Neither raw platform errors nor response bodies reach application logs.
      throw AuthFailure.unavailable;
    } finally {
      client.close(force: true);
    }
  }

  Future<Set<String>> providers() async {
    final data = await _request('/v1/auth/providers');
    final values = data['providers'];
    if (data.length != 1 ||
        values is! List ||
        !values.every(_providers.contains) ||
        values.length != values.toSet().length) {
      throw AuthFailure.invalid;
    }
    return Set<String>.unmodifiable(values.cast<String>());
  }

  static String _field(Object? value, RegExp pattern) {
    if (value is! String || !pattern.hasMatch(value)) throw AuthFailure.invalid;
    return value;
  }

  Uri _authorizationUrl(String provider, Object? value) {
    final url = value is String ? Uri.tryParse(value) : null;
    if (url == null ||
        url.scheme != 'https' ||
        url.port != 443 ||
        url.userInfo.isNotEmpty ||
        url.hasFragment ||
        !url.hasQuery) {
      throw AuthFailure.invalid;
    }
    final trusted = switch (provider) {
      'apple' =>
        url.host == 'appleid.apple.com' && url.path == '/auth/authorize',
      'google' =>
        url.host == 'accounts.google.com' && url.path == '/o/oauth2/v2/auth',
      'microsoft' =>
        url.host == 'login.microsoftonline.com' &&
            url.pathSegments.length == 4 &&
            (url.pathSegments.first == 'consumers' ||
                _uuid.hasMatch(url.pathSegments.first)) &&
            url.path.endsWith('/oauth2/v2.0/authorize'),
      _ => false,
    };
    if (!trusted) throw AuthFailure.invalid;
    return url;
  }

  Future<AuthFlow> start(String provider, {String? token}) async {
    if (!_providers.contains(provider)) throw AuthFailure.invalid;
    final random = Random.secure();
    final verifier = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    ).replaceAll('=', '');
    final hash = await Sha256().hash(ascii.encode(verifier));
    final data = await _request(
      '/v1/auth/start',
      token: token,
      body: {
        'provider': provider,
        'platform': _platform,
        'challenge': base64UrlEncode(hash.bytes).replaceAll('=', ''),
      },
    );
    final flowId = _field(data['flowId'], _opaque);
    if (provider == 'google' && _platform == 'android') {
      if (data.length != 3) throw AuthFailure.invalid;
      return AuthFlow(
        provider: provider,
        flowId: flowId,
        verifier: verifier,
        token: token,
        nonce: _field(data['nonce'], _opaque),
        clientId: _field(data['clientId'], RegExp(r'^[A-Za-z0-9._-]{1,256}$')),
      );
    }
    final url = _authorizationUrl(provider, data['url']);
    String? appState;
    if (data.containsKey('returnMode')) {
      if (!_canReturnToApp(provider) || data['returnMode'] != 'app') {
        throw AuthFailure.invalid;
      }
      final digest = await Sha256().hash(ascii.encode(flowId));
      appState = base64UrlEncode(digest.bytes).replaceAll('=', '');
      final states = url.queryParametersAll['state'];
      if (states == null || states.length != 1 || states.single != appState) {
        throw AuthFailure.invalid;
      }
    }
    if (data.length != (appState == null ? 2 : 3)) throw AuthFailure.invalid;
    return AuthFlow(
      provider: provider,
      flowId: flowId,
      verifier: verifier,
      token: token,
      url: url,
      appState: appState,
    );
  }

  Future<String> authenticateWeb(AuthFlow flow) async {
    if (!_canReturnToApp(flow.provider) ||
        !flow.returnsToApp ||
        flow.url == null) {
      throw AuthFailure.invalid;
    }
    try {
      final code = await _webAuth
          .invokeMethod<String>('authenticate', {
            'url': flow.url.toString(),
            'state': flow._appState,
          })
          .timeout(const Duration(minutes: 5));
      return _field(code, _opaque);
    } on TimeoutException {
      await cancelWeb(flow);
      throw WebAuthIssue.webTimeout;
    } on PlatformException catch (error) {
      for (final issue in WebAuthIssue.values) {
        if (issue.name == error.code) throw issue;
      }
      throw switch (error.code) {
        'cancelled' => AuthFailure.cancelled,
        'invalid' => AuthFailure.invalid,
        _ => AuthFailure.unavailable,
      };
    } on AuthFailure {
      rethrow;
    } on Object {
      throw AuthFailure.unavailable;
    }
  }

  Future<void> cancelWeb(AuthFlow flow) async {
    if (!flow.returnsToApp) return;
    try {
      await _webAuth
          .invokeMethod<void>('cancel', {'state': flow._appState})
          .timeout(timeout);
    } on Object {
      // The platform may already have closed the system sheet.
    }
  }

  Future<String> googleCredential(AuthFlow flow) async {
    if (_platform != 'android' ||
        flow.provider != 'google' ||
        flow.url != null ||
        flow._nonce == null ||
        flow._clientId == null) {
      throw AuthFailure.invalid;
    }
    try {
      final idToken = await _channel
          .invokeMethod<String>('google', {
            'clientId': flow._clientId,
            'nonce': flow._nonce,
          })
          .timeout(const Duration(minutes: 5));
      if (idToken == null || idToken.isEmpty) throw AuthFailure.invalid;
      return idToken;
    } on PlatformException catch (error) {
      throw switch (error.code) {
        'cancelled' => AuthFailure.cancelled,
        'unavailable' => AuthFailure.unavailable,
        _ => AuthFailure.invalid,
      };
    } on AuthFailure {
      rethrow;
    } on Object {
      throw AuthFailure.unavailable;
    }
  }

  Future<AuthResult> finish(
    AuthFlow flow, {
    String? code,
    String? idToken,
    String? token,
  }) async {
    if (token != flow._token) throw AuthFailure.unauthorized;
    final body = {'flowId': flow._flowId, 'verifier': flow._verifier};
    if (flow.url == null) {
      if (code != null ||
          idToken == null ||
          idToken.isEmpty ||
          idToken.length > 12288) {
        throw AuthFailure.invalid;
      }
      body['idToken'] = idToken;
    } else if (flow.returnsToApp) {
      if (idToken != null || !_canReturnToApp(flow.provider)) {
        throw AuthFailure.invalid;
      }
      body['code'] = _field(code, _opaque);
    } else {
      final normalized = code?.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
      if (idToken != null ||
          normalized == null ||
          !RegExp(r'^[0-9A-F]{12}$').hasMatch(normalized)) {
        throw AuthFailure.invalid;
      }
      body['code'] = normalized;
    }
    final data = await _request('/v1/auth/finish', token: token, body: body);
    if (token != null) {
      if (data.length != 1) throw AuthFailure.invalid;
      return AuthResult(confirmation: _field(data['confirmation'], _opaque));
    }
    final grant = parseSession(data);
    if (!grant.expiresAt!.isAfter(DateTime.now())) throw AuthFailure.invalid;
    return grant;
  }

  /// Network and secure-storage grants share the same wire format.
  /// Callers handle expiry separately from invalid data.
  static AuthResult parseSession(Map<String, dynamic> data) {
    final date = data['expiresAt'];
    final expiry = date is String ? DateTime.tryParse(date) : null;
    if (data.length != 5 ||
        expiry == null ||
        !expiry.isUtc ||
        expiry.toIso8601String() != date) {
      throw AuthFailure.invalid;
    }
    return AuthResult(
      token: _field(data['token'], _opaque),
      expiresAt: expiry,
      profileId: _field(data['profileId'], _uuid),
      deviceId: _field(data['deviceId'], _uuid),
      sessionId: _field(data['sessionId'], _uuid),
    );
  }

  Future<void> confirmLink(String confirmation, {required String token}) async {
    if (!_opaque.hasMatch(confirmation)) throw AuthFailure.invalid;
    await _request(
      '/v1/auth/link',
      token: token,
      body: {'confirmation': confirmation},
      noContent: true,
    );
  }
}
