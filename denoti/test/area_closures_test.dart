import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final today = DateTime(2026, 12, 18);
  final tomorrow = DateTime(2026, 12, 19);
  final now = DateTime(2026, 12, 18, 23, 59, 59, 500);
  final area = WorkTarget.area('work', today);
  late Directory dir;
  late JournalStore store;
  late Database db;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_closures_');
    addTearDown(() => dir.deleteSync(recursive: true));
    store = JournalStore.open(dir);
    addTearDown(() => store.close());
    db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
  });

  bool hasTable() => db
      .select("SELECT 1 FROM sqlite_master WHERE name = 'area_closures'")
      .isNotEmpty;

  test(
    'v16 stays readable, closure survives a restart and expires by date',
    () {
      expect(store.isAreaClosed('work', today), isFalse);
      expect(store.setAreaClosed('work', today, false, now: now), isFalse);
      expect(hasTable(), isFalse);
      expect(
        store.setAreaClosed('work', today, true, now: now.toUtc()),
        isTrue,
      );
      expect(db.userVersion, 16);
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      store.close();
      store = JournalStore.open(dir);
      expect(store.isAreaClosed('work', now), isTrue);
      expect(store.isAreaClosed('sport', today), isFalse);
      expect(store.isAreaClosed('work', tomorrow), isFalse);
      expect(store.setAreaClosed('work', today, false, now: tomorrow), isFalse);
      expect(store.isAreaClosed('work', today), isTrue);
      expect(
        store.setAreaClosed('work', tomorrow, true, now: tomorrow),
        isTrue,
      );
      expect(
        store.setAreaClosed('work', tomorrow, false, now: tomorrow),
        isTrue,
      );
      expect(store.isAreaClosed('work', today), isTrue);
      expect(store.isAreaClosed('work', tomorrow), isFalse);
    },
  );

  test('closing suspends only this area timer and leaves the diary intact', () {
    const draft = DaySnapshot(
      areas: {'work': AreaEntry(scale: AreaScale.points, note: 'Звіт')},
    );
    store.writeDraft(today, draft);
    final areas = store.listAreas();
    final plan = store.addPlan(
      PlanDraft(title: 'Проєкт', start: today, minutes: 540, areaId: 'work'),
    );
    final subtask = store.addSubtask(plan, today, title: 'Тест');
    final others = [
      WorkTarget.plan(plan, today),
      WorkTarget.subtask(subtask),
      WorkTarget.area('sport', today),
      WorkTarget.area('work', tomorrow),
    ];
    store.startWorkTimer(area, now: now.subtract(const Duration(minutes: 5)));
    store.pauseWorkTimer(area, now: now.subtract(const Duration(minutes: 2)));
    for (final target in [area, ...others]) {
      store.startWorkTimer(
        target,
        now: now.subtract(const Duration(seconds: 7, microseconds: 8)),
        endsAt: now.add(const Duration(hours: 1)),
        notify: true,
        sound: 'dew',
      );
    }
    final revision = store.workRevision.value;
    expect(store.setAreaClosed('work', today, true, now: now), isTrue);
    expect(store.setAreaClosed('work', today, true, now: now), isFalse);
    expect(store.workRevision.value, revision + 1);
    final timer = store.workTimer(area)!;
    expect(timer.startedAt, isNull);
    expect(timer.endsAt, isNull);
    expect(timer.notify, isFalse);
    expect(timer.sound, 'dew');
    const elapsed = Duration(minutes: 3, seconds: 7, microseconds: 8);
    expect(timer.elapsed(tomorrow), elapsed);
    expect(
      store.pendingWorkTimers(now).map((timer) => timer.target),
      unorderedEquals(others),
    );
    expect(store.setAreaClosed('work', today, false, now: now), isTrue);
    expect(store.setAreaClosed('work', today, false, now: now), isFalse);
    expect(store.workRevision.value, revision + 2);
    expect(store.workTimer(area)!.elapsed(tomorrow), elapsed);
    expect(store.workTimer(area)!.runningAt(now), isFalse);
    expect(store.listAreas(), areas);
    expect(store.readDraft(today)!.sameAs(draft), isTrue);
    expect(store.readBetween(today, tomorrow), isEmpty);
    expect(store.plansBetween(today, today).single.done, isFalse);
    expect(store.subtasks(plan, today).single.id, subtask);
  });

  test('ignores unavailable areas and dates outside today', () {
    store.removeArea('love');
    final revision = store.workRevision.value;
    for (final id in ['missing', 'cycle', 'sleep', 'love']) {
      expect(store.setAreaClosed(id, today, true, now: now), isFalse);
    }
    expect(store.setAreaClosed('work', tomorrow, true, now: now), isFalse);
    expect(store.workRevision.value, revision);
    expect(hasTable(), isFalse);
  });

  test('Journal edits allow six dates and reject stale or future windows', () {
    bool close(int offset, {DateTime? anchor}) => store.setAreaClosed(
      'work',
      DateTime(today.year, today.month, today.day + offset),
      true,
      now: now,
      journalToday: anchor ?? today,
    );
    expect(close(-6), isFalse);
    expect(close(1), isFalse);
    expect(close(-1, anchor: tomorrow), isFalse);
    expect(
      close(-1, anchor: DateTime(today.year, today.month, today.day - 1)),
      isFalse,
    );
    expect(hasTable(), isFalse);
    for (var offset = -5; offset <= 0; offset++) {
      expect(close(offset), isTrue);
    }
    expect(store.workRevision.value, 6);
  });

  test('a failed timer pause also rolls back the closure and revision', () {
    store.startWorkTimer(area, now: now);
    final revision = store.workRevision.value;
    db.execute('''
      CREATE TRIGGER fail_pause BEFORE UPDATE ON work_timers
      BEGIN SELECT RAISE(ABORT, 'test'); END;
    ''');
    expect(
      () => store.setAreaClosed('work', today, true, now: now),
      throwsA(isA<SqliteException>()),
    );
    expect(store.isAreaClosed('work', today), isFalse);
    expect(store.workTimer(area)!.runningAt(now), isTrue);
    expect(store.workRevision.value, revision);
    db.execute('DROP TRIGGER fail_pause');
    expect(store.setAreaClosed('work', today, true, now: now), isTrue);
  });
}
