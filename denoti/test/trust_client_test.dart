import 'dart:convert';
import 'dart:io';

import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_traffic.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _profile = '00b00e0f-2ca3-4020-842e-d70bf16de127';
const _phone = '06435020-8e10-4a2b-8fdf-5435ded4142c';
const _mac = '5ebda94e-e5e0-450f-a782-e0d9b8760b58';
const _session = '62063049-af13-4b40-9160-5eab4e951c2a';
const _phoneKey = '-6Q2tMinjhlzlbhqwdHHnar3l31F2pclpd8IcbcfHhQ';
const _macKey = '_vSnTAMzZUXdUfF2dzrtIzBChiZl_jY6eeZ1jWmPug8';
const _device = {
  'id': _mac,
  'platform': 'macos',
  'publicKey': _macKey,
  'trusted': false,
};
String _opaque(int byte) =>
    base64Url.encode(List.filled(32, byte)).replaceAll('=', '');
final _token = _opaque(1);
final _refresh = _opaque(2);
TrustDevice _peer(String id, String key) =>
    TrustDevice(id: id, platform: 'macos', publicKey: key, trusted: true);

class _Loopback extends HttpOverrides {}

class _Service {
  _Service(Uri origin)
    : api = TrustClient(origin: origin, allowInsecureLoopback: true);
  final TrustClient api;
  int status = 200;
  Object? response;
  final calls =
      <
        ({
          String method,
          String url,
          String? auth,
          String? features,
          String? account,
          String? areaEntries,
          String? goals,
          String? reminders,
          String? alarms,
          String? counter,
          String? relationships,
          String? preferences,
          String? holidayPreferences,
          String? statsPreferences,
          String? screenTime,
          String? healthDays,
          String? workoutSessions,
          String? healthDiscovery,
          String? noteFolders,
          String? noteSort,
          String? noteFolderColors,
          String? categories,
          String? attachments,
          Object? body,
        })
      >[];
  Future<void> handle(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    calls.add((
      method: request.method,
      url: request.uri.toString(),
      auth: request.headers.value('authorization'),
      features: request.headers.value('X-Denoti-Sync-Features'),
      account: request.headers.value('X-Denoti-Account-Sync'),
      areaEntries: request.headers.value('X-Denoti-Area-Entries'),
      goals: request.headers.value('X-Denoti-Goals'),
      reminders: request.headers.value('X-Denoti-Reminders'),
      alarms: request.headers.value('X-Denoti-Alarms'),
      counter: request.headers.value('X-Denoti-Counter'),
      relationships: request.headers.value('X-Denoti-Relationships'),
      preferences: request.headers.value('X-Denoti-Preferences'),
      holidayPreferences: request.headers.value('X-Denoti-Holiday-Preferences'),
      statsPreferences: request.headers.value('X-Denoti-Stats-Preferences'),
      screenTime: request.headers.value('X-Denoti-Screen-Time'),
      healthDays: request.headers.value('X-Denoti-Health-Days'),
      workoutSessions: request.headers.value('X-Denoti-Workout-Sessions'),
      healthDiscovery: request.headers.value('X-Denoti-Health-Discovery'),
      noteFolders: request.headers.value('X-Denoti-Note-Folders'),
      noteSort: request.headers.value('X-Denoti-Note-Sort'),
      noteFolderColors: request.headers.value('X-Denoti-Note-Folder-Colors'),
      categories: request.headers.value('X-Denoti-Categories'),
      attachments: request.headers.value('X-Denoti-Attachments'),
      body: body.isEmpty ? null : jsonDecode(body),
    ));
    final out = request.response..statusCode = status;
    if (status == 307) out.headers.set('location', '/unexpected');
    if (status != 204) out.write(jsonEncode(response));
    await out.close();
  }
}

