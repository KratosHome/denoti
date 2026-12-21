import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _daily = {
  'period': 'day',
  'minutes': 60,
  'enabled': true,
  'notifyBefore': 5,
};
final _profile = SyncChange.uuid();

class _Peer {
  _Peer(this.id, String destination, this.store) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [destination],
      supportsAppRules: (peer) => peer == destination && compatible,
      seal: (peer, operation, bytes) async {
        expect(peer, destination);
        packets.add((operation, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(store.close);
    addTearDown(sync.close);
  }

  final String id;
  final JournalStore store;
  late final JournalSync sync;
  bool compatible = true;
  final packets = <(String, Uint8List)>[];
  Iterable<JournalRecord> get rules => packets
      .map((p) => JournalRecord.decode(utf8.decode(p.$2)))
      .where((r) => r.kind == 'appRule');

  Future<void> send(_Peer other) async {
    await sync.prepare();
    for (final (operation, bytes) in packets) {
      expect(await other.sync.receive(id, operation, bytes), isTrue);
      expect(await other.sync.receive(id, operation, bytes), isTrue);
    }
    packets.clear();
  }
}

void main() {
  final day = DateTime(2026, 12, 21);
  late _Peer phone, mac;
  late Directory directory;

  setUp(() async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    directory = Directory.systemTemp.createTempSync('denoti-rules-');
    addTearDown(() => directory.deleteSync(recursive: true));
    phone = _Peer(a, b, JournalStore.open(directory));
    mac = _Peer(b, a, JournalStore.memory());
    await phone.sync.enable();
    await mac.sync.enable();
    await phone.send(mac);
    await mac.send(phone);
  });

  test('Rule references follow the receiving journal while app bindings stay local', () async {
    mac.store.addPlan(PlanDraft(title: 'Other', start: day, minutes: 60));
    final plan = phone.store.addPlan(
      PlanDraft(title: 'Read', start: day, minutes: 120),
    );
    final rule = phone.sync.saveAppRule(
      name: 'Reading',
      settings: _daily,
      planId: plan,
    );
    const localId = 'com.private.reader';
    phone.sync.bindAppRule(localId, rule);
    await phone.sync.prepare();
    final wire = phone.rules.single.encode();
    for (final private in [localId, 'restrictAccess', 'usedMs', 'bundleID']) {
      expect(wire, isNot(contains(private)));
    }
    await phone.send(mac);
    final copy = mac.sync.appRules.single;
    expect(copy.id, rule.id);
    expect(copy.settings, _daily);
    expect(copy.unavailableLink, isFalse);
    expect(copy.planId, isNot(plan));
    expect(mac.store.latestPlan(copy.planId!)!.title, 'Read');
    expect(mac.sync.boundAppRule(localId), isNull);
    mac.sync.bindAppRule('reader.exe', copy);
    phone.sync.unbindAppRule(localId);
    expect(phone.sync.boundAppRule(localId), isNull);
    expect(mac.sync.boundAppRule('reader.exe')?.id, rule.id);
    expect(mac.sync.appRulePending('reader.exe'), isFalse);
    const area = Area(
      id: 'local-reading',
      name: 'Reading',
      scale: AreaScale.points,
    );
    phone.store.putArea(area);
    phone.sync.saveAppRule(
      id: rule.id,
      name: 'Focus',
      settings: _daily,
      areaId: area.id,
    );
    await phone.send(mac);
    final mapped = mac.store.listAreas().singleWhere(
      (a) => a.name == area.name,
    );
    expect(mapped.id, isNot(area.id));
    expect(mac.sync.appRules.single.areaId, mapped.id);
    expect(mac.sync.appRulePending('reader.exe'), isTrue);
    expect(() => mac.sync.bindAppRule('reader.exe', copy), throwsStateError);
    mac.sync.bindAppRule('reader.exe', mac.sync.appRules.single);
    expect(mac.sync.appRulePending('reader.exe'), isFalse);
    phone.sync.deleteAppRule(rule.id);
    await phone.send(mac);
    expect(mac.sync.appRules, isEmpty);
    expect(mac.sync.boundAppRule('reader.exe'), isNull);
  });

  test(
    'Concurrent limit edits remain intact until the user resolves them',
    () async {
      final original = mac.sync.saveAppRule(name: 'Focus', settings: _daily);
      await mac.send(phone);
      const week = {'period': 'week', 'minutes': 180, 'enabled': false};
      const range = {
        'period': 'custom',
        'start': 20261231,
        'end': 20270101,
        'minutes': 45,
        'enabled': true,
      };
      mac.sync.saveAppRule(id: original.id, name: 'Focus', settings: week);
      phone.sync.saveAppRule(id: original.id, name: 'Focus', settings: range);
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final conflict = phone.sync.conflicts.single;
      expect(conflict.kind, 'appRule');
      expect(mac.sync.appRules.single.conflicted, isTrue);
      final choice = conflict.variants.singleWhere(
        (v) => v.deviceId == phone.id,
      );
      await phone.sync.resolve(conflict, choice.operationId);
      await phone.send(mac);
      for (final peer in [phone, mac]) {
        expect(peer.sync.conflicts, isEmpty);
        expect(peer.sync.appRules.single.settings, range);
      }
    },
  );

  test(
    'Older clients receive the journal and gain the rule baseline on upgrade',
    () async {
      phone.compatible = false;
      expect(phone.sync.hasAppRulePeers, isFalse);
      phone.sync.saveAppRule(name: 'Focus', settings: _daily, areaId: 'work');
      phone.store.save(day, (mood: 4, note: 'Today'));
      await phone.sync.prepare();
      expect(phone.rules, isEmpty);
      await phone.send(mac);
      expect(mac.store.readBetween(day, day)[day]?.note, 'Today');
      expect(mac.sync.appRules, isEmpty);
      phone.compatible = true;
      await phone.send(mac);
      expect(mac.sync.appRules.single.areaId, 'work');
      await phone.sync.prepare();
      expect(phone.rules, isEmpty);
    },
  );

  test(
    'A downgrade cancels rule packets and replaces only the uploaded one',
    () async {
      final db = sqlite3.open('${directory.path}/denoti.sqlite');
      addTearDown(db.close);
      phone.store.save(day, (mood: 4, note: 'Keep this'));
      await phone.sync.prepare();
      final ordinary = phone.packets.single.$1;
      phone.packets.clear();
      phone.sync.saveAppRule(name: 'Focus', settings: _daily);
      phone.sync.saveAppRule(name: 'Reading', settings: _daily);
      await phone.sync.prepare();
      expect(phone.rules, hasLength(2));
      final queued = phone.packets.first.$1;
      db.execute(
        'UPDATE sync_pending SET queued_until=? WHERE operation_id=?',
        [
          DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch,
          queued,
        ],
      );
      phone.compatible = false;
      await phone.sync.prepare();
      expect(
        db
            .select('SELECT operation_id FROM sync_pending')
            .single['operation_id'],
        ordinary,
      );
      expect(
        db
            .select('SELECT operation_id FROM sync_replacements')
            .single['operation_id'],
        queued,
      );
      phone.packets.clear();
      phone.compatible = true;
      await phone.sync.prepare();
      expect(phone.rules, hasLength(2));
      expect(phone.packets, hasLength(2));
    },
  );

  test('Invalid incoming fields cannot replace a saved rule', () async {
    phone.sync.saveAppRule(name: 'Read', settings: _daily);
    await phone.sync.prepare();
    final initial = phone.rules.single;
    await phone.send(mac);
    for (final change in [
      {'link': 'area:love'},
      {'link': 'plan:1'},
      {'name': '   '},
      {
        'limit': jsonEncode({..._daily, 'restrictAccess': true}),
      },
      {
        'limit': jsonEncode({..._daily, 'usedMs': 123}),
      },
    ]) {
      final packet = initial.edit(phone.id, change);
      expect(
        await mac.sync.receive(phone.id, SyncChange.uuid(), packet.bytes()),
        isFalse,
      );
    }
    expect(mac.sync.appRules.single.name, 'Read');
    expect(mac.sync.appRules.single.settings, _daily);
    expect(mac.sync.conflicts, isEmpty);
  });

  test(
    'Private links, invalid limits and device-only data are rejected',
    () async {
      for (final area in ['cycle', 'love']) {
        expect(
          () => phone.sync.saveAppRule(
            name: 'Private',
            settings: _daily,
            areaId: area,
          ),
          throwsFormatException,
        );
      }
      expect(
        () => phone.sync.saveAppRule(name: '   ', settings: _daily),
        throwsFormatException,
      );
      for (final extra in [
        {'usedMs': 500},
        {'restrictAccess': true},
        {'period': 'week', 'minutes': 10081},
        {'period': 'custom', 'start': 20260229, 'end': 20260301},
        {'notifyBefore': 60},
      ]) {
        expect(
          () => phone.sync.saveAppRule(
            name: 'Invalid',
            settings: {..._daily, ...extra},
          ),
          throwsFormatException,
        );
      }
      await phone.sync.prepare();
      expect(phone.rules, isEmpty);
      expect(phone.sync.appRules, isEmpty);
    },
  );

  test('Disabling sync prevents further rule writes and delivery', () async {
    final rule = phone.sync.saveAppRule(name: 'Focus', settings: _daily);
    phone.sync.bindAppRule('local', rule);
    await phone.sync.disable();
    expect(phone.sync.appRules, isEmpty);
    expect(
      () => phone.sync.saveAppRule(name: 'Offline', settings: _daily),
      throwsStateError,
    );
    await phone.sync.prepare();
    expect(phone.rules, isEmpty);
    expect(phone.sync.pendingCount, 0);
    await phone.sync.enable();
    expect(phone.sync.boundAppRule('local'), isNull);
  });
}
