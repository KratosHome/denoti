import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/holiday_themes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Distinct standard palettes stand in for artwork only inside this suite.
const _themes = HolidayThemes(
  palettes: {
    Holiday.christmas: AppTheme.shchedryk,
    Holiday.easter: AppTheme.porcelain,
    Holiday.labourDay: AppTheme.afterglow,
    Holiday.polandConstitution: AppTheme.matcha,
  },
);

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  ThemeScope get scope => widget<ThemeScope>(find.byType(ThemeScope));

  Future<JournalStore> launch(
    DateTime now, {
    HolidayThemes themes = _themes,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(view.reset);
    platformDispatcher.localeTestValue = const Locale('en', 'UA');
    addTearDown(platformDispatcher.clearLocaleTestValue);
    JournalClock.debugNow = now;
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    await pumpWidget(Denoti(store: store, holidays: themes));
    await pumpAndSettle();
    return store;
  }

  Future<void> tapKey(String name) async {
    final target = _key(name);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: name);
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> openHolidays() async {
    await tapKey('day-theme');
    expect(_key('theme-matcha'), findsOneWidget);
    await tapKey('theme-tab-holidays');
  }

  Future<void> search(String field, String query) async {
    await enterText(_key(field), query);
    await pumpAndSettle();
  }
}

