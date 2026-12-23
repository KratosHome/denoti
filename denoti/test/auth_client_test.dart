import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Loopback extends HttpOverrides {}

const _googleUrl = 'https://accounts.google.com/o/oauth2/v2/auth?state=xyz';
const _appleUrl = 'https://appleid.apple.com/auth/authorize?state=xyz';
const _microsoftUrl =
    'https://login.microsoftonline.com/consumers/oauth2/v2.0/authorize?state=xyz';
const _clientId = 'test.apps.googleusercontent.com';
const _channel = MethodChannel('app.denoti.journal/sign_in');
final _flowId = 'A' * 43;
final _token = 'B' * 43;
final _nonce = 'C' * 43;
final _confirmation = 'D' * 43;
final _appCode = 'aZ-_' * 10 + '19w';
final _grant = {
  'token': _token,
  'profileId': 'b17be638-6afa-4375-9e00-332d50d12b92',
  'deviceId': '89da26c7-c790-49b7-be46-4455d48f5e3a',
  'sessionId': '472a419a-ee50-4568-8e56-6f0dff8502a5',
  'expiresAt': DateTime.now()
      .toUtc()
      .add(const Duration(hours: 1))
      .toIso8601String(),
};

Future<String> _s256(String value) async {
  final digest = await Sha256().hash(ascii.encode(value));
  return base64UrlEncode(digest.bytes).replaceAll('=', '');
}

typedef _Call = ({
  String path,
  String method,
  String? authorization,
  String? returnMode,
  Map<String, dynamic> body,
});

class _Fixture {
  _Fixture(this.origin);
  final Uri origin;
  final calls = <_Call>[];
  int status = 200;
  Object? data;
  String? redirect, requestedPlatform;

  AuthClient client([String platform = 'ios']) => AuthClient(
    origin: origin,
    platform: platform,
    allowInsecureLoopback: true,
  );

  Future<void> respond(HttpRequest req) async {
    requestedPlatform = req.headers.value('X-Denoti-Platform');
    final text = await utf8.decoder.bind(req).join();
    calls.add((
      path: req.uri.toString(),
      method: req.method,
      authorization: req.headers.value(HttpHeaders.authorizationHeader),
      returnMode: req.headers.value('X-Denoti-Return'),
      body: text.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(text) as Map<String, dynamic>,
    ));
    final response = req.response..statusCode = status;
    response.headers.contentType = ContentType.json;
    if (redirect != null) response.headers.set('location', redirect!);
    if (status != 204) response.write(jsonEncode(data));
    await response.close();
  }
}

