import 'dart:convert';
import 'dart:io';

import 'package:denoti/sync/sync_api.dart';
import 'package:flutter_test/flutter_test.dart';

class _LocalHttp extends HttpOverrides {}

void main() {
  final token = 'a' * 43;
  test('HTTP is opt-in for numeric loopback only, credentials are never URL parameters', () {
    for (final text in [
      'http://127.0.0.1:8787',
      'http://example.org',
      'https://example.org/api',
      'https://example.org?token=x',
      'https://user@example.org',
      'https://example.org#secret',
      'https://example.org:65536',
    ]) {
      expect(
        () => SyncApi(origin: Uri.parse(text), token: token),
        throwsArgumentError,
      );
    }
    expect(
      () => SyncApi(
        origin: Uri.parse('http://example.org'),
        token: token,
        allowInsecureLoopback: true,
      ),
      throwsArgumentError,
    );
    expect(
      () => SyncApi(origin: Uri.parse('https://example.org'), token: 'invalid'),
      throwsArgumentError,
    );
  });

  test('Redirects, unexpected providers, invalid identifiers and oversized responses fail closed', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    final origin = Uri.parse('http://127.0.0.1:${server.port}');
    final client = SyncApi(
      origin: origin,
      token: token,
      allowInsecureLoopback: true,
    );
    server.listen((req) async {
      ++requests;
      expect(req.headers.value('Authorization'), 'Bearer $token');
      expect(req.uri.hasQuery, isFalse);
      final res = req.response;
      switch (requests) {
        case 1:
          res.statusCode = HttpStatus.found;
          res.headers.set('Location', origin.resolve('/wrong').toString());
        case 2:
          res.write(
            jsonEncode({
              'providers': ['unrecognized'],
            }),
          );
        case 3:
          res.write('{"devices":[{"id":"x","platform":"ios"}]}');
        default:
          res.write('x' * 65537);
      }
      await res.close();
    });
    await HttpOverrides.runWithHttpOverrides(() async {
      await expectLater(client.profile(), throwsA(SyncFailure.unavailable));
      expect(requests, 1);
      await expectLater(client.profile(), throwsA(SyncFailure.invalidResponse));
      await expectLater(client.devices(), throwsA(SyncFailure.invalidResponse));
      await expectLater(client.profile(), throwsA(SyncFailure.invalidResponse));
      expect(requests, 4);
    }, _LocalHttp());
  });
}
