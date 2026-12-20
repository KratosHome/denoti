import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/theme_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));
Finder _tile(AppTheme theme) => _key('theme-${theme.name}');

extension on WidgetTester {
  Future<void> launch(
    ValueChanged<AppTheme> onChange, {
    AppTheme selected = AppTheme.moon,
    String language = 'uk',
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(
      ThemeScope(
        selected: selected,
        onChange: onChange,
        child: MaterialApp(
          theme: selected.material,
          locale: Locale(language),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showThemePicker(context),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pumpAndSettle();
    await openPicker();
  }

  Future<void> openPicker() async {
    await tap(find.text('Open'));
    await pumpAndSettle();
    expect(_key('theme-picker'), findsOneWidget);
  }

  Future<void> chooseTheme(AppTheme theme) async {
    final tile = _tile(theme);
    await Scrollable.ensureVisible(element(tile), alignment: .5);
    await pumpAndSettle();
    await tap(tile);
    await pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  testWidgets('Holidays lead the grid and each preview selects its theme', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(selected.add);
    expect(find.text('Тема оформлення'), findsOneWidget);
    final s = Strings.of(tester.element(_key('theme-picker')));
    for (final theme in AppTheme.values) {
      expect(find.text(theme.label(s)), findsOneWidget);
      final tile = _tile(theme);
      expect(tile.hitTestable(), findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.check_rounded)),
        theme == AppTheme.moon ? findsOneWidget : findsNothing,
      );
    }
    final holiday = tester.getRect(_tile(AppTheme.newYear));
    final moon = tester.getRect(_tile(AppTheme.moon));
    final aurora = tester.getRect(_tile(AppTheme.aurora));
    expect(holiday.bottom, lessThan(moon.top));
    expect(holiday.left, moon.left);
    expect(holiday.right, aurora.right);
    expect(moon.size, aurora.size);
    for (final theme in AppTheme.values) {
      await tester.chooseTheme(theme);
      if (theme != AppTheme.values.last) await tester.openPicker();
    }
    expect(selected, AppTheme.values.skip(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Close, barrier and back preserve the original choice', (
    tester,
  ) async {
    await tester.launch(
      (_) => fail('Unexpected save'),
      selected: AppTheme.sakura,
    );
    await tester.tap(_key('theme-close'));
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
    await tester.openPicker();
    await tester.tapAt(const Offset(20, 25));
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
    await tester.openPicker();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
  });

  testWidgets('Wide labels and RTL choices remain reachable in landscape', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(
      selected.add,
      language: 'ar',
      size: const Size(568, 320),
      scale: 2,
      selected: AppTheme.newYear,
    );
    expect(
      Directionality.of(tester.element(_key('theme-picker'))),
      TextDirection.rtl,
    );
    await tester.chooseTheme(AppTheme.carpathians);
    expect(selected, [AppTheme.carpathians]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Failed theme save never shows raw exception text', (
    tester,
  ) async {
    await tester.launch(
      (_) => throw StateError('sensitive-path'),
      language: 'fr',
      size: const Size(320, 568),
    );
    final s = Strings.of(tester.element(_key('theme-picker')));
    await tester.chooseTheme(AppTheme.sakura);
    expect(find.text(s.planError), findsOneWidget);
    expect(find.textContaining('sensitive-path'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
