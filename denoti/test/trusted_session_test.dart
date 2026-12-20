import 'dart:async';
import 'dart:convert';

import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';

final _origin = Uri.https('sync.example.invalid');
const _profile = '00b00e0f-2ca3-4020-842e-d70bf16de127';
const _here = '06435020-8e10-4a2b-8fdf-5435ded4142c';
const _there = '5ebda94e-e5e0-450f-a782-e0d9b8760b58';
String _token(int byte) =>
    base64Url.encode(List.filled(32, byte)).replaceAll('=', '');
AuthResult _grant({
  String profile = _profile,
  String id = _here,
  bool rotated = false,
}) => AuthResult(
  profileId: profile,
  deviceId: id,
  sessionId: rotated
      ? '4a7bedc1-3f48-4a3a-b2f0-9860ed234a83'
      : '8e856852-ee49-4a44-893c-dcf182b3523d',
  expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
  token: _token(rotated ? 2 : 1),
);

TrustDevice _peer(String publicKey, {bool trusted = true}) => TrustDevice(
  id: _there,
  platform: 'macos',
  publicKey: publicKey,
  trusted: trusted,
);

class _Vault extends DeviceVault {
  String? data;
  bool locked = false, readOnly = false;

  @override
  Future<String?> read() async {
    if (locked) throw AuthFailure.unavailable;
    return data;
  }

  @override
  Future<void> write(String value) async {
    if (locked || readOnly) throw AuthFailure.unavailable;
    data = value;
  }

  @override
  Future<void> clear() async {
    data = null;
  }
}

class _Api extends TrustClient {
  _Api() : super(origin: _origin);

  int enrollments = 0, approvals = 0, issues = 0, rotations = 0;
  bool trusted = true, revoked = false;
  String? publicKey;
  TrustDevice? peer;
  AuthResult nextGrant = _grant(rotated: true);
  Completer<void>? barrier;

  @override
  Future<void> enroll(String token, String publicKey) async {
    enrollments++;
    this.publicKey = publicKey;
  }

  @override
  Future<List<TrustDevice>> devices(String token) async => [
    if (publicKey != null && !revoked)
      TrustDevice(
        id: _here,
        platform: 'ios',
        publicKey: publicKey!,
        trusted: trusted,
      ),
    ?peer,
  ];

  @override
  Future<void> approve(String token, TrustDevice peer) async {
    approvals++;
    this.peer = _peer(peer.publicKey);
  }

  @override
  Future<String> issueRefresh(String token) async {
    issues++;
    return _token(3);
  }

  @override
  Future<({AuthResult grant, String refreshToken})> rotate(
    String refreshToken,
  ) async {
    rotations++;
    await barrier?.future;
    if (revoked || refreshToken != _token(3)) throw AuthFailure.unauthorized;
    return (grant: nextGrant, refreshToken: _token(4));
  }
}

class _NoRelay extends AuthClient {
  _NoRelay(Uri origin) : super(origin: origin);
  int calls = 0;

  @override
  SyncApi session(String token) {
    calls++;
    throw StateError('Unexpected relay access');
  }
}

