import 'dart:io';

import 'package:denoti/main.dart' as app;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import 'history_samples.dart';

// Explicit development target. Normal app builds never import this file.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const cutoff = String.fromEnvironment('DENOTI_HISTORY_BEFORE');
  if (kDebugMode && Platform.isMacOS && cutoff.isNotEmpty) {
    final before = DateTime.parse(cutoff);
    final now = DateTime.now();
    if (before.isAfter(DateTime(now.year, now.month, now.day))) {
      throw ArgumentError('The cutoff must exclude today and future dates');
    }
    fillMissingDays(await getApplicationSupportDirectory(), before);
  }
  await app.main();
}

int fillMissingDays(Directory directory, DateTime before) {
  final path = '${directory.path}/denoti.sqlite';
  final stamp = before.toIso8601String().split('T').first;
  final backup = '${directory.path}/before-history-$stamp.sqlite';
  if (File(backup).existsSync()) return 0;
  final days = historySamples(
    DateTime(before.year),
    DateTime(before.year, before.month, before.day - 1),
  );
  final db = sqlite3.open(path, mode: OpenMode.readWrite);
  try {
    if (db.userVersion < 5 || db.userVersion > 15) {
      throw StateError('Expected a journal with schema v5 through v15');
    }
    db.execute('PRAGMA foreign_keys = ON');
    db.execute('VACUUM INTO ?', [backup]);
    db.execute('BEGIN IMMEDIATE');
    final areas = {
      for (final row in db.select(
        'SELECT id, scale FROM areas WHERE visible = 1 AND removed = 0',
      ))
        row['id']: row['scale'],
    };
    final drafts = db.userVersion >= 10
        ? db
              .select('SELECT day FROM day_drafts')
              .map((row) => row['day'])
              .toSet()
        : const <String>{};
    var added = 0;
    for (final entry in days.entries.entries) {
      final day = entry.key.toIso8601String().split('T').first;
      if (drafts.contains(day)) continue;
      db.execute(
        '''INSERT INTO entries(day, mood, note)
           SELECT ?, ?, ? WHERE NOT EXISTS (SELECT 1 FROM tracking WHERE day = ?)
           ON CONFLICT(day) DO NOTHING''',
        [day, entry.value.mood, entry.value.note, day],
      );
      if (db.updatedRows == 0) continue;
      added++;
      final items = days.byDay[entry.key];
      if (items == null) continue;
      for (final item in items.entries) {
        final value = item.value;
        if (areas[item.key] != value.scale.name) continue;
        db.execute(
          '''INSERT INTO area_entries(day, area_id, scale, rating, note, duration,
             walk, field, unit) VALUES (?, ?, ?, ?, ?, ?, ?, '', '')''',
          [
            day,
            item.key,
            value.scale.name,
            value.rating,
            value.note,
            value.duration,
            value.walk ? 1 : 0,
          ],
        );
      }
    }
    if (db.select('PRAGMA foreign_key_check').isNotEmpty ||
        db.select('PRAGMA quick_check').single.values.single != 'ok') {
      throw StateError('Invalid journal');
    }
    db.execute('COMMIT');
    return added;
  } finally {
    if (!db.autocommit) db.execute('ROLLBACK');
    db.close();
  }
}
