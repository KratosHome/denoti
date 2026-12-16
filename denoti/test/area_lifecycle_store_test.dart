import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final day = DateTime(2024, 2, 29);
  final period = Period(start: day, end: day);
  const noEntry = (mood: null, note: '');
  const tracking = TrackDay(count: 2, flow: 2, pain: true);
  const enabled = TrackerSettings(
    cycle: true,
    counter: true,
    reminders: true,
    emoji: '🍒',
    cycleLength: 28,
    periodLength: 5,
  );
  const custom = Area(
    id: 'custom',
    name: 'Читання',
    scale: AreaScale.points,
    field: 'Сторінки',
    unit: 'стор.',
  );
  const record = AreaEntry(
    scale: AreaScale.points,
    rating: 4,
    note: 'Важлива нотатка',
    metric: 20,
    field: 'Сторінки',
    unit: 'стор.',
  );

  Directory directory() {
    final dir = Directory.systemTemp.createTempSync('denoti_area_lifecycle_');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  JournalStore open([Directory? dir]) {
    final store = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  List<String> ids(JournalStore store) =>
      store.listAreas().map((a) => a.id).toList();

  for (final cycle in [false, true]) {
    test(
      'v3 migration keeps cycle enabled = $cycle, positions and history',
      () {
        final dir = directory();
        final settings = enabled.copyWith(cycle: cycle, reminders: cycle);
        JournalStore.open(dir)
          ..setTrackerSettings(settings)
          ..putArea(custom)
          ..moveArea(custom.id, 0)
          ..putPeriod(period)
          ..saveDay(day, noEntry, {'custom': record}, tracking: tracking)
          ..close();
        final db = sqlite3.open('${dir.path}/denoti.sqlite');
        restoreV6Fixture(db);
        db.execute('''
        DROP TABLE plan_days;
        DROP TABLE plan_schedules;
        DROP TABLE plans;
        DELETE FROM areas WHERE id = 'cycle';
        ALTER TABLE areas DROP COLUMN removed;
      ''');
        db.userVersion = 3;
        db.close();
        final store = open(dir);
        expect(ids(store), [
          'custom',
          'work',
          'sport',
          'love',
          'sleep',
          if (cycle) 'cycle',
        ]);
        final all = store.listAreas(includeRemoved: true);
        expect(all.last, const Area(id: 'cycle', scale: AreaScale.faces));
        expect(all.first, custom);
        expect(store.trackerSettings, settings);
        expect(store.readAreasBetween(day, day)[day], {'custom': record});
        expect(store.readTracking(day, day)[day], tracking);
        expect(store.periods(), [period]);
      },
    );
  }

  test('Removal retains snapshots across partial edits, private updates and restart', () {
    final dir = directory();
    final store = JournalStore.open(dir);
    store
      ..putArea(custom)
      ..saveDay(day, noEntry, {'custom': record})
      ..removeArea(custom.id);
    expect(ids(store), isNot(contains(custom.id)));
    expect(store.listAreas(includeRemoved: true), contains(custom));
    expect(
      () => store.putArea(custom.copyWith(name: 'Зміна')),
      throwsStateError,
    );
    store
      ..saveDay(
        day,
        (mood: 4, note: 'Зміни'),
        {'custom': record.copyWith(note: 'Чернетка')},
      )
      ..saveDay(day, noEntry, {}, tracking: tracking)
      ..close();
    final reopened = open(dir);
    expect(ids(reopened), isNot(contains(custom.id)));
    expect(reopened.readAreasBetween(day, day)[day], {'custom': record});
    expect(reopened.readTracking(day, day)[day], tracking);
    reopened.restoreArea(custom.id);
    expect(reopened.listAreas().singleWhere((a) => a.id == custom.id), custom);
    reopened.restoreArea('sleep');
    expect(
      reopened.listAreas().singleWhere((a) => a.id == 'sleep').visible,
      isTrue,
    );
  });

  test('Moves skip removed rows, including cycle, in both directions', () {
    final dir = directory();
    final store = JournalStore.open(dir);
    store
      ..putArea(custom)
      ..removeArea('sport')
      ..moveArea('custom', 0);
    expect(ids(store), ['custom', 'work', 'love', 'sleep']);
    store
      ..restoreArea('cycle')
      ..moveArea('cycle', 1);
    expect(ids(store), ['custom', 'cycle', 'work', 'love', 'sleep']);
    store.moveArea('custom', 4);
    expect(ids(store), ['cycle', 'work', 'love', 'sleep', 'custom']);
    expect(() => store.moveArea('sport', 1), throwsArgumentError);
    expect(() => store.moveArea('work', 5), throwsRangeError);
    expect(() => store.restoreArea('unknown'), throwsArgumentError);
    expect(() => store.removeArea('unknown'), throwsArgumentError);
    store.close();
    final reopened = open(dir);
    expect(ids(reopened), ['cycle', 'work', 'love', 'sleep', 'custom']);
    reopened.restoreArea('sport');
    expect(ids(reopened).toSet(), hasLength(6));
    expect(ids(reopened).where((id) => id != 'sport'), [
      'cycle',
      'work',
      'love',
      'sleep',
      'custom',
    ]);
  });

  test('Removing private cards disables tracking, restoring keeps reminders and counter off', () {
    final store = open();
    store
      ..setTrackerSettings(enabled)
      ..putPeriod(period)
      ..saveDay(day, noEntry, {}, tracking: tracking)
      ..removeArea('cycle')
      ..removeArea('love');
    expect(
      store.trackerSettings,
      enabled.copyWith(cycle: false, reminders: false, counter: false),
    );
    expect(ids(store), ['work', 'sport', 'sleep']);
    store
      ..restoreArea('cycle')
      ..restoreArea('love');
    expect(
      store.trackerSettings,
      enabled.copyWith(reminders: false, counter: false),
    );
    expect(ids(store), ['work', 'sport', 'love', 'sleep', 'cycle']);
    expect(store.periods(), [period]);
    expect(store.readBetween(day, day), isEmpty);
    expect(store.readTracking(day, day)[day], tracking);
  });

  test(
    'Tracker settings restore removed and hidden cards only when activated',
    () {
      final store = open();
      store
        ..removeArea('love')
        ..setTrackerSettings(enabled);
      expect(ids(store), containsAll(['love', 'cycle']));
      final relationship = store.listAreas().singleWhere((a) => a.id == 'love');
      store
        ..putArea(relationship.copyWith(visible: false))
        ..setTrackerSettings(enabled.copyWith(cycle: false));
      expect(ids(store), isNot(contains('cycle')));
      expect(store.trackerSettings.reminders, isFalse);
      expect(
        store.listAreas(),
        contains(relationship.copyWith(visible: false)),
      );
      store
        ..setTrackerSettings(const TrackerSettings())
        ..setTrackerSettings(enabled);
      expect(store.listAreas(), contains(relationship));
      expect(ids(store).where((id) => id == 'cycle'), hasLength(1));
    },
  );

  test('Cycle cannot become an ordinary area or public entry', () {
    final store = open();
    store
      ..restoreArea('cycle')
      ..saveDay(day, noEntry, {}, tracking: tracking);
    expect(
      () => store.putArea(
        const Area(id: 'cycle', name: 'Day', scale: AreaScale.hearts),
      ),
      throwsArgumentError,
    );
    expect(
      () => store.saveDay(day, noEntry, {
        'cycle': record,
      }, tracking: const TrackDay()),
      throwsArgumentError,
    );
    expect(store.readBetween(day, day), isEmpty);
    expect(store.readAreasBetween(day, day), isEmpty);
    expect(store.readTracking(day, day)[day], tracking);
  });

  test(
    'Failed tracker settings sync rolls back both settings and area changes',
    () {
      final dir = directory();
      final store = open(dir);
      store.removeArea('love');
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      db.execute('''
      CREATE TRIGGER reject_love BEFORE UPDATE ON areas WHEN OLD.id = 'love'
      BEGIN SELECT RAISE(ABORT, 'error'); END;
    ''');
      db.close();
      expect(
        () => store.setTrackerSettings(enabled),
        throwsA(isA<SqliteException>()),
      );
      expect(store.trackerSettings, const TrackerSettings());
      expect(ids(store), ['work', 'sport', 'sleep']);
    },
  );
}
