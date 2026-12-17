import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  test('v8 journals keep their data and persist opt-in protection after migration', () {
    final dir = Directory.systemTemp.createTempSync('denoti_protection_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final date = DateTime(2026, 12, 16);
    const entry = (mood: 4, note: 'Вечірня прогулянка');
    JournalStore.open(dir)
      ..markStarted()
      ..setLanguage('uk')
      ..saveDay(date, entry, {})
      ..addAlarm(
        AlarmDraft(
          title: 'Прокинутися',
          start: date,
          minutes: 450,
          rule: Recurrence(unit: RepeatUnit.day),
        ),
      )
      ..close();

    final file = '${dir.path}/denoti.sqlite';
    final legacy = sqlite3.open(file);
    restoreV8Fixture(legacy);
    legacy.close();

    void verifyOnOpen({required bool protected, bool? changeTo}) {
      final store = JournalStore.open(dir);
      try {
        expect(store.requiresProtection, protected);
        expect(store.started, isTrue);
        expect(store.language, 'uk');
        expect(store.readBetween(date, date)[date], entry);
        expect(store.alarms().single.draft.title, 'Прокинутися');
        if (changeTo != null) store.setProtectionRequired(changeTo);
      } finally {
        store.close();
      }
    }

    verifyOnOpen(protected: false, changeTo: true);
    verifyOnOpen(protected: true, changeTo: false);
    verifyOnOpen(protected: false);

    final check = sqlite3.open(file, mode: OpenMode.readOnly);
    addTearDown(check.close);
    expect(check.userVersion, 12);
    expect(check.select('PRAGMA quick_check').single.values.single, 'ok');
  });
}
