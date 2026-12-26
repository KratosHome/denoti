import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

class _Client {
  _Client(this.id, String peer, {Directory? directory})
    : store = directory == null
          ? JournalStore.memory()
          : JournalStore.open(directory) {
    sync = store.openSync(
      profileId: profile,
      deviceId: id,
      peers: () => [peer],
      supportsAreaEntries: (_) => areas,
      supportsGoals: (_) => goals,
      seal: (target, op, bytes) async {
        expect(target, peer);
        packets.add((op, JournalRecord.decode(utf8.decode(bytes))));
        return Uint8List(40);
      },
    );
    addTearDown(close);
  }

  static final profile = SyncChange.uuid();
  final String id;
  bool areas = true, goals = true;
  final JournalStore store;
  bool _closed = false;
  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    store.close();
  }

  late final JournalSync sync;
  final packets = <(String, JournalRecord)>[];
  Iterable<JournalRecord> get records => packets.map((p) => p.$2);

  Future<void> send(_Client other) async {
    await sync.prepare();
    for (final (op, record) in packets) {
      for (var i = 0; i < 2; i++) {
        expect(
          await other.sync.receive(id, op, record.bytes()),
          isTrue,
          reason: record.kind,
        );
      }
    }
    packets.clear();
  }
}

void main() {
  final first = DateTime(2026, 12, 7),
      next = DateTime(2026, 12, 14),
      last = DateTime(2026, 12, 21);
  const entry = (mood: null, note: '');
  const walk = AreaEntry(scale: AreaScale.faces, walk: true, duration: 25);
  const work = AreaEntry(scale: AreaScale.points, note: 'Done');
  const rule = GoalRule(
    name: 'Walk',
    areaId: 'sport',
    target: 1,
    minimum: 20,
    preferences: {'park', 'friends'},
    weekdays: 5,
    reminderMinutes: 673,
  );
  late _Client a, b;
  setUp(() {
    final left = SyncChange.uuid(), right = SyncChange.uuid();
    a = _Client(left, right);
    b = _Client(right, left);
  });
  Future<void> enable() async {
    await a.sync.enable();
    await b.sync.enable();
  }

  test(
    'Templates use historical thresholds, local IDs and a permanent award',
    () async {
      b.store.saveWeeklyGoal(
        first,
        const GoalRule(name: 'Private', areaId: 'love', target: 4),
      );
      final id = a.store.saveWeeklyGoal(first, rule);
      a.store
        ..saveDay(first, entry, {'sport': walk})
        ..saveDayGoal(next, DayGoalKind.walk, 2, minutes: 30)
        ..saveDay(next, entry, {'sport': walk})
        ..saveDayGoal(first, DayGoalKind.work, 1)
        ..saveDayGoal(next, DayGoalKind.work, 2)
        ..removeDayGoal(last, DayGoalKind.work);
      await enable();
      expect(b.packets, isEmpty);
      expect(a.records.map((r) => r.kind).last, 'goalReward');
      expect(
        a.records.map((r) => r.encode()).join(),
        isNot(contains('reminder')),
      );
      await a.send(b);
      final copy = b.store
          .weeklyGoals(first)
          .singleWhere((g) => g.rule.areaId == 'sport');
      expect(copy.id, isNot(id));
      expect(copy.rule.preferences, rule.preferences);
      expect(copy.rule.weekdays, 0);
      expect(copy.rule.reminderMinutes, 1260);
      expect(copy.minutes, 25);
      expect(copy.complete, isTrue);
      expect(b.store.goalReward, (id: copy.id, monday: first));
      expect(b.store.dayGoals(next).first.dates, isEmpty);
      expect(b.store.dayGoals(next).last.target, 2);
      expect(b.store.dayGoals(last).last.active, isFalse);
      b.store
        ..saveDay(first, entry, {}, attachments: const [])
        ..saveDayGoal(next, DayGoalKind.walk, 3, minutes: 10)
        ..removeDayGoal(last, DayGoalKind.walk);
      await b.send(a);
      for (final client in [a, b]) {
        expect(client.store.dayGoals(first).first.dates, isEmpty);
        expect(client.store.dayGoals(next).first.target, 3);
        expect(client.store.dayGoals(next).first.minutes, 25);
        expect(client.store.dayGoals(last).first.active, isFalse);
        expect(client.store.goalReward?.monday, first);
        expect(client.sync.conflicts, isEmpty);
      }
      expect(a.store.weeklyGoals(next).first.rule.weekdays, 5);
      expect(a.store.weeklyGoals(next).first.rule.reminderMinutes, 673);
      await a.sync.prepare();
      expect(a.packets, isEmpty);
    },
  );

  test(
    'Local alerts stay local on new weekly versions and same-week edits',
    () async {
      a.store.saveWeeklyGoal(first, rule);
      await enable();
      await a.send(b);
      final id = b.store.weeklyGoals(first).single.id;
      b.store.saveWeeklyGoal(
        first,
        const GoalRule(
          name: 'Walk',
          areaId: 'sport',
          target: 1,
          minimum: 20,
          preferences: {'park', 'friends'},
          weekdays: 64,
          reminderMinutes: 619,
        ),
        id: id,
      );
      await b.sync.prepare();
      expect(b.packets, isEmpty);
      a.store.saveDayGoal(next, DayGoalKind.walk, 4);
      await a.send(b);
      final local = b.store.weeklyGoals(next).single.rule;
      expect(local.weekdays, 64);
      expect(local.reminderMinutes, 619);
      expect(local.target, 4);
    },
  );

  test(
    'Private and mixed histories never send a goal or an earned badge',
    () async {
      final id = a.store.saveWeeklyGoal(
        first,
        const GoalRule(name: 'Hidden', areaId: 'love', target: 1),
      );
      a.store
        ..saveDay(first, entry, {
          'love': const AreaEntry(scale: AreaScale.hearts, note: 'Hidden'),
        })
        ..saveWeeklyGoal(next, rule, id: id);
      expect(a.store.goalReward, isNotNull);
      await enable();
      expect(a.packets, isEmpty);
      b.store
        ..saveDayGoal(first, DayGoalKind.work, 1)
        ..saveDay(first, entry, {'work': work});
      await b.send(a);
      expect(a.store.goalReward?.id, id);
      expect(a.store.weeklyGoals(first).length, 2);
      await a.sync.prepare();
      expect(a.packets, isEmpty);
    },
  );

  test('Historical rewards transfer after entry correction on an archived custom area', () async {
    a.store
      ..putArea(
        const Area(id: 'read', name: 'Reading', scale: AreaScale.points),
      )
      ..saveWeeklyGoal(
        first,
        const GoalRule(name: 'Books', areaId: 'read', target: 1),
      )
      ..saveDay(first, entry, {'read': work})
      ..saveDay(first, entry, {}, attachments: const [])
      ..removeArea('read');
    await enable();
    await a.send(b);
    final g = b.store.weeklyGoals(first, includeEnded: true).single;
    expect(g.rule.areaId, isNot('read'));
    expect(g.area.name, 'Reading');
    expect(g.complete, isFalse);
    expect(b.store.goalReward, (id: g.id, monday: first));
    b.store.restoreArea(g.area.id);
    expect(b.store.weeklyGoals(first).single.id, g.id);
  });

  test('Offline edits of separate weeks merge and same-week target conflict resolves', () async {
    a.store.saveDayGoal(first, DayGoalKind.work, 1);
    await enable();
    await a.send(b);
    a.store.saveDayGoal(next, DayGoalKind.work, 2);
    b.store.saveDayGoal(last, DayGoalKind.work, 3);
    await a.send(b);
    await b.send(a);
    for (final client in [a, b]) {
      expect(client.store.dayGoals(next).last.target, 2);
      expect(client.store.dayGoals(last).last.target, 3);
      expect(client.sync.conflicts, isEmpty);
    }
    a.store.saveDayGoal(next, DayGoalKind.work, 4);
    b.store.saveDayGoal(next, DayGoalKind.work, 5);
    await a.send(b);
    await b.send(a);
    final conflict = b.sync.conflicts.single;
    expect(conflict.field, 'target');
    expect(conflict.title, contains('2026-12-14'));
    await b.sync.resolve(
      conflict,
      conflict.variants.singleWhere((v) => v.value == '4').operationId,
    );
    await b.send(a);
    expect(a.sync.conflicts, isEmpty);
    expect(b.sync.conflicts, isEmpty);
    expect(b.store.dayGoals(next).last.target, 4);
  });

  test('Two offline first rewards converge on the earlier week', () async {
    a.store
      ..saveDayGoal(next, DayGoalKind.walk, 1)
      ..saveDay(next, entry, {'sport': walk});
    b.store
      ..saveDayGoal(first, DayGoalKind.work, 1)
      ..saveDay(first, entry, {'work': work});
    await enable();
    await a.send(b);
    await b.send(a);
    await a.send(b);
    for (final client in [a, b]) {
      expect(client.store.goalReward?.monday, first);
      expect(
        client.store.goalReward?.id,
        client.store.weeklyGoals(first).single.id,
      );
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test(
    'A week completed by merging saved entries also publishes the reward',
    () async {
      a.store.saveDayGoal(first, DayGoalKind.work, 2);
      await enable();
      await a.send(b);
      a.store.saveDay(first, entry, {'work': work});
      b.store.saveDay(DateTime(2026, 12, 8), entry, {'work': work});
      await a.send(b);
      await b.sync.prepare();
      expect(b.records.map((r) => r.kind), contains('goalReward'));
      await b.send(a);
      expect(a.store.weeklyGoals(first).single.complete, isTrue);
      expect(a.store.goalReward?.monday, first);
    },
  );

  test(
    'Version identity, references, alternatives, dates and ranges are checked',
    () async {
      a.store.saveWeeklyGoal(first, rule);
      await enable();
      final parent = a.records.singleWhere((r) => r.kind == 'goal');
      final version = a.records.singleWhere((r) => r.kind == 'goalVersion');
      Future<bool> accept(JournalRecord record) =>
          b.sync.receive(a.id, SyncChange.uuid(), record.bytes());
      expect(await accept(version), isFalse);
      expect(await accept(parent.edit(a.id, {'stop': '2026-12-08'})), isFalse);
      expect(await accept(parent), isTrue);
      for (final patch in <JournalFields>[
        {'monday': '2026-12-08'},
        {'monday': '2026-12-14'},
        {'goal': SyncChange.uuid()},
        {'rule': '["Hidden","love",0]'},
        {'rule': '["Bad","work",20]'},
        {'rule': '["","sleep",0]'},
        {'rule': '["Bad","sport",1]'},
        {'target': '0'},
        {'target': '08'},
        {'preferences': '8'},
      ]) {
        expect(await accept(version.edit(a.id, patch)), isFalse);
      }
      expect(await accept(version.edit(a.id, {}, deleted: true)), isFalse);
      expect(b.store.weeklyGoals(first), isEmpty);
      expect(await accept(version), isTrue);
      expect(b.store.weeklyGoals(first).single.rule.target, 1);
    },
  );

  test(
    'Goal queues require both features and are seeded once on upgrade',
    () async {
      a.areas = false;
      a.store.saveDayGoal(first, DayGoalKind.work, 4);
      await enable();
      expect(a.packets, isEmpty);
      a.areas = true;
      a.goals = false;
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      a.goals = true;
      await a.send(b);
      expect(b.store.dayGoals(first).last.target, 4);
      expect(a.sync.pendingCount, 2);
      a.goals = false;
      await a.sync.prepare();
      expect(a.sync.pendingCount, 0);
      a.goals = true;
      await a.send(b);
      expect(b.store.weeklyGoals(first), hasLength(1));
      await a.sync.prepare();
      expect(a.packets, isEmpty);
    },
  );

  test(
    'Rules arriving after local progress earn a reward without editing again',
    () async {
      a.store.saveDayGoal(first, DayGoalKind.work, 1);
      b.store.saveDay(first, entry, {'work': work});
      await enable();
      await a.send(b);
      expect(b.store.weeklyGoals(first).single.complete, isTrue);
      expect(b.store.goalReward?.monday, first);
      await b.sync.prepare();
      expect(b.records.map((r) => r.kind), contains('goalReward'));
    },
  );

  test(
    'A later stricter rule blocks a provisional award during bootstrap',
    () async {
      a.store
        ..saveDayGoal(first, DayGoalKind.work, 1)
        ..saveDayGoal(next, DayGoalKind.work, 2);
      b.store.saveDay(next, entry, {'work': work});
      await enable();
      await a.send(b);
      expect(b.store.weeklyGoals(next).single.complete, isFalse);
      expect(b.store.goalReward, isNull);
    },
  );

  test(
    'No stale goal version is seeded after a move into a private area',
    () async {
      a.goals = false;
      final id = a.store.saveWeeklyGoal(first, rule);
      await enable();
      a.store.saveWeeklyGoal(
        first,
        const GoalRule(name: 'Private', areaId: 'love', target: 2),
        id: id,
      );
      a.goals = true;
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      a.store.saveWeeklyGoal(first, rule, id: id);
      await a.send(b);
      expect(b.store.weeklyGoals(first).single.rule.name, rule.name);
    },
  );

  test(
    'Withdrawal discards queued goal packets without touching entries',
    () async {
      final id = a.store.saveWeeklyGoal(first, rule);
      a.store.saveDay(first, entry, {'sport': walk});
      await enable();
      expect(a.sync.pendingCount, 4);
      a.packets.clear();
      a.store.saveWeeklyGoal(
        first,
        const GoalRule(name: 'Private', areaId: 'love', target: 1),
        id: id,
      );
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      expect(a.sync.pendingCount, 1);
      a.store.saveWeeklyGoal(first, rule, id: id);
      await a.sync.prepare();
      expect(a.records.map((r) => r.kind), [
        'goal',
        'goalVersion',
        'goalReward',
      ]);
      expect(a.sync.pendingCount, 4);
    },
  );

  test(
    'Reopening a synced journal keeps goal mappings and replays no history',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-goals-');
      addTearDown(() => dir.deleteSync(recursive: true));
      b = _Client(b.id, a.id, directory: dir);
      a.store
        ..saveWeeklyGoal(first, rule)
        ..saveDay(first, entry, {'sport': walk});
      await enable();
      await a.send(b);
      final id = b.store.weeklyGoals(first).single.id;
      // The existing local entries can complete the incoming rule. Flush
      // that locally earned badge before measuring work caused by a reopen.
      await b.send(a);
      final pending = b.sync.pendingCount;
      b.close();
      b = _Client(b.id, a.id, directory: dir);
      expect(b.sync.enabled, isTrue);
      await b.sync.prepare();
      expect(b.packets, isEmpty);
      expect(b.sync.pendingCount, pending);
      expect(b.store.goalReward, (id: id, monday: first));
      b.store.endWeeklyGoal(next, id);
      await b.send(a);
      expect(a.store.weeklyGoals(next), isEmpty);
      expect(a.store.weeklyGoals(first).single.complete, isTrue);
    },
  );
}
