import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/holiday_themes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';
import 'support/holiday_examples.dart';

// Stand-ins are confined to tests. Runtime registers only finished artwork.
const _palettes = {
  Holiday.christmas: AppTheme.shchedryk,
  Holiday.ukraineIndependence: AppTheme.matcha,
  Holiday.labourDay: AppTheme.afterglow,
  Holiday.polandConstitution: AppTheme.porcelain,
};

ThemeScope _scope(WidgetTester t) =>
    t.widget<ThemeScope>(find.byType(ThemeScope));

Future<(JournalTestClient, JournalTestClient)> _syncedJournals() async {
  final a = SyncChange.uuid(), b = SyncChange.uuid();
  final phone = JournalTestClient(a, b)
    ..preferences = true
    ..holidayPreferences = true;
  final mac = JournalTestClient(b, a)
    ..preferences = true
    ..holidayPreferences = true;
  await phone.sync.enable();
  await mac.sync.enable();
  return (phone, mac);
}

Future<void> _changeClock(WidgetTester t, DateTime now) async {
  JournalClock.debugNow = now;
  await t.binding.defaultBinaryMessenger.handlePlatformMessage(
    'app.denoti.journal/calendar',
    const StandardMethodCodec().encodeMethodCall(const MethodCall('changed')),
    null,
  );
  await t.pumpAndSettle();
}

