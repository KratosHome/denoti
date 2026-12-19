import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final day = DateTime(2026, 12, 18);
  final now = DateTime(2026, 12, 18, 18, 12, 21, 987, 654);
  final area = WorkTarget.area('sport', day);
  final tomorrow = DateTime(2026, 12, 19);
  DateTime at(int seconds) => now.add(Duration(seconds: seconds));
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory();
    addTearDown(() => store.close());
  });

  int task(int minutes, {bool daily = false}) => store.addPlan(
    PlanDraft(
      title: 'Task $minutes',
      start: day,
      minutes: minutes,
      rule: daily ? Recurrence(unit: RepeatUnit.day) : null,
    ),
  );

  PlanOccurrence item(int id) =>
      store.plansBetween(day, day).singleWhere((item) => item.id == id);

  bool send(
    WorkTimer timer,
    String action,
    DateTime date, {
    WorkTarget? next,
  }) => store.applyTimerCommand(
    action: action,
    key: timer.target.key,
    startedUs: timer.startedAt?.microsecondsSinceEpoch,
    elapsedUs: timer.accumulated.inMicroseconds,
    now: date,
    nextKey: next?.key,
  );

  test(
    'Only latest running timer is controllable, with or without an alert',
    () {
      final plan = WorkTarget.plan(task(600), day);
      final child = WorkTarget.subtask(
        store.addSubtask(plan.planId!, day, title: 'Child'),
      );
      store.startWorkTimer(area, now: now);
      store.startWorkTimer(plan, now: at(1), endsAt: at(10), notify: true);
      store.startWorkTimer(child, now: at(2), endsAt: at(5));
      expect(store.activeWorkTimer(at(3))!.target, child);
      expect(send(store.workTimer(plan)!, 'pause', at(3)), isFalse);
      expect(store.activeWorkTimer(at(5))!.target, plan);
      expect(send(store.workTimer(child)!, 'pause', at(5)), isFalse);
      expect(store.activeWorkTimer(at(10))!.target, area);
      expect(
        store.workTimer(plan)!.elapsed(at(20)),
        const Duration(seconds: 9),
      );
      expect(store.subtaskById(child.subtaskId!), isNotNull);
    },
  );

  test(
    'Pause and resume keep time, reject duplicate actions and clear the alert',
    () {
      store.startWorkTimer(
        area,
        now: now,
        endsAt: at(60),
        notify: true,
        sound: 'orbit',
      );
      final initial = store.workTimer(area)!;
      final revision = store.workRevision.value;
      expect(send(initial, 'pause', at(4)), isTrue);
      expect(send(initial, 'pause', at(5)), isFalse);
      expect(store.activeWorkTimer(at(5)), isNull);
      expect(store.pendingWorkTimers(at(5)), isEmpty);
      final paused = store.workTimerByKey(area.key)!;
      expect(paused.accumulated, const Duration(seconds: 4));
      expect(send(paused, 'resume', at(8)), isTrue);
      expect(send(paused, 'resume', at(9)), isFalse);
      expect(send(initial, 'pause', at(10)), isFalse);
      final resumed = store.activeWorkTimer(at(11))!;
      expect(resumed.elapsed(at(11)), const Duration(seconds: 7));
      expect(resumed.endsAt, isNull);
      expect(resumed.sound, 'orbit');
      expect(store.workRevision.value, revision + 2);
    },
  );

  test(
    'Queue honors edited times, skipped dates, previous work and subtasks',
    () {
      final daily = task(900, daily: true);
      final skipped = task(60, daily: true);
      final completed = task(70);
      final visited = WorkTarget.plan(task(80), day);
      final later = WorkTarget.plan(task(650), day);
      final parent = task(90);
      final child = WorkTarget.subtask(
        store.addSubtask(parent, day, title: 'Child'),
      );
      store.removePlan(item(skipped), onlyThis: true);
      store.setPlanDone(item(completed), true);
      store.updatePlan(
        item(daily),
        PlanDraft(title: 'Earlier', start: day, minutes: 600),
        onlyThis: true,
      );
      store.startWorkTimer(visited, now: now);
      store.pauseWorkTimer(visited, now: at(1));
      store.startWorkTimer(child, now: at(2), endsAt: at(90), notify: true);
      final first = WorkTarget.plan(daily, day);
      expect(store.nextWorkTarget(child, at(3).toUtc()), first);
      final live = store.activeWorkTimer(at(3))!;
      final revision = store.workRevision.value;
      expect(send(live, 'next', at(4), next: first), isTrue);
      expect(send(live, 'next', at(5), next: first), isFalse);
      expect(store.workRevision.value, revision + 1);
      expect(store.pendingWorkTimers(at(5)), isEmpty);
      expect(
        store.workTimerByKey(child.key)!.accumulated,
        const Duration(seconds: 2),
      );
      expect(store.subtaskById(child.subtaskId!), isNotNull);
      expect(item(parent).done, isFalse);
      expect(store.activeWorkTimer(at(6))!.target, first);
      expect(store.nextWorkTarget(first, at(6)), later);
      expect(send(store.workTimer(first)!, 'next', at(7), next: later), isTrue);
      expect(store.nextWorkTarget(later, at(8)), isNull);
      expect(
        store.nextWorkTarget(later, tomorrow),
        WorkTarget.plan(skipped, tomorrow),
      );
    },
  );

  test(
    'Changed queue, protected journal and closed area cannot be mutated',
    () {
      final next = WorkTarget.plan(task(500), day);
      store.startWorkTimer(area, now: now);
      final snapshot = store.workTimer(area)!;
      store.setPlanDone(item(next.planId!), true);
      task(540);
      expect(send(snapshot, 'next', at(1), next: next), isFalse);
      expect(send(snapshot, 'next', at(2)), isFalse);
      store.setProtectionRequired(true);
      expect(send(snapshot, 'pause', at(3)), isFalse);
      store.setProtectionRequired(false);
      store.setAreaClosed('sport', day, true, now: at(4));
      expect(send(store.workTimer(area)!, 'resume', at(5)), isFalse);
      expect(() => store.startWorkTimer(area, now: at(5)), throwsStateError);
      expect(store.activeWorkTimer(at(6)), isNull);
      expect(store.workTimer(area)!.accumulated, const Duration(seconds: 4));
    },
  );

  test('Canonical keys safely round-trip even for custom areas', () {
    const id = 'work:тест/東京:1';
    store.putArea(const Area(id: id, name: 'Work', scale: AreaScale.points));
    final custom = WorkTarget.area(id, day);
    store.startWorkTimer(custom, now: now);
    expect(store.workTimerByKey(custom.key)!.target, custom);
    for (final invalid in [
      '',
      'area:$id:20261218',
      'plan:0:today',
      'subtask:?',
      'area:$id:2026-11-48',
    ]) {
      expect(store.workTimerByKey(invalid), isNull);
    }
  });

  test(
    'An insertion failure rolls back the pause, including its notification',
    () {
      final dir = Directory.systemTemp.createTempSync('denoti_timer_live_');
      addTearDown(() => dir.deleteSync(recursive: true));
      store.close();
      store = JournalStore.open(dir);
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      final next = WorkTarget.plan(task(500), day);
      store.startWorkTimer(area, now: now, endsAt: at(50), notify: true);
      db.execute('''CREATE TRIGGER reject_next BEFORE INSERT ON work_timers
        BEGIN SELECT RAISE(ABORT, 'test rollback'); END''');
      final revision = store.workRevision.value;
      expect(
        () => send(store.workTimer(area)!, 'next', at(3), next: next),
        throwsA(isA<SqliteException>()),
      );
      expect(store.pendingWorkTimers(at(5)).single.target, area);
      expect(store.workTimer(next), isNull);
      expect(store.workRevision.value, revision);
    },
  );
}
