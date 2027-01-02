import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final _origin = Uri.https('sync.example.invalid');
const _profile = '00b00e0f-2ca3-4020-842e-d70bf16de127';
const _here = '06435020-8e10-4a2b-8fdf-5435ded4142c';
const _there = '5ebda94e-e5e0-450f-a782-e0d9b8760b58';
const _operation = '472a419a-ee50-4568-8e56-6f0dff8502a5';
final _edit = Uint8List.fromList(utf8.encode('offline operation'));
String _token(int byte) =>
    base64Url.encode(List.filled(32, byte)).replaceAll('=', '');
AuthResult _grant({
  String profile = _profile,
  String id = _here,
  bool rotated = false,
  DateTime? expiresAt,
}) => AuthResult(
  profileId: profile,
  deviceId: id,
  sessionId: rotated
      ? '4a7bedc1-3f48-4a3a-b2f0-9860ed234a83'
      : '8e856852-ee49-4a44-893c-dcf182b3523d',
  expiresAt: expiresAt ?? DateTime.now().toUtc().add(const Duration(hours: 1)),
  token: _token(rotated ? 2 : 1),
);

TrustDevice _peer(
  String publicKey, {
  bool trusted = true,
  bool appRules = false,
  bool areaEntries = false,
  bool goals = false,
  bool reminders = false,
  bool alarms = false,
  bool counter = false,
  bool relationships = false,
  bool preferences = false,
  bool holidayPreferences = false,
  bool noteFolders = false,
  bool noteSort = false,
  bool noteFolderColors = false,
  bool screenTime = false,
  bool healthDays = false,
  bool workoutSessions = false,
  String? categories,
  bool attachments = false,
  bool accountSync = false,
}) => TrustDevice(
  id: _there,
  platform: 'macos',
  publicKey: publicKey,
  trusted: trusted,
  appRules: appRules,
  areaEntries: areaEntries,
  goals: goals,
  reminders: reminders,
  alarms: alarms,
  counter: counter,
  relationships: relationships,
  preferences: preferences,
  holidayPreferences: holidayPreferences,
  noteFolders: noteFolders,
  noteSort: noteSort,
  noteFolderColors: noteFolderColors,
  screenTime: screenTime,
  healthDays: healthDays,
  workoutSessions: workoutSessions,
  categories: categories,
  attachments: attachments,
  accountSync: accountSync,
);

class _Vault extends DeviceVault {
  String? data;
  bool locked = false, readOnly = false;
  bool needsPrompt = false;
  bool denyPrompt = false;
  bool promptOnWrite = false;
  int interactiveReads = 0;
  @override
  Future<String?> readInteractive() async {
    interactiveReads++;
    if (denyPrompt) throw VaultFailure.interactionRequired;
    needsPrompt = false;
    return data;
  }

  @override
  Future<String?> read() async {
    if (needsPrompt) throw VaultFailure.interactionRequired;
    if (locked) throw AuthFailure.unavailable;
    return data;
  }

