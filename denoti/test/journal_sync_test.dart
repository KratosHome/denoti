import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _area = Area(
  id: 'books',
  name: 'Книги',
  scale: AreaScale.points,
  field: 'Private metric',
  unit: 'private unit',
);

void main() {
  late Directory dir;
  late JournalStore store;
  late Database db;
  late JournalSync sync;
  late List<String> peers;
  late Map<String, SyncChange> sent;
  final profile = SyncChange.uuid(),
      phone = SyncChange.uuid(),
      mac = SyncChange.uuid(),
      tablet = SyncChange.uuid();

  JournalSync open({ChangeSealer? seal, String? profileId, String? deviceId}) =>
      store.openSync(
        profileId: profileId ?? profile,
        deviceId: deviceId ?? phone,
        peers: () => peers,
        seal:
            seal ??
            (peer, operationId, bytes) async {
              sent[peer] = SyncChange.decode(bytes);
              final relay = RelayClient(
                localDeviceId: phone,
                peerDeviceId: peer,
                pairKey: Uint8List(32),
                saveIncoming: (_, _) async => false,
              );
              try {
                return await relay.sealChange(operationId, bytes);
              } finally {
                await relay.dispose();
              }
            },
      );

  SyncChange incoming({
    String? id,
    String? recordId,
    String? name = 'Кіно',
    int count = 1,
  }) => SyncChange(
    id: id ?? SyncChange.uuid(),
    recordId: recordId ?? SyncChange.uuid(),
    deviceId: mac,
    version: {mac: count},
    fields: {'name': name},
  );

  Future<bool> receive(SyncChange change) =>
      sync.receive(mac, change.id, change.encode());
  int count(String table) =>
      db.select('SELECT COUNT(*) AS n FROM $table').single['n'] as int;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti-journal-queue-');
    store = JournalStore.open(dir);
    db = sqlite3.open('${dir.path}/denoti.sqlite');
    peers = [mac, tablet];
    sent = {};
  });
  tearDown(() {
    db.close();
    store.close();
    dir.deleteSync(recursive: true);
  });

  test(
    'Local-only v16 journal stays untouched until explicit attachment',
    () async {
      expect(db.userVersion, 16);
      store.putArea(_area);
      expect(
        db.select("SELECT name FROM sqlite_schema WHERE name LIKE 'sync_%'"),
        isEmpty,
      );
      sync = open();
      expect(sync.pendingCount, 0);
      expect(sync.recordId(_area.id), isNull);
      expect(db.userVersion, 16);
      sync.close();
      db.execute('UPDATE sync_schema SET version=2');
      expect(() => open(), throwsStateError);
      expect(db.select('SELECT version FROM sync_schema').single['version'], 2);
      expect(store.listAreas(), contains(_area));
    },
  );

  test('An insert failure on the last recipient rolls the entire journal write back', () async {
    sync = open();
    db.execute("""
      CREATE TRIGGER fail_last BEFORE INSERT ON sync_pending
      WHEN NEW.device_id = '$tablet'
      BEGIN SELECT RAISE(ABORT, 'rollback'); END
    """);
    await expectLater(sync.saveArea(_area), throwsA(isA<SqliteException>()));
    expect(sync.revision.value, 0);
    expect(store.listAreas(), isNot(contains(_area)));
    for (final table in [
      'sync_records',
      'sync_seen',
      'sync_heads',
      'sync_pending',
    ]) {
      expect(count(table), 0, reason: table);
    }
    db.execute('DROP TRIGGER fail_last');
    final record = await sync.saveArea(_area);
    expect(sync.recordId(_area.id), record);
    expect(sync.pendingCount, 2);
    expect(sent[mac]!.id, sent[tablet]!.id);
    expect(sent[mac]!.fields, {
      'name': _area.name,
      'icon': null,
      'question': null,
    });
    final rows = db.select('SELECT ciphertext FROM sync_pending');
    expect(rows.first['ciphertext'], isNot(equals(rows.last['ciphertext'])));
    for (final row in rows) {
      final text = utf8.decode(
        row['ciphertext'] as Uint8List,
        allowMalformed: true,
      );
      expect(text, isNot(contains(_area.name)));
      expect(text, isNot(contains(_area.field)));
    }
    sync.close();
    store.close();
    store = JournalStore.open(dir);
    sync = open();
    expect(sync.pendingFor(mac), 1);
    expect(sync.pendingFor(tablet), 1);
    expect(await sync.saveArea(_area), record);
    expect(sync.pendingCount, 2);
    final same = await sync.saveArea(
      _area.copyWith(question: 'Скільки сторінок?'),
    );
    expect(same, record);
    expect(sent[mac]!.fields, {'question': 'Скільки сторінок?'});
    expect(sent[mac]!.version, {phone: 2});
    expect(sync.pendingCount, 4);
    for (final other in [
      open(profileId: SyncChange.uuid()),
      open(deviceId: SyncChange.uuid()),
    ]) {
      expect(other.pendingCount, 0);
      expect(other.recordId(_area.id), isNull);
      expect(other.conflicts, isEmpty);
      other.close();
    }
    expect(sync.pendingCount, 4);
  });

  test('Failed materialization never authorizes an ACK, retry is durable and idempotent', () async {
    sync = open();
    final change = incoming();
    db.execute("""
      CREATE TRIGGER fail_save BEFORE INSERT ON areas
      BEGIN SELECT RAISE(ABORT, 'rollback'); END
    """);
    expect(await receive(change), isFalse);
    expect(sync.areaId(change.recordId), isNull);
    expect(count('sync_seen'), 0);
    expect(count('sync_heads'), 0);
    expect(sync.revision.value, 0);
    db.execute('DROP TRIGGER fail_save');
    expect(await receive(change), isTrue);
    expect(sync.revision.value, 1);
    final local = sync.areaId(change.recordId);
    expect(store.listAreas().singleWhere((a) => a.id == local).name, 'Кіно');
    sync.close();
    store.close();
    store = JournalStore.open(dir);
    sync = open();
    expect(await receive(change), isTrue);
    expect(sync.revision.value, 0);
    expect(sync.areaId(change.recordId), local);
    expect(
      await receive(
        incoming(id: change.id, recordId: change.recordId, name: 'Other'),
      ),
      isFalse,
    );
    expect(await receive(incoming(recordId: change.recordId)), isFalse);
    expect(count('sync_seen'), 1);
    expect(sync.pendingCount, 0);
  });

  test(
    'Rejects malformed, unverified, misaddressed and impossible changes',
    () async {
      sync = open();
      final change = incoming();
      expect(await sync.receive(mac, change.id, Uint8List(32)), isFalse);
      expect(
        await sync.receive(mac, SyncChange.uuid(), change.encode()),
        isFalse,
      );
      expect(await sync.receive(tablet, change.id, change.encode()), isFalse);
      expect(await receive(incoming(name: null)), isFalse);
      expect(await receive(incoming(name: '  ')), isFalse);
      expect(
        await receive(
          SyncChange(
            id: SyncChange.uuid(),
            recordId: change.recordId,
            deviceId: mac,
            version: {phone: 1, mac: 1},
            fields: {'name': 'Forged'},
          ),
        ),
        isFalse,
      );
      peers = [tablet];
      expect(await receive(change), isFalse);
      expect(count('sync_seen'), 0);
      for (final builtin in ['work', 'sport', 'love', 'cycle', 'sleep']) {
        await expectLater(
          sync.saveArea(
            Area(id: builtin, name: 'Test', scale: AreaScale.points),
          ),
          throwsArgumentError,
        );
      }
      expect(sent, isEmpty);
    },
  );

  test(
    'Sealing fails closed on identity changes and never holds a database lock',
    () async {
      final started = Completer<void>(), resume = Completer<void>();
      sync = open(
        seal: (peer, _, _) async {
          if (!started.isCompleted) started.complete();
          await resume.future;
          return Uint8List(40);
        },
      );
      final save = sync.saveArea(_area);
      await started.future;
      db.execute('BEGIN IMMEDIATE');
      db.execute('ROLLBACK');
      peers = [mac];
      resume.complete();
      await expectLater(save, throwsStateError);
      expect(sync.pendingCount, 0);
      expect(sync.recordId(_area.id), isNull);
      expect(store.listAreas(), isNot(contains(_area)));
      sync.close();
      sync = open(seal: (_, _, _) async => throw StateError('Key unavailable'));
      await expectLater(sync.saveArea(_area), throwsStateError);
      expect(sync.pendingCount, 0);
      expect(sync.recordId(_area.id), isNull);
    },
  );

  test(
    'Stale preparation cannot overwrite another local change during encryption',
    () async {
      sync = open();
      final save = sync.saveArea(_area);
      final other = _area.copyWith(name: 'Нова назва');
      store.putArea(other);
      await expectLater(save, throwsStateError);
      expect(store.listAreas(), contains(other));
      expect(sync.recordId(_area.id), isNull);
      expect(sync.pendingCount, 0);
    },
  );

  test(
    'An early tombstone prevents a late original from resurrecting the record',
    () async {
      sync = open();
      final create = incoming();
      expect(
        await receive(
          SyncChange(
            id: SyncChange.uuid(),
            recordId: create.recordId,
            deviceId: mac,
            version: {mac: 2},
            fields: {},
            deleted: true,
          ),
        ),
        isTrue,
      );
      expect(await receive(create), isTrue);
      expect(sync.isDeleted(create.recordId), isTrue);
      expect(store.listAreas().any((a) => a.name == 'Кіно'), isFalse);
      await sync.restore(create.recordId);
      expect(store.listAreas().where((a) => a.name == 'Кіно'), hasLength(1));
      expect(sent[mac]!.version, {mac: 2, phone: 1});
      expect(sync.isDeleted(create.recordId), isFalse);
    },
  );

  test('Confirmed revocation affects only its own delivery route', () async {
    sync = open();
    final id = await sync.saveArea(_area);
    peers.remove(mac);
    sync.cancelDelivery(revokedPeer: mac);
    expect(sync.pendingFor(mac), 0);
    expect(sync.pendingFor(tablet), 1);
    expect(sync.recordId(_area.id), id);
    expect(store.listAreas(), contains(_area));
    sync.cancelDelivery();
    expect(sync.pendingCount, 0);
    expect(store.listAreas(), contains(_area));
  });

  test(
    'A stale editor and an unrelated delivery cannot undo a local change',
    () async {
      sync = open();
      final id = await sync.saveArea(_area);
      final edit = _area.copyWith(name: 'Reading');
      await sync.saveArea(edit, original: _area);
      await expectLater(
        sync.saveArea(_area.copyWith(icon: 'book'), original: _area),
        throwsStateError,
      );
      expect(store.listAreas(), contains(edit));
      final independent = edit.copyWith(name: 'Newer offline draft');
      store.putArea(independent);
      final patch = SyncChange(
        id: SyncChange.uuid(),
        recordId: id,
        deviceId: mac,
        fields: {'icon': 'star'},
        version: {mac: 1, phone: 2},
      );
      expect(await receive(patch), isFalse);
      expect(store.listAreas(), contains(independent));
      expect(count('sync_seen'), 2);
      store.putArea(edit);
      expect(await receive(patch), isTrue);
      expect(store.listAreas(), contains(edit.copyWith(icon: 'star')));
    },
  );
}
