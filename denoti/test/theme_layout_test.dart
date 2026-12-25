import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await AuditFixture.loadFont();
    await (FontLoader(
      'Lora',
    )..addFont(rootBundle.load('assets/Lora.ttf'))).load();
  });

  testWidgets(
    'The journal scrolls behind the floating tabs and clears the last action',
    (t) async {
      final profile = AuditFixture();
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.view.padding = t.view.viewPadding = FakeViewPadding(
        top: 47,
        bottom: 34,
      );
      addTearDown(t.view.reset);
      await t.pumpWidget(Denoti(store: profile.store));
      await t.pumpAndSettle();
      final view = find
          .descendant(
            of: _key('journal-scroll'),
            matching: find.byType(SingleChildScrollView),
          )
          .first;
      expect(t.getBottomLeft(view).dy, 844);
      await t.drag(view, const Offset(0, -4000));
      await t.pumpAndSettle();
      final last = _key('day-goal');
      expect(last.hitTestable(), findsOneWidget);
      expect(
        t.getBottomLeft(last).dy,
        lessThan(t.getTopLeft(_key('tab-0')).dy),
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Hidden content cannot be tapped beside or under the menu', (
    t,
  ) async {
    var tapped = false;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1040, 780);
    t.view.padding = t.view.viewPadding = FakeViewPadding(bottom: 34);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => tapped = true,
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: JournalTabs(
                selected: 0,
                labels: const ['1', '2', '3', '4', '5', '6'],
                onSelect: (_) {},
              ),
            ),
          ],
        ),
      ),
    );
    await t.tapAt(const Offset(32, 710));
    await t.tapAt(const Offset(520, 770));
    expect(tapped, isFalse);
    await t.tapAt(const Offset(32, 635));
    expect(tapped, isTrue);
  });

  for (final theme in AppTheme.values) {
    testWidgets(
      '${theme.name} supports six tabs, a narrow phone and a wide window',
      (t) async {
        final profile = AuditFixture();
        profile.store.setThemeKey(theme.name);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(Denoti(store: profile.store));
        for (final (size, scale) in const [
          (Size(320, 568), 2.0),
          (Size(1040, 780), 1.0),
        ]) {
          t.view.physicalSize = size;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          await t.pumpAndSettle();
          for (final (index, tab) in JournalTabs.items.indexed) {
            await t.tap(_key(tab.key));
            await t.pumpAndSettle();
            expect(
              t.widget<JournalTabs>(find.byType(JournalTabs)).selected,
              index,
            );
            expect(t.element(_key(tab.key)).palette, theme);
            final background = _key('tabs-background');
            expect(t.widget<ColoredBox>(background).color, theme.background);
            expect(t.getBottomLeft(background), Offset(0, size.height));
            expect(
              t.getBottomRight(background),
              Offset(size.width, size.height),
            );
            expect(
              t.takeException(),
              isNull,
              reason: '${theme.name} / ${tab.key} / $size',
            );
          }
        }
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
