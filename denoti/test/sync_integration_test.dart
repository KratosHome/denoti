import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _Loopback extends HttpOverrides {}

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
}