  @override
  Future<void> write(String value) async {
    if (promptOnWrite) throw VaultFailure.interactionRequired;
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

  bool accountSync = false;
  int enrollments = 0, approvals = 0, issues = 0, rotations = 0;
  bool trusted = true, revoked = false, offline = false;
  String? publicKey;
  TrustDevice? peer;
  AuthResult nextGrant = _grant(rotated: true);
  Completer<void>? barrier;
  Completer<void>? rosterBarrier;
  Completer<void>? delayedResponse;
  Completer<void>? deletion;
  Completer<void>? revocation;
  final advertised = <bool>[];
  final categoryVersions = <String>[];

  @override
  Future<void> enroll(String token, String publicKey) async {
    enrollments++;
    this.publicKey = publicKey;
  }

  @override
  Future<void> enrollAccount(String token, String publicKey) async {
    if (this.publicKey != null) expect(publicKey, this.publicKey);
    await enroll(token, publicKey);
    trusted = accountSync = true;
  }

  @override
  Future<List<TrustDevice>> devices(
    String token, {
    bool attachments = false,
    String categories = 'v1',
  }) async {
    advertised.add(attachments);
    categoryVersions.add(categories);
    if (rosterBarrier != null) await rosterBarrier!.future;
    if (offline) throw AuthFailure.unavailable;
    final roster = [
      if (publicKey != null && !revoked)
        TrustDevice(
          id: _here,
          platform: 'ios',
          publicKey: publicKey!,
          trusted: trusted,
          accountSync: accountSync,
        ),
      ?peer,
    ];
    if (delayedResponse != null) await delayedResponse!.future;
    return roster;
  }

  @override
  Future<void> approve(String token, TrustDevice peer) async {
    approvals++;
    if (offline) throw AuthFailure.unavailable;
    this.peer = _peer(
      peer.publicKey,
      appRules: peer.appRules,
      categories: peer.categories,
    );
  }

  @override
  Future<void> deleteProfile(String token) async {
    await deletion?.future;
  }

  @override
  Future<void> revoke(String token, String deviceId) async {
    if (revocation case final gate?) await gate.future;
    if (peer?.id == deviceId) peer = null;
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
    if (offline) throw AuthFailure.unavailable;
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

  test('Short grants get a single future renewal before hard expiry', () async {
    final now = DateTime.now().toUtc();
    final expiry = now.add(const Duration(seconds: 30));
    current.begin(_grant(expiresAt: expiry));
    await current.enroll();
    api.nextGrant = _grant(rotated: true, expiresAt: expiry);
    expect(await current.renewForDelivery(), same(api.nextGrant));
    final renewal = current.deliveryRenewalAt!;
    expect(renewal.isAfter(now), isTrue);
    expect(renewal.isBefore(expiry), isTrue);
    expect(await current.renewForDelivery(), isNull);
    expect(current.deliveryRenewalAt, renewal);
    expect(api.rotations, 1);
    await current.forget();
    expect(current.deliveryRenewalAt, isNull);
  });

  Future<DeviceKeys> pair() async {
    final key = await DeviceKeys.generate();
    final peer = api.peer = _peer(key.publicKey);
    await current.enroll();
    expect(current.verifiedPeerIds, isEmpty);
    await expectLater(
      current.sealChange(_there, _operation, _edit),
      throwsA(AuthFailure.conflict),
    );
    await current.confirm(peer, await current.comparison(peer));
    return key;
  }

  test('A pending installation upgrades in place without a new login or comparison', () async {
    api.trusted = false;
    await current.enroll();
    final original = api.publicKey;
    final fresh = session();
    await fresh.restore();
    api.peer = _peer(
      (await DeviceKeys.generate()).publicKey,
      accountSync: true,
    );
    await Future.wait([fresh.registerForAccount(), fresh.registerForAccount()]);
    expect(api.publicKey, original);
    expect(api.issues, 1);
    expect(api.enrollments, 2);
    expect(api.approvals, 0);
    expect(fresh.trusted, isTrue);
    expect(fresh.verifiedPeerIds, [_there]);
    final offline = session();
    expect(await offline.restoreForQueue(), isTrue);
    expect(offline.verifiedPeerIds, [_there]);
    api.accountSync = false;
    api.peer = _peer(api.peer!.publicKey);
    await fresh.refreshDevices();
    expect(fresh.verifiedPeerIds, [_there]);
    await fresh.revoke(api.peer!);
    expect(await session().restoreForQueue(), isFalse);
  });

  test(
    'Account discovery waits for a trusted compatible peer and a saved pin',
    () async {
      final remote = (await DeviceKeys.generate()).publicKey;
      api.peer = _peer(remote);
      await current.registerForAccount();
      expect(current.verifiedPeerIds, isEmpty);
      api.peer = _peer(remote, trusted: false, accountSync: true);
      await current.refreshDevices();
      expect(current.verifiedPeerIds, isEmpty);
      api.peer = _peer(remote, accountSync: true);
      vault.readOnly = true;
      await expectLater(
        current.refreshDevices(),
        throwsA(VaultFailure.inaccessible),
      );
      expect(current.verifiedPeerIds, isEmpty);
      expect(await session().restoreForQueue(), isFalse);
      vault.readOnly = false;
      await current.refreshDevices();
      expect(current.verifiedPeerIds, [_there]);
      expect(await current.sealChange(_there, _operation, _edit), isNotEmpty);
      api.peer = _peer(
        (await DeviceKeys.generate()).publicKey,
        accountSync: true,
      );
      for (var i = 0; i < 2; i++) {
        await expectLater(
          current.refreshDevices(),
          throwsA(AuthFailure.conflict),
        );
        expect(current.verifiedPeerIds, isEmpty);
        expect(current.verified(api.peer!), isFalse);
      }
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test(
    'An account-only restart preserves the grant but never opens a relay',
    () async {
      final grant = _grant();
      await current.rememberLogin(grant);
      final fresh = session();
      expect(await fresh.restoreForQueue(), isFalse);
      final restored = await fresh.restore();
      expect(restored?.expiresAt, grant.expiresAt);
      expect(restored?.sessionId, grant.sessionId);
      expect(fresh.enrolled, isFalse);
      expect(fresh.trusted, isFalse);
      expect(fresh.verifiedPeerIds, isEmpty);
      await expectLater(
        fresh.sealChange(_there, _operation, _edit),
        throwsA(AuthFailure.conflict),
      );
      await expectLater(
        session(Uri.https('other.invalid')).restore(),
        throwsA(VaultFailure.inaccessible),
      );
      expect(api.enrollments, 0);
      expect(api.issues, 0);
      expect(api.rotations, 0);
    },
  );

  test('An expired or malformed login cannot restore or renew', () async {
    await current.rememberLogin(_grant());
    final original = jsonDecode(vault.data!) as Map<String, dynamic>;
    vault.data = jsonEncode({
      ...original,
      'expiresAt': '2020-01-01T00:00:00.000Z',
    });
    await expectLater(session().restore(), throwsA(AuthFailure.unauthorized));
    for (final patch in [
      {'expiresAt': 'invalid'},
      {'refreshToken': _token(3)},
      {'seed': _token(1)},
      {'token': ''},
      {'deviceId': 'invalid'},
    ]) {
      vault.data = jsonEncode({...original, ...patch});
      await expectLater(
        session().restore(),
        throwsA(VaultFailure.inaccessible),
      );
    }
    expect(api.rotations, 0);
  });

  test(
    'Provider login cannot overwrite an existing device credential',
    () async {
      await current.enroll();
      final before = vault.data;
      final other = session();
      await expectLater(
        other.rememberLogin(_grant(id: _there)),
        throwsA(VaultFailure.inaccessible),
      );
      await expectLater(other.enroll(), throwsA(VaultFailure.inaccessible));
      expect(api.enrollments, 1);
      expect(vault.data, before);
      expect((await session().restore())?.deviceId, _here);
    },
  );

  Future<SecretKey> recipientKey(DeviceKeys recipient) async {
    final proof = await recipient.pair(
      _profile,
      _there,
      TrustDevice(
        id: _here,
        platform: 'ios',
        publicKey: api.publicKey!,
        trusted: true,
      ),
    );
    return SecretKey(proof.pairKey);
  }

  test('An offline channel seals only the shared holiday choices for a verified upgrade', () async {
    final recipient = await pair();
    final key = await recipientKey(recipient);
    api.peer = _peer(
      recipient.publicKey,
      preferences: true,
      holidayPreferences: true,
    );
    await current.refreshDevices();
    api.offline = true;
    final offline = session();
    expect(await offline.restoreForQueue(), isTrue);
    final dir = Directory.systemTemp.createTempSync('denoti-holiday-queue-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final sender = JournalStore.open(dir)
      ..setHolidayThemesEnabled(true)
      ..setHolidayCalendarRegion('UA')
      ..setLocalThemeEnabled(true)
      ..setHolidayThemesEnabled(false)
      ..setHolidayCalendarRegion('PL');
    addTearDown(sender.close);
    final auth = _NoRelay(_origin);
    final channel = JournalChannel(store: sender, trust: offline, auth: auth);
    addTearDown(channel.close);
    await channel.sync.enable();
    expect(channel.sync.pendingCount, 2);
    final db = sqlite3.open(
      '${dir.path}/denoti.sqlite',
      mode: OpenMode.readOnly,
    );
    addTearDown(db.close);
    final receiver = JournalStore.memory();
    addTearDown(receiver.close);
    final sync = receiver.openSync(
      profileId: _profile,
      deviceId: _there,
      peers: () => [_here],
      supportsPreferences: (_) => true,
      supportsHolidayPreferences: (_) => true,
      seal: (_, _, _) async => fail('Unexpected echo'),
    );
    addTearDown(sync.close);
    await sync.enable();
    for (final row in db.select(
      'SELECT operation_id,ciphertext FROM sync_pending WHERE device_id=?',
      [_there],
    )) {
      final id = row['operation_id'] as String;
      final plain = await AesGcm.with256bits().decrypt(
        SecretBox.fromConcatenation(
          row['ciphertext'] as Uint8List,
          nonceLength: 12,
          macLength: 16,
        ),
        secretKey: key,
        aad: utf8.encode('denoti-v1/change/$_here/$_there/$id'),
      );
      expect(await sync.receive(_here, id, Uint8List.fromList(plain)), isTrue);
    }
    await sync.prepare();
    expect(receiver.holidayPreferences, (
      enabled: true,
      region: 'UA',
      hasRegion: true,
    ));
    expect(auth.calls, 0);
  });

  test('offline envelopes use the same key as the recipient, before and after restart', () async {
    final key = await recipientKey(await pair());
    api.offline = true;
    final before = vault.data;
    final offline = session();
    expect(await offline.restoreForQueue(), isTrue);
    expect(api.rotations, 0);
    expect(offline.trusted, isFalse);
    expect(offline.enrolled, isFalse);
    expect(offline.canLink, isFalse);
    expect(offline.peers, isEmpty);
    await expectLater(offline.enroll(), throwsA(AuthFailure.unauthorized));
    final auth = _NoRelay(_origin);
    await expectLater(
      offline.connect(auth, _there, saveIncoming: (_, _) async => false),
      throwsA(AuthFailure.unauthorized),
    );
    expect(auth.calls, 0);
    expect(api.enrollments, 1);
    for (final client in [current, offline]) {
      expect(client.profileId, _profile);
      expect(client.deviceId, _here);
      expect(client.verifiedPeerIds, [_there]);
      expect(() => client.verifiedPeerIds.clear(), throwsUnsupportedError);
      final bytes = await client.sealChange(_there, _operation, _edit);
      final plain = await AesGcm.with256bits().decrypt(
        SecretBox.fromConcatenation(bytes, nonceLength: 12, macLength: 16),
        secretKey: key,
        aad: utf8.encode('denoti-v1/change/$_here/$_there/$_operation'),
      );
      expect(plain, _edit);
      await expectLater(
        client.sealChange(_here, _operation, _edit),
        throwsA(AuthFailure.conflict),
      );
      await expectLater(
        client.sealChange(_there, 'bad', _edit),
        throwsArgumentError,
      );
    }
    expect(vault.data, before);
    expect(api.rotations, 0);
    vault.locked = true;
    expect(await current.restoreForQueue(), isTrue);
    expect(current.trusted, isTrue);
    await expectLater(
      session().restoreForQueue(),
      throwsA(VaultFailure.inaccessible),
    );
    vault.locked = false;
    api.offline = false;
    await offline.restore();
    expect(api.rotations, 1);
    expect(offline.verifiedPeerIds, [_there]);
    await offline.refreshDevices();
    expect(offline.trusted, isTrue);
    expect(offline.verifiedPeerIds, [_there]);
  });

  test(
    'App rules require verified trust and follow capability changes offline',
    () async {
      final key = (await DeviceKeys.generate()).publicKey;
      final peer = api.peer = _peer(key, appRules: true);
      await current.enroll();
      expect(current.supportsAppRules(_there), isFalse);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.supportsAppRules(_here), isFalse);
      for (final supported in [true, false, true]) {
        api.peer = _peer(key, appRules: supported);
        await current.refreshDevices();
        expect(current.verifiedPeerIds, [_there]);
        expect(current.supportsAppRules(_there), supported);
        final offline = session();
        expect(await offline.restoreForQueue(), isTrue);
        expect(offline.supportsAppRules(_there), supported);
      }
      await current.revoke(peer);
      expect(current.supportsAppRules(_there), isFalse);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test(
    'Area entries follow peer upgrades and downgrades independently',
    () async {
      final key = (await DeviceKeys.generate()).publicKey;
      final peer = api.peer = _peer(key, appRules: true, areaEntries: true);
      await current.enroll();
      expect(current.supportsAreaEntries(_there), isFalse);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.supportsAreaEntries(_here), isFalse);
      for (final supported in [true, false, true]) {
        api.peer = _peer(key, appRules: true, areaEntries: supported);
        await current.refreshDevices();
        expect(current.supportsAreaEntries(_there), supported);
        expect(current.supportsAppRules(_there), isTrue);
        final offline = session();
        expect(await offline.restoreForQueue(), isTrue);
        expect(offline.supportsAreaEntries(_there), supported);
      }
      await current.revoke(peer);
      expect(current.supportsAreaEntries(_there), isFalse);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test(
    'Goals require approved area support across upgrades and restarts',
    () async {
      final key = (await DeviceKeys.generate()).publicKey;
      final peer = api.peer = _peer(key, areaEntries: true, goals: true);
      await current.enroll();
      expect(current.supportsGoals(_there), isFalse);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.supportsGoals(_here), isFalse);
      for (final (entries, goals) in [
        (true, true),
        (true, false),
        (false, true),
        (true, true),
      ]) {
        api.peer = _peer(key, areaEntries: entries, goals: goals);
        await current.refreshDevices();
        expect(current.supportsGoals(_there), entries && goals);
        expect(current.supportsAreaEntries(_there), entries);
        final offline = session();
        expect(await offline.restoreForQueue(), isTrue);
        expect(offline.supportsGoals(_there), entries && goals);
      }
      await current.revoke(peer);
      expect(current.supportsGoals(_there), isFalse);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test(
    'Reminders need approved area and goal support online and offline',
    () async {
      final key = (await DeviceKeys.generate()).publicKey;
      final peer = api.peer = _peer(
        key,
        areaEntries: true,
        goals: true,
        reminders: true,
      );
      await current.enroll();
      expect(current.supportsReminders(_there), isFalse);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.supportsReminders(_here), isFalse);
      for (final (areas, goals, reminders) in [
        (true, true, true),
        (true, true, false),
        (true, false, true),
        (false, true, true),
        (true, true, true),
      ]) {
        api.peer = _peer(
          key,
          areaEntries: areas,
          goals: goals,
          reminders: reminders,
        );
        await current.refreshDevices();
        expect(current.supportsReminders(_there), areas && goals && reminders);
        expect(current.supportsGoals(_there), areas && goals);
        final offline = session();
        expect(await offline.restoreForQueue(), isTrue);
        expect(offline.supportsReminders(_there), areas && goals && reminders);
      }
      await current.revoke(peer);
      expect(current.supportsReminders(_there), isFalse);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test(
    'Verified feature upgrades and downgrades survive offline restoration',
    () async {
      final key = (await DeviceKeys.generate()).publicKey;
      TrustDevice device({
        bool reminders = true,
        bool alarms = true,
        bool counter = true,
        bool relationships = true,
        bool preferences = true,
        bool holidayPreferences = true,
        bool noteFolders = true,
        bool noteSort = true,
        bool noteFolderColors = true,
        bool screenTime = true,
        bool healthDays = true,
        bool workoutSessions = true,
      }) => _peer(
        key,
        areaEntries: true,
        goals: true,
        reminders: reminders,
        alarms: alarms,
        counter: counter,
        relationships: relationships,
        preferences: preferences,
        holidayPreferences: holidayPreferences,
        noteFolders: noteFolders,
        noteSort: noteSort,
        noteFolderColors: noteFolderColors,
        screenTime: screenTime,
        healthDays: healthDays,
        workoutSessions: workoutSessions,
      );
      final peer = api.peer = device();
      await current.enroll();
      expect(current.supportsAlarms(_there), isFalse);
      expect(current.supportsCounter(_there), isFalse);
      expect(current.supportsRelationships(_there), isFalse);
      expect(current.supportsPreferences(_there), isFalse);
      expect(current.supportsHolidayPreferences(_there), isFalse);
      expect(current.supportsNoteSort(_there), isFalse);
      expect(current.supportsNoteFolderColors(_there), isFalse);
      expect(current.supportsScreenTime(_there), isFalse);
      expect(current.supportsHealthDays(_there), isFalse);
      await current.confirm(peer, await current.comparison(peer));
      expect(current.supportsAlarms(_here), isFalse);
      expect(current.supportsCounter(_here), isFalse);
      expect(current.supportsRelationships(_here), isFalse);
      expect(current.supportsPreferences(_here), isFalse);
      expect(current.supportsHolidayPreferences(_here), isFalse);
      expect(current.supportsNoteSort(_here), isFalse);
      expect(current.supportsNoteFolderColors(_here), isFalse);
      expect(current.supportsScreenTime(_here), isFalse);
      expect(current.supportsHealthDays(_here), isFalse);
      for (final next in [
        device(screenTime: false),
        device(),
        device(workoutSessions: false),
        device(),
        device(healthDays: false),
        device(),
        device(noteFolderColors: false),
        device(),
        device(noteSort: false),
        device(),
        device(noteFolders: false),
        device(preferences: false),
        device(),
        device(holidayPreferences: false),
        device(),
        device(alarms: false, counter: false),
        device(alarms: false),
        device(),
        device(relationships: false),
        device(),
        device(counter: false),
        device(),
        device(reminders: false),
        device(),
      ]) {
        api.peer = next;
        await current.refreshDevices();
        final offline = session();
        expect(await offline.restoreForQueue(), isTrue);
        for (final client in [current, offline]) {
          expect(client.supportsReminders(_there), next.reminders);
          expect(client.supportsScreenTime(_there), next.screenTime);
          expect(client.supportsHealthDays(_there), next.healthDays);
          expect(
            client.supportsWorkoutSessions(_there),
            next.healthDays && next.workoutSessions,
          );
          expect(client.supportsPreferences(_there), next.preferences);
          expect(
            client.supportsHolidayPreferences(_there),
            next.preferences && next.holidayPreferences,
          );
          expect(client.supportsNoteFolders(_there), next.noteFolders);
          expect(
            client.supportsNoteSort(_there),
            next.noteFolders && next.noteSort,
          );
          expect(
            client.supportsNoteFolderColors(_there),
            next.noteFolders && next.noteFolderColors,
          );
          expect(client.supportsAlarms(_there), next.reminders && next.alarms);
          expect(
            client.supportsCounter(_there),
            next.reminders && next.counter,
          );
          expect(
            client.supportsRelationships(_there),
            next.reminders && next.counter && next.relationships,
          );
        }
      }
      await current.revoke(peer);
      expect(current.supportsAlarms(_there), isFalse);
      expect(current.supportsCounter(_there), isFalse);
      expect(current.supportsRelationships(_there), isFalse);
      expect(current.supportsPreferences(_there), isFalse);
      expect(current.supportsHolidayPreferences(_there), isFalse);
      expect(current.supportsNoteSort(_there), isFalse);
      expect(current.supportsNoteFolderColors(_there), isFalse);
      expect(current.supportsScreenTime(_there), isFalse);
      expect(current.supportsHealthDays(_there), isFalse);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test('Only a verified key retains its custom category token across discovery expiry', () async {
    const custom = 'v1.0123456789abcdef0123456789abcdef';
    const revised = 'v1.fedcba9876543210fedcba9876543210';
    final key = (await DeviceKeys.generate()).publicKey;
    final peer = api.peer = _peer(key, categories: custom);
    await current.enroll();
    expect(current.categoriesFor(_there), isNull);
    await current.confirm(peer, await current.comparison(peer));
    expect(current.categoriesFor(_here), isNull);
    expect(current.categoriesFor(_there), custom);
    for (final (seen, expected) in [
      (null, custom),
      (revised, revised),
      (null, revised),
      ('v1', 'v1'),
      (null, null),
      (custom, custom),
    ]) {
      api.peer = _peer(key, categories: seen);
      await current.refreshDevices();
      expect(current.categoriesFor(_there), expected);
      final offline = session();
      expect(await offline.restoreForQueue(), isTrue);
      expect(offline.categoriesFor(_there), expected);
    }
    api.peer = _peer((await DeviceKeys.generate()).publicKey);
    await expectLater(current.refreshDevices(), throwsA(AuthFailure.conflict));
    expect(current.categoriesFor(_there), isNull);
    expect(await session().restoreForQueue(), isFalse);
  });

  test(
    'A pending roster advertises the latest category token before returning',
    () async {
      const early = 'v1.0123456789abcdef0123456789abcdef';
      const latest = 'v1.fedcba9876543210fedcba9876543210';
      await pair();
      expect(api.categoryVersions, everyElement('v1'));
      expect(
        () => current.setCategories('notes'),
        throwsA(AuthFailure.invalid),
      );
      api.categoryVersions.clear();
      api.rosterBarrier = Completer<void>();
      current.setCategories(early);
      final active = current.refreshDevices();
      current.setCategories(latest);
      final changed = current.refreshDevices();
      api.rosterBarrier!.complete();
      await Future.wait([active, changed]);
      expect(api.categoryVersions, [early, latest]);
      expect(api.advertised, everyElement(isFalse));
      await current.forget();
      current.begin(_grant(profile: _operation));
      await current.enroll();
      expect(api.categoryVersions.last, 'v1');
    },
  );

  test(
    'Attachment consent is never restored from the approved key cache',
    () async {
      final key = await pair();
      api.peer = _peer(key.publicKey, attachments: true);
      expect(api.advertised, everyElement(isFalse));
      current.setAttachmentsEnabled(true);
      expect(current.supportsAttachments(_there), isFalse);
      final original = vault.data;
      await current.refreshDevices();
      expect(api.advertised.last, isTrue);
      expect(current.supportsAttachments(_there), isTrue);
      expect(current.supportsAttachments(_here), isFalse);
      expect(current.supportsRelationships(_there), isFalse);
      expect(vault.data, original);
      final data = jsonDecode(vault.data!);
      data['approved'].single['attachments'] = true;
      vault.data = jsonEncode(data);
      final restored = session();
      expect(await restored.restoreForQueue(), isTrue);
      restored.setAttachmentsEnabled(true);
      expect(restored.supportsAttachments(_there), isFalse);
      await restored.restore();
      expect(restored.supportsAttachments(_there), isFalse);
      await restored.refreshDevices();
      expect(api.advertised.last, isTrue);
      expect(restored.supportsAttachments(_there), isTrue);
      api.peer = _peer(key.publicKey);
      await restored.refreshDevices();
      expect(restored.supportsAttachments(_there), isFalse);
      expect(restored.verifiedPeerIds, [_there]);
    },
  );

  test(
    'A late list cannot re-enable attachments or suppress a newer choice',
    () async {
      final key = await pair();
      api.peer = _peer(key.publicKey, attachments: true);
      current.setAttachmentsEnabled(true);
      await current.refreshDevices();
      expect(current.supportsAttachments(_there), isTrue);
      api.advertised.clear();
      api.rosterBarrier = Completer<void>();
      final active = current.refreshDevices();
      current.setAttachmentsEnabled(false);
      expect(current.supportsAttachments(_there), isFalse);
      final withdrawn = current.refreshDevices();
      api.rosterBarrier!.complete();
      await Future.wait([active, withdrawn]);
      expect(api.advertised, [true, false]);
      expect(current.supportsAttachments(_there), isFalse);
      current.setAttachmentsEnabled(true);
      expect(current.supportsAttachments(_there), isFalse);
      await current.refreshDevices();
      expect(current.supportsAttachments(_there), isTrue);
      await current.revoke(api.peer!);
      expect(current.supportsAttachments(_there), isFalse);
    },
  );

  test('An unpersisted feature upgrade cannot authorize new records', () async {
    final key = await pair();
    expect(current.supportsAppRules(_there), isFalse);
    api.peer = _peer(
      key.publicKey,
      appRules: true,
      areaEntries: true,
      goals: true,
      reminders: true,
      alarms: true,
      counter: true,
      relationships: true,
      preferences: true,
      holidayPreferences: true,
    );
    vault.readOnly = true;
    await expectLater(
      current.refreshDevices(),
      throwsA(VaultFailure.inaccessible),
    );
    expect(current.supportsAppRules(_there), isFalse);
    expect(current.supportsAreaEntries(_there), isFalse);
    expect(current.supportsGoals(_there), isFalse);
    expect(current.supportsReminders(_there), isFalse);
    expect(current.supportsAlarms(_there), isFalse);
    expect(current.supportsCounter(_there), isFalse);
    expect(current.supportsRelationships(_there), isFalse);
    expect(current.supportsPreferences(_there), isFalse);
    expect(current.supportsHolidayPreferences(_there), isFalse);
    final offline = session();
    expect(await offline.restoreForQueue(), isTrue);
    expect(offline.supportsAppRules(_there), isFalse);
    expect(offline.supportsAreaEntries(_there), isFalse);
    expect(offline.supportsGoals(_there), isFalse);
    expect(offline.supportsReminders(_there), isFalse);
    expect(offline.supportsAlarms(_there), isFalse);
    expect(offline.supportsCounter(_there), isFalse);
    expect(offline.supportsRelationships(_there), isFalse);
    expect(offline.supportsPreferences(_there), isFalse);
    expect(offline.supportsHolidayPreferences(_there), isFalse);
    vault.readOnly = false;
    await current.refreshDevices();
    expect(current.supportsAppRules(_there), isTrue);
    expect(current.supportsAreaEntries(_there), isTrue);
    expect(current.supportsGoals(_there), isTrue);
    expect(current.supportsReminders(_there), isTrue);
    expect(current.supportsAlarms(_there), isTrue);
    expect(current.supportsCounter(_there), isTrue);
    expect(current.supportsRelationships(_there), isTrue);
    expect(current.supportsPreferences(_there), isTrue);
    expect(current.supportsHolidayPreferences(_there), isTrue);
  });

  test('pending device or legacy pins never imply offline approval', () async {
    final key = await DeviceKeys.generate();
    final peer = api.peer = _peer(key.publicKey);
    api.trusted = false;
    await current.enroll();
    await current.confirm(peer, await current.comparison(peer));
    expect(current.verified(peer), isTrue);
    expect(current.verifiedPeerIds, isEmpty);
    expect(await session().restoreForQueue(), isFalse);
    api.trusted = true;
    await current.refreshDevices();
    expect(current.verifiedPeerIds, [_there]);
    final legacy = jsonDecode(vault.data!) as Map<String, dynamic>
      ..remove('approved');
    vault.data = jsonEncode(legacy);
    expect(await session().restoreForQueue(), isFalse);
    final online = session();
    await online.restore();
    expect(online.verifiedPeerIds, isEmpty);
    await online.refreshDevices();
    expect(online.verifiedPeerIds, [_there]);
    expect(await session().restoreForQueue(), isTrue);
  });

  test(
    'losing trust, changing keys and revocation remove offline approval',
    () async {
      final key = await pair();
      api.peer = _peer(key.publicKey, trusted: false);
      await current.refreshDevices();
      expect(current.verifiedPeerIds, isEmpty);
      expect(await session().restoreForQueue(), isFalse);
      api.peer = _peer(key.publicKey);
      await current.refreshDevices();
      expect(current.verifiedPeerIds, isEmpty);
      await current.confirm(api.peer!, await current.comparison(api.peer!));
      expect(current.verifiedPeerIds, [_there]);
      api.peer = _peer((await DeviceKeys.generate()).publicKey);
      await expectLater(
        current.refreshDevices(),
        throwsA(AuthFailure.conflict),
      );
      expect(current.verifiedPeerIds, isEmpty);
      expect(await session().restoreForQueue(), isFalse);
      await current.revoke(api.peer!);
      expect(current.verifiedPeerIds, isEmpty);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test('logout discards in-flight sealing and a rejected renewal disables the snapshot', () async {
    await pair();
    final offline = session();
    expect(await offline.restoreForQueue(), isTrue);
    api.revoked = true;
    await expectLater(offline.restore(), throwsA(AuthFailure.unauthorized));
    expect(offline.verifiedPeerIds, isEmpty);
    expect(await offline.restoreForQueue(), isFalse);
    expect(await session().restoreForQueue(), isFalse);
    final inFlight = current.sealChange(_there, _operation, _edit);
    final rejected = expectLater(inFlight, throwsA(AuthFailure.conflict));
    await current.forget();
    await rejected;
    expect(current.verifiedPeerIds, isEmpty);
    expect(await current.restoreForQueue(), isFalse);
  });

  test(
    'an approved key must match the local pin and original server',
    () async {
      await pair();
      await expectLater(
        session(Uri.https('different.invalid')).restoreForQueue(),
        throwsA(VaultFailure.inaccessible),
      );
      final data = jsonDecode(vault.data!) as Map<String, dynamic>;
      data['pins'][_there] = (await DeviceKeys.generate()).publicKey;
      vault.data = jsonEncode(data);
      final offline = session();
      await expectLater(
        offline.restoreForQueue(),
        throwsA(VaultFailure.inaccessible),
      );
      expect(offline.verifiedPeerIds, isEmpty);
      expect(api.rotations, 0);
    },
  );

  test(
    'Enrollment needs no backup and never auto-approves another device',
    () async {
      final peer = api.peer = _peer((await DeviceKeys.generate()).publicKey);
      await current.rememberLogin(_grant());
      await Future.wait([current.enroll(), current.enroll()]);
      expect(api.enrollments, 1);
      expect(api.approvals, 0);
      expect(current.trusted, isTrue);
      expect(current.verified(peer), isFalse);
      expect(current.verifiedPeerIds, isEmpty);
      expect(jsonDecode(vault.data!) as Map, isNot(contains('backup')));
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  test('A stale device list cannot approve a revoked peer again', () async {
    final remote = api.peer = _peer(
      (await DeviceKeys.generate()).publicKey,
      accountSync: true,
    );
    await current.registerForAccount();
    expect(current.verifiedPeerIds, [_there]);
    api.categoryVersions.clear();
    final delayed = api.delayedResponse = Completer<void>();
    final refresh = current.refreshDevices();
    await current.revoke(remote);
    expect(current.verifiedPeerIds, isEmpty);
    delayed.complete();
    await refresh;
    expect(api.categoryVersions, ['v1']);
    expect(current.trusted, isTrue);
    expect(current.peers, isEmpty);
    expect(current.verifiedPeerIds, isEmpty);
    expect(await session().restoreForQueue(), isFalse);
    await expectLater(
      current.sealChange(_there, _operation, _edit),
      throwsA(AuthFailure.conflict),
    );
  });

  test(
    'A delayed list can still revoke this device during peer removal',
    () async {
      final remote = api.peer = _peer(
        (await DeviceKeys.generate()).publicKey,
        accountSync: true,
      );
      await current.registerForAccount();
      api.revoked = true;
      final delayed = api.delayedResponse = Completer<void>();
      final refresh = current.refreshDevices();
      await current.revoke(remote);
      delayed.complete();
      await expectLater(refresh, throwsA(AuthFailure.unauthorized));
      expect(current.trusted, isFalse);
      expect(current.verifiedPeerIds, isEmpty);
      expect(await session().restoreForQueue(), isFalse);
    },
  );

  for (final first in ['rotation', 'revocation']) {
    test(
      'Concurrent rotation and revocation keep access removed ($first first)',
      () async {
        final remote = api.peer = _peer(
          (await DeviceKeys.generate()).publicKey,
          accountSync: true,
        );
        await current.registerForAccount();
        expect(current.verifiedPeerIds, [_there]);
        final renewal = api.barrier = Completer<void>();
        final revoke = api.revocation = Completer<void>();
        final renew = current.restore();
        while (api.rotations == 0) {
          await Future<void>.delayed(Duration.zero);
        }
        final removal = current.revoke(remote);
        if (first == 'rotation') {
          renewal.complete();
          await renew;
        } else {
          revoke.complete();
          await removal;
        }
        if (!renewal.isCompleted) renewal.complete();
        if (!revoke.isCompleted) revoke.complete();
        await renew;
        await removal;
        expect(current.verifiedPeerIds, isEmpty);
        expect(current.verified(remote), isFalse);
        expect(await session().restoreForQueue(), isFalse);
        final stored = jsonDecode(vault.data!) as Map<String, dynamic>;
        expect(stored['refreshToken'], _token(4));
        expect(stored['pins'], isNot(contains(_there)));
        await expectLater(
          current.sealChange(_there, _operation, _edit),
          throwsA(AuthFailure.conflict),
        );
        await current.refreshDevices();
        expect(current.trusted, isTrue);
        expect(current.peers, isEmpty);
      },
    );
  }

  test('Profile deletion still applies after credential rotation', () async {
    await current.registerForAccount();
    final gate = api.deletion = Completer<void>();
    final deleting = current.deleteProfile();
    await current.restore();
    expect(api.rotations, 1);
    gate.complete();
    await deleting;
    expect(current.enrolled, isFalse);
    expect(vault.data, isNull);
  });

  test('Late profile deletion leaves a later login intact', () async {
    await current.registerForAccount();
    final gate = api.deletion = Completer<void>();
    final deleting = current.deleteProfile();
    await current.forget();
    await current.rememberLogin(_grant(profile: _operation, id: _there));
    final replacement = vault.data;
    gate.complete();
    await deleting;
    expect(vault.data, replacement);
    expect(current.profileId, _operation);
    expect(current.deviceId, _there);
    expect((await session().restore())?.profileId, _operation);
  });

  test('A sign-out during enrollment never publishes a key', () async {
    final pending = current.enroll();
    await current.forget();
    await expectLater(pending, throwsA(AuthFailure.unauthorized));
    expect(api.enrollments, 0);
    expect(current.enrolled, isFalse);
    expect(vault.data, isNull);
  });

  test(
    'An interrupted enrollment retries with the same key after restart',
    () async {
      await current.rememberLogin(_grant());
      api.offline = true;
      await expectLater(current.enroll(), throwsA(AuthFailure.unavailable));
      final key = api.publicKey;
      expect(key, isNotNull);
      expect(current.trusted, isFalse);
      expect(await session().restoreForQueue(), isFalse);
      final restored = session();
      await restored.restore();
      expect(restored.enrolled, isTrue);
      api.offline = false;
      await restored.enroll();
      expect(api.publicKey, key);
      expect(api.issues, 1);
      expect(restored.trusted, isTrue);
      expect(restored.verifiedPeerIds, isEmpty);
    },
  );

  for (final decision in ['verified', 'declined']) {
    test(
      'Legacy vault with $decision backup keeps the approved pair',
      () async {
        await pair();
        final saved = jsonDecode(vault.data!) as Map<String, dynamic>;
        expect(saved, isNot(contains('backup')));
        vault.data = jsonEncode({...saved, 'backup': decision});
        final restored = session();
        expect(await restored.restoreForQueue(), isTrue);
        expect(restored.verifiedPeerIds, [_there]);
        await restored.restore();
        await restored.refreshDevices();
        expect(restored.trusted, isTrue);
        expect(restored.verifiedPeerIds, [_there]);
        final updated = jsonDecode(vault.data!) as Map<String, dynamic>;
        expect(updated, isNot(contains('backup')));
        expect(updated['seed'], saved['seed']);
        expect(updated['pins'], saved['pins']);
        expect(updated['approved'], saved['approved']);
      },
    );
  }

  test(
    'A locked vault blocks publishing the key and restoring saved credentials',
    () async {
      vault.locked = true;
      await expectLater(current.enroll(), throwsA(VaultFailure.inaccessible));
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
      await current.enroll();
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
      await current.enroll();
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
      await current.enroll();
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
      await current.enroll();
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
      await current.enroll();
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
      expect(jsonDecode(vault.data!)['pins'], {_there: peer.publicKey});
    },
  );

  test(
    'One explicit read restores the same device and rotates only once',
    () async {
      await current.enroll();
      final fresh = session();
      vault.needsPrompt = true;
      await expectLater(
        fresh.restore(),
        throwsA(VaultFailure.interactionRequired),
      );
      expect(fresh.needsUnlock, isTrue);
      expect(api.rotations, 0);
      final first = fresh.restore(interactive: true);
      final second = fresh.restore(interactive: true);
      await Future.wait([first, second]);
      expect(fresh.needsUnlock, isFalse);
      expect(fresh.deviceId, _here);
      expect(vault.interactiveReads, 1);
      expect(api.rotations, 1);
      await fresh.refreshDevices();
      expect(fresh.trusted, isTrue);
    },
  );

  test(
    'Cancelling access after rotation requires a new explicit retry',
    () async {
      await pair();
      final fresh = session();
      final saved = vault.data;
      expect(await fresh.restoreForQueue(), isTrue);
      vault.promptOnWrite = true;
      final denied = throwsA(VaultFailure.interactionRequired);
      await expectLater(fresh.renewForDelivery(), denied);
      expect(fresh.needsUnlock, isTrue);
      expect(fresh.verifiedPeerIds, isEmpty);
      vault
        ..promptOnWrite = false
        ..denyPrompt = true;
      await expectLater(fresh.restore(interactive: true), denied);
      await expectLater(fresh.renewForDelivery(), denied);
      expect(vault.data, saved);
      expect(vault.interactiveReads, 1);
      expect(api.rotations, 1);

      vault.denyPrompt = false;
      final grant = await fresh.restore(interactive: true);
      expect(grant?.token, _token(2));
      expect(fresh.needsUnlock, isFalse);
      expect(fresh.verifiedPeerIds, [_there]);
      expect(vault.interactiveReads, 2);
      expect(jsonDecode(vault.data!)['refreshToken'], _token(4));
      expect(api.rotations, 1);
    },
  );

  test(
    'Unlocking offline restores only the approved queue until reconnection',
    () async {
      await pair();
      final fresh = session();
      final saved = vault.data;
      vault.needsPrompt = true;
      await expectLater(
        fresh.restoreForQueue(),
        throwsA(VaultFailure.interactionRequired),
      );
      api.offline = true;
      await expectLater(
        fresh.restore(interactive: true),
        throwsA(AuthFailure.unavailable),
      );
      expect(fresh.needsUnlock, isFalse);
      expect(fresh.trusted, isFalse);
      expect(fresh.enrolled, isFalse);
      expect(fresh.verifiedPeerIds, [_there]);
      expect(await fresh.sealChange(_there, _operation, _edit), isNotEmpty);
      expect(vault.data, saved);

      api.offline = false;
      expect((await fresh.renewForDelivery())?.token, _token(2));
      await fresh.refreshDevices();
      expect(fresh.trusted, isTrue);
      expect(fresh.verifiedPeerIds, [_there]);
      expect(vault.interactiveReads, 1);
    },
  );

  test(
    'A queue cannot rotate a different device credential after cancellation',
    () async {
      await pair();
      final fresh = session();
      expect(await fresh.restoreForQueue(), isTrue);
      vault.needsPrompt = true;
      await expectLater(
        fresh.renewForDelivery(),
        throwsA(VaultFailure.interactionRequired),
      );
      final saved = vault.data!;
      vault.data = jsonEncode({
        ...jsonDecode(saved) as Map<String, dynamic>,
        'seed': (await DeviceKeys.generate()).seed,
      });
      await expectLater(
        fresh.restore(interactive: true),
        throwsA(AuthFailure.conflict),
      );
      expect(fresh.needsUnlock, isTrue);
      expect(api.rotations, 0);
      vault.data = saved;
      expect((await fresh.restore(interactive: true))?.token, _token(2));
      expect(fresh.verifiedPeerIds, [_there]);
    },
  );

  test(
    'An unsuccessful unlock cannot replace another device on silent retry',
    () async {
      await pair();
      final fresh = session();
      vault.promptOnWrite = true;
      await expectLater(
        fresh.restore(),
        throwsA(VaultFailure.interactionRequired),
      );
      final saved = vault.data!;
      final replacement = jsonEncode({
        ...jsonDecode(saved) as Map<String, dynamic>,
        'profileId': _there,
      });
      vault
        ..promptOnWrite = false
        ..data = replacement;
      await expectLater(fresh.unlockCurrent(), throwsA(AuthFailure.conflict));
      await expectLater(
        fresh.renewForDelivery(),
        throwsA(VaultFailure.interactionRequired),
      );
      expect(vault.data, replacement);
      vault.data = saved;
      expect((await fresh.unlockCurrent()).token, _token(2));
      expect(await fresh.renewForDelivery(), isNull);
      expect(api.rotations, 1);
    },
  );

  test(
    'An explicit retry after failed persistence never reuses an old refresh',
    () async {
      await current.enroll();
      final fresh = session();
      vault.readOnly = true;
      await expectLater(fresh.restore(), throwsA(VaultFailure.inaccessible));
      vault.readOnly = false;
      await fresh.restore(interactive: true);
      expect(api.rotations, 1);
      expect(jsonDecode(vault.data!)['refreshToken'], _token(4));
    },
  );

  test('Concurrent restores share exactly one rotation and persist only the replacement', () async {
    await current.enroll();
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
      await current.enroll();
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
    await current.enroll();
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
      await current.enroll();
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
    await current.enroll();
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
      await current.enroll();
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
