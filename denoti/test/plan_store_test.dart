import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final mon = DateTime(2026, 12, 14);
  final tue = DateTime(2026, 12, 15);
  final wed = DateTime(2026, 12, 16);
  final fri = DateTime(2026, 12, 18);
  final nextMon = DateTime(2026, 12, 21);
  const daily = {1, 2, 3, 4, 5, 6, 7};
  const weekly = {DateTime.monday, DateTime.wednesday};
  const journal = (mood: 4, note: 'Мій день');
  const work = AreaEntry(scale: AreaScale.points, rating: 4);
  const tracking = TrackDay(flow: 2, count: 1);

  PlanDraft draft({
    String title = 'Розминка',
    DateTime? start,
    int minutes = 600,
    String? area,
    Set<int> days = const {},
  }) => PlanDraft(
    title: title,
    start: start ?? mon,
    minutes: minutes,
    areaId: area,
    weekdays: days,
  );

  Directory directory() {
    final dir = Directory.systemTemp.createTempSync('denoti_plans_');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  JournalStore open([Directory? dir]) {
    final db = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(db.close);
    return db;
  }

  Directory previousVersion({bool conflict = false}) {
    final dir = directory();
    JournalStore.open(dir)
      ..markStarted()
      ..setLanguage('uk')
      ..saveDay(mon, journal, {'work': work}, tracking: tracking)
      ..removeArea('work')
      ..close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    restoreV6Fixture(db);
    db.execute('''
      DROP TABLE plan_days;
      DROP TABLE plan_schedules;
      DROP TABLE plans;
    ''');
    if (conflict) db.execute('CREATE TABLE plan_days (dummy INTEGER)');
    db.userVersion = 4;
    db.close();
    return dir;
  }

  test(
    'v4 upgrade keeps preferences, archived entries and private history',
    () {
      final dir = previousVersion();
      final db = open(dir);
      expect(db.started, isTrue);
      expect(db.language, 'uk');
      expect(db.readBetween(mon, mon), {mon: journal});
      expect(db.readAreasBetween(mon, mon)[mon], {'work': work});
      expect(db.readTracking(mon, mon)[mon], tracking);
      expect(db.listAreas().map((a) => a.id), isNot(contains('work')));
      expect(db.plansBetween(mon, wed), isEmpty);
      final check = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(check.close);
      expect(check.userVersion, 11);
      expect(check.select('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test(
    'v4 upgrade errors roll back all new tables and leave the journal intact',
    () {
      final dir = previousVersion(conflict: true);
      expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      expect(db.userVersion, 4);
      expect(
        db.select(
          "SELECT name FROM sqlite_master WHERE name IN ('plans','plan_schedules')",
        ),
        isEmpty,
      );
      expect(
        db.select('SELECT note FROM entries').single['note'],
        journal.note,
      );
    },
  );

  test(
    'Completion is local to the date, persistent and independent of the diary',
    () {
      final dir = directory();
      final db = JournalStore.open(dir);
      final id = db.addPlan(draft(days: weekly, area: 'sport'));
      final occurrence = db.plansBetween(mon, mon).single;
      expect(db.nextPlanDate(occurrence), wed);
      db
        ..setPlanDone(occurrence, true)
        ..setPlanDone(occurrence, true)
        ..close();
      final reopened = open(dir);
      final items = reopened.plansBetween(DateTime(2026, 12, 14, 23, 59), wed);
      expect(items.map((e) => (e.id, e.date, e.done)), [
        (id, mon, true),
        (id, wed, false),
      ]);
      expect(reopened.readBetween(mon, wed), isEmpty);
      expect(reopened.readAreasBetween(mon, wed), isEmpty);
      expect(reopened.readTracking(mon, wed), isEmpty);
      reopened.setPlanDone(items.first, false);
      expect(reopened.plansBetween(mon, mon).single.done, isFalse);
    },
  );

  test('Single tasks move without losing completion, convert to daily, and can be deleted', () {
    final db = open();
    final id = db.addPlan(draft(start: tue, title: '  Лист ✉️  '));
    final item = db.plansBetween(mon, fri).single;
    expect(item.plan.title, 'Лист ✉️');
    expect(db.nextPlanDate(item), isNull);
    db
      ..setPlanDone(item, true)
      ..updatePlan(item, draft(start: mon), onlyThis: true);
    final moved = db.plansBetween(mon, fri).single;
    expect((moved.id, moved.date, moved.done), (id, mon, true));
    db.updatePlan(moved, draft(days: daily), onlyThis: false);
    final repeated = db.plansBetween(mon, wed);
    expect(repeated.map((e) => e.done), [true, false, false]);
    db.removePlan(repeated.first, onlyThis: false);
    expect(db.plansBetween(mon, fri), isEmpty);
    expect(db.addPlan(draft()), isNot(id));
    expect(() => db.setPlanDone(moved, false), throwsStateError);
  });

  test(
    'Daily wall times and inclusive date ranges survive leap days and DST',
    () {
      final db = open();
      db.addPlan(
        draft(start: DateTime(2024, 2, 28, 15), minutes: 90, days: daily),
      );
      for (final first in [
        DateTime(2024, 2, 28),
        DateTime(2024, 3, 30),
        DateTime(2024, 10, 26),
      ]) {
        final dates = [
          for (var i = 0; i < 3; i++)
            DateTime(first.year, first.month, first.day + i),
        ];
        final items = db.plansBetween(first, dates.last);
        expect(items.map((e) => e.date), dates);
        expect(items.every((e) => e.plan.minutes == 90), isTrue);
      }
      expect(db.plansBetween(wed, mon), isEmpty);
    },
  );

  test('Repeats start on the first matching weekday, independent of caller mutations', () {
    final days = {1, 3};
    final task = draft(start: tue, days: days);
    days.clear();
    expect(task.firstDate, wed);
    expect(() => task.weekdays.add(2), throwsUnsupportedError);
    final db = open();
    db.addPlan(task);
    db.addPlan(draft(start: wed, minutes: 0, title: 'Перший'));
    db.addPlan(draft(start: wed, minutes: 600, title: 'Третій'));
    expect(db.plansBetween(mon, fri).map((e) => e.plan.title), [
      'Перший',
      'Розминка',
      'Третій',
    ]);
  });

  test('One override, clearing an area, undo and skip leave the rest of the series unchanged', () {
    final db = open();
    db.addPlan(draft(days: weekly, area: 'sport'));
    final upcoming = db.plansBetween(mon, nextMon);
    db
      ..setPlanDone(upcoming[1], true)
      ..updatePlan(
        upcoming[1],
        draft(title: 'Йога', minutes: 1234, start: wed),
        onlyThis: true,
      );
    final edited = db.plansBetween(wed, wed).single;
    expect(edited.done, isTrue);
    expect(
      (edited.plan.title, edited.plan.areaId, edited.plan.minutes),
      ('Йога', null, 1234),
    );
    expect(edited.series.title, 'Розминка');
    expect(edited.plan.weekdays, weekly);
    db.setPlanDone(edited, false);
    expect(db.plansBetween(wed, wed).single.plan.title, 'Йога');
    db.removePlan(edited, onlyThis: true);
    expect(db.plansBetween(wed, wed), isEmpty);
    expect(db.nextPlanDate(upcoming.first), nextMon);
    expect(db.plansBetween(mon, nextMon).map((e) => e.plan.areaId), [
      'sport',
      'sport',
    ]);
    expect(() => db.setPlanDone(edited, true), throwsStateError);
  });

  test('This and future keeps earlier dates, matching exceptions and stable task ids', () {
    final db = open();
    final id = db.addPlan(draft(days: daily));
    final original = db.plansBetween(mon, nextMon);
    db
      ..setPlanDone(original.first, true)
      ..setPlanDone(original[2], true)
      ..updatePlan(original[2], draft(title: 'Заміна'), onlyThis: true)
      ..updatePlan(original[4], draft(title: 'Вечір'), onlyThis: true)
      ..setPlanDone(original[4], true)
      ..removePlan(original.last, onlyThis: true);
    final edited = db.plansBetween(wed, wed).single;
    db.updatePlan(
      edited,
      draft(title: 'Біг', start: wed, days: {1, 3, 5}),
      onlyThis: false,
    );
    final items = db.plansBetween(mon, nextMon);
    expect(items.map((e) => (e.date, e.plan.title, e.done)), [
      (mon, 'Розминка', true),
      (tue, 'Розминка', false),
      (wed, 'Біг', true),
      (fri, 'Вечір', true),
    ]);
    expect(items.every((e) => e.id == id), isTrue);
    expect(db.nextPlanDate(items[1]), wed);
    expect(db.nextPlanDate(items.last), DateTime(2026, 12, 23));
    db.removePlan(items[2], onlyThis: false);
    expect(db.plansBetween(mon, nextMon).map((e) => e.date), [mon, tue]);
    expect(db.nextPlanDate(items[1]), isNull);
  });

  test('Changing weekdays discards obsolete completions even if the schedule later reverts', () {
    final db = open();
    db.addPlan(draft(days: daily));
    final original = db.plansBetween(mon, wed);
    db
      ..setPlanDone(original[1], true)
      ..updatePlan(original.first, draft(days: weekly), onlyThis: false)
      ..updatePlan(original.first, draft(days: daily), onlyThis: false);
    expect(db.plansBetween(tue, tue).single.done, isFalse);
  });

  test('Removed areas remain on old tasks but cannot be newly linked or expose private data', () {
    final db = open();
    db.addPlan(draft(area: 'work'));
    db.removeArea('work');
    final item = db.plansBetween(mon, mon).single;
    db.updatePlan(
      item,
      draft(title: 'Нова назва', area: 'work'),
      onlyThis: true,
    );
    expect(db.plansBetween(mon, mon).single.plan.areaId, 'work');
    for (final area in ['work', 'missing', 'cycle']) {
      expect(() => db.addPlan(draft(area: area)), throwsArgumentError);
    }
    db.restoreArea('work');
    expect(db.plansBetween(mon, mon).single.plan.areaId, 'work');
  });

  test('Invalid or overlapping edits cannot destroy an existing series', () {
    final db = open();
    for (final invalid in [
      () => draft(title: '  '),
      () => draft(minutes: 1440),
      () => draft(minutes: -1),
      () => draft(days: {0}),
      () => draft(days: {8}),
    ]) {
      expect(() => db.addPlan(invalid()), throwsArgumentError);
    }
    db.addPlan(draft(days: weekly));
    final item = db.plansBetween(wed, wed).single;
    db.setPlanDone(item, true);
    expect(
      () => db.updatePlan(item, draft(start: mon), onlyThis: false),
      throwsArgumentError,
    );
    expect(db.plansBetween(mon, nextMon).map((e) => e.done), [
      false,
      true,
      false,
    ]);
  });
}
