import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

void main() {
  final mon = DateTime(2026, 12, 21);
  final tue = DateTime(2026, 12, 22);
  final next = DateTime(2026, 12, 28);
  late JournalTestClient a, b;
  setUp(() {
    final left = SyncChange.uuid(), right = SyncChange.uuid();
    a = JournalTestClient(left, right)..reminders = true;
    b = JournalTestClient(right, left)..reminders = true;
  });

  Future<void> start() async {
    await a.sync.enable();
    await b.sync.enable();
  }

  ReminderDraft reminder({
    String name = 'Water',
    String? area,
    String? sound,
    int minutes = 545,
  }) => ReminderDraft(
    title: name,
    start: mon,
    times: [1100, minutes],
    rule: Recurrence(
      unit: RepeatUnit.month,
      ordinal: -1,
      weekdays: {1, 3},
      count: 6,
    ),
    areaId: area,
    sound: sound,
  );

  PlanDraft task(DateTime date, int? lead, {bool repeats = false}) => PlanDraft(
    title: 'Train',
    start: date,
    minutes: 600,
    notifyBefore: lead,
    rule: Recurrence(unit: repeats ? RepeatUnit.day : RepeatUnit.once),
  );

  GoalRule goal({
    int days = 5,
    int minutes = 690,
    String? sound,
    String area = 'work',
  }) => GoalRule(
    name: 'Focus',
    areaId: area,
    target: 2,
    weekdays: days,
    reminderMinutes: minutes,
    sound: sound,
  );

  const journal = JournalReminder(
    morning: true,
    noon: true,
    custom: true,
    customMinutes: 480,
    weekdays: 31,
    skipSaved: true,
  );

  test(
    'Upgrade seeds just the four new kinds, once and only with dependencies',
    () async {
      a.reminders = false;
      a.store
        ..setJournalReminder(journal, sound: 'silent')
        ..addReminder(reminder(area: 'sport', sound: 'chime'))
        ..addPlan(task(mon, 0))
        ..saveWeeklyGoal(mon, goal(sound: 'dew'));
      await start();
      expect(a.records.map((e) => e.kind), ['plan', 'goal', 'goalVersion']);
      await a.send(b);
      expect(b.store.journalReminder.enabled, isFalse);
      expect(b.store.reminders(), isEmpty);
      a.reminders = true;
      a.goals = false;
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      a.areas = false;
      a.goals = true;
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      a.areas = true;
      await a.sync.prepare();
      expect(a.records.map((e) => e.kind), [
        'goal',
        'goalVersion',
        'journalReminder',
        'reminder',
        'planAlert',
        'goalAlert',
      ]);
      expect(
        a.records.map((r) => r.encode()).join(),
        isNot(matches('chime|silent|dew|sound')),
      );
      await a.send(b);
      expect(b.store.journalReminder, journal);
      expect(b.store.journalReminder.times, [480, 780]);
      expect(b.store.reminders().single.draft.sound, isNull);
      expect(b.store.plansBetween(mon, mon).single.plan.notifyBefore, 0);
      expect(b.store.weeklyGoals(mon).single.rule.weekdays, 5);
      await a.sync.prepare();
      await b.sync.prepare();
      expect([...a.records, ...b.records], isEmpty);
    },
  );

  test('Changing sounds alone never sends a change, restart preserves local choices', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-reminders-');
    addTearDown(() => dir.deleteSync(recursive: true));
    b.close();
    b = JournalTestClient(b.id, a.id, directory: dir)..reminders = true;
    b.store.setSound('journal', 'tide');
    final id = a.store.addReminder(reminder(sound: 'silent'));
    a.store.setJournalReminder(journal, sound: 'system');
    await start();
    await a.send(b);
    final copy = b.store.reminders().single.id;
    expect(b.store.soundFor('journal'), 'tide');
    b.store
      ..setJournalReminder(journal, sound: 'orbit')
      ..updateReminder(copy, reminder(sound: 'dew'));
    await b.sync.prepare();
    expect(b.packets, isEmpty);
    b.close();
    b = JournalTestClient(b.id, a.id, directory: dir)..reminders = true;
    await b.sync.prepare();
    expect(b.packets, isEmpty);
    a.store
      ..updateReminder(id, reminder(minutes: 555))
      ..setJournalReminder(const JournalReminder(), sound: 'system');
    await a.send(b);
    expect(b.store.reminders().single.draft.times, [555, 1100]);
    expect(b.store.reminders().single.draft.sound, 'dew');
    expect(b.store.soundFor('journal'), 'orbit');
    expect(b.store.journalReminder.enabled, isFalse);
  });

  test('Offline pause and schedule changes merge, competing schedules require a choice', () async {
    final id = a.store.addReminder(reminder());
    await start();
    await a.send(b);
    final copy = b.store.reminders().single.id;
    b.store.pauseReminder(copy, true);
    a.store.updateReminder(id, reminder(minutes: 501));
    await a.send(b);
    await b.send(a);
    for (final client in [a, b]) {
      final item = client.store.reminders().single;
      expect(item.paused, isTrue);
      expect(item.draft.times, [501, 1100]);
      expect(item.draft.rule.weekdays, {1, 3});
      expect(item.draft.rule.ordinal, -1);
      expect(client.sync.conflicts, isEmpty);
    }
    a.store.updateReminder(id, reminder(minutes: 502));
    b.store.updateReminder(copy, reminder(minutes: 503));
    await b.send(a);
    await a.send(b);
    final conflict = b.sync.conflicts.single;
    expect(conflict.field, 'schedule');
    await b.sync.resolve(
      conflict,
      conflict.variants.singleWhere((v) => v.deviceId == a.id).operationId,
    );
    await b.send(a);
    for (final client in [a, b]) {
      expect(client.store.reminders().single.draft.times, [502, 1100]);
      expect(client.sync.conflicts, isEmpty);
    }
  });

  test('Private transition withdraws the public reminder without exposing or changing the private row', () async {
    final id = a.store.addReminder(reminder());
    a.store.saveWeeklyGoal(mon, goal(area: 'love'));
    await start();
    await a.send(b);
    expect(b.store.weeklyGoals(mon), isEmpty);
    b.store.pauseReminder(b.store.reminders().single.id, true);
    a.store.updateReminder(id, reminder(name: 'LOCAL ONLY', area: 'love'));
    await a.sync.prepare();
    expect(a.records.single.deleted, isTrue);
    expect(a.records.single.encode(), isNot(matches('love|LOCAL ONLY')));
    await b.send(a);
    expect(a.store.reminders().single.draft.title, 'LOCAL ONLY');
    expect(a.store.reminders().single.paused, isFalse);
    await a.send(b);
    expect(
      b.store.reminders().every((item) => item.draft.areaId != 'love'),
      isTrue,
    );
  });

  test(
    'A stale delivery cannot requeue a withdrawn goal or its alert',
    () async {
      final id = a.store.saveWeeklyGoal(mon, goal());
      await start();
      final stale = a.records.toList();
      await a.send(b);
      a.store.saveWeeklyGoal(mon, goal(area: 'sport', minutes: 720), id: id);
      await a.sync.prepare();
      expect(a.records.map((r) => r.kind), ['goalVersion', 'goalAlert']);
      // Leave newer packets in the outbox while the peer is offline.
      a.packets.clear();
      a.store.saveWeeklyGoal(next, goal(area: 'love'), id: id);
      await a.sync.prepare();
      expect(a.sync.pendingFor(b.id), 0);

      for (final record in stale) {
        expect(
          await a.sync.receive(b.id, SyncChange.uuid(), record.bytes()),
          isTrue,
        );
      }
      await a.sync.prepare();
      expect(a.packets, isEmpty);
      expect(a.sync.pendingFor(b.id), 0);
      expect(a.store.weeklyGoals(next).single.rule.areaId, 'love');
      expect(a.store.weeklyGoals(mon).single.rule.reminderMinutes, 720);
    },
  );

  test(
    'An expired alert can be withdrawn when no public goal remains',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-expiry-');
      addTearDown(() => dir.deleteSync(recursive: true));
      a.close();
      a = JournalTestClient(a.id, b.id, directory: dir)..reminders = true;
      final id = a.store.saveWeeklyGoal(mon, goal());
      await start();
      expect(a.sync.pendingCount, 3);
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      db.execute('''
        UPDATE sync_pending SET queued_until = 1
        WHERE sequence IN (SELECT sequence FROM sync_reminder_packets)
      ''');
      expect(db.updatedRows, 1);
      expect(a.sync.needsRecovery, isTrue);
      a.packets.clear();
      a.store.saveWeeklyGoal(mon, goal(area: 'love'), id: id);
      await a.sync.prepare();
      expect(a.sync.pendingCount, 0);
      expect(a.sync.needsRecovery, isFalse);
      expect(a.sync.needsSettlement(b.id), isTrue);
      expect(a.packets, isEmpty);
    },
  );

  test(
    'Task series and first day override have separate offsets including mute',
    () async {
      a.store.addPlan(task(mon, 10, repeats: true));
      PlanOccurrence item(JournalTestClient c, DateTime d) =>
          c.store.plansBetween(d, d).single;
      a.store.updatePlan(
        item(a, mon),
        task(mon, 5, repeats: true),
        onlyThis: true,
      );
      await start();
      await a.send(b);
      expect(item(b, mon).plan.notifyBefore, 5);
      expect(item(b, tue).plan.notifyBefore, 10);
      b.store.updatePlan(
        item(b, mon),
        task(mon, null, repeats: true),
        onlyThis: true,
      );
      await b.send(a);
      expect(item(a, mon).plan.notifyBefore, isNull);
      expect(item(a, tue).plan.notifyBefore, 10);
      a.store.removePlan(item(a, mon), onlyThis: true);
      await a.send(b);
      expect(b.store.plansBetween(mon, mon), isEmpty);
      expect(item(b, tue).plan.notifyBefore, 10);
    },
  );

  test(
    'A moved and deleted task cannot regain an alert from a stale packet',
    () async {
      a.store.addPlan(task(mon, 10));
      await start();
      final stale = a.records.singleWhere((r) => r.kind == 'planAlert');
      await a.send(b);
      a.store.updatePlan(
        a.store.plansBetween(mon, mon).single,
        task(tue, null),
        onlyThis: false,
      );
      await a.send(b);
      expect(b.store.plansBetween(mon, tue).single.plan.notifyBefore, isNull);
      a.store.removePlan(
        a.store.plansBetween(tue, tue).single,
        onlyThis: false,
      );
      await a.send(b);
      expect(
        await b.sync.receive(a.id, SyncChange.uuid(), stale.bytes()),
        isTrue,
      );
      expect(b.store.plansBetween(mon, tue), isEmpty);
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test('Legacy inheritance cannot silently undo a mute on a moved task or new week', () async {
    a.store.addPlan(task(mon, 10));
    final id = a.store.saveWeeklyGoal(mon, goal());
    await start();
    await a.send(b);
    a.reminders = b.reminders = false;
    await a.sync.prepare();
    await b.sync.prepare();
    a.store.updatePlan(
      a.store.plansBetween(mon, mon).single,
      task(tue, null),
      onlyThis: false,
    );
    a.store.saveWeeklyGoal(next, goal(days: 0, minutes: 1260), id: id);
    await a.send(b);
    expect(b.store.plansBetween(tue, tue).single.plan.notifyBefore, 10);
    expect(b.store.weeklyGoals(next).single.rule.weekdays, 5);

    a.reminders = b.reminders = true;
    await a.sync.prepare();
    await b.sync.prepare();
    await b.send(a);
    await a.send(b);
    expect(a.store.plansBetween(tue, tue).single.plan.notifyBefore, isNull);
    expect(a.store.weeklyGoals(next).single.rule.weekdays, 0);
    for (final peer in [a, b]) {
      expect(
        peer.sync.conflicts.map((c) => c.field),
        unorderedEquals(['offset', 'goalTime']),
      );
    }
    for (final conflict in b.sync.conflicts) {
      final mute = conflict.variants.singleWhere((v) => v.deviceId == a.id);
      await b.sync.resolve(conflict, mute.operationId);
    }
    await b.send(a);
    for (final peer in [a, b]) {
      expect(peer.sync.conflicts, isEmpty);
      expect(
        peer.store.plansBetween(tue, tue).single.plan.notifyBefore,
        isNull,
      );
      expect(peer.store.weeklyGoals(next).single.rule.weekdays, 0);
      expect(peer.store.weeklyGoals(mon).single.rule.weekdays, 5);
    }
  });

  test(
    'Restart between a parent and its alert cannot invent a local mute',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-split-');
      addTearDown(() => dir.deleteSync(recursive: true));
      b.close();
      b = JournalTestClient(b.id, a.id, directory: dir)..reminders = true;
      a.store.addPlan(task(mon, 10));
      final id = a.store.saveWeeklyGoal(mon, goal());
      await start();
      await a.send(b);
      a.store.updatePlan(
        a.store.plansBetween(mon, mon).single,
        task(tue, 30),
        onlyThis: false,
      );
      a.store.saveWeeklyGoal(next, goal(days: 31), id: id);
      await a.sync.prepare();
      for (final (op, record) in a.packets) {
        if (record.kind == 'plan' || record.kind == 'goalVersion') {
          expect(await b.sync.receive(a.id, op, record.bytes()), isTrue);
        }
      }
      b.close();
      b = JournalTestClient(b.id, a.id, directory: dir)..reminders = true;
      await b.sync.prepare();
      expect(b.records.where((r) => !r.deleted), isEmpty);
      await a.send(b);
      expect(b.store.plansBetween(tue, tue).single.plan.notifyBefore, 30);
      expect(b.store.weeklyGoals(next).single.rule.weekdays, 31);
      expect(b.sync.conflicts, isEmpty);
    },
  );

  test(
    'A new goal week can silence the previous schedule and preserve local tone',
    () async {
      final id = a.store.saveWeeklyGoal(mon, goal(sound: 'chime'));
      await start();
      await a.send(b);
      final other = b.store.weeklyGoals(mon).single.id;
      b.store.saveWeeklyGoal(mon, goal(sound: 'dew'), id: other);
      await b.sync.prepare();
      expect(b.packets, isEmpty);
      a.store.saveWeeklyGoal(next, goal(days: 0, minutes: 1260), id: id);
      await a.send(b);
      expect(b.store.weeklyGoals(mon).single.rule.weekdays, 5);
      final rule = b.store.weeklyGoals(next).single.rule;
      expect(rule.weekdays, 0);
      expect(rule.sound, 'dew');
      b.store.saveWeeklyGoal(next, goal(days: 6, minutes: 800), id: other);
      await b.send(a);
      expect(a.store.weeklyGoals(next).single.rule.reminderMinutes, 800);
      b.store.saveWeeklyGoal(next, goal(days: 0, minutes: 1260), id: other);
      await b.send(a);
      expect(a.store.weeklyGoals(next).single.rule.weekdays, 0);
    },
  );

  test('Invalid references, times, private areas and hidden alternatives are rejected atomically', () async {
    a.store
      ..setJournalReminder(journal, sound: 'system')
      ..addReminder(reminder())
      ..addPlan(task(mon, 10))
      ..saveWeeklyGoal(mon, goal());
    await start();
    JournalRecord record(String kind) =>
        a.records.singleWhere((r) => r.kind == kind);
    Future<bool> accept(JournalRecord value) =>
        b.sync.receive(a.id, SyncChange.uuid(), value.bytes());
    expect(await accept(record('goalAlert')), isFalse);
    expect(await accept(record('planAlert')), isFalse);
    await a.send(b);
    a.store
      ..setJournalReminder(journal.copyWith(noon: false), sound: 'system')
      ..updateReminder(a.store.reminders().single.id, reminder(minutes: 510))
      ..updatePlan(
        a.store.plansBetween(mon, mon).single,
        task(mon, 30),
        onlyThis: false,
      )
      ..saveWeeklyGoal(
        mon,
        goal(days: 1),
        id: a.store.weeklyGoals(mon).single.id,
      );
    await a.sync.prepare();
    for (final (kind, patch) in <(String, JournalFields)>[
      ('journalReminder', {'weekdays': '0'}),
      ('journalReminder', {'morning': 'true'}),
      ('journalReminder', {'customTime': '[true,1440]'}),
      ('reminder', {'area': 'love'}),
      ('reminder', {'area': 'cycle'}),
      ('reminder', {'title': ' '}),
      (
        'reminder',
        {'schedule': '["2026-12-21",[10,10],"day",1,0,null,null,null,null]'},
      ),
      ('planAlert', {'offset': '7'}),
      ('planAlert', {'slot': 'start:2026-12-22'}),
      ('goalAlert', {'goalTime': '[128,720]'}),
      ('goalAlert', {'monday': '2026-12-28'}),
    ]) {
      expect(
        await accept(record(kind).edit(a.id, patch)),
        isFalse,
        reason: '$kind $patch',
      );
    }
    final invalid = record('reminder').edit(SyncChange.uuid(), {'paused': '2'});
    final valid = record('reminder').edit(a.id, {'paused': '1'});
    expect(await accept(valid.merge(invalid, b.id)), isFalse);
    expect(b.store.journalReminder, journal);
    expect(b.store.reminders().single.draft.times, [545, 1100]);
    expect(b.store.plansBetween(mon, mon).single.plan.notifyBefore, 10);
    expect(b.store.weeklyGoals(mon).single.rule.weekdays, 5);
    await a.send(b);
    expect(b.store.journalReminder.noon, isFalse);
    expect(b.store.plansBetween(mon, mon).single.plan.notifyBefore, 30);
  });
}
