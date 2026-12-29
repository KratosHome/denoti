import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  late JournalTestClient mac, phone;
  JournalTestClient open(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)
        ..preferences = true
        ..holidayPreferences = true;

  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = open(a, b);
    phone = open(b, a);
  });

  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  test('Only explicit settings travel, including Off and Automatic', () async {
    mac.store
      ..setThemeKey('matcha')
      ..setLanguage('uk')
      ..setHolidayCalendarRegion(null)
      ..setHolidayThemesEnabled(false);
    await enable();
    expect(phone.records, isEmpty);
    expect(
      mac.records.map((r) => (r.kind, r.values()['key'], r.values()['value'])),
      unorderedEquals([
        ('preference', 'theme', 'matcha'),
        ('preference', 'language', 'uk'),
        ('holidayPreference', 'holidayRegion', null),
        ('holidayPreference', 'holidayEnabled', '0'),
      ]),
    );
    final before = phone.store.preferencesRevision.value;
    await mac.send(phone);
    expect(phone.store.preferencesRevision.value, before + 4);
    expect(phone.store.holidayPreferences, (
      enabled: false,
      region: null,
      hasRegion: true,
    ));
    phone.store
      ..setHolidayCalendarRegion(null)
      ..setHolidayThemesEnabled(false);
    await phone.sync.prepare();
    expect(phone.sync.pendingCount, 0);
    expect(phone.records, isEmpty);
    expect(phone.sync.conflicts, isEmpty);
  });

  test(
    'Local edits and restarts preserve all three shared choices underneath',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-holiday-');
      addTearDown(() => dir.deleteSync(recursive: true));
      void reopen() {
        phone.close();
        phone = open(phone.id, mac.id, dir);
      }

      reopen();
      mac.store
        ..setThemeKey('orbit')
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      await enable();
      await mac.send(phone);
      phone.store.setLocalThemeEnabled(true);
      expect(phone.store.holidayPreferences, mac.store.holidayPreferences);
      phone.store
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('PL')
        ..setHolidayThemesEnabled(false);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      reopen();
      mac.store
        ..setThemeKey('afterglow')
        ..setHolidayCalendarRegion('ca_qc')
        ..setHolidayThemesEnabled(false);
      await mac.send(phone);
      mac.store.setHolidayThemesEnabled(true);
      await mac.send(phone);
      reopen();
      expect(phone.store.themeKey, 'matcha');
      expect(phone.store.holidayPreferences, (
        enabled: false,
        region: 'PL',
        hasRegion: true,
      ));
      phone.store.setLocalThemeEnabled(false);
      expect(phone.store.themeKey, 'afterglow');
      expect(phone.store.holidayPreferences, (
        enabled: true,
        region: 'CA-QC',
        hasRegion: true,
      ));
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('Local-only choices cannot seed or leak on re-enabling sync', () async {
    mac.store
      ..setLocalThemeEnabled(true)
      ..setHolidayThemesEnabled(true)
      ..setHolidayCalendarRegion('UA');
    await enable();
    await mac.sync.disable();
    await mac.sync.enable();
    expect(mac.records, isEmpty);
    mac.store.setLocalThemeEnabled(false);
    expect(mac.store.holidayPreferences, (
      enabled: null,
      region: null,
      hasRegion: false,
    ));
    await mac.sync.prepare();
    expect(mac.sync.pendingCount, 0);
  });

  test(
    'Upgrades seed only current holiday choices and downgrades withdraw them',
    () async {
      mac.holidayPreferences = false;
      mac.store
        ..setThemeKey('shchedryk')
        ..setLanguage('en')
        ..setHolidayThemesEnabled(true)
        ..setHolidayCalendarRegion('UA');
      await enable();
      expect(mac.records.map((r) => r.kind), ['preference', 'preference']);
      await mac.send(phone);
      expect(phone.store.holidayThemesEnabled, isNull);
      expect(phone.store.hasHolidayCalendarRegion, isFalse);
      mac.store.setHolidayCalendarRegion('PL');
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.holidayPreferences = true;
      await mac.sync.prepare();
      expect(
        mac.records.map((r) => r.values()),
        unorderedEquals([
          {'key': 'holidayRegion', 'value': 'PL'},
          {'key': 'holidayEnabled', 'value': '1'},
        ]),
      );
      expect(mac.sync.pendingCount, 4);
      await mac.send(phone);
      mac.holidayPreferences = false;
      mac.store.setHolidayCalendarRegion(null);
      await mac.sync.prepare();
      expect(mac.sync.pendingCount, 2);
      expect(mac.records, isEmpty);
      mac.holidayPreferences = true;
      await mac.send(phone);
      expect(phone.store.holidayPreferences, (
        enabled: true,
        region: null,
        hasRegion: true,
      ));
      expect(phone.store.themeKey, 'shchedryk');
      expect(phone.store.language, 'en');
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('A notes-capable peer gains holidays without replaying folders or sort settings', () async {
    for (final client in [mac, phone]) {
      client
        ..noteFolders = true
        ..noteSort = true
        ..noteFolderColors = true;
    }
    mac.holidayPreferences = false;
    mac.store.createNoteFolder('Work', color: 2);
    mac.store
      ..setNoteSort('all', NoteSort.oldest)
      ..setThemeKey('matcha')
      ..setHolidayThemesEnabled(true)
      ..setHolidayCalendarRegion('GB-WLS');
    await enable();
    expect(
      mac.records.map((r) => r.kind),
      unorderedEquals([
        'preference',
        'noteFolder',
        'noteSort',
        'noteFolderColor',
      ]),
    );
    await mac.send(phone);
    expect(phone.store.themeKey, 'matcha');
    expect(phone.store.holidayThemesEnabled, isNull);
    expect(phone.store.hasHolidayCalendarRegion, isFalse);
    expect(phone.store.noteFolders().single.color, 2);
    expect(phone.store.noteSortPreferences()['all']?.sort, NoteSort.oldest);

    mac.store.setHolidayCalendarRegion('GB-ENG');
    mac.holidayPreferences = true;
    await mac.sync.prepare();
    expect(mac.records.map((r) => r.kind), [
      'holidayPreference',
      'holidayPreference',
    ]);
    await mac.send(phone);
    expect(phone.store.holidayPreferences, (
      enabled: true,
      region: 'GB-ENG',
      hasRegion: true,
    ));
    phone.store
      ..setHolidayThemesEnabled(false)
      ..setNoteSort('all', NoteSort.name);
    await phone.sync.prepare();
    expect(
      phone.records.map((r) => r.kind),
      unorderedEquals(['holidayPreference', 'noteSort']),
    );
    await phone.send(mac);
    expect(mac.store.holidayThemesEnabled, isFalse);
    expect(mac.store.noteSortPreferences()['all']?.sort, NoteSort.name);
    expect(mac.sync.conflicts, isEmpty);
  });

  test(
    'Both capabilities are required and skipped records remain retryable',
    () async {
      mac.preferences = false;
      mac.store.setHolidayThemesEnabled(true);
      await enable();
      expect(mac.records, isEmpty);
      mac.preferences = true;
      await mac.sync.prepare();
      final (op, record) = mac.packets.single;
      phone.holidayPreferences = false;
      expect(await phone.sync.receive(mac.id, op, record.bytes()), isFalse);
      expect(phone.store.holidayThemesEnabled, isNull);
      phone.holidayPreferences = true;
      await mac.send(phone);
      expect(phone.store.holidayThemesEnabled, isTrue);
    },
  );

  test(
    'Different fields merge offline, concurrent choices resolve separately',
    () async {
      await enable();
      mac.store.setHolidayThemesEnabled(true);
      phone.store.setHolidayCalendarRegion('GB-WLS');
      await mac.send(phone);
      await phone.send(mac);
      for (final device in [phone, mac]) {
        expect(device.store.holidayPreferences, (
          enabled: true,
          region: 'GB-WLS',
          hasRegion: true,
        ));
        expect(device.sync.conflicts, isEmpty);
      }
      mac.store.setHolidayCalendarRegion(null);
      phone.store.setHolidayCalendarRegion('PL');
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      final conflict = mac.sync.conflicts.single;
      expect(conflict.title, 'holidayRegion');
      expect(mac.store.holidayCalendarRegion, isNull);
      expect(phone.store.holidayCalendarRegion, 'PL');
      await mac.sync.resolve(
        conflict,
        conflict.variants.singleWhere((v) => v.value == null).operationId,
      );
      await mac.send(phone);
      for (final device in [phone, mac]) {
        expect(device.sync.conflicts, isEmpty);
        expect(device.store.holidayPreferences, (
          enabled: true,
          region: null,
          hasRegion: true,
        ));
      }
    },
  );

  test(
    'Offline edits survive two restarts and resolve under the phone override',
    () async {
      final root = Directory.systemTemp.createTempSync('denoti-reconnect-');
      addTearDown(() => root.deleteSync(recursive: true));
      void restart() {
        mac.close();
        phone.close();
        mac = open(
          mac.id,
          phone.id,
          Directory('${root.path}/mac')..createSync(),
        );
        phone = open(
          phone.id,
          mac.id,
          Directory('${root.path}/phone')..createSync(),
        );
      }

      restart();
      mac.store
        ..setThemeKey('orbit')
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      await enable();
      await mac.send(phone);
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('GB-WLS');
      phone.store
        ..setHolidayCalendarRegion('GB-ENG')
        ..setHolidayThemesEnabled(false)
        ..setLocalThemeEnabled(true)
        ..setThemeKey('porcelain')
        ..setHolidayCalendarRegion('PL')
        ..setHolidayThemesEnabled(true);
      restart();
      await phone.sync.prepare();
      expect(
        phone.records.map((r) => r.values()),
        unorderedEquals([
          {'key': 'holidayRegion', 'value': 'GB-ENG'},
          {'key': 'holidayEnabled', 'value': '0'},
        ]),
      );
      await mac.send(phone);
      await phone.send(mac);
      final conflict = phone.sync.conflicts.single;
      expect(conflict.title, 'holidayRegion');
      await phone.sync.resolve(
        conflict,
        conflict.variants.singleWhere((v) => v.value == 'GB-ENG').operationId,
      );
      await phone.send(mac);
      restart();
      expect(phone.store.themeKey, 'porcelain');
      expect(phone.store.holidayPreferences, (
        enabled: true,
        region: 'PL',
        hasRegion: true,
      ));
      phone.store.setLocalThemeEnabled(false);
      for (final device in [mac, phone]) {
        expect(device.sync.conflicts, isEmpty);
        expect(device.store.themeKey, 'matcha');
        expect(device.store.holidayPreferences, (
          enabled: false,
          region: 'GB-ENG',
          hasRegion: true,
        ));
        await device.sync.prepare();
        expect(device.records, isEmpty);
      }
    },
  );

  test(
    'Concurrent switch choices use the same conflict flow as the base theme',
    () async {
      await enable();
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayThemesEnabled(true);
      phone.store
        ..setThemeKey('orbit')
        ..setHolidayThemesEnabled(false);
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      expect(
        mac.sync.conflicts.map((c) => c.title),
        unorderedEquals(['theme', 'holidayEnabled']),
      );
      for (final conflict in mac.sync.conflicts.toList()) {
        final value = conflict.title == 'theme' ? 'matcha' : '0';
        await mac.sync.resolve(
          conflict,
          conflict.variants.singleWhere((v) => v.value == value).operationId,
        );
      }
      await mac.send(phone);
      for (final device in [phone, mac]) {
        expect(device.sync.conflicts, isEmpty);
        expect(device.store.themeKey, 'matcha');
        expect(device.store.holidayThemesEnabled, isFalse);
      }
    },
  );

  test(
    'Invalid IDs, fields, values and deletions leave no receipt or changes',
    () async {
      await enable();
      expect(
        () => mac.store.setHolidayCalendarRegion('RU'),
        throwsArgumentError,
      );
      mac.store
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      await mac.sync.prepare();
      final before = phone.store.preferencesRevision.value;
      for (final (op, good) in mac.packets) {
        final key = good.values()['key']!;
        final invalid = key == 'holidayRegion'
            ? ['RU', 'ua', '', 'CA_QC', 'UTC', '0']
            : ['true', '2', '', null];
        for (final bad in [
          for (final value in invalid) good.edit(mac.id, {'value': value}),
          good.edit(mac.id, {'key': 'theme', 'value': 'orbit'}),
          good.edit(mac.id, {}, deleted: true),
          JournalRecord(SyncChange.uuid(), good.kind, good.heads),
          JournalRecord(
            journalId(JournalTestClient.profile, 'preference', key),
            'preference',
            good.heads,
          ),
        ]) {
          expect(await phone.sync.receive(mac.id, op, bad.bytes()), isFalse);
        }
      }
      expect(phone.store.preferencesRevision.value, before);
      expect(phone.store.hasHolidayCalendarRegion, isFalse);
      expect(phone.store.holidayThemesEnabled, isNull);
      await mac.send(phone);
      expect(phone.store.holidayPreferences, mac.store.holidayPreferences);
    },
  );
}
