import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

const _empty = (mood: null, note: '');
const _walk = GoalRule(
  name: 'Вечірня прогулянка',
  areaId: 'sport',
  target: 3,
  minimum: 20,
);
const _work = GoalRule(name: 'Підсумок', areaId: 'work', target: 1);
const _note = AreaEntry(scale: AreaScale.points, note: 'Готово');

DateTime _dec(int day) => DateTime(2026, 12, day);
Map<String, AreaEntry> _sport(int minutes, {bool walk = true}) => {
  'sport': AreaEntry(scale: AreaScale.faces, walk: walk, duration: minutes),
};

void main() {
  late Directory dir;
  late String path;
  late JournalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_weekly_goals_');
    path = '${dir.path}/denoti.sqlite';
    store = JournalStore.open(dir);
    addTearDown(() {
      store.close();
      dir.deleteSync(recursive: true);
    });
  });

  void reopen() {
    store.close();
    store = JournalStore.open(dir);
  }

  test('One saved walk per date, live progress, permanent first reward', () {
    final id = store.saveWeeklyGoal(_dec(9), _walk);
    WeeklyGoal progress() => store.weeklyGoals(_dec(13)).single;
    store
      ..saveDay(_dec(11), _empty, _sport(30))
      ..saveDay(_dec(9), _empty, _sport(30))
      ..saveDay(_dec(9), _empty, _sport(30))
      ..saveDay(_dec(10), _empty, _sport(60, walk: false))
      ..writeDraft(_dec(13), DaySnapshot(areas: _sport(45)));
    expect(progress().complete, isFalse);
    expect(store.goalReward, isNull);
    store.saveDay(_dec(13), _empty, _sport(45));
    expect(progress().entries.keys, [_dec(9), _dec(11), _dec(13)]);
    expect(progress().minutes, 105);
    expect(progress().complete, isTrue);
    expect(store.goalReward, (id: id, monday: _dec(7)));
    store.writeDraft(_dec(13), DaySnapshot(areas: _sport(15)));
    expect(progress().minutes, 105);
    store.saveDay(_dec(13), _empty, _sport(15));
    expect(progress().minutes, 60);
    expect(progress().entries.keys, [_dec(9), _dec(11)]);
    expect(progress().complete, isFalse);
    store
      ..deleteDay(_dec(11))
      ..saveDay(_dec(14), _empty, {'work': _note})
      ..saveWeeklyGoal(_dec(14), _work);
    reopen();
    expect(progress().entries.keys, [_dec(9)]);
    expect(store.goalReward, (id: id, monday: _dec(7)));
    expect(store.weeklyGoals(_dec(14)).first.entries, isEmpty);
  });

  test('Backdating, creating and editing honor existing journal progress', () {
    store
      ..saveDay(_dec(11), _empty, _sport(45))
      ..saveDay(_dec(14), _empty, _sport(20));
    final id = store.saveWeeklyGoal(_dec(9), _walk);
    expect(store.goalReward, isNull);
    store.saveWeeklyGoal(
      _dec(10),
      const GoalRule(name: 'Ранок', areaId: 'sport', target: 1, minimum: 30),
      id: id,
    );
    expect(store.goalReward, (id: id, monday: _dec(7)));
    expect(store.weeklyGoals(_dec(11)).single.rule.name, 'Ранок');
  });

  test('A retroactive goal can first succeed in a later saved week', () {
    store.saveDay(_dec(14), _empty, {'work': _note});
    final id = store.saveWeeklyGoal(_dec(7), _work);
    expect(store.goalReward, (id: id, monday: _dec(14)));
  });

  test('Multiple independent goals, version changes, history and archive', () {
    final id = store.saveWeeklyGoal(_dec(9), _walk);
    final second = store.saveWeeklyGoal(
      _dec(10),
      const GoalRule(name: ' Записи ', areaId: 'sport', target: 2),
    );
    store.saveDay(_dec(9), _empty, _sport(45));
    final first = store.weeklyGoals(_dec(7));
    expect(first.map((g) => g.id), [id, second]);
    expect(first.last.rule.name, 'Записи');
    expect(first.last.entries, isEmpty);
    expect(store.dayGoals(_dec(7)).map((g) => g.target), [3, 0]);
    store.saveWeeklyGoal(_dec(17), _work, id: id);
    store.saveDay(_dec(15), _empty, {'work': _note});
    expect(store.goalReward, (id: id, monday: _dec(14)));
    expect(store.weeklyGoals(_dec(13)).first.rule.areaId, 'sport');
    expect(store.weeklyGoals(_dec(14)).first.rule.areaId, 'work');
    store.endWeeklyGoal(_dec(18), id);
    reopen();
    expect(store.weeklyGoals(_dec(14)).single.id, second);
    final archive = store.weeklyGoals(_dec(14), includeEnded: true);
    expect(archive.first.ended, isTrue);
    expect(archive.first.entries, {_dec(15): _note});
    expect(archive.last.ended, isFalse);
    expect(store.weeklyGoals(_dec(21), includeEnded: true).single.id, second);
    expect(store.weeklyGoals(_dec(13)).first.id, id);
    expect(store.weeklyGoals(_dec(6)), isEmpty);
    expect(() => store.endWeeklyGoal(_dec(18), id), throwsStateError);
    expect(
      () => store.saveWeeklyGoal(_dec(18), _walk, id: id),
      throwsStateError,
    );
    expect(
      () => store.saveWeeklyGoal(_dec(6), _walk, id: second),
      throwsStateError,
    );
    expect(store.goalReward, (id: id, monday: _dec(14)));
  });

  test(
    'Custom areas use their own saved note and survive hiding and removal',
    () {
      const area = Area(id: 'books', name: 'Читання', scale: AreaScale.points);
      const rule = GoalRule(name: 'Що прочитано', areaId: 'books', target: 1);
      store.putArea(area);
      final id = store.saveWeeklyGoal(_dec(9), rule);
      store.saveDay(
        _dec(9),
        (mood: 5, note: 'Загальна'),
        {'books': _note.copyWith(note: ' \t\n', rating: 4), 'work': _note},
      );
      expect(store.goalReward, isNull);
      store.saveDay(_dec(10), _empty, {'books': _note});
      expect(store.goalReward, (id: id, monday: _dec(7)));
      store.putArea(area.copyWith(visible: false));
      expect(store.weeklyGoals(_dec(9)), isEmpty);
      expect(() => store.saveWeeklyGoal(_dec(9), rule), throwsStateError);
      store.removeArea(area.id);
      expect(store.weeklyGoals(_dec(9)), isEmpty);
      final history = store.weeklyGoals(_dec(9), includeEnded: true).single;
      expect(history.ended, isTrue);
      expect(history.entries, {_dec(10): _note});
      store.restoreArea(area.id);
      expect(store.weeklyGoals(_dec(9)).single.id, id);
    },
  );

  test(
    'Reminder mask, time, preferences and custom sound follow the version',
    () {
      const sound = 'custom_a1111111-b222-4333-8444-555555555555.wav';
      store.addSound(sound, 'Ліс');
      final id = store.saveWeeklyGoal(
        _dec(9),
        const GoalRule(
          name: 'У парку',
          areaId: 'sport',
          target: 3,
          minimum: 30,
          preferences: {'park', 'friends'},
          weekdays: 65,
          reminderMinutes: 1410,
          sound: sound,
        ),
      );
      store
        ..saveWeeklyGoal(_dec(15), _walk, id: id)
        ..endWeeklyGoal(_dec(22), id);
      reopen();
      final before = store.weeklyGoals(_dec(9)).single.rule;
      expect(before.preferences, {'park', 'friends'});
      expect(before.weekdays, 65);
      expect(before.reminderMinutes, 1410);
      expect(before.sound, sound);
      final after = store.weeklyGoals(_dec(15)).single.rule;
      expect(after.weekdays, 0);
      expect(after.reminderMinutes, 1260);
      expect(after.sound, isNull);
      expect(store.goalReminderWeeks, [_dec(7), _dec(14), _dec(21)]);
      store.removeSound(sound);
      expect(store.weeklyGoals(_dec(9)).single.rule.sound, isNull);
    },
  );

  test(
    'Invalid edits and private tracker data do not affect goals or rewards',
    () {
      store
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..saveCounter(_dec(9), 2)
        ..saveCycleDay(_dec(9), const TrackDay(flow: 1));
      final id = store.saveWeeklyGoal(
        _dec(9),
        const GoalRule(name: 'Разом', areaId: 'love', target: 1),
      );
      for (final rule in [
        const GoalRule(name: 'Цикл', areaId: 'cycle', target: 1),
        const GoalRule(name: ' ', areaId: 'work', target: 1),
        GoalRule(name: 'Я' * 81, areaId: 'love', target: 1),
        const GoalRule(name: 'A', areaId: 'work', target: 0),
        const GoalRule(name: 'A', areaId: 'work', target: 8),
        const GoalRule(name: 'A', areaId: 'work', target: 1, minimum: 10),
        const GoalRule(name: 'A', areaId: 'sport', target: 1, minimum: 15),
        const GoalRule(
          name: 'A',
          areaId: 'work',
          target: 1,
          preferences: {'unknown'},
        ),
        const GoalRule(name: 'A', areaId: 'work', target: 1, weekdays: 128),
        const GoalRule(
          name: 'A',
          areaId: 'work',
          target: 1,
          reminderMinutes: 1440,
        ),
        const GoalRule(
          name: 'A',
          areaId: 'work',
          target: 1,
          sound: 'unavailable',
        ),
      ]) {
        expect(
          () => store.saveWeeklyGoal(_dec(9), rule, id: id),
          throwsArgumentError,
        );
      }
      final goal = store.weeklyGoals(_dec(9)).single;
      expect(goal.rule.name, 'Разом');
      expect(goal.entries, isEmpty);
      expect(store.goalReward, isNull);
    },
  );

  test('Failed reward write rolls back the triggering journal update', () {
    store.saveWeeklyGoal(_dec(9), _work);
    final db = sqlite3.open(path);
    db.execute('''
      CREATE TRIGGER reject_reward BEFORE INSERT ON goal_rewards
      BEGIN SELECT RAISE(ABORT,'reward failed'); END;
    ''');
    db.close();
    store.writeDraft(_dec(9), const DaySnapshot(areas: {'work': _note}));
    expect(
      () => store.saveDay(_dec(9), _empty, {'work': _note}),
      throwsA(isA<SqliteException>()),
    );
    expect(store.readBetween(_dec(9), _dec(9)), isEmpty);
    expect(store.readDraft(_dec(9))!.areas, {'work': _note});
    expect(store.goalReward, isNull);
  });

  test(
    'v13 migrates changed and restarted templates, including prior reward',
    () {
      store
        ..saveDay(_dec(9), _empty, _sport(30))
        ..saveDay(_dec(11), _empty, _sport(30))
        ..saveDay(_dec(13), _empty, _sport(45))
        ..saveDay(_dec(14), _empty, {'work': _note});
      final db = sqlite3.open(path);
      restoreV13Fixture(db);
      db.execute('''
      INSERT INTO day_goals VALUES
        ('sport','2026-12-07',3,20), ('sport','2026-12-14',4,45),
        ('sport','2026-12-21',0,20), ('sport','2026-12-28',1,10),
        ('work','2026-12-07',1,0), ('work','2026-12-14',0,0);
    ''');
      db.close();
      reopen();
      final first = store.weeklyGoals(_dec(9)).first;
      expect(first.rule.name, '');
      expect(first.minutes, 105);
      expect(store.goalReward, (id: first.id, monday: _dec(7)));
      expect(store.dayGoals(_dec(9)).map((g) => g.target), [3, 1]);
      final updated = store.weeklyGoals(_dec(15)).single;
      expect(updated.id, first.id);
      expect(updated.rule.minimum, 45);
      expect(updated.rule.target, 4);
      expect(store.weeklyGoals(_dec(21)), isEmpty);
      expect(store.weeklyGoals(_dec(28)).single.id, isNot(first.id));
      final check = sqlite3.open(path);
      expect(check.userVersion, 15);
      expect(check.select('SELECT * FROM goal_versions'), hasLength(4));
      expect(check.select('PRAGMA foreign_key_check'), isEmpty);
      check.close();
    },
  );

  test(
    'Migration ignores stopped weeks but credits historical hidden areas',
    () {
      store
        ..saveDay(_dec(9), _empty, {'work': _note})
        ..saveDay(_dec(17), _empty, _sport(20))
        ..removeArea('sport');
      final db = sqlite3.open(path);
      restoreV13Fixture(db);
      db.execute('''
      INSERT INTO day_goals VALUES
        ('work','2026-11-30',1,0), ('work','2026-12-07',0,0),
        ('sport','2026-12-14',1,20);
    ''');
      db.close();
      reopen();
      expect(store.weeklyGoals(_dec(17)), isEmpty);
      final walk = store.weeklyGoals(_dec(17), includeEnded: true).single;
      expect(walk.area.id, 'sport');
      expect(store.goalReward, (id: walk.id, monday: _dec(14)));
    },
  );

  test('A calendar week can cross a year boundary without double counting', () {
    final sunday = DateTime(2027, 1, 3, 23, 59);
    store
      ..saveDay(_dec(28), _empty, _sport(20))
      ..saveDay(_dec(31), _empty, _sport(20))
      ..saveDay(sunday, _empty, _sport(30));
    final id = store.saveWeeklyGoal(sunday, _walk);
    final progress = store.weeklyGoals(_dec(30)).single;
    expect(progress.entries.keys, [_dec(28), _dec(31), DateTime(2027, 1, 3)]);
    expect(store.goalReward, (id: id, monday: _dec(28)));
    expect(store.weeklyGoals(DateTime(2027, 1, 4)).single.entries, isEmpty);
  });

  test('v14 migration conflict rolls back without dropping old goals', () {
    final db = sqlite3.open(path);
    addTearDown(db.close);
    restoreV13Fixture(db);
    db.execute('''
      INSERT INTO day_goals VALUES ('work','2026-12-07',2,0);
      CREATE TABLE goal_rewards(dummy INTEGER);
    ''');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(db.userVersion, 13);
    expect(db.select('SELECT target FROM day_goals').single['target'], 2);
    expect(
      db.select("SELECT name FROM sqlite_master WHERE name='goals'"),
      isEmpty,
    );
  });
}
