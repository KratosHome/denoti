import 'dart:io';

import 'package:denoti/data/holiday_calendar.dart';
import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/preference_values.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';
import 'support/holiday_examples.dart';

void main() {
  late JournalTestClient mac, phone;
  JournalTestClient open(String id, String peer, [Directory? dir]) =>
      JournalTestClient(id, peer, directory: dir)..preferences = true;
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = open(a, b);
    phone = open(b, a);
  });

  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  test(
    'The preference allowlists match all supported languages and themes',
    () {
      expect(
        languageNames.keys,
        unorderedEquals(Strings.supportedLocales.map((l) => l.languageCode)),
      );
      expect(
        sharedThemeKeys,
        unorderedEquals(AppTheme.values.map((t) => t.name)),
      );
    },
  );

  for (final fromMac in [true, false]) {
    test(
      '${fromMac ? "Mac to phone" : "Phone to Mac"} shares choices and resolves every holiday locally',
      () async {
        final (sender, receiver) = fromMac ? (mac, phone) : (phone, mac);
        mac.holidayPreferences = phone.holidayPreferences = true;
        await enable();
        final installed = holidayPalettes.keys.toSet();
        final themes = AppTheme.values;
        for (final (i, entry) in holidayExamples.entries.indexed) {
          final (:date, :region) = entry.value;
          final base = themes[i % themes.length].name;
          sender.store
            ..setThemeKey(base)
            ..setHolidayCalendarRegion(region)
            ..setHolidayThemesEnabled(true);
          await sender.sync.prepare();
          expect(
            sender.records.map((r) => r.values()),
            unorderedEquals([
              {'key': 'theme', 'value': base},
              {'key': 'holidayRegion', 'value': region},
              {'key': 'holidayEnabled', 'value': '1'},
            ]),
            reason: entry.key.name,
          );
          await sender.send(receiver);
          if (entry.key == Holiday.birthday) {
            // Each device must opt into the personal date independently.
            expect(receiver.store.holidayBirthday, isNull);
            receiver.store.setHolidayBirthday((
              month: date.month,
              day: date.day,
            ));
          }
          final calendar = HolidayCalendar(
            available: installed,
            region: receiver.store.holidayCalendarRegion,
            birthday: receiver.store.holidayBirthday,
          );
          expect(receiver.store.holidayThemesEnabled, isTrue);
          expect(calendar.resolve(date).active, entry.key);
          expect(receiver.store.themeKey, base);
          receiver.store
            ..setHolidayCalendarRegion(null)
            ..setHolidayThemesEnabled(false);
          await receiver.send(sender);
          expect(sender.store.holidayBirthday, isNull);
          expect(sender.store.holidayPreferences, (
            enabled: false,
            region: null,
            hasRegion: true,
          ));
          expect(sender.store.themeKey, base);
        }
        for (final client in [mac, phone]) {
          expect(client.sync.conflicts, isEmpty);
          await client.sync.prepare();
          expect(client.records, isEmpty);
        }
      },
    );
  }

  test(
    'A clean journal receives the theme and language without sending defaults',
    () async {
      mac.store
        ..setThemeKey('coast')
        ..setLanguage('uk')
        ..markStarted()
        ..setProtectionRequired(true);
      await enable();
      expect(phone.records, isEmpty);
      expect(mac.records.map((r) => r.kind), ['preference', 'preference']);
      expect(
        mac.records.map((r) => r.values()),
        unorderedEquals([
          {'key': 'language', 'value': 'uk'},
          {'key': 'theme', 'value': 'porcelain'},
        ]),
      );
      await mac.send(phone);
      expect(phone.store.themeKey, 'porcelain');
      expect(phone.store.language, 'uk');
      expect(phone.store.started, isFalse);
      expect(phone.store.requiresProtection, isFalse);
      expect(phone.store.localThemeEnabled, isFalse);
      phone.store.markStarted();
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      expect(phone.sync.conflicts, isEmpty);
      phone.store.setLanguage(null);
      await phone.send(mac);
      expect(mac.store.language, isNull);
      expect(mac.store.requiresProtection, isTrue);
      expect(mac.store.themeKey, 'coast');
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
    },
  );

  test(
    'The device override survives restart and reveals the latest shared choice',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-prefs-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone.close();
      phone = open(phone.id, mac.id, dir);
      mac.store.setThemeKey('porcelain');
      await enable();
      await mac.send(phone);
      phone.store.setLocalThemeEnabled(true);
      expect(phone.store.themeKey, 'porcelain');
      phone.store.setThemeKey('matcha');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      phone.close();
      phone = open(phone.id, mac.id, dir);
      expect(phone.store.localThemeEnabled, isTrue);
      expect(phone.store.themeKey, 'matcha');
      mac.store
        ..setThemeKey('shchedryk')
        ..setLanguage('de');
      await mac.send(phone);
      expect(phone.store.language, 'de');
      expect(phone.store.themeKey, 'matcha');
      phone.store.setLanguage('pl');
      await phone.sync.prepare();
      expect(phone.records.single.values(), {'key': 'language', 'value': 'pl'});
      await phone.send(mac);
      expect(mac.store.themeKey, 'shchedryk');
      expect(mac.store.language, 'pl');
      phone.close();
      phone = open(phone.id, mac.id, dir);
      phone.store.setLocalThemeEnabled(false);
      expect(phone.store.themeKey, 'shchedryk');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      phone.store.setThemeKey('afterglow');
      await phone.send(mac);
      expect(mac.store.themeKey, 'afterglow');
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'A local-only theme never enters seeding, logout or re-enable packets',
    () async {
      phone.store
        ..setLocalThemeEnabled(true)
        ..setThemeKey('afterglow');
      await enable();
      expect(phone.records, isEmpty);
      await phone.sync.disable();
      await phone.sync.enable();
      expect(phone.records, isEmpty);
      expect(phone.store.localThemeEnabled, isTrue);
      phone.store.setLocalThemeEnabled(false);
      expect(phone.store.themeKey, isNull);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
    },
  );

  test(
    'Old clients get daily text only, upgrading seeds the latest preferences',
    () async {
      mac.preferences = false;
      final day = DateTime(2026, 12, 27);
      mac.store
        ..setLanguage('ja')
        ..setThemeKey('orbit')
        ..save(day, (mood: null, note: 'Test'));
      await enable();
      expect(mac.records.single.kind, 'day');
      await mac.send(phone);
      expect(phone.store.themeKey, isNull);
      expect(phone.store.language, isNull);
      expect(phone.store.readBetween(day, day)[day]?.note, 'Test');
      mac.preferences = true;
      await mac.send(phone);
      expect(phone.store.language, 'ja');
      expect(phone.store.themeKey, 'orbit');
      mac.preferences = false;
      mac.store.setThemeKey('matcha');
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
      mac.preferences = true;
      await mac.send(phone);
      expect(phone.store.themeKey, 'matcha');
    },
  );

  test('Different fields merge offline. Same-field conflicts are resolved independently', () async {
    await enable();
    mac.store.setThemeKey('orbit');
    phone.store.setLanguage('en');
    await mac.send(phone);
    await phone.send(mac);
    expect(phone.store.themeKey, 'orbit');
    expect(mac.store.language, 'en');
    expect(phone.sync.conflicts, isEmpty);
    mac.store
      ..setThemeKey('matcha')
      ..setLanguage('it');
    phone.store
      ..setThemeKey('shchedryk')
      ..setLanguage(null);
    await phone.sync.prepare();
    await mac.send(phone);
    await phone.send(mac);
    expect(
      mac.sync.conflicts.map((c) => c.title),
      unorderedEquals(['theme', 'language']),
    );
    expect(phone.store.themeKey, 'shchedryk');
    expect(mac.store.themeKey, 'matcha');
    for (final c in mac.sync.conflicts.toList()) {
      final value = c.title == 'theme' ? 'matcha' : null;
      await mac.sync.resolve(
        c,
        c.variants.singleWhere((v) => v.value == value).operationId,
      );
    }
    await mac.send(phone);
    for (final device in [phone, mac]) {
      expect(device.sync.conflicts, isEmpty);
      expect(device.store.themeKey, 'matcha');
      expect(device.store.language, isNull);
    }
  });

  test('Unknown choices and protection never become new wire fields', () async {
    mac.store
      ..setThemeKey('future-theme')
      ..setLanguage('xx')
      ..setProtectionRequired(true);
    await enable();
    expect(mac.records, isEmpty);
    mac.store
      ..setProtectionRequired(false)
      ..markStarted();
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
  });

  test(
    'Restart preserves the last shared preferences for unknown local choices',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-prefs-');
      addTearDown(() => dir.deleteSync(recursive: true));
      phone.close();
      phone = open(phone.id, mac.id, dir);
      phone.store
        ..setThemeKey('matcha')
        ..setLanguage('uk');
      await enable();
      await phone.send(mac);
      expect(mac.store.themeKey, 'matcha');
      expect(mac.store.language, 'uk');

      phone.store
        ..setThemeKey('future-theme')
        ..setLanguage('xx');
      phone.close();
      phone = open(phone.id, mac.id, dir);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      expect(phone.store.themeKey, 'future-theme');
      expect(phone.store.language, 'xx');

      phone.store
        ..setThemeKey('porcelain')
        ..setLanguage('de');
      await phone.send(mac);
      expect(mac.store.themeKey, 'porcelain');
      expect(mac.store.language, 'de');
      expect(mac.sync.conflicts, isEmpty);
    },
  );

  test('Foreign keys, deletions, mismatched IDs and invalid choices cannot change settings', () async {
    await enable();
    phone.store.setProtectionRequired(true);
    mac.store.setLanguage('uk');
    await mac.sync.prepare();
    final (op, good) = mac.packets.single;
    for (final bad in [
      good.edit(mac.id, {'key': 'protection_required', 'value': '0'}),
      good.edit(mac.id, {'key': 'theme', 'value': 'matcha'}),
      good.edit(mac.id, {'value': 'unsupported'}),
      good.edit(mac.id, {}, deleted: true),
      JournalRecord(SyncChange.uuid(), good.kind, good.heads),
    ]) {
      expect(await phone.sync.receive(mac.id, op, bad.bytes()), isFalse);
      expect(phone.store.language, isNull);
      expect(phone.store.themeKey, isNull);
      expect(phone.store.requiresProtection, isTrue);
    }
    await mac.send(phone);
    expect(phone.store.language, 'uk');
    mac.store.setThemeKey('orbit');
    await mac.sync.prepare();
    final (id, theme) = mac.packets.single;
    for (final key in ['missing', 'newYear', null]) {
      expect(
        await phone.sync.receive(
          mac.id,
          id,
          theme.edit(mac.id, {'value': key}).bytes(),
        ),
        isFalse,
      );
    }
    await mac.send(phone);
    expect(phone.store.themeKey, 'orbit');
  });

  test(
    'Late peer discovery seeds only the shared versions, never the override',
    () async {
      phone.preferences = false;
      mac.store
        ..setThemeKey('porcelain')
        ..setLanguage('uk');
      await enable();
      final incoming = mac.records.map((r) => r.encode()).toList();
      await mac.send(phone);
      phone.store
        ..setLocalThemeEnabled(true)
        ..setThemeKey('matcha');
      phone.preferences = true;
      await phone.sync.prepare();
      expect(phone.records.map((r) => r.encode()), unorderedEquals(incoming));
      await phone.send(mac);
      expect(mac.store.themeKey, 'porcelain');
      expect(phone.store.themeKey, 'matcha');
      expect(mac.sync.conflicts, isEmpty);
      await mac.sync.prepare();
      expect(mac.records, isEmpty);
    },
  );

  testWidgets(
    'Day and Settings use the same live override on a narrow screen',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      phone.store.markStarted();
      await enable();
      mac.store
        ..setThemeKey('orbit')
        ..setLanguage('uk');
      await mac.send(phone);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      Finder key(String name) => find.byKey(ValueKey(name));
      Future<void> tap(String name) async {
        final finder = key(name);
        await Scrollable.ensureVisible(t.element(finder), alignment: .5);
        await t.pumpAndSettle();
        await t.tap(finder);
        await t.pumpAndSettle();
      }

      await tap('day-theme');
      await tap('theme-local-only');
      expect(phone.store.localThemeEnabled, isTrue);
      await tap('theme-matcha');
      expect(phone.store.themeKey, 'matcha');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await tap('tab-4');
      await tap('settings-theme');
      mac.store.setThemeKey('shchedryk');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(t.element(key('theme-picker')).palette, AppTheme.matcha);
      await tap('theme-local-only');
      expect(phone.store.themeKey, 'shchedryk');
      expect(t.element(key('theme-picker')).palette, AppTheme.orbit);
      await tap('theme-matcha');
      await phone.send(mac);
      expect(mac.store.themeKey, 'matcha');
      await tap('settings-language');
      expect(key('language-sync-hint'), findsOneWidget);
      await tap('language-');
      await phone.send(mac);
      expect(mac.store.language, isNull);

      phone.store
        ..setLocalThemeEnabled(true)
        ..setThemeKey('porcelain');
      phone.sync.setCategories(
        Set.of(phone.sync.categories)..remove(SyncCategory.preferences),
      );
      await t.pumpAndSettle();
      await tap('settings-language');
      expect(key('language-sync-hint'), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap('settings-theme');
      expect(t.element(key('theme-picker')).palette, AppTheme.porcelain);
      await tap('theme-local-only');
      expect(t.element(key('theme-picker')).palette, AppTheme.matcha);
      expect(key('theme-local-only'), findsNothing);
      await tap('theme-close');
      phone.sync.setCategories(SyncCategory.values.toSet());
      await t.pumpAndSettle();
      await tap('settings-language');
      expect(key('language-sync-hint'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Received preferences update a live journal without losing the draft',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      phone.store.markStarted();
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      BuildContext page() => t.element(find.byType(DayPage));
      expect(ThemeScope.of(page()).onLocalThemeChanged, isNull);
      await enable();
      await t.pumpAndSettle();
      expect(ThemeScope.of(page()).onLocalThemeChanged, isNotNull);
      await t.enterText(find.byKey(const ValueKey('day-note')), 'Unsaved text');
      mac.store
        ..setLanguage('ar')
        ..setThemeKey('porcelain');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(page().palette, AppTheme.porcelain);
      expect(Directionality.of(page()), TextDirection.rtl);
      expect(find.text('Unsaved text'), findsOneWidget);
      phone.store
        ..setLocalThemeEnabled(true)
        ..setThemeKey('matcha');
      mac.store
        ..setLanguage('uk')
        ..setThemeKey('afterglow');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(page().palette, AppTheme.matcha);
      expect(Localizations.localeOf(page()).languageCode, 'uk');
      expect(find.text('Unsaved text'), findsOneWidget);
      phone.store.setLocalThemeEnabled(false);
      await t.pumpAndSettle();
      expect(page().palette, AppTheme.afterglow);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