void main() {
  late _Vault vault;
  late _Api api;
  late TrustedSession current;
  TrustedSession session([Uri? origin]) =>
      TrustedSession(api: api, origin: origin ?? _origin, vault: vault);
  setUp(() {
    vault = _Vault();
    api = _Api();
    current = session()..begin(_grant());
  });

  test(
    'Cancelled backup and failed verification do not create or publish a key',
    () async {
      for (final decision in [BackupDecision.pending, BackupDecision.failed]) {
        await expectLater(current.enroll(decision), throwsStateError);
        expect(current.enrolled, isFalse);
        expect(vault.data, isNull);
        expect(api.enrollments, 0);
      }
    },
  );

  test(
    'A locked vault blocks publishing the key and restoring saved credentials',
    () async {
      vault.locked = true;
      await expectLater(
        current.enroll(BackupDecision.verified),
        throwsA(VaultFailure.inaccessible),
      );
      expect(api.enrollments, 0);
      expect(api.issues, 0);
      expect(current.enrolled, isFalse);
      expect(current.trusted, isFalse);
      await expectLater(
        session().restore(),
        throwsA(VaultFailure.inaccessible),
      );
      expect(api.rotations, 0);
      vault.locked = false;
      await current.enroll(BackupDecision.verified);
      expect(api.enrollments, 1);
      expect(current.trusted, isTrue);
    },
  );

  test(
    'Wrong code or changed peer key cannot approve or pin the device',
    () async {
      final before = _peer(
        (await DeviceKeys.generate()).publicKey,
        trusted: false,
      );
      api.peer = before;
      await current.enroll(BackupDecision.declined);
      final code = await current.comparison(before);
      final other = (code.startsWith('0') ? '1' : '0') + code.substring(1);
      await expectLater(
        current.confirm(before, other),
        throwsA(AuthFailure.conflict),
      );
      expect(current.verified(before), isFalse);
      final replaced = _peer(
        (await DeviceKeys.generate()).publicKey,
        trusted: false,
      );
      api.peer = replaced;
      await expectLater(
        current.confirm(before, code),
        throwsA(AuthFailure.conflict),
      );
      expect(current.verified(before), isFalse);
      expect(current.verified(replaced), isFalse);
      expect(api.approvals, 0);
      expect(jsonDecode(vault.data!)['pins'], isEmpty);
    },
  );

  test(
    'A failed key pin write blocks confirmation and leaves the peer unverified',
    () async {
      final peer = _peer(
        (await DeviceKeys.generate()).publicKey,
        trusted: false,
      );
      api.peer = peer;
      await current.enroll(BackupDecision.verified);
      final code = await current.comparison(peer);
      vault.readOnly = true;
      await expectLater(
        current.confirm(peer, code),
        throwsA(VaultFailure.inaccessible),
      );
      expect(current.verified(peer), isFalse);
      expect(api.approvals, 0);
      expect(jsonDecode(vault.data!)['pins'], isEmpty);
      vault.readOnly = false;
      await current.confirm(peer, code);
      expect(api.approvals, 1);
      expect(current.verified(peer), isTrue);
    },
  );

  test(
    'A pending device cannot approve another device or manage a profile',
    () async {
      final peer = _peer(
        (await DeviceKeys.generate()).publicKey,
        trusted: false,
      );
      api
        ..trusted = false
        ..peer = peer;
      await current.enroll(BackupDecision.verified);
      expect(current.trusted, isFalse);
      expect(api.issues, 0);
      await expectLater(
        current.comparison(peer),
        throwsA(AuthFailure.conflict),
      );
      await expectLater(current.deleteProfile(), throwsA(AuthFailure.conflict));
      await expectLater(current.revoke(peer), throwsA(AuthFailure.conflict));
      expect(api.approvals, 0);
    },
  );

  test(
    'Server trust alone cannot open a relay, nor can a changed key or origin',
    () async {
      final auth = _NoRelay(_origin);
      final wrongOrigin = _NoRelay(Uri.https('another.invalid'));
      final peer = _peer((await DeviceKeys.generate()).publicKey);
      api.peer = peer;
      await current.enroll(BackupDecision.verified);
      Future<void> reject(_NoRelay client) async {
        await expectLater(
          current.connect(client, _there, saveIncoming: (_, _) async => false),
          throwsA(AuthFailure.conflict),
        );
        expect(client.calls, 0);
      }

      await reject(auth);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.verified(peer), isTrue);
      await reject(wrongOrigin);
      api.peer = _peer((await DeviceKeys.generate()).publicKey);
      await reject(auth);
      expect(current.verified(peer), isFalse);
      expect(jsonDecode(vault.data!)['pins'], isEmpty);
    },
  );

  test('Concurrent restores share exactly one rotation and persist only the replacement', () async {
    await current.enroll(BackupDecision.declined);
    final fresh = session();
    final first = fresh.restore();
    final second = fresh.restore();
    expect(identical(first, second), isTrue);
    final grants = await Future.wait([first, second]);
    expect(grants[0]?.token, _token(2));
    expect(grants[1]?.token, _token(2));
    expect(api.rotations, 1);
    final saved = jsonDecode(vault.data!) as Map<String, dynamic>;
    expect(saved['refreshToken'], _token(4));
    expect(saved.containsKey('token'), isFalse);
    await fresh.refreshDevices();
    expect(fresh.trusted, isTrue);
    expect(api.issues, 1);
  });

  test(
    'A late rotation cannot restore credentials cleared during logout',
    () async {
      await current.enroll(BackupDecision.declined);
      final fresh = session();
      final barrier = api.barrier = Completer<void>();
      final lateGrant = fresh.restore();
      while (api.rotations == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      await fresh.forget();
      barrier.complete();
      expect(await lateGrant, isNull);
      expect(fresh.enrolled, isFalse);
      expect(vault.data, isNull);
    },
  );

  test('A different server origin cannot receive saved credentials', () async {
    await current.enroll(BackupDecision.verified);
    final saved = vault.data;
    await expectLater(
      session(Uri.https('different.invalid')).restore(),
      throwsA(VaultFailure.inaccessible),
    );
    expect(api.rotations, 0);
    expect(vault.data, saved);
  });

  test(
    'A vault write retry does not replay a consumed refresh token',
    () async {
      await current.enroll(BackupDecision.verified);
      final fresh = session();
      vault.readOnly = true;
      await expectLater(fresh.restore(), throwsA(VaultFailure.inaccessible));
      expect(api.rotations, 1);
      expect(jsonDecode(vault.data!)['refreshToken'], _token(3));
      vault.readOnly = false;
      expect((await fresh.restore())?.token, _token(2));
      expect(api.rotations, 1);
      expect(jsonDecode(vault.data!)['refreshToken'], _token(4));
    },
  );

  test('A changed profile or device during renewal never replaces local credentials', () async {
    await current.enroll(BackupDecision.verified);
    final saved = vault.data;
    for (final bad in [_grant(profile: _there), _grant(id: _there)]) {
      api.nextGrant = bad;
      final fresh = session();
      await expectLater(fresh.restore(), throwsA(AuthFailure.unauthorized));
      expect(fresh.trusted, isFalse);
      expect(fresh.enrolled, isFalse);
      expect(vault.data, saved);
    }
  });

  test(
    'A revoked session cannot restore or reuse the previous relay trust',
    () async {
      final peer = _peer((await DeviceKeys.generate()).publicKey);
      api.peer = peer;
      await current.enroll(BackupDecision.verified);
      await current.confirm(peer, await current.comparison(peer));
      final auth = _NoRelay(_origin);
      api.revoked = true;
      await expectLater(
        current.connect(auth, _there, saveIncoming: (_, _) async => false),
        throwsA(AuthFailure.unauthorized),
      );
      expect(auth.calls, 0);
      expect(current.trusted, isFalse);
      final fresh = session();
      await expectLater(fresh.restore(), throwsA(AuthFailure.unauthorized));
      expect(fresh.trusted, isFalse);
      expect(fresh.verified(peer), isFalse);
      await fresh.forget();
      expect(vault.data, isNull);
      expect(fresh.verified(peer), isFalse);
      expect(fresh.enrolled, isFalse);
    },
  );
}
