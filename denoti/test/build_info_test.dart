import 'dart:io';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(
    () => (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load(),
  );

  test('The standalone build version follows pubspec.yaml', () {
    final version = File('pubspec.yaml')
        .readAsLinesSync()
        .singleWhere((line) => line.startsWith('version:'))
        .split(':')
        .last
        .trim();
    expect(fallbackBuildVersion, version);
  });

  Future<JournalStore> launch(WidgetTester t) async {
    const navigation = MethodChannel('app.denoti.journal/navigation');
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(navigation, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(navigation, null));
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    addTearDown(t.view.reset);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> hotReload(WidgetTester t) async {
    final reload = t.binding.reassembleApplication();
    await t.pumpAndSettle();
    await reload;
  }

  testWidgets('Build stays visible on a narrow screen with a draft', (t) async {
    await launch(t);
    final label = find.text('Збірка $buildVersion');
    expect(label.hitTestable(), findsOneWidget);
    await t.enterText(_key('day-note'), 'Чернетка дня');
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Мій день'));
    await t.pumpAndSettle();
    expect(label.hitTestable(), findsOneWidget);
    expect(t.getRect(label).right, lessThanOrEqualTo(320));
    expect(t.takeException(), isNull);
  });

  testWidgets('Hot reload and restart open today, resuming keeps the tab', (
    t,
  ) async {
    final store = await launch(t);
    await t.tap(_key('day-1'));
    await t.pumpAndSettle();
    await t.tap(_key('tab-2'));
    await t.pumpAndSettle();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(_key('day-build'), findsNothing);

    await hotReload(t);
    expect(_key('day-build').hitTestable(), findsOneWidget);
    final day = t.widget<DayPage>(find.byType(DayPage));
    expect(day.selected, day.today);

    await t.tap(_key('tab-1'));
    await t.pumpAndSettle();
    expect(_key('day-build'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    expect(_key('day-build').hitTestable(), findsOneWidget);
  });

  testWidgets('Hot reload leaves an unfinished editor in place', (t) async {
    await launch(t);
    await t.tap(_key('tab-1'));
    await t.pumpAndSettle();
    await t.tap(_key('plan-add'));
    await t.pumpAndSettle();
    await t.enterText(_key('plan-title'), 'Підготувати звіт');
    await hotReload(t);
    expect(find.text('Підготувати звіт'), findsOneWidget);
    expect(_key('day-build'), findsNothing);
  });
}
