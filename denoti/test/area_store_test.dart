import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final day = DateTime(2026, 12, 16);
  const empty = (mood: null, note: '');
  const work = AreaEntry(scale: AreaScale.points, rating: 4, note: 'Готово');
  const sport = AreaEntry(scale: AreaScale.faces, duration: 45, walk: true);
  const love = AreaEntry(scale: AreaScale.hearts, rating: 2);
  const sleep = AreaEntry(scale: AreaScale.faces, duration: 8);

  Directory directory() {
    final dir = Directory.systemTemp.createTempSync('denoti_areas_');
    addTearDown(() => dir.deleteSync(recursive: true));
    return dir;
  }

  JournalStore memory() {
    final db = JournalStore.memory();
    addTearDown(db.close);
    return db;
  }

  void createV1(Directory dir, {bool conflict = false}) {
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    db.execute('''
      CREATE TABLE entries(day TEXT PRIMARY KEY, mood INTEGER, note TEXT NOT NULL);
      INSERT INTO entries VALUES ('2026-12-16', 5, 'Старий запис');
      CREATE TABLE preferences(
        id INTEGER PRIMARY KEY, started INTEGER, language TEXT, skipped_imports INTEGER
      );
      INSERT INTO preferences VALUES (1, 1, 'uk', 3);
    ''');
    if (conflict) db.execute('CREATE TABLE area_entries(dummy INTEGER)');
    db.userVersion = 1;
    db.close();
  }

  test('Upgrading v1 retains preferences and skips reimporting JSON', () {
    final dir = directory();
    createV1(dir);
    final legacy = File('${dir.path}/entries/2026-12-15.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{"mood":3,"note":"legacy"}');
    final db = JournalStore.open(dir);
    expect(db.started, isTrue);
    expect(db.language, 'uk');
    expect(db.skippedImports, 3);
    expect(db.readBetween(DateTime(2026), day), {
      day: (mood: 5, note: 'Старий запис'),
    });
    expect(db.readAreasBetween(day, day), isEmpty);
    expect(db.listAreas(), const [
      Area(id: 'work', scale: AreaScale.points),
      Area(id: 'sport', scale: AreaScale.faces),
      Area(id: 'love', scale: AreaScale.hearts),
      Area(id: 'sleep', scale: AreaScale.faces, visible: false),
    ]);
    db.close();
    expect(legacy.existsSync(), isTrue);
    final check = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(check.close);
    expect(check.userVersion, 16);
  });

  test('A failed v2 migration leaves all v1 data and schema intact', () {
    final dir = directory();
    createV1(dir, conflict: true);
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    expect(db.userVersion, 1);
    expect(
      db.select("SELECT name FROM sqlite_master WHERE name='areas'"),
      isEmpty,
    );
    expect(
      db.select('SELECT note FROM entries').single['note'],
      'Старий запис',
    );
    expect(
      db.select('SELECT language FROM preferences').single['language'],
      'uk',
    );
  });

  test(
    'Reordering accounts for hidden areas and survives edits and restart',
    () {
      final dir = directory();
      final db = JournalStore.open(dir);
      const reading = Area(
        id: 'book',
        name: 'Читання',
        scale: AreaScale.points,
      );
      final updated = reading.copyWith(name: 'Книги', visible: false);
      db
        ..putArea(reading)
        ..moveArea('book', 1)
        ..moveArea('work', 3)
        ..putArea(updated)
        ..moveArea('sleep', 4);
      expect(() => db.moveArea('book', -1), throwsRangeError);
      expect(() => db.moveArea('book', 5), throwsRangeError);
      expect(() => db.moveArea('missing', 1), throwsArgumentError);
      expect(
        () => db.putArea(reading.copyWith(name: ' ')),
        throwsArgumentError,
      );
      db.close();
      final reopened = JournalStore.open(dir);
      addTearDown(reopened.close);
      final areas = reopened.listAreas();
      expect(areas.first, updated);
      expect(areas.map((a) => a.id), [
        'book',
        'sport',
        'love',
        'work',
        'sleep',
      ]);
    },
  );

  test('Area-only days, metric labels and rating snapshots survive edits', () {
    final dir = directory();
    final db = JournalStore.open(dir);
    const reading = Area(
      id: 'book',
      name: 'Книги',
      scale: AreaScale.points,
      field: 'Сторінки',
      unit: 'стор.',
    );
    const record = AreaEntry(
      scale: AreaScale.points,
      rating: 5,
      note: "L'été 🌙\n日本語",
      metric: 0,
      field: 'Сторінки',
      unit: 'стор.',
    );
    final tomorrow = DateTime(2026, 12, 17);
    const records = {
      'sport': sport,
      'sleep': sleep,
      'love': love,
      'book': record,
    };
    db
      ..putArea(reading)
      ..saveDay(day, empty, records)
      ..putArea(
        reading.copyWith(
          scale: AreaScale.hearts,
          visible: false,
          field: 'Час',
          unit: 'хв',
        ),
      )
      ..saveDay(tomorrow, empty, {'work': work});
    db.close();
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    expect(reopened.readBetween(day, day), {day: empty});
    expect(reopened.readAreasBetween(day, tomorrow), {
      day: records,
      tomorrow: {'work': work},
    });
    expect(
      reopened.readAreasBetween(DateTime(2026, 12, 16, 23), day)[day],
      records,
    );
    expect(reopened.readAreasBetween(day, day)[day]!.keys, [
      'sport',
      'love',
      'sleep',
      'book',
    ]);
    expect(reopened.readAreasBetween(tomorrow, day), isEmpty);
  });

  test('Only an explicit full-day replacement can clear area values', () {
    final db = memory();
    final noteOnly = work.copyWith(rating: null);
    const plain = (mood: 2, note: 'Похмуро');
    db
      ..saveDay(day, empty, {'work': work, 'sport': sport})
      ..save(day, plain);
    expect(db.readAreasBetween(day, day)[day], {'work': work, 'sport': sport});
    db.saveDay(day, empty, {
      'work': noteOnly,
      'sport': sport.copyWith(duration: null, walk: false, note: '  \n'),
    });
    expect(db.readAreasBetween(day, day)[day], {'work': noteOnly});
    expect(noteOnly.rating, isNull);
    expect(noteOnly.note, 'Готово');
    expect(
      () => db.saveDay(day, empty, {'work': noteOnly.copyWith(note: ' ')}),
      throwsArgumentError,
    );
    expect(db.readAreasBetween(day, day)[day], {'work': noteOnly});
    db.saveDay(day, plain, {});
    expect(db.readAreasBetween(day, day), isEmpty);
  });

  test('An unknown area rolls back the entire replacement', () {
    final db = memory();
    const original = (mood: 4, note: 'До змін');
    db.saveDay(day, original, {'work': work});
    expect(
      () => db.saveDay(day, empty, {'sport': sport, 'missing': work}),
      throwsA(isA<SqliteException>()),
    );
    expect(db.readBetween(day, day)[day], original);
    expect(db.readAreasBetween(day, day)[day], {'work': work});
    db.saveDay(day, empty, {'sport': sport});
    expect(db.readAreasBetween(day, day)[day], {'sport': sport});
  });

  test('Scale, walk, duration and metric bounds are enforced together', () {
    final db = memory();
    final valid = {
      'work': work.copyWith(metric: 999999, field: 'Вартість', unit: '₴'),
      'sleep': sleep.copyWith(duration: 24),
      'sport': sport.copyWith(duration: 1440),
    };
    db.saveDay(day, empty, valid);
    for (final (id, entry) in [
      ('love', love.copyWith(rating: 3)),
      ('sport', sport.copyWith(rating: 6)),
      ('work', work.copyWith(rating: 0)),
      ('sport', sport.copyWith(duration: 1441)),
      ('sport', sport.copyWith(duration: -1)),
      ('sleep', sleep.copyWith(duration: 25)),
      ('sleep', sleep.copyWith(walk: true)),
      ('work', work.copyWith(duration: 30)),
      ('work', work.copyWith(metric: -1)),
      ('work', work.copyWith(metric: 1000000)),
    ]) {
      expect(() => db.saveDay(day, empty, {id: entry}), throwsArgumentError);
    }
    expect(db.readAreasBetween(day, day)[day], valid);
    expect(sport.copyWith(duration: 0, walk: false).isEmpty, isFalse);
    expect(sport.copyWith(duration: null).isEmpty, isFalse);
    expect(work.copyWith().hashCode, work.hashCode);
  });
}
