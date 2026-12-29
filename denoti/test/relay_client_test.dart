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
  late bool supportsRoster;
  late bool redirect;
  late Future<bool> Function(String, Uint8List) saveIncoming;
  late List<Uint8List> received;

  Future<void> connect({
    Uri? uri,
    bool Function()? active,
    bool queuedDelivery = false,
    bool loopback = true,
    String? token,
    void Function()? onPresence,
  }) => HttpOverrides.runWithHttpOverrides(
    () => client.connect(
      endpoint:
          uri ??
          (queuedDelivery ? endpoint.replace(path: '/v2/sync') : endpoint),
      token: token ?? _token,
      active: active,
      queuedDelivery: queuedDelivery,
      allowInsecureLoopback: loopback,
      onPresence: onPresence,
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
    supportsRoster = false;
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
          if (supportsRoster) 'rosterRevision': 0,
        }),
      );
    });
  });

  Future<void> enqueue() =>
      client.enqueue(queue, operationId: _operation, plaintext: _data);

  void queued([String id = _operation]) {
    final expires = DateTime.fromMillisecondsSinceEpoch(
      DateTime.now().millisecondsSinceEpoch,
      isUtc: true,
    ).add(const Duration(days: 30));
    relay.add(
      jsonEncode({
        'type': 'queued',
        'deviceId': _bob,
        'operationId': id,
        'expiresAt': expires.toIso8601String(),
      }),
    );
  }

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

  Future<RelayConnection> watchRoster(void Function() onRoster) async {
    final connection = RelayConnection(
      localDeviceId: _alice,
      routes: const [],
      timeout: const Duration(seconds: 1),
    );
    addTearDown(connection.dispose);
    await HttpOverrides.runWithHttpOverrides(
      () => connection.connect(
        endpoint: endpoint.replace(path: '/v2/sync'),
        token: _token,
        queuedDelivery: true,
        allowInsecureLoopback: true,
        onRoster: onRoster,
      ),
      _Loopback(),
    );
    return connection;
  }

  test(
    'an empty v2 roster deduplicates hints and defers unknown data',
    () async {
      supportsRoster = true;
      var changes = 0;
      final connection = await watchRoster(() => changes++);
      expect(requests.single.headers.value('X-Denoti-Roster-Events'), 'v1');
      expect(connection.rosterEvents, isTrue);
      for (final revision in [1, 1, 3, 2]) {
        relay.add(jsonEncode({'type': 'roster', 'revision': revision}));
      }
      await send('change');
      await _until(() => sent.isNotEmpty);
      expect(changes, 2);
      expect(sent.single, {
        'type': 'defer',
        'to': _bob,
        'operationId': _operation,
      });
      expect(received, isEmpty);
      relay.add(
        jsonEncode({'type': 'roster', 'revision': 4, 'deviceId': _bob}),
      );
      await _until(() => !connection.connected);
      expect(changes, 2);
    },
  );

  test(
    'legacy v2 ready permits delivery but never enables roster hints',
    () async {
      var changes = 0;
      final connection = await watchRoster(() => changes++);
      expect(connection.connected, isTrue);
      expect(connection.rosterEvents, isFalse);
      relay.add(jsonEncode({'type': 'roster', 'revision': 1}));
      await _until(() => !connection.connected);
      expect(changes, 0);
    },
  );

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
    'No credentials sent on cancellation or to an unsafe endpoint',
    () async {
      await expectLater(connect(active: () => false), throwsStateError);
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

  group('queued delivery', () {
    setUp(() {
      online = false;
    });

    const settlement = {
      'type': 'settled',
      'to': _bob,
      'operationId': _operation,
      'confirm': true,
    };

    void cleared({String peer = _bob, String id = _operation}) {
      relay.add(
        jsonEncode({'type': 'cleared', 'deviceId': peer, 'operationId': id}),
      );
    }

    void superseded(String id, {String peer = _bob}) {
      relay.add(
        jsonEncode({'type': 'superseded', 'deviceId': peer, 'operationId': id}),
      );
    }

    void seedReplacements(Iterable<String> ids) {
      const profile = '9a73d832-1c6d-46f7-97fe-450f74f6694f';
      final db = sqlite3.openInMemory();
      queue.close();
      queue = SyncOutbox.attached(
        db,
        profileId: profile,
        localDeviceId: _alice,
      );
      addTearDown(() async {
        await client.close();
        queue.close();
        db.close();
      });
      for (final id in ids) {
        db.execute(
          '''
          INSERT INTO sync_replacements
            (profile_id, local_device_id, device_id, operation_id)
          VALUES (?, ?, ?, ?)
        ''',
          [profile, _alice, _bob, id],
        );
      }
    }

    // A presence frame is processed after all earlier frames on this socket.
    Future<void> changePresence() async {
      final next = !client.isOnline;
      relay.add(
        jsonEncode({'type': 'presence', 'deviceId': _bob, 'online': next}),
      );
      await _until(() => client.isOnline == next);
    }

    Future<void> queueOfflineChange() async {
      await enqueue();
      await connect(queuedDelivery: true);
      final delivery = client.flush(queue);
      await _until(() => sent.isNotEmpty);
      expect(sent.single['type'], 'change');
      expect(sent.single['to'], _bob);
      expect(sent.single['operationId'], _operation);
      queued();
      expect(await delivery, 0);
      expect(queue.pendingCount, 1);
      expect(queue.queuedCount, 1);
      expect(queue.settlementCount, 0);
    }

    test(
      'the endpoint must match the explicit opt-in before sending credentials',
      () async {
        await expectLater(
          connect(uri: endpoint.replace(path: '/v2/sync')),
          throwsArgumentError,
        );
        await expectLater(
          connect(uri: endpoint, queuedDelivery: true),
          throwsArgumentError,
        );
        expect(requests, isEmpty);
      },
    );

    test('v1 never sends or accepts replacement frames', () async {
      seedReplacements([_another]);
      online = true;
      await connect();
      expect(await client.flush(queue), 0);
      superseded(_another);
      await _until(() => !client.connected);
      expect(queue.nextReplacement(_bob), _another);
      expect(sent, isEmpty);
    });

    test('mixed cleanup replies cannot unblock fresh changes', () async {
      const fresh = 'cc97d0eb-6692-4eb3-a3c9-2b50081b8f6c';
      seedReplacements([_another]);
      await enqueue();
      expect(
        QueuedDelivery(queue, _bob, null).confirm(_operation, inFlight: true),
        isTrue,
      );
      await client.enqueue(queue, operationId: fresh, plaintext: _data);
      await connect(queuedDelivery: true);
      superseded(_another);
      await changePresence();
      expect(queue.nextReplacement(_bob), _another);

      final delivery = client.flush(queue);
      await _until(() => sent.isNotEmpty);
      expect(sent.single, {
        'type': 'supersede',
        'to': _bob,
        'operationId': _another,
      });
      cleared(id: _another);
      superseded(_operation);
      superseded(_another, peer: fresh);
      await changePresence();
      expect(queue.nextReplacement(_bob), _another);
      expect(sent, hasLength(1));

      superseded(_another);
      await _until(() => sent.length == 2);
      expect(sent.last, settlement);
      expect(queue.nextReplacement(_bob), isNull);
      superseded(_operation);
      await changePresence();
      expect(queue.settlementCount, 1);
      expect(sent, hasLength(2));

      cleared();
      await _until(() => sent.length == 3);
      expect(sent.last['type'], 'change');
      expect(sent.last['operationId'], fresh);
      queued(fresh);
      expect(await delivery, 0);
      expect(queue.settlementCount, 0);
      expect(queue.queuedCount, 1);
    });

    test(
      'unavailable and a lost reply retry the same replacement before upload',
      () async {
        seedReplacements([_another]);
        await enqueue();
        await connect(queuedDelivery: true);
        final first = client.flush(queue);
        await _until(() => sent.isNotEmpty);
        expect(sent.single['type'], 'supersede');
        relay.add(
          jsonEncode({
            'type': 'unavailable',
            'deviceId': _bob,
            'operationId': _another,
          }),
        );
        expect(await first, 0);
        expect(client.stalled, isTrue);
        expect(queue.nextReplacement(_bob), _another);
        expect(queue.pendingCount, 1);

        final retry = client.flush(queue);
        await _until(() => sent.length == 2);
        expect(sent.last, sent.first);
        await client.close();
        expect(await retry, 0);
        expect(queue.nextReplacement(_bob), _another);

        await connect(queuedDelivery: true);
        final replay = client.flush(queue);
        await _until(() => sent.length == 3);
        expect(sent.last, sent.first);
        superseded(_another);
        await _until(() => sent.length == 4);
        expect(sent.last['type'], 'change');
        queued();
        expect(await replay, 0);
        expect(queue.nextReplacement(_bob), isNull);
        expect(queue.queuedCount, 1);
      },
    );

    test(
      'replacement batches yield after eight without a premature upload',
      () async {
        final ids = List.generate(
          9,
          (i) => '91c4ab03-7fb2-4642-a915-438d27a3e90$i',
        );
        seedReplacements(ids);
        await enqueue();
        var scheduled = 0;
        await connect(queuedDelivery: true, onPresence: () => scheduled++);
        final first = client.flush(queue);
        for (var i = 0; i < 8; i++) {
          await _until(() => sent.length == i + 1);
          expect(sent.last['type'], 'supersede');
          superseded(sent.last['operationId']);
        }
        expect(await first, 0);
        expect(scheduled, 1);
        expect(sent, hasLength(8));
        expect(queue.nextReplacement(_bob), isNotNull);
        final remaining = client.flush(queue);
        await _until(() => sent.length == 9);
        expect(sent.last['type'], 'supersede');
        expect(sent.map((frame) => frame['operationId']), unorderedEquals(ids));
        superseded(sent.last['operationId']);
        await _until(() => sent.length == 10);
        expect(sent.last['type'], 'change');
        queued();
        expect(await remaining, 0);
        expect(queue.nextReplacement(_bob), isNull);
      },
    );

    test('an unverified sender cannot occupy a verified inbox slot', () async {
      await connect(queuedDelivery: true);
      const unknown = '7bead1df-6e94-452f-a32a-391d52ddac47';
      relay.add(
        jsonEncode({
          'type': 'change',
          'from': unknown,
          'operationId': _another,
          'ciphertext': base64Encode(Uint8List(80)),
        }),
      );
      await _until(() => sent.isNotEmpty);
      expect(received, isEmpty);
      expect(sent.single, {
        'type': 'defer',
        'to': unknown,
        'operationId': _another,
      });
      await send('change');
      await _until(() => sent.length == 2);
      expect(received.single, _data);
      expect(sent.last['type'], 'ack');
      expect(sent.last['to'], _bob);
    });

    test(
      'an offline sender gets a receipt only after the local write commits',
      () async {
        final saved = Completer<bool>();
        saveIncoming = (id, bytes) {
          expect(id, _operation);
          received.add(bytes);
          return saved.future;
        };
        await connect(queuedDelivery: true);
        expect(requests.single.uri.path, '/v2/sync');
        expect(client.isOnline, isFalse);
        expect(client.canDeliver, isTrue);
        await send('change');
        await _until(() => received.isNotEmpty);
        expect(received.single, _data);
        expect(sent, isEmpty);
        saved.complete(true);
        await _until(() => sent.isNotEmpty);
        expect(sent.single['type'], 'ack');
        expect(sent.single['to'], _bob);
        expect(sent.single['operationId'], _operation);
      },
    );

    test(
      'queued keeps the local packet until a late authenticated receipt',
      () async {
        await queueOfflineChange();
        expect(await client.flush(queue), 0);
        expect(sent, hasLength(1));

        cleared();
        await changePresence();
        expect(queue.pendingCount, 1);
        expect(queue.queuedCount, 1);

        await send('ack');
        await _until(() => sent.length == 2);
        expect(sent.last, settlement);
        expect(queue.pendingCount, 0);
        expect(queue.queuedCount, 0);
        expect(queue.settlementCount, 1);

        cleared(peer: _another);
        cleared(id: _another);
        await changePresence();
        expect(queue.settlementCount, 1);
        cleared();
        await _until(() => queue.settlementCount == 0);
      },
    );

    test(
      'a lost cleanup confirmation retries only settled after a disk restart',
      () async {
        final directory = Directory.systemTemp.createTempSync('denoti-relay-');
        queue.close();
        queue = SyncOutbox.open(directory);
        addTearDown(() async {
          await client.close();
          queue.close();
          directory.deleteSync(recursive: true);
        });
        await queueOfflineChange();
        await send('ack');
        await _until(() => sent.length == 2);
        expect(sent.last, settlement);
        await client.close();
        queue.close();

        queue = SyncOutbox.open(directory);
        expect(queue.pendingCount, 0);
        expect(queue.queuedCount, 0);
        expect(queue.settlementCount, 1);
        await connect(queuedDelivery: true);
        cleared();
        await changePresence();
        expect(queue.settlementCount, 1);
        expect(sent, hasLength(2));

        var finished = false;
        final retry = client.flush(queue).whenComplete(() {
          finished = true;
        });
        await _until(() => sent.length == 3);
        expect(sent.last, settlement);
        cleared(id: _another);
        await changePresence();
        expect(finished, isFalse);
        expect(queue.settlementCount, 1);
        cleared();
        expect(await retry, 0);
        expect(queue.settlementCount, 0);
        expect(await client.flush(queue), 0);
        await client.close();
        expect(sent, hasLength(3));
        queue.close();
        queue = SyncOutbox.open(directory);
        expect(queue.pendingCount, 0);
        expect(queue.settlementCount, 0);
      },
    );

    test(
      'an invalid cleanup confirmation preserves the settlement marker',
      () async {
        await queueOfflineChange();
        await send('ack');
        await _until(() => sent.length == 2);
        relay.add(
          jsonEncode({
            'type': 'cleared',
            'deviceId': _bob,
            'operationId': _operation,
            'extra': true,
          }),
        );
        await _until(() => !client.connected);
        expect(queue.pendingCount, 0);
        expect(queue.settlementCount, 1);
      },
    );

    test(
      'a forged late receipt cannot delete or settle an offline packet',
      () async {
        await queueOfflineChange();
        await send('ack', key: Uint8List(32));
        await _until(() => !client.connected);
        expect(queue.pendingCount, 1);
        expect(queue.queuedCount, 1);
        expect(queue.settlementCount, 0);
        expect(sent, hasLength(1));
      },
    );

    test(
      'reconnect replays the original envelope to recover an offline receipt',
      () async {
        await queueOfflineChange();
        await client.close();
        await connect(queuedDelivery: true);
        final replay = client.flush(queue);
        await _until(() => sent.length == 2);
        expect(sent.last, sent.first);
        await send('ack');
        await _until(() => sent.length == 3);
        expect(sent.last, settlement);
        cleared();
        expect(await replay, 1);
        expect(queue.pendingCount, 0);
        await _until(() => queue.settlementCount == 0);
      },
    );

    test(
      'a late receipt for a queued head cannot complete a newer change',
      () async {
        await enqueue();
        await client.enqueue(queue, operationId: _another, plaintext: _data);
        await connect(queuedDelivery: true);
        final delivery = client.flush(queue);
        await _until(() => sent.isNotEmpty);
        expect(sent.single['operationId'], _operation);
        queued();
        await _until(() => sent.length == 2);
        expect(sent.last['operationId'], _another);
        await send('ack');
        await _until(() => sent.length == 3);
        expect(sent.last, settlement);
        expect(queue.pendingCount, 1);
        expect(queue.queuedCount, 0);
        expect(queue.settlementCount, 1);
        cleared();
        queued(_another);
        await delivery;
        expect(queue.pendingCount, 1);
        expect(queue.queuedCount, 1);
        expect(queue.settlementCount, 0);
      },
    );
  });

  test(
    'presence gates delivery, only authentic receipts clear the queue',
    () async {
      await enqueue();
      online = false;
      await connect();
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
