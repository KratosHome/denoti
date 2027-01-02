import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/alarm_schedule.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/sync_traffic.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _Local extends HttpOverrides {}

class _Vault extends DeviceVault {
  String? value;
  bool locked = false;
  @override
  Future<String?> read() async {
    if (locked) throw StateError('Device is locked');
    return value;
  }

  @override
  Future<void> write(String value) async => this.value = value;
}

const _reading = Area(id: 'reading', name: 'Reading', scale: AreaScale.points);

Future<void> _until(
  bool Function() done, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final watch = Stopwatch()..start();
  while (!done()) {
    if (watch.elapsed > timeout) {
      fail('Delivery did not settle');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

typedef _Operation = ({String from, String to, String id});

enum _Drop { queued, ack, receipt, settled, cleared, superseded }

/// Loopback-only relay: identity and presence are simulated, but every pair
/// derives its own key and uses the production HTTP and WebSocket clients.
class _Network {
  final profile = SyncChange.uuid();
  final devices = <String, TrustDevice>{};
  final attachmentConsent = <String>{};
  final categoryVersions = <String, String>{};
  final tokens = <String, String>{};
  final sockets = <String, WebSocket>{};
  bool rosterEvents = false;
  Duration retention = const Duration(days: 30);
  final rosterRevisions = <String, int>{};
  final legacy = <String>{};
  final paths = <String, String>{};
  final queue = <_Operation, ({String ciphertext, String expiresAt})>{};
  final receipts = <_Operation, String>{};
  final _inFlight = <(String, String), String>{};
  final _deferred = <(String, String)>{};
  final outbound = <(String, _Operation)>[];
  List<String> get changes => [
    for (final (type, op) in outbound)
      if (type == 'change') op.id,
  ];
  final deliveries = <String>[];
  final settlementAttempts = <_Operation>[];
  final settled = <String>[];
  final cleared = <String>[];
  final reports = <Object?>[];
  late final HttpServer server;
  late final Uri origin;
  int upgrades = 0;
  int profileRequests = 0;
  int deviceRequests = 0;
  Completer<void>? holdProfile;
  bool holdUpgrade = false;
  bool holdReady = false;
  _Drop? drop;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    origin = Uri.parse('http://127.0.0.1:${server.port}');
    server.listen(_handle);
  }

  void advertiseAreas(
    _Peer peer, {
    bool goals = false,
    bool reminders = false,
    bool alarms = false,
    bool counter = false,
    bool relationships = false,
    bool preferences = false,
    bool noteFolders = false,
    bool noteSort = false,
    bool noteFolderColors = false,
  }) {
    final device = devices[peer.id]!;
    devices[peer.id] = TrustDevice(
      id: device.id,
      publicKey: device.publicKey,
      platform: device.platform,
      trusted: true,
      areaEntries: true,
      goals: goals,
      reminders: reminders,
      alarms: alarms,
      counter: counter,
      relationships: relationships,
      preferences: preferences,
      noteFolders: noteFolders,
      noteSort: noteSort,
      noteFolderColors: noteFolderColors,
    );
  }

  void _presence(String id, bool online) {
    for (final entry in sockets.entries) {
      final socket = entry.value;
      if (paths[entry.key] == paths[id] &&
          socket.readyState == WebSocket.open) {
        socket.add(
          jsonEncode({'type': 'presence', 'deviceId': id, 'online': online}),
        );
      }
    }
  }

  void notifyRoster(_Peer recipient, {bool skipOne = false}) {
    final id = recipient.id;
    final revision = rosterRevisions[id]! + (skipOne ? 2 : 1);
    rosterRevisions[id] = revision;
    sockets[id]!.add(jsonEncode({'type': 'roster', 'revision': revision}));
  }

  void _remove(String id) {
    sockets.remove(id);
    rosterRevisions.remove(id);
    _presence(id, false);
    paths.remove(id);
    _inFlight.removeWhere((pair, _) => pair.$2 == id);
    _deferred.removeWhere((pair) => pair.$2 == id);
  }

  bool _disconnectAt(_Drop frame, String id, WebSocket socket) {
    if (drop != frame) return false;
    drop = null;
    _remove(id);
    unawaited(socket.close());
    return true;
  }

  // Each direction advances only after the recipient acknowledges its head.
  void _drain(String target) {
    final socket = sockets[target];
    if (paths[target] != '/v2/sync' || socket?.readyState != WebSocket.open) {
      return;
    }
    for (final op in queue.keys.where((op) => op.to == target)) {
      final pair = (op.from, target);
      if (_inFlight.containsKey(pair) || _deferred.contains(pair)) continue;
      _inFlight[pair] = op.id;
      deliveries.add(op.id);
      socket!.add(
        jsonEncode({
          'type': 'change',
          'from': op.from,
          'operationId': op.id,
          'ciphertext': queue[op]!.ciphertext,
        }),
      );
    }
  }

  void _ack(_Operation op) {
    if (drop == _Drop.receipt) {
      // Retain the receipt on the relay while both sockets appear healthy.
      drop = null;
      return;
    }
    final sender = sockets[op.from];
    if (paths[op.from] == '/v2/sync' && sender?.readyState == WebSocket.open) {
      sender!.add(
        jsonEncode({
          'type': 'ack',
          'from': op.to,
          'operationId': op.id,
          'ciphertext': receipts[op]!,
        }),
      );
    }
  }

  void _receive(String id, WebSocket socket, String frame) {
    if (sockets[id] != socket) return;
    final data = jsonDecode(frame) as Map<String, dynamic>;
    final target = data.remove('to') as String;
    final operation = data['operationId'] as String;
    final op = (from: id, to: target, id: operation);
    final type = data['type'] as String;
    if (type == 'change' || type == 'supersede') outbound.add((type, op));
    if (paths[id] == '/v1/sync') {
      expect(data['type'], isIn(['change', 'ack']));
      if (paths[target] == paths[id]) {
        sockets[target]!.add(jsonEncode({...data, 'from': id}));
      }
      return;
    }
    switch (type) {
      case 'change':
        if (receipts.containsKey(op)) {
          _ack(op);
          return;
        }
        final packet = queue.putIfAbsent(
          op,
          () => (
            ciphertext: data['ciphertext'] as String,
            expiresAt: DateTime.now()
                .toUtc()
                .copyWith(microsecond: 0)
                .add(retention)
                .toIso8601String(),
          ),
        );
        expect(data['ciphertext'], packet.ciphertext);
        if (_disconnectAt(_Drop.queued, id, socket)) {
          _drain(target);
          return;
        }
        socket.add(
          jsonEncode({
            'type': 'queued',
            'deviceId': target,
            'operationId': operation,
            'expiresAt': packet.expiresAt,
          }),
        );
        _drain(target);
      case 'defer':
        // An online recipient may not have approved this sender yet.
        // Retry on its next socket without acknowledging the queued record.
        expect(data, {'type': 'defer', 'operationId': operation});
        final pair = (target, id);
        if (_inFlight[pair] == operation) {
          _inFlight.remove(pair);
          _deferred.add(pair);
        }
      case 'ack':
        expect(_inFlight.remove((target, id)), operation);
        if (_disconnectAt(_Drop.ack, id, socket)) return;
        final original = (from: target, to: id, id: operation);
        expect(queue.remove(original), isNotNull);
        receipts[original] = data['ciphertext'] as String;
        _ack(original);
        _drain(id);
      case 'settled':
        expect(data, {
          'type': 'settled',
          'operationId': operation,
          'confirm': true,
        });
        settlementAttempts.add(op);
        if (_disconnectAt(_Drop.settled, id, socket)) return;
        expect(queue.containsKey(op), isFalse);
        if (receipts.remove(op) != null) settled.add(operation);
        if (_disconnectAt(_Drop.cleared, id, socket)) return;
        cleared.add(operation);
        socket.add(
          jsonEncode({
            'type': 'cleared',
            'deviceId': target,
            'operationId': operation,
          }),
        );
      case 'supersede':
        expect(data, {'type': 'supersede', 'operationId': operation});
        queue.remove(op);
        receipts.remove(op);
        // Match Inbox.supersede when a cancelled change is already in flight.
        if (_inFlight[(id, target)] == operation) {
          _inFlight.remove((id, target));
          _drain(target);
        }
        if (_disconnectAt(_Drop.superseded, id, socket)) return;
        socket.add(
          jsonEncode({
            'type': 'superseded',
            'deviceId': target,
            'operationId': operation,
          }),
        );
      default:
        fail('Unexpected relay frame');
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
      profileRequests++;
      if (holdProfile case final waiting?) await waiting.future;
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
      deviceRequests++;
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
      expect(request.uri.path, legacy.contains(id) ? '/v1/sync' : '/v2/sync');
      final requested = request.headers.value('x-denoti-roster-events');
      if (legacy.contains(id)) expect(requested, isNull);
      upgrades++;
      if (holdUpgrade) return;
      final socket = await WebSocketTransformer.upgrade(request);
      final previous = sockets[id];
      if (previous != null) {
        _remove(id);
        unawaited(previous.close());
      }
      paths[id] = request.uri.path;
      if (rosterEvents && requested == 'v1' && paths[id] == '/v2/sync') {
        rosterRevisions[id] = 0;
      }
      if (!holdReady) {
        socket.add(
          jsonEncode({
            'type': 'ready',
            'deviceId': id,
            if (rosterRevisions.containsKey(id)) 'rosterRevision': 0,
            'onlineDeviceIds': sockets.keys
                .where((peer) => paths[peer] == paths[id])
                .toList(),
          }),
        );
      }
      _presence(id, true);
      sockets[id] = socket;
      _drain(id);
      socket.listen(
        (frame) => _receive(id, socket, frame as String),
        onDone: () {
          if (sockets[id] == socket) _remove(id);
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
  int rosterRequests = 0;
  Completer<void>? block;
  Completer<void>? holdSnapshot;
  bool checking = false;

  AuthResult grant({Duration validFor = const Duration(hours: 1)}) {
    final token = base64UrlEncode(
      utf8.encode(SyncChange.uuid().substring(0, 32)),
    ).replaceAll('=', '');
    network.tokens['Bearer $token'] = id;
    return AuthResult(
      token: token,
      profileId: network.profile,
      deviceId: id,
      sessionId: SyncChange.uuid(),
      expiresAt: DateTime.now().add(validFor),
    );
  }

  @override
  Future<void> enrollAccount(String token, String publicKey) async {
    network.devices[id] = TrustDevice(
      id: id,
      platform: network.devices.isEmpty ? 'ios' : 'macos',
      publicKey: publicKey,
      trusted: true,
      accountSync: true,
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
  Future<List<TrustDevice>> devices(
    String token, {
    bool attachments = false,
    String categories = 'v1',
  }) async {
    rosterRequests++;
    checking = true;
    await block?.future;
    checking = false;
    if (offline) throw AuthFailure.unavailable;
    if (revoked) throw AuthFailure.unauthorized;
    network.categoryVersions[id] = categories;
    if (attachments) {
      network.attachmentConsent.add(id);
    } else {
      network.attachmentConsent.remove(id);
    }
    final snapshot = [
      for (final peer in network.devices.values)
        TrustDevice(
          id: peer.id,
          platform: peer.platform,
          publicKey: peer.publicKey,
          trusted: peer.trusted,
          appRules: peer.appRules,
          accountSync: peer.accountSync,
          areaEntries: peer.areaEntries,
          goals: peer.goals,
          reminders: peer.reminders,
          alarms: peer.alarms,
          counter: peer.counter,
          relationships: peer.relationships,
          preferences: peer.preferences,
          noteFolders: peer.noteFolders,
          noteSort: peer.noteSort,
          noteFolderColors: peer.noteFolderColors,
          categories: peer.trusted ? network.categoryVersions[peer.id] : null,
          attachments:
              attachments &&
              peer.trusted &&
              network.attachmentConsent.contains(peer.id),
        ),
    ];
    final hold = holdSnapshot;
    if (hold != null) {
      holdSnapshot = null;
      await hold.future;
    }
    return snapshot;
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
  void Function(String peer, String operation, Uint8List plaintext)? onSeal;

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
    onSeal?.call(peerId, operationId, plaintext);
    return super.sealChange(peerId, operationId, plaintext);
  }
}

class _Peer {
  _Peer(this.network, {required bool legacy, required bool onDisk}) {
    if (legacy || onDisk) {
      dir = Directory.systemTemp.createTempSync('denoti-delivery-');
      addTearDown(() => dir.deleteSync(recursive: true));
      store = JournalStore.open(dir);
      db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
    } else {
      store = JournalStore.memory();
    }
    if (legacy) {
      db.execute(
        'CREATE TABLE sync_consent(scope TEXT PRIMARY KEY, dirty INTEGER NOT NULL DEFAULT 0)',
      );
      db.execute('INSERT INTO sync_consent(scope) VALUES(?)', [
        '${network.profile}/$id',
      ]);
      network.legacy.add(id);
    }
    api = _Api(network, id);
    trust = _Session(api: api, origin: network.origin, vault: vault)
      ..begin(api.grant());
  }
  final _Network network;
  final id = SyncChange.uuid();
  final vault = _Vault();
  late final Directory dir;
  late final Database db;
  late JournalStore store;
  late final _Api api;
  late _Session trust;
  late JournalChannel channel;
  int renewals = 0;

  bool has(String name) => store.listAreas().any((a) => a.name == name);

  void expire(_Operation op) {
    db.execute(
      '''
      UPDATE sync_pending SET queued_until = 1
      WHERE profile_id = ? AND local_device_id = ? AND device_id = ? AND operation_id = ?
    ''',
      [network.profile, id, op.to, op.id],
    );
    expect(db.updatedRows, 1);
    expect(network.queue.remove(op), isNotNull);
  }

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

  bool get settled =>
      !channel.status.value.busy &&
      channel.sync.pendingCount == 0 &&
      channel.sync.settlementCount == 0;

  Future<void> restoreOffline({bool reopenJournal = false}) async {
    channel.close();
    if (reopenJournal) {
      store.close();
      store = JournalStore.open(dir);
    }
    trust = _Session(api: api, origin: network.origin, vault: vault);
    expect(await trust.restoreForQueue(), isTrue);
    open();
  }
}

Future<void> _withPeers(
  int count,
  Future<void> Function(_Network, List<_Peer>) scenario, {
  bool legacyFirst = false,
  bool persistFirst = false,
  bool persistAll = false,
}) {
  return HttpOverrides.runWithHttpOverrides(() async {
    final network = _Network();
    await network.start();
    final clients = List.generate(
      count,
      (i) => _Peer(
        network,
        legacy: legacyFirst && i == 0,
        onDisk: persistAll || persistFirst && i == 0,
      ),
    );
    addTearDown(network.close);
    for (final client in clients) {
      addTearDown(() => client.store.close());
      await client.trust.enroll();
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

Future<void> _checkIdle(int count) => _withPeers(count, (net, clients) async {
  net.rosterEvents = true;
  final before = [for (final peer in clients) peer.api.rosterRequests];
  for (final peer in clients) {
    await peer.channel.enable();
  }
  await _until(
    () =>
        net.rosterRevisions.length == count &&
        clients.indexed.every(
          (p) => p.$2.api.rosterRequests >= before[p.$1] + 2 && p.$2.settled,
        ),
  );
  // Allow presence and any post-ready work to drain before counting.
  await Future<void>.delayed(const Duration(seconds: 1));
  var runs = 0;
  for (final peer in clients) {
    peer.channel.status.addListener(() {
      if (peer.channel.status.value.busy) runs++;
    });
  }
  int requests() => clients.fold(0, (sum, p) => sum + p.api.rosterRequests);
  final baseline = requests();
  final upgrades = net.upgrades;
  final watch = Stopwatch()..start();
  await Future<void>.delayed(const Duration(minutes: 10));
  expect(watch.elapsed.inMinutes, greaterThanOrEqualTo(10));
  expect(runs, 0);
  expect(requests(), baseline);
  expect(net.upgrades, upgrades);
  expect(net.sockets, hasLength(count));
  expect(net.outbound, isEmpty);
  expect(net.deliveries, isEmpty);
  expect(net.queue, isEmpty);
  expect(net.receipts, isEmpty);
  expect(net.settlementAttempts, isEmpty);
  expect(clients.every((p) => p.settled), isTrue);

  // A long idle interval must not force a roster GET on the next edit.
  clients.first.store.putArea(_reading);
  if (count == 2) {
    await _until(
      () =>
          clients.last.has('Reading') &&
          clients.every((p) => p.settled) &&
          net.receipts.isEmpty,
    );
    expect(net.changes, hasLength(1));
    expect(net.deliveries, net.changes);
    expect(net.queue, isEmpty);
  } else {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(clients.single.has('Reading'), isTrue);
    expect(net.changes, isEmpty);
  }
  expect(requests(), baseline);
});

void main() {
  test(
    'Traffic diagnostics count event connections and one settled edit only when enabled',
    () => _withPeers(2, (net, clients) async {
      const enabled = bool.fromEnvironment('DENOTI_SYNC_DIAGNOSTICS');
      expect(SyncTraffic.enabled, enabled);
      final before = {for (final m in SyncTraffic.values) m: m.count};
      int delta(SyncTraffic m) => m.count - before[m]!;
      var notifications = 0;
      void changed() => notifications++;
      SyncTraffic.revision.addListener(changed);
      addTearDown(() => SyncTraffic.revision.removeListener(changed));
      net.rosterEvents = true;
      for (final client in clients) {
        await client.channel.enable();
      }
      await _until(
        () =>
            net.rosterRevisions.length == 2 && clients.every((c) => c.settled),
      );
      clients.first.store.putArea(_reading);
      await _until(
        () =>
            net.cleared.length == 1 &&
            clients.last.has('Reading') &&
            clients.every((c) => c.settled),
      );
      expect(net.changes, hasLength(1));
      if (enabled) {
        expect(delta(SyncTraffic.exchanges), greaterThan(0));
        expect(delta(SyncTraffic.wsAttempts), net.upgrades);
        expect(delta(SyncTraffic.wsReady), 2);
        expect(delta(SyncTraffic.eventReady), 2);
        expect(delta(SyncTraffic.framesOut), 3); // Change, ACK, settlement.
        expect(delta(SyncTraffic.framesIn), greaterThanOrEqualTo(6));
        expect(notifications, greaterThan(0));
        expect(
          SyncTraffic.summary,
          matches(
            RegExp(
              r'^exchanges=\d+ rosterGets=\d+ wsAttempts=\d+ '
              r'wsReady=\d+ eventReady=\d+ framesOut=\d+ framesIn=\d+$',
            ),
          ),
        );
      } else {
        expect(SyncTraffic.values.map(delta), everyElement(0));
        expect(notifications, 0);
      }
    }),
  );

  if (Platform.environment['DENOTI_SYNC_IDLE_TEST'] == '1') {
    test('Ten minutes idle with and without a peer, then an edit', () async {
      await Future.wait([_checkIdle(1), _checkIdle(2)]);
    }, timeout: const Timeout(Duration(minutes: 12)));
  }
  test(
    'Folder colors backfill on upgrade, survive reconnect and reset independently of sorting',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      bool drained() =>
          clients.every((p) => p.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      net.advertiseAreas(mac, noteFolders: true, noteFolderColors: true);
      net.advertiseAreas(phone, noteFolders: true, noteSort: true);
      final id = mac.store.createNoteFolder('Work', color: 2);
      await phone.channel.enable();
      await mac.channel.enable();
      await _until(() => phone.store.noteFolders().length == 1 && drained());
      expect(mac.trust.supportsNoteFolderColors(phone.id), isFalse);
      expect(phone.store.noteFolders().single.color, isNull);

      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      net.advertiseAreas(phone, noteFolders: true, noteFolderColors: true);
      phone.channel.resume();
      await _until(
        () => phone.store.noteFolders().single.color == 2 && drained(),
      );
      expect(mac.trust.supportsNoteFolderColors(phone.id), isTrue);
      expect(phone.trust.supportsNoteFolderColors(mac.id), isTrue);
      expect(phone.trust.supportsNoteSort(mac.id), isFalse);

      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      phone.store.editNoteFolder(id, 'Plans', color: 0);
      await phone.restoreOffline(reopenJournal: true);
      phone.channel.resume();
      await _until(
        () => mac.store.noteFolders().single.color == 0 && drained(),
      );
      expect(mac.store.noteFolders().single.name, 'Plans');
      mac.store.editNoteFolder(id, 'Plans', color: null);
      await _until(
        () => phone.store.noteFolders().single.color == null && drained(),
      );
      for (final peer in clients) {
        expect(peer.store.noteFolders().single.id, id);
        expect(peer.store.noteFolders().single.name, 'Plans');
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Sort modes follow a folder-only peer upgrade, reconnect and manual restore',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      bool drained() =>
          clients.every((peer) => peer.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      net.advertiseAreas(mac, noteFolders: true, noteSort: true);
      net.advertiseAreas(phone, noteFolders: true);
      final first = mac.store.createNoteFolder('Work');
      final second = mac.store.createNoteFolder('Ideas');
      mac.store
        ..orderNoteFolders(null, [first, second])
        ..setNoteSort('folders:-', NoteSort.name)
        ..setNoteSort('notes:$first', NoteSort.reverseName)
        ..setNoteSort('dates', NoteSort.oldest)
        ..setNoteSort('day', NoteSort.name)
        ..setNoteSort('all', NoteSort.oldest);
      await phone.channel.enable();
      await mac.channel.enable();
      await _until(() => phone.store.noteFolders().length == 2 && drained());
      expect(mac.trust.supportsNoteSort(phone.id), isFalse);
      expect(phone.store.noteSortPreferences(), isEmpty);
      expect(phone.store.noteFolders().first.id, first);
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      net.advertiseAreas(phone, noteFolders: true, noteSort: true);
      phone.channel.resume();
      await _until(
        () => phone.store.noteSortPreferences().length == 5 && drained(),
      );
      expect(mac.trust.supportsNoteSort(phone.id), isTrue);
      expect(phone.trust.supportsNoteSort(mac.id), isTrue);
      Map<String, NoteSort> modes(_Peer p) => p.store.noteSortPreferences().map(
        (key, value) => MapEntry(key, value.sort),
      );
      expect(modes(phone), modes(mac));
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      phone.store
        ..setNoteSort('folders:-', NoteSort.manual)
        ..setNoteSort('notes:$first', NoteSort.newest)
        ..setNoteSort('notes:-', NoteSort.oldest);
      await phone.restoreOffline(reopenJournal: true);
      phone.channel.resume();
      await _until(() => modes(mac)['notes:-'] == NoteSort.oldest && drained());
      expect(modes(mac), modes(phone));
      expect(modes(mac)['folders:-'], NoteSort.manual);
      expect(modes(mac)['notes:$first'], NoteSort.newest);
      for (final peer in clients) {
        expect(peer.store.noteFolders().map((f) => f.id), [first, second]);
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Shared folder and unfiled ranks survive encrypted delivery, offline edits and a cold restart',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      for (final p in clients) {
        net.advertiseAreas(p, noteFolders: true);
      }
      final work = mac.store.createNoteFolder('Work');
      final ideas = mac.store.createNoteFolder('Ideas');
      final day = DateTime(2026, 12, 28);
      int save(String title, String? folder) => mac.store
          .saveNote(
            title: title,
            body: 'Text $title',
            links: NoteLinks(days: [day]),
            initialFolderId: folder,
          )
          .id;
      final a = save('First', work), b = save('Second', work);
      final c = save('Third', null), d = save('Fourth', null);
      mac.store
        ..orderNoteFolders(null, [work, ideas])
        ..orderFolderNotes(work, [a, b])
        ..orderFolderNotes(null, [c, d]);
      bool drained() =>
          clients.every((p) => p.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      List<String> titles(_Peer peer, String? folder) => [
        for (final id in peer.store.orderedFolderNotes(folder))
          peer.store.noteById(id)!.title,
      ];
      bool firstIs(_Peer peer, String folder) => peer.store.noteFolders().any(
        (item) => item.id == folder && item.position == 0,
      );
      await phone.channel.enable();
      await mac.channel.enable();
      await _until(
        () =>
            phone.store.notes().length == 4 &&
            firstIs(phone, work) &&
            drained(),
      );
      expect(phone.trust.supportsNoteFolders(mac.id), isTrue);
      expect(mac.trust.supportsNoteFolders(phone.id), isTrue);
      expect(titles(phone, work), ['First', 'Second']);
      expect(titles(phone, null), ['Third', 'Fourth']);
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      phone.store
        ..orderNoteFolders(null, [ideas, work])
        ..orderFolderNotes(
          work,
          phone.store.orderedFolderNotes(work).reversed.toList(),
        )
        ..orderFolderNotes(
          null,
          phone.store.orderedFolderNotes(null).reversed.toList(),
        );
      await phone.restoreOffline(reopenJournal: true);
      phone.channel.resume();
      await _until(() => firstIs(mac, ideas) && drained());
      for (final peer in clients) {
        expect(firstIs(peer, ideas), isTrue);
        expect(titles(peer, work), ['Second', 'First']);
        expect(titles(peer, null), ['Fourth', 'Third']);
        expect(peer.store.notes(day: day), hasLength(4));
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Three offline area orders survive restart and one choice preserves each private slot',
    () => _withPeers(3, (net, clients) async {
      final [mac, phone, tablet] = clients;
      bool drained() =>
          clients.every((p) => p.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      List<String> order(_Peer p) => [
        for (final area in p.store.listAreas()) area.id,
      ];
      for (final p in clients) {
        net.advertiseAreas(p);
      }
      await Future.wait(clients.map((p) => p.channel.enable()));
      await _until(() => net.sockets.length == 3 && drained());
      for (final p in clients) {
        p.channel.pause();
      }
      await _until(() => net.sockets.isEmpty);
      mac.store.moveArea('sleep', 0);
      phone.store.moveArea('sport', 0);
      tablet.store.moveArea('work', 3);
      final slots = {for (final p in clients) p: order(p).indexOf('love')};
      for (final p in clients) {
        p.channel.resume();
      }
      await _until(
        () =>
            clients.every(
              (p) =>
                  p.channel.sync.conflicts.singleOrNull?.variants.length == 3,
            ) &&
            drained(),
      );
      for (final p in clients) {
        final conflict = p.channel.sync.conflicts.single;
        expect((conflict.kind, conflict.field), ('areaOrder', 'order'));
        expect(
          conflict.variants.map((v) => v.deviceId),
          unorderedEquals(clients.map((c) => c.id)),
        );
        for (final v in conflict.variants) {
          expect(
            jsonDecode(v.value!),
            unorderedEquals(['work', 'sport', 'sleep']),
          );
        }
      }
      mac.channel.pause();
      await _until(() => !net.sockets.containsKey(mac.id));
      await mac.restoreOffline(reopenJournal: true);
      final conflict = mac.channel.sync.conflicts.single;
      final choice = conflict.variants.singleWhere(
        (v) => v.deviceId == phone.id,
      );
      await mac.channel.sync.resolve(conflict, choice.operationId);
      await _until(
        () =>
            clients.every((p) => p.channel.sync.conflicts.isEmpty) && drained(),
      );
      for (final p in clients) {
        expect(order(p).indexOf('love'), slots[p]);
        expect(order(p).where((id) => id != 'love'), [
          'sport',
          'work',
          'sleep',
        ]);
      }
    }, persistFirst: true),
  );

  test(
    'Same device IDs renegotiate support and drain encrypted area history in both directions',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 21);
      const blank = (mood: null, note: '');
      const sport = AreaEntry(
        scale: AreaScale.faces,
        note: 'Walk',
        duration: 37,
        walk: true,
      );
      mac.store.saveDay(day, blank, {'sport': sport});
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () =>
            net.sockets.length == 2 &&
            clients.every((p) => !p.channel.status.value.busy),
      );
      expect(phone.store.readBetween(day, day), isEmpty);
      expect(mac.channel.sync.pendingCount, 0);
      for (final peer in clients) {
        net.advertiseAreas(peer);
      }
      // Capabilities change the approved roster, so existing routes must
      // be replaced even when device IDs and keys stay the same.
      final socket = net.sockets[mac.id];
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(
        () => phone.store.readAreasBetween(day, day)[day]?['sport'] == sport,
      );
      expect(net.sockets[mac.id], isNot(same(socket)));
      final edited = sport.copyWith(duration: 54, note: 'Walk home');
      phone.store.saveDay(day, blank, {'sport': edited});
      await _until(
        () => mac.store.readAreasBetween(day, day)[day]?['sport'] == edited,
      );
      await _until(
        () => clients.every(
          (p) =>
              p.channel.sync.pendingCount == 0 &&
              p.channel.sync.settlementCount == 0,
        ),
      );
      expect(mac.channel.sync.conflicts, isEmpty);
      expect(phone.channel.sync.conflicts, isEmpty);
    }),
  );

  test(
    'An area-only peer receives goal history after upgrade and edits it back',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final monday = DateTime(2026, 12, 21);
      final next = DateTime(2026, 12, 28);
      bool settled() => clients.every((p) => p.settled);
      net.advertiseAreas(mac, goals: true);
      net.advertiseAreas(phone);
      mac.store
        ..saveDayGoal(monday, DayGoalKind.walk, 1)
        ..saveDay(
          monday,
          (mood: null, note: ''),
          {
            'sport': const AreaEntry(
              scale: AreaScale.faces,
              duration: 35,
              walk: true,
            ),
          },
        );
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () =>
            phone.store
                    .readAreasBetween(monday, monday)[monday]?['sport']
                    ?.walk ==
                true &&
            settled(),
      );
      expect(phone.store.weeklyGoals(monday), isEmpty);
      expect(phone.store.goalReward, isNull);
      final socket = net.sockets[mac.id];
      net.advertiseAreas(phone, goals: true);
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(() => phone.store.goalReward != null && settled());
      expect(net.sockets[mac.id], isNot(same(socket)));
      final goal = phone.store.weeklyGoals(monday).single;
      expect(goal.complete, isTrue);
      expect(goal.minutes, 35);
      expect(phone.store.goalReward, (id: goal.id, monday: monday));
      phone.store.saveDayGoal(next, DayGoalKind.walk, 3, minutes: 30);
      await _until(
        () => mac.store.weeklyGoals(next).single.rule.target == 3 && settled(),
      );
      expect(mac.store.weeklyGoals(next).single.rule.minimum, 30);
      expect(mac.store.weeklyGoals(monday).single.rule.target, 1);
      expect(mac.channel.sync.conflicts, isEmpty);
      expect(phone.channel.sync.conflicts, isEmpty);
    }),
  );

  test(
    'Goal-only clients keep working and receive reminders on upgrade without re-pairing',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 21);
      bool settled() => clients.every((p) => p.settled);
      ReminderDraft draft(String title, List<int> times) => ReminderDraft(
        title: title,
        start: day,
        times: times,
        rule: Recurrence(unit: RepeatUnit.week, weekdays: {1, 3}),
      );

      net.advertiseAreas(mac, goals: true, reminders: true);
      net.advertiseAreas(phone, goals: true);
      mac.store.saveDayGoal(day, DayGoalKind.walk, 2);
      final id = mac.store.addReminder(draft('Water', [540, 720]));
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(() => phone.store.weeklyGoals(day).isNotEmpty && settled());
      final socket = net.sockets[mac.id];
      final requests = mac.api.rosterRequests;
      // A permanently older peer allows a one-off recheck on presence,
      // never a retry every time the delivery worker wakes.
      for (final target in [3, 4, 5]) {
        mac.store.saveDayGoal(day, DayGoalKind.walk, target);
        await _until(
          () =>
              phone.store.weeklyGoals(day).single.rule.target == target &&
              settled(),
        );
      }
      expect(mac.api.rosterRequests - requests, lessThanOrEqualTo(1));
      expect(net.sockets[mac.id], same(socket));
      expect(phone.store.reminders(), isEmpty);

      net.advertiseAreas(phone, goals: true, reminders: true);
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(() => phone.store.reminders().isNotEmpty && settled());
      expect(net.sockets[mac.id], isNot(same(socket)));
      expect(phone.store.weeklyGoals(day).single.rule.target, 5);
      final received = phone.store.reminders().single;
      expect(received.draft.title, 'Water');
      expect(received.draft.times, [540, 720]);
      expect(received.draft.rule.weekdays, {1, 3});
      phone.store
        ..updateReminder(received.id, draft('Water break', [600]))
        ..pauseReminder(received.id, true);
      await _until(
        () => mac.store.reminderById(id)?.paused == true && settled(),
      );
      final changed = mac.store.reminders().single;
      expect(changed.draft.title, 'Water break');
      expect(changed.draft.times, [600]);
      mac.store.removeReminder(id);
      await _until(() => phone.store.reminders().isEmpty && settled());
      expect(mac.channel.sync.conflicts, isEmpty);
      expect(phone.channel.sync.conflicts, isEmpty);
    }),
  );

  test(
    'Four offline reminder edits and an alarm handoff survive a cold reconnect',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      final day = DateTime(2026, 12, 21);
      final once = Recurrence(unit: RepeatUnit.once);
      bool settled() =>
          clients.every((peer) => peer.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      PlanDraft task(int? lead) => PlanDraft(
        title: 'Walk',
        start: day,
        minutes: 600,
        notifyBefore: lead,
      );
      GoalRule goal(int minutes) => GoalRule(
        name: 'Focus',
        areaId: 'work',
        target: 2,
        weekdays: 1,
        reminderMinutes: minutes,
      );
      ReminderDraft reminder(int minutes) => ReminderDraft(
        title: 'Water',
        start: day,
        times: [minutes],
        rule: once,
      );
      AlarmDraft alarm(int minutes) =>
          AlarmDraft(title: 'Wake', start: day, minutes: minutes, rule: once);
      List<PlannedAlert> alerts(_Peer peer) => plannedAlerts(
        peer.store,
        day,
        journalBody: 'Journal',
        goalBody: 'Goal',
      );
      List<(String, int)> today(_Peer peer) => [
        for (final slot in alerts(peer))
          if (slot.date.isBefore(DateTime(2026, 12, 22)))
            (slot.body, slot.date.hour * 60 + slot.date.minute),
      ];

      for (final peer in clients) {
        net.advertiseAreas(peer, goals: true, reminders: true, alarms: true);
        await peer.channel.setCategories({
          SyncCategory.areas,
          SyncCategory.plans,
          SyncCategory.goals,
          SyncCategory.reminders,
          SyncCategory.alarms,
        });
      }
      mac.store
        ..setJournalReminder(const JournalReminder(morning: true), sound: 'dew')
        ..addReminder(reminder(540))
        ..addPlan(task(10))
        ..saveWeeklyGoal(day, goal(660));
      final id = mac.store.addAlarm(alarm(420));
      phone.store.setSound('alarm', 'tide');
      await Future.wait(clients.map((peer) => peer.channel.enable()));
      await _until(() => phone.store.alarms().isNotEmpty && settled());
      expect(today(phone), [
        ('Journal', 480),
        ('Water', 540),
        ('Walk', 590),
        ('Goal', 660),
      ]);
      expect(plannedAlarms(mac.store, day).single['date'], [
        2026,
        12,
        21,
        7,
        0,
      ]);
      expect(plannedAlarms(phone.store, day), isEmpty);

      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      phone.store
        ..setJournalReminder(const JournalReminder(noon: true), sound: 'silent')
        ..updateReminder(phone.store.reminders().single.id, reminder(555))
        ..updatePlan(
          phone.store.plansBetween(day, day).single,
          task(30),
          onlyThis: false,
        )
        ..saveWeeklyGoal(
          day,
          goal(690),
          id: phone.store.weeklyGoals(day).single.id,
        );

      // A receipt for the old time cannot release the newer handoff.
      mac.store.updateAlarm(id, alarm(450));
      final stale = mac.store.pendingAlarmCancellations;
      mac.channel.sync.sendAlarmTo(phone.id, alarm(450), id: id);
      mac.store.acknowledgeAlarmCancellations(stale);
      expect(mac.store.alarmById(id)!.transferPending, isTrue);
      expect(plannedAlarms(mac.store, day), isEmpty);
      mac.store.acknowledgeAlarmCancellations(
        mac.store.pendingAlarmCancellations,
      );
      await _until(() => mac.channel.sync.queuedCount == 1);
      await phone.restoreOffline(reopenJournal: true);
      await _until(
        () =>
            mac.store.journalReminder.noon &&
            phone.store.alarms().single.ringOn == null &&
            settled(),
      );
      for (final peer in clients) {
        expect(today(peer), [
          ('Water', 555),
          ('Walk', 570),
          ('Goal', 690),
          ('Journal', 780),
        ]);
      }
      expect(mac.store.soundFor('journal'), 'dew');
      expect(phone.store.soundFor('journal'), 'silent');
      expect(plannedAlarms(mac.store, day), isEmpty);
      final slot = plannedAlarms(phone.store, day).single;
      expect(slot['date'], [2026, 12, 21, 7, 30]);
      expect(slot['sound'], 'tide');
      phone.store.acknowledgeAlarmCancellations(
        phone.store.pendingAlarmCancellations,
      );

      mac.store
        ..setJournalReminder(const JournalReminder(), sound: 'dew')
        ..pauseReminder(mac.store.reminders().single.id, true)
        ..updatePlan(
          mac.store.plansBetween(day, day).single,
          task(null),
          onlyThis: false,
        )
        ..endWeeklyGoal(day, mac.store.weeklyGoals(day).single.id);
      await _until(() => !phone.store.journalReminder.enabled && settled());
      for (final peer in clients) {
        expect(alerts(peer), isEmpty);
      }
      expect(plannedAlarms(phone.store, day), [slot]);

      // Losing the deletion ACK must not bring the phone alarm back.
      final before = net.deliveries.length;
      net.drop = _Drop.ack;
      mac.store.removeAlarm(id);
      await _until(() => phone.store.alarms().isEmpty && settled());
      final attempts = net.deliveries.skip(before).toList();
      expect(attempts, hasLength(2));
      expect(attempts.first, attempts.last);
      expect(phone.store.pendingAlarmCancellations.keys, [slot['id']]);
      for (final peer in clients) {
        expect(plannedAlarms(peer.store, day), isEmpty);
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'A reminder-only peer upgrades in place without taking over the alarm',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 21);
      bool settled() => clients.every((peer) => peer.settled);
      void advertise(_Peer peer, {required bool alarms}) => net.advertiseAreas(
        peer,
        goals: true,
        reminders: true,
        alarms: alarms,
      );
      advertise(mac, alarms: true);
      advertise(phone, alarms: false);
      const journal = JournalReminder(morning: true);
      mac.store.setJournalReminder(journal, sound: 'system');
      final id = mac.store.addAlarm(
        AlarmDraft(
          title: 'Morning',
          start: day,
          minutes: 420,
          rule: Recurrence(unit: RepeatUnit.week, weekdays: {1, 3, 5}),
          sound: 'dew',
        ),
      );
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(() => phone.store.journalReminder == journal && settled());
      expect(phone.store.alarms(), isEmpty);
      expect(mac.channel.sync.canSendAlarmTo(phone.id), isFalse);
      final socket = net.sockets[mac.id];
      advertise(phone, alarms: true);
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(() => phone.store.alarms().isNotEmpty && settled());
      expect(net.sockets[mac.id], isNot(same(socket)));
      final copy = phone.store.alarms().single;
      expect(copy.draft.rule.weekdays, {1, 3, 5});
      expect(copy.draft.sound, isNull);
      expect(phone.store.shouldRingAlarm(copy), isFalse);
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isTrue);
      phone.store.updateAlarm(
        copy.id,
        AlarmDraft(
          title: copy.draft.title,
          start: day,
          minutes: 435,
          rule: copy.draft.rule,
          snooze: false,
        ),
        paused: true,
      );
      await _until(() => mac.store.alarms().single.paused && settled());
      final edited = mac.store.alarms().single;
      expect(edited.id, id);
      expect(edited.draft.minutes, 435);
      expect(edited.draft.snooze, isFalse);
      expect(edited.draft.sound, 'dew');
      mac.store.pauseAlarm(id, false);
      await _until(() => !phone.store.alarms().single.paused && settled());
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isTrue);
      expect(phone.store.shouldRingAlarm(phone.store.alarms().single), isFalse);
      expect(mac.channel.sync.canSendAlarmTo(phone.id), isTrue);
      mac.channel.sync.sendAlarmTo(phone.id, edited.draft, id: id);
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isFalse);
      expect(mac.store.alarms().single.transferPending, isTrue);
      expect(phone.store.shouldRingAlarm(phone.store.alarms().single), isFalse);
      mac.store.acknowledgeAlarmCancellations(
        mac.store.pendingAlarmCancellations,
      );
      await _until(
        () =>
            phone.store.shouldRingAlarm(phone.store.alarms().single) &&
            settled(),
      );
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isFalse);
      expect(phone.store.alarms().single.id, copy.id);
      phone.store.removeAlarm(copy.id);
      await _until(() => mac.store.alarms().isEmpty && settled());
      for (final peer in clients) {
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }),
  );

  test(
    'A +74 iPhone receives only the Mac counter switch and symbol',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2020, 1, 1);
      bool settled() => clients.every((peer) => peer.settled);
      net.advertiseAreas(mac, goals: true, reminders: true, counter: true);
      net.advertiseAreas(phone, goals: true, reminders: true);
      const local = TrackerSettings(
        counter: true,
        emoji: '🍒',
        cycle: true,
        cycleLength: 28,
        periodLength: 5,
        reminders: true,
      );
      const journal = JournalReminder(noon: true);
      mac.store
        ..setTrackerSettings(local)
        ..saveCounter(day, 3)
        ..saveCycleDay(day, const TrackDay(flow: 1))
        ..setJournalReminder(journal, sound: 'system');
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(() => phone.store.journalReminder == journal && settled());
      expect(phone.store.trackerSettings, const TrackerSettings());
      expect(phone.channel.sync.diagnosticCounts.live['counterSettings'], 0);
      final socket = net.sockets[mac.id];
      net.advertiseAreas(phone, goals: true, reminders: true, counter: true);
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(() => phone.store.trackerSettings.counter && settled());
      expect(net.sockets[mac.id], isNot(same(socket)));
      expect(phone.channel.sync.diagnosticCounts.live['counterSettings'], 1);
      expect(
        phone.store.trackerSettings,
        const TrackerSettings(counter: true, emoji: '🍒'),
      );
      expect(phone.store.readTracking(day, day), isEmpty);
      expect(mac.trust.supportsAlarms(phone.id), isFalse);
      phone.store
        ..saveCounter(day, 1)
        ..setTrackerSettings(const TrackerSettings(counter: true, emoji: '✨'));
      await _until(() => mac.store.trackerSettings.emoji == '✨' && settled());
      expect(mac.store.trackerSettings, local.copyWith(emoji: '✨'));
      expect(
        mac.store.readTracking(day, day)[day],
        const TrackDay(count: 3, flow: 1),
      );
      mac.store.setTrackerSettings(
        mac.store.trackerSettings.copyWith(counter: false),
      );
      await _until(() => !phone.store.trackerSettings.counter && settled());
      expect(phone.store.readTracking(day, day)[day], const TrackDay(count: 1));
      for (final peer in clients) {
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }),
  );

  test(
    'Downgrading to +74 retires queued counts and links until the next upgrade',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2020, 1, 1);
      bool settled() => clients.every((peer) => peer.settled);
      void advertise(_Peer peer, {required bool relationships}) =>
          net.advertiseAreas(
            peer,
            goals: true,
            reminders: true,
            counter: true,
            relationships: relationships,
          );
      advertise(mac, relationships: true);
      advertise(phone, relationships: true);
      mac.store
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..saveCounter(day, 3)
        ..saveCycleDay(day, const TrackDay(flow: 1))
        ..addPlan(
          PlanDraft(title: 'Tickets', start: day, minutes: 600, areaId: 'love'),
        );
      await mac.channel.enable();
      await _until(() => mac.channel.sync.queuedCount == 4);
      final originalPackets = net.queue.keys.toSet();
      advertise(phone, relationships: false);
      mac.channel.resume();
      await _until(
        () =>
            mac.channel.sync.queuedCount == 2 &&
            net.queue.length == 2 &&
            !mac.channel.sync.needsSettlement(phone.id),
      );
      expect(originalPackets.containsAll(net.queue.keys), isTrue);
      await phone.channel.enable();
      await _until(
        () =>
            phone.store.trackerSettings.counter &&
            phone.store.plansBetween(day, day).isNotEmpty &&
            settled(),
      );
      final original = phone.store.plansBetween(day, day).single;
      expect(original.plan.areaId, isNull);
      expect(phone.store.readTracking(day, day), isEmpty);
      expect(mac.trust.supportsRelationships(phone.id), isFalse);
      final socket = net.sockets[mac.id];
      advertise(phone, relationships: true);
      for (final peer in clients) {
        peer.channel.resume();
      }
      await _until(
        () =>
            phone.store.readTracking(day, day)[day]?.count == 3 &&
            phone.store.plansBetween(day, day).single.plan.areaId == 'love' &&
            settled(),
      );
      expect(net.sockets[mac.id], isNot(same(socket)));
      expect(mac.trust.supportsRelationships(phone.id), isTrue);
      expect(mac.trust.supportsAlarms(phone.id), isFalse);
      expect(phone.store.plansBetween(day, day).single.id, original.id);
      expect(phone.store.readTracking(day, day)[day], const TrackDay(count: 3));
      expect(phone.store.trackerSettings.cycle, isFalse);
      phone.store.saveCounter(day, 0);
      await _until(
        () => mac.store.readTracking(day, day)[day]?.count == 0 && settled(),
      );
      expect(mac.store.readTracking(day, day)[day], const TrackDay(flow: 1));
      for (final peer in clients) {
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }),
  );

  test(
    'An upgraded peer receives preferences without re-pairing and retains its local theme',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      bool settled() => clients.every((peer) => peer.settled);
      void advertisePhone({required bool preferences}) => net.advertiseAreas(
        phone,
        goals: true,
        reminders: true,
        alarms: true,
        counter: true,
        relationships: true,
        preferences: preferences,
      );
      net.advertiseAreas(mac, preferences: true);
      advertisePhone(preferences: false);
      const journal = JournalReminder(morning: true);
      mac.store
        ..setJournalReminder(journal, sound: 'system')
        ..setThemeKey('porcelain')
        ..setLanguage('en');
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(() => phone.store.journalReminder == journal && settled());
      expect(mac.trust.supportsPreferences(phone.id), isFalse);
      expect(phone.store.themeKey, isNull);
      expect(phone.store.language, isNull);
      expect(phone.channel.sync.diagnosticCounts.live['preference'], 0);

      final socket = net.sockets[mac.id];
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      advertisePhone(preferences: true);
      phone.channel.resume();
      await _until(
        () =>
            phone.store.themeKey == 'porcelain' &&
            phone.store.language == 'en' &&
            settled(),
      );
      expect(net.sockets[mac.id], isNot(same(socket)));
      expect(mac.trust.supportsPreferences(phone.id), isTrue);
      expect(phone.trust.supportsPreferences(mac.id), isTrue);
      expect(phone.trust.supportsRelationships(mac.id), isFalse);
      expect(phone.channel.sync.diagnosticCounts.live['preference'], 2);

      phone.store
        ..setLocalThemeEnabled(true)
        ..setThemeKey('matcha')
        ..setLanguage('uk');
      await _until(() => mac.store.language == 'uk' && settled());
      expect(mac.store.themeKey, 'porcelain');
      mac.store
        ..setThemeKey('afterglow')
        ..setLanguage('fr');
      await _until(() => phone.store.language == 'fr' && settled());
      expect(phone.store.themeKey, 'matcha');
      phone.store.setLocalThemeEnabled(false);
      expect(phone.store.themeKey, 'afterglow');
      for (final peer in clients) {
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }),
  );

  test(
    'A category chosen before activation filters both directions and reseeds on a live change',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final first = DateTime(2026, 12, 21);
      final second = DateTime(2026, 12, 22);
      const desktopDay = (mood: 4, note: 'Desktop entry');
      const phoneDay = (mood: 3, note: 'Mobile entry');
      final all = SyncCategory.values.toSet();
      final withoutDay = {...all}..remove(SyncCategory.day);
      bool settled() => clients.every((peer) => peer.settled);
      // A stale roster can cause local sealing before the first refresh.
      // Check what reached the relay, including anything the receiver ignored.
      final dayPackets = <String, String>{};
      Set<String> daySenders() =>
          net.changes.map((id) => dayPackets[id]).nonNulls.toSet();
      for (final client in clients) {
        client.trust.onSeal = (_, operation, bytes) {
          if (bytes.first == 0x7b &&
              jsonDecode(utf8.decode(bytes))['kind'] == 'day') {
            dayPackets[operation] = client.id;
          }
        };
      }
      mac.store
        ..save(first, desktopDay)
        ..saveNote(
          title: 'Shared note',
          body: 'Text',
          links: const NoteLinks(),
        );
      phone.store.save(second, phoneDay);
      await phone.channel.setCategories(withoutDay);
      final custom = phone.channel.sync.categoryToken;
      expect(custom, matches(RegExp(r'^v1\.[0-9a-f]{32}$')));
      expect(phone.channel.sync.enabled, isFalse);
      expect(net.sockets, isEmpty);
      await phone.channel.enable();
      await _until(() => net.sockets.containsKey(phone.id));
      expect(net.categoryVersions[phone.id], custom);
      await mac.channel.enable();
      await _until(() => phone.store.notes().isNotEmpty && settled());
      expect(mac.trust.categoriesFor(phone.id), custom);
      expect(phone.trust.categoriesFor(mac.id), 'v1');
      expect(mac.store.readBetween(first, second), {first: desktopDay});
      expect(phone.store.readBetween(first, second), {second: phoneDay});
      expect(daySenders(), isEmpty);
      final socket = net.sockets[phone.id];
      await phone.channel.setCategories({...withoutDay});
      expect(phone.channel.sync.categoryToken, custom);
      expect(net.sockets[phone.id], same(socket));

      await phone.channel.setCategories(all);
      final revised = phone.channel.sync.categoryToken;
      expect(revised, isNot(anyOf('v1', custom)));
      await _until(
        () =>
            mac.trust.categoriesFor(phone.id) == revised &&
            mac.store.readBetween(second, second)[second] == phoneDay &&
            phone.store.readBetween(first, first)[first] == desktopDay &&
            settled(),
      );
      expect(net.sockets[phone.id], isNot(same(socket)));
      expect(daySenders(), {mac.id, phone.id});
      expect(net.attachmentConsent, isEmpty);
      for (final peer in clients) {
        expect(peer.channel.sync.conflicts, isEmpty);
        expect(peer.store.notes(), hasLength(1));
      }
    }),
  );

  test(
    'Changing categories while paused retires an in-flight note on resume without blocking days',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () => net.sockets.length == 2 && clients.every((p) => p.settled),
      );
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      mac.store.saveNote(
        title: 'Queued before change',
        body: 'Private',
        links: const NoteLinks(),
      );
      await _until(
        () => net.queue.length == 1 && mac.channel.sync.queuedCount == 1,
      );
      final old = net.queue.keys.single;
      final day = DateTime(2026, 12, 22);
      const entry = (mood: 3, note: 'After the queued note');
      mac.store.save(day, entry);
      await _until(() => mac.channel.sync.queuedCount == 2);
      final requests = phone.api.rosterRequests;
      await phone.channel.setCategories({SyncCategory.day});
      final token = phone.channel.sync.categoryToken;
      expect(phone.channel.status.value.paused, isTrue);
      expect(phone.api.rosterRequests, requests);
      expect(net.categoryVersions[phone.id], 'v1');
      phone.channel.resume();
      await _until(
        () =>
            mac.trust.categoriesFor(phone.id) == token &&
            phone.store.readBetween(day, day)[day] == entry &&
            clients.every((p) => p.settled),
      );
      expect(net.categoryVersions[phone.id], token);
      expect(phone.channel.sync.categories, {SyncCategory.day});
      expect(phone.channel.status.value.paused, isFalse);
      expect(phone.store.notes(), isEmpty);
      expect(net.outbound, contains(('supersede', old)));
      expect(net.queue, isEmpty);
      expect(net.receipts, isEmpty);
      await phone.channel.setCategories(SyncCategory.values.toSet());
      await _until(
        () => phone.store.notes().isNotEmpty && clients.every((p) => p.settled),
      );
      expect(phone.store.notes().single.title, 'Queued before change');
    }),
  );

  test(
    'Two custom selections exchange their intersection and restore both histories once',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final first = DateTime(2026, 12, 24);
      final second = DateTime(2026, 12, 25);
      const desktopDay = (mood: 4, note: 'Morning');
      const phoneDay = (mood: 3, note: 'Evening');
      final all = SyncCategory.values.toSet();
      bool settled() =>
          clients.every((p) => p.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      for (final peer in clients) {
        net.advertiseAreas(peer, preferences: true);
      }
      await mac.channel.setCategories({...all}..remove(SyncCategory.notes));
      await phone.channel.setCategories({...all}..remove(SyncCategory.day));
      mac.store
        ..setThemeKey('porcelain')
        ..save(first, desktopDay)
        ..saveNote(title: 'Desktop', body: 'First', links: const NoteLinks());
      phone.store
        ..setLanguage('uk')
        ..save(second, phoneDay)
        ..saveNote(title: 'Mobile', body: 'Second', links: const NoteLinks());
      await Future.wait(clients.map((peer) => peer.channel.enable()));
      await _until(
        () =>
            phone.store.themeKey == 'porcelain' &&
            mac.store.language == 'uk' &&
            settled(),
      );
      expect(mac.store.readBetween(first, second), {first: desktopDay});
      expect(phone.store.readBetween(first, second), {second: phoneDay});
      expect(mac.store.notes().single.title, 'Desktop');
      expect(phone.store.notes().single.title, 'Mobile');

      await phone.channel.setCategories(all);
      await _until(
        () =>
            mac.store.readBetween(second, second)[second] == phoneDay &&
            phone.store.readBetween(first, first)[first] == desktopDay &&
            settled(),
      );
      expect(mac.store.notes().single.title, 'Desktop');
      expect(phone.store.notes().single.title, 'Mobile');
      await mac.channel.setCategories(all);
      await _until(
        () => clients.every((p) => p.store.notes().length == 2) && settled(),
      );
      for (final peer in clients) {
        expect(
          peer.store.notes().map((note) => note.title),
          unorderedEquals(['Mobile', 'Desktop']),
        );
        expect(peer.store.readBetween(first, second), {
          first: desktopDay,
          second: phoneDay,
        });
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }),
  );

  test(
    'Changing empty alarms preserves an offline legacy queue and skips unrelated history',
    () => _withPeers(3, (net, clients) async {
      final [phone, mac, tablet] = clients;
      // The offline tablet has not advertised category support.
      net.categoryVersions.remove(tablet.id);
      for (final peer in [phone, mac]) {
        net.advertiseAreas(peer, goals: true, reminders: true, alarms: true);
        await peer.channel.enable();
      }
      await _until(
        () => net.sockets.length == 2 && phone.settled && mac.settled,
      );
      final first = DateTime(2026, 12, 1);
      final last = DateTime(2026, 12, 8);
      for (var i = 0; i < 8; i++) {
        phone.store.save(first.add(Duration(days: i)), (
          mood: 4,
          note: 'Entry $i',
        ));
      }
      bool synced() =>
          phone.channel.sync.pendingFor(mac.id) == 0 &&
          mac.channel.sync.pendingFor(phone.id) == 0 &&
          net.queue.keys.every((op) => op.to == tablet.id) &&
          net.receipts.isEmpty;
      await _until(
        () =>
            mac.store.readBetween(first, last).length == 8 &&
            phone.channel.sync.queuedCount == 8 &&
            mac.channel.sync.queuedCount == 8 &&
            synced(),
      );
      // Both online journals relay their copy to the absent third peer.
      final backlog = Map.of(net.queue);
      expect(backlog, hasLength(16));
      // Packets created before +78 have no category index.
      phone.db.execute('DELETE FROM sync_category_packets');
      final controlPeers = <String>{};
      final dataPeers = <String>{};
      for (final peer in [phone, mac]) {
        peer.trust.onSeal = (id, _, bytes) =>
            (bytes.first == 0x43 ? controlPeers : dataPeers).add(id);
      }
      final all = SyncCategory.values.toSet();
      for (final selection in [
        all.difference({SyncCategory.alarms}),
        all,
      ]) {
        net.outbound.clear();
        controlPeers.clear();
        await phone.channel.setCategories(selection);
        final token = phone.channel.sync.categoryToken;
        await _until(
          () =>
              mac.trust.categoriesFor(phone.id) == token &&
              controlPeers.containsAll([phone.id, mac.id]) &&
              synced(),
        );
        expect(net.queue, backlog);
        // A reconnect may retry an existing operation with its original ID.
        for (final (type, op) in net.outbound) {
          if (op.to != tablet.id) continue;
          expect(type, 'change');
          expect(backlog, contains(op));
        }
        expect(dataPeers, isEmpty);
      }
      await tablet.channel.enable();
      await _until(() => clients.every((p) => p.settled) && net.queue.isEmpty);
      for (final peer in clients) {
        expect(
          peer.store.readBetween(first, last),
          phone.store.readBetween(first, last),
        );
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Disabling plans after a lost queue confirmation withdraws the stale note edit across restart',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      const common = {
        SyncCategory.areas,
        SyncCategory.plans,
        SyncCategory.notes,
      };
      const desktop = {...common, SyncCategory.day};
      const mobile = {...common, SyncCategory.preferences};
      bool settled() =>
          clients.every((peer) => peer.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      await mac.channel.setCategories(desktop);
      await phone.channel.setCategories(mobile);
      final keep = mac.store.saveNote(
        title: 'Keep',
        body: 'Original',
        links: const NoteLinks(),
      );
      final remove = phone.store.saveNote(
        title: 'Remove',
        body: 'Original',
        links: const NoteLinks(),
      );
      await Future.wait(clients.map((peer) => peer.channel.enable()));
      await _until(
        () => clients.every((p) => p.store.notes().length == 2) && settled(),
      );
      final keepOnPhone = phone.store.notes(query: 'Keep').single.id;
      final removeOnMac = mac.store.notes(query: 'Remove').single.id;
      void edit(String body) => mac.store.saveNote(
        id: keep.id,
        title: keep.title,
        body: body,
        links: keep.links,
      );

      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      mac.api.offline = true;
      net.drop = _Drop.queued;
      edit('Interrupted');
      await _until(
        () =>
            net.drop == null &&
            mac.channel.delivery.value == DeliveryState.retrying,
      );
      final old = net.queue.keys.single;
      expect(mac.channel.sync.queuedCount, 0);

      // The relay has the edit, but the sender never saw its confirmation.
      await mac.channel.setCategories({...desktop}..remove(SyncCategory.plans));
      edit('Latest');
      final day = DateTime(2026, 12, 26);
      mac.store
        ..deleteNote(removeOnMac)
        ..save(day, (mood: 4, note: 'Desktop only'))
        ..putArea(_reading);
      mac.api.offline = false;
      await mac.restoreOffline(reopenJournal: true);
      expect(mac.channel.sync.categories, {
        SyncCategory.areas,
        SyncCategory.day,
      });
      await _until(() => net.outbound.contains(('supersede', old)));
      phone.channel.resume();
      await _until(() => phone.has('Reading') && settled());
      expect(net.deliveries, isNot(contains(old.id)));
      expect(phone.store.readBetween(day, day), isEmpty);
      expect(phone.store.noteById(keepOnPhone)?.body, 'Original');
      expect(phone.store.noteById(remove.id), isNotNull);

      await mac.channel.setCategories(desktop);
      await _until(
        () =>
            phone.store.noteById(keepOnPhone)?.body == 'Latest' &&
            phone.store.noteById(remove.id) == null &&
            settled(),
      );
      expect(mac.store.notes().single.id, keep.id);
      expect(phone.store.notes().single.id, keepOnPhone);
      expect(net.deliveries, isNot(contains(old.id)));
      expect(phone.store.readBetween(day, day), isEmpty);
      for (final peer in clients) {
        expect(peer.store.notes().single.body, 'Latest');
        expect(peer.channel.sync.conflicts, isEmpty);
        expect(peer.channel.sync.queuedCount, 0);
      }
    }, persistFirst: true),
  );

  test(
    'Attachments require both opt-ins and disabling journal sync withdraws consent',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 20);
      final bytes = Uint8List.fromList([8, 2, 5]);
      mac.store.saveDay(
        day,
        (mood: 4, note: 'Saved'),
        {},
        attachments: [DayAttachment.create(AttachmentKind.ink, bytes)],
      );
      bool settled() => clients.every((peer) => peer.settled);
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () => phone.store.readBetween(day, day).isNotEmpty && settled(),
      );
      expect(net.attachmentConsent, isEmpty);
      final enabling = mac.channel.setAttachmentsEnabled(true);
      expect(mac.channel.sync.attachmentsEnabled, isTrue);
      await enabling;
      await _until(() => net.attachmentConsent.contains(mac.id) && settled());
      expect(phone.store.readAttachments(day, day), isEmpty);
      expect(mac.trust.supportsAttachments(phone.id), isFalse);
      await phone.channel.setAttachmentsEnabled(true);
      await _until(
        () => phone.store.readAttachments(day, day).isNotEmpty && settled(),
      );
      final copy = phone.store.readAttachments(day, day)[day]!.single;
      expect(phone.store.attachmentBytes(copy), bytes);
      expect(mac.trust.supportsRelationships(phone.id), isFalse);
      expect(mac.trust.supportsAttachments(phone.id), isTrue);
      await phone.channel.disable();
      expect(phone.channel.sync.attachmentsEnabled, isFalse);
      expect(phone.trust.supportsAttachments(mac.id), isFalse);
      await _until(() => !net.attachmentConsent.contains(phone.id));
      await phone.channel.enable();
      await _until(() => net.sockets.containsKey(phone.id) && settled());
      expect(net.attachmentConsent, {mac.id});
      expect(phone.channel.sync.attachmentsEnabled, isFalse);
      expect(phone.store.attachmentBytes(copy), bytes);
    }),
  );

  test(
    'Opting out cancels queued attachment fragments and preserves the saved day',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 20);
      final clip = Uint8List(96 * 1024);
      for (final peer in clients) {
        await peer.channel.enable();
        await peer.channel.setAttachmentsEnabled(true);
      }
      await _until(
        () =>
            clients.every((peer) => peer.settled) &&
            mac.trust.supportsAttachments(phone.id),
      );
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      mac.store.saveDay(
        day,
        (mood: 3, note: 'Keep me'),
        {},
        attachments: [
          DayAttachment.create(AttachmentKind.voice, clip, durationMs: 1800),
        ],
      );
      await _until(() => mac.channel.sync.queuedCount == 4);
      final queued = net.queue.keys.toSet();
      mac.api.offline = true;
      await mac.restoreOffline(reopenJournal: true);
      await _until(() => mac.channel.delivery.value == DeliveryState.retrying);
      expect(mac.trust.supportsAttachments(phone.id), isFalse);
      expect(mac.channel.sync.queuedCount, 4);
      mac.api.offline = false;
      mac.channel.resume();
      await _until(
        () =>
            mac.trust.supportsAttachments(phone.id) &&
            mac.channel.sync.queuedCount == 4 &&
            !mac.channel.sync.needsSettlement(phone.id),
      );
      expect(net.queue.keys.toSet(), queued);
      final disabling = mac.channel.setAttachmentsEnabled(false);
      expect(mac.channel.sync.attachmentsEnabled, isFalse);
      expect(mac.trust.supportsAttachments(phone.id), isFalse);
      await disabling;
      await _until(
        () =>
            net.queue.length == 1 &&
            mac.channel.sync.queuedCount == 1 &&
            !mac.channel.sync.needsSettlement(phone.id),
      );
      expect(
        net.outbound
            .where((event) => event.$1 == 'supersede')
            .map((event) => event.$2),
        unorderedEquals(queued.difference(net.queue.keys.toSet())),
      );
      phone.channel.resume();
      await _until(
        () =>
            phone.store.readBetween(day, day)[day]?.note == 'Keep me' &&
            clients.every((peer) => peer.settled),
      );
      expect(phone.store.readAttachments(day, day), isEmpty);

      mac.api.offline = true;
      await mac.channel.setAttachmentsEnabled(true);
      await _until(() => mac.channel.delivery.value == DeliveryState.retrying);
      await mac.restoreOffline(reopenJournal: true);
      expect(mac.channel.sync.attachmentsEnabled, isTrue);
      expect(mac.trust.supportsAttachments(phone.id), isFalse);
      expect(net.attachmentConsent, {phone.id});
      mac.api.offline = false;
      mac.channel.resume();
      await _until(
        () =>
            phone.store.readAttachments(day, day).isNotEmpty &&
            clients.every((peer) => peer.settled),
      );
      expect(net.attachmentConsent, {mac.id, phone.id});
      final copy = phone.store.readAttachments(day, day)[day]!.single;
      expect(copy.durationMs, 1800);
      expect(phone.store.attachmentBytes(copy), clip);
    }, persistFirst: true),
  );

  test(
    'Mid-transfer opt-out survives restart and lets queued text pass before media resume',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      final day = DateTime(2026, 12, 20);
      final next = DateTime(2026, 12, 21);
      final audio = Uint8List(70000)
        ..first = 13
        ..last = 97;
      const dniDot = [0x44, 0x4e, 0x49, 1, 0, 4, 0, 0, 0, 1, 20, 0, 20, 0];
      final ink = Uint8List.fromList(dniDot);
      bool settled() => clients.every((peer) => peer.settled);
      List<DayAttachment> files(_Peer peer) =>
          peer.store.readAttachments(day, day)[day] ?? [];
      for (final peer in clients) {
        await peer.channel.enable();
        await peer.channel.setAttachmentsEnabled(true);
      }
      await _until(
        () =>
            settled() &&
            mac.trust.supportsAttachments(phone.id) &&
            phone.trust.supportsAttachments(mac.id) &&
            clients.every(
              (p) => p.channel.delivery.value == DeliveryState.online,
            ),
      );

      // Keep the recipient offline after it stores part 1 but loses the ACK.
      phone.api.offline = true;
      net.drop = _Drop.ack;
      mac.store.saveDay(
        day,
        (mood: null, note: ''),
        {},
        attachments: [
          DayAttachment.create(AttachmentKind.voice, audio, durationMs: 1800),
        ],
      );
      await _until(() => net.drop == null && mac.channel.sync.queuedCount == 2);
      final parts = net.queue.keys.toList();
      expect(parts, hasLength(2));
      expect(phone.db.select('SELECT 1 FROM sync_parts'), hasLength(1));
      expect(files(phone), isEmpty);
      mac.store.save(next, (mood: 3, note: 'After the clip'));
      await _until(() => mac.channel.sync.queuedCount == 3);
      mac.channel.pause();
      await _until(() => net.sockets.isEmpty);
      phone.channel.pause();
      await phone.channel.setAttachmentsEnabled(false);
      phone.api.offline = false;
      await phone.restoreOffline(reopenJournal: true);
      expect(phone.channel.sync.attachmentsEnabled, isFalse);
      await _until(() => net.deliveries.contains(parts.last.id));
      expect(net.attachmentConsent, {mac.id});
      expect(net.receipts, contains(parts.first));
      expect(net.queue, contains(parts.last));
      expect(files(phone), isEmpty);

      mac.channel.resume();
      await _until(
        () =>
            phone.store.readBetween(next, next)[next]?.note ==
                'After the clip' &&
            settled(),
      );
      expect(net.outbound, contains(('supersede', parts.last)));
      expect(phone.db.select('SELECT 1 FROM sync_parts'), isEmpty);
      expect(files(phone), isEmpty);
      expect(mac.trust.supportsAttachments(phone.id), isFalse);

      phone.store.saveDay(
        day,
        (mood: null, note: ''),
        {},
        attachments: [DayAttachment.create(AttachmentKind.ink, ink)],
      );
      await phone.channel.setAttachmentsEnabled(true);
      await _until(
        () => clients.every((peer) => files(peer).length == 2) && settled(),
      );
      expect(net.attachmentConsent, {mac.id, phone.id});
      for (final peer in clients) {
        final byKind = {for (final file in files(peer)) file.kind: file};
        final voice = byKind[AttachmentKind.voice]!;
        expect(voice.durationMs, 1800);
        expect(peer.store.attachmentBytes(voice), audio);
        expect(peer.store.attachmentBytes(byKind[AttachmentKind.ink]!), ink);
        expect(peer.channel.sync.conflicts, isEmpty);
      }
      expect(net.queue, isEmpty);
      expect(net.receipts, isEmpty);
    }, persistFirst: true),
  );

  test(
    'Receiver opt-out lets the sender supersede an in-flight attachment before the next edit',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 20);
      final next = DateTime(2026, 12, 21);
      for (final peer in clients) {
        await peer.channel.enable();
        await peer.channel.setAttachmentsEnabled(true);
      }
      await _until(
        () =>
            mac.trust.supportsAttachments(phone.id) &&
            clients.every((peer) => peer.settled),
      );
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));
      mac.store.saveDay(
        day,
        (mood: null, note: ''),
        {},
        attachments: [
          DayAttachment.create(
            AttachmentKind.voice,
            Uint8List(70000),
            durationMs: 1500,
          ),
        ],
      );
      await _until(() => mac.channel.sync.queuedCount == 2);
      final first = net.queue.keys.first;
      mac.store.save(next, (mood: 4, note: 'After the clip'));
      await _until(() => mac.channel.sync.queuedCount == 3);
      mac.channel.pause();
      await _until(() => net.sockets.isEmpty);
      await phone.channel.setAttachmentsEnabled(false);
      phone.channel.resume();
      await _until(() => net.deliveries.contains(first.id));
      expect(net.attachmentConsent.contains(phone.id), isFalse);
      expect(phone.store.readAttachments(day, day), isEmpty);
      mac.channel.resume();
      await _until(
        () =>
            phone.store.readBetween(next, next)[next]?.note ==
                'After the clip' &&
            clients.every((peer) => peer.settled),
      );
      expect(mac.trust.supportsAttachments(phone.id), isFalse);
      expect(phone.store.readAttachments(day, day), isEmpty);
      expect(net.queue, isEmpty);
      expect(net.receipts, isEmpty);
    }),
  );

  test(
    'A private goal withdraws its queued alert and keeps other reminders',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final day = DateTime(2026, 12, 21);
      for (final peer in clients) {
        net.advertiseAreas(peer, goals: true, reminders: true);
      }
      GoalRule rule(String area) => GoalRule(
        name: 'Focus',
        areaId: area,
        target: 2,
        weekdays: 31,
        reminderMinutes: 600,
      );
      final goal = mac.store.saveWeeklyGoal(day, rule('work'));
      const journal = JournalReminder(noon: true);
      mac.store.setJournalReminder(journal, sound: 'silent');
      await mac.channel.enable();
      await _until(() => mac.channel.sync.queuedCount == 4);
      final original = net.queue.keys.toList();

      // The receiver stays offline until the relay has retired the old
      // family packets and accepted only the remaining public reminder.
      mac.store.saveWeeklyGoal(day, rule('love'), id: goal);
      await _until(
        () =>
            mac.channel.sync.queuedCount == 1 &&
            net.queue.length == 1 &&
            !mac.channel.sync.needsSettlement(phone.id),
      );
      expect(original.where(net.queue.containsKey), isEmpty);
      final remaining = net.queue.keys.single;
      await phone.channel.enable();
      await _until(
        () =>
            phone.store.journalReminder == journal &&
            clients.every((peer) => peer.settled),
      );
      expect(net.deliveries, [remaining.id]);
      expect(phone.store.weeklyGoals(day), isEmpty);
      expect(phone.channel.sync.diagnosticCounts.live['goalAlert'], 0);
      expect(mac.store.weeklyGoals(day).single.rule.areaId, 'love');
      expect(net.queue, isEmpty);
    }),
  );

  for (final count in [1, 2]) {
    test(
      'Idle v2 with ${count - 1} peers arms renewal instead of polling',
      () => _withPeers(count, (net, clients) async {
        net.rosterEvents = true;
        final mac = clients.first;
        // Record the actual one-shot timers without advancing the WebSocket
        // heartbeat or the server clock. The grant is valid for one hour.
        final deadlines = <Timer, Duration>{};
        final before = mac.api.rosterRequests;
        await runZoned(
          () => mac.channel.enable(),
          zoneSpecification: ZoneSpecification(
            createTimer: (self, parent, zone, duration, callback) {
              final timer = parent.createTimer(zone, duration, callback);
              if (duration > const Duration(minutes: 30) ||
                  duration == const Duration(seconds: 5)) {
                deadlines[timer] = duration;
              }
              return timer;
            },
          ),
        );
        await _until(
          () =>
              mac.api.rosterRequests >= before + 2 &&
              !mac.channel.status.value.busy &&
              net.sockets.containsKey(mac.id),
        );
        final active = deadlines.entries.where((e) => e.key.isActive);
        expect(active, hasLength(1));
        expect(active.single.value.inMinutes, inInclusiveRange(58, 59));
        final gets = mac.api.rosterRequests;
        mac.store.putArea(_reading);
        if (count == 2) {
          await _until(() => mac.channel.sync.queuedCount == 1);
          expect(net.queue.keys.single.to, clients.last.id);
        } else {
          await Future<void>.delayed(const Duration(milliseconds: 400));
          expect(net.outbound, isEmpty);
        }
        expect(mac.api.rosterRequests, gets);
        mac.channel.pause();
        expect(active, isEmpty);
        await _until(() => net.sockets.isEmpty);
      }),
    );
  }

  test(
    'First-device discovery falls back only when a reconnect loses event support',
    () => _withPeers(1, (net, clients) async {
      final mac = clients.single;
      net.rosterEvents = true;
      final before = mac.api.rosterRequests;
      await mac.channel.enable();
      await _until(
        () =>
            net.rosterRevisions.containsKey(mac.id) &&
            mac.api.rosterRequests >= before + 2 &&
            mac.settled,
      );
      net.rosterEvents = false;
      await net.sockets[mac.id]!.close();
      await _until(
        () =>
            net.upgrades == 2 && net.sockets.containsKey(mac.id) && mac.settled,
        timeout: const Duration(seconds: 3),
      );
      expect(net.rosterRevisions, isEmpty);
      final legacy = mac.api.rosterRequests;
      await _until(
        () => mac.api.rosterRequests > legacy,
        timeout: const Duration(seconds: 7),
      );
      expect(net.upgrades, 2);
      net.rosterEvents = true;
      final restore = mac.api.rosterRequests;
      await net.sockets[mac.id]!.close();
      await _until(
        () =>
            net.rosterRevisions.containsKey(mac.id) &&
            mac.api.rosterRequests >= restore + 2 &&
            mac.settled,
        timeout: const Duration(seconds: 3),
      );
      expect(net.upgrades, 3);
      expect(net.outbound, isEmpty);
    }),
  );

  test(
    'Event delivery drains batches and wakes for a late receipt without a roster GET',
    () => _withPeers(2, (net, clients) async {
      net.rosterEvents = true;
      final [mac, phone] = clients;
      for (final client in clients) {
        await client.channel.enable();
      }
      await _until(
        () => clients.every(
          (c) => c.channel.delivery.value == DeliveryState.online && c.settled,
        ),
      );
      final requests = clients.map((c) => c.api.rosterRequests).toList();
      net.drop = _Drop.receipt;
      mac.store.putArea(_reading);
      await _until(
        () =>
            net.receipts.length == 1 &&
            net.drop == null &&
            mac.channel.sync.queuedCount == 1 &&
            !mac.channel.status.value.busy &&
            phone.has('Reading'),
      );
      final pending = net.receipts.keys.single;
      net._ack(pending);
      await _until(() => net.cleared.contains(pending.id) && mac.settled);
      for (var i = 0; i < 10; i++) {
        phone.store.saveNote(
          title: 'From phone $i',
          body: 'Body',
          links: const NoteLinks(),
        );
      }
      await _until(
        () =>
            mac.store.notes().length == 10 &&
            clients.every((c) => c.settled) &&
            net.receipts.isEmpty,
      );
      expect(net.deliveries.toSet(), hasLength(11));
      expect(net.deliveries, hasLength(11));
      expect(net.upgrades, 2);
      expect(clients.map((c) => c.api.rosterRequests), requests);
    }),
  );

  test(
    'Event clients recover a lost receipt and offline edits after relay restart',
    () => _withPeers(2, (net, clients) async {
      net.rosterEvents = true;
      final [mac, phone] = clients;
      bool online() => clients.every(
        (p) => p.channel.delivery.value == DeliveryState.online && p.settled,
      );
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(online);
      net.drop = _Drop.receipt;
      mac.store.putArea(_reading);
      await _until(
        () =>
            net.drop == null &&
            net.receipts.length == 1 &&
            mac.channel.sync.queuedCount == 1 &&
            phone.has('Reading'),
      );
      final first = net.receipts.keys.single;
      phone.channel.pause();
      await _until(() => !net.sockets.containsKey(phone.id));

      // Restart the relay with only its durable queue and receipts intact.
      mac.api.offline = true;
      net.categoryVersions.clear();
      net.attachmentConsent.clear();
      await net.sockets[mac.id]!.close();
      await _until(
        () =>
            net.sockets.isEmpty &&
            mac.channel.delivery.value == DeliveryState.retrying,
      );
      mac.store.saveNote(
        title: 'Offline edit',
        body: 'From Mac',
        links: const NoteLinks(),
      );
      mac.api.offline = false;
      await _until(
        () =>
            net.cleared.contains(first.id) &&
            net.queue.length == 1 &&
            mac.channel.sync.queuedCount == 1,
      );
      expect(net.deliveries, [first.id]);
      phone.channel.resume();
      await _until(() => phone.store.notes().isNotEmpty && online());
      final note = phone.store.notes().single;
      expect(note.body, 'From Mac');
      phone.store.saveNote(
        id: note.id,
        title: note.title,
        body: 'From phone',
        links: note.links,
      );
      await _until(
        () => mac.store.notes().single.body == 'From phone' && online(),
      );
      expect(net.rosterRevisions, hasLength(2));
      expect(net.deliveries, hasLength(3));
      expect(net.deliveries.toSet(), hasLength(3));
      expect(net.settled, unorderedEquals(net.deliveries));
      expect(net.queue, isEmpty);
      expect(net.receipts, isEmpty);
    }),
  );

  test(
    'A silent v2 peer wakes at packet expiry and replaces it only once',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      net.rosterEvents = true;
      net.retention = const Duration(milliseconds: 1200);
      mac.store.putArea(_reading);
      await mac.channel.enable();
      await _until(() => mac.channel.sync.queuedCount == 1);
      final first = net.queue.keys.single;
      final gets = mac.api.rosterRequests;
      net.retention = const Duration(days: 30);
      await _until(
        () => net.changes.length == 2 && mac.channel.sync.queuedCount == 1,
        timeout: const Duration(seconds: 5),
      );
      final replacement = net.queue.keys.single;
      expect(replacement.id, isNot(first.id));
      expect(net.outbound, [
        ('change', first),
        ('supersede', first),
        ('change', replacement),
      ]);
      expect(mac.api.rosterRequests, gets);
      await phone.channel.enable();
      await _until(() => phone.has('Reading') && mac.settled && phone.settled);
      expect(net.deliveries, [replacement.id]);
    }),
  );

  test(
    'An idle first device renews its session before expiry and resubscribes',
    () => HttpOverrides.runWithHttpOverrides(() async {
      final net = _Network()..rosterEvents = true;
      await net.start();
      addTearDown(net.close);
      final mac = _Peer(net, legacy: false, onDisk: false);
      addTearDown(mac.store.close);
      mac.trust.begin(mac.api.grant(validFor: const Duration(seconds: 62)));
      await mac.trust.registerForAccount();
      mac.open();
      addTearDown(mac.channel.close);
      await mac.channel.enable();
      await _until(() => net.rosterRevisions.containsKey(mac.id));
      expect(mac.renewals, 0);
      await _until(
        () =>
            mac.renewals == 1 &&
            net.upgrades == 2 &&
            net.rosterRevisions.containsKey(mac.id),
        timeout: const Duration(seconds: 4),
      );
      expect(mac.api.rotations, 1);
      expect(net.outbound, isEmpty);
      expect(mac.channel.status.value.issue, isNull);
    }, _Local()),
  );

  test(
    'A lone account discovers its first peer by event before the peer opens a socket',
    () => HttpOverrides.runWithHttpOverrides(() async {
      final net = _Network()..rosterEvents = true;
      await net.start();
      addTearDown(net.close);
      Future<_Peer> join() async {
        final peer = _Peer(net, legacy: false, onDisk: false);
        addTearDown(peer.store.close);
        await peer.trust.registerForAccount();
        peer.open();
        addTearDown(peer.channel.close);
        return peer;
      }

      final phone = await join();
      phone.store.putArea(_reading);
      final before = phone.api.rosterRequests;
      await phone.channel.enable();
      await _until(
        () =>
            net.rosterRevisions[phone.id] == 0 &&
            phone.api.rosterRequests >= before + 2 &&
            !phone.channel.status.value.busy,
        timeout: const Duration(seconds: 4),
      );
      expect(phone.channel.status.value.hasPeers, isFalse);
      expect(net.changes, isEmpty);

      // No recipient exists yet. The first delivery must use the latest
      // local version even when the change did not start a network request.
      phone.store.putArea(_reading.copyWith(name: 'Reading after idle'));
      final mac = await join();
      net.notifyRoster(phone);
      await _until(
        () => phone.channel.sync.queuedCount == 1,
        timeout: const Duration(seconds: 4),
      );
      expect(phone.trust.verifiedPeerIds, [mac.id]);
      expect(net.sockets.keys, [phone.id]);
      expect(net.queue.keys.single.to, mac.id);
      await mac.channel.enable();
      await _until(
        () => mac.has('Reading after idle') && phone.settled && mac.settled,
      );
      expect(mac.has('Reading'), isFalse);
      expect(net.deliveries, hasLength(1));
      expect(phone.channel.status.value.hasPeers, isTrue);
    }, _Local()),
  );

  test(
    'Ready and a skipped roster revision reconcile formats and revocation without polling',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      net.rosterEvents = true;
      mac.store
        ..setLanguage('uk')
        ..createNoteFolder('Work');
      // The advertisement changes after the first GET, before subscription.
      // The recipient stays offline, so presence cannot trigger a refresh.
      final beforeReady = net.holdProfile = Completer<void>();
      try {
        await mac.channel.enable();
        await _until(() => net.profileRequests == 1);
        expect(mac.trust.supportsPreferences(phone.id), isFalse);
        net.advertiseAreas(phone, preferences: true);
      } finally {
        beforeReady.complete();
      }
      await _until(
        () =>
            mac.channel.sync.queuedCount == 1 && !mac.channel.status.value.busy,
        timeout: const Duration(seconds: 4),
      );
      expect(mac.trust.supportsPreferences(phone.id), isTrue);
      expect(mac.trust.supportsNoteFolders(phone.id), isFalse);
      final first = net.queue.keys.single;
      net.advertiseAreas(phone, preferences: true, noteFolders: true);
      net.notifyRoster(mac, skipOne: true);
      await _until(
        () =>
            mac.channel.sync.queuedCount == 2 && !mac.channel.status.value.busy,
        timeout: const Duration(seconds: 4),
      );
      expect(mac.trust.supportsNoteFolders(phone.id), isTrue);
      expect(net.queue.keys, contains(first));
      // A reconnect can retry the same unacknowledged operation.
      expect(net.changes.toSet(), hasLength(2));
      expect(net.queue, hasLength(2));
      final requests = mac.api.rosterRequests;
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(mac.api.rosterRequests, requests);

      net.devices.remove(phone.id);
      net.notifyRoster(mac);
      await _until(
        () =>
            !mac.channel.status.value.hasPeers &&
            mac.channel.sync.pendingFor(phone.id) == 0 &&
            net.rosterRevisions.containsKey(mac.id) &&
            !mac.channel.status.value.busy,
        timeout: const Duration(seconds: 4),
      );
      expect(mac.trust.verifiedPeerIds, isEmpty);
      expect(mac.store.noteFolders().single.name, 'Work');
      mac.channel.pause();
      await _until(() => net.sockets.isEmpty);
    }),
  );

  test(
    'A category hint during an older account GET requires a fresh snapshot',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      net.rosterEvents = true;
      final before = mac.api.rosterRequests;
      await mac.channel.enable();
      await _until(
        () =>
            net.rosterRevisions[mac.id] == 0 &&
            mac.api.rosterRequests >= before + 2 &&
            mac.settled,
      );
      final held = mac.api.holdSnapshot = Completer<void>();
      final older = mac.trust.refreshDevices();
      const token = 'v1.0123456789abcdef0123456789abcdef';
      try {
        await _until(() => mac.api.holdSnapshot == null);
        net.categoryVersions[phone.id] = token;
        net.notifyRoster(mac);
        await _until(() => mac.channel.status.value.busy);
      } finally {
        held.complete();
      }
      await older;
      await _until(
        () =>
            mac.trust.categoriesFor(phone.id) == token &&
            !mac.channel.status.value.busy &&
            net.sockets.containsKey(mac.id),
        timeout: const Duration(seconds: 4),
      );
      expect(net.sockets.keys, [mac.id]);
    }),
  );

  test(
    'Two account sign-ins discover each other and exchange both journals without a code',
    () => HttpOverrides.runWithHttpOverrides(() async {
      final network = _Network();
      await network.start();
      addTearDown(network.close);
      Future<_Peer> join(String title) async {
        final peer = _Peer(network, legacy: false, onDisk: false);
        addTearDown(peer.store.close);
        peer.store.saveNote(
          title: title,
          body: 'Fixture',
          links: const NoteLinks(),
        );
        await peer.trust.registerForAccount();
        peer.open();
        addTearDown(peer.channel.close);
        await peer.channel.enable();
        return peer;
      }

      final phone = await join('Phone');
      await _until(() => !phone.channel.status.value.busy);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(phone.channel.status.value.hasPeers, isFalse);
      final mac = await join('Mac');
      await _until(
        () => [phone, mac].every(
          (p) =>
              p.store.notes().length == 2 &&
              p.channel.sync.pendingCount == 0 &&
              p.channel.sync.settlementCount == 0,
        ),
      );
      expect(phone.trust.verifiedPeerIds, [mac.id]);
      expect(mac.trust.verifiedPeerIds, [phone.id]);
      for (final peer in [phone, mac]) {
        expect(
          peer.store.notes().map((n) => n.title),
          unorderedEquals(['Phone', 'Mac']),
        );
        expect(peer.channel.sync.deliveryStats.lastExchangeAt, isNotNull);
      }
      final edit = mac.store.notes(query: 'Phone').single;
      mac.store.saveNote(
        id: edit.id,
        title: edit.title,
        body: 'Edited on Mac',
        links: const NoteLinks(),
      );
      await _until(
        () =>
            phone.store.notes(query: 'Phone').single.body == 'Edited on Mac' &&
            mac.channel.sync.pendingCount == 0,
      );
      expect(phone.store.notes(), hasLength(2));
    }, _Local()),
  );

  test(
    'An empty third installation receives both journals after resume without duplicates',
    () => HttpOverrides.runWithHttpOverrides(() async {
      final network = _Network();
      await network.start();
      addTearDown(network.close);
      Future<_Peer> join() async {
        final peer = _Peer(network, legacy: false, onDisk: false);
        addTearDown(peer.store.close);
        await peer.trust.registerForAccount();
        peer.open();
        addTearDown(peer.channel.close);
        return peer;
      }

      final phone = await join();
      final mac = await join();
      final day = DateTime(2026, 12, 25);
      const entry = (mood: 4, note: 'Day from phone');
      phone.store.save(day, entry);
      mac.store.saveNote(
        title: 'Mac',
        body: 'Linked note',
        links: NoteLinks(days: [day]),
      );
      await phone.channel.enable();
      await mac.channel.enable();
      await _until(
        () => [phone, mac].every(
          (peer) =>
              peer.store.notes().length == 1 &&
              peer.store.readBetween(day, day)[day] == entry &&
              peer.channel.sync.pendingCount == 0,
        ),
      );
      phone.channel.pause();
      mac.channel.pause();
      final simulator = await join();
      await simulator.channel.enable();
      expect(simulator.channel.sync.pendingCount, 0);
      phone.channel.resume();
      mac.channel.resume();
      final all = [phone, mac, simulator];
      await _until(
        () => all.every(
          (peer) =>
              peer.trust.verifiedPeerIds.length == 2 &&
              peer.store.notes().length == 1 &&
              peer.store.readBetween(day, day)[day] == entry &&
              peer.channel.sync.pendingCount == 0 &&
              peer.channel.sync.settlementCount == 0,
        ),
      );
      for (final peer in all) {
        expect(peer.store.notes().single.links.days, [day]);
        expect(peer.channel.sync.diagnosticCounts.conflicts, 0);
      }
    }, _Local()),
  );

  test(
    'Expiry replaces only the affected peer backlog with the latest offline edit',
    () => _withPeers(3, (net, clients) async {
      final sender = clients.first,
          receiver = clients[1],
          tablet = clients.last;
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => sender.channel.sync.queuedCount == 2);
      sender.store.putArea(_reading.copyWith(name: 'Second'));
      await _until(() => sender.channel.sync.queuedCount == 4);
      sender.channel.pause();
      await _until(() => net.sockets.isEmpty);

      final old = net.queue.keys.where((op) => op.to == receiver.id).toList();
      final unaffected = Map.fromEntries(
        net.queue.entries.where((e) => e.key.to == tablet.id),
      );
      expect(old, hasLength(2));
      sender.expire(old.first);
      sender.store.putArea(_reading.copyWith(name: 'Latest'));
      net.outbound.clear();
      sender.channel.resume();
      await _until(
        () =>
            sender.channel.sync.queuedCount == 4 &&
            sender.channel.sync.pendingFor(receiver.id) == 1,
      );

      final replacement = net.queue.keys.singleWhere(
        (op) => op.to == receiver.id,
      );
      expect(old, isNot(contains(replacement)));
      final frames = net.outbound.where((frame) => frame.$2.to == receiver.id);
      expect(
        frames.take(2),
        unorderedEquals([for (final op in old) ('supersede', op)]),
      );
      expect(frames.skip(2), [('change', replacement)]);
      expect(sender.channel.sync.pendingFor(tablet.id), 3);
      for (final entry in unaffected.entries) {
        expect(net.queue[entry.key], entry.value);
      }
      sender.channel.close();
      await _until(() => net.sockets.isEmpty);
      await receiver.channel.enable();
      await _until(() => receiver.has('Latest'));
      expect(net.deliveries, [replacement.id]);
      expect(receiver.channel.sync.conflicts, isEmpty);
    }, persistFirst: true),
  );

  test(
    'One task merges offline edits and keeps a title choice across restart and lost ACK',
    () => _withPeers(2, (net, clients) async {
      final [phone, mac] = clients;
      final day = DateTime(2026, 12, 21);
      PlanDraft task(String title, int minutes) =>
          PlanDraft(title: title, start: day, minutes: minutes);
      PlanOccurrence current(_Peer peer) =>
          peer.store.plansBetween(day, day).single;
      bool settled() =>
          clients.every((peer) => peer.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      Future<void> disconnectPhone() async {
        phone.channel.pause();
        await _until(() => !net.sockets.containsKey(phone.id));
      }

      final macId = mac.store.addPlan(task('Walk', 540));
      for (final peer in clients) {
        await peer.channel.enable();
      }
      await _until(
        () => phone.store.plansBetween(day, day).isNotEmpty && settled(),
      );
      final phoneId = current(phone).id;

      await disconnectPhone();
      mac.store.updatePlan(current(mac), task('Park', 540), onlyThis: false);
      phone.store.updatePlan(
        current(phone),
        task('Walk', 600),
        onlyThis: false,
      );
      await _until(() => mac.channel.sync.queuedCount == 1);
      phone.channel.resume();
      await _until(
        () =>
            current(mac).plan.minutes == 600 &&
            current(phone).plan.title == 'Park' &&
            settled(),
      );
      for (final peer in clients) {
        final plan = current(peer).plan;
        expect((plan.title, plan.minutes), ('Park', 600));
        expect(peer.channel.sync.conflicts, isEmpty);
      }

      await disconnectPhone();
      mac.store.updatePlan(current(mac), task('Lake', 600), onlyThis: false);
      phone.store.updatePlan(
        current(phone),
        task('Hill', 600),
        onlyThis: false,
      );
      await _until(() => mac.channel.sync.queuedCount == 1);
      await phone.restoreOffline(reopenJournal: true);
      await _until(
        () =>
            clients.every((peer) => peer.channel.sync.conflicts.isNotEmpty) &&
            settled(),
      );
      final conflict = phone.channel.sync.conflicts.single;
      for (final peer in clients) {
        final choice = peer.channel.sync.conflicts.single;
        expect(choice.recordId, conflict.recordId);
        expect((choice.kind, choice.field), ('plan', 'title'));
        expect(
          choice.variants.map((v) => (v.deviceId, v.value)),
          unorderedEquals([(mac.id, 'Lake'), (phone.id, 'Hill')]),
        );
      }

      await disconnectPhone();
      final winner = conflict.variants.singleWhere((v) => v.deviceId == mac.id);
      await phone.channel.sync.resolve(conflict, winner.operationId);
      expect(phone.channel.sync.conflicts, isEmpty);
      expect(current(phone).plan.title, 'Lake');
      expect(mac.channel.sync.conflicts, hasLength(1));
      final before = net.deliveries.length;
      net.drop = _Drop.ack;
      await phone.restoreOffline(reopenJournal: true);
      await _until(() => mac.channel.sync.conflicts.isEmpty && settled());
      final attempts = net.deliveries.skip(before).toList();
      expect(attempts, hasLength(2));
      expect(attempts.first, attempts.last);
      expect(net.settled.where((id) => id == attempts.first), hasLength(1));
      for (final (peer, id) in [(mac, macId), (phone, phoneId)]) {
        final item = current(peer);
        expect(
          (item.id, item.plan.title, item.plan.minutes),
          (id, 'Lake', 600),
        );
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Expiry restores known deletions and protects concurrent offline note edits',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      sender.store.putArea(_reading);
      for (final title in ['Remove', 'Edited']) {
        sender.store.saveNote(
          title: title,
          body: 'Original',
          links: const NoteLinks(),
        );
      }
      await sender.channel.enable();
      await receiver.channel.enable();
      await _until(
        () =>
            receiver.store.notes().length == 2 &&
            receiver.has('Reading') &&
            sender.channel.sync.pendingCount == 0 &&
            sender.channel.sync.settlementCount == 0,
      );
      receiver.channel.pause();
      await _until(() => !net.sockets.containsKey(receiver.id));
      final edit = receiver.store.notes(query: 'Edited').single;
      receiver.store.saveNote(
        id: edit.id,
        title: edit.title,
        body: 'Offline draft',
        links: edit.links,
      );
      for (final note in sender.store.notes()) {
        sender.store.deleteNote(note.id);
      }
      await _until(() => sender.channel.sync.queuedCount == 2);
      final old = net.queue.keys.toList();
      sender.expire(old.first);
      sender.channel.resume();
      // Include the unchanged area as well as both tombstones.
      await _until(() => sender.channel.sync.queuedCount == 3);
      expect(old.where(net.queue.containsKey), isEmpty);
      receiver.channel.resume();
      await _until(
        () => clients.every(
          (c) =>
              c.channel.sync.conflicts.isNotEmpty &&
              c.channel.sync.pendingCount == 0,
        ),
      );
      for (final client in clients) {
        final conflict = client.channel.sync.conflicts.single;
        expect((conflict.kind, conflict.field), ('note', 'deleted'));
        expect(
          conflict.variants.map((v) => (v.deviceId, v.value)),
          unorderedEquals([(sender.id, '1'), (receiver.id, '0')]),
        );
        expect(client.store.notes(query: 'Remove'), isEmpty);
      }
      expect(receiver.store.notes().single.body, 'Offline draft');
      final conflict = sender.channel.sync.conflicts.single;
      final keep = conflict.variants.singleWhere(
        (v) => v.deviceId == receiver.id,
      );
      await sender.channel.sync.resolve(conflict, keep.operationId);
      await _until(
        () => clients.every(
          (c) =>
              c.channel.sync.conflicts.isEmpty &&
              c.channel.sync.pendingCount == 0,
        ),
      );
      for (final client in clients) {
        final note = client.store.notes().single;
        expect((note.title, note.body), ('Edited', 'Offline draft'));
      }
    }, persistFirst: true),
  );

  test(
    'Expiry of an unconfirmed upload retires the old envelope at startup',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      await sender.channel.enable();
      await _until(() => net.sockets.containsKey(sender.id));
      sender.api.offline = true;
      net.drop = _Drop.queued;
      sender.store.putArea(_reading);
      await _until(
        () =>
            net.drop == null &&
            sender.channel.delivery.value == DeliveryState.retrying,
      );
      final old = net.queue.keys.single;
      expect(sender.channel.sync.queuedCount, 0);
      sender.channel.close();
      sender.db.execute('''
        UPDATE sync_pending SET attempt_until = 1
        WHERE queued_until IS NULL AND attempt_until IS NOT NULL
      ''');
      expect(sender.db.updatedRows, 1);

      sender.api.offline = false;
      await sender.restoreOffline(reopenJournal: true);
      await _until(() => sender.channel.sync.queuedCount == 1);
      final replacement = net.queue.keys.single;
      expect(replacement.id, isNot(old.id));
      expect(net.outbound, [
        ('change', old),
        ('supersede', old),
        ('change', replacement),
      ]);
      await receiver.channel.enable();
      await _until(
        () => receiver.has('Reading') && sender.channel.sync.pendingCount == 0,
      );
      expect(net.deliveries, [replacement.id]);
    }, persistFirst: true),
  );

  test(
    'Failed expiry transaction keeps both the original packet and the local edit',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => sender.channel.sync.queuedCount == 1);
      sender.channel.pause();
      await _until(() => net.sockets.isEmpty);
      final old = net.queue.keys.single;
      sender.expire(old);
      sender.store.putArea(_reading.copyWith(name: 'Unsynced edit'));
      sender.db.execute('''
        CREATE TRIGGER interrupt_recovery AFTER DELETE ON sync_pending
        BEGIN SELECT RAISE(ABORT, 'interrupted'); END
      ''');
      await expectLater(
        sender.channel.sync.prepare(),
        throwsA(isA<SqliteException>()),
      );
      expect(
        sender.db
            .select('SELECT operation_id FROM sync_pending')
            .single['operation_id'],
        old.id,
      );
      expect(sender.db.select('SELECT 1 FROM sync_replacements'), isEmpty);
      expect(sender.db.select('SELECT 1 FROM sync_jobs'), isEmpty);
      expect(sender.has('Unsynced edit'), isTrue);

      sender.channel.resume();
      await _until(
        () => sender.channel.delivery.value == DeliveryState.retrying,
      );
      expect(sender.channel.status.value.issue, DeliveryIssue.local);
      sender.db.execute('DROP TRIGGER interrupt_recovery');
      expect(sender.channel.retryNow(), isTrue);
      await _until(() => sender.channel.sync.queuedCount == 1);
      expect(sender.channel.status.value.issue, isNull);
      await receiver.channel.enable();
      await _until(
        () =>
            receiver.has('Unsynced edit') &&
            sender.channel.sync.pendingCount == 0,
      );
      expect(net.deliveries, isNot(contains(old.id)));
    }, persistFirst: true),
  );

  test(
    'Lost superseded survives a journal restart before sending any replacement',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => sender.channel.sync.queuedCount == 1);
      final old = net.queue.keys.single;
      net.outbound.clear();
      sender.expire(old);
      net.drop = _Drop.superseded;
      sender.api.offline = true;
      sender.store.putArea(_reading.copyWith(name: 'Revised'));
      await _until(
        () =>
            net.drop == null &&
            sender.channel.delivery.value == DeliveryState.retrying,
      );
      expect(net.outbound, [('supersede', old)]);
      expect(
        sender.db
            .select('SELECT operation_id FROM sync_replacements')
            .single['operation_id'],
        old.id,
      );
      expect(net.queue, isEmpty);

      sender.api.offline = false;
      await sender.restoreOffline(reopenJournal: true);
      await _until(() => sender.channel.sync.queuedCount == 1);
      final replacement = net.queue.keys.single;
      expect(replacement.id, isNot(old.id));
      expect(net.outbound, [
        ('supersede', old),
        ('supersede', old),
        ('change', replacement),
      ]);
      expect(sender.db.select('SELECT 1 FROM sync_replacements'), isEmpty);
      await receiver.channel.enable();
      await _until(
        () => receiver.has('Revised') && sender.channel.sync.pendingCount == 0,
      );
      expect(net.deliveries, [replacement.id]);
    }, persistFirst: true),
  );

  test(
    'Opening the receiver drains queued changes while the sender is closed',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      final day = DateTime(2027, 1, 2);
      await receiver.channel.enable();
      await _until(() => net.sockets.containsKey(receiver.id));
      receiver.channel.close();
      await _until(() => net.sockets.isEmpty);
      await sender.channel.enable();
      sender.store.addPlan(PlanDraft(title: 'Walk', start: day, minutes: 600));
      await _until(() => sender.channel.sync.queuedCount == 1);
      final operation = net.queue.keys.single.id;
      expect(sender.channel.sync.pendingCount, 1);
      expect(net.deliveries, isEmpty);
      sender.channel.close();
      await _until(() => net.sockets.isEmpty);

      receiver.api.offline = true;
      await receiver.restoreOffline(reopenJournal: true);
      await _until(
        () => receiver.channel.delivery.value == DeliveryState.retrying,
      );
      expect(receiver.store.plansBetween(day, day), isEmpty);
      expect(net.queue, hasLength(1));
      // Restoring connectivity alone must be sufficient.
      receiver.api.offline = false;
      await _until(() => net.receipts.isNotEmpty);
      final task = receiver.store.plansBetween(day, day).single;
      expect((task.plan.title, task.plan.minutes), ('Walk', 600));
      expect(net.changes, [operation]);
      expect(net.queue, isEmpty);
      expect(net.receipts.keys.single.id, operation);
      expect(net.sockets.keys, [receiver.id]);
      receiver.channel.close();
      await _until(() => net.sockets.isEmpty);

      await sender.restoreOffline(reopenJournal: true);
      await _until(() => sender.settled && net.cleared.isNotEmpty);
      // The same operation recovers the receipt without a second delivery.
      expect(net.changes, [operation, operation]);
      expect(net.deliveries, [operation]);
      expect(net.settled, [operation]);
      expect(sender.channel.sync.queuedCount, 0);
      expect(net.receipts, isEmpty);
    }, persistAll: true),
  );

  test(
    'Alternating clients keep task and subtask timers separate after a lost ACK',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final start = DateTime(2026, 12, 27, 9);
      const parentTime = Duration(
        minutes: 1,
        seconds: 16,
        microseconds: 795031,
      );
      const childTime = Duration(seconds: 42);
      final handoff = start.add(parentTime);
      final finish = handoff.add(childTime);
      Future<void> disconnect(_Peer peer) async {
        peer.channel.close();
        await _until(() => net.sockets.isEmpty);
      }

      await phone.channel.enable();
      await _until(() => net.sockets.containsKey(phone.id));
      await disconnect(phone);
      await mac.channel.enable();
      final id = mac.store.addPlan(
        PlanDraft(title: 'Task', start: start, minutes: 540),
      );
      final parent = WorkTarget.plan(id, start);
      mac.store.startWorkTimer(
        parent,
        now: start,
        endsAt: start.add(const Duration(hours: 1)),
        notify: true,
      );
      await _until(() => mac.channel.sync.queuedCount == 2);
      expect(mac.store.pendingWorkTimers(handoff), hasLength(1));
      await disconnect(mac);

      await phone.restoreOffline();
      await _until(() => phone.store.activeWorkTimer(handoff) != null);
      final copy = phone.store.plansBetween(start, start).single;
      expect(phone.store.pendingWorkTimers(handoff), isEmpty);
      phone.store.pauseWorkTimer(WorkTarget.plan(copy.id, start), now: handoff);
      final child = phone.store.addSubtask(copy.id, start, title: 'Child');
      phone.store.startWorkTimer(WorkTarget.subtask(child), now: handoff);
      await _until(() => phone.channel.sync.queuedCount == 3);
      await disconnect(phone);

      final first = net.queue.keys.first.id;
      net.drop = _Drop.ack;
      await mac.restoreOffline(reopenJournal: true);
      await _until(() => mac.settled && net.queue.isEmpty);
      expect(net.deliveries.where((op) => op == first), hasLength(2));
      expect(mac.store.pendingWorkTimers(finish), isEmpty);
      final received = mac.store.subtasks(id, start).single;
      final target = WorkTarget.subtask(received.id);
      expect(mac.store.workTimer(target)!.startedAt, handoff);
      mac.store.pauseWorkTimer(target, now: finish);
      await _until(() => mac.channel.sync.queuedCount == 1);
      await disconnect(mac);

      await phone.restoreOffline();
      await _until(() => phone.settled && net.queue.isEmpty);
      await disconnect(phone);
      await mac.restoreOffline(reopenJournal: true);
      await _until(() => mac.settled && net.receipts.isEmpty);
      for (final peer in clients) {
        final store = peer.store;
        final task = store.plansBetween(start, start).single;
        final item = store.subtasks(task.id, start).single;
        expect(
          store.workTimer(WorkTarget.plan(task.id, start))!.accumulated,
          parentTime,
        );
        expect(
          store.workTimer(WorkTarget.subtask(item.id))!.accumulated,
          childTime,
        );
        expect(store.activeWorkTimer(finish), isNull);
        expect(store.pendingWorkTimers(finish), isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Explicit opt-in replaces the live socket and receives the queued backlog',
    () => _withPeers(2, (net, clients) async {
      final legacy = clients.first, sender = clients.last;
      await _until(() => net.paths[legacy.id] == '/v1/sync');
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => net.queue.length == 1);
      expect(legacy.has('Reading'), isFalse);
      expect(net.deliveries, isEmpty);
      expect(sender.channel.sync.pendingCount, 1);

      net.legacy.remove(legacy.id);
      await legacy.channel.enable();
      await _until(
        () =>
            legacy.has('Reading') &&
            sender.channel.sync.pendingCount == 0 &&
            net.settled.isNotEmpty,
      );
      expect(net.paths[legacy.id], '/v2/sync');
      expect(net.upgrades, 3);
    }, legacyFirst: true),
  );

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
    'Lost queued retries the same ciphertext and delivers once',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      net.drop = _Drop.queued;
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => sender.channel.sync.queuedCount == 1);
      final op = net.queue.keys.single;
      expect(net.changes, [op.id, op.id]);
      expect(net.deliveries, isEmpty);
      expect(sender.channel.sync.pendingCount, 1);
      expect(sender.channel.sync.settlementCount, 0);

      await receiver.channel.enable();
      await _until(
        () =>
            net.cleared.isNotEmpty && sender.channel.sync.settlementCount == 0,
      );
      expect(net.deliveries, [op.id]);
      expect(net.settlementAttempts, [op]);
      expect(net.receipts, isEmpty);
      expect(sender.channel.sync.pendingCount, 0);
      expect(
        receiver.store.listAreas().where((a) => a.name == 'Reading'),
        hasLength(1),
      );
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
      net.drop = _Drop.ack;
      sender.store.putArea(_reading);
      await _until(
        () =>
            receiver.has('Reading') &&
            net.upgrades > 2 &&
            net.settled.isNotEmpty &&
            sender.channel.sync.pendingCount == 0,
      );
      expect(net.deliveries, [net.changes.first, net.changes.first]);
      expect(net.settled, [net.changes.first]);
      expect(net.receipts, isEmpty);
      expect(
        receiver.store.listAreas().where((a) => a.name == 'Reading'),
        hasLength(1),
      );
      receiver.channel.pause();
      await _until(() => net.sockets.length == 1);
      sender.store.putArea(_reading.copyWith(name: 'After pause'));
      await _until(
        () => sender.channel.sync.pendingCount > 0 && net.queue.isNotEmpty,
      );
      receiver.channel.resume();
      await _until(
        () =>
            receiver.has('After pause') &&
            sender.channel.sync.pendingCount == 0,
      );
    }),
  );

  for (final beforeAck in [true, false]) {
    test(
      'Both journals reopen after ${beforeAck ? "a commit before ACK" : "a lost ACK response"}',
      () => _withPeers(2, (net, clients) async {
        final [sender, receiver] = clients;
        final day = DateTime(2027, 1, 2);
        for (final client in clients) {
          await client.channel.enable();
        }
        await _until(
          () => clients.every(
            (c) =>
                c.channel.delivery.value == DeliveryState.online && c.settled,
          ),
        );
        if (beforeAck) {
          // The store notifies synchronously after commit, before saveIncoming
          // returns to the relay client that sends the ACK.
          receiver.channel.sync.incomingRevision.addListener(
            receiver.channel.pause,
          );
        } else {
          net.drop = _Drop.receipt;
        }
        sender.store.addPlan(
          PlanDraft(title: 'Walk', start: day, minutes: 600),
        );
        await _until(
          () =>
              sender.channel.sync.queuedCount == 1 &&
              (beforeAck
                  ? receiver.channel.status.value.paused
                  : net.drop == null),
        );
        final op = net.changes.single;
        final localId = receiver.store.plansBetween(day, day).single.id;
        expect(net.deliveries, [op]);
        expect(net.queue.isNotEmpty, beforeAck);
        expect(net.receipts.isEmpty, beforeAck);
        expect(sender.channel.sync.pendingCount, 1);
        expect(sender.channel.sync.settlementCount, 0);
        sender.channel.close();
        receiver.channel.close();
        await _until(() => net.sockets.isEmpty);

        await receiver.restoreOffline(reopenJournal: true);
        expect(receiver.store.plansBetween(day, day).single.id, localId);
        await _until(
          () => net.sockets.containsKey(receiver.id) && net.receipts.isNotEmpty,
        );
        expect(net.receipts.keys.single.id, op);
        await sender.restoreOffline(reopenJournal: true);
        await _until(
          () => net.cleared.isNotEmpty && clients.every((c) => c.settled),
        );

        expect(net.deliveries, [op, if (beforeAck) op]);
        expect(net.changes, [op, op]);
        expect(net.settled, [op]);
        expect(net.cleared, [op]);
        expect(net.queue, isEmpty);
        expect(net.receipts, isEmpty);
        expect(receiver.channel.sync.incomingRevision.value, 0);
        expect(receiver.store.plansBetween(day, day).single.id, localId);
        for (final client in clients) {
          final task = client.store.plansBetween(day, day).single;
          expect((task.plan.title, task.plan.minutes), ('Walk', 600));
          expect(client.channel.sync.conflicts, isEmpty);
        }
      }, persistAll: true),
    );
  }

  for (final loss in [_Drop.settled, _Drop.cleared]) {
    test(
      'Lost ${loss.name} retries only receipt cleanup with the recipient offline',
      () => _withPeers(2, (net, clients) async {
        final sender = clients.first, receiver = clients.last;
        for (final client in clients) {
          await client.channel.enable();
        }
        await _until(
          () => clients.every(
            (client) => client.channel.delivery.value == DeliveryState.online,
          ),
        );

        // Keep the next authorization offline until the interrupted state is checked.
        sender.api.offline = true;
        net.drop = loss;
        sender.store.putArea(_reading);
        await _until(
          () =>
              net.drop == null &&
              sender.channel.delivery.value == DeliveryState.retrying,
        );
        final op = (from: sender.id, to: receiver.id, id: net.changes.single);
        expect(net.settlementAttempts, [op]);
        expect(net.queue, isEmpty);
        expect(net.receipts.containsKey(op), loss == _Drop.settled);
        expect(net.cleared, isEmpty);
        expect(sender.channel.sync.pendingCount, 0);
        expect(sender.channel.sync.queuedCount, 0);
        expect(sender.channel.sync.settlementCount, 1);
        expect(receiver.has('Reading'), isTrue);
        receiver.channel.close();
        await _until(() => net.sockets.isEmpty);

        sender.api.offline = false;
        if (loss == _Drop.cleared) {
          await sender.restoreOffline(reopenJournal: true);
        }
        await _until(
          () =>
              net.cleared.isNotEmpty &&
              sender.channel.sync.settlementCount == 0,
        );
        expect(net.sockets.keys, [sender.id]);
        if (loss == _Drop.cleared) {
          await receiver.restoreOffline(reopenJournal: true);
          await _until(
            () => clients.every(
              (c) =>
                  c.channel.delivery.value == DeliveryState.online && c.settled,
            ),
          );
        }
        expect(net.settlementAttempts, [op, op]);
        expect(net.settled, [op.id]);
        expect(net.cleared, [op.id]);
        expect(net.receipts, isEmpty);
        expect(net.changes, [op.id]);
        expect(net.deliveries, [op.id]);
        for (final client in clients) {
          expect(
            client.store.listAreas().where((a) => a.name == 'Reading'),
            hasLength(1),
          );
        }
      }, persistAll: loss == _Drop.cleared),
    );
  }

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
    'Network recovery bypasses backoff and delivers the offline edit once',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      final channel = sender.channel;
      sender.api.offline = true;
      sender.store.putArea(_reading);
      await channel.enable();
      await _until(
        () => channel.status.value.issue == DeliveryIssue.connection,
      );
      expect(channel.sync.pendingCount, 1);
      final gate = sender.api.block = Completer<void>();
      sender.api.offline = false;
      channel.networkRestored();
      channel.networkRestored();
      await Future<void>.delayed(Duration.zero);
      expect(channel.status.value.busy, isTrue);
      expect(channel.status.value.retrying, isFalse);
      gate.complete();
      await receiver.channel.enable();
      await _until(
        () => receiver.has('Reading') && sender.settled && receiver.settled,
      );
      expect(net.changes, hasLength(1));
      expect(net.deliveries, net.changes);
      expect(channel.status.value.issue, isNull);
      expect(net.upgrades, 2);
    }),
  );

  test(
    'Manual retry bypasses backoff once and preserves the offline edit',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      final channel = sender.channel;
      sender.api.offline = true;
      sender.store.putArea(_reading);
      await channel.enable();
      await _until(() => channel.delivery.value == DeliveryState.retrying);
      expect(channel.status.value.issue, DeliveryIssue.connection);
      expect(channel.status.value.retrying, isFalse);
      expect(channel.status.value.hasPeers, isTrue);
      expect(channel.sync.pendingCount, 1);
      expect(net.upgrades, 0);

      final check = sender.api.block = Completer<void>();
      sender.api.offline = false;
      expect(channel.retryNow(), isTrue);
      expect(channel.retryNow(), isFalse);
      await _until(() => sender.api.checking || !channel.status.value.retrying);
      expect(sender.api.checking, isTrue);
      expect(channel.status.value.busy, isTrue);
      expect(channel.status.value.retrying, isTrue);
      expect(channel.retryNow(), isFalse);
      expect(channel.sync.pendingCount, 1);
      check.complete();
      await _until(
        () => channel.sync.queuedCount == 1 && !channel.status.value.retrying,
      );
      expect(channel.status.value.issue, isNull);
      expect(net.upgrades, 1);
      expect(net.changes, hasLength(1));
      await receiver.channel.enable();
      await _until(
        () => receiver.has('Reading') && channel.sync.pendingCount == 0,
      );
      expect(net.deliveries, net.changes);
    }),
  );

  test(
    'An idle connection loss queues both sides and recovers without a tap',
    () => _withPeers(2, (net, clients) async {
      final mac = clients.first, phone = clients.last;
      for (final client in clients) {
        await client.channel.enable();
      }
      await _until(
        () => clients.every(
          (client) =>
              client.channel.delivery.value == DeliveryState.online &&
              !client.channel.status.value.busy,
        ),
      );
      final previous = net.sockets[mac.id]!;
      mac.api.offline = true;
      await previous.close();
      await _until(
        () => mac.channel.status.value.issue == DeliveryIssue.connection,
      );
      mac.store.putArea(_reading);
      phone.store.putArea(
        const Area(id: 'writing', name: 'Writing', scale: AreaScale.points),
      );
      await _until(
        () =>
            mac.channel.sync.pendingCount == 1 &&
            phone.channel.sync.queuedCount == 1,
      );
      expect(mac.has('Writing'), isFalse);
      expect(phone.has('Reading'), isFalse);
      expect(net.sockets.keys, [phone.id]);

      mac.api.offline = false;
      await _until(
        () =>
            mac.has('Writing') &&
            phone.has('Reading') &&
            clients.every(
              (client) =>
                  client.channel.sync.pendingCount == 0 &&
                  client.channel.sync.settlementCount == 0 &&
                  client.channel.status.value.issue == null,
            ),
      );
      expect(net.sockets[mac.id], isNot(same(previous)));
      expect(net.upgrades, 3);
      expect(net.deliveries, hasLength(2));
      expect(net.settled, unorderedEquals(net.deliveries));
      expect(net.queue, isEmpty);
      expect(net.receipts, isEmpty);
    }),
  );

  test(
    'A peer reconnect recovers a lost receipt without reopening the sender',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      for (final client in clients) {
        await client.channel.enable();
      }
      await _until(
        () => clients.every(
          (client) => client.channel.delivery.value == DeliveryState.online,
        ),
      );
      final original = net.sockets[sender.id];
      net.drop = _Drop.receipt;
      sender.store.putArea(_reading);
      await _until(
        () =>
            net.drop == null &&
            sender.channel.sync.queuedCount == 1 &&
            !sender.channel.status.value.busy,
      );
      final op = net.receipts.keys.single;
      expect(receiver.has('Reading'), isTrue);
      await net.sockets[receiver.id]!.close();
      await _until(
        () =>
            net.upgrades >= 3 &&
            sender.channel.sync.pendingCount == 0 &&
            sender.channel.sync.settlementCount == 0,
      );
      expect(net.sockets[sender.id], same(original));
      expect(net.upgrades, 3);
      expect(net.changes, [op.id, op.id]);
      expect(net.deliveries, [op.id]);
      expect(net.settled, [op.id]);
      expect(net.receipts, isEmpty);
    }),
  );

  test(
    'Manual retry reopens a stale socket to recover a missed receipt once',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first, receiver = clients.last;
      final channel = sender.channel;
      for (final client in clients) {
        await client.channel.enable();
      }
      await _until(() => channel.delivery.value == DeliveryState.online);
      net.drop = _Drop.receipt;
      sender.store.putArea(_reading);
      await _until(
        () =>
            net.drop == null &&
            channel.sync.queuedCount == 1 &&
            !channel.status.value.busy,
      );
      final op = net.receipts.keys.single;
      expect(receiver.has('Reading'), isTrue);
      expect(net.upgrades, 2);
      expect(channel.retryNow(), isTrue);
      await _until(
        () =>
            channel.sync.pendingCount == 0 &&
            channel.sync.settlementCount == 0 &&
            !channel.status.value.retrying,
      );
      expect(net.upgrades, 3);
      expect(net.changes, [op.id, op.id]);
      expect(net.deliveries, [op.id]);
      expect(net.settled, [op.id]);
      expect(net.receipts, isEmpty);
      expect(channel.status.value.issue, isNull);
    }),
  );

  test(
    'Pausing an in-flight retry prevents a stale connection until resume',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final channel = sender.channel;
      sender.api.offline = true;
      await channel.enable();
      await _until(() => channel.delivery.value == DeliveryState.retrying);
      sender.api.offline = false;
      final check = sender.api.block = Completer<void>();
      expect(channel.retryNow(), isTrue);
      await _until(() => sender.api.checking);
      channel.pause();
      expect(channel.status.value.paused, isTrue);
      expect(channel.status.value.retrying, isFalse);
      expect(channel.retryNow(), isFalse);
      check.complete();
      await _until(() => !sender.api.checking);
      expect(net.upgrades, 0);
      expect(channel.retryNow(), isFalse);
      channel.resume();
      await _until(() => net.sockets.containsKey(sender.id));
      expect(channel.status.value.paused, isFalse);
      expect(channel.status.value.issue, isNull);
      expect(net.upgrades, 1);
    }),
  );

  test(
    'A changed device key is a trust failure and keeps pending edits local',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final here = net.devices[sender.id]!;
      net.devices[sender.id] = TrustDevice(
        id: here.id,
        platform: here.platform,
        publicKey: net.devices[clients.last.id]!.publicKey,
        trusted: true,
      );
      sender.store.putArea(_reading);
      await sender.channel.enable();
      await _until(() => sender.channel.status.value.issue != null);
      expect(sender.channel.status.value.issue, DeliveryIssue.trust);
      expect(sender.channel.status.value.hasPeers, isFalse);
      expect(sender.channel.sync.pendingCount, 1);
      expect(net.upgrades, 0);
    }),
  );

  test(
    'A locked credential vault can be retried after local queue restoration',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      await sender.channel.enable();
      await sender.restoreOffline();
      sender.vault.locked = true;
      await _until(
        () => sender.channel.delivery.value == DeliveryState.retrying,
      );
      expect(sender.channel.status.value.issue, DeliveryIssue.storage);
      expect(sender.api.rotations, 0);
      sender.vault.locked = false;
      expect(sender.channel.retryNow(), isTrue);
      await _until(
        () =>
            net.sockets.containsKey(sender.id) &&
            !sender.channel.status.value.retrying,
      );
      expect(sender.channel.status.value.issue, isNull);
      expect(sender.api.rotations, 1);
    }),
  );

  test(
    'A revised goal counts walks from both peers after restart and keeps its completed week',
    () => _withPeers(2, (net, clients) async {
      final [mac, phone] = clients;
      final monday = DateTime(2026, 12, 7);
      final tuesday = DateTime(2026, 12, 8);
      final wednesday = DateTime(2026, 12, 9);
      final next = DateTime(2026, 12, 14);
      bool settled() =>
          clients.every((peer) => peer.settled) &&
          net.queue.isEmpty &&
          net.receipts.isEmpty;
      void walk(_Peer peer, DateTime day, int minutes) {
        peer.store.saveDay(
          day,
          (mood: null, note: ''),
          {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              walk: true,
              duration: minutes,
            ),
          },
        );
      }

      for (final peer in clients) {
        net.advertiseAreas(peer, goals: true);
        await peer.channel.setCategories({
          SyncCategory.areas,
          SyncCategory.entries,
          SyncCategory.goals,
        });
        await peer.channel.enable();
      }
      final macId = mac.store.saveWeeklyGoal(
        monday,
        const GoalRule(name: 'Walk', areaId: 'sport', target: 3, minimum: 20),
      );
      walk(mac, monday, 25);
      await _until(
        () =>
            phone.store.weeklyGoals(monday).singleOrNull?.minutes == 25 &&
            settled(),
      );
      final phoneId = phone.store.weeklyGoals(monday).single.id;
      phone.store.saveWeeklyGoal(
        monday,
        const GoalRule(name: 'Walk', areaId: 'sport', target: 2, minimum: 30),
        id: phoneId,
      );
      await _until(
        () =>
            mac.store.weeklyGoals(monday).single.rule.minimum == 30 &&
            settled(),
      );
      for (final peer in clients) {
        expect(peer.store.weeklyGoals(monday).single.entries, isEmpty);
        expect(peer.store.goalReward, isNull);
      }

      mac.channel.pause();
      await _until(() => !net.sockets.containsKey(mac.id));
      walk(phone, tuesday, 30);
      walk(mac, wednesday, 45);
      await _until(() => phone.channel.sync.queuedCount > 0);
      for (final peer in clients) {
        expect(peer.store.weeklyGoals(monday).single.complete, isFalse);
      }
      await mac.restoreOffline(reopenJournal: true);
      await _until(
        () =>
            clients.every((peer) => peer.store.goalReward != null) && settled(),
      );
      mac.store.endWeeklyGoal(next, macId);
      await _until(() => phone.store.weeklyGoals(next).isEmpty && settled());
      for (final (peer, id) in [(mac, macId), (phone, phoneId)]) {
        final goal = peer.store.weeklyGoals(monday).single;
        expect(goal.id, id);
        expect(goal.rule.target, 2);
        expect(goal.entries.keys, unorderedEquals([tuesday, wednesday]));
        expect(goal.minutes, 75);
        expect(goal.complete, isTrue);
        expect(peer.store.goalReward, (id: id, monday: monday));
        expect(peer.store.weeklyGoals(next), isEmpty);
        expect(
          peer.store.weeklyGoals(next, includeEnded: true).single.ended,
          isTrue,
        );
        expect(peer.channel.sync.conflicts, isEmpty);
      }
    }, persistFirst: true),
  );

  test(
    'Pause stops preparing a large note between fragments and resume sends it once',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final receiver = clients.last;
      final channel = sender.channel;
      final text = 'Test' * 40000;
      sender.store.saveNote(
        title: 'Draft',
        body: text,
        links: const NoteLinks(),
      );
      var fragments = 0;
      sender.trust.onSeal = (_, _, _) {
        if (++fragments == 1) channel.pause();
      };
      await channel.enable();
      expect(fragments, 1);
      expect(channel.status.value.paused, isTrue);
      expect(channel.sync.pendingCount, 1);
      expect(net.upgrades, 0);
      await receiver.channel.enable();
      channel.resume();
      await _until(
        () =>
            receiver.store.notes().isNotEmpty &&
            sender.settled &&
            receiver.settled,
      );
      expect(receiver.store.notes().single.body, text);
      expect(net.changes, hasLength(fragments - 1));
      expect(net.deliveries, net.changes);
      expect(net.receipts, isEmpty);
    }),
  );

  test(
    'Pause during the profile check prevents the next device request',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final blocker = net.holdProfile = Completer();
      await sender.channel.enable();
      await _until(() => net.profileRequests == 1);
      sender.channel.pause();
      try {
        await _until(
          () => !sender.channel.status.value.busy,
          timeout: const Duration(seconds: 2),
        );
      } finally {
        blocker.complete();
      }
      expect(net.deviceRequests, 0);
      expect(net.upgrades, 0);
      expect(sender.channel.status.value.paused, isTrue);
    }),
  );

  for (final stage in ['upgrade', 'ready']) {
    test(
      'Pause interrupts a blocked $stage and resumes the same pending edit',
      () => _withPeers(2, (net, clients) async {
        final sender = clients.first;
        final receiver = clients.last;
        final channel = sender.channel;
        net.holdUpgrade = stage == 'upgrade';
        net.holdReady = stage == 'ready';
        sender.store.putArea(_reading);
        await channel.enable();
        await _until(
          () => net.holdUpgrade
              ? net.upgrades == 1
              : net.sockets.containsKey(sender.id),
        );
        expect(channel.status.value.busy, isTrue);
        channel.pause();
        await _until(
          () => !channel.status.value.busy && net.sockets.isEmpty,
          timeout: const Duration(seconds: 2),
        );
        expect(channel.status.value.paused, isTrue);
        expect(channel.retryNow(), isFalse);
        expect(channel.sync.pendingCount, 1);
        expect(net.changes, isEmpty);
        net.holdUpgrade = net.holdReady = false;
        await receiver.channel.enable();
        channel.resume();
        await _until(
          () =>
              receiver.has(_reading.name) && sender.settled && receiver.settled,
        );
        expect(net.changes, hasLength(1));
        expect(net.receipts, isEmpty);
        expect(net.queue, isEmpty);
      }),
    );
  }

  test(
    'Disable during ready disconnects without uploading or reconnecting',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final channel = sender.channel;
      sender.store.putArea(_reading);
      net.holdReady = true;
      await channel.enable();
      await _until(() => net.sockets.containsKey(sender.id));
      await channel.disable();
      await _until(
        () => !channel.status.value.busy && net.sockets.isEmpty,
        timeout: const Duration(seconds: 2),
      );
      expect(channel.sync.enabled, isFalse);
      expect(channel.sync.pendingCount, 0);
      expect(channel.delivery.value, DeliveryState.off);
      expect(sender.has(_reading.name), isTrue);
      sender.store.putArea(_reading.copyWith(name: 'Offline'));
      channel.resume();
      expect(channel.retryNow(), isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(net.upgrades, 1);
      expect(net.changes, isEmpty);
      expect(net.sockets, isEmpty);
    }),
  );

  test(
    'Closing a manual connection before ready releases the socket for a new channel',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      final receiver = clients.last;
      net.legacy.add(sender.id);
      net.holdReady = true;
      final cancelled = expectLater(
        sender.channel.connect(receiver.id),
        throwsStateError,
      );
      await _until(() => net.sockets.containsKey(sender.id));
      sender.channel.close();
      await _until(
        () => net.sockets.isEmpty,
        timeout: const Duration(seconds: 2),
      );
      await cancelled;
      net.holdReady = false;
      sender.open();
      final relay = await sender.channel.connect(receiver.id);
      expect(relay.connected, isTrue);
      expect(net.upgrades, 2);
      expect(net.changes, isEmpty);
    }),
  );

  test(
    'Disabled, revoked and detached sessions cannot open a stale connection',
    () => _withPeers(2, (net, clients) async {
      final sender = clients.first;
      expect(sender.channel.retryNow(), isFalse);
      sender.api.block = Completer();
      await sender.channel.enable();
      await _until(() => sender.api.checking);
      expect(sender.channel.status.value.busy, isTrue);
      expect(sender.channel.status.value.retrying, isFalse);
      expect(sender.channel.retryNow(), isFalse);
      await sender.channel.disable();
      expect(sender.channel.retryNow(), isFalse);
      sender.api.block!.complete();
      await _until(() => !sender.api.checking);
      expect(net.upgrades, 0);
      expect(sender.channel.delivery.value, DeliveryState.off);
      sender.api.revoked = true;
      await sender.channel.enable();
      await _until(
        () => sender.channel.delivery.value == DeliveryState.unauthorized,
      );
      expect(sender.channel.status.value.issue, DeliveryIssue.session);
      expect(sender.channel.retryNow(), isFalse);
      expect(net.upgrades, 0);
      sender.channel.close();
      expect(sender.channel.retryNow(), isFalse);
      sender.store.putArea(_reading);
      expect(net.changes, isEmpty);
    }),
  );
}
