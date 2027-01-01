import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/insights.dart';
import 'package:denoti/ui/notes_page.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  test('A missing or unknown theme defaults to Orbit', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    expect(store.themeKey, isNull);
    expect(AppTheme.fromKey(store.themeKey), AppTheme.orbit);
    store.setThemeKey('newer-client-theme');
    expect(AppTheme.fromKey(store.themeKey), AppTheme.orbit);
  });

  test('Legacy sync keys remain readable but only standard themes can be permanent', () {
    const saved = {
      'moon': AppTheme.orbit,
      'aurora': AppTheme.orbit,
      'ember': AppTheme.afterglow,
      'coast': AppTheme.porcelain,
      'sakura': AppTheme.porcelain,
      'carpathians': AppTheme.matcha,
      'newYear': AppTheme.shchedryk,
    };
    expect(AppTheme.standard, hasLength(4));
    expect(AppTheme.baseFromKey('shchedryk'), AppTheme.orbit);
    expect(AppTheme.baseFromKey('newYear'), AppTheme.orbit);
    for (final theme in AppTheme.values) {
      expect(AppTheme.fromKey(theme.name), theme);
    }
    for (final entry in saved.entries) {
      expect(AppTheme.fromKey(entry.key), entry.value);
    }
  });

  test('New themes keep normal text and control labels readable', () {
    for (final theme in [...AppTheme.standard, ...holidayPalettes.values]) {
      void check(Color foreground, Color background) {
        final a = foreground.computeLuminance() + .05;
        final b = background.computeLuminance() + .05;
        expect(
          a > b ? a / b : b / a,
          greaterThanOrEqualTo(4.5),
          reason: '${theme.headerAsset}: $foreground on $background',
        );
      }

      for (final background in [
        theme.background,
        theme.surface,
        theme.raised,
        theme.field,
      ]) {
        check(theme.text, background);
        check(theme.muted, background);
        check(theme.accent, background);
      }
      check(theme.faint, theme.field);
      check(theme.accent, theme.softAccent);
      check(theme.onAccent, theme.accent);
    }
  });

  for (final (day, dayLabel, settings, settingsLabel) in const [
    (AppTheme.afterglow, 'Післясвітло', AppTheme.matcha, 'Матча'),
    (AppTheme.matcha, 'Матча', AppTheme.porcelain, 'Порцеляна'),
  ]) {
    testWidgets(
      '${day.name} to ${settings.name} preserves drafts and restores the theme',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 844);
        addTearDown(tester.view.reset);
        final dir = Directory.systemTemp.createTempSync('denoti_theme_');
        addTearDown(() => dir.deleteSync(recursive: true));
        var store = JournalStore.open(dir)
          ..markStarted()
          ..setLanguage('uk');
        addTearDown(() => store.close());
        await tester.pumpWidget(Denoti(store: store));
        await tester.pumpAndSettle();

        Future<void> tap(String key) async {
          final target = _key(key);
          await Scrollable.ensureVisible(tester.element(target), alignment: .5);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        void expectTheme(AppTheme theme, int tab) {
          const pages = [
            DayPage,
            PlansPage,
            NotesPage,
            StatsPage,
            AppTimePage,
            SettingsPage,
          ];
          final context = tester.element(find.byType(pages[tab]));
          expect(context.palette, theme);
          expect(Theme.of(context).scaffoldBackgroundColor, theme.background);
          expect(Theme.of(context).colorScheme.primary, theme.accent);
          expect(
            Theme.of(context).brightness,
            theme.light ? Brightness.light : Brightness.dark,
          );
          expect(
            tester.widget<JournalTabs>(find.byType(JournalTabs)).selected,
            tab,
          );
        }

        expectTheme(AppTheme.orbit, 0);
        await tester.enterText(_key('day-note'), 'Текст чернетки');
        await tester.pumpAndSettle();
        await tap('day-theme');
        await tap('theme-${day.name}');
        expectTheme(day, 0);
        expect(find.text('Текст чернетки'), findsOneWidget);
        expect(
          tester.widget<Text>(find.text('Мій день')).style?.color,
          day.text,
        );
        await tap('tab-4');
        expect(find.text(dayLabel), findsOneWidget);
        await tap('settings-theme');
        await tap('theme-${settings.name}');
        expectTheme(settings, 5);
        expect(find.text(settingsLabel), findsOneWidget);
        expect(store.themeKey, settings.name);
        await tap('settings-theme');
        await tap('theme-close');
        expect(store.themeKey, settings.name);
        await tap('tab-apps');
        expectTheme(settings, 4);
        for (final tab in [1, 2, 3, 0]) {
          await tap('tab-$tab');
          expectTheme(settings, tab);
        }
        expect(
          tester.widget<Text>(find.text('Мій день')).style?.color,
          settings.text,
        );
        expect(find.text('Текст чернетки'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        store.close();
        store = JournalStore.open(dir);
        await tester.pumpWidget(Denoti.launch(store: store));
        await tester.pumpAndSettle();
        expect(tester.element(_key('welcome-brand')).palette, settings);
        expect(
          find.image(
            ResizeImage(AssetImage(settings.welcomeAsset), width: 540),
          ),
          findsOneWidget,
        );
        expect(find.image(AssetImage(settings.headerAsset)), findsNothing);
        await tester.tap(find.text('Почати'));
        await tester.pumpAndSettle();
        expectTheme(settings, 0);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