void _localTest(String name, Future<void> Function(_Fixture) run) {
  test(name, () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final fixture = _Fixture(Uri.parse('http://127.0.0.1:${server.port}'));
    server.listen(fixture.respond);
    await HttpOverrides.runWithHttpOverrides(() => run(fixture), _Loopback());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('No implicit endpoints, proxies or credentials in URLs', () {
    if (!const bool.hasEnvironment('DENOTI_API_ORIGIN')) {
      expect(AuthClient.configured(), isNull);
    }
    expect(
      () => AuthClient(origin: Uri.parse('http://127.0.0.1')),
      throwsArgumentError,
    );
    for (final text in [
      'http://example.org',
      'http://localhost',
      'https://user@example.org',
      'https://example.org/api',
      'https://example.org?key=x',
      'https://example.org#secret',
      'https://example.org:65536',
    ]) {
      expect(
        () => AuthClient(origin: Uri.parse(text), allowInsecureLoopback: true),
        throwsArgumentError,
      );
    }
  });

  _localTest(
    'Providers are fetched explicitly and unsupported providers fail closed',
    (f) async {
      final client = f.client();
      expect(f.calls, isEmpty);
      f.data = {
        'providers': ['apple', 'google', 'microsoft'],
      };
      expect(await client.providers(), {'apple', 'google', 'microsoft'});
      expect(f.requestedPlatform, 'ios');
      expect(f.calls.single.method, 'GET');
      expect(f.calls.single.path, '/v1/auth/providers');
      expect(f.calls.single.returnMode, isNull);
      expect(f.calls.single.body, isEmpty);
      expect(f.calls.single.authorization, isNull);
      await expectLater(client.start('password'), throwsA(AuthFailure.invalid));
      expect(f.calls, hasLength(1));
      for (final values in [
        ['google', 'google'],
        ['unknown'],
        [null],
        'abc',
      ]) {
        f.data = {'providers': values};
        await expectLater(client.providers(), throwsA(AuthFailure.invalid));
      }
    },
  );

  _localTest('Reloads linked providers from the authenticated profile', (
    f,
  ) async {
    final client = f.client();
    f.data = {
      'profileId': _grant['profileId'],
      'deviceId': _grant['deviceId'],
      'sessionId': _grant['sessionId'],
      'providers': ['apple', 'google'],
    };
    expect(await client.linkedProviders(_token), {'apple', 'google'});
    expect(f.calls.single.path, '/v1/me');
    expect(f.calls.single.method, 'GET');
    expect(f.calls.single.authorization, 'Bearer $_token');
    f.status = 401;
    await expectLater(
      client.linkedProviders(_token),
      throwsA(SyncFailure.unauthorized),
    );
  });

  _localTest(
    'An older backend keeps browser hand-off and fresh PKCE for each flow',
    (f) async {
      final client = f.client('macos');
      final challenges = <String>{};
      for (final entry in {
        'apple': _appleUrl,
        'google': _googleUrl,
        'microsoft': _microsoftUrl,
      }.entries) {
        f.data = {'flowId': _flowId, 'url': entry.value};
        final flow = await client.start(entry.key);
        final first = f.calls.last;
        expect(first.path, '/v1/auth/start');
        expect(first.authorization, isNull);
        expect(first.returnMode, entry.key == 'google' ? 'app' : null);
        expect(first.method, 'POST');
        expect(
          first.body.keys,
          unorderedEquals(['platform', 'provider', 'challenge']),
        );
        expect(first.body['platform'], 'macos');
        expect(first.body['provider'], entry.key);
        expect(flow.url.toString(), entry.value);
        expect(flow.provider, entry.key);
        expect(flow.returnsToApp, isFalse);
        await expectLater(
          client.authenticateWeb(flow),
          throwsA(AuthFailure.invalid),
        );
        await expectLater(
          client.finish(flow, code: _appCode),
          throwsA(AuthFailure.invalid),
        );
        expect(f.calls.last.path, '/v1/auth/start');
        final challenge = first.body['challenge'] as String;
        expect(challenges.add(challenge), isTrue);
        expect(challenge, matches(r'^[A-Za-z0-9_-]{43}$'));
        f.data = _grant;
        final grant = await client.finish(flow, code: ' abcd-ef01 2345 ');
        final last = f.calls.last;
        expect(last.path, '/v1/auth/finish');
        expect(last.authorization, isNull);
        expect(last.returnMode, isNull);
        expect(last.body.keys, unorderedEquals(['flowId', 'code', 'verifier']));
        expect(last.body['code'], 'ABCDEF012345');
        expect(last.body['flowId'], _flowId);
        final verifier = last.body['verifier'] as String;
        expect(verifier, matches(r'^[A-Za-z0-9_-]{43}$'));
        expect(challenge, await _s256(verifier));
        expect(grant.token, _token);
        expect(grant.profileId, _grant['profileId']);
        expect(grant.confirmation, isNull);
        expect(grant.expiresAt!.isUtc, isTrue);
        expect(grant.toString(), isNot(contains(_token)));
        expect(flow.toString(), isNot(contains(verifier)));
      }
      f.status = 204;
      await client.signOut(_token);
      expect(f.calls.last.path, '/v1/session');
      expect(f.calls.last.authorization, 'Bearer $_token');
    },
  );

  for (final platform in ['ios', 'macos']) {
    _localTest('Google on $platform exchanges the exact app code with PKCE', (
      f,
    ) async {
      final client = f.client(platform);
      final url = Uri.parse(_googleUrl).replace(
        queryParameters: {'scope': 'openid', 'state': await _s256(_flowId)},
      );
      f.data = {'flowId': _flowId, 'url': url.toString(), 'returnMode': 'app'};
      final flow = await client.start('google');
      final start = f.calls.single;
      expect(start.path, '/v1/auth/start');
      expect(start.returnMode, 'app');
      expect(start.authorization, isNull);
      expect(
        start.body.keys,
        unorderedEquals(['platform', 'provider', 'challenge']),
      );
      expect(start.body['platform'], platform);
      expect(start.body['provider'], 'google');
      expect(flow.returnsToApp, isTrue);
      expect(flow.url, url);
      for (final code in [
        null,
        'ABCDEF012345',
        ' $_appCode',
        '$_appCode=',
        '+' * 43,
      ]) {
        await expectLater(
          client.finish(flow, code: code),
          throwsA(AuthFailure.invalid),
        );
      }
      await expectLater(
        client.finish(flow, code: _appCode, idToken: 'unexpected'),
        throwsA(AuthFailure.invalid),
      );
      expect(f.calls, hasLength(1));
      f.data = _grant;
      final grant = await client.finish(flow, code: _appCode);
      expect(grant.token, _token);
      expect(f.calls, hasLength(2));
      final finish = f.calls.last;
      expect(finish.method, 'POST');
      expect(finish.path, '/v1/auth/finish');
      expect(finish.returnMode, isNull);
      expect(finish.authorization, isNull);
      final verifier = finish.body['verifier'] as String;
      expect(verifier, matches(r'^[A-Za-z0-9_-]{43}$'));
      expect(start.body['challenge'], await _s256(verifier));
      expect(finish.body, {
        'flowId': _flowId,
        'code': _appCode,
        'verifier': verifier,
      });
    });
  }

  _localTest('App return requires one matching state and explicit support', (
    f,
  ) async {
    final state = await _s256(_flowId);
    final url = _googleUrl.replaceFirst('xyz', state);
    final app = {'flowId': _flowId, 'url': url, 'returnMode': 'app'};
    for (final response in [
      {...app, 'url': url.replaceFirst('state=', 'other=')},
      {...app, 'flowId': _nonce},
      {...app, 'url': '$url&state=$state'},
      {...app, 'returnMode': 'unknown'},
      {...app, 'returnMode': null},
      {...app, 'extra': true},
    ]) {
      f.data = response;
      await expectLater(
        f.client().start('google'),
        throwsA(AuthFailure.invalid),
      );
    }
    for (final (platform, provider, endpoint) in [
      ('linux', 'google', _googleUrl),
      ('windows', 'google', _googleUrl),
      ('android', 'google', _googleUrl),
      ('ios', 'apple', _appleUrl),
      ('macos', 'microsoft', _microsoftUrl),
    ]) {
      f.data = {...app, 'url': endpoint.replaceFirst('xyz', state)};
      await expectLater(
        f.client(platform).start(provider),
        throwsA(AuthFailure.invalid),
      );
      expect(f.calls.last.returnMode, isNull);
    }
    expect(f.calls.every((call) => call.path == '/v1/auth/start'), isTrue);
  });

  _localTest(
    'Wrong host, port, provider, URL path or Android fallback cannot launch a browser',
    (f) async {
      for (final url in [
        'https://accounts.google.com.example.org/o/oauth2/v2/auth?state=xyz',
        'http://accounts.google.com/o/oauth2/v2/auth?state=xyz',
        'https://accounts.google.com:4444/o/oauth2/v2/auth?state=xyz',
        'https://user@accounts.google.com/o/oauth2/v2/auth?state=xyz',
        'https://accounts.google.com/redirect?next=example.org',
        '$_googleUrl#fragment',
        _appleUrl,
        _microsoftUrl,
      ]) {
        f.data = {'flowId': _flowId, 'url': url};
        await expectLater(
          f.client().start('google'),
          throwsA(AuthFailure.invalid),
        );
      }
      f.data = {'flowId': _flowId, 'url': _googleUrl};
      await expectLater(
        f.client('android').start('google'),
        throwsA(AuthFailure.invalid),
      );
    },
  );

  _localTest(
    'Android invokes Credential Manager with the server nonce and returns only its ID token',
    (f) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final client = f.client('android');
      f.data = {'flowId': _flowId, 'clientId': _clientId, 'nonce': _nonce};
      final flow = await client.start('google');
      expect(flow.url, isNull);
      const idToken = 'synthetic.id.token';
      String? error;
      messenger.setMockMethodCallHandler(_channel, (call) async {
        expect(call.method, 'google');
        expect(call.arguments, {'clientId': _clientId, 'nonce': _nonce});
        if (error != null) {
          throw PlatformException(code: error, message: idToken);
        }
        return idToken;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
      for (final kind in ['cancelled', 'unavailable', 'failed']) {
        error = kind;
        await expectLater(
          client.googleCredential(flow),
          throwsA(switch (kind) {
            'cancelled' => AuthFailure.cancelled,
            'unavailable' => AuthFailure.unavailable,
            _ => AuthFailure.invalid,
          }),
        );
      }
      error = null;
      await expectLater(
        client.finish(flow, code: 'ABCDEF012345'),
        throwsA(AuthFailure.invalid),
      );
      await expectLater(
        client.finish(flow, idToken: 'x' * 12289),
        throwsA(AuthFailure.invalid),
      );
      expect(f.calls, hasLength(1));
      f.data = _grant;
      final grant = await client.finish(
        flow,
        idToken: await client.googleCredential(flow),
      );
      expect(
        f.calls.last.body.keys,
        unorderedEquals(['idToken', 'flowId', 'verifier']),
      );
      expect(f.calls.last.body['idToken'], idToken);
      expect(grant.token, _token);
    },
  );

  _localTest(
    'Android clears credentials only after server revocation, best effort',
    (f) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final client = f.client('android');
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(_channel, (call) async {
        calls.add(call);
        throw PlatformException(code: 'unavailable');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
      f.status = 503;
      await expectLater(
        client.signOut(_token),
        throwsA(SyncFailure.unavailable),
      );
      expect(calls, isEmpty);
      f.status = 204;
      await f.client('ios').signOut(_token);
      expect(calls, isEmpty);
      await client.signOut(_token);
      expect(f.calls.last.method, 'DELETE');
      expect(f.calls.last.path, '/v1/session');
      expect(calls.single.method, 'clearGoogle');
      expect(calls.single.arguments, isNull);
    },
  );

  _localTest(
    'Link proof is session-bound and requires an explicit confirmation',
    (f) async {
      f.data = {'flowId': _flowId, 'url': _appleUrl};
      final client = f.client();
      final link = await client.start('apple', token: _token);
      const code = 'ABCDEF123456';
      await expectLater(
        client.finish(link, code: code),
        throwsA(AuthFailure.unauthorized),
      );
      await expectLater(
        client.finish(link, code: 'wrong', token: _token),
        throwsA(AuthFailure.invalid),
      );
      expect(f.calls, hasLength(1));
      f.data = {'confirmation': _confirmation};
      final proof = await client.finish(link, code: code, token: _token);
      expect(proof.token, isNull);
      expect(proof.confirmation, _confirmation);
      expect(f.calls, hasLength(2));
      f.status = 204;
      await client.confirmLink(proof.confirmation!, token: _token);
      expect(f.calls.last.path, '/v1/auth/link');
      expect(f.calls.last.body, {'confirmation': _confirmation});
      expect(f.calls.every((r) => r.authorization == 'Bearer $_token'), isTrue);
    },
  );

  _localTest(
    'No automatic redirects, token leakage or unbounded error bodies',
    (f) async {
      final client = f.client();
      f.status = 302;
      f.redirect = f.origin.resolve('/leak').toString();
      await expectLater(client.providers(), throwsA(AuthFailure.unavailable));
      expect(f.calls, hasLength(1));
      f.status = 307;
      await expectLater(
        client.start('apple', token: _token),
        throwsA(AuthFailure.unavailable),
      );
      expect(f.calls, hasLength(2));
      f.redirect = null;
      f.data = {'private': _token};
      for (final item in {
        400: AuthFailure.invalid,
        401: AuthFailure.unauthorized,
        409: AuthFailure.conflict,
        503: AuthFailure.unavailable,
      }.entries) {
        f.status = item.key;
        await expectLater(
          client.confirmLink(_confirmation, token: _token),
          throwsA(item.value),
        );
      }
      f.status = 200;
      f.data = 'x' * 32769;
      await expectLater(client.providers(), throwsA(AuthFailure.invalid));
      f.data = {'flowId': _flowId, 'url': _appleUrl};
      final flow = await client.start('apple');
      for (final response in [
        {..._grant, 'token': 'short'},
        {..._grant, 'expiresAt': '2001-01-01T00:00:00Z'},
        {'confirmation': _confirmation},
      ]) {
        f.data = response;
        await expectLater(
          client.finish(flow, code: 'ABCDEF123456'),
          throwsA(AuthFailure.invalid),
        );
      }
    },
  );
}
