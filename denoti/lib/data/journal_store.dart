import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

typedef Entry = ({int? mood, String note});

class JournalStore {
  JournalStore._(this._db);

  static const _schemaVersion = 1;
  final Database _db;

  static JournalStore open(Directory directory) {
    directory.createSync(recursive: true);
    return _initialize(
      sqlite3.open('${directory.path}/denoti.sqlite'),
      directory,
    );
  }

  static JournalStore memory() => _initialize(sqlite3.openInMemory(), null);

  static JournalStore _initialize(Database db, Directory? directory) {
    final store = JournalStore._(db);
    try {
      db.execute('PRAGMA busy_timeout = 1500');
      db.execute('PRAGMA foreign_keys = ON');
      if (db.userVersion != _schemaVersion) {
        db.execute('BEGIN IMMEDIATE');
        final version = db.userVersion;
        if (version > _schemaVersion) {
          throw StateError('Unsupported journal database version $version');
        }
        if (version < 1) {
          db.execute('''
            CREATE TABLE entries (
              day TEXT NOT NULL PRIMARY KEY,
              mood INTEGER CHECK (mood BETWEEN 1 AND 5),
              note TEXT NOT NULL
            );
            CREATE TABLE preferences (
              id INTEGER PRIMARY KEY CHECK (id = 1),
              started INTEGER NOT NULL DEFAULT 0 CHECK (started IN (0, 1)),
              language TEXT,
              skipped_imports INTEGER NOT NULL DEFAULT 0
            );
            INSERT INTO preferences(id) VALUES (1);
          ''');
          if (directory != null) store._importLegacy(directory);
          db.userVersion = 1;
        }
        db.execute('COMMIT');
      }
      return store;
    } catch (_) {
      if (!db.autocommit) db.execute('ROLLBACK');
      db.close();
      rethrow;
    }
  }

  void close() => _db.close();

  bool get started =>
      _db.select('SELECT started FROM preferences').single['started'] == 1;
  void markStarted() => _db.execute('UPDATE preferences SET started = 1');

  String? get language =>
      _db.select('SELECT language FROM preferences').single['language']
          as String?;
  void setLanguage(String? code) =>
      _db.execute('UPDATE preferences SET language = ?', [code]);

  int get skippedImports =>
      _db
              .select('SELECT skipped_imports FROM preferences')
              .single['skipped_imports']
          as int;

  // A journal day is a calendar date, independent of UTC offsets and DST.
  static String _key(DateTime day) => day.toIso8601String().split('T').first;

  Map<DateTime, Entry> readBetween(DateTime first, DateTime last) {
    final rows = _db.select(
      'SELECT day, mood, note FROM entries WHERE day BETWEEN ? AND ? ORDER BY day',
      [_key(first), _key(last)],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): (
          mood: row['mood'] as int?,
          note: row['note'] as String,
        ),
    };
  }

  void save(DateTime day, Entry entry) {
    if (entry.mood case final int mood) {
      RangeError.checkValueInInterval(mood, 1, 5, 'mood');
    } else if (entry.note.trim().isEmpty) {
      throw ArgumentError('An entry needs a mood or a note');
    }
    _db.execute(
      '''
      INSERT INTO entries(day, mood, note) VALUES (?, ?, ?)
      ON CONFLICT(day) DO UPDATE SET mood = excluded.mood, note = excluded.note
    ''',
      [_key(day), entry.mood, entry.note],
    );
  }

  // Version 1 and the import commit together. The JSON files remain untouched.
  void _importLegacy(Directory directory) {
    if (File('${directory.path}/started').existsSync()) markStarted();
    final entries = Directory('${directory.path}/entries');
    if (!entries.existsSync()) return;

    final pattern = RegExp(r'^(\d{4}-\d{2}-\d{2})\.json$');
    var skipped = 0;
    for (final file in entries.listSync(followLinks: false).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (!name.endsWith('.json')) continue;
      final key = pattern.firstMatch(name)?.group(1);
      final day = key == null ? null : DateTime.tryParse(key);
      if (day == null || _key(day) != key) {
        skipped++;
        continue;
      }
      try {
        final data = jsonDecode(utf8.decode(file.readAsBytesSync()));
        if (data case {'mood': int? mood, 'note': String note}
            when mood == null
                ? note.trim().isNotEmpty
                : mood >= 1 && mood <= 5) {
          _db.execute(
            'INSERT INTO entries(day, mood, note) VALUES (?, ?, ?) ON CONFLICT(day) DO NOTHING',
            [key, mood, note],
          );
        } else {
          skipped++;
        }
      } on FormatException {
        skipped++;
      }
    }
    _db.execute('UPDATE preferences SET skipped_imports = ?', [skipped]);
  }
}
