import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 12, 30);
  final phone = SyncChange.uuid(), otherPhone = SyncChange.uuid();
  late JournalSync mac;
  late List<(String, List<dynamic>)> offered;
  Completer<void>? seal, started;

  setUp(() async {
    final store = JournalStore.memory();
    offered = [];
    seal = started = null;
    mac = store.openSync(
      profileId: SyncChange.uuid(),
      deviceId: SyncChange.uuid(),
      peers: () => [phone, otherPhone],
      supportsScreenTime: (_) => true,
      seal: (target, _, bytes) async {
        final raw = utf8.decode(bytes);
        if (raw.startsWith('S1/')) {
          offered.add((target, jsonDecode(raw.substring(3)) as List));
          if (seal != null && !started!.isCompleted) {
            started!.complete();
            await seal!.future;
          }
        }
        return Uint8List(40);
      },
    );
    addTearDown(() {
      mac.close();
      store.close();
    });
    await mac.enable();
    mac.setScreenSharing(true, UsageSource.mac, today);
    mac.updateTrackedTime(UsageSource.mac, {
      20261230: 1200000,
    }, consent: mac.screenConsent!);
  });

  Future<void> receive(String from, int rev, List<Object?> fields) async {
    final data = utf8.encode('S1/${jsonEncode([rev, ...fields])}');
    expect(await mac.receive(from, SyncChange.uuid(), data), isTrue);
  }

  test(
    'Two iPhones see only Mac totals, with distinct recipient consent',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      await receive(phone, 1, [
        a,
        mac.screenConsent,
        'iPhone',
        {'20261230': 600000},
      ]);
      await receive(otherPhone, 1, [
        b,
        mac.screenConsent,
        'iPhone',
        {'20261230': 900000},
      ]);
      await mac.prepare();
      expect(mac.screenSummaries, hasLength(3));
      expect(offered, hasLength(2));
      for (final (peer, packet) in offered) {
        expect(packet.skip(2), [
          peer == phone ? a : b,
          'mac',
          {'20261230': 1200000},
        ]);
      }
      await receive(phone, 2, [null, null]);
      expect(mac.screenSummaries, hasLength(2));
      expect(mac.screenSummaries.last.days, {20261230: 900000});
    },
  );

  test('Fresh peer consent cannot displace an undelivered opt-out', () async {
    await receive(phone, 1, [SyncChange.uuid(), null]);
    await mac.prepare();
    mac.setScreenSharing(false, UsageSource.mac, today);
    await mac.prepare();
    offered.clear();
    await receive(phone, 2, [SyncChange.uuid(), null]);
    await mac.prepare();
    expect(offered.single.$1, phone);
    expect(offered.single.$2.skip(1), [null, null]);
    offered.clear();
    await mac.prepare();
    expect(offered, isEmpty);
  });

  test(
    'Consent, offline edits, restart, retries and withdrawal on two stores',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-screen-pair-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final saved = <(String, Uint8List)>[];
      late JournalStore store;
      late JournalSync mobile;
      var compatible = false;
      void open() {
        store = JournalStore.open(dir);
        mobile = store.openSync(
          profileId: mac.profileId,
          deviceId: phone,
          peers: () => [mac.deviceId],
          supportsScreenTime: (_) => compatible,
          seal: (target, op, bytes) async {
            if (utf8.decode(bytes).startsWith('S1/')) saved.add((op, bytes));
            return Uint8List(40);
          },
        );
      }

      void close() {
        mobile.close();
        store.close();
      }

      Future<void> sendToPhone() async {
        await mac.prepare();
        final packet = offered.lastWhere((e) => e.$1 == phone).$2;
        expect(
          await mobile.receive(
            mac.deviceId,
            SyncChange.uuid(),
            utf8.encode('S1/${jsonEncode(packet)}'),
          ),
          isTrue,
        );
      }

      Future<void> deliver((String, Uint8List) packet) async {
        expect(await mac.receive(phone, packet.$1, packet.$2), isTrue);
      }

      open();
      addTearDown(close);
      await mobile.enable();
      await sendToPhone();
      expect(offered.first.$2, hasLength(3));
      expect(mobile.screenSummaries, isEmpty);
      mobile.setScreenSharing(true, UsageSource.iPhone, today);
      mobile.setPhoneTime(today, 10, today: today);
      await mobile.prepare();
      expect(saved, isEmpty);
      compatible = true;
      await mobile.prepare();
      final first = saved.single;
      await deliver(first);
      await deliver(first);
      await sendToPhone();
      int sum(JournalSync client) => client.screenSummaries.fold<int>(
        0,
        (acc, s) => acc + s.days[20261230]!,
      );
      expect(sum(mac), 1800000);
      expect(sum(mobile), 1800000);
      mobile.setPhoneTime(today, 15, today: today);
      close();
      open();
      expect(mobile.enabled, isTrue);
      expect(sum(mobile), 2100000);
      await mobile.prepare();
      await deliver(saved.last);
      await deliver((SyncChange.uuid(), first.$2));
      expect(sum(mac), 2100000);
      final last = saved.last;
      mobile.setScreenSharing(false, UsageSource.iPhone, today);
      await mobile.prepare();
      await deliver(saved.last);
      await deliver((SyncChange.uuid(), last.$2));
      expect(mac.screenSummaries, hasLength(1));
      expect(sum(mac), 1200000);
      expect(mobile.screenSummaries, isEmpty);
      await mobile.disable();
      await mobile.enable();
      expect(mobile.sharingScreenTime, isFalse);
    },
  );

  test(
    'Opt-out during sealing leaves no stale ciphertext in the outbox',
    () async {
      await receive(phone, 1, [SyncChange.uuid(), null]);
      await receive(otherPhone, 1, [SyncChange.uuid(), null]);
      seal = Completer<void>();
      started = Completer<void>();
      final work = mac.prepare();
      await started!.future;
      mac.setScreenSharing(false, UsageSource.mac, today);
      seal!.complete();
      await work;
      expect(mac.screenSummaries, isEmpty);
      expect(mac.pendingCount, lessThanOrEqualTo(1));
      await mac.prepare();
      expect(
        offered.where((e) => e.$2[1] == null).map((e) => e.$1),
        unorderedEquals([phone, otherPhone]),
      );
      expect(mac.pendingCount, 2);
    },
  );
}
