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
  final daily = Recurrence(unit: RepeatUnit.day);
  const custom = 'custom_10000000-0000-4000-8000-0123456789ab.wav';

  Directory tmp() {
    final dir = Directory.systemTemp.createTempSync('denoti_alerts_');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  JournalStore open([Directory? dir]) {
    final store = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  PlanDraft task(
    DateTime start,
    int? notifyBefore, {
    Recurrence? rule,
    String title = 'Звіт',
    int minutes = 600,
  }) => PlanDraft(
    title: title,
    start: start,
    minutes: minutes,
    notifyBefore: notifyBefore,
    rule: rule ?? daily,
  );

  ReminderDraft reminder({
    String title = ' Відпочинок ',
    List<int> times = const [1080, 540],
    String? area,
    String? sound,
    Recurrence? rule,
  }) => ReminderDraft(
    title: title,
    start: mon,
    times: times,
    areaId: area,
    sound: sound,
    rule: rule ?? daily,
  );

  test('Version 6 schedules, day overrides, skips and history stay silent and intact', () {
    final dir = tmp();
    const entry = (mood: 4, note: 'Запис');
    const tracker = TrackDay(count: 2);
    final db = JournalStore.open(dir)
      ..saveDay(mon, entry, {}, tracking: tracker);
    for (var i = 0; i < 16; i++) {
      db.addPlan(task(mon, null, title: 'Задача $i', minutes: 600 + i));
    }
    final items = db.plansBetween(mon, mon);
    db
      ..setPlanDone(items.first, true)
      ..removePlan(items[1], onlyThis: true)
      ..updatePlan(items[2], task(mon, null, title: 'Зміна'), onlyThis: true)
      ..close();

    final file = '${dir.path}/denoti.sqlite';
    final legacy = sqlite3.open(file);
    restoreV6Fixture(legacy);
    legacy.close();
    final store = open(dir);
    expect(store.reminders(), isEmpty);
    expect(store.notifiedPlans(mon, 60), isEmpty);
    expect(store.plansBetween(tue, tue), hasLength(16));
    final saved = store.plansBetween(mon, mon);
    expect(saved, hasLength(15));
    expect(saved.first.done, isTrue);
    expect(saved[1].plan.title, 'Зміна');
    expect(saved.every((p) => p.plan.notifyBefore == null), isTrue);
    expect(store.readBetween(mon, mon)[mon], entry);
    expect(store.readTracking(mon, mon)[mon], tracker);
    store.updatePlan(saved[1], task(mon, 0), onlyThis: true);
    expect(store.notifiedPlans(mon, 60).single.date, mon);
    final check = sqlite3.open(file, mode: OpenMode.readOnly);
    addTearDown(check.close);
    expect(check.userVersion, 10);
    expect(check.select('PRAGMA foreign_key_check'), isEmpty);
    expect(check.select('PRAGMA quick_check').single.values.single, 'ok');
  });

  test('Migration rolls back if a new table cannot be created', () {
    final dir = tmp();
    JournalStore.open(dir)
      ..addPlan(task(mon, null))
      ..close();
    final legacy = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(legacy.close);
    restoreV6Fixture(legacy);
    legacy.execute('CREATE TABLE reminders(dummy INTEGER)');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(legacy.userVersion, 6);
    expect(
      legacy.select('SELECT title FROM plan_schedules').single['title'],
      'Звіт',
    );
    for (final table in ['plan_schedules', 'plan_days']) {
      expect(
        legacy.select('PRAGMA table_info($table)').map((r) => r['name']),
        isNot(contains('notify_before')),
      );
    }
  });

  test('A muted date and a skipped date stay silent when a series changes', () {
    final dir = tmp();
    final store = JournalStore.open(dir);
    store.addPlan(task(mon, 10));
    final week = store.plansBetween(mon, fri);
    store
      ..updatePlan(week[2], task(wed, null), onlyThis: true)
      ..removePlan(week[3], onlyThis: true)
      ..updatePlan(week[4], task(fri, 0, minutes: 12), onlyThis: true)
      ..updatePlan(week[1], task(tue, 30), onlyThis: false)
      ..setPlanDone(week[1], true)
      ..close();
    final db = open(dir);
    final next = db.notifiedPlans(mon, 3);
    expect(next.map((item) => (item.date, item.plan.notifyBefore)), [
      (mon, 10),
      (fri, 0),
      (DateTime(2026, 12, 19), 30),
    ]);
    expect(db.plansBetween(wed, wed).single.plan.notifyBefore, isNull);
    db.setPlanDone(week[1], false);
    expect(db.notifiedPlans(mon, 2).map((p) => p.date), [mon, tue]);
    expect(db.notifiedPlans(tue, 0), isEmpty);
    db.removePlan(week[4], onlyThis: false);
    expect(db.notifiedPlans(mon, 10).map((p) => p.date), [mon, tue]);
  });

  test(
    'Only enabled exceptions of a silent series are emitted, even years later',
    () {
      final db = open();
      db.addPlan(task(mon, null));
      final day = DateTime(2099, 1, 2);
      final item = db.plansBetween(day, day).single;
      db.updatePlan(
        item,
        task(day, 60, minutes: 15, title: 'Опівночі'),
        onlyThis: true,
      );
      expect(db.notifiedPlans(mon, 3).single.plan.notifyBefore, 60);
      expect(db.notifiedPlans(mon, 3).single.plan.title, 'Опівночі');
      db.setPlanDone(item, true);
      expect(db.notifiedPlans(mon, 3), isEmpty);
      db.setPlanDone(item, false);
      expect(db.notifiedPlans(day, 3).single.date, day);
      db.removePlan(item, onlyThis: true);
      expect(db.notifiedPlans(mon, 3), isEmpty);
    },
  );

  test('Limit per series covers sparse dates and applies after filtering', () {
    final db = open();
    final first = db.addPlan(task(mon, 0, minutes: 530));
    final yearly = db.addPlan(
      task(
        mon,
        5,
        rule: Recurrence(unit: RepeatUnit.year, interval: 99),
        minutes: 10,
      ),
    );
    final rows = db.notifiedPlans(mon, 2, include: (item) => item.date != mon);
    expect(rows.map((item) => (item.id, item.date)), [
      (first, tue),
      (first, wed),
      (yearly, DateTime(2125, 12, 14)),
      (yearly, DateTime(2224, 12, 14)),
    ]);
    expect(db.notifiedPlans(mon, 1).map((item) => item.id), [yearly, first]);
    expect(() => task(mon, 15), throwsArgumentError);
    expect(() => task(mon, -1), throwsArgumentError);
  });

  test(
    'A reminder retains its ordered times, recurrence, sound, pause and id',
    () {
      final dir = tmp();
      final db = JournalStore.open(dir);
      final times = [1439, 0, 900];
      final rule = Recurrence(
        unit: RepeatUnit.month,
        ordinal: -1,
        weekdays: {3, 5},
        interval: 2,
        count: 6,
      );
      final draft = reminder(
        times: times,
        area: 'sport',
        sound: 'chime',
        rule: rule,
      );
      final id = db.addReminder(draft);
      times.clear();
      db
        ..pauseReminder(id, true)
        ..close();
      final store = open(dir);
      final item = store.reminders().single;
      expect(item.id, id);
      expect(item.paused, isTrue);
      expect(item.draft.title, 'Відпочинок');
      expect(item.draft.times, [0, 900, 1439]);
      expect(() => item.draft.times.add(1), throwsUnsupportedError);
      expect(item.draft.sound, 'chime');
      expect(item.draft.areaId, 'sport');
      expect(item.draft.rule, rule);
      final end = Recurrence(unit: RepeatUnit.week, weekdays: {1}, until: fri);
      store.updateReminder(id, reminder(times: [570], rule: end));
      final updated = store.reminders().single;
      expect(updated.paused, isTrue);
      expect(updated.draft.times, [570]);
      expect(updated.draft.rule, end);
      expect(updated.draft.areaId, isNull);
      expect(updated.draft.sound, isNull);
      store.pauseReminder(id, false);
      expect(store.reminders().single.paused, isFalse);
      store.removeReminder(id);
      expect(store.reminders(), isEmpty);
      expect(() => store.updateReminder(id, draft), throwsStateError);
      expect(store.addReminder(draft), greaterThan(id));
    },
  );

  test('Private and invalid inputs cannot overwrite existing reminders', () {
    final db = open();
    final id = db.addReminder(reminder(area: 'work'));
    db.removeArea('work');
    db.updateReminder(id, reminder(area: 'work', title: 'Зустріч'));
    expect(() => db.addReminder(reminder(area: 'work')), throwsArgumentError);
    expect(() => reminder(area: 'cycle'), throwsArgumentError);
    expect(
      () => db.addReminder(reminder(area: 'unknown')),
      throwsArgumentError,
    );
    expect(
      () => db.updateReminder(id, reminder(title: '  ')),
      throwsArgumentError,
    );
    expect(
      () => db.updateReminder(id, reminder(sound: 'unknown')),
      throwsArgumentError,
    );
    expect(
      () => reminder(
        rule: Recurrence(unit: RepeatUnit.day, until: DateTime(2025)),
      ),
      throwsArgumentError,
    );
    for (final times in <List<int>>[
      [],
      [0, 1, 2, 3],
      [42, 42],
      [-1],
      [1440],
    ]) {
      expect(() => reminder(times: times), throwsArgumentError);
    }
    expect(db.reminders().single.draft.title, 'Зустріч');
  });

  test(
    'Deleting an imported sound resets its groups and direct overrides only',
    () {
      final dir = tmp();
      final db = JournalStore.open(dir);
      db
        ..addSound(custom, ' Мій звук ')
        ..setSound('task', 'dew')
        ..setSound('cycle', 'silent')
        ..setSound('area:work', custom)
        ..setSound('reminder', custom)
        ..addReminder(reminder(sound: custom))
        ..addReminder(reminder(sound: 'orbit'))
        ..close();
      final reopened = open(dir);
      expect(reopened.customSounds, {custom: 'Мій звук'});
      expect(reopened.soundFor('area:work'), custom);
      expect(reopened.soundFor('reminder'), custom);
      expect(reopened.reminders().first.draft.sound, custom);
      reopened.removeSound(custom);
      expect(reopened.customSounds, isEmpty);
      expect(reopened.soundFor('area:work'), isNull);
      expect(reopened.soundFor('reminder'), isNull);
      expect(reopened.soundFor('task'), 'dew');
      expect(reopened.soundFor('cycle'), 'silent');
      expect(reopened.reminders().map((item) => item.draft.sound), [
        null,
        'orbit',
      ]);
      reopened.setSound('task', null);
      expect(reopened.soundFor('task'), isNull);
      expect(() => reopened.removeSound('system'), throwsArgumentError);
      expect(() => reopened.addSound('../$custom', 'x'), throwsArgumentError);
      expect(
        () => reopened.setSound('area:cycle', 'silent'),
        throwsArgumentError,
      );
      expect(
        () => reopened.setSound('area:missing', 'tide'),
        throwsArgumentError,
      );
      expect(() => reopened.setSound('task', custom), throwsArgumentError);
      expect(() => reopened.setSound('wrong', 'system'), throwsArgumentError);
    },
  );
}
