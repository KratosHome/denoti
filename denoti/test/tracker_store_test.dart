import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final day = DateTime(2024, 2, 29);
  const empty = (mood: null, note: '');
  const journal = (mood: 4, note: 'Щоденник');
  const area = AreaEntry(
    scale: AreaScale.hearts,
    rating: 2,
    note: 'День разом',
  );
  const private = TrackDay(
    count: 2,
    flow: 3,
    feeling: 1,
    tired: true,
    pain: true,
  );
  const options = TrackerSettings(
    counter: true,
    cycle: true,
    emoji: '✨',
    cycleLength: 28,
    periodLength: 5,
    reminders: true,
    reminderMinutes: 610,
  );

  JournalStore memory() {
    final store = JournalStore.memory();
    addTearDown(store.close);
    return store;
  }

  Directory existingV2({bool conflict = false}) {
    final dir = Directory.systemTemp.createTempSync('denoti_trackers_');
    addTearDown(() => dir.deleteSync(recursive: true));
    JournalStore.open(dir)
      ..markStarted()
      ..setLanguage('uk')
      ..saveDay(day, journal, {'love': area})
      ..close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    restoreV6Fixture(db);
    db.execute('''
      DROP TABLE plan_days;
      DROP TABLE plan_schedules;
      DROP TABLE plans;
      DELETE FROM areas WHERE id = 'cycle';
      ALTER TABLE areas DROP COLUMN removed;
      DROP TABLE tracker_settings;
      DROP TABLE tracking;
      DROP TABLE periods;
    ''');
    if (conflict) db.execute('CREATE TABLE periods(dummy INTEGER)');
    db.userVersion = 2;
    db.close();
    return dir;
  }

  test('Migration from v2 keeps all journal data and both trackers off', () {
    final dir = existingV2();
    final db = JournalStore.open(dir);
    addTearDown(db.close);
    expect(db.started, isTrue);
    expect(db.language, 'uk');
    expect(db.readBetween(day, day), {day: journal});
    expect(db.readAreasBetween(day, day)[day], {'love': area});
    expect(db.trackerSettings, const TrackerSettings());
    expect(db.readTracking(day, day), isEmpty);
    expect(db.periods(), isEmpty);
  });

  test('Failed v3 migration leaves the original database untouched', () {
    final dir = existingV2(conflict: true);
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    expect(db.userVersion, 2);
    expect(
      db.select(
        "SELECT name FROM sqlite_master WHERE name IN ('tracker_settings','tracking')",
      ),
      isEmpty,
    );
    expect(
      db.select('SELECT note FROM area_entries').single['note'],
      area.note,
    );
  });

  test(
    'Disabling both trackers preserves history and nullable preferences',
    () {
      final dir = existingV2();
      final start = DateTime(2024, 2, 25);
      final period = Period(start: start, end: day);
      JournalStore.open(dir)
        ..setTrackerSettings(options)
        ..putPeriod(period)
        ..saveDay(day, journal, {'love': area}, tracking: private)
        ..close();
      final first = JournalStore.open(dir);
      expect(first.trackerSettings, options);
      final disabled = options.copyWith(
        cycle: false,
        counter: false,
        reminders: false,
        cycleLength: null,
      );
      first
        ..setTrackerSettings(disabled)
        ..saveDay(day, journal, {'love': area})
        ..close();
      final second = JournalStore.open(dir);
      addTearDown(second.close);
      expect(second.trackerSettings, disabled);
      expect(second.trackerSettings.periodLength, 5);
      expect(second.trackerSettings.cycleLength, isNull);
      expect(second.readTracking(day, day)[day], private);
      expect(second.periods(), [period]);
      second.setTrackerSettings(disabled.copyWith(periodLength: null));
      expect(second.trackerSettings.periodLength, isNull);
    },
  );

  test(
    'Only private data never adds entries or areas to the general calendar',
    () {
      final db = memory();
      final second = DateTime(2024, 3);
      const count = TrackDay(count: 3);
      final cycle = private.copyWith(count: 0);
      expect(cycle.hasCycleData, isTrue);
      expect(count.hasCycleData, isFalse);
      db
        ..saveDay(second, empty, {}, tracking: cycle)
        ..saveDay(DateTime(2024, 2, 29, 23), empty, {}, tracking: count)
        ..putPeriod(Period(start: day));
      expect(db.readTracking(day, second).keys, [day, second]);
      expect(db.readTracking(day, day), {day: count});
      expect(db.readTracking(second, day), isEmpty);
      expect(db.readBetween(day, second), isEmpty);
      expect(db.readAreasBetween(day, second), isEmpty);
      db.saveDay(day, empty, {}, tracking: const TrackDay());
      expect(db.readTracking(day, second), {second: cycle});
      expect(db.readBetween(day, second), isEmpty);
    },
  );

  test('Tracker, area and day replacements commit or roll back together', () {
    final db = memory();
    db.saveDay(day, journal, {'love': area}, tracking: private);
    expect(
      () =>
          db.saveDay(day, empty, {'unknown': area}, tracking: const TrackDay()),
      throwsA(isA<SqliteException>()),
    );
    expect(db.readTracking(day, day)[day], private);
    expect(db.readBetween(day, day)[day], journal);
    expect(db.readAreasBetween(day, day)[day], {'love': area});
    db.saveDay(day, empty, {}, tracking: private.copyWith(bloating: true));
    expect(db.readTracking(day, day)[day]!.bloating, isTrue);
    expect(db.readBetween(day, day), isEmpty);
    expect(db.readAreasBetween(day, day), isEmpty);
    db.saveDay(day, journal, {}, tracking: const TrackDay());
    expect(db.readTracking(day, day), isEmpty);
    expect(db.readBetween(day, day)[day], journal);
  });

  test('Bounds are checked before data can replace saved tracker values', () {
    final db = memory();
    db
      ..setTrackerSettings(options)
      ..saveDay(day, journal, {}, tracking: private);
    for (final bad in [
      private.copyWith(count: -1),
      private.copyWith(count: 1000),
      private.copyWith(flow: -1),
      private.copyWith(flow: 4),
      private.copyWith(feeling: -1),
      private.copyWith(feeling: 4),
    ]) {
      expect(() => db.saveDay(day, empty, {}, tracking: bad), throwsRangeError);
    }
    for (final bad in [
      options.copyWith(cycleLength: 0),
      options.copyWith(periodLength: -1),
      options.copyWith(emoji: ' '),
      options.copyWith(reminderMinutes: -1),
      options.copyWith(reminderMinutes: 1440),
    ]) {
      expect(() => db.setTrackerSettings(bad), throwsArgumentError);
    }
    expect(db.trackerSettings, options);
    expect(db.readTracking(day, day)[day], private);
    expect(db.readBetween(day, day)[day], journal);
  });

  test(
    'Period history uses local, inclusive calendar days and editable starts',
    () {
      final db = memory();
      final open = Period(start: day);
      final older = Period(
        start: DateTime(2024, 1, 30),
        end: DateTime(2024, 2, 3),
      );
      db
        ..putPeriod(Period(start: DateTime(2024, 2, 29, 13)))
        ..putPeriod(older);
      expect(db.periods(), [older, open]);
      expect(older.contains(DateTime(2024, 2, 3, 23, 59)), isTrue);
      expect(older.contains(DateTime(2024, 2, 4)), isFalse);
      expect(open.contains(DateTime(2024, 2, 28)), isFalse);
      expect(open.contains(DateTime(2024, 3, 3)), isTrue);
      final edited = Period(
        start: DateTime(2024, 3),
        end: DateTime(2024, 3, 4),
      );
      db.putPeriod(edited, replacing: day);
      expect(db.periods(), [older, edited]);
      db.removePeriod(DateTime(2024, 1, 30, 12));
      expect(db.periods(), [edited]);
    },
  );

  test(
    'Intersecting, future and reversed periods cannot overwrite history',
    () {
      final db = memory();
      final first = Period(start: DateTime(2024, 2, 25), end: day);
      final last = Period(start: DateTime(2024, 3, 21));
      final now = DateTime.now();
      final tomorrow = DateTime(now.year, now.month, now.day + 1);
      db
        ..putPeriod(first)
        ..putPeriod(last);
      for (final bad in [
        first,
        Period(start: day, end: DateTime(2024, 3, 5)),
        Period(start: day, end: first.start),
        Period(start: DateTime(2024, 3)),
        Period(start: DateTime(2024, 3, 30), end: DateTime(2024, 4)),
      ]) {
        expect(() => db.putPeriod(bad), throwsArgumentError);
      }
      expect(
        () => db.putPeriod(first, replacing: last.start),
        throwsArgumentError,
      );
      expect(
        () => db.putPeriod(Period(start: tomorrow), replacing: last.start),
        throwsArgumentError,
      );
      expect(
        () => db.putPeriod(
          Period(start: last.start, end: tomorrow),
          replacing: last.start,
        ),
        throwsArgumentError,
      );
      expect(() => db.putPeriod(last, replacing: day), throwsArgumentError);
      expect(db.periods(), [first, last]);
      final sameDay = Period(start: DateTime(2024, 3), end: DateTime(2024, 3));
      db.putPeriod(sameDay);
      expect(db.periods(), [first, sameDay, last]);
    },
  );

  test('Prediction needs a start and a manual length or three intervals', () {
    const automatic = TrackerSettings(cycle: true);
    final starts = [
      DateTime(2024, 2, 1),
      DateTime(2024, 3, 1),
      DateTime(2024, 3, 31),
      DateTime(2024, 4, 30),
    ].map((d) => Period(start: d)).toList();
    expect(nextPeriod([], options), isNull);
    expect(nextPeriod(starts.take(3).toList(), automatic), isNull);
    expect(nextPeriod([starts.first], options), day);
    expect(
      nextPeriod([Period(start: starts.first.start, end: day)], options),
      isNull,
    );
    expect(nextPeriod(starts, options), DateTime(2024, 5, 30));
    expect(nextPeriod(starts, automatic), DateTime(2024, 5, 30));
    expect(dayDistance(DateTime(2024, 3, 31, 23), DateTime(2024, 4)), 1);
    expect(dayDistance(DateTime(2024, 10, 28), DateTime(2024, 10, 27)), -1);
  });

  test('Prediction averages only the last six intervals without drifting', () {
    final periods = [
      Period(start: DateTime(2022, 1)),
      for (var i = 0; i <= 6; i++) Period(start: DateTime(2024, 1, 1 + 29 * i)),
    ];
    expect(nextPeriod(periods, options), DateTime(2024, 1, 1 + 29 * 7));
  });
}
