import 'dart:convert';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  Directory temporaryDirectory() {
    final root = Directory.systemTemp.createTempSync('denoti_store_');
    addTearDown(() => root.deleteSync(recursive: true));
    return root;
  }

  test('Calendar dates are unique, inclusive and ordered across years', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final first = DateTime(2026, 12, 31);
    final last = DateTime(2027);
    const noteOnly = (mood: null, note: "L'année 🌙\nНіч");
    const moodOnly = (mood: 1, note: '');
    store.save(DateTime(2027, 1, 1, 23, 59), noteOnly);
    store.save(DateTime(2026, 12, 30), moodOnly);
    store.save(DateTime(2027, 1, 2), moodOnly);
    store.save(first, (mood: 3, note: 'Old'));
    store.save(DateTime(2026, 12, 31, 17), moodOnly);

    final entries = store.readBetween(DateTime(2026, 12, 31, 23), last);
    expect(entries.keys, [first, last]);
    expect(entries, {first: moodOnly, last: noteOnly});
    expect(store.readBetween(last, first), isEmpty);
  });

  test('Invalid entries cannot replace a previously saved record', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final day = DateTime(2024, 2, 29);
    const entry = (mood: 5, note: ' مرحبًا ');
    store.save(day, entry);
    for (final mood in [0, 6]) {
      expect(() => store.save(day, (mood: mood, note: 'X')), throwsRangeError);
    }
    expect(
      () => store.save(day, (mood: null, note: '  \n')),
      throwsArgumentError,
    );
    expect(store.readBetween(day, day)[day], entry);
  });

  test('The first launch flag and language survive closing the database', () {
    final root = temporaryDirectory();
    final initial = JournalStore.open(root);
    expect(initial.started, isFalse);
    expect(initial.language, isNull);
    expect(initial.skippedImports, 0);
    initial.markStarted();
    initial.setLanguage('uk');
    initial.close();

    final reopened = JournalStore.open(root);
    expect(reopened.started, isTrue);
    expect(reopened.language, 'uk');
    reopened.setLanguage(null);
    reopened.close();
    final automatic = JournalStore.open(root);
    addTearDown(automatic.close);
    expect(automatic.language, isNull);
    expect(automatic.started, isTrue);
    expect(File('${root.path}/started').existsSync(), isFalse);
  });

  test(
    'One-time JSON migration preserves originals and ignores partial writes',
    () {
      final root = temporaryDirectory();
      File('${root.path}/started').createSync();
      final legacy = Directory('${root.path}/entries')..createSync();
      File write(String name, String contents) =>
          File('${legacy.path}/$name')..writeAsStringSync(contents);
      final original = jsonEncode({'mood': 5, 'note': '🌙'});
      final originalFile = write('2024-02-29.json', original);
      write('2024-03-01.json', '{"mood":null,"note":"日本語"}');
      write('2024-03-02.json.tmp', original);
      write('2024-02-30.json', original);
      write('2024-03-03.json', 'not JSON');
      write('2024-03-04.json', '{"mood":6,"note":"invalid"}');
      write('2024-03-05.json', '{"mood":2,"note":42}');
      write('2024-03-06.json', '{"mood":2.5,"note":"invalid"}');
      write('2024-03-07.json', '{"mood":null,"note":""}');
      final first = DateTime(2024, 2, 29);
      final last = DateTime(2024, 3, 31);
      final store = JournalStore.open(root);
      expect(store.started, isTrue);
      expect(store.skippedImports, 6);
      expect(store.readBetween(first, last), {
        first: (mood: 5, note: '🌙'),
        DateTime(2024, 3): (mood: null, note: '日本語'),
      });
      const modified = (mood: 4, note: 'Зміни');
      store.save(first, modified);
      store.close();
      write('2024-03-11.json', original);
      final reopened = JournalStore.open(root);
      addTearDown(reopened.close);
      expect(reopened.skippedImports, 6);
      expect(reopened.readBetween(first, last).length, 2);
      expect(reopened.readBetween(first, last)[first], modified);
      expect(originalFile.readAsStringSync(), original);
    },
  );

  test('A failed schema migration rolls back the entire transaction', () {
    final path = temporaryDirectory();
    final filename = '${path.path}/denoti.sqlite';
    final fixture = sqlite3.open(filename);
    fixture.execute('CREATE TABLE preferences (value TEXT)');
    fixture.close();

    expect(() => JournalStore.open(path), throwsA(isA<SqliteException>()));
    final db = sqlite3.open(filename);
    addTearDown(db.close);
    expect(db.userVersion, 0);
    expect(
      db
          .select("SELECT name FROM sqlite_master WHERE type = 'table'")
          .single['name'],
      'preferences',
    );
  });

  test('A newer database is never downgraded', () {
    final path = temporaryDirectory();
    final filename = '${path.path}/denoti.sqlite';
    final db = sqlite3.open(filename);
    db.userVersion = 999;
    db.close();
    expect(() => JournalStore.open(path), throwsStateError);
    final untouched = sqlite3.open(filename);
    addTearDown(untouched.close);
    expect(untouched.userVersion, 999);
  });
}