void main() {
  tearDown(() => JournalClock.debugNow = null);

  for (final size in [const Size(320, 568), const Size(1040, 780)]) {
    testWidgets('Birthday can be set, cancelled and removed on $size', (
      t,
    ) async {
      final store = await t.launch(
        DateTime(2027, 2, 3),
        themes: const HolidayThemes(
          palettes: {Holiday.birthday: AppTheme.afterglow},
        ),
      );
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      await t.openHolidays();
      await t.tapKey('holiday-enabled');
      expect(t.scope.holidaySchedule?.active, isNull);
      await t.tapKey('holiday-birthday');
      FilledButton save() => t.widget<FilledButton>(_key('birthday-save'));
      expect(save().onPressed, isNull);
      expect(_key('birthday-remove'), findsNothing);
      await t.tapKey('birthday-month');
      await t.tap(find.text('лютий').last);
      await t.pumpAndSettle();
      expect(save().onPressed, isNull);
      await t.tapKey('birthday-day-29');
      await t.tap(find.text('3').last);
      await t.pumpAndSettle();
      expect(store.holidayBirthday, isNull);
      await t.tapKey('birthday-save');
      expect(store.holidayBirthday, (month: 2, day: 3));
      expect(t.scope.holidaySchedule?.active, Holiday.birthday);
      expect(t.scope.activePalette, AppTheme.afterglow);
      expect(find.text('3 лютого'), findsOneWidget);
      await t.tapKey('holiday-birthday');
      await t.tapKey('birthday-month');
      await t.tap(find.text('січень').last);
      await t.pumpAndSettle();
      await t.tapKey('theme-back');
      expect(store.holidayBirthday, (month: 2, day: 3));
      await t.tapKey('holiday-birthday');
      await t.tapKey('birthday-remove');
      expect(store.holidayBirthday, isNull);
      expect(t.scope.holidaySchedule?.active, isNull);
      expect(t.scope.activePalette, AppTheme.orbit);
      expect(store.holidayThemesEnabled, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Changing the month cannot silently move a birthday', (t) async {
    final store = await t.launch(
      DateTime(2027, 1, 31),
      themes: const HolidayThemes(
        palettes: {Holiday.birthday: AppTheme.afterglow},
      ),
    );
    store.setHolidayBirthday((month: 1, day: 31));
    await t.pumpAndSettle();
    await t.openHolidays();
    await t.tapKey('holiday-birthday');
    await t.tapKey('birthday-month');
    await t.tap(find.text('лютий').last);
    await t.pumpAndSettle();
    expect(_key('birthday-day-29'), findsOneWidget);
    expect(t.widget<FilledButton>(_key('birthday-save')).onPressed, isNull);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(store.holidayBirthday, (month: 1, day: 31));
    expect(_key('holiday-birthday'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  for (final size in [const Size(390, 844), const Size(1040, 780)]) {
    testWidgets('New Year shows the live theme and actual return on $size', (
      t,
    ) async {
      final store = await t.launch(
        DateTime(2027, 1, 1),
        themes: const HolidayThemes(palettes: holidayPalettes),
      );
      t.view.physicalSize = size;
      store
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      await t.pumpAndSettle();
      await t.tapKey('day-theme');
      expect(_key('theme-shchedryk'), findsNothing);
      expect(find.text('Зараз · Щедрик'), findsOneWidget);
      expect(find.text('До 8 січня включно'), findsOneWidget);
      expect(find.text('9 січня повернеться «Орбіта»'), findsOneWidget);
      await t.tapKey('theme-matcha');
      expect(t.scope.activePalette, AppTheme.shchedryk);
      expect(find.text('9 січня повернеться «Матча»'), findsOneWidget);
      await t.tapKey('theme-tab-holidays');
      expect(_key('holiday-feature-newYear'), findsOneWidget);
      expect(find.text('9 січня повернеться «Матча»'), findsOneWidget);
      await t.tapKey('holiday-browse');
      for (final term in ['щедр', 'новий рік']) {
        await t.search('holiday-search', term);
        expect(_key('holiday-preview-newYear'), findsOneWidget);
      }
      await t.tapKey('holiday-preview-newYear');
      await t.tapKey('holiday-end-preview');
      JournalClock.debugNow = DateTime(2027, 1, 9);
      await t.pump(const Duration(days: 1));
      await t.pumpAndSettle();
      expect(t.scope.activePalette, AppTheme.matcha);
      expect(store.themeKey, 'matcha');
      await t.tapKey('day-theme');
      expect(find.text('Зараз · Матча'), findsOneWidget);
      expect(_key('holiday-disable'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Leaving the device override restores all three shared choices', (
    t,
  ) async {
    final store = await t.launch(DateTime(2026, 12, 25));
    store
      ..setThemeKey('matcha')
      ..setHolidayCalendarRegion('CA-QC')
      ..setLocalThemeEnabled(true)
      ..setThemeKey('porcelain');
    await t.pumpAndSettle();
    await t.openHolidays();
    await t.tapKey('holiday-enabled');
    await t.tapKey('holiday-calendar');
    await t.tapKey('holiday-region-PL');
    expect(t.scope.activePalette, AppTheme.shchedryk);
    expect(store.holidayCalendarRegion, 'PL');
    await t.tapKey('theme-local-only');
    expect(t.scope.activePalette, AppTheme.matcha);
    expect(t.scope.holidaySchedule, isNull);
    expect(store.holidayCalendarRegion, 'CA-QC');
    expect(find.text('Квебек'), findsOneWidget);
    expect(_key('theme-local-only'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Changing the base under a preview preserves the preview and draft',
    (t) async {
      final store = await t.launch(DateTime(2026, 12, 25));
      await t.enterText(_key('day-note'), 'Чернетка для перевірки');
      await t.pumpAndSettle();
      await t.openHolidays();
      await t.tapKey('holiday-preview-easter');
      expect(t.scope.activePalette, AppTheme.porcelain);
      store.setThemeKey('matcha');
      await t.pumpAndSettle();
      expect(t.scope.activePalette, AppTheme.porcelain);
      expect(t.scope.selected, AppTheme.matcha);
      await t.tapKey('holiday-end-preview');
      expect(t.scope.activePalette, AppTheme.matcha);
      expect(find.text('Чернетка для перевірки'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final lang in ['de', 'ar']) {
    testWidgets(
      'Picker works at 200% with a keyboard and after resizing in $lang',
      (t) async {
        final store = await t.launch(
          DateTime(2026, 12, 25),
          themes: const HolidayThemes(palettes: holidayPalettes),
        );
        t.view.physicalSize = const Size(320, 568);
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        store
          ..setLanguage(lang)
          ..setHolidayBirthday((month: 9, day: 30));
        await t.pumpAndSettle();
        await t.openHolidays();
        await t.tapKey('holiday-enabled');
        await t.tapKey('holiday-birthday');
        await t.tapKey('birthday-month');
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await t.tapKey('birthday-save');
        expect(store.holidayBirthday, (month: 9, day: 30));
        await t.tapKey('holiday-calendar');
        await t.search('holiday-region-search', 'CA-QC');
        t.view.viewInsets = const FakeViewPadding(bottom: 235);
        await t.pumpAndSettle();
        await t.tapKey('holiday-region-CA-QC');
        expect(store.holidayCalendarRegion, 'CA-QC');
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        await t.tapKey('holiday-browse');
        await t.tapKey('holiday-preview-easter');
        expect(t.scope.activePalette, same(holidayPalettes[Holiday.easter]));
        await t.tapKey('holiday-end-preview');
        await t.openHolidays();
        await t.tapKey('holiday-calendar');
        t.view.physicalSize = const Size(1040, 780);
        await t.pumpAndSettle();
        await t.tapKey('holiday-region-auto');
        expect(store.holidayCalendarRegion, isNull);
        expect(store.language, lang);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('Between holidays the card shows the window across New Year', (
    t,
  ) async {
    final store = await t.launch(DateTime(2026, 12, 15));
    await t.openHolidays();
    await t.tapKey('holiday-enabled');
    expect(t.scope.activePalette, AppTheme.orbit);
    expect(find.text('18 грудня – 1 січня'), findsOneWidget);
    await t.tapKey('holiday-feature-christmas');
    expect(t.scope.activePalette, AppTheme.shchedryk);
    store.setThemeKey('matcha');
    await t.pumpAndSettle();
    await t.tapKey('holiday-end-preview');
    expect(t.scope.activePalette, AppTheme.matcha);
    expect(store.holidayThemesEnabled, isTrue);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('An empty registry disables automation without saving defaults', (
    t,
  ) async {
    final store = await t.launch(
      DateTime(2026, 12, 25),
      themes: const HolidayThemes(),
    );
    final revision = store.preferencesRevision.value;
    await t.openHolidays();
    expect(find.text('Святкових тем поки немає'), findsOneWidget);
    final toggle = t.widget<Switch>(
      find.descendant(
        of: _key('holiday-enabled'),
        matching: find.byType(Switch),
      ),
    );
    expect(toggle.value, isFalse);
    expect(toggle.onChanged, isNull);
    expect(_key('holiday-browse'), findsNothing);
    await t.tapKey('theme-close');
    expect(store.preferencesRevision.value, revision);
    expect(store.holidayThemesEnabled, isNull);
    expect(store.hasHolidayCalendarRegion, isFalse);
    expect(store.themeKey, isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Choosing Poland shows the actual May 2 handover and updates at midnight',
    (t) async {
      final store = await t.launch(DateTime(2026, 5, 1, 23, 59, 30));
      await t.openHolidays();
      expect(t.scope.activePalette, AppTheme.orbit);
      await t.tapKey('holiday-enabled');
      expect(store.holidayThemesEnabled, isTrue);
      expect(t.scope.activePalette, AppTheme.afterglow);
      await t.tapKey('holiday-calendar');
      await t.search('holiday-region-search', 'поль');
      expect(_key('holiday-region-UA'), findsNothing);
      await t.tapKey('holiday-region-PL');
      expect(store.holidayCalendarRegion, 'PL');
      expect(store.language, 'uk');
      expect(t.scope.holidaySchedule?.active, Holiday.labourDay);
      expect(t.scope.holidaySchedule?.next, Holiday.polandConstitution);
      expect(find.text('З 2 травня — День Конституції Польщі'), findsOneWidget);
      final revision = store.preferencesRevision.value;
      JournalClock.debugNow = DateTime(2026, 5, 2);
      await t.pump(const Duration(seconds: 30));
      await t.pumpAndSettle();
      expect(t.scope.activePalette, AppTheme.matcha);
      expect(find.text('11 травня повернеться «Орбіта»'), findsOneWidget);
      expect(store.preferencesRevision.value, revision);
      await t.tapKey('holiday-calendar');
      await t.tapKey('holiday-region-auto');
      expect(store.holidayCalendarRegion, isNull);
      expect(t.scope.holidaySchedule?.active, Holiday.labourDay);
      expect(t.scope.activePalette, AppTheme.afterglow);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Settings keeps Christmas active until the user switches to the saved base',
    (t) async {
      final store = await t.launch(DateTime(2026, 12, 25));
      await t.tapKey('tab-4');
      await t.tapKey('settings-theme');
      await t.tapKey('theme-tab-holidays');
      await t.tapKey('holiday-enabled');
      expect(t.scope.activePalette, AppTheme.shchedryk);
      await t.tapKey('theme-tab-standard');
      await t.tapKey('theme-matcha');
      expect(_key('theme-picker'), findsOneWidget);
      expect(find.text('2 січня повернеться «Матча»'), findsOneWidget);
      expect(store.themeKey, 'matcha');
      expect(t.scope.selected, AppTheme.matcha);
      expect(t.scope.activePalette, AppTheme.shchedryk);
      await t.tapKey('holiday-disable');
      expect(store.holidayThemesEnabled, isFalse);
      expect(t.scope.activePalette, AppTheme.matcha);
      expect(_key('holiday-disable'), findsNothing);
      await t.tapKey('theme-close');
      await t.tapKey('tab-0');
      await t.tapKey('day-theme');
      expect(find.text('Зараз · Матча'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Catalog preview follows the user to Plans and restores the active holiday',
    (t) async {
      final store = await t.launch(DateTime(2026, 12, 25));
      await t.openHolidays();
      await t.tapKey('holiday-enabled');
      final revision = store.preferencesRevision.value;
      await t.tapKey('holiday-browse');
      await t.search('holiday-search', 'велик');
      expect(_key('holiday-preview-christmas'), findsNothing);
      await t.tapKey('holiday-preview-easter');
      expect(_key('theme-picker'), findsNothing);
      expect(t.element(find.byType(DayPage)).palette, AppTheme.porcelain);
      expect(t.scope.holidaySchedule?.active, Holiday.christmas);
      await t.tapKey('tab-1');
      expect(t.element(find.byType(PlansPage)).palette, AppTheme.porcelain);
      await t.tapKey('holiday-end-preview');
      expect(_key('holiday-end-preview'), findsNothing);
      expect(t.element(find.byType(PlansPage)).palette, AppTheme.shchedryk);
      expect(store.preferencesRevision.value, revision);
      expect(store.themeKey, isNull);
      expect(store.holidayThemesEnabled, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Ending a preview after midnight restores the newly active base',
    (t) async {
      final store = await t.launch(DateTime(2027, 1, 1, 23, 59, 30));
      await t.openHolidays();
      await t.tapKey('holiday-enabled');
      expect(t.scope.holidaySchedule?.active, Holiday.christmas);
      final revision = store.preferencesRevision.value;
      await t.tapKey('holiday-preview-easter');
      JournalClock.debugNow = DateTime(2027, 1, 2);
      await t.pump(const Duration(seconds: 30));
      await t.pumpAndSettle();
      expect(t.scope.holidaySchedule?.active, isNull);
      expect(t.scope.activePalette, AppTheme.porcelain);
      await t.tapKey('holiday-end-preview');
      expect(t.scope.activePalette, AppTheme.orbit);
      expect(store.preferencesRevision.value, revision);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Back and a temporary preview leave automation off across restart',
    (t) async {
      final store = await t.launch(DateTime(2026, 12, 25));
      final revision = store.preferencesRevision.value;
      await t.openHolidays();
      await t.tapKey('holiday-calendar');
      await t.tapKey('theme-back');
      await t.tapKey('holiday-browse');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(_key('holiday-enabled'), findsOneWidget);
      await t.tapKey('holiday-browse');
      await t.tapKey('holiday-preview-easter');
      expect(t.scope.activePalette, AppTheme.porcelain);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(Denoti(store: store, holidays: _themes));
      await t.pumpAndSettle();
      expect(_key('holiday-end-preview'), findsNothing);
      expect(t.scope.activePalette, AppTheme.orbit);
      expect(store.preferencesRevision.value, revision);
      expect(store.holidayThemesEnabled, isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
