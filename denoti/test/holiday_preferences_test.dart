import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

Directory _directory() {
  final dir = Directory.systemTemp.createTempSync('denoti-holidays-');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

void main() {
  test('A birthday stays on this device across restarts and theme changes', () {
    final dir = _directory();
    final store = JournalStore.open(dir);
    const leapDay = (month: 2, day: 29);
    expect(store.holidayBirthday, isNull);
    store.setHolidayBirthday(null);
    expect(store.preferencesRevision.value, 0);
    store
      ..setHolidayBirthday(leapDay)
      ..setHolidayBirthday(leapDay);
    expect(store.preferencesRevision.value, 1);
    store.setLocalThemeEnabled(true);
    expect(store.holidayBirthday, leapDay);
    store.close();

    final other = _directory();
    File('${dir.path}/denoti.sqlite').copySync('${other.path}/denoti.sqlite');
    final copy = JournalStore.open(other);
    addTearDown(copy.close);
    expect(copy.holidayBirthday, isNull);

    final reopened = JournalStore.open(dir);
    expect(reopened.holidayBirthday, leapDay);
    reopened
      ..setHolidayBirthday((month: 12, day: 31))
      ..setLocalThemeEnabled(false);
    expect(reopened.holidayBirthday, (month: 12, day: 31));
    final revision = reopened.preferencesRevision.value;
    reopened
      ..setHolidayBirthday(null)
      ..setHolidayBirthday(null);
    expect(reopened.holidayBirthday, isNull);
    expect(reopened.preferencesRevision.value, revision + 1);
    reopened.close();
    final cleared = JournalStore.open(dir);
    addTearDown(cleared.close);
    expect(cleared.holidayBirthday, isNull);
  });

  test('Invalid birthdays never replace the stored month and day', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    const current = (month: 1, day: 1);
    store.setHolidayBirthday(current);
    for (final invalid in const [
      (month: 0, day: 1),
      (month: 13, day: 1),
      (month: 1, day: 0),
      (month: 1, day: 32),
      (month: 2, day: 30),
      (month: 4, day: 31),
    ]) {
      expect(() => store.setHolidayBirthday(invalid), throwsArgumentError);
    }
    expect(store.holidayBirthday, current);
    expect(store.preferencesRevision.value, 1);
  });

  test('A failed birthday write preserves the previous date and revision', () {
    final dir = _directory();
    const current = (month: 3, day: 18);
    final store = JournalStore.open(dir)..setHolidayBirthday(current);
    Directory('${dir.path}/holiday-birthday-v1.pending').createSync();
    expect(
      () => store.setHolidayBirthday((month: 5, day: 4)),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.holidayBirthday, current);
    expect(store.preferencesRevision.value, 1);
    store.close();
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    expect(reopened.holidayBirthday, current);
  });

  test('A birthday never seeds or queues shared holiday settings', () async {
    final phone = JournalTestClient(SyncChange.uuid(), SyncChange.uuid())
      ..preferences = true
      ..holidayPreferences = true;
    phone.store.setHolidayBirthday((month: 2, day: 29));
    await phone.sync.enable();
    expect(phone.records, isEmpty);
    phone.store.setHolidayBirthday((month: 7, day: 12));
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.store.setHolidayBirthday(null);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  test('Reading the picker leaves existing v16 choices and schema intact', () {
    final dir = _directory();
    JournalStore.open(dir)
      ..setThemeKey('coast')
      ..setLocalThemeEnabled(true)
      ..setThemeKey('matcha')
      ..close();
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    expect(store.holidayThemesEnabled, isNull);
    expect(store.holidayCalendarRegion, isNull);
    expect(store.hasHolidayCalendarRegion, isFalse);
    expect(store.preferencesRevision.value, 0);
    final db = sqlite3.open(
      '${dir.path}/denoti.sqlite',
      mode: OpenMode.readOnly,
    );
    addTearDown(db.close);
    expect(db.userVersion, 16);
    expect(
      db.select("SELECT 1 FROM sqlite_schema WHERE name='holiday_appearance'"),
      isEmpty,
    );
    store.setHolidayCalendarRegion('PL');
    expect(store.themeKey, 'matcha');
    expect(store.holidayThemesEnabled, isNull);
    store.setLocalThemeEnabled(false);
    expect(store.themeKey, 'coast');
    expect(store.hasHolidayCalendarRegion, isFalse);
  });

  test(
    'Automatic and disabled are explicit independent choices after restart',
    () {
      final dir = _directory();
      final store = JournalStore.open(dir)..setHolidayThemesEnabled(true);
      expect(store.hasHolidayCalendarRegion, isFalse);
      store
        ..setHolidayCalendarRegion('ca_qc')
        ..setHolidayThemesEnabled(false);
      expect(store.holidayCalendarRegion, 'CA-QC');
      store
        ..setHolidayCalendarRegion(null)
        ..setHolidayCalendarRegion(null)
        ..setHolidayThemesEnabled(false);
      expect(store.preferencesRevision.value, 4);
      store.close();

      final reopened = JournalStore.open(dir);
      addTearDown(reopened.close);
      expect(reopened.holidayPreferences, (
        enabled: false,
        region: null,
        hasRegion: true,
      ));
      expect(reopened.themeKey, isNull);
      expect(reopened.localThemeEnabled, isFalse);
    },
  );

  test('Local mode copies all settings and reveals shared values on exit', () {
    final dir = _directory();
    final store = JournalStore.open(dir)
      ..setThemeKey('orbit')
      ..setHolidayThemesEnabled(true)
      ..setHolidayCalendarRegion('UA')
      ..setLocalThemeEnabled(true);
    expect(store.holidayThemesEnabled, isTrue);
    expect(store.holidayCalendarRegion, 'UA');
    store
      ..setHolidayThemesEnabled(false)
      ..setHolidayCalendarRegion('GB-WLS')
      ..setThemeKey('matcha')
      ..close();
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    expect(reopened.localThemeEnabled, isTrue);
    expect(reopened.themeKey, 'matcha');
    expect(reopened.holidayThemesEnabled, isFalse);
    expect(reopened.holidayCalendarRegion, 'GB-WLS');
    reopened.setLocalThemeEnabled(false);
    expect(reopened.themeKey, 'orbit');
    expect(reopened.holidayThemesEnabled, isTrue);
    expect(reopened.holidayCalendarRegion, 'UA');
    reopened.setLocalThemeEnabled(true);
    expect(reopened.holidayCalendarRegion, 'UA');
  });

  test('A failed local copy rolls back the base theme and the revision', () {
    final dir = _directory();
    final store = JournalStore.open(dir)
      ..setThemeKey('afterglow')
      ..setHolidayCalendarRegion('PL');
    addTearDown(store.close);
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    db.execute('''
      CREATE TRIGGER reject_copy BEFORE INSERT ON holiday_appearance
      WHEN NEW.local=1 BEGIN SELECT RAISE(ABORT,'copy failed'); END;
    ''');
    final revision = store.preferencesRevision.value;
    expect(
      () => store.setLocalThemeEnabled(true),
      throwsA(isA<SqliteException>()),
    );
    expect(store.preferencesRevision.value, revision);
    expect(store.localThemeEnabled, isFalse);
    expect(store.themeKey, 'afterglow');
    expect(store.holidayCalendarRegion, 'PL');
  });

  test('Holiday settings never seed or enqueue v1 preferences', () async {
    final phone = JournalTestClient(SyncChange.uuid(), SyncChange.uuid())
      ..preferences = true;
    phone.store
      ..setHolidayCalendarRegion('UA')
      ..setHolidayThemesEnabled(true);
    await phone.sync.enable();
    expect(phone.records, isEmpty);
    phone.store
      ..setHolidayCalendarRegion('PL')
      ..setLocalThemeEnabled(true)
      ..setHolidayThemesEnabled(false)
      ..setHolidayCalendarRegion(null);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.store.setLocalThemeEnabled(false);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    expect(phone.store.themeKey, isNull);
    expect(phone.store.holidayCalendarRegion, 'PL');
  });
}
