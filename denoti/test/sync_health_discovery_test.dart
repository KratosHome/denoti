import 'dart:convert';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

final _origin = Uri.https('sync.example.invalid');
final _phone = SyncChange.uuid(), _mac = SyncChange.uuid();
final _today = DateTime.now().toUtc();
final _deadline = DateTime.utc(
  _today.year,
  _today.month,
  _today.day + 29,
).millisecondsSinceEpoch;

class _Vault extends DeviceVault {
  String? data;

  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String value) async => data = value;
}

class _Roster extends TrustClient {
  _Roster(this.macKey) : super(origin: _origin);

  String macKey;
  String? phoneKey;
  bool trusted = true;
  bool days = true, sessions = true;
  int? until = _deadline;

  @override
  Future<void> enrollAccount(String token, String publicKey) async =>
      phoneKey = publicKey;
  @override
  Future<String> issueRefresh(String token) async => 'refresh';
  @override
  Future<List<TrustDevice>> devices(
    String token, {
    bool attachments = false,
    String categories = 'v1',
  }) async => [
    TrustDevice(
      id: _phone,
      platform: 'ios',
      publicKey: phoneKey!,
      trusted: true,
      accountSync: true,
    ),
    TrustDevice(
      id: _mac,
      platform: 'macos',
      publicKey: macKey,
      trusted: trusted,
      accountSync: true,
      areaEntries: days,
      healthDays: days,
      workoutSessions: sessions,
      healthSupportUntil: until,
    ),
  ];

  void restart() {
    days = sessions = false;
    until = 0;
  }
}

void main() {
  late _Roster api;
  late _Vault vault;
  late TrustedSession trust;
  TrustedSession session() =>
      TrustedSession(api: api, origin: _origin, vault: vault);

  setUp(() async {
    vault = _Vault();
    api = _Roster((await DeviceKeys.generate()).publicKey);
    trust = session()
      ..begin(
        AuthResult(
          profileId: JournalTestClient.profile,
          deviceId: _phone,
          sessionId: SyncChange.uuid(),
          token: 'test',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );
    await trust.registerForAccount();
    expect(trust.supportsHealthDays(_mac), isTrue);
  });

  test('A relay restart between visits delivers new sleep alongside the paused timer', () async {
    final phone = JournalStore.memory()..restoreArea('sleep');
    addTearDown(phone.close);
    final mac = JournalTestClient(_mac, _phone)..healthDays = true;
    await mac.sync.enable();
    final packets = <(String, JournalRecord)>[];
    final sync = phone.openSync(
      profileId: JournalTestClient.profile,
      deviceId: _phone,
      peers: () => trust.verifiedPeerIds,
      supportsAreaEntries: trust.supportsAreaEntries,
      supportsHealthDays: trust.supportsHealthDays,
      seal: (_, op, bytes) async {
        packets.add((op, JournalRecord.decode(utf8.decode(bytes))));
        return Uint8List(40);
      },
    );
    addTearDown(sync.close);
    Future<void> deliver() async {
      await sync.prepare();
      for (final (id, record) in packets) {
        expect(await mac.sync.receive(_phone, id, record.bytes()), isTrue);
      }
      packets.clear();
    }

    await sync.enable();
    await deliver();
    api.restart();
    await trust.refreshDevices();
    final day = DateTime(2027, 1, 2);
    final target = WorkTarget.area('sleep', day);
    phone.startWorkTimer(target, now: day);
    phone.pauseWorkTimer(target, now: day.add(const Duration(seconds: 1)));
    await deliver();
    expect(
      mac.store.workTimer(target)?.accumulated,
      const Duration(seconds: 1),
    );
    const summary = HealthDaySummary(night: Duration(hours: 7, minutes: 57));
    final before = sync.revision.value;
    phone.updateHealthDays(
      JournalTestClient.profile,
      day,
      day,
      {day: summary},
      sleep: true,
      workouts: false,
    );
    await Future<void>.delayed(Duration.zero);
    expect(sync.revision.value, greaterThan(before));
    await deliver();
    expect(
      mac.store.healthDays(JournalTestClient.profile, day, day)[day],
      summary,
    );
    expect(mac.store.healthChanges.value, 1);
    expect(trust.supportsWorkoutSessions(_mac), isTrue);
    final restored = session();
    expect(await restored.restoreForQueue(), isTrue);
    expect(restored.supportsHealthDays(_mac), isTrue);
    expect(restored.supportsWorkoutSessions(_mac), isTrue);
    await sync.prepare();
    expect(packets, isEmpty);
  });

  test('The remembered format never outlives an explicit downgrade or missing server extension', () async {
    api.sessions = false;
    await trust.refreshDevices();
    api.restart();
    await trust.refreshDevices();
    expect(trust.supportsHealthDays(_mac), isTrue);
    expect(trust.supportsWorkoutSessions(_mac), isFalse);
    api.until = null;
    await trust.refreshDevices();
    expect(trust.supportsHealthDays(_mac), isFalse);
    api.restart();
    await trust.refreshDevices();
    expect(trust.supportsHealthDays(_mac), isFalse);
  });

  test(
    'An older server only enables the formats in its current response',
    () async {
      api.until = null;
      await trust.refreshDevices();
      expect(trust.supportsHealthDays(_mac), isTrue);
      expect(trust.supportsWorkoutSessions(_mac), isTrue);
      api.restart();
      await trust.refreshDevices();
      expect(trust.supportsAreaEntries(_mac), isFalse);
      expect(trust.supportsHealthDays(_mac), isFalse);
      expect(trust.supportsWorkoutSessions(_mac), isFalse);
      final restored = session();
      expect(await restored.restoreForQueue(), isTrue);
      expect(restored.supportsHealthDays(_mac), isFalse);
    },
  );

  test('A past deadline cannot seed an offline route, and a new announcement restores it', () async {
    api.until = DateTime.utc(2000).millisecondsSinceEpoch;
    await trust.refreshDevices();
    api.restart();
    await trust.refreshDevices();
    expect(trust.supportsHealthDays(_mac), isFalse);
    api.days = true;
    api.until = _deadline;
    await trust.refreshDevices();
    expect(trust.supportsHealthDays(_mac), isTrue);
  });

  test('The remembered format is scoped to the verified key', () async {
    api.restart();
    api.macKey = (await DeviceKeys.generate()).publicKey;
    await expectLater(trust.refreshDevices(), throwsA(AuthFailure.conflict));
    expect(trust.supportsHealthDays(_mac), isFalse);
    expect(await session().restoreForQueue(), isFalse);
  });
}
