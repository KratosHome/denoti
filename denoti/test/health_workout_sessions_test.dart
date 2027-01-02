import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

const _sessions = [
  (kind: WorkoutKind.running, duration: Duration(minutes: 30)),
  (kind: WorkoutKind.walking, duration: Duration(minutes: 20)),
  (kind: WorkoutKind.running, duration: Duration(minutes: 15)),
];
final _day = DateTime(2027, 1, 2);
final _sport = HealthDaySummary.fromWorkouts(_sessions);
final _totals = HealthDaySummary.fromJson(_sport.toJson());
const _sleep = HealthDaySummary(night: Duration(hours: 7, minutes: 57));

void _save(
  JournalStore store,
  HealthDaySummary? value, {
  bool sleep = false,
  bool workouts = true,
  String profile = 'local',
}) => store.updateHealthDays(
  profile,
  _day,
  _day,
  {_day: ?value},
  sleep: sleep,
  workouts: workouts,
);

HealthDaySummary? _read(JournalStore store, [String profile = 'local']) =>
    store.healthDays(profile, _day, _day)[_day];

void main() {
  test('ordered details survive a restart and do not change daily totals', () {
    final directory = Directory.systemTemp.createTempSync('workout-days-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = JournalStore.open(directory);
    try {
      _save(store, _sport);
      _save(store, _sleep, sleep: true, workouts: false);
      _save(store, _totals, profile: 'second');
      _save(store, _sport);
      expect(store.healthChanges.value, 3);
    } finally {
      store.close();
    }
    final reopened = JournalStore.open(directory);
    addTearDown(reopened.close);
    final combined = _read(reopened)!;
    expect(combined.sleep, _sleep.sleep);
    expect(combined.sport.inMinutes, 65);
    expect(combined.walk.inMinutes, 20);
    expect(combined.workoutSessions, _sessions);
    expect(_read(reopened, 'second'), _totals);
    expect(
      reopened.healthDays('local', _day, _day, includeWorkoutSessions: false),
      {_day: _totals.copyWith(night: _sleep.night)},
    );

    final reordered = HealthDaySummary.fromWorkouts(_sessions.reversed);
    _save(reopened, reordered);
    expect(_read(reopened)!.workoutSessions, _sessions.reversed);
    _save(reopened, reordered);
    expect(reopened.healthChanges.value, 1);
    _save(reopened, null);
    expect(_read(reopened), _sleep);
    _save(reopened, _totals);
    expect(_read(reopened)!.workoutSessions, hasLength(2));
    expect(reopened.healthChanges.value, 3);
  });

  test('old totals remain readable before and after upgrading the schema', () {
    final directory = Directory.systemTemp.createTempSync('workout-upgrade-');
    addTearDown(() => directory.deleteSync(recursive: true));
    final initial = JournalStore.open(directory);
    try {
      _save(initial, _totals);
    } finally {
      initial.close();
    }
    final db = sqlite3.open('${directory.path}/denoti.sqlite');
    try {
      db.execute('DROP TABLE health_workouts');
    } finally {
      db.close();
    }
    final store = JournalStore.open(directory);
    addTearDown(store.close);
    expect(_read(store), _totals);
    _save(store, _sport);
    expect(_read(store), _sport);
    _save(store, _totals);
    expect(_read(store), _totals);
  });

  test(
    'only type and duration are retained, rejecting extra or invalid data',
    () {
      expect(_sport.toJson(), {
        'workouts': {'walking': 1200000, 'running': 2700000},
      });
      expect(_sport.workoutJson(), [
        ['running', 1800000],
        ['walking', 1200000],
        ['running', 900000],
      ]);
      expect(HealthDaySummary.fromWorkoutJson(_sport.workoutJson()), _sport);
      expect(_totals.workoutJson(), isNull);
      expect(
        HealthDaySummary.fromWorkouts([_sessions.first]).workoutJson(),
        isNull,
      );
      for (final invalid in [
        ['unknown', 1000],
        ['walking', -1],
        ['walking', 0],
        ['walking', 1.5],
        ['walking', 604800000],
        ['running', 1000, 'source'],
        {'kind': 'running', 'activeMs': 1000},
      ]) {
        expect(
          () => HealthDaySummary.fromWorkoutJson([
            ['running', 1000],
            invalid,
          ]),
          throwsFormatException,
        );
      }
    },
  );

  test(
    'a fragmented day falls back to complete totals without breaking import',
    () {
      final store = JournalStore.memory();
      addTearDown(store.close);
      const fragment = (
        kind: WorkoutKind.elliptical,
        duration: Duration(seconds: 1),
      );
      const limit = HealthDaySummary.maxSessions;
      _save(store, HealthDaySummary.fromWorkouts(List.filled(limit, fragment)));
      expect(_read(store)!.workoutSessions, hasLength(limit));
      _save(
        store,
        HealthDaySummary.fromWorkouts(List.filled(limit + 1, fragment)),
      );
      expect(_read(store)!.workoutJson(), isNull);
      expect(_read(store)!.sport.inSeconds, limit + 1);
    },
  );
}
