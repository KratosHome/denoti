import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final monday = DateTime(2026, 12, 14);
  final tuesday = DateTime(2026, 12, 15);
  final wednesday = DateTime(2026, 12, 16);
  final now = DateTime(2026, 12, 14, 23, 59, 42, 654, 321);
  DateTime after(int minutes) => now.add(Duration(minutes: minutes));
  final area = WorkTarget.area('work', monday);
  PlanDraft task(DateTime start, {bool daily = false}) => PlanDraft(
    title: 'Проєкт',
    start: start,
    minutes: 540,
    areaId: 'work',
    rule: daily ? Recurrence(unit: RepeatUnit.day) : null,
  );

  late Directory dir;
  late JournalStore store;
  String path() => '${dir.path}/denoti.sqlite';
  PlanOccurrence item(DateTime day) => store.plansBetween(day, day).single;
  void reopen() {
    store.close();
    store = JournalStore.open(dir);
  }

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_work_');
    addTearDown(() => dir.deleteSync(recursive: true));
    store = JournalStore.open(dir);
    addTearDown(() => store.close());
  });

  test('Initial day data belongs to one store, date and work revision', () {
    final id = store.addPlan(task(monday, daily: true));
    final plan = WorkTarget.plan(id, monday);
    final sub = store.addSubtask(id, monday, title: 'Крок');
    final next = store.addSubtask(id, tuesday, title: 'Завтра');
    for (final target in [area, plan, WorkTarget.subtask(sub)]) {
      store.startWorkTimer(target, now: now);
    }
    store.setAreaClosed('sport', monday, true, now: now);
    final snapshot = DayWorkSnapshot.read(store, now, [
      for (var i = 1; i <= 400; i++) id + i,
      id,
    ]);
    final other = JournalStore.memory();
    addTearDown(other.close);
    expect(snapshot.matches(other, monday), isFalse);
    expect(snapshot.matches(store, tuesday), isFalse);
    expect(snapshot.matches(store, monday), isTrue);
    expect(snapshot.isClosed('sport'), isTrue);
    expect(snapshot.isClosed('work'), isFalse);
    expect(snapshot.subtasks(id).single.id, sub);
    expect(snapshot.timer(WorkTarget.subtask(next)), isNull);
    for (final target in [area, plan, WorkTarget.subtask(sub)]) {
      expect(snapshot.timer(target)?.startedAt, now);
    }
    store.pauseWorkTimer(area, now: after(1));
    expect(snapshot.matches(store, monday), isFalse);
    expect(snapshot.matches(store, null), isFalse);
  });

  test('v15 keeps notes, links and plans, without creating timers', () {
    final id = store.addPlan(task(monday, daily: true));
    final links = NoteLinks(
      days: [monday],
      tasks: [(planId: id, day: tuesday)],
      areas: ['work'],
    );
    final note = store.saveNote(title: 'План', body: '', links: links);
    store.close();
    final db = sqlite3.open(path());
    addTearDown(db.close);
    restoreV15Fixture(db);
    store = JournalStore.open(dir);
    expect(db.userVersion, 16);
    expect(store.noteById(note.id)!.links, links);
    expect(item(tuesday).id, id);
    expect(store.subtasks(id, tuesday), isEmpty);
    expect(store.pendingWorkTimers(now), isEmpty);
    final subtask = store.addSubtask(id, tuesday, title: 'Перший крок');
    store.startWorkTimer(WorkTarget.subtask(subtask), now: now);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  });

  test('v15 upgrade rolls back both work tables on failure', () {
    store.close();
    final db = sqlite3.open(path());
    addTearDown(db.close);
    restoreV15Fixture(db);
    db.execute('CREATE TABLE work_timers(dummy INTEGER)');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(db.userVersion, 15);
    expect(
      db.select("SELECT name FROM sqlite_master WHERE name = 'plan_subtasks'"),
      isEmpty,
    );
    db.execute('DROP TABLE work_timers');
    store = JournalStore.open(dir);
  });

  test(
    'running, paused, reconfigured and expired intervals survive restart',
    () {
      store.startWorkTimer(
        area,
        now: now.toUtc(),
        endsAt: after(20),
        notify: true,
      );
      reopen();
      final timer = store.workTimer(WorkTarget.area('work', now))!;
      expect(timer.target, area);
      expect(timer.target.key, 'area:work:2026-12-14');
      expect(timer.elapsed(after(-1)), Duration.zero);
      expect(timer.elapsed(after(3)), const Duration(minutes: 3));
      expect(timer.runningAt(after(3)), isTrue);
      store.pauseWorkTimer(area, now: after(3));
      reopen();
      expect(store.workTimer(area)!.endsAt, isNull);
      expect(store.workTimer(area)!.notify, isFalse);
      expect(
        store.workTimer(area)!.elapsed(after(5)),
        const Duration(minutes: 3),
      );
      expect(store.pendingWorkTimers(after(5)), isEmpty);
      store.startWorkTimer(area, now: after(5));
      store.startWorkTimer(
        area,
        now: after(8),
        endsAt: after(9),
        notify: true,
        sound: 'dew',
      );
      reopen();
      expect(store.pendingWorkTimers(after(8)).single.sound, 'dew');
      expect(store.pendingWorkTimers(after(9)), isEmpty);
      final expired = store.workTimer(area)!;
      expect(expired.runningAt(after(9)), isFalse);
      expect(expired.expiredAt(after(9)), isTrue);
      expect(expired.elapsed(after(50)), const Duration(minutes: 7));
      store.startWorkTimer(area, now: after(50));
      expect(
        store.workTimer(area)!.elapsed(after(51)),
        const Duration(minutes: 8),
      );
      store.resetWorkTimer(area);
      expect(store.workTimer(area), isNull);
    },
  );

  test('expiration keeps the task and each subtask, checking one removes just its timer', () {
    final id = store.addPlan(task(monday, daily: true));
    final plan = WorkTarget.plan(id, monday);
    final first = store.addSubtask(id, now, title: '  Читати  ');
    final second = store.addSubtask(id, monday, title: 'Написати');
    final a = WorkTarget.subtask(first);
    final b = WorkTarget.subtask(second);
    store.startWorkTimer(plan, now: now, endsAt: after(3), notify: true);
    store.startWorkTimer(a, now: now, endsAt: after(1), notify: true);
    store.startWorkTimer(b, now: now, endsAt: after(5));
    store.startWorkTimer(area, now: now);
    store.editSubtask(second, title: 'Написати статтю', details: '1\n2');
    reopen();
    expect(store.pendingWorkTimers(now).map((t) => t.target), [a, plan]);
    expect(store.pendingWorkTimers(after(4)), isEmpty);
    expect(store.workTimer(plan)!.expiredAt(after(4)), isTrue);
    expect(item(monday).done, isFalse);
    expect(store.subtasks(id, tuesday), isEmpty);
    expect(store.subtasks(id, monday).map((s) => s.title), [
      'Читати',
      'Написати статтю',
    ]);
    expect(store.subtaskById(second)!.details, '1\n2');
    store.removeSubtask(first);
    expect(store.subtaskById(first), isNull);
    expect(store.workTimer(a), isNull);
    expect(store.subtasks(id, monday).single.id, second);
    expect(store.workTimer(b)!.elapsed(after(4)), const Duration(minutes: 4));
    expect(
      store.workTimer(plan)!.elapsed(after(4)),
      const Duration(minutes: 3),
    );
    expect(store.workTimer(area)!.runningAt(after(4)), isTrue);
  });

  WorkTarget startBoth(int id, DateTime day) {
    final sub = WorkTarget.subtask(store.addSubtask(id, day, title: 'Крок'));
    for (final target in [WorkTarget.plan(id, day), sub]) {
      store.startWorkTimer(target, now: now, endsAt: after(3), notify: true);
    }
    return sub;
  }

  test(
    'completion pauses work, preserving links, durations and the next day',
    () {
      final id = store.addPlan(task(monday, daily: true));
      final link = (planId: id, day: monday);
      final note = store.saveNote(
        title: 'План',
        body: '',
        links: NoteLinks(tasks: [link]),
      );
      final a = startBoth(id, monday);
      final b = startBoth(id, tuesday);
      final plan = WorkTarget.plan(id, monday);
      store.setPlanDone(item(monday), true, now: after(2));
      store.setPlanDone(item(monday), true, now: after(5));
      reopen();
      expect(store.noteById(note.id)!.links.tasks, [link]);
      expect(store.subtasks(id, monday).single.id, a.subtaskId);
      for (final target in [plan, a]) {
        final saved = store.workTimer(target)!;
        expect(saved.elapsed(after(8)), const Duration(minutes: 2));
        expect(saved.startedAt, isNull);
        expect(saved.endsAt, isNull);
        expect(saved.notify, isFalse);
        expect(store.workTimerByKey(target.key), isNull);
        expect(
          store.applyTimerCommand(
            action: 'resume',
            key: target.key,
            startedUs: null,
            elapsedUs: saved.accumulated.inMicroseconds,
            now: after(8),
          ),
          isFalse,
        );
      }
      expect(
        store.pendingWorkTimers(now).map((t) => t.target),
        containsAll([b, WorkTarget.plan(id, tuesday)]),
      );
      expect(
        () => store.addSubtask(id, monday, title: 'Новий'),
        throwsStateError,
      );
      expect(() => store.startWorkTimer(a, now: now), throwsStateError);
      expect(
        () => store.startWorkTimer(WorkTarget.plan(id, monday), now: now),
        throwsStateError,
      );
      store.setPlanDone(item(monday), false);
      expect(store.subtasks(id, monday).single.id, a.subtaskId);
      expect(store.workTimerByKey(plan.key)!.startedAt, isNull);
      store.startWorkTimer(a, now: after(8));
      expect(store.workTimer(a)!.elapsed(after(9)), const Duration(minutes: 3));
      expect(
        store.workTimer(plan)!.elapsed(after(9)),
        const Duration(minutes: 2),
      );
    },
  );

  test(
    'skip and truncate clean only affected dates including their alerts',
    () {
      final id = store.addPlan(task(monday, daily: true));
      final first = startBoth(id, monday);
      final skipped = startBoth(id, tuesday);
      final removed = startBoth(id, wednesday);
      store.removePlan(item(tuesday), onlyThis: true);
      expect(store.workTimer(skipped), isNull);
      expect(store.pendingWorkTimers(now), hasLength(4));
      store.removePlan(item(wednesday), onlyThis: false);
      expect(store.workTimer(removed), isNull);
      expect(store.pendingWorkTimers(now), hasLength(2));
      expect(store.workTimer(first), isNotNull);
      store.removePlan(item(monday), onlyThis: false);
      expect(store.pendingWorkTimers(now), isEmpty);
      expect(store.subtasks(id, monday), isEmpty);
    },
  );

  test(
    'date overrides preserve work, rule edits discard only invalid dates',
    () {
      final id = store.addPlan(task(monday, daily: true));
      final keep = startBoth(id, monday);
      final invalid = startBoth(id, tuesday);
      final later = startBoth(id, wednesday);
      store.updatePlan(item(tuesday), task(tuesday), onlyThis: true);
      expect(store.workTimer(invalid), isNotNull);
      store.updatePlan(
        item(monday),
        PlanDraft(
          title: 'Новий ритм',
          start: monday,
          minutes: 500,
          weekdays: {1, 3},
        ),
        onlyThis: false,
      );
      expect(store.workTimer(keep), isNotNull);
      expect(store.workTimer(later), isNotNull);
      expect(store.workTimer(invalid), isNull);
      expect(store.subtasks(id, tuesday), isEmpty);
      expect(store.pendingWorkTimers(now), hasLength(4));
    },
  );

  test('moving a one-off moves its work while keeping alert settings', () {
    final id = store.addPlan(task(tuesday));
    final sub = startBoth(id, tuesday);
    expect(store.wouldRemovePlanWork(item(tuesday), task(monday)), isFalse);
    store.updatePlan(item(tuesday), task(monday), onlyThis: false);
    expect(store.subtaskById(sub.subtaskId!)!.day, monday);
    expect(store.workTimer(WorkTarget.plan(id, tuesday)), isNull);
    expect(
      store.pendingWorkTimers(now).map((t) => t.target),
      containsAll([sub, WorkTarget.plan(id, monday)]),
    );
  });

  test('series preflight detects only dates that will lose work', () {
    final id = store.addPlan(task(monday, daily: true));
    final current = item(tuesday);
    final once = task(tuesday);
    final previous = startBoth(id, monday);
    final retained = startBoth(id, tuesday);
    expect(store.wouldRemovePlanWork(current, once), isFalse);

    final later = WorkTarget.plan(id, wednesday);
    store.startWorkTimer(later, now: now);
    store.pauseWorkTimer(later, now: after(1));
    expect(store.wouldRemovePlanWork(current, once), isTrue);
    expect(store.workTimer(later)!.elapsed(now), const Duration(minutes: 1));
    store.resetWorkTimer(later);
    expect(store.wouldRemovePlanWork(current, once), isFalse);

    final child = store.addSubtask(id, wednesday, title: 'Зберегти опис');
    final revision = store.workRevision.value;
    expect(store.wouldRemovePlanWork(current, once), isTrue);
    expect(
      store.wouldRemovePlanWork(current, task(tuesday, daily: true)),
      isFalse,
    );
    expect(store.subtaskById(child), isNotNull);
    expect(store.workRevision.value, revision);
    store.updatePlan(current, once, onlyThis: false);
    expect(store.subtaskById(child), isNull);
    expect(store.workTimer(retained), isNotNull);
    expect(store.workTimer(previous), isNotNull);
  });

  test('deleting custom audio refreshes cached running and paused timers', () {
    const custom = 'custom_01234567-0123-4567-89ab-0123456789ab.wav';
    store.addSound(custom, 'Мій звук');
    store.startWorkTimer(
      area,
      now: now,
      endsAt: after(3),
      notify: true,
      sound: custom,
    );
    final paused = WorkTarget.area('work', tuesday);
    store.startWorkTimer(paused, now: now, sound: custom);
    store.pauseWorkTimer(paused, now: after(1));
    final revision = store.workRevision.value;
    var cached = store.workTimer(paused);
    store.workRevision.addListener(() => cached = store.workTimer(paused));
    store.removeSound(custom);
    expect(store.workRevision.value, revision + 1);
    expect(store.workTimer(area)!.sound, 'system');
    expect(cached!.sound, 'system');
    store.startWorkTimer(paused, now: after(3), sound: cached!.sound);
    expect(cached!.elapsed(after(4)), const Duration(minutes: 2));
  });

  for (final archive in [true, false]) {
    test(
      '${archive ? "Archiving" : "Hiding"} pauses only area timers and preserves elapsed work',
      () {
        final work = store.listAreas().firstWhere((a) => a.id == 'work');
        final expired = WorkTarget.area('work', tuesday);
        final open = WorkTarget.area('work', wednesday);
        store.startWorkTimer(area, now: now, endsAt: after(10), notify: true);
        store.startWorkTimer(expired, now: now, endsAt: after(1), notify: true);
        store.startWorkTimer(open, now: now);
        final id = store.addPlan(task(monday));
        final child = startBoth(id, monday);
        final revision = store.workRevision.value;
        if (archive) {
          store.removeArea('work', now: after(2));
        } else {
          store.putArea(work.copyWith(visible: false), now: after(2));
        }
        expect(store.workRevision.value, revision + 1);
        expect(
          store.pendingWorkTimers(after(2)).map((t) => t.target),
          unorderedEquals([child, WorkTarget.plan(id, monday)]),
        );
        expect(
          () => store.startWorkTimer(area, now: after(2)),
          throwsArgumentError,
        );
        reopen();
        if (archive) {
          store.restoreArea('work');
        } else {
          store.putArea(work);
        }
        for (final target in [area, expired, open]) {
          final paused = store.workTimer(target)!;
          expect(paused.runningAt(after(5)), isFalse);
          expect(paused.notify, isFalse);
          expect(paused.endsAt, isNull);
          expect(
            paused.elapsed(after(5)),
            Duration(minutes: target == expired ? 1 : 2),
          );
        }
        store.startWorkTimer(area, now: after(5));
        expect(
          store.workTimer(area)!.elapsed(after(6)),
          const Duration(minutes: 3),
        );
      },
    );
  }

  test('invalid writes leave stored timers and revision intact', () {
    final id = store.addPlan(task(monday));
    store.startWorkTimer(area, now: now);
    final revision = store.workRevision.value;
    expect(
      () => store.startWorkTimer(area, now: now, notify: true),
      throwsArgumentError,
    );
    expect(
      () => store.startWorkTimer(area, now: now, endsAt: now),
      throwsArgumentError,
    );
    expect(
      () => store.startWorkTimer(area, now: after(1), sound: 'bad'),
      throwsArgumentError,
    );
    expect(
      () => store.startWorkTimer(WorkTarget.area('cycle', monday), now: now),
      throwsArgumentError,
    );
    expect(
      () => store.addSubtask(id, tuesday, title: 'Завтра'),
      throwsStateError,
    );
    expect(() => store.addSubtask(id, monday, title: ' '), throwsArgumentError);
    expect(
      () => store.addSubtask(id, monday, title: 'a' * 121),
      throwsArgumentError,
    );
    expect(
      () => store.addSubtask(id, monday, title: 'a', details: 'a' * 4001),
      throwsArgumentError,
    );
    expect(store.workRevision.value, revision);
    expect(
      store.workTimer(area)!.elapsed(after(2)),
      const Duration(minutes: 2),
    );
    store.addSubtask(id, monday, title: '💻' * 120);
    expect(store.workRevision.value, revision + 1);
  });
}
