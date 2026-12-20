import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _Loopback extends HttpOverrides {}

// Give each test device its own OS vault substitute. Keep the real key
// derivation, session rotation, HTTP requests and WebSocket relay.
class _MemoryVault extends DeviceVault {
  String? _record;

  @override
  Future<String?> read() async => _record;

  @override
  Future<void> write(String value) async => _record = value;

  @override
  Future<void> clear() async => _record = null;
}

// Emulate a browser returning from the test provider. Never open flow.url.
Future<String> _callback(Uri base, AuthFlow flow) async {
  final query = flow.url!.queryParameters;
  final fields = {'state': query['state']!, 'code': query['nonce']!};
  final callback = base.resolve('/v1/auth/callback/${flow.provider}');
  final browser = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    final post = flow.provider == 'apple';
    final request = post
        ? await browser.postUrl(callback)
        : await browser.getUrl(callback.replace(queryParameters: fields));
    request.followRedirects = false;
    request.headers.set('Sec-Fetch-Site', 'cross-site');
    if (post) {
      request.headers.set('Origin', flow.url!.origin);
      request.headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      );
      request.write(Uri(queryParameters: fields).query);
    }
    final response = await request.close();
    expect(response.statusCode, HttpStatus.ok);
    expect(response.headers.contentType?.mimeType, 'text/html');
    final html = await response.transform(utf8.decoder).join();
    return RegExp(r'<strong>([0-9A-F]{12})</strong>')
        .allMatches(html)
        .single
        .group(1)!;
  } finally {
    browser.close(force: true);
  }
}