void main() {
  tearDown(() => JournalClock.debugNow = null);

  testWidgets(
    'Welcome responds to the system region, explicit selection, preview and disabling',
    (t) async {
      final store = JournalStore.memory()..setLanguage('uk');
      addTearDown(store.close);
      JournalClock.debugNow = DateTime(2026, 8, 24);
      t.platformDispatcher.localeTestValue = const Locale('en', 'PL');
      addTearDown(t.platformDispatcher.clearLocaleTestValue);

      Future<void> show({
        bool enabled = true,
        String? region,
        AppPalette? preview,
      }) async {
        await t.pumpWidget(
          Denoti.launch(
            store: store,
            activePalette: preview,
            holidays: HolidayThemes(
              enabled: enabled,
              region: region,
              palettes: _palettes,
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      await show();
      expect(_scope(t).activePalette, AppTheme.orbit);
      t.platformDispatcher.localeTestValue = const Locale('en', 'UA');
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, AppTheme.matcha);
      await show(region: 'PL');
      expect(_scope(t).activePalette, AppTheme.orbit);
      await show(region: 'UA', preview: AppTheme.afterglow);
      expect(_scope(t).activePalette, AppTheme.afterglow);
      await show(region: 'UA');
      expect(_scope(t).holidaySchedule?.active, Holiday.ukraineIndependence);
      await show(enabled: false);
      expect(_scope(t).activePalette, AppTheme.orbit);
      expect(_scope(t).holidaySchedule, isNull);
      expect(store.themeKey, isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Midnight switches directly between holidays and preserves the editor',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk');
      addTearDown(store.close);
      JournalClock.debugNow = DateTime(2026, 5, 1, 23, 59, 50);
      await t.pumpWidget(
        Denoti(
          store: store,
          holidays: const HolidayThemes(
            enabled: true,
            region: 'PL',
            palettes: _palettes,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, AppTheme.afterglow);
      expect(_scope(t).holidaySchedule?.next, Holiday.polandConstitution);
      final page = t.element(find.byType(DayPage));
      await t.tap(find.byKey(const ValueKey('day-1')));
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, AppTheme.afterglow);
      final field = find.byKey(const ValueKey('day-note'));
      await t.enterText(field, 'Текст чернетки');
      await t.pumpAndSettle();
      final editable = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      final editor = t.widget<EditableText>(editable);
      editor.controller.selection = const TextSelection(
        baseOffset: 2,
        extentOffset: 5,
      );
      await t.pumpAndSettle();
      final focus = editor.focusNode;
      final scroll = Scrollable.of(t.element(field)).position;
      scroll.jumpTo(72);
      await t.pumpAndSettle();
      final offset = scroll.pixels;
      expect(offset, greaterThan(0));
      expect(focus.hasFocus, isTrue);
      final work = WorkTarget.area('work', JournalClock.now());
      store.startWorkTimer(work, now: JournalClock.now());
      final revision = store.preferencesRevision.value;

      JournalClock.debugNow = DateTime(2026, 5, 2);
      await t.pump(const Duration(seconds: 10));
      expect(_scope(t).activePalette, AppTheme.porcelain);
      await t.pumpAndSettle();
      expect(t.element(find.byType(DayPage)), same(page));
      expect(page.palette, AppTheme.porcelain);
      expect(t.widget<EditableText>(editable).focusNode, same(focus));
      expect(focus.hasFocus, isTrue);
      expect(editor.controller.text, 'Текст чернетки');
      expect(
        editor.controller.selection,
        const TextSelection(baseOffset: 2, extentOffset: 5),
      );
      expect(
        Scrollable.of(t.element(field)).position.pixels,
        closeTo(offset, 1),
      );
      expect(store.preferencesRevision.value, revision);
      final timer = store.workTimer(work)!;
      expect(timer.runningAt(JournalClock.now()), isTrue);
      expect(timer.elapsed(JournalClock.now()), const Duration(seconds: 10));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('The next local midnight can be less than 24 hours away', (
    t,
  ) async {
    // In America/New_York this day is 23 hours long. The Welsh theme
    // expires at the end of March 8 regardless of the device's timezone.
    final store = JournalStore.memory();
    addTearDown(store.close);
    final start = DateTime(2026, 3, 8);
    final midnight = DateTime(2026, 3, 9);
    JournalClock.debugNow = start;
    await t.pumpWidget(
      Denoti(
        store: store,
        holidays: const HolidayThemes(
          enabled: true,
          region: 'GB-WLS',
          palettes: {Holiday.saintDavid: AppTheme.matcha},
        ),
      ),
    );
    expect(_scope(t).activePalette, AppTheme.matcha);
    const second = Duration(seconds: 1);
    JournalClock.debugNow = midnight.subtract(second);
    await t.pump(midnight.difference(start) - second);
    expect(_scope(t).activePalette, AppTheme.matcha);
    JournalClock.debugNow = midnight;
    await t.pump(second);
    expect(_scope(t).activePalette, AppTheme.orbit);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Open task actions follow a holiday change in both directions', (
    t,
  ) async {
    final day = DateTime(2027, 7, 15);
    JournalClock.debugNow = day;
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk')
      ..setHolidayCalendarRegion('UA');
    addTearDown(store.close);
    final id = store.addPlan(
      PlanDraft(title: 'Прогулянка', start: day, minutes: 540),
    );
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('tab-1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey('plan-open-$id')));
    await t.pumpAndSettle();

    final sheet = t.element(find.byType(BottomSheet));
    for (final enabled in [true, false]) {
      store.setHolidayThemesEnabled(enabled);
      await t.pumpAndSettle();
      final palette = enabled
          ? holidayPalettes[Holiday.ukraineStatehood]!
          : AppTheme.orbit;
      expect(t.element(find.byType(BottomSheet)), same(sheet));
      expect(
        t.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
        palette.surface,
      );
      for (final (action, color) in [
        ('edit', palette.accent),
        ('remove', palette.danger),
      ]) {
        final tile = t.widget<ListTile>(
          find.byKey(ValueKey('plan-action-$action')),
        );
        expect((tile.leading! as Icon).color, color);
        expect((tile.title! as Text).style!.color, color);
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'A skipped midnight and native time changes refresh an open dialog',
    (t) async {
      final store = JournalStore.memory()..setLanguage('uk');
      addTearDown(store.close);
      JournalClock.debugNow = DateTime(2026, 12, 17);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(
        Denoti(
          store: store,
          holidays: const HolidayThemes(
            enabled: true,
            region: 'UA',
            palettes: _palettes,
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('welcome-language')));
      await t.pumpAndSettle();
      final dialog = t.element(find.byType(BottomSheet));
      void expectSheet(AppPalette palette) {
        expect(dialog.palette, palette);
        expect(
          t.widget<BottomSheet>(find.byType(BottomSheet)).backgroundColor,
          palette.surface,
        );
      }

      expectSheet(AppTheme.orbit);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      JournalClock.debugNow = DateTime(2027, 1, 1);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expectSheet(AppTheme.shchedryk);
      await _changeClock(t, DateTime(2027, 1, 2));
      expectSheet(AppTheme.orbit);
      await _changeClock(t, DateTime(2027, 1, 1, 23, 59, 58));
      expectSheet(AppTheme.shchedryk);
      JournalClock.debugNow = DateTime(2027, 1, 2);
      await t.pump(const Duration(seconds: 2));
      expectSheet(AppTheme.orbit);
      expect(t.element(find.byType(BottomSheet)), same(dialog));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'A regional Easter follows calendar changes and resumes without changing the base',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      JournalClock.debugNow = DateTime(2027, 3, 28);
      mac.store
        ..setThemeKey('afterglow')
        ..setHolidayThemesEnabled(true)
        ..setHolidayCalendarRegion('UA');
      await mac.send(phone);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.aprilFools]),
      );
      expect(_scope(t).selected, AppTheme.afterglow);
      mac.store.setHolidayCalendarRegion('PL');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.easter]));
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      JournalClock.debugNow = DateTime(2027, 5, 2);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.polandConstitution]),
      );
      mac.store.setHolidayCalendarRegion('UA');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.easter]));
      expect(phone.store.themeKey, 'afterglow');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final holiday in const [
    Holiday.valentinesDay,
    Holiday.halloween,
    Holiday.vyshyvanka,
    Holiday.ukraineConstitution,
    Holiday.ukraineIndependence,
    Holiday.saintNicholas,
    Holiday.songkran,
    Holiday.eidAlAdha,
    Holiday.thanksgiving,
    Holiday.canadaDay,
    Holiday.usIndependence,
    Holiday.bastilleDay,
    Holiday.belgiumNationalDay,
    Holiday.germanUnity,
    Holiday.italyRepublic,
    Holiday.ferragosto,
    Holiday.spainNationalDay,
    Holiday.portugalDay,
    Holiday.brazilIndependence,
    Holiday.mexicoIndependence,
    Holiday.dragonBoat,
    Holiday.midAutumn,
    Holiday.chuseok,
    Holiday.marineDay,
    Holiday.mountainDay,
    Holiday.hangulDay,
    Holiday.indiaRepublic,
    Holiday.indiaIndependence,
    Holiday.durgaPuja,
    Holiday.bengaliNewYear,
    Holiday.nyepi,
    Holiday.waisak,
    Holiday.indonesiaIndependence,
    Holiday.uaeUnion,
    Holiday.womensDay,
    Holiday.saintPatrick,
    Holiday.aprilFools,
    Holiday.internationalCatDay,
    Holiday.internationalDogDay,
    Holiday.worldTourismDay,
    Holiday.internationalCoffeeDay,
    Holiday.worldSmileDay,
    Holiday.internationalMusicDay,
    Holiday.worldAnimalDay,
    Holiday.worldKindnessDay,
    Holiday.internationalMensDay,
    Holiday.internationalHappinessDay,
    Holiday.worldHealthDay,
    Holiday.earthDay,
    Holiday.worldBookDay,
    Holiday.mothersDay,
    Holiday.internationalFamilyDay,
    Holiday.worldOceansDay,
    Holiday.fathersDay,
    Holiday.internationalYogaDay,
    Holiday.internationalFriendshipDay,
    Holiday.internationalPeaceDay,
    Holiday.worldMentalHealthDay,
    Holiday.worldChildrensDay,
    Holiday.worldMeditationDay,
    Holiday.ukraineUnity,
    Holiday.ukraineTrinity,
    Holiday.ivanKupala,
    Holiday.ukraineStatehood,
    Holiday.ukraineFlag,
    Holiday.ukraineDefenders,
    Holiday.ukraineArmedForces,
  ]) {
    testWidgets(
      '${holiday.name} follows its local window without syncing the palette',
      (t) async {
        final (:date, :region) = holidayExamples[holiday]!;
        final DateTime(:year, :month, :day) = date;
        // The start and end are inclusive day numbers in the example month.
        const cats = Holiday.internationalCatDay;
        const dogs = Holiday.internationalDogDay;
        const patrick = Holiday.saintPatrick;
        const fools = Holiday.aprilFools;
        const happiness = Holiday.internationalHappinessDay;
        const health = Holiday.worldHealthDay;
        const earth = Holiday.earthDay;
        const book = Holiday.worldBookDay;
        const mothers = Holiday.mothersDay;
        const family = Holiday.internationalFamilyDay;
        const oceans = Holiday.worldOceansDay;
        const fathers = Holiday.fathersDay;
        const yoga = Holiday.internationalYogaDay;
        const friendship = Holiday.internationalFriendshipDay;
        const peace = Holiday.internationalPeaceDay;
        const mentalHealth = Holiday.worldMentalHealthDay;
        const tourism = Holiday.worldTourismDay;
        const coffee = Holiday.internationalCoffeeDay;
        const smile = Holiday.worldSmileDay;
        const music = Holiday.internationalMusicDay;
        const animals = Holiday.worldAnimalDay;
        const kindness = Holiday.worldKindnessDay;
        const men = Holiday.internationalMensDay;
        const children = Holiday.worldChildrensDay;
        const meditation = Holiday.worldMeditationDay;
        const trinity = Holiday.ukraineTrinity;
        const kupala = Holiday.ivanKupala;
        const statehood = Holiday.ukraineStatehood;
        const flag = Holiday.ukraineFlag;
        const defenders = Holiday.ukraineDefenders;
        const armedForces = Holiday.ukraineArmedForces;
        final (before, firstDay, lastDay, after) = switch (holiday) {
          Holiday.womensDay || Holiday.nyepi => (null, 1, 12, patrick),
          patrick => (Holiday.womensDay, 13, 18, happiness),
          happiness => (patrick, 19, 25, fools),
          fools => (happiness, day - 6, 3, health),
          health => (fools, 4, 14, earth),
          earth => (health, 15, 22, book),
          book => (earth, 23, 26, Holiday.labourDay),
          mothers => (Holiday.easter, 6, 11, family),
          family => (mothers, 12, 17, Holiday.vyshyvanka),
          Holiday.vyshyvanka || Holiday.waisak => (family, 18, day + 7, null),
          Holiday.eidAlAdha => (family, 21, day + 5, oceans),
          oceans => (null, 1, 13, trinity),
          fathers || trinity => (oceans, 14, 20, yoga),
          yoga => (trinity, 21, 22, kupala),
          kupala => (yoga, 23, 25, Holiday.ukraineConstitution),
          Holiday.ukraineConstitution => (kupala, 26, day + 7, null),
          Holiday.italyRepublic => (null, day - 7, 4, oceans),
          Holiday.portugalDay || Holiday.dragonBoat => (oceans, 9, 14, fathers),
          Holiday.canadaDay => (yoga, day - 5, day + 7, null),
          Holiday.usIndependence => (yoga, day - 6, day + 7, null),
          Holiday.belgiumNationalDay => (null, day - 7, 25, friendship),
          Holiday.marineDay => (null, day - 7, 24, friendship),
          statehood => (null, 8, 22, friendship),
          friendship => (statehood, 23, day + 4, cats),
          cats => (friendship, 4, day + 7, flag),
          Holiday.songkran => (health, 10, 18, earth),
          Holiday.bengaliNewYear => (health, 11, 17, earth),
          Holiday.mountainDay => (cats, 10, 18, dogs),
          Holiday.ferragosto ||
          Holiday.indiaIndependence => (cats, 12, 20, dogs),
          Holiday.indonesiaIndependence => (cats, 13, 21, dogs),
          flag => (cats, 16, 23, Holiday.ukraineIndependence),
          Holiday.ukraineIndependence => (flag, 24, 24, dogs),
          dogs => (Holiday.ukraineIndependence, 25, day + 7, null),
          Holiday.brazilIndependence => (dogs, 1, 13, peace),
          Holiday.midAutumn || Holiday.chuseok => (null, 8, 17, peace),
          Holiday.mexicoIndependence => (null, 9, 18, peace),
          peace => (null, 14, 23, tourism),
          tourism => (peace, 24, 28, defenders),
          defenders => (tourism, day - 2, 2, animals),
          coffee => (tourism, 29, 30, smile),
          smile => (coffee, 1, 1, music),
          music => (smile, 2, 2, animals),
          animals => (defenders, 3, 6, mentalHealth),
          mentalHealth => (animals, 7, 17, null),
          Holiday.germanUnity => (smile, 2, 3, animals),
          Holiday.durgaPuja => (animals, 6, 8, mentalHealth),
          Holiday.hangulDay => (animals, 7, 9, mentalHealth),
          Holiday.spainNationalDay => (mentalHealth, 11, 19, null),
          Holiday.halloween => (null, 24, day + 6, kindness),
          kindness => (Holiday.halloween, 7, 15, men),
          men => (kindness, 16, 19, children),
          children => (men, 20, 27, null),
          Holiday.thanksgiving => (children, 23, day + 7, null),
          Holiday.uaeUnion => (children, day - 6, 9, null),
          Holiday.saintNicholas => (null, day - 6, 5, armedForces),
          armedForces => (Holiday.saintNicholas, 6, 13, meditation),
          meditation => (armedForces, 14, 22, Holiday.christmas),
          _ => (null, day - 7, day + 7, null),
        };
        final (phone, mac) = await _syncedJournals();
        mac.store
          ..setThemeKey('matcha')
          ..setHolidayCalendarRegion(region)
          ..setHolidayThemesEnabled(true);
        await mac.send(phone);
        JournalClock.debugNow = DateTime(year, month, firstDay - 1, 23, 59);
        await t.pumpWidget(Denoti(store: phone.store));
        await t.pumpAndSettle();
        expect(
          _scope(t).activePalette,
          same(holidayPalettes[before] ?? AppTheme.matcha),
        );
        expect(_scope(t).holidaySchedule?.next, holiday);
        for (final moment in [
          DateTime(year, month, firstDay),
          date,
          DateTime(year, month, lastDay, 23, 59),
        ]) {
          await _changeClock(t, moment);
          expect(_scope(t).activePalette, same(holidayPalettes[holiday]));
          expect(_scope(t).holidaySchedule?.active, holiday);
          expect(_scope(t).selected, AppTheme.matcha);
        }
        expect(_scope(t).holidaySchedule?.next, after);
        await _changeClock(t, DateTime(year, month, lastDay + 1));
        expect(
          _scope(t).activePalette,
          same(holidayPalettes[after] ?? AppTheme.matcha),
        );
        expect(phone.store.holidayThemesEnabled, isTrue);
        await phone.sync.prepare();
        expect(phone.records, isEmpty);
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('Birthday uses one local day and never enters sync', (t) async {
    final (phone, mac) = await _syncedJournals();
    mac.store
      ..setThemeKey('matcha')
      ..setHolidayCalendarRegion('UA')
      ..setHolidayThemesEnabled(true);
    await mac.send(phone);
    JournalClock.debugNow = DateTime(2027, 6, 1);
    await t.pumpWidget(Denoti(store: phone.store));
    await t.pumpAndSettle();
    final oceans = holidayPalettes[Holiday.worldOceansDay]!;
    expect(_scope(t).activePalette, same(oceans));

    final birthday = holidayPalettes[Holiday.birthday]!;
    phone.store.setHolidayBirthday((month: 6, day: 1));
    await t.pumpAndSettle();
    expect(_scope(t).activePalette, same(birthday));
    expect(_scope(t).holidaySchedule?.nextChange, DateTime.utc(2027, 6, 2));
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    expect(mac.store.holidayBirthday, isNull);

    await _changeClock(t, DateTime(2027, 5, 31, 23, 59));
    expect(_scope(t).activePalette, AppTheme.matcha);
    expect(_scope(t).holidaySchedule?.next, Holiday.birthday);
    await _changeClock(t, DateTime(2027, 6, 1, 23, 59));
    expect(_scope(t).activePalette, same(birthday));
    await _changeClock(t, DateTime(2027, 6, 2));
    expect(_scope(t).activePalette, same(oceans));

    phone.store.setHolidayBirthday((month: 2, day: 29));
    await t.pumpAndSettle();
    await _changeClock(t, DateTime(2027, 2, 28));
    expect(_scope(t).activePalette, same(birthday));
    await _changeClock(t, DateTime(2028, 2, 28));
    expect(_scope(t).activePalette, AppTheme.matcha);
    await _changeClock(t, DateTime(2028, 2, 29));
    expect(_scope(t).activePalette, same(birthday));
    phone.store.setHolidayBirthday(null);
    await t.pumpAndSettle();
    expect(_scope(t).activePalette, AppTheme.matcha);
    expect(phone.store.themeKey, 'matcha');
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  for (final (region, previous, next, transition, end) in [
    (
      'GB-WLS',
      Holiday.valentinesDay,
      Holiday.saintDavid,
      DateTime(2027, 2, 22),
      DateTime(2027, 5, 23),
    ),
    (
      'GB-WLS',
      Holiday.saintDavid,
      Holiday.womensDay,
      DateTime(2027, 3, 5),
      DateTime(2027, 5, 23),
    ),
    (
      'AE',
      Holiday.womensDay,
      Holiday.saintPatrick,
      DateTime(2026, 3, 13),
      DateTime(2026, 6, 29),
    ),
    (
      'AE',
      Holiday.saintPatrick,
      Holiday.eidAlFitr,
      DateTime(2026, 3, 19),
      DateTime(2026, 6, 29),
    ),
    (
      'GB-ENG',
      Holiday.saintGeorge,
      Holiday.labourDay,
      DateTime(2027, 4, 27),
      DateTime(2027, 5, 23),
    ),
    (
      'TR',
      Holiday.turkeyChildren,
      Holiday.labourDay,
      DateTime(2027, 4, 27),
      DateTime(2027, 5, 27),
    ),
    (
      'PT',
      Holiday.portugalFreedom,
      Holiday.labourDay,
      DateTime(2027, 4, 28),
      DateTime(2027, 5, 23),
    ),
    (
      'NL',
      Holiday.kingsDay,
      Holiday.labourDay,
      DateTime(2027, 4, 29),
      DateTime(2027, 5, 23),
    ),
    (
      'UA',
      Holiday.labourDay,
      Holiday.easter,
      DateTime(2027, 5, 2),
      DateTime(2027, 5, 28),
    ),
    (
      'PL',
      Holiday.labourDay,
      Holiday.polandConstitution,
      DateTime(2027, 5, 2),
      DateTime(2027, 5, 23),
    ),
    (
      'JP',
      Holiday.labourDay,
      Holiday.greeneryDay,
      DateTime(2027, 5, 3),
      DateTime(2027, 5, 23),
    ),
    (
      'CA-QC',
      Holiday.quebecNationalDay,
      Holiday.canadaDay,
      DateTime(2027, 6, 28),
      DateTime(2027, 7, 9),
    ),
    (
      'PL',
      Holiday.halloween,
      Holiday.polandIndependence,
      DateTime(2027, 11, 6),
      DateTime(2027, 11, 28),
    ),
    (
      'UA',
      Holiday.saintNicholas,
      Holiday.ukraineArmedForces,
      DateTime(2026, 12, 6),
      DateTime(2027, 1, 9),
    ),
    (
      'UA',
      Holiday.ukraineArmedForces,
      Holiday.worldMeditationDay,
      DateTime(2026, 12, 14),
      DateTime(2027, 1, 9),
    ),
    (
      'UA',
      Holiday.worldMeditationDay,
      Holiday.christmas,
      DateTime(2026, 12, 23),
      DateTime(2027, 1, 9),
    ),
    (
      'UA',
      Holiday.christmas,
      Holiday.newYear,
      DateTime(2026, 12, 29),
      DateTime(2027, 1, 9),
    ),
    (
      'ES',
      Holiday.newYear,
      Holiday.threeKings,
      DateTime(2027, 1, 4),
      DateTime(2027, 1, 14),
    ),
    (
      'BR',
      Holiday.brazilCarnival,
      Holiday.valentinesDay,
      DateTime(2027, 2, 12),
      DateTime(2027, 2, 22),
    ),
    (
      'MX',
      Holiday.halloween,
      Holiday.dayOfTheDead,
      DateTime(2027, 11, 1),
      DateTime(2027, 11, 28),
    ),
    (
      'CN',
      Holiday.valentinesDay,
      Holiday.lanternFestival,
      DateTime(2027, 2, 17),
      DateTime(2027, 2, 28),
    ),
    (
      'JP',
      Holiday.greeneryDay,
      Holiday.childrensDay,
      DateTime(2027, 5, 5),
      DateTime(2027, 5, 23),
    ),
    (
      'VN',
      Holiday.vietnamIndependence,
      Holiday.tetTrungThu,
      DateTime(2027, 9, 9),
      DateTime(2027, 10, 18),
    ),
    (
      'VN',
      Holiday.tetTrungThu,
      Holiday.internationalPeaceDay,
      DateTime(2027, 9, 18),
      DateTime(2027, 10, 18),
    ),
    (
      'VN',
      Holiday.internationalPeaceDay,
      Holiday.worldTourismDay,
      DateTime(2027, 9, 24),
      DateTime(2027, 10, 18),
    ),
    (
      'UA',
      Holiday.ukraineDefenders,
      Holiday.worldSmileDay,
      DateTime(2026, 10, 2),
      DateTime(2026, 10, 18),
    ),
    (
      'US',
      Holiday.internationalCoffeeDay,
      Holiday.internationalMusicDay,
      DateTime(2026, 10, 1),
      DateTime(2026, 10, 18),
    ),
    (
      'US',
      Holiday.internationalMusicDay,
      Holiday.worldSmileDay,
      DateTime(2026, 10, 2),
      DateTime(2026, 10, 18),
    ),
    (
      'DE',
      Holiday.internationalMusicDay,
      Holiday.germanUnity,
      DateTime(2025, 10, 2),
      DateTime(2025, 10, 18),
    ),
    (
      'TH',
      Holiday.loyKrathong,
      Holiday.internationalMensDay,
      DateTime(2027, 11, 16),
      DateTime(2027, 11, 28),
    ),
    (
      'TH',
      Holiday.halloween,
      Holiday.loyKrathong,
      DateTime(2027, 11, 7),
      DateTime(2027, 11, 28),
    ),
    (
      'ID',
      Holiday.nyepi,
      Holiday.internationalHappinessDay,
      DateTime(2026, 3, 20),
      DateTime(2026, 6, 29),
    ),
    (
      'ID',
      Holiday.internationalHappinessDay,
      Holiday.eidAlFitr,
      DateTime(2026, 3, 21),
      DateTime(2026, 6, 29),
    ),
    (
      'ID',
      Holiday.eidAlFitr,
      Holiday.aprilFools,
      DateTime(2026, 3, 27),
      DateTime(2026, 6, 29),
    ),
    (
      'ID',
      Holiday.aprilFools,
      Holiday.easter,
      DateTime(2026, 4, 3),
      DateTime(2026, 6, 29),
    ),
    (
      'ID',
      Holiday.eidAlAdha,
      Holiday.waisak,
      DateTime(2026, 5, 29),
      DateTime(2026, 6, 29),
    ),
    (
      'BD',
      Holiday.bangladeshIndependence,
      Holiday.easter,
      DateTime(2027, 3, 27),
      DateTime(2027, 5, 23),
    ),
    (
      'EG',
      Holiday.easter,
      Holiday.shamElNessim,
      DateTime(2027, 5, 3),
      DateTime(2027, 5, 23),
    ),
    (
      'TR',
      Holiday.turkeyRepublic,
      Holiday.halloween,
      DateTime(2027, 10, 30),
      DateTime(2027, 11, 28),
    ),
  ]) {
    testWidgets(
      'Synced $region calendar changes from ${previous.name} to ${next.name} without syncing artwork',
      (t) async {
        final (phone, mac) = await _syncedJournals();
        mac.store
          ..setThemeKey('matcha')
          ..setHolidayCalendarRegion(region)
          ..setHolidayThemesEnabled(true);
        await mac.send(phone);
        JournalClock.debugNow = transition.subtract(const Duration(minutes: 1));
        await t.pumpWidget(Denoti(store: phone.store));
        await t.pumpAndSettle();
        expect(_scope(t).activePalette, same(holidayPalettes[previous]));
        await _changeClock(t, transition);
        expect(_scope(t).activePalette, same(holidayPalettes[next]));
        await _changeClock(t, end);
        expect(_scope(t).activePalette, AppTheme.matcha);
        expect(phone.store.holidayCalendarRegion, region);
        expect(phone.store.holidayThemesEnabled, isTrue);
        await phone.sync.prepare();
        expect(phone.records, isEmpty);
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'A synced change to West Bengal moves New Year without changing the base',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('BD')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      JournalClock.debugNow = DateTime(2027, 4, 17, 23, 59);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      final newYear = holidayPalettes[Holiday.bengaliNewYear]!;
      expect(_scope(t).activePalette, same(newYear));
      final earth = holidayPalettes[Holiday.earthDay]!;
      await _changeClock(t, DateTime(2027, 4, 18));
      expect(_scope(t).activePalette, same(earth));
      mac.store.setHolidayCalendarRegion('IN-WB');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(newYear));
      expect(_scope(t).holidaySchedule?.nextChange, DateTime.utc(2027, 4, 19));
      await _changeClock(t, DateTime(2027, 4, 19));
      expect(_scope(t).activePalette, same(earth));
      await _changeClock(t, DateTime(2027, 4, 23));
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.worldBookDay]),
      );
      await _changeClock(t, DateTime(2027, 5, 23));
      expect(_scope(t).activePalette, AppTheme.matcha);
      expect(phone.store.holidayCalendarRegion, 'IN-WB');
      expect(phone.store.holidayThemesEnabled, isTrue);
      expect(phone.store.themeKey, 'matcha');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'India switches from regional to shared themes without syncing transient art',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      mac.store
        ..setThemeKey('porcelain')
        ..setHolidayCalendarRegion('IN')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      JournalClock.debugNow = DateTime(2027, 3, 23);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      for (final (month, day, holiday) in const [
        (3, 23, Holiday.holi),
        (3, 26, Holiday.easter),
        (3, 30, Holiday.aprilFools),
        (4, 9, Holiday.worldHealthDay),
        (4, 15, Holiday.earthDay),
        (4, 23, Holiday.worldBookDay),
        (4, 27, Holiday.labourDay),
        (5, 9, Holiday.mothersDay),
        (5, 12, Holiday.internationalFamilyDay),
        (5, 23, null),
        (6, 1, Holiday.worldOceansDay),
        (6, 14, Holiday.fathersDay),
        (6, 21, Holiday.internationalYogaDay),
        (6, 29, null),
        (7, 23, Holiday.internationalFriendshipDay),
        (8, 4, Holiday.internationalCatDay),
        (9, 14, Holiday.internationalPeaceDay),
        (9, 24, Holiday.worldTourismDay),
        (10, 6, Holiday.durgaPuja),
        (10, 9, Holiday.worldMentalHealthDay),
        (10, 18, null),
        (10, 29, Holiday.diwali),
        (10, 30, Holiday.halloween),
        (11, 7, Holiday.worldKindnessDay),
        (11, 16, Holiday.internationalMensDay),
        (11, 20, Holiday.worldChildrensDay),
        (11, 28, null),
        (12, 14, Holiday.worldMeditationDay),
        (12, 23, Holiday.christmas),
        (12, 29, Holiday.newYear),
      ]) {
        await _changeClock(t, DateTime(2027, month, day));
        expect(
          _scope(t).activePalette,
          same(holidayPalettes[holiday] ?? AppTheme.porcelain),
        );
        expect(_scope(t).selected, AppTheme.porcelain);
      }
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Switching the synced calendar at Mid-Autumn changes only the artwork',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      JournalClock.debugNow = DateTime(2027, 9, 15);
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('CN')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.midAutumn]));
      for (final (region, holiday) in const [
        ('KR', Holiday.chuseok),
        ('VN', Holiday.tetTrungThu),
      ]) {
        mac.store.setHolidayCalendarRegion(region);
        await mac.send(phone);
        await t.pumpAndSettle();
        expect(_scope(t).activePalette, same(holidayPalettes[holiday]));
        expect(_scope(t).holidaySchedule?.next, Holiday.internationalPeaceDay);
        expect(
          _scope(t).holidaySchedule?.nextChange,
          DateTime.utc(2027, 9, 18),
        );
      }
      expect(phone.store.themeKey, 'matcha');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Synced lunar calendars change the active art without replacing the base',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('CN')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      JournalClock.debugNow = DateTime(2027, 1, 29, 23, 59);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, AppTheme.matcha);
      await _changeClock(t, DateTime(2027, 1, 30));
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.springFestival]),
      );
      await _changeClock(t, DateTime(2027, 2, 9, 23, 59));
      mac.store.setHolidayCalendarRegion('VN');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.tet]));
      await _changeClock(t, DateTime(2027, 2, 10));
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.valentinesDay]),
      );
      mac.store.setHolidayCalendarRegion('KR');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.seollal]));
      await _changeClock(t, DateTime(2027, 2, 11));
      expect(
        _scope(t).activePalette,
        same(holidayPalettes[Holiday.valentinesDay]),
      );
      await _changeClock(t, DateTime(2027, 2, 22));
      expect(_scope(t).activePalette, AppTheme.matcha);
      expect(phone.store.holidayThemesEnabled, isTrue);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'A legacy Shchedryk preference stays intact while only New Year uses its art',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      mac.store
        ..setThemeKey('shchedryk')
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(false);
      await mac.send(phone);
      JournalClock.debugNow = DateTime(2027, 1, 1);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(_scope(t).selected, AppTheme.orbit);
      expect(_scope(t).activePalette, AppTheme.orbit);

      mac.store.setHolidayThemesEnabled(true);
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).holidaySchedule?.active, Holiday.newYear);
      expect(_scope(t).activePalette, AppTheme.shchedryk);
      expect(_scope(t).selected, AppTheme.orbit);
      await _changeClock(t, DateTime(2027, 1, 9));
      expect(_scope(t).activePalette, AppTheme.orbit);
      expect(phone.store.themeKey, 'shchedryk');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'The latest synced base returns with no calendar changes in the outbox',
    (t) async {
      final (phone, mac) = await _syncedJournals();
      mac.store
        ..setThemeKey('matcha')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      JournalClock.debugNow = DateTime(2027, 1, 8, 23, 59, 50);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.newYear]));
      expect(_scope(t).selected, AppTheme.matcha);
      mac.store.setThemeKey('porcelain');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).selected, AppTheme.porcelain);
      expect(_scope(t).activePalette, same(holidayPalettes[Holiday.newYear]));
      JournalClock.debugNow = DateTime(2027, 1, 9);
      await t.pump(const Duration(seconds: 10));
      await t.pumpAndSettle();
      expect(_scope(t).activePalette, AppTheme.porcelain);
      expect(phone.store.themeKey, 'porcelain');
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'The open picker follows shared changes while overrides and previews stay local',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      t.platformDispatcher.localeTestValue = const Locale('en', 'PL');
      addTearDown(t.platformDispatcher.clearLocaleTestValue);
      JournalClock.debugNow = DateTime(2026, 8, 24);
      final (phone, mac) = await _syncedJournals();
      phone.store.markStarted();
      await t.pumpWidget(
        Denoti(
          store: phone.store,
          holidays: const HolidayThemes(palettes: _palettes),
        ),
      );
      await t.pumpAndSettle();

      Finder key(String name) => find.byKey(ValueKey(name));
      bool holidaySwitch() => t
          .widget<Switch>(
            find.descendant(
              of: key('holiday-enabled'),
              matching: find.byType(Switch),
            ),
          )
          .value;

      Future<void> tap(String name) async {
        final target = key(name);
        await Scrollable.ensureVisible(t.element(target), alignment: .5);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap('day-theme');
      await tap('theme-tab-holidays');
      expect(holidaySwitch(), isFalse);
      mac.store
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(find.text('Ukraine'), findsOneWidget);
      expect(holidaySwitch(), isTrue);
      expect(key('holiday-feature-ukraineIndependence'), findsOneWidget);
      expect(t.element(key('theme-picker')).palette, AppTheme.matcha);

      await tap('theme-local-only');
      await tap('holiday-enabled');
      expect(_scope(t).holidaySchedule, isNull);
      mac.store
        ..setThemeKey('porcelain')
        ..setHolidayCalendarRegion(null);
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(find.text('Ukraine'), findsOneWidget);
      expect(_scope(t).activePalette, AppTheme.orbit);
      await tap('theme-local-only');
      expect(find.text('Automatic · Poland'), findsOneWidget);
      expect(holidaySwitch(), isTrue);
      expect(_scope(t).activePalette, AppTheme.porcelain);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);

      await tap('holiday-browse');
      await tap('holiday-preview-christmas');
      expect(_scope(t).activePalette, AppTheme.shchedryk);
      mac.store.setHolidayCalendarRegion('UA');
      await mac.send(phone);
      await t.pumpAndSettle();
      expect(_scope(t).holidaySchedule?.active, Holiday.ukraineIndependence);
      expect(_scope(t).activePalette, AppTheme.shchedryk);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await tap('holiday-end-preview');
      expect(t.element(find.byType(DayPage)).palette, AppTheme.matcha);
      expect(_scope(t).selected, AppTheme.porcelain);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);

      await tap('day-theme');
      await tap('theme-afterglow');
      expect(_scope(t).selected, AppTheme.afterglow);
      expect(_scope(t).activePalette, AppTheme.matcha);
      await phone.sync.prepare();
      expect(phone.records.single.values(), {
        'key': 'theme',
        'value': 'afterglow',
      });
      await phone.send(mac);
      expect(mac.store.themeKey, 'afterglow');
      expect(mac.store.holidayThemesEnabled, isTrue);
      expect(mac.store.holidayCalendarRegion, 'UA');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
