import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  const custom = 'custom_00000000-0101-40ab-92de-123456789abc.wav';
  final date = DateTime(2026, 12, 16);
  final once = Recurrence(unit: RepeatUnit.once);

  Directory temp() {
    final dir = Directory.systemTemp.createTempSync('denoti_alarm_');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  JournalStore open([Directory? dir]) {
    final db = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(db.close);
    return db;
  }

  AlarmDraft alarm({
    int minutes = 450,
    Recurrence? rule,
    String title = '  Прокинутися  ',
    String? sound,
    bool snooze = true,
  }) => AlarmDraft(
    title: title,
    start: DateTime(2026, 12, 16, 17, 32),
    minutes: minutes,
    rule: rule ?? once,
    sound: sound,
    snooze: snooze,
  );

  test('Migrating v7 keeps tasks, reminders, journal and imported sounds', () {
    final dir = temp();
    const entry = (mood: 4, note: 'Запис');
    final daily = Recurrence(unit: RepeatUnit.day, count: 10);
    final db = JournalStore.open(dir)
      ..markStarted()
      ..setLanguage('uk')
      ..saveDay(date, entry, {})
      ..addSound(custom, 'Птахи')
      ..setSound('task', 'silent')
      ..setSound('reminder', custom)
      ..addPlan(
        PlanDraft(title: 'Звіт', start: date, minutes: 550, notifyBefore: 30),
      );
    final id = db.addReminder(
      ReminderDraft(
        title: 'Перерва',
        start: date,
        times: [600, 720, 840],
        rule: daily,
        sound: custom,
      ),
    );
    db
      ..pauseReminder(id, true)
      ..close();

    final file = '${dir.path}/denoti.sqlite';
    final old = sqlite3.open(file);
    restoreV7Fixture(old);
    old.close();
    final migrated = open(dir);
    expect(migrated.started, isTrue);
    expect(migrated.language, 'uk');
    expect(migrated.readBetween(date, date)[date], entry);
    expect(migrated.alarms(), isEmpty);
    expect(migrated.soundFor('alarm'), isNull);
    expect(migrated.soundFor('task'), 'silent');
    expect(migrated.soundFor('reminder'), custom);
    expect(migrated.notifiedPlans(date, 1).single.plan.notifyBefore, 30);
    final reminder = migrated.reminders().single;
    expect(reminder.id, id);
    expect(reminder.paused, isTrue);
    expect(reminder.draft.rule, daily);
    expect(reminder.draft.times, [600, 720, 840]);
    expect(reminder.draft.sound, custom);
    migrated.addAlarm(alarm(sound: custom));
    expect(migrated.alarms().single.draft.sound, custom);
    final check = sqlite3.open(file, mode: OpenMode.readOnly);
    addTearDown(check.close);
    expect(check.userVersion, 14);
    expect(check.select('PRAGMA foreign_key_check'), isEmpty);
    expect(check.select('PRAGMA quick_check').single.values.single, 'ok');
  });

  test('A schema conflict in v8 rolls back the entire upgrade from v6', () {
    final dir = temp();
    JournalStore.open(dir)
      ..markStarted()
      ..close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    restoreV6Fixture(db);
    db.execute('CREATE TABLE alarms (existing INTEGER)');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(db.userVersion, 6);
    expect(db.select('SELECT started FROM preferences').single['started'], 1);
    expect(db.select('PRAGMA table_info(alarms)').single['name'], 'existing');
    expect(db.select('PRAGMA table_info(reminders)'), isEmpty);
    expect(db.select('PRAGMA table_info(notification_sounds)'), isEmpty);
  });

  test('Updating a paused alarm keeps its id and replaces all rule fields', () {
    final dir = temp();
    final previous = JournalStore.open(dir);
    final rule = Recurrence(
      unit: RepeatUnit.month,
      interval: 2,
      weekdays: {2, 5},
      ordinal: -1,
      count: 4,
    );
    final id = previous.addAlarm(
      alarm(rule: rule, sound: 'dew', snooze: false),
    );
    previous
      ..pauseAlarm(id, true)
      ..close();

    final db = open(dir);
    final item = db.alarms().single;
    expect(item.id, id);
    expect(item.paused, isTrue);
    expect(item.draft.title, 'Прокинутися');
    expect(item.draft.start, date);
    expect(item.draft.minutes, 450);
    expect(item.draft.rule, rule);
    expect(item.draft.sound, 'dew');
    expect(item.draft.snooze, isFalse);

    final yearly = Recurrence(
      unit: RepeatUnit.year,
      monthDay: 31,
      until: DateTime(2030),
    );
    db.updateAlarm(id, alarm(minutes: 0, rule: yearly));
    final edited = db.alarms().single;
    expect(edited.id, id);
    expect(edited.paused, isTrue);
    expect(edited.draft.minutes, 0);
    expect(edited.draft.rule, yearly);
    expect(edited.draft.sound, isNull);
    expect(edited.draft.snooze, isTrue);
    db.pauseAlarm(id, false);
    expect(db.alarms().single.paused, isFalse);
    db.removeAlarm(id);
    expect(db.alarms(), isEmpty);
    expect(() => db.pauseAlarm(id, true), throwsStateError);
    expect(() => db.updateAlarm(id, alarm()), throwsStateError);
    expect(() => db.removeAlarm(id), throwsStateError);
    expect(db.addAlarm(alarm()), greaterThan(id));
  });

  test('Same-minute alarms stay independent, ordered by time then id', () {
    final db = open();
    final late = db.addAlarm(alarm(minutes: 1439));
    final first = db.addAlarm(alarm(minutes: 0));
    final second = db.addAlarm(alarm(minutes: 0));
    db.pauseAlarm(first, true);
    expect(db.alarms().map((a) => (a.id, a.paused)), [
      (first, true),
      (second, false),
      (late, false),
    ]);
    db.removeAlarm(first);
    expect(db.alarms().map((a) => a.id), [second, late]);
  });

  test(
    'Invalid alarm, missing sound or silence leaves existing values intact',
    () {
      final db = open()..setSound('alarm', 'chime');
      final id = db.addAlarm(alarm(sound: 'system'));
      for (final minutes in [-1, 1440]) {
        expect(() => alarm(minutes: minutes), throwsArgumentError);
      }
      expect(
        () => alarm(
          rule: Recurrence(unit: RepeatUnit.week, weekdays: {1}, until: date),
        ),
        throwsArgumentError,
      );
      for (final title in ['  ', 'x\u0000y']) {
        expect(
          () => db.updateAlarm(id, alarm(title: title)),
          throwsArgumentError,
        );
      }
      for (final sound in ['silent', 'unknown', custom]) {
        expect(
          () => db.updateAlarm(id, alarm(sound: sound)),
          throwsArgumentError,
        );
        expect(() => db.setSound('alarm', sound), throwsArgumentError);
      }
      expect(db.soundFor('alarm'), 'chime');
      expect(db.alarms().single.draft.sound, 'system');
      expect(db.alarms().single.draft.title, 'Прокинутися');
    },
  );

  test('Removing imported audio restores inheritance and keeps schedules', () {
    final db = open()
      ..addSound(custom, 'Птахи')
      ..setSound('alarm', custom)
      ..setSound('cycle', 'silent')
      ..addAlarm(alarm(sound: custom))
      ..addAlarm(alarm(sound: 'tide'));
    expect(db.soundFor('alarm'), custom);
    db.removeSound(custom);
    expect(db.soundFor('alarm'), isNull);
    expect(db.soundFor('cycle'), 'silent');
    expect(db.alarms().map((item) => item.draft.sound), [null, 'tide']);
    expect(db.alarms().every((item) => !item.paused), isTrue);
  });
}
