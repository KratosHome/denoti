import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// A fresh A0 profile per test. Never accepts an existing journal path.
final class AuditFixture {
  static final emptyDay = DateTime(2026, 12, 24);
  static final day = DateTime(2026, 12, 25);
  static const areaName = 'Планування та відпочинок';
  static const entry = (mood: 4, note: 'Ранкова прогулянка в парку');
  static const checklist = '- [x] Обрати маршрут\n- [ ] Зібрати рюкзак';

  static Future<void> loadFont() {
    final loader = FontLoader('Manrope');
    loader.addFont(rootBundle.load('assets/Manrope.ttf'));
    return loader.load();
  }

  final _directory = Directory.systemTemp.createTempSync('denoti_audit_');
  late JournalStore store;

  AuditFixture() {
    addTearDown(() => _directory.deleteSync(recursive: true));
    store = JournalStore.open(_directory);
    addTearDown(() => store.close());

    store
      ..markStarted()
      ..setLanguage('uk')
      ..setThemeKey(AppTheme.orbit.name)
      ..putArea(const Area(id: 'work', name: areaName, scale: AreaScale.points))
      ..saveDay(day, entry, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 4),
      })
      ..addPlan(
        PlanDraft(
          title: 'Прогулянка',
          start: day,
          minutes: 600,
          areaId: 'work',
          rule: Recurrence(unit: RepeatUnit.day, count: 3),
        ),
      );
    final note = store.saveNote(
      title: 'Підготовка до прогулянки',
      body: checklist,
      links: NoteLinks(days: [day]),
    );
    _execute('UPDATE notes SET updated_at = ? WHERE id = ?', [
      DateTime(2026, 12, 25, 12).microsecondsSinceEpoch,
      note.id,
    ]);
  }

  void reopen() {
    store.close();
    store = JournalStore.open(_directory);
  }

  void _execute(String sql, [List<Object?> values = const []]) {
    final db = sqlite3.open('${_directory.path}/denoti.sqlite');
    try {
      db.execute(sql, values);
    } finally {
      db.close();
    }
  }

  void failEntryWrites() => _execute('''
    CREATE TRIGGER fail_audit_write BEFORE INSERT ON entries
    BEGIN SELECT RAISE(ABORT, 'A0'); END
  ''');

  void allowEntryWrites() => _execute('DROP TRIGGER fail_audit_write');
}
