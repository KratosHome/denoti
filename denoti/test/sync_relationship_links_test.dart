import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final mon = DateTime(2026, 12, 21);
  final tue = DateTime(2026, 12, 22);
  final wed = DateTime(2026, 12, 23);
  late JournalTestClient a, b;
  JournalTestClient open(String id, String peer) => JournalTestClient(id, peer)
    ..reminders = true
    ..counter = true
    ..relationships = true;
  setUp(() {
    final left = SyncChange.uuid(), right = SyncChange.uuid();
    a = open(left, right);
    b = open(right, left);
  });

  Future<void> enable() async {
    await a.sync.enable();
    await b.sync.enable();
  }

  PlanDraft task(
    DateTime day,
    String? area, {
    bool daily = false,
    int? alert,
  }) => PlanDraft(
    title: 'Вечеря',
    start: day,
    minutes: 1020,
    areaId: area,
    notifyBefore: alert,
    rule: Recurrence(unit: daily ? RepeatUnit.day : RepeatUnit.once),
  );
  PlanOccurrence item(JournalTestClient client, DateTime day) =>
      client.store.plansBetween(day, day).single;
  Iterable<JournalRecord> links(JournalTestClient client) =>
      client.records.where((r) => r.kind == 'relationshipLink');
  Future<bool> accept(JournalRecord record, [String? operation]) =>
      b.sync.receive(a.id, operation ?? SyncChange.uuid(), record.bytes());

  test(
    'A compatible upgrade sends only the missing relationship link',
    () async {
      a.relationships = false;
      b.relationships = false;
      a.store.addPlan(task(mon, 'love'));
      b.store.removeArea('love');
      await enable();
      final plan = a.records.single;
      expect(plan.kind, 'plan');
      expect(plan.encode(), isNot(contains('love')));
      await a.send(b);
      expect(item(b, mon).plan.areaId, isNull);

      a.relationships = b.relationships = true;
      await a.sync.prepare();
      final link = a.records.single;
      expect(link.kind, 'relationshipLink');
      expect(link.values(), {
        'plan': plan.id,
        'slot': 'start:2026-12-21',
        'linked': '1',
      });
      expect(link.encode(), isNot(matches('love|cycle|Вечеря')));
      await a.send(b);
      expect(item(b, mon).plan.areaId, 'love');
      expect(b.store.listAreas().any((area) => area.id == 'love'), isFalse);
      expect(b.store.trackerSettings.counter, isFalse);
      await a.sync.prepare();
      expect(a.records, isEmpty);
    },
  );

  test(
    'History, the first override and later exceptions keep separate links',
    () async {
      a.store.addPlan(task(mon, 'love', daily: true, alert: 10));
      a.store.updatePlan(
        item(a, mon),
        task(mon, 'love', daily: true, alert: 5),
        onlyThis: true,
      );
      a.store.updatePlan(
        item(a, tue),
        task(tue, 'work', daily: true),
        onlyThis: false,
      );
      a.store.updatePlan(
        item(a, wed),
        task(wed, 'love', daily: true),
        onlyThis: true,
      );
      await enable();
      expect(
        links(a).map((r) => r.values()['slot']),
        unorderedEquals([
          'start:2026-12-21',
          'day:2026-12-21',
          'day:2026-12-23',
        ]),
      );
      final stale = links(a)
          .firstWhere((r) => r.values()['slot'] == 'day:2026-12-23');
      await a.send(b);
      expect(item(b, mon).series.areaId, 'love');
      expect(item(b, mon).plan.areaId, 'love');
      expect(item(b, mon).plan.notifyBefore, 5);
      expect(item(b, mon).series.notifyBefore, 10);
      expect(item(b, tue).plan.areaId, 'work');
      expect(item(b, wed).plan.areaId, 'love');
      b.store.updatePlan(
        item(b, mon),
        task(mon, null, daily: true, alert: 5),
        onlyThis: true,
      );
      await b.send(a);
      expect(item(a, mon).plan.areaId, isNull);
      expect(item(a, mon).series.areaId, 'love');
      a.store.removePlan(item(a, wed), onlyThis: true);
      await a.send(b);
      expect(await accept(stale), isTrue);
      expect(b.store.plansBetween(wed, wed), isEmpty);
      expect(item(b, tue).plan.areaId, 'work');
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test(
    'An early link retries after its parent or a public area change',
    () async {
      a.store.addPlan(task(mon, 'love'));
      await enable();
      final early = a.packets.singleWhere(
        (p) => p.$2.kind == 'relationshipLink',
      );
      expect(await accept(early.$2, early.$1), isFalse);
      await a.send(b);
      expect(item(b, mon).plan.areaId, 'love');
      a.store.updatePlan(item(a, mon), task(mon, 'work'), onlyThis: false);
      await a.send(b);
      expect(item(b, mon).plan.areaId, 'work');
      await b.sync.prepare();
      expect(links(b), isEmpty);
      expect(await accept(early.$2), isTrue);
      expect(item(b, mon).plan.areaId, 'work');

      a.store.updatePlan(item(a, mon), task(mon, 'love'), onlyThis: false);
      await a.sync.prepare();
      final beforePlan = a.packets.singleWhere(
        (p) => p.$2.kind == 'relationshipLink',
      );
      expect(await accept(beforePlan.$2, beforePlan.$1), isFalse);
      expect(item(b, mon).plan.areaId, 'work');
      await a.send(b);
      expect(item(b, mon).plan.areaId, 'love');
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test(
    'Moved links survive reordered packets and stale ones cannot revive a task',
    () async {
      a.store.addPlan(task(mon, 'love'));
      await enable();
      final original = links(a).single;
      await a.send(b);
      a.store.updatePlan(item(a, mon), task(tue, 'love'), onlyThis: false);
      await a.sync.prepare();
      final moved = a.packets.singleWhere(
        (p) => p.$2.kind == 'relationshipLink' && !p.$2.deleted,
      );
      expect(await accept(moved.$2, moved.$1), isFalse);
      await a.send(b);
      expect(await accept(original), isTrue);
      expect(item(b, tue).plan.areaId, 'love');
      expect(b.store.plansBetween(mon, mon), isEmpty);
      a.store.updatePlan(item(a, tue), task(wed, null), onlyThis: false);
      await a.sync.prepare();
      final unlink = links(a).singleWhere((r) => !r.deleted);
      expect(unlink.values()['linked'], '0');
      await a.send(b);
      expect(item(b, wed).plan.areaId, isNull);
      a.store.removePlan(item(a, wed), onlyThis: false);
      await a.send(b);
      expect(await accept(moved.$2), isTrue);
      expect(b.store.plansBetween(mon, wed), isEmpty);
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test(
    'Reusing a previous date accepts the new link without a deletion conflict',
    () async {
      a.store.addPlan(task(mon, 'love'));
      await enable();
      final original = links(a).single;
      await a.send(b);
      a.store.updatePlan(item(a, mon), task(tue, 'love'), onlyThis: false);
      await a.send(b);
      a.store.updatePlan(item(a, tue), task(mon, 'love'), onlyThis: false);
      await a.sync.prepare();
      final restored = a.packets.singleWhere(
        (p) => p.$2.kind == 'relationshipLink' && !p.$2.deleted,
      );
      expect(await accept(restored.$2, restored.$1), isFalse);
      await a.send(b);
      expect(item(b, mon).plan.areaId, 'love');
      expect(b.sync.conflicts, isEmpty);
      a.store.updatePlan(item(a, mon), task(mon, null), onlyThis: false);
      await a.sync.prepare();
      expect(a.records.single.kind, 'relationshipLink');
      await a.send(b);
      expect(await accept(original), isTrue);
      expect(item(b, mon).plan.areaId, isNull);
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test(
    'An older peer cannot silently restore a link removed during a move',
    () async {
      a.store.addPlan(task(mon, 'love'));
      await enable();
      await a.send(b);
      a.relationships = b.relationships = false;
      await a.sync.prepare();
      await b.sync.prepare();
      a.store.updatePlan(item(a, mon), task(tue, null), onlyThis: false);
      await a.send(b);
      expect(item(b, tue).plan.areaId, 'love');

      a.relationships = b.relationships = true;
      await a.sync.prepare();
      await b.sync.prepare();
      await b.send(a);
      await a.send(b);
      expect(a.sync.conflicts.single.field, 'linked');
      final conflict = b.sync.conflicts.single;
      expect(conflict.field, 'linked');
      final unlink = conflict.variants.singleWhere((v) => v.deviceId == a.id);
      await b.sync.resolve(conflict, unlink.operationId);
      await b.send(a);
      for (final peer in [a, b]) {
        expect(item(peer, tue).plan.areaId, isNull);
        expect(peer.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Malformed values and conflicting identities never change the slot',
    () async {
      a.store.addPlan(task(mon, 'love'));
      await enable();
      final link = links(a).single;
      await a.send(b);
      for (final patch in <JournalFields>[
        {'linked': 'love'},
        {'linked': null},
        {'linked': '2'},
        {'plan': SyncChange.uuid()},
        {'slot': 'day:2026-12-21'},
        {'slot': 'start:2026-02-31'},
        {'slot': 'other:2026-12-21'},
      ]) {
        expect(await accept(link.edit(a.id, patch)), isFalse, reason: '$patch');
      }
      final valid = link.edit(a.id, {'linked': '0'});
      final bad = link.edit(SyncChange.uuid(), {'linked': '2'});
      expect(await accept(valid.merge(bad, b.id)), isFalse);
      final left = link.edit(a.id, {'slot': 'start:2026-12-21'});
      final right = link.edit(SyncChange.uuid(), {'slot': 'day:2026-12-21'});
      expect(await accept(left.merge(right, b.id)), isFalse);
      expect(item(b, mon).plan.areaId, 'love');
      expect(b.sync.conflicts, isEmpty);
    },
  );
}