Future<void> until(bool Function() ready) async {
  for (var i = 0; i < 300; ++i) {
    if (ready()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for local relay');
}

void main() {
  final credentials = Platform.environment['DENOTI_TEST_PAIR'];
  test(
    'AuthClient → Fastify → PostgreSQL, sign in, confirm link and sign out',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final auth = AuthClient(
          origin: base,
          platform: 'ios',
          allowInsecureLoopback: true,
        );
        expect(await auth.providers(), {'apple', 'google'});
        final login = await auth.start('google');
        final code = await _callback(base, login);
        final grant = await auth.finish(login, code: code);
        await expectLater(
          auth.finish(login, code: code),
          throwsA(AuthFailure.invalid),
        );
        final token = grant.token!;
        final session = auth.session(token);
        final profile = await session.profile();
        expect(profile.profileId, grant.profileId);
        expect(profile.profileId, isNot(config['profileId']));
        expect(profile.sessionId, grant.sessionId);
        expect(profile.deviceId, grant.deviceId);
        expect(profile.providers, ['google']);

        final link = await auth.start('apple', token: token);
        final proof = await auth.finish(
          link,
          code: await _callback(base, link),
          token: token,
        );
        expect(proof.token, isNull);
        expect((await session.profile()).providers, ['google']);
        final confirmation = proof.confirmation!;
        await auth.confirmLink(confirmation, token: token);
        expect(
          (await session.profile()).providers,
          unorderedEquals(['google', 'apple']),
        );
        await expectLater(
          auth.confirmLink(confirmation, token: token),
          throwsA(AuthFailure.invalid),
        );
        await auth.signOut(token);
        await expectLater(session.profile(), throwsA(SyncFailure.unauthorized));

        final apple = await auth.start('apple');
        final linked = await auth.finish(
          apple,
          code: await _callback(base, apple),
        );
        expect(linked.profileId, grant.profileId);
        expect(linked.sessionId, isNot(grant.sessionId));
        final second = auth.session(linked.token!);
        expect(
          (await second.profile()).providers,
          unorderedEquals(['google', 'apple']),
        );
        await auth.signOut(linked.token!);
        await expectLater(second.profile(), throwsA(SyncFailure.unauthorized));
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Flutter → Fastify → Flutter, local durability, replay and logout',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final devices = config['devices'] as List;
        final random = Random.secure();
        final key = Uint8List.fromList(
          List.generate(32, (_) => random.nextInt(256)),
        );
        final directory = Directory.systemTemp.createTempSync('denoti-client-');
        addTearDown(() => directory.deleteSync(recursive: true));
        final phoneDir = Directory('${directory.path}/phone')..createSync();
        final desktopDir = Directory('${directory.path}/desktop')..createSync();
        final databases = [
          for (final dir in [phoneDir, desktopDir])
            sqlite3.open('${dir.path}/receiver.sqlite'),
        ];
        for (final db in databases) {
          addTearDown(db.close);
          db.execute(
            'CREATE TABLE received(id TEXT PRIMARY KEY, body BLOB NOT NULL)',
          );
        }
        final delayed = Completer<void>();
        var attempts = 0;
        SyncApi api(int i) => SyncApi(
          origin: base,
          token: devices[i]['token'] as String,
          allowInsecureLoopback: true,
        );
        RelayClient relay(int i) => RelayClient(
          localDeviceId: devices[i]['deviceId'] as String,
          peerDeviceId: devices[1 - i]['deviceId'] as String,
          pairKey: key,
          saveIncoming: (id, data) async {
            databases[i].execute(
              'INSERT INTO received VALUES (?, ?) ON CONFLICT(id) DO NOTHING',
              [id, data],
            );
            if (++attempts == 1) await delayed.future;
            return true;
          },
        );
        final phone = relay(0);
        final desktop = relay(1);
        addTearDown(phone.close);
        addTearDown(desktop.close);
        final profile = await api(0).profile();
        expect(profile.profileId, config['profileId']);
        expect(profile.providers, isEmpty);
        expect(
          (await api(1).devices()).map((d) => d.id),
          unorderedEquals([phone.localDeviceId, desktop.localDeviceId]),
        );
        await expectLater(
          api(0).connect(phone, backup: BackupDecision.pending),
          throwsStateError,
        );
        await expectLater(
          api(0).connect(desktop, backup: BackupDecision.verified),
          throwsA(SyncFailure.unauthorized),
        );
        await api(0).connect(phone, backup: BackupDecision.verified);
        final message = utf8.encode('Тестова зміна · без реальних записів');
        const id = '11111111-bbbb-4222-8888-000000000001';
        var outbox = SyncOutbox.open(phoneDir);
        addTearDown(() => outbox.close());
        await phone.enqueue(outbox, operationId: id, plaintext: message);
        expect(await phone.flush(outbox), 0);
        outbox.close();
        outbox = SyncOutbox.open(phoneDir);
        expect(outbox.pendingFor(phone.deviceId), 1);
        await api(1).connect(desktop, backup: BackupDecision.declined);
        await until(() => phone.isOnline && desktop.isOnline);
        final first = phone.flush(outbox);
        await until(() => attempts == 1);
        expect(outbox.pendingFor(phone.deviceId), 1);
        // Simulate a saved change whose acknowledgment never reached the sender.
        final disconnect = desktop.close();
        delayed.complete();
        await disconnect;
        expect(await first, 0);
        expect(outbox.pendingFor(phone.deviceId), 1);
        await api(1).connect(desktop, backup: BackupDecision.verified);
        await until(() => phone.isOnline && desktop.isOnline);
        expect(await phone.flush(outbox), 1);
        expect(attempts, 2);
        expect(outbox.pendingFor(phone.deviceId), 0);
        final check = sqlite3.open(
          '${desktopDir.path}/receiver.sqlite',
          mode: OpenMode.readOnly,
        );
        try {
          expect(
            check.select('SELECT body FROM received').single['body'],
            message,
          );
        } finally {
          check.close();
        }

        final reverse = SyncOutbox.open(desktopDir);
        addTearDown(reverse.close);
        await desktop.enqueue(
          reverse,
          operationId: '11111111-bbbb-4222-8888-000000000002',
          plaintext: Uint8List(65536),
        );
        expect(await desktop.flush(reverse), 1);
        expect(
          databases[0]
              .select('SELECT length(body) AS size FROM received')
              .single['size'],
          65536,
        );
        await api(1).signOut();
        await until(() => !phone.isOnline && !desktop.connected);
        await expectLater(api(1).profile(), throwsA(SyncFailure.unauthorized));
        expect((await api(0).profile()).profileId, profile.profileId);
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Pair by code, restore trust, exchange a change, revoke and delete',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final api = TrustClient(origin: base, allowInsecureLoopback: true);
        AuthClient client(String platform) => AuthClient(
          origin: base,
          platform: platform,
          allowInsecureLoopback: true,
        );
        Future<AuthResult> login(AuthClient auth) async {
          final flow = await auth.start('google');
          return auth.finish(flow, code: await _callback(base, flow));
        }

        TrustedSession session(DeviceVault vault) =>
            TrustedSession(api: api, origin: base, vault: vault);
        final ios = client('ios');
        final mac = client('macos');
        final phoneGrant = await login(ios);
        final desktopGrant = await login(mac);
        expect(desktopGrant.profileId, phoneGrant.profileId);
        expect(phoneGrant.profileId, isNot(config['profileId']));
        expect(desktopGrant.deviceId, isNot(phoneGrant.deviceId));
        final phoneVault = _MemoryVault();
        final desktopVault = _MemoryVault();
        final phone = session(phoneVault)..begin(phoneGrant);
        final desktop = session(desktopVault)..begin(desktopGrant);

        for (final decision in [
          BackupDecision.pending,
          BackupDecision.failed,
        ]) {
          await expectLater(phone.enroll(decision), throwsStateError);
        }
        expect(await phoneVault.read(), isNull);
        expect(await api.devices(phoneGrant.token!), isEmpty);
        await phone.enroll(BackupDecision.verified);
        await desktop.enroll(BackupDecision.declined);
        await phone.refreshDevices();
        expect(phone.trusted, isTrue);
        expect(desktop.trusted, isFalse);
        expect(desktop.canLink, isFalse);
        await expectLater(
          api.issueRefresh(desktopGrant.token!),
          throwsA(AuthFailure.conflict),
        );
        await expectLater(
          desktop.connect(
            mac,
            phone.deviceId,
            saveIncoming: (_, _) async => true,
          ),
          throwsA(AuthFailure.conflict),
        );
        // Check the server gate independently of the local trust checks.
        final untrusted = HttpClient()..findProxy = (_) => 'DIRECT';
        addTearDown(() => untrusted.close(force: true));
        await expectLater(
          WebSocket.connect(
            base.replace(scheme: 'ws', path: '/v1/sync').toString(),
            customClient: untrusted,
            headers: {
              HttpHeaders.authorizationHeader: 'Bearer ${desktopGrant.token}',
            },
          ),
          throwsA(
            isA<WebSocketException>().having(
              (error) => error.httpStatusCode,
              'status',
              HttpStatus.forbidden,
            ),
          ),
        );

        final pending = phone.peers.single;
        final owner = desktop.peers.single;
        final firstCode = await phone.comparison(pending);
        final secondCode = await desktop.comparison(owner);
        expect(firstCode, matches(RegExp(r'^\d{12}$')));
        expect(firstCode, secondCode);
        final mismatch = firstCode.replaceRange(
          0,
          1,
          firstCode.startsWith('0') ? '1' : '0',
        );
        await expectLater(
          phone.confirm(pending, mismatch),
          throwsA(AuthFailure.conflict),
        );
        expect(phone.verified(pending), isFalse);
        await desktop.confirm(owner, secondCode);
        expect(desktop.trusted, isFalse);
        await phone.confirm(pending, firstCode);
        await desktop.refreshDevices();
        expect(phone.verified(phone.peers.single), isTrue);
        expect(desktop.trusted, isTrue);

        final restored = session(desktopVault);
        final rotated = (await restored.restore())!;
        expect(rotated.deviceId, desktopGrant.deviceId);
        expect(rotated.sessionId, isNot(desktopGrant.sessionId));
        await expectLater(
          mac.session(desktopGrant.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
        await restored.refreshDevices();
        expect(restored.trusted, isTrue);
        expect(restored.verified(restored.peers.single), isTrue);
        expect(await restored.comparison(restored.peers.single), firstCode);

        final sender = await phone.connect(
          ios,
          restored.deviceId,
          saveIncoming: (_, _) async => false,
        );
        addTearDown(sender.close);
        final received = <String, Uint8List>{};
        final receiver = await restored.connect(
          mac,
          phone.deviceId,
          saveIncoming: (id, data) async {
            received[id] = data;
            return true;
          },
        );
        addTearDown(receiver.close);
        await until(() => sender.isOnline && receiver.isOnline);
        final outbox = SyncOutbox.memory();
        addTearDown(outbox.close);
        const operation = '55555555-bbbb-4222-8888-000000000003';
        final message = utf8.encode('Тестове повідомлення між пристроями');
        await sender.enqueue(
          outbox,
          operationId: operation,
          plaintext: message,
        );
        expect(await sender.flush(outbox), 1);
        expect(received[operation], message);

        await phone.revoke(phone.peers.single);
        await until(() => !receiver.connected && !sender.isOnline);
        expect(phone.peers, isEmpty);
        await expectLater(
          mac.session(rotated.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
        await expectLater(
          session(desktopVault).restore(),
          throwsA(AuthFailure.unauthorized),
        );
        await phone.deleteProfile();
        await until(() => !sender.connected);
        expect(await phoneVault.read(), isNull);
        await expectLater(
          ios.session(phoneGrant.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
}
