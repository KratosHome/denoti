import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/app_time_page.dart';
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

  test('A missing or unknown theme defaults to Moon', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    expect(store.themeKey, isNull);
    expect(AppTheme.fromKey(store.themeKey), AppTheme.moon);
    store.setThemeKey('newer-client-theme');
    expect(AppTheme.fromKey(store.themeKey), AppTheme.moon);
  });

  testWidgets('Settings and day share appearance without replacing the diary', (
    tester,
  ) async {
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

    expectTheme(AppTheme.moon, 0);
    await tester.enterText(_key('day-note'), 'Текст чернетки');
    await tester.pumpAndSettle();
    await tap('day-theme');
    await tap('theme-aurora');
    expectTheme(AppTheme.aurora, 0);
    expect(find.text('Текст чернетки'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Мій день')).style?.color,
      AppTheme.aurora.text,
    );
    await tap('tab-4');
    expect(find.text('Сяйво'), findsOneWidget);
    await tap('settings-theme');
    await tap('theme-coast');
    expectTheme(AppTheme.coast, 5);
    expect(find.text('Узбережжя'), findsOneWidget);
    expect(store.themeKey, 'coast');
    await tap('settings-theme');
    await tap('theme-close');
    expect(store.themeKey, 'coast');
    await tap('tab-apps');
    expectTheme(AppTheme.coast, 4);
    for (final tab in [1, 2, 3, 0]) {
      await tap('tab-$tab');
      expectTheme(AppTheme.coast, tab);
    }
    expect(
      tester.widget<Text>(find.text('Мій день')).style?.color,
      AppTheme.coast.text,
    );
    expect(find.text('Текст чернетки'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    store.close();
    store = JournalStore.open(dir);
    await tester.pumpWidget(Denoti.launch(store: store));
    await tester.pumpAndSettle();
    expect(tester.element(_key('welcome-build')).palette, AppTheme.coast);
    expect(find.image(AssetImage(AppTheme.coast.cover)), findsOneWidget);
    await tester.tap(find.text('Почати'));
    await tester.pumpAndSettle();
    expectTheme(AppTheme.coast, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
