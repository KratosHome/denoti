import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

class _Local extends HttpOverrides {
  int clients = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    clients++;
    return super.createHttpClient(context);
  }
}

void main() {
  final origin = Uri.parse('https://sync.denoti.invalid');

  test(
    'Opt-in is specific to this installation and exact server, outside SQLite',
    () {
      final root = Directory.systemTemp.createTempSync('denoti-analytics-');
      addTearDown(() => root.deleteSync(recursive: true));
      final first = JournalStore.open(root);
      expect(first.analyticsEnabled(origin), isFalse);
      first.setAnalyticsEnabled(origin, true);
      first.close();
      final store = JournalStore.open(root);
      expect(store.analyticsEnabled(origin), isTrue);
      expect(store.analyticsEnabled(origin.replace(port: 444)), isFalse);
      expect(
        store.analyticsEnabled(origin.replace(host: 'example.invalid')),
        isFalse,
      );
      final second = Directory('${root.path}/copy')..createSync();
      File('${root.path}/denoti.sqlite')
          .copySync('${second.path}/denoti.sqlite');
      final copy = JournalStore.open(second);
      expect(copy.analyticsRecipient.value, isNull);
      copy.close();
      store.setAnalyticsEnabled(origin, false);
      store.close();
      final reopened = JournalStore.open(root);
      addTearDown(reopened.close);
      expect(reopened.analyticsEnabled(origin), isFalse);
      expect(reopened.hasSyncEnabled, isFalse);
    },
  );

  test('Malformed consent cannot authorize a report or block local access', () {
    final root = Directory.systemTemp.createTempSync('denoti-analytics-');
    addTearDown(() => root.deleteSync(recursive: true));
    final file = File('${root.path}/analytics-consent-v1');
    for (final invalid in [
      origin.origin, // interrupted write, no trailing newline
      '${origin.origin}/another-path\n',
      'https://user@sync.denoti.invalid\n',
      'http://sync.denoti.invalid\n',
      '${origin.origin}?identity=secret\n',
      'a' * 513,
    ]) {
      file.writeAsStringSync(invalid);
      final store = JournalStore.open(root);
      expect(store.analyticsRecipient.value, isNull);
      expect(store.started, isFalse);
      store.close();
    }
  });

  test(
    'No network client before opt-in, for another origin, or after opt-out',
    () async {
      final local = _Local();
      final store = JournalStore.memory();
      addTearDown(store.close);
      final metrics = SyncAnalytics(
        AuthClient(origin: origin),
        store.analyticsRecipient,
      );
      await HttpOverrides.runWithHttpOverrides(() async {
        for (final result in SyncResult.values) {
          await metrics.report(result);
        }
        store.setAnalyticsEnabled(origin.replace(port: 444), true);
        await metrics.report(SyncResult.unauthorized);
        store.setAnalyticsEnabled(origin, true);
        store.setAnalyticsEnabled(origin, false);
        await metrics.report(SyncResult.success);
      }, local);
      expect(local.clients, 0);
    },
  );

  test('Strict three-field body, no credentials, user agent, redirects, or retries', () async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}');
    final local = _Local();
    final requests = <Object?>[];
    server.listen((request) async {
      expect(request.uri.toString(), '/v1/analytics/sync');
      expect(request.method, 'POST');
      expect(request.headers.contentType?.mimeType, 'application/json');
      for (final key in [
        'authorization',
        'cookie',
        'user-agent',
        'referer',
        'x-device-id',
      ]) {
        expect(request.headers[key], isNull);
      }
      requests.add(jsonDecode(await utf8.decoder.bind(request).join()));
      if (requests.length == 1) {
        request.response.statusCode = 307;
        request.response.headers.set('location', '/do-not-follow');
      } else {
        request.response.statusCode = 503;
        request.response.write('Private response must never be logged');
      }
      await request.response.close();
    });
    final auth = AuthClient(
      origin: base,
      platform: 'ios',
      allowInsecureLoopback: true,
    );
    final reports = SyncAnalytics(auth, store.analyticsRecipient);
    final output = <String>[];
    await runZoned(
      () => HttpOverrides.runWithHttpOverrides(() async {
        store.setAnalyticsEnabled(base, true);
        for (final result in SyncResult.values) {
          await reports.report(result);
          await reports.report(result);
        }
      }, local),
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => output.add(line),
      ),
    );
    expect(local.clients, 3);
    expect(output, isEmpty);
    expect(requests, [
      for (final result in ['success', 'unavailable', 'unauthorized'])
        {'version': buildVersion, 'platform': 'ios', 'result': result},
    ]);
  });

  test('Revoking consent cancels an outstanding report without waiting for a response', () async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final base = Uri.parse('http://127.0.0.1:${server.port}');
    final seen = Completer<void>();
    server.listen((request) async {
      await request.drain<void>();
      seen.complete();
    });
    final auth = AuthClient(origin: base, allowInsecureLoopback: true);
    final metrics = SyncAnalytics(auth, store.analyticsRecipient);
    store.setAnalyticsEnabled(base, true);
    await HttpOverrides.runWithHttpOverrides(() async {
      final sent = metrics.report(SyncResult.success);
      await seen.future.timeout(const Duration(seconds: 2));
      store.setAnalyticsEnabled(base, false);
      await sent.timeout(const Duration(seconds: 1));
      await metrics.report(SyncResult.unauthorized);
    }, _Local());
  });
}
