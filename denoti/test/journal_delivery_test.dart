import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';

class _Local extends HttpOverrides {}

class _Vault extends DeviceVault {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async => this.value = value;
}

const _reading = Area(id: 'reading', name: 'Reading', scale: AreaScale.points);

Future<void> _until(bool Function() done) async {
  final watch = Stopwatch()..start();
  while (!done()) {
    if (watch.elapsed > const Duration(seconds: 15)) {
      fail('Delivery did not settle');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

/// Loopback-only relay: identity and presence are simulated, but every pair
/// derives its own key and uses the production HTTP and WebSocket clients.
class _Network {
  final profile = SyncChange.uuid();
  final devices = <String, TrustDevice>{};
  final tokens = <String, String>{};
  final sockets = <String, WebSocket>{};
  final changes = <String>[];
  final reports = <Object?>[];
  late final HttpServer server;
  late final Uri origin;
  int upgrades = 0;
  bool dropReceipt = false;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    origin = Uri.parse('http://127.0.0.1:${server.port}');
    server.listen(_handle);
  }

  void _presence(String id, bool online) {
    for (final socket in sockets.values) {
      if (socket.readyState == WebSocket.open) {
        socket.add(
          jsonEncode({'type': 'presence', 'deviceId': id, 'online': online}),
        );
      }
    }
  }

  Future<void> _handle(HttpRequest request) async {
    if (request.uri.path == '/v1/analytics/sync') {
      expect(request.headers.value('authorization'), isNull);
      reports.add(jsonDecode(await utf8.decoder.bind(request).join()));
      request.response.statusCode = 503;
      await request.response.close();
      return;
    }
    final id = tokens[request.headers.value('authorization')]!;
    final response = request.response;
    if (request.uri.path == '/v1/me') {
      response.write(
        jsonEncode({
          'profileId': profile,
          'deviceId': id,
          'sessionId': SyncChange.uuid(),
          'providers': ['google'],
        }),
      );
      await response.close();
    } else if (request.uri.path == '/v1/devices') {
      response.write(
        jsonEncode({
          'devices': [
            for (final d in devices.values)
              {'id': d.id, 'platform': d.platform},
          ],
        }),
      );
      await response.close();
    } else {
      expect(request.uri.path, '/v1/sync');
      upgrades++;
      final socket = await WebSocketTransformer.upgrade(request);
      final previous = sockets.remove(id);
      if (previous != null) unawaited(previous.close());
      socket.add(
        jsonEncode({
          'type': 'ready',
          'deviceId': id,
          'onlineDeviceIds': sockets.keys.toList(),
        }),
      );
      _presence(id, true);
      sockets[id] = socket;
      socket.listen(
        (frame) {
          final data = jsonDecode(frame as String) as Map<String, dynamic>;
          final target = data.remove('to') as String;
          if (data['type'] == 'change') {
            changes.add(data['operationId'] as String);
          } else if (dropReceipt) {
            dropReceipt = false;
            sockets.remove(id);
            _presence(id, false);
            unawaited(socket.close());
            return;
          }
          final other = sockets[target];
          if (other?.readyState == WebSocket.open) {
            other!.add(jsonEncode({...data, 'from': id}));
          }
        },
        onDone: () {
          if (sockets[id] == socket) {
            sockets.remove(id);
            _presence(id, false);
          }
        },
      );
    }
  }

  Future<void> close() async {
    final active = sockets.values.toList();
    sockets.clear();
    await Future.wait(active.map((socket) => socket.close()));
    await server.close(force: true);
  }
}

class _Api extends TrustClient {
  _Api(this.network, this.id)
    : super(origin: network.origin, allowInsecureLoopback: true);
  final _Network network;
  final String id;
  bool offline = false, revoked = false;
  int rotations = 0;
  Completer<void>? block;
  bool checking = false;

  AuthResult grant() {
    final token = base64UrlEncode(
      utf8.encode(SyncChange.uuid().substring(0, 32)),
    ).replaceAll('=', '');
    network.tokens['Bearer $token'] = id;
    return AuthResult(
      token: token,
      profileId: network.profile,
      deviceId: id,
      sessionId: SyncChange.uuid(),
      expiresAt: DateTime.now().add(const Duration(hours: 1)),
    );
  }

  @override
  Future<void> enroll(String token, String publicKey) async {
    network.devices[id] = TrustDevice(
      id: id,
      platform: 'ios',
      publicKey: publicKey,
      trusted: true,
    );
  }

  @override
  Future<List<TrustDevice>> devices(String token) async {
    checking = true;
    await block?.future;
    checking = false;
    if (offline) throw AuthFailure.unavailable;
    if (revoked) throw AuthFailure.unauthorized;
    return network.devices.values.toList();
  }

  @override
  Future<String> issueRefresh(String token) async => 'local-refresh';

  @override
  Future<({AuthResult grant, String refreshToken})> rotate(String token) async {
    rotations++;
    if (offline) throw AuthFailure.unavailable;
    if (revoked) throw AuthFailure.unauthorized;
    return (grant: grant(), refreshToken: 'local-renewed');
  }

  @override
  Future<void> approve(String token, TrustDevice peer) async {}

  @override
  Future<void> revoke(String token, String deviceId) async {}
}

class _Session extends TrustedSession {
  _Session({required super.api, required super.origin, required super.vault});
  bool failOnce = false;

  @override
  Future<Uint8List> sealChange(
    String peerId,
    String operationId,
    Uint8List plaintext,
  ) {
    if (failOnce) {
      failOnce = false;
      throw AuthFailure.unavailable;
    }
    return super.sealChange(peerId, operationId, plaintext);
  }
}

class _Peer {
  _Peer(this.network) {
    api = _Api(network, id);
    trust = _Session(api: api, origin: network.origin, vault: vault)
      ..begin(api.grant());
  }
  final _Network network;
  final id = SyncChange.uuid();
  final vault = _Vault();
  final store = JournalStore.memory();
  late final _Api api;
  late _Session trust;
  late JournalChannel channel;
  int renewals = 0;

  bool has(String name) => store.listAreas().any((a) => a.name == name);

  void open() {
    channel = JournalChannel(
      store: store,
      trust: trust,
      auth: AuthClient(
        origin: network.origin,
        platform: 'ios',
        allowInsecureLoopback: true,
      ),
      onSession: (_) => renewals++,
    );
  }

  Future<void> restoreOffline() async {
    channel.close();
    trust = _Session(api: api, origin: network.origin, vault: vault);
    expect(await trust.restoreForQueue(), isTrue);
    open();
  }
}

Future<void> _withPeers(
  int count,
  Future<void> Function(_Network, List<_Peer>) scenario,
) {
  return HttpOverrides.runWithHttpOverrides(() async {
    final network = _Network();
    await network.start();
    final clients = List.generate(count, (_) => _Peer(network));
    addTearDown(network.close);
    for (final client in clients) {
      addTearDown(client.store.close);
      await client.trust.enroll(BackupDecision.verified);
    }
    for (final client in clients) {
      await client.trust.refreshDevices();
      for (final remote in client.trust.peers) {
        await client.trust.confirm(
          remote,
          await client.trust.comparison(remote),
        );
      }
      client.open();
      addTearDown(() => client.channel.close());
    }
    await scenario(network, clients);
  }, _Local());
}

void main() {
  test(
    'Reporting requires separate consent and never changes sync delivery',
    () => _withPeers(2, (net, clients) async {
      final phone = clients.first, mac = clients.last;
      phone.store.putArea(_reading);
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () => mac.has('Reading') && phone.channel.sync.pendingCount == 0,
      );
      expect(net.reports, isEmpty);
      phone.store.setAnalyticsEnabled(net.origin, true);
      phone.channel.resume();
      await _until(() => phone.channel.delivery.value == DeliveryState.online);
      expect(net.reports, isEmpty);
      phone.store.putArea(_reading.copyWith(name: 'Private journal canary'));
      await _until(
        () => mac.has('Private journal canary') && net.reports.isNotEmpty,
      );
      expect(net.reports, [
        {'version': buildVersion, 'platform': 'ios', 'result': 'success'},
      ]);
      expect(phone.channel.delivery.value, DeliveryState.online);
      expect(mac.store.analyticsEnabled(net.origin), isFalse);
      phone.store.setAnalyticsEnabled(net.origin, false);
      phone.api.revoked = true;
      phone.channel.resume();
      await _until(
        () => phone.channel.delivery.value == DeliveryState.unauthorized,
      );
      expect(net.reports, hasLength(1));
    }),
  );

  test(
    'Delivery failure reports contain just a category when consented',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      sender.store.setAnalyticsEnabled(net.origin, true);
      sender.store.putArea(_reading);
      sender.api.offline = true;
      await sender.channel.enable();
      await _until(() => net.reports.isNotEmpty);
      sender.api.offline = false;
      sender.api.revoked = true;
      sender.channel.resume();
      await _until(() => net.reports.length == 2);
      expect(net.reports, [
        for (final result in ['unavailable', 'unauthorized'])
          {'version': buildVersion, 'platform': 'ios', 'result': result},
      ]);
      expect(sender.channel.delivery.value, DeliveryState.unauthorized);
      expect(sender.channel.sync.pendingCount, greaterThan(0));
    }),
  );

  test(
    'Opt-in bootstraps three peers on one socket each and reacts to normal edits',
    () => _withPeers(3, (net, clients) async {
      final phone = clients.first;
      phone.store.putArea(_reading);
      phone.channel.resume();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(phone.channel.delivery.value, DeliveryState.off);
      expect(net.upgrades, 0);
      for (final p in clients) {
        await p.channel.enable();
      }
      await _until(
        () =>
            clients.every((p) => p.has('Reading')) &&
            phone.channel.sync.pendingCount == 0,
      );
      phone.store.putArea(_reading.copyWith(name: 'Books'));
      await _until(
        () =>
            clients.every((p) => p.has('Books')) &&
            phone.channel.sync.pendingCount == 0,
      );
      expect(net.upgrades, 3);
      expect(net.sockets, hasLength(3));
      await clients.last.channel.disable();
      await _until(() => net.sockets.length == 2);
      phone.store.putArea(_reading.copyWith(name: 'Library'));
      await _until(() => clients[1].has('Library'));
      expect(clients.last.has('Books'), isTrue);
      expect(clients.last.channel.delivery.value, DeliveryState.off);
      expect(phone.channel.sync.pendingFor(clients.last.id), greaterThan(0));
    }),
  );

  test(
    'A dropped receipt retries after reconnect, then pause preserves later changes',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      for (final p in clients) {
        await p.channel.enable();
      }
      await _until(
        () => clients.every(
          (p) =>
              p.channel.delivery.value == DeliveryState.online &&
              p.channel.sync.pendingCount == 0,
        ),
      );
      net.dropReceipt = true;
      sender.store.putArea(_reading);
      await _until(
        () =>
            receiver.has('Reading') &&
            net.upgrades > 2 &&
            sender.channel.sync.pendingCount == 0,
      );
      expect(net.changes.toSet().length, lessThan(net.changes.length));
      expect(
        receiver.store.listAreas().where((a) => a.name == 'Reading'),
        hasLength(1),
      );
      receiver.channel.pause();
      await _until(() => net.sockets.length == 1);
      sender.store.putArea(_reading.copyWith(name: 'After pause'));
      await _until(() => sender.channel.sync.pendingCount > 0);
      receiver.channel.resume();
      await _until(
        () =>
            receiver.has('After pause') &&
            sender.channel.sync.pendingCount == 0,
      );
    }),
  );

  test(
    'Offline restart keeps ciphertext and retries renewal without another user gesture',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      for (final p in clients) {
        await p.channel.enable();
      }
      await _until(
        () => clients.every(
          (p) =>
              p.channel.delivery.value == DeliveryState.online &&
              p.channel.sync.pendingCount == 0,
        ),
      );
      sender.api.offline = true;
      await sender.restoreOffline();
      sender.store.putArea(_reading);
      await _until(
        () =>
            sender.channel.delivery.value == DeliveryState.retrying &&
            sender.channel.sync.pendingCount > 0,
      );
      expect(receiver.has('Reading'), isFalse);
      expect(sender.renewals, 0);
      sender.api.offline = false;
      await _until(
        () => receiver.has('Reading') && sender.channel.sync.pendingCount == 0,
      );
      expect(sender.renewals, 1);
      expect(sender.api.rotations, greaterThan(1));
    }),
  );

  test(
    'A temporary failure sealing the initial journal resumes from durable consent',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      sender.store.putArea(_reading);
      sender.trust.failOnce = true;
      await sender.channel.enable();
      expect(sender.channel.sync.enabled, isTrue);
      expect(sender.trust.failOnce, isFalse);
      await receiver.channel.enable();
      await _until(
        () => receiver.has('Reading') && sender.channel.sync.pendingCount == 0,
      );
      expect(net.upgrades, 2);
    }),
  );

  test(
    'A changed nonempty roster replaces its socket and seeds the new recipient',
    () => _withPeers(3, (net, clients) async {
      final sender = clients.first, buddy = clients[1], tablet = clients.last;
      final peer = net.devices[tablet.id]!;
      await sender.trust.revoke(peer);
      await buddy.trust.revoke(peer);
      sender.store.putArea(_reading);
      for (final p in clients) {
        await p.channel.enable();
      }
      await _until(
        () =>
            buddy.has('Reading') &&
            net.sockets.length == 3 &&
            sender.channel.sync.pendingCount == 0,
      );
      expect(tablet.has('Reading'), isFalse);
      await sender.trust.refreshDevices();
      await sender.trust.confirm(peer, await sender.trust.comparison(peer));
      sender.channel.resume();
      await _until(
        () => tablet.has('Reading') && sender.channel.sync.pendingCount == 0,
      );
      expect(net.upgrades, 4);
      await sender.trust.revoke(peer);

      sender.channel.resume();
      sender.store.putArea(_reading.copyWith(name: 'Next'));
      await _until(
        () => buddy.has('Next') && sender.channel.sync.pendingCount == 0,
      );
      expect(tablet.has('Next'), isFalse);
      expect(net.upgrades, 5);
    }),
  );

  test(
    'Large bootstrap batches drain without edits and never acknowledge absent recipients',
    () => _withPeers(3, (net, clients) async {
      final sender = clients.first, online = clients[1], offline = clients.last;
      const count = 12;
      for (var i = 0; i < count; ++i) {
        sender.store.putArea(
          Area(id: 'batch-$i', name: 'Topic $i', scale: AreaScale.points),
        );
      }
      await sender.channel.enable();
      await online.channel.enable();
      await _until(
        () =>
            online.store
                    .listAreas()
                    .where((a) => a.name.startsWith('Topic '))
                    .length ==
                count &&
            sender.channel.sync.pendingFor(online.id) == 0,
      );
      expect(
        sender.channel.sync.pendingFor(offline.id),
        greaterThanOrEqualTo(count),
      );
      await sender.trust.revoke(net.devices[offline.id]!);
      sender.channel.resume();
      await _until(() => sender.channel.sync.pendingCount == 0);
      expect(sender.trust.verifiedPeerIds, [online.id]);
    }),
  );

  test(
    'Disabled, revoked and detached sessions cannot open a stale connection',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      sender.api.block = Completer();
      await sender.channel.enable();
      await _until(() => sender.api.checking);
      await sender.channel.disable();
      sender.api.block!.complete();
      await _until(() => !sender.api.checking);
      expect(net.upgrades, 0);
      expect(sender.channel.delivery.value, DeliveryState.off);
      sender.api.revoked = true;
      await sender.channel.enable();
      await _until(
        () => sender.channel.delivery.value == DeliveryState.unauthorized,
      );
      expect(net.upgrades, 0);
      sender.channel.close();
      sender.store.putArea(_reading);
      expect(net.changes, isEmpty);
    }),
  );
}
