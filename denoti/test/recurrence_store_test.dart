import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final mon = DateTime(2026, 12, 14);
  final tue = DateTime(2026, 12, 15);
  final wed = DateTime(2026, 12, 16);
  final fri = DateTime(2026, 12, 18);
  final nextMon = DateTime(2026, 12, 21);

  late Directory dir;
  String path() => '${dir.path}/denoti.sqlite';

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_recurrence_');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  JournalStore open() {
    final db = JournalStore.open(dir);
    addTearDown(db.close);
    return db;
  }

  PlanDraft draft(DateTime start, Recurrence rule, [String title = 'Йога']) =>
      PlanDraft(title: title, start: start, minutes: 600, rule: rule);

  const journal = (mood: 5, note: 'Запис до оновлення');
  const area = AreaEntry(scale: AreaScale.points, rating: 4);
  const tracker = TrackDay(count: 1);

  void createV5({bool broken = false}) {
    JournalStore.open(dir)
      ..setLanguage('uk')
      ..saveDay(mon, journal, {'work': area}, tracking: tracker)
      ..removeArea('work')
      ..close();

    // The schedules table is the only schema difference between v5 and v6.
    final db = sqlite3.open(path());
    try {
      db.execute('''
        DROP TABLE plan_schedules;
        CREATE TABLE plan_schedules (
          plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
          start TEXT NOT NULL,
          through_day TEXT CHECK (through_day IS NULL OR through_day >= start),
          weekdays INTEGER NOT NULL CHECK (weekdays BETWEEN 0 AND 127),
          title TEXT NOT NULL CHECK (length(trim(title)) > 0),
          minutes INTEGER NOT NULL CHECK (minutes BETWEEN 0 AND 1439),
          area_id TEXT REFERENCES areas(id) CHECK (area_id <> 'cycle'),
          PRIMARY KEY (plan_id, start),
          CHECK (weekdays <> 0 OR through_day IS start)
        );
        CREATE INDEX plan_end ON plan_schedules(through_day);
        INSERT INTO plans(id) VALUES (1), (2), (3);
        INSERT INTO plan_schedules VALUES
          (1, '2026-12-14', '2026-12-14', 0, 'Вихід', 540, 'work'),
          (2, '2026-12-14', NULL, 5, 'Ранок', 600, 'sport'),
          (3, '2026-12-14', '2026-12-15', 127, 'Щодня', 660, NULL),
          (3, '2026-12-16', NULL, 4, 'Щосереди', 720, NULL);
        INSERT INTO plan_days(plan_id, day, done, skipped) VALUES
          (2, '2026-12-14', 1, 0),
          (2, '2026-12-16', 0, 1),
          (3, '2026-12-15', 1, 0);
        INSERT INTO plan_days(plan_id, day, minutes, title) VALUES
          (2, '2026-12-21', 1200, 'Вечір');
      ''');
      if (broken) {
        db.execute('PRAGMA foreign_keys = OFF');
        db.execute(
          "UPDATE plan_schedules SET area_id='missing' WHERE plan_id=3",
        );
      }
      db.userVersion = 5;
    } finally {
      db.close();
    }
  }

  test(
    'v5 upgrade preserves weekly masks, split history and date exceptions',
    () {
      createV5();
      final store = open();
      final rows = store.plansBetween(mon, nextMon);
      expect(rows.map((r) => (r.id, r.date, r.plan.title, r.done)), [
        (1, mon, 'Вихід', false),
        (2, mon, 'Ранок', true),
        (3, mon, 'Щодня', false),
        (3, tue, 'Щодня', true),
        (3, wed, 'Щосереди', false),
        (2, nextMon, 'Вечір', false),
      ]);
      expect(rows[0].plan.rule.unit, RepeatUnit.once);
      expect(rows[0].plan.areaId, 'work');
      expect(rows[1].plan.rule.weekdays, {1, 3});
      expect(rows[2].plan.rule.unit, RepeatUnit.day);
      expect(rows[2].plan.weekdays, {1, 2, 3, 4, 5, 6, 7});
      expect(rows.last.plan.minutes, 1200);
      expect(rows.last.plan.areaId, isNull);
      expect(rows.last.series.areaId, 'sport');
      expect(store.nextPlanDate(rows[0]), isNull);
      expect(store.nextPlanDate(rows[1]), nextMon);
      expect(store.nextPlanDate(rows[3]), wed);
      expect(store.nextPlanDate(rows[4]), DateTime(2026, 12, 23));
      expect(store.language, 'uk');
      expect(store.readBetween(mon, mon)[mon], journal);
      expect(store.readAreasBetween(mon, mon)[mon], {'work': area});
      expect(store.readTracking(mon, mon)[mon], tracker);
      expect(store.addPlan(draft(fri, Recurrence(unit: RepeatUnit.year))), 4);
      final db = sqlite3.open(path(), mode: OpenMode.readOnly);
      addTearDown(db.close);
      expect(db.userVersion, 6);
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(db.select('PRAGMA quick_check').single.values.single, 'ok');
    },
  );

  test('v5 migration failure restores the old table, index and version', () {
    createV5(broken: true);
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    final db = sqlite3.open(path(), mode: OpenMode.readOnly);
    addTearDown(db.close);
    expect(db.userVersion, 5);
    expect(db.select('SELECT * FROM plan_schedules'), hasLength(4));
    expect(db.select('SELECT * FROM plan_days'), hasLength(4));
    expect(
      db.select("SELECT name FROM sqlite_master WHERE name='plan_end'"),
      hasLength(1),
    );
    expect(db.select('SELECT note FROM entries').single['note'], journal.note);
  });

  test('All rule fields survive reopen, including missing calendar dates', () {
    final db = JournalStore.open(dir);
    final rules = [
      Recurrence(
        unit: RepeatUnit.day,
        interval: 3,
        until: DateTime(2024, 1, 7),
      ),
      Recurrence(
        unit: RepeatUnit.week,
        interval: 2,
        weekdays: {1, 2, 5},
        count: 4,
      ),
      Recurrence(unit: RepeatUnit.month, monthDay: 31, count: 3),
      Recurrence(
        unit: RepeatUnit.month,
        ordinal: -1,
        weekday: 5,
        interval: 2,
        count: 2,
      ),
      Recurrence(unit: RepeatUnit.year, until: DateTime(2028, 2, 29)),
    ];
    final first = DateTime(2024);
    final leap = DateTime(2024, 2, 29);
    for (final rule in rules) {
      db.addPlan(draft(rule.unit == RepeatUnit.year ? leap : first, rule));
    }
    db.close();
    final reopened = open();
    final all = reopened.plansBetween(first, DateTime(2031));
    final expected = [
      [first, DateTime(2024, 1, 4), DateTime(2024, 1, 7)],
      [
        first,
        DateTime(2024, 1, 2),
        DateTime(2024, 1, 5),
        DateTime(2024, 1, 15),
      ],
      [DateTime(2024, 1, 31), leap, DateTime(2024, 3, 31)],
      [DateTime(2024, 1, 26), DateTime(2024, 3, 29)],
      [
        leap,
        DateTime(2025, 2, 28),
        DateTime(2026, 2, 28),
        DateTime(2027, 2, 28),
        DateTime(2028, 2, 29),
      ],
    ];
    for (var i = 0; i < rules.length; i++) {
      final items = all.where((r) => r.id == i + 1);
      expect(items.map((r) => r.date), expected[i]);
      expect(items.first.plan.rule, rules[i]);
      expect(reopened.nextPlanDate(items.first), expected[i][1]);
      expect(reopened.nextPlanDate(items.last), isNull);
    }
  });

  test('Last Monday, Wednesday and Thursday survive a mid-month edit', () {
    final db = JournalStore.open(dir);
    final start = DateTime(2024);
    final end = DateTime(2024, 4);
    final rule = Recurrence(
      unit: RepeatUnit.month,
      ordinal: -1,
      weekdays: {1, 3, 4},
      count: 8,
    );
    db.addPlan(draft(start, rule));
    final items = db.plansBetween(start, end);
    expect(items.first.series.rule, rule);
    expect(items.map((r) => r.date), [
      DateTime(2024, 1, 25),
      DateTime(2024, 1, 29),
      DateTime(2024, 1, 31),
      DateTime(2024, 2, 26),
      DateTime(2024, 2, 28),
      DateTime(2024, 2, 29),
      DateTime(2024, 3, 25),
      DateTime(2024, 3, 27),
    ]);
    final split = items[1].date;
    db
      ..setPlanDone(items.first, true)
      ..removePlan(items[3], onlyThis: true)
      ..updatePlan(
        items[4],
        draft(items[4].date, rule, 'Лише сьогодні'),
        onlyThis: true,
      )
      ..setPlanDone(items[4], true)
      ..updatePlan(
        items[1],
        draft(split, rule.startingAt(start, split), 'Разом'),
        onlyThis: false,
      )
      ..close();

    final reopened = open();
    final saved = reopened.plansBetween(start, end);
    expect(
      saved.map((r) => r.date),
      items.where((r) => r != items[3]).map((r) => r.date),
    );
    expect(saved.first.plan.title, 'Йога');
    expect(saved.first.done, isTrue);
    expect(saved[1].plan.title, 'Разом');
    expect(saved[1].series.rule.weekdays, {1, 3, 4});
    expect(saved[1].series.rule.count, 7);
    expect(saved[3].plan.title, 'Лише сьогодні');
    expect(saved[3].done, isTrue);
    expect(reopened.nextPlanDate(saved[2]), items[4].date);
    expect(reopened.nextPlanDate(saved.last), isNull);
  });

  test('Editing on a short February retains the original requested date', () {
    final db = JournalStore.open(dir);
    final start = DateTime(2024, 2, 29);
    final end = DateTime(2028, 2, 29);
    final monthly = Recurrence(unit: RepeatUnit.month, count: 3);
    final yearly = Recurrence(unit: RepeatUnit.year, until: end);
    final jan = DateTime(2025, 1, 31);
    final feb = DateTime(2025, 2, 28);
    db
      ..addPlan(draft(jan, monthly))
      ..addPlan(draft(start, yearly));
    for (final item in db.plansBetween(feb, feb)) {
      final rest = item.series.rule.startingAt(item.series.start, feb);
      db.updatePlan(item, draft(feb, rest), onlyThis: false);
    }
    db.close();

    final reopened = open();
    final split = reopened.plansBetween(feb, feb);
    expect(split.map((r) => r.series.rule.monthDay), [31, 29]);
    expect(reopened.nextPlanDate(split.first), DateTime(2025, 3, 31));
    final leap = reopened.plansBetween(DateTime(2028), DateTime(2029)).single;
    expect(leap.date, end);
    expect(reopened.nextPlanDate(leap), isNull);
  });

  test(
    'A skipped date uses one count and editing the rest preserves the limit',
    () {
      final store = open();
      final rule = Recurrence(unit: RepeatUnit.day, interval: 2, count: 5);
      store.addPlan(draft(mon, rule));
      final end = DateTime(2027);
      final original = store.plansBetween(mon, end);
      store
        ..setPlanDone(original.first, true)
        ..removePlan(original[1], onlyThis: true)
        ..updatePlan(
          original[3],
          draft(original[3].date, rule, 'Разова зміна'),
          onlyThis: true,
        )
        ..setPlanDone(original[3], true)
        ..updatePlan(
          original[2],
          draft(fri, rule.startingAt(mon, fri), 'Нова серія'),
          onlyThis: false,
        );
      final items = store.plansBetween(mon, end);
      expect(items.map((r) => (r.date, r.plan.title, r.done)), [
        (mon, 'Йога', true),
        (fri, 'Нова серія', false),
        (DateTime(2026, 12, 20), 'Разова зміна', true),
        (DateTime(2026, 12, 22), 'Нова серія', false),
      ]);
      expect(items[1].plan.rule.count, 3);
      expect(items[2].plan.rule, items[1].plan.rule);
      expect(store.nextPlanDate(items.first), fri);
      expect(store.nextPlanDate(items.last), isNull);
      store.removePlan(items[2], onlyThis: false);
      expect(store.plansBetween(mon, end).map((r) => r.date), [mon, fri]);
      expect(store.nextPlanDate(items[1]), isNull);
    },
  );

  test('An empty schedule cannot be saved', () {
    expect(
      () => draft(
        mon,
        Recurrence(unit: RepeatUnit.week, weekdays: {3}, until: tue),
      ),
      throwsArgumentError,
    );
    expect(
      () => draft(
        mon,
        Recurrence(unit: RepeatUnit.month, monthDay: 1, until: fri),
      ),
      throwsArgumentError,
    );
    expect(
      () => draft(
        mon,
        Recurrence(unit: RepeatUnit.day, until: DateTime(2026, 12, 13)),
      ),
      throwsArgumentError,
    );
  });
}
