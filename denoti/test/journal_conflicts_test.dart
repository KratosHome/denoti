import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

const _profile = '8ae8b2fb-6af3-4c43-9607-3d96c62bfd17';
const _phone = '0086e5f5-695a-4bfd-811c-195eb0adadca';
const _mac = '20dad3ee-45a0-460a-950f-6b8c16c9fc0b';

/// Each replica owns a real in-memory journal. Capture the outgoing operation
/// before sealing so tests control independent, duplicate and reordered delivery.
class _Replica {
  _Replica(String id, String peer) {
    addTearDown(store.close);
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [peer],
      seal: (destination, operationId, plaintext) async {
        final change = SyncChange.decode(plaintext);
        expect(destination, peer);
        expect(change.id, operationId);
        expect(change.deviceId, id);
        sent.add(change);
        return Uint8List(40);
      },
    );
    addTearDown(sync.close);
  }

  final store = JournalStore.memory();
  late final JournalSync sync;
  final sent = <SyncChange>[];

  Area area(String record) =>
      store.listAreas().singleWhere((area) => area.id == sync.areaId(record));

  Future<SyncChange> edit(
    String record, {
    String? name,
    String? icon,
    String? question,
  }) async {
    final updated = area(record)
        .copyWith(name: name, icon: icon, question: question);
    final size = sent.length;
    expect(await sync.saveArea(updated), record);
    expect(sent, hasLength(size + 1));
    return sent.last;
  }

  Future<void> receive(SyncChange change) async {
    expect(
      await sync.receive(change.deviceId, change.id, change.encode()),
      isTrue,
    );
  }
}

