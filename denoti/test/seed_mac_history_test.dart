import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../tool/seed_mac_history.dart';

void main() {
  late Directory dir;
  final first = DateTime(2026);
  final before = DateTime(2026, 12, 16);
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti-fill-');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  test(
    'Persist missing dates only, keep the backup and do not refill twice',
    () {
      const own = (mood: 4, note: 'Мій запис');
      const areas = {'sport': AreaEntry(scale: AreaScale.faces, rating: 5)};
      final trackerDay = DateTime(2026, 1, 2);
      JournalStore.open(dir)
        ..saveDay(first, own, areas)
        ..saveDay(
          trackerDay,
          (mood: null, note: ''),
          {},
          tracking: const TrackDay(count: 1),
        )
        ..removeArea('love')
        ..close();
      expect(fillMissingDays(dir, before), 347);
      expect(fillMissingDays(dir, before), 0);
      final store = JournalStore.open(dir);
      addTearDown(store.close);
      final entries = store.readBetween(first, DateTime(2026, 12, 31));
      final byDay = store.readAreasBetween(first, before);
      expect(entries, hasLength(348));
      expect(entries[first], own);
      expect(byDay[first], areas);
      expect(entries.containsKey(before), isFalse);
      expect(entries.containsKey(trackerDay), isFalse);
      expect(store.readTracking(first, before)[trackerDay]?.count, 1);
      expect(byDay.values.expand((items) => items.keys).toSet(), {
        'work',
        'sport',
      });
      final backup = sqlite3.open(
        '${dir.path}/before-history-2026-12-16.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(backup.close);
      expect(
        backup.select('SELECT note FROM entries').single['note'],
        own.note,
      );
    },
  );
  test('A write failure rolls the entire import back', () {
    JournalStore.open(dir).close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    db.execute("""
    CREATE TRIGGER stop_history BEFORE INSERT ON entries
    WHEN new.day='2026-01-05' BEGIN SELECT RAISE(ABORT, 'test'); END
    """);
    expect(() => fillMissingDays(dir, before), throwsA(isA<SqliteException>()));
    expect(db.select('SELECT * FROM entries'), isEmpty);
    expect(db.select('SELECT * FROM area_entries'), isEmpty);
  });
}