void _httpTest(String name, Future<void> Function(_Service) run) {
  test(name, () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final service = _Service(Uri.parse('http://127.0.0.1:${server.port}'));
    server.listen(service.handle);
    await HttpOverrides.runWithHttpOverrides(() => run(service), _Loopback());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'X25519 and HKDF agree with an independent Web Crypto test vector',
    () async {
      final a = await DeviceKeys.restore(
        'UF-a9sZDgn4khflagRo-X1-MQOILEPvoO9E4XE_I-2M',
      );
      final b = await DeviceKeys.restore(
        'sDNcUVEwt_b6KINeNuRyPmewsTip-SY6k1lSgW-HQmk',
      );
      expect(a.publicKey, _phoneKey);
      expect(b.publicKey, _macKey);
      final left = await a.pair(_profile, _phone, _peer(_mac, b.publicKey));
      final right = await b.pair(_profile, _mac, _peer(_phone, a.publicKey));
      expect(right.code, left.code);
      expect(right.pairKey, left.pairKey);
      expect(left.code, '980003473287');
      expect(
        base64Url.encode(left.pairKey),
        '9KMVnHb6KlxeIZxR8cDfOcQiQGz_LXAH-okaRoGQX6w=',
      );
    },
  );

  test(
    'Pair keys bind profile, device IDs and public keys across restarts',
    () async {
      final a = await DeviceKeys.generate();
      final b = await DeviceKeys.generate();
      final mac = _peer(_mac, b.publicKey);
      final restored = await DeviceKeys.restore(a.seed);
      final original = await restored.pair(_profile, _phone, mac);
      final reverse = await b.pair(_profile, _mac, _peer(_phone, a.publicKey));
      expect(original.pairKey, reverse.pairKey);
      expect(original.code, reverse.code);
      expect(original.code, matches(RegExp(r'^[0-9]{12}$')));
      for (final other in [
        await a.pair(_session, _phone, mac),
        await a.pair(_profile, _session, mac),
        await a.pair(_profile, _phone, _peer(_session, b.publicKey)),
        await a.pair(_profile, _phone, _peer(_mac, _macKey)),
      ]) {
        expect(other.pairKey, isNot(original.pairKey));
      }
    },
  );

  test(
    'Rejects self pairing, malformed keys and all-zero shared secrets',
    () async {
      final key = await DeviceKeys.generate();
      for (final seed in [_opaque(0), 'malformed', 'B' * 43]) {
        await expectLater(
          DeviceKeys.restore(seed),
          throwsA(AuthFailure.invalid),
        );
      }
      final lowOrder = base64Url
          .encode([1, ...List.filled(31, 0)])
          .replaceAll('=', '');
      for (final peer in [
        _peer(_phone, _macKey),
        _peer(_mac, key.publicKey),
        _peer('bad', _macKey),
        _peer(_mac, ''),
        _peer(_mac, _opaque(0)),
        _peer(_mac, _opaque(255)),
        _peer(_mac, lowOrder),
      ]) {
        await expectLater(
          key.pair(_profile, _phone, peer),
          throwsA(AuthFailure.invalid),
        );
      }
    },
  );

  test(
    'Vault preserves the raw record, limits UTF-8 and fails closed on lock',
    () async {
      const channel = MethodChannel('app.denoti.journal/device_vault');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      const vault = DeviceVault();
      String? data;
      var locked = false;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (locked) {
          throw PlatformException(code: 'unavailable', message: 'sensitive');
        }
        switch (call.method) {
          case 'read':
            expect(call.arguments, isNull);
            return data;
          case 'write':
            data = call.arguments as String;
            return null;
          case 'clear':
            expect(call.arguments, isNull);
            data = null;
            return null;
          default:
            throw MissingPluginException();
        }
      });
      expect(await vault.read(), isNull);
      final value = 'Ж' * 32768;
      await vault.write(value);
      expect(await vault.read(), value);
      await expectLater(vault.write('${value}x'), throwsA(AuthFailure.invalid));
      locked = true;
      await expectLater(vault.read(), throwsA(AuthFailure.unavailable));
      await expectLater(vault.clear(), throwsA(AuthFailure.unavailable));
      expect(data, value);
      locked = false;
      await vault.clear();
      await vault.clear();
      expect(await vault.read(), isNull);
      data = '';
      await expectLater(vault.read(), throwsA(AuthFailure.invalid));
    },
  );

  test('Service must be an HTTPS origin or an explicitly enabled loopback', () {
    for (final url in [
      'http://127.0.0.1',
      'https://example.org/path',
      'http://example.org',
      'https://u:p@example.org',
      'https://example.org#token',
      'https://example.org?search=1',
    ]) {
      expect(() => TrustClient(origin: Uri.parse(url)), throwsArgumentError);
    }
    expect(
      () => TrustClient(
        origin: Uri.parse('http://example.org'),
        allowInsecureLoopback: true,
      ),
      throwsArgumentError,
    );
  });

  _httpTest('Traffic diagnostics count only roster GET attempts', (s) async {
    final before = SyncTraffic.rosterGets.count;
    s.response = {
      'devices': [_device],
    };
    await s.api.devices(_token);
    s.status = 204;
    await s.api.enroll(_token, _phoneKey);
    expect(SyncTraffic.rosterGets.count - before, SyncTraffic.enabled ? 1 : 0);
  });

  _httpTest('Trust API only sends public metadata on enroll and approve', (
    s,
  ) async {
    s.response = {
      'devices': [_device],
    };
    final peer = (await s.api.devices(_token)).single;
    expect(peer.publicKey, _macKey);
    expect(peer.trusted, isFalse);
    expect(peer.appRules, isFalse);
    expect(peer.areaEntries, isFalse);
    expect(peer.goals, isFalse);
    expect(peer.reminders, isFalse);
    expect(peer.alarms, isFalse);
    expect(peer.counter, isFalse);
    expect(peer.relationships, isFalse);
    expect(peer.preferences, isFalse);
    expect(peer.screenTime, isFalse);
    expect(peer.healthDays, isFalse);
    expect(peer.workoutSessions, isFalse);
    expect(peer.holidayPreferences, isFalse);
    expect(peer.noteFolders, isFalse);
    expect(peer.noteSort, isFalse);
    expect(peer.noteFolderColors, isFalse);
    expect(peer.categories, isNull);
    expect(peer.attachments, isFalse);
    s.status = 204;
    await s.api.enroll(_token, _phoneKey);
    await s.api.approve(_token, peer);
    await s.api.revoke(_token, _mac);
    await s.api.deleteProfile(_token);
    expect(s.calls.map((c) => c.auth), everyElement('Bearer $_token'));
    expect(s.calls.first.features, 'app-rules-v1');
    expect(s.calls.first.areaEntries, 'v1');
    expect(s.calls.first.goals, 'v1');
    expect(s.calls.first.reminders, 'v1');
    expect(s.calls.first.alarms, 'v1');
    expect(s.calls.first.counter, 'v1');
    expect(s.calls.first.relationships, 'v1');
    expect(s.calls.first.preferences, 'v1');
    expect(s.calls.first.holidayPreferences, 'v1');
    expect(s.calls.first.statsPreferences, 'v1');
    expect(s.calls.first.screenTime, 'v1');
    expect(s.calls.first.healthDays, 'v1');
    expect(s.calls.first.workoutSessions, 'v1');
    expect(s.calls.first.healthDiscovery, 'v1');
    expect(s.calls.skip(1).map((c) => c.healthDiscovery), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.healthDays), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.workoutSessions), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.screenTime), everyElement(isNull));
    expect(s.calls.first.noteFolders, 'v1');
    expect(s.calls.skip(1).map((c) => c.noteFolders), everyElement(isNull));
    expect(s.calls.first.noteSort, 'v1');
    expect(s.calls.skip(1).map((c) => c.noteSort), everyElement(isNull));
    expect(s.calls.first.noteFolderColors, 'v1');
    expect(
      s.calls.skip(1).map((c) => c.noteFolderColors),
      everyElement(isNull),
    );
    expect(s.calls.first.categories, 'v1');
    expect(s.calls.map((c) => c.attachments), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.preferences), everyElement(isNull));
    expect(
      s.calls.skip(1).map((c) => c.holidayPreferences),
      everyElement(isNull),
    );
    expect(s.calls.skip(1).map((c) => c.categories), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.relationships), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.counter), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.alarms), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.reminders), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.goals), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.areaEntries), everyElement(isNull));
    expect(s.calls.skip(1).map((c) => c.features), everyElement(isNull));
    expect(s.calls.map((c) => '${c.method} ${c.url}'), [
      'GET /v1/trust',
      'POST /v1/trust',
      'POST /v1/trust/approve',
      'DELETE /v1/trust/$_mac',
      'DELETE /v1/me',
    ]);
    expect(s.calls.map((c) => c.body), [
      null,
      {'publicKey': _phoneKey},
      {'deviceId': _mac, 'publicKey': _macKey},
      null,
      null,
    ]);
  });

  _httpTest(
    'Account registration sends only the local public key and opts into discovery',
    (s) async {
      s.status = 204;
      await s.api.enrollAccount(_token, _phoneKey);
      expect(s.calls.single.url, '/v1/trust/account');
      expect(s.calls.single.method, 'POST');
      expect(s.calls.single.auth, 'Bearer $_token');
      expect(s.calls.single.body, {'publicKey': _phoneKey});
      s.status = 200;
      s.response = {
        'devices': [
          {..._device, 'trusted': true, 'appRules': true, 'accountSync': true},
        ],
      };
      expect((await s.api.devices(_token)).single.accountSync, isTrue);
      expect(s.calls.last.account, 'v1');
      expect(s.calls.last.features, 'app-rules-v1');
    },
  );

  _httpTest('Only opaque category versions can cross the trust boundary', (
    s,
  ) async {
    const own = 'v1.0123456789abcdef0123456789abcdef';
    const remote = 'v1.fedcba9876543210fedcba9876543210';
    final peer = {..._device, 'trusted': true};
    for (final version in [null, 'v1', remote]) {
      s.response = {
        'devices': [
          {...peer, 'categories': ?version},
        ],
      };
      final device = (await s.api.devices(_token, categories: own)).single;
      expect(device.categories, version);
      expect(device.preferences, isFalse);
      expect(s.calls.last.categories, own);
      expect(s.calls.last.attachments, isNull);
      expect(s.calls.last.url, '/v1/trust');
      expect(s.calls.last.body, isNull);
    }
    final bad = [
      '',
      'notes,alarms',
      'v2',
      'v1.',
      'v1.${'f' * 31}',
      'v1.${'f' * 33}',
      'v1.${'F' * 32}',
      'v1.${'g' * 32}',
      'v1\n',
    ];
    final requests = s.calls.length;
    for (final version in bad) {
      await expectLater(
        s.api.devices(_token, categories: version),
        throwsA(AuthFailure.invalid),
      );
    }
    expect(s.calls, hasLength(requests));
    for (final invalid in [
      {..._device, 'categories': 'v1'},
      {..._device, 'categories': remote},
      for (final value in [
        true,
        1,
        null,
        ['notes'],
        ...bad,
      ])
        {...peer, 'categories': value},
      {...peer, 'categories': remote, 'selection': 'day'},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Folder support is optional and requires trust', (s) async {
    final peer = {..._device, 'trusted': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'noteFolders': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.noteFolders, support == true);
      expect(s.calls.last.noteFolders, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'noteFolders': true},
      for (final value in [1, null, 'true']) {...peer, 'noteFolders': value},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Note sorting requires a trusted folder-capable device', (s) async {
    final peer = {..._device, 'trusted': true, 'noteFolders': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'noteSort': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.noteFolders, isTrue);
      expect(device.noteSort, support == true);
      expect(s.calls.last.noteSort, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'trusted': true, 'noteSort': true},
      {...peer, 'noteFolders': false, 'noteSort': true},
      {...peer, 'trusted': false, 'noteSort': true},
      for (final value in [1, null, 'manual']) {...peer, 'noteSort': value},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Folder colors require trusted folders, independently of sorting', (
    s,
  ) async {
    final peer = {..._device, 'trusted': true, 'noteFolders': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'noteFolderColors': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.noteFolderColors, support == true);
      expect(device.noteSort, isFalse);
      expect(s.calls.last.noteFolderColors, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'trusted': true, 'noteFolderColors': true},
      {...peer, 'noteFolders': false, 'noteFolderColors': true},
      {...peer, 'trusted': false, 'noteFolderColors': true},
      {...peer, 'noteFolderColors': true, 'color': 1},
      for (final value in [2, null, 'blue'])
        {...peer, 'noteFolderColors': value},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Preferences are independent and limited to trusted devices', (
    s,
  ) async {
    final peer = {..._device, 'trusted': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'preferences': ?support},
        ],
      };
      for (final attachments in [false, true]) {
        final device = (await s.api.devices(
          _token,
          attachments: attachments,
        )).single;
        expect(device.preferences, support == true);
        expect(device.relationships, isFalse);
        expect(device.attachments, isFalse);
        expect(s.calls.last.preferences, 'v1');
        expect(s.calls.last.body, isNull);
      }
    }
    for (final invalid in [
      {..._device, 'preferences': true},
      for (final value in [1, null, 'true']) {...peer, 'preferences': value},
      {...peer, 'preferences': true, 'language': 'en'},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Holiday preferences require a trusted preferences peer', (
    s,
  ) async {
    final peer = {..._device, 'trusted': true, 'preferences': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'holidayPreferences': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.preferences, isTrue);
      expect(device.holidayPreferences, support == true);
      expect(s.calls.last.preferences, 'v1');
      expect(s.calls.last.holidayPreferences, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'preferences': true, 'holidayPreferences': true},
      {..._device, 'trusted': true, 'holidayPreferences': false},
      {..._device, 'trusted': true, 'holidayPreferences': true},
      {...peer, 'preferences': false, 'holidayPreferences': true},
      for (final value in [1, null, 'true'])
        {...peer, 'holidayPreferences': value},
      {...peer, 'holidayPreferences': true, 'holidayRegion': 'UA'},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Screen time negotiates only a trusted format capability', (
    s,
  ) async {
    final peer = {..._device, 'trusted': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'screenTime': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.screenTime, support == true);
      expect(device.preferences, isFalse);
      expect(device.appRules, isFalse);
      expect(s.calls.last.screenTime, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'screenTime': true},
      for (final value in [1, null, 'true']) {...peer, 'screenTime': value},
      {...peer, 'screenTime': true, 'seconds': 123},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Health summaries require a trusted area entries peer', (s) async {
    final peer = {..._device, 'trusted': true, 'areaEntries': true};
    final deadline = DateTime.utc(2027, 1, 31).millisecondsSinceEpoch;
    final unknown = {
      ...peer,
      'areaEntries': false,
      'healthDays': false,
      'healthSupportUntil': 0,
    };
    for (final entry in [
      unknown,
      {...peer, 'healthDays': true, 'healthSupportUntil': deadline},
    ]) {
      s.response = {
        'devices': [entry],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.healthSupportUntil, entry['healthSupportUntil']);
    }
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'healthDays': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.healthDays, support == true);
      expect(device.workoutSessions, isFalse);
      s.response = {
        'devices': [
          {...peer, 'healthDays': true, 'workoutSessions': ?support},
        ],
      };
      expect(
        (await s.api.devices(_token)).single.workoutSessions,
        support == true,
      );
      expect(s.calls.last.areaEntries, 'v1');
      expect(s.calls.last.healthDays, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'areaEntries': true, 'healthDays': true},
      {..._device, 'trusted': true, 'healthDays': false},
      {...peer, 'areaEntries': false, 'healthDays': true},
      for (final value in [1, null, 'true']) {...peer, 'healthDays': value},
      {...peer, 'healthDays': true, 'sleep': 420},
      {...peer, 'workoutSessions': false},
      {...unknown, 'trusted': false},
      {...unknown, 'areaEntries': true},
      {...unknown, 'healthSupportUntil': deadline},
      {...peer, 'healthSupportUntil': 0},
      for (final value in [null, 'true', 0, 1234, -1])
        {...peer, 'healthDays': true, 'healthSupportUntil': value},
      {...peer, 'healthDays': false, 'workoutSessions': true},
      {...peer, 'healthDays': true, 'workoutSessions': 1},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Statistics cards require a trusted preferences peer', (s) async {
    final peer = {..._device, 'trusted': true, 'preferences': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'statsPreferences': ?support},
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.preferences, isTrue);
      expect(device.statsPreferences, support == true);
      expect(s.calls.last.preferences, 'v1');
      expect(s.calls.last.statsPreferences, 'v1');
      expect(s.calls.last.body, isNull);
    }
    for (final invalid in [
      {..._device, 'preferences': true, 'statsPreferences': true},
      {..._device, 'trusted': true, 'statsPreferences': false},
      {..._device, 'trusted': true, 'statsPreferences': true},
      {...peer, 'preferences': false, 'statsPreferences': true},
      for (final value in [1, null, 'true'])
        {...peer, 'statsPreferences': value},
      {...peer, 'statsPreferences': true, 'metrics': 'timer'},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest('Attachments require independent opt-in on each roster request', (
    s,
  ) async {
    final peer = {..._device, 'trusted': true};
    for (final support in [true, false, null]) {
      s.response = {
        'devices': [
          {...peer, 'attachments': ?support},
        ],
      };
      final device = (await s.api.devices(_token, attachments: true)).single;
      expect(device.attachments, support == true);
      expect(device.relationships, isFalse);
      expect(s.calls.last.attachments, 'v1');
      expect((await s.api.devices(_token)).single.attachments, isFalse);
      expect(s.calls.last.attachments, isNull);
    }
    for (final invalid in [
      {..._device, 'attachments': true},
      for (final value in [1, null, 'true']) {...peer, 'attachments': value},
      {...peer, 'attachments': true, 'filename': 'voice.m4a'},
    ]) {
      s.response = {
        'devices': [invalid],
      };
      await expectLater(
        s.api.devices(_token, attachments: true),
        throwsA(AuthFailure.invalid),
      );
    }
  });

  _httpTest('Trust roster accepts only explicitly advertised capabilities', (
    s,
  ) async {
    const compatible = {
      'trusted': true,
      'areaEntries': true,
      'goals': true,
      'reminders': true,
    };
    for (final value in [true, false]) {
      s.response = {
        'devices': [
          {..._device, 'appRules': value},
        ],
      };
      expect((await s.api.devices(_token)).single.appRules, value);
      s.response = {
        'devices': [
          {
            ..._device,
            'trusted': true,
            'appRules': !value,
            'accountSync': true,
            'areaEntries': value,
          },
        ],
      };
      final device = (await s.api.devices(_token)).single;
      expect(device.areaEntries, value);
      expect(device.goals, isFalse);
      expect(device.appRules, !value);
      expect(device.accountSync, isTrue);
      s.response = {
        'devices': [
          {..._device, 'trusted': true, 'areaEntries': true, 'goals': value},
        ],
      };
      final previous = (await s.api.devices(_token)).single;
      expect(previous.goals, value);
      expect(previous.reminders, isFalse);
      s.response = {
        'devices': [
          {..._device, ...compatible, 'reminders': value},
        ],
      };
      final legacy = (await s.api.devices(_token)).single;
      expect(legacy.reminders, value);
      expect(legacy.alarms, isFalse);
      expect(legacy.counter, isFalse);
      s.response = {
        'devices': [
          {..._device, ...compatible, 'alarms': value},
        ],
      };
      final alarmDevice = (await s.api.devices(_token)).single;
      expect(alarmDevice.alarms, value);
      expect(alarmDevice.counter, isFalse);
      for (final alarms in [null, true, false]) {
        s.response = {
          'devices': [
            {..._device, ...compatible, 'counter': value, 'alarms': ?alarms},
          ],
        };
        final peer = (await s.api.devices(_token)).single;
        expect(peer.counter, value);
        expect(peer.alarms, alarms ?? false);
        expect(peer.relationships, isFalse);
        s.response = {
          'devices': [
            {
              ..._device,
              ...compatible,
              'counter': true,
              'alarms': ?alarms,
              'relationships': value,
            },
          ],
        };
        expect((await s.api.devices(_token)).single.relationships, value);
      }
    }
    for (final fields in [
      {'appRules': null},
      {'appRules': 1},
      {'appRules': 'true'},
      {'accountSync': 'true'},
      {'accountSync': true}, // A pending device cannot advertise.
      {'accountSync': null},
      {'areaEntries': null},
      {'areaEntries': 1},
      {'areaEntries': 'true'},
      {'areaEntries': true},
      {'goals': null},
      {'goals': 1},
      {'goals': 'true'},
      {'goals': true, 'areaEntries': true},
      {'trusted': true, 'goals': true},
      {'trusted': true, 'areaEntries': false, 'goals': true},
      {'reminders': null},
      {'reminders': 1},
      {'reminders': 'true'},
      {'trusted': true, 'areaEntries': true, 'reminders': true},
      {'trusted': true, 'areaEntries': true, 'goals': false, 'reminders': true},
      {'trusted': true, 'goals': true, 'reminders': true},
      {'areaEntries': true, 'goals': true, 'reminders': true},
      for (final feature in ['alarms', 'counter']) ...[
        {feature: null},
        {feature: 1},
        {feature: 'true'},
        {'trusted': true, 'areaEntries': true, 'goals': true, feature: true},
        for (final required in compatible.keys)
          {...compatible, required: false, feature: true},
      ],
      {...compatible, 'counter': true, 'emoji': '⭐'},
      for (final invalid in [null, 'true', 1])
        {...compatible, 'counter': true, 'relationships': invalid},
      {...compatible, 'relationships': true},
      {...compatible, 'counter': false, 'relationships': true},
      {...compatible, 'counter': true, 'relationships': true, 'count': 3},
      {'unexpected': true},
      {'appRules': true, 'unexpected': true},
    ]) {
      s.response = {
        'devices': [
          {..._device, ...fields},
        ],
      };
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    }
  });

  _httpTest(
    'Refresh is issued with bearer, rotated without sending the bearer',
    (s) async {
      s.response = {'refreshToken': _refresh};
      expect(await s.api.issueRefresh(_token), _refresh);
      expect(s.calls.single.auth, 'Bearer $_token');
      expect(s.calls.single.url, '/v1/session/refresh-token');
      expect(s.calls.single.body, isNull);
      final grant = {
        'token': _opaque(3),
        'profileId': _profile,
        'deviceId': _phone,
        'sessionId': _session,
        'refreshToken': _opaque(4),
        'expiresAt': DateTime.now()
            .toUtc()
            .add(const Duration(hours: 1))
            .toIso8601String(),
      };
      s.response = grant;
      final result = await s.api.rotate(_refresh);
      expect(s.calls.last.body, {'refreshToken': _refresh});
      expect(s.calls.last.auth, isNull);
      expect(s.calls.last.url, '/v1/session/rotate');
      expect(result.grant.deviceId, _phone);
      expect(result.grant.profileId, _profile);
      expect(result.grant.sessionId, _session);
      expect(result.grant.token, grant['token']);
      expect(result.refreshToken, grant['refreshToken']);
      for (final invalid in [
        {'refreshToken': _refresh},
        {'token': _opaque(4)},
        {'sessionId': 'bad'},
        {'expiresAt': '2001-01-01T00:00:00.000Z'},
        {'other': 'unexpected'},
      ]) {
        s.response = {...grant, ...invalid};
        await expectLater(s.api.rotate(_refresh), throwsA(AuthFailure.invalid));
      }
    },
  );

  _httpTest(
    'Malformed requests never leave the client and ambiguous lists fail',
    (s) async {
      await expectLater(
        s.api.revoke(_token, '../x'),
        throwsA(AuthFailure.invalid),
      );
      await expectLater(
        s.api.enroll(_token, 'bad'),
        throwsA(AuthFailure.invalid),
      );
      await expectLater(s.api.rotate('bad'), throwsA(AuthFailure.invalid));
      await expectLater(
        s.api.deleteProfile('bad'),
        throwsA(AuthFailure.unauthorized),
      );
      expect(s.calls, isEmpty);
      for (final invalid in [
        {..._device, 'trusted': 'yes'},
        {..._device, 'id': 'bad'},
        {..._device, 'platform': 'web'},
        {..._device, 'publicKey': 'bad'},
        {..._device, 'id': _phone},
        {..._device, 'publicKey': _phoneKey},
      ]) {
        s.response = {
          'devices': [_device, invalid],
        };
        await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
      }
    },
  );

  _httpTest(
    'Server failures and redirection never echo secrets or retry rotation',
    (s) async {
      s.response = {'data': 'sensitive'};
      for (final (status, error) in [
        (400, AuthFailure.invalid),
        (401, AuthFailure.unauthorized),
        (403, AuthFailure.conflict),
        (409, AuthFailure.conflict),
        (503, AuthFailure.unavailable),
        (307, AuthFailure.unavailable),
      ]) {
        s.status = status;
        await expectLater(s.api.rotate(_refresh), throwsA(error));
      }
      expect(s.calls, hasLength(6));
      s.status = 200;
      s.response = {'data': 'a' * 65536};
      await expectLater(s.api.devices(_token), throwsA(AuthFailure.invalid));
    },
  );
}