void main() {
  late _Replica phone, mac;
  late String record;

  setUp(() async {
    phone = _Replica(_phone, _mac);
    mac = _Replica(_mac, _phone);
    record = await phone.sync.saveArea(
      const Area(
        id: 'custom-reading',
        name: 'Читання',
        icon: 'book',
        question: 'Що читав?',
        scale: AreaScale.points,
      ),
    );
    await mac.receive(phone.sent.single);
    expect(mac.area(record).name, 'Читання');
  });

  test(
    'Resolving one field leaves the other open, including null clears',
    () async {
      final a = await phone.edit(record, name: 'Книжки', question: '');
      final b = await mac.edit(
        record,
        name: 'Бібліотека',
        question: 'Яку книгу?',
      );
      await phone.receive(b);
      await mac.receive(a);
      final choice = phone.sync.conflicts.singleWhere((c) => c.field == 'name');
      await phone.sync.resolve(choice, b.id);
      await mac.receive(phone.sent.last);
      final remaining = mac.sync.conflicts.single;
      expect(remaining.field, 'question');
      expect(
        remaining.variants.map((v) => v.value),
        unorderedEquals([null, 'Яку книгу?']),
      );
      await mac.sync.resolve(remaining, a.id);
      expect(mac.sent.last.fields, {'question': null});
      await phone.receive(mac.sent.last);
      for (final replica in [phone, mac]) {
        expect(replica.sync.conflicts, isEmpty);
        expect(replica.area(record).name, 'Бібліотека');
        expect(replica.area(record).question, isEmpty);
      }
    },
  );

  test(
    'Only overlapping fields conflict, then the chosen version converges',
    () async {
      final a = await phone.edit(record, name: 'Книжки', icon: 'learn');
      final b = await mac.edit(
        record,
        name: 'Бібліотека',
        question: 'Яку книгу?',
      );
      await phone.receive(b);
      await mac.receive(a);
      for (final replica in [phone, mac]) {
        final conflict = replica.sync.conflicts.single;
        expect(conflict.field, 'name');
        expect(conflict.recordId, record);
        expect(
          conflict.variants.map((v) => (v.deviceId, v.operationId, v.value)),
          unorderedEquals([
            (_phone, a.id, 'Книжки'),
            (_mac, b.id, 'Бібліотека'),
          ]),
        );
        expect(replica.area(record).icon, 'learn');
        expect(replica.area(record).question, 'Яку книгу?');
      }
      await phone.sync.resolve(phone.sync.conflicts.single, b.id);
      final resolution = phone.sent.last;
      expect(SyncChange.dominates(resolution.version, a.version), isTrue);
      expect(SyncChange.dominates(resolution.version, b.version), isTrue);
      await mac.receive(resolution);
      await mac.receive(a);
      await phone.receive(b);
      for (final replica in [phone, mac]) {
        expect(replica.sync.conflicts, isEmpty);
        expect(replica.area(record).name, 'Бібліотека');
        expect(replica.area(record).icon, 'learn');
        expect(replica.area(record).question, 'Яку книгу?');
      }
    },
  );

  test(
    'Independent edits merge without resending untouched local fields',
    () async {
      final a = await phone.edit(record, name: 'Книжки');
      final b = await mac.edit(record, question: 'Скільки сторінок?');
      expect(a.fields, {'name': 'Книжки'});
      expect(b.fields, {'question': 'Скільки сторінок?'});
      await mac.receive(a);
      await phone.receive(b);
      for (final replica in [phone, mac]) {
        expect(replica.sync.conflicts, isEmpty);
        expect(replica.area(record).name, 'Книжки');
        expect(replica.area(record).question, 'Скільки сторінок?');
      }
    },
  );

  test('A later icon does not suppress an unseen concurrent rename', () async {
    final delayed = await phone.edit(record, name: 'Театр');
    final icon = await phone.edit(record, icon: 'star');
    await mac.receive(icon);
    final local = await mac.edit(record, name: 'Музика', icon: 'book');
    expect(local.fieldVersions['name']![_phone], 1);
    expect(mac.area(record).icon, 'book');
    await mac.receive(delayed);
    await phone.receive(local);
    for (final replica in [phone, mac]) {
      expect(replica.sync.conflicts.single.field, 'name');
      expect(
        replica.sync.conflicts.single.variants.map((v) => v.value),
        unorderedEquals(['Театр', 'Музика']),
      );
      expect(replica.area(record).icon, 'book');
    }
    await mac.sync.resolve(mac.sync.conflicts.single, delayed.id);
    await phone.receive(mac.sent.last);
    expect(phone.area(record).name, 'Театр');
    expect(phone.sync.conflicts, isEmpty);
  });

  test('Late delivery cannot roll back a newer name but still fills an untouched field', () async {
    final early = await phone.edit(record, name: 'Перша', icon: 'star');
    final latest = await phone.edit(record, name: 'Остання');
    await mac.receive(latest);
    await mac.receive(early);
    await mac.receive(early);
    expect(mac.area(record).name, 'Остання');
    expect(mac.area(record).icon, 'star');
    expect(mac.sync.conflicts, isEmpty);
  });

  test(
    'Equal concurrent values and redeliveries do not need a user decision',
    () async {
      final a = await phone.edit(record, name: 'Поезія');
      final b = await mac.edit(record, name: 'Поезія');
      expect(a.id, isNot(b.id));
      for (var i = 0; i < 2; i++) {
        await mac.receive(a);
        await phone.receive(b);
      }
      expect(phone.sync.conflicts, isEmpty);
      expect(mac.sync.conflicts, isEmpty);
      final newest = await mac.edit(record, name: 'Класика');
      expect(SyncChange.dominates(newest.version, a.version), isTrue);
      expect(SyncChange.dominates(newest.version, b.version), isTrue);
      await phone.receive(newest);
      expect(phone.area(record).name, 'Класика');
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'Unknown and stale choices cannot overwrite a later conflicting edit',
    () async {
      final a = await phone.edit(record, name: 'Проза');
      final b = await mac.edit(record, name: 'Поезія');
      await phone.receive(b);
      final old = phone.sync.conflicts.single;
      final count = phone.sent.length;
      await expectLater(
        phone.sync.resolve(old, SyncChange.uuid()),
        throwsA(anyOf(isStateError, isArgumentError)),
      );
      expect(phone.sent, hasLength(count));
      final replacement = await mac.edit(record, name: 'Есе');
      await phone.receive(replacement);
      await expectLater(phone.sync.resolve(old, a.id), throwsStateError);
      expect(phone.sent, hasLength(count));
      final live = phone.sync.conflicts.single;
      expect(
        live.variants.map((v) => v.operationId),
        unorderedEquals([a.id, replacement.id]),
      );
      await phone.sync.resolve(live, replacement.id);
      await mac.receive(phone.sent.last);
      expect(mac.area(record).name, 'Есе');
      expect(phone.area(record).name, 'Есе');
      await expectLater(
        phone.sync.resolve(live, replacement.id),
        throwsStateError,
      );
    },
  );

  for (final keep in [true, false]) {
    test(
      'A concurrent edit and deletion converge when choosing keep=$keep',
      () async {
        await phone.sync.delete(record);
        final removal = phone.sent.last;
        expect(removal.deleted, isTrue);
        expect(removal.fields, isEmpty);
        final edit = await mac.edit(record, name: 'Після редагування');
        await phone.receive(edit);
        await mac.receive(removal);
        for (final replica in [phone, mac]) {
          final conflict = replica.sync.conflicts.single;
          expect(conflict.field, 'deleted');
          expect(
            conflict.variants.map((v) => (v.operationId, v.value)),
            unorderedEquals([(removal.id, '1'), (edit.id, '0')]),
          );
        }
        await phone.sync.resolve(
          phone.sync.conflicts.single,
          keep ? edit.id : removal.id,
        );
        final resolution = phone.sent.last;
        expect(resolution.deleted, !keep);
        await mac.receive(resolution);
        await mac.receive(removal);
        await phone.receive(edit);
        for (final replica in [phone, mac]) {
          expect(replica.sync.conflicts, isEmpty);
          expect(replica.sync.isDeleted(record), !keep);
          if (!keep) {
            expect(
              replica.store.listAreas().where(
                (a) => a.id == replica.sync.areaId(record),
              ),
              isEmpty,
            );
          }
        }
        if (!keep) {
          await mac.sync.restore(record);
          final restored = mac.sent.last;
          expect(restored.deleted, isFalse);
          expect(
            SyncChange.dominates(restored.version, resolution.version),
            isTrue,
          );
          await phone.receive(restored);
          await phone.receive(edit);
          await mac.receive(removal);
        }
        for (final replica in [phone, mac]) {
          expect(replica.sync.isDeleted(record), isFalse);
          expect(replica.area(record).name, 'Після редагування');
          expect(replica.sync.conflicts, isEmpty);
        }
      },
    );
  }
}
