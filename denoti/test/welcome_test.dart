import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  Future<void> load(
    WidgetTester tester,
    Size size, {
    double top = 0,
    double bottom = 0,
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: top, bottom: bottom);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  for (final (name, size, top, bottom) in [
    ('iPhone 17', const Size(402, 874), 62.0, 34.0),
    ('Duo closed', const Size(466, 678), 62.0, 34.0),
    ('Duo open', const Size(951, 669), 35.0, 21.0),
    ('Duo portrait', const Size(669, 951), 35.0, 21.0),
    ('Mac', const Size(940, 650), 0.0, 0.0),
    ('Figma', const Size(390, 844), 44.0, 34.0),
  ]) {
    testWidgets('First launch — $name', (tester) async {
      await load(tester, size, top: top, bottom: bottom);
      expect(find.text('Denoti'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Denoti')).dy,
        greaterThanOrEqualTo(top),
      );
      final s = Strings.of(tester.element(find.byType(Scaffold)));
      for (final label in [
        s.welcomeJournal,
        s.welcomeJournalDetail,
        s.welcomePlans,
        s.welcomePlansDetail,
        s.welcomeStats,
        s.welcomeStatsDetail,
        s.start,
      ]) {
        expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
      }
      final button = tester.getRect(find.byType(FilledButton));
      expect(button.bottom, lessThanOrEqualTo(size.height - bottom + .1));
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Fold / unfold and open storage', (tester) async {
    await load(tester, const Size(466, 678));
    final title = find.text('Що робить твій\nдень кращим?');
    expect(tester.getTopLeft(title).dx, lessThan(60));
    tester.view.physicalSize = const Size(951, 669);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dx, greaterThan(470));
    await tester.tap(find.text('Синхронізація між пристроями'));
    await tester.pumpAndSettle();
    expect(find.text('Зберігання даних'), findsOneWidget);
    await tester.tap(find.byTooltip('Закрити'));
    await tester.pumpAndSettle();
    expect(find.text('Почати'), findsOneWidget);
  });

  testWidgets('Small screen with enlarged text scrolls', (tester) async {
    await load(tester, const Size(360, 510), scale: 1.6);
    final start = find.text('Почати');
    final initial = tester.getRect(start);
    expect(start.hitTestable(), findsOneWidget);
    final sync = find.text('Синхронізація між пристроями');
    await tester.ensureVisible(sync);
    await tester.pumpAndSettle();
    expect(sync.hitTestable(), findsOneWidget);
    expect(tester.getRect(start), initial);
    expect(start.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
