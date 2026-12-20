import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _alice = 'b17be638-6afa-4375-9e00-332d50d12b92';
const _bob = '89da26c7-c790-49b7-be46-4455d48f5e3a';
const _operation = '472a419a-ee50-4568-8e56-6f0dff8502a5';
const _another = '91c4ab03-7fb2-4642-a915-438d27a3e907';
final _token = base64UrlEncode(List.filled(32, 7)).replaceAll('=', '');
final _key = Uint8List.fromList(List.generate(32, (i) => i));
final _data = Uint8List.fromList(utf8.encode('synthetic journal change'));

// Flutter's test binding stubs HTTP globally. Only enable real I/O for the
// explicitly bound loopback socket in these tests.
class _Loopback extends HttpOverrides {}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 200; i++) {
    if (done()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for the loopback relay');
}

void main() {
  late HttpServer server;
  late Uri endpoint;
  late SyncOutbox queue;
  late RelayClient client;
  late List<HttpRequest> requests;
  late WebSocket relay;
  late List<Map<String, dynamic>> sent;
  late String readyId;
  late bool online;
  late bool redirect;
  late Future<bool> Function(String, Uint8List) saveIncoming;
  late List<Uint8List> received;

  Future<void> connect({
    Uri? uri,
    BackupDecision backup = BackupDecision.verified,
    bool loopback = true,
    String? token,
  }) => HttpOverrides.runWithHttpOverrides(
    () => client.connect(
      endpoint: uri ?? endpoint,
      token: token ?? _token,
      backup: backup,
      allowInsecureLoopback: loopback,
    ),
    _Loopback(),
  );

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    endpoint = Uri.parse('ws://127.0.0.1:${server.port}/v1/sync');
    requests = [];
    sent = [];
    received = [];
    online = true;
    redirect = false;
    readyId = _alice;
    saveIncoming = (_, bytes) async {
      received.add(bytes);
      return true;
    };
    client = RelayClient(
      localDeviceId: _alice,
      peerDeviceId: _bob,
      pairKey: _key,
      timeout: const Duration(seconds: 1),
      saveIncoming: (id, bytes) => saveIncoming(id, bytes),
    );
    queue = SyncOutbox.memory();
    addTearDown(() async {
      await client.close();
      await server.close(force: true);
      queue.close();
    });
    server.listen((request) async {
      requests.add(request);
      if (redirect) {
        await request.response.redirect(Uri.parse('/unexpected'));
        return;
      }
      final ws = relay = await WebSocketTransformer.upgrade(request);
      ws.listen((event) => sent.add(jsonDecode(event as String)));
      ws.add(
        jsonEncode({
          'type': 'ready',
          'deviceId': readyId,
          'onlineDeviceIds': [if (online) _bob],
        }),
      );
    });
  });

  Future<void> enqueue() =>
      client.enqueue(queue, operationId: _operation, plaintext: _data);

  Future<void> send(
    String type, {
    String? id,
    Uint8List? key,
    String? aadId,
  }) async {
    final box = await AesGcm.with256bits().encrypt(
      type == 'change' ? _data : <int>[],
      secretKey: SecretKey(key ?? _key),
      aad: utf8.encode(
        'denoti-v1/$type/$_bob/$_alice/${aadId ?? id ?? _operation}',
      ),
    );
    relay.add(
      jsonEncode({
        'type': type,
        'from': _bob,
        'operationId': id ?? _operation,
        'ciphertext': base64Encode(box.concatenation()),
      }),
    );
  }

  test(
    'standalone sealing validates input, binds the operation and does no I/O',
    () async {
      await expectLater(client.sealChange('bad', _data), throwsArgumentError);
      for (final length in [0, 65537]) {
        await expectLater(
          client.sealChange(_operation, Uint8List(length)),
          throwsArgumentError,
        );
      }
      final bytes = await client.sealChange(_operation, _data);
      expect(requests, isEmpty);
      expect(queue.pendingFor(_bob), 0);
      final box = SecretBox.fromConcatenation(
        bytes,
        nonceLength: 12,
        macLength: 16,
      );
      Future<List<int>> open(String id) => AesGcm.with256bits().decrypt(
        box,
        secretKey: SecretKey(_key),
        aad: utf8.encode('denoti-v1/change/$_alice/$_bob/$id'),
      );
      expect(await open(_operation), _data);
      await expectLater(
        open(_another),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    },
  );

  test(
    'a different sender cannot enqueue or flush an attached outbox',
    () async {
      final db = sqlite3.openInMemory();
      addTearDown(db.close);
      final outbox = SyncOutbox.attached(
        db,
        profileId: _operation,
        localDeviceId: _another,
      );
      addTearDown(outbox.close);
      await expectLater(
        client.enqueue(outbox, operationId: _operation, plaintext: _data),
        throwsStateError,
      );
      expect(outbox.pendingFor(_bob), 0);
      // Even a valid envelope cannot be sent on behalf of another owner.
      outbox.enqueue(
        deviceId: _bob,
        operationId: _operation,
        ciphertext: await client.sealChange(_operation, _data),
      );
      await connect();
      expect(await client.flush(outbox), 0);
      expect(outbox.pendingFor(_bob), 1);
      expect(sent, isEmpty);
      final own = SyncOutbox.attached(
        db,
        profileId: _operation,
        localDeviceId: _alice,
      );
      addTearDown(own.close);
      await client.enqueue(own, operationId: _operation, plaintext: _data);
      final sentOwn = client.flush(own);
      await _until(() => sent.isNotEmpty);
      await send('ack');
      expect(await sentOwn, 1);
      expect(outbox.pendingFor(_bob), 1);
    },
  );

  test(
    'no credentials sent without backup decision and safe endpoint',
    () async {
      for (final backup in [BackupDecision.pending, BackupDecision.failed]) {
        await expectLater(connect(backup: backup), throwsStateError);
      }
      await expectLater(connect(loopback: false), throwsArgumentError);
      for (final uri in [
        endpoint.replace(userInfo: 'secret'),
        endpoint.replace(query: 'token=secret'),
        endpoint.replace(fragment: 'secret'),
        endpoint.replace(path: '/other'),
        endpoint.replace(host: 'localhost'),
        endpoint.replace(port: 65536),
        endpoint.replace(host: '10.1.2.3'),
        endpoint.replace(scheme: 'http'),
      ]) {
        await expectLater(connect(uri: uri), throwsArgumentError);
      }
      await expectLater(connect(token: 'bad token'), throwsArgumentError);
      expect(requests, isEmpty);
    },
  );

  test('a redirect cannot forward the bearer token', () async {
    redirect = true;
    await expectLater(connect(), throwsStateError);
    expect(requests, hasLength(1));
    expect(client.connected, isFalse);
  });

  test('a session for the wrong device is rejected', () async {
    readyId = _bob;
    await expectLater(connect(), throwsStateError);
    expect(client.connected, isFalse);
  });

  test(
    'presence gates delivery, only authentic receipts clear the queue',
    () async {
      await enqueue();
      online = false;
      await connect(backup: BackupDecision.declined);
      expect(requests.single.uri.toString(), '/v1/sync');
      expect(requests.single.headers.value('Authorization'), 'Bearer $_token');
      expect(client.connected, isTrue);
      expect(client.isOnline, isFalse);
      expect(await client.flush(queue), 0);
      expect(sent, isEmpty);
      relay.add(
        jsonEncode({'type': 'presence', 'deviceId': _bob, 'online': true}),
      );
      await _until(() => client.isOnline);
      final delivery = client.flush(queue);
      await _until(() => sent.isNotEmpty);
      final packet = sent.single;
      expect(
        packet.keys,
        unorderedEquals(['type', 'to', 'operationId', 'ciphertext']),
      );
      expect(packet['type'], 'change');
      expect(packet['to'], _bob);
      expect(packet['operationId'], _operation);
      final sealed = base64Decode(packet['ciphertext']);
      expect(sealed, hasLength(_data.length + 28));
      final plaintext = await AesGcm.with256bits().decrypt(
        SecretBox.fromConcatenation(sealed, nonceLength: 12, macLength: 16),
        secretKey: SecretKey(_key),
        aad: utf8.encode('denoti-v1/change/$_alice/$_bob/$_operation'),
      );
      expect(plaintext, _data);
      await send('ack', id: _another);
      expect(queue.pendingFor(_bob), 1);
      await send('ack');
      expect(await delivery, 1);
      expect(queue.pendingFor(_bob), 0);
    },
  );

  test(
    'an encrypted change is acknowledged only after durable local save',
    () async {
      final saved = Completer<bool>();
      saveIncoming = (id, bytes) {
        expect(id, _operation);
        received.add(bytes);
        return saved.future;
      };
      await connect();
      await send('change');
      await _until(() => received.isNotEmpty);
      expect(received.single, _data);
      expect(sent, isEmpty);
      saved.complete(true);
      await _until(() => sent.isNotEmpty);
      final receipt = sent.single;
      expect(receipt['type'], 'ack');
      expect(receipt['to'], _bob);
      final sealed = base64Decode(receipt['ciphertext']);
      expect(sealed, hasLength(28));
      expect(
        await AesGcm.with256bits().decrypt(
          SecretBox.fromConcatenation(sealed, nonceLength: 12, macLength: 16),
          secretKey: SecretKey(_key),
          aad: utf8.encode('denoti-v1/ack/$_alice/$_bob/$_operation'),
        ),
        isEmpty,
      );
    },
  );

  test('failed writes and metadata substitutions get no receipt', () async {
    saveIncoming = (_, bytes) async {
      received.add(bytes);
      return false;
    };
    await connect();
    await send('change');
    await _until(() => received.isNotEmpty);
    await send('change', aadId: _another);
    await _until(() => !client.connected);
    expect(received, hasLength(1));
    expect(sent, isEmpty);
  });

  test('a forged ACK cannot clear a change', () async {
    await enqueue();
    await connect();
    final delivery = client.flush(queue);
    await _until(() => sent.isNotEmpty);
    await send('ack', key: Uint8List(32));
    expect(await delivery, 0);
    expect(queue.pendingFor(_bob), 1);
  });

  test(
    'unavailable, timeout and reconnect preserve exact ciphertext',
    () async {
      await enqueue();
      await connect();
      final first = client.flush(queue);
      await _until(() => sent.isNotEmpty);
      relay.add(
        jsonEncode({
          'type': 'unavailable',
          'deviceId': _bob,
          'operationId': _operation,
        }),
      );
      expect(await first, 0);
      expect(await client.flush(queue), 0);
      await client.close();
      await connect();
      final retried = client.flush(queue);
      await _until(() => sent.length == 3);
      expect(sent.first, sent.last);
      await send('ack');
      expect(await retried, 1);
    },
  );

  test('invalid or unsealed outbox entries never leave this client', () async {
    await expectLater(
      client.enqueue(queue, operationId: 'bad', plaintext: _data),
      throwsArgumentError,
    );
    for (final size in [0, 65537]) {
      await expectLater(
        client.enqueue(
          queue,
          operationId: _operation,
          plaintext: Uint8List(size),
        ),
        throwsArgumentError,
      );
    }
    queue.enqueue(
      deviceId: _bob,
      operationId: _operation,
      ciphertext: Uint8List(50),
    );
    await connect();
    expect(await client.flush(queue), 0);
    expect(sent, isEmpty);
    expect(queue.pendingFor(_bob), 1);
  });

  test(
    'loss of presence during a save keeps the sender queue intact',
    () async {
      await enqueue();
      await connect();
      final delivery = client.flush(queue);
      await _until(() => sent.isNotEmpty);
      relay.add(
        jsonEncode({'type': 'presence', 'deviceId': _bob, 'online': false}),
      );
      expect(await delivery, 0);
      expect(client.isOnline, isFalse);
      expect(queue.pendingFor(_bob), 1);
    },
  );

  test(
    'a late local write cannot issue receipts via a replacement session',
    () async {
      final saved = Completer<bool>();
      saveIncoming = (_, bytes) {
        received.add(bytes);
        return saved.future;
      };
      await connect();
      await send('change');
      await _until(() => received.isNotEmpty);
      await client.close();
      await connect();
      saved.complete(true);
      relay.add(
        jsonEncode({'type': 'presence', 'deviceId': _bob, 'online': false}),
      );
      await _until(() => !client.isOnline);
      expect(client.connected, isTrue);
      expect(sent, isEmpty);
    },
  );

  test('one 64 KiB change fits in the agreed relay envelope', () async {
    await client.enqueue(
      queue,
      operationId: _operation,
      plaintext: Uint8List(65536),
    );
    await connect();
    final delivery = client.flush(queue);
    await _until(() => sent.isNotEmpty);
    expect(sent.single['ciphertext'], hasLength(87420));
    await send('ack');
    expect(await delivery, 1);
  });
}
