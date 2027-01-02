import 'dart:ui' as ui;

import 'package:denoti/data/journal_store.dart' show AreaScale;
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/area_style.dart' show ratingColor;
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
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
      expect(_key('day-goal'), findsNothing);
      expect(_key('day-goals'), findsNothing);
      final last = _key('add-area');
      expect(last.hitTestable(), findsOneWidget);
      expect(
        t.getBottomLeft(last).dy,
        lessThan(t.getTopLeft(_key('tab-0')).dy),
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  test('Selected heart rating labels contrast with their tinted card', () {
    for (final p in [...AppTheme.standard, ...holidayPalettes.values]) {
      for (final rating in [1, 2]) {
        final text = ratingColor(p, AreaScale.hearts, rating);
        final fill = Color.alphaBlend(text.withValues(alpha: .12), p.surface);
        final a = text.computeLuminance() + .05;
        final b = fill.computeLuminance() + .05;
        expect(
          a > b ? a / b : b / a,
          greaterThanOrEqualTo(4.5),
          reason: '${p.headerAsset} / heart rating $rating',
        );
      }
    }
  });

  for (final (width, title, scale, fontSize) in const [
    (390.0, 'Мій день', 2.0, 32.0),
    (320.0, 'La mia giornata', 1.0, 32.0),
    (390.0, 'Час у застосунках', 1.0, 26.0),
  ]) {
    testWidgets('Holiday headers keep "$title" readable at ${scale}x', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 144);
      addTearDown(t.view.reset);
      for (final p in holidayPalettes.values) {
        final key = GlobalKey();
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 844),
                textScaler: TextScaler.linear(scale),
              ),
              child: ThemeScope(
                selected: AppTheme.orbit,
                activePalette: p,
                onChange: (_) {},
                child: RepaintBoundary(
                  key: key,
                  child: JournalLandscape(
                    title: title,
                    titleStyle: p.pageTitle(fontSize),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.runAsync(
          () => precacheImage(
            AssetImage(p.headerAsset),
            key.currentContext!,
            onError: (error, stack) => throw error,
          ),
        );
        await t.pumpAndSettle();
        final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
        final contrast = await t.runAsync(() async {
          final image = await layer.toImage();
          try {
            final pixels = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            final text = p.text.computeLuminance() + .05;
            var minimum = 21.0;
            // Measure the illustration before painting any text over it.
            for (var i = 0; i < pixels.lengthInBytes; i += 4) {
              final background =
                  Color.fromARGB(
                    255,
                    pixels.getUint8(i),
                    pixels.getUint8(i + 1),
                    pixels.getUint8(i + 2),
                  ).computeLuminance() +
                  .05;
              final ratio = text > background
                  ? text / background
                  : background / text;
              if (ratio < minimum) minimum = ratio;
            }
            return minimum;
          } finally {
            image.dispose();
          }
        });
        expect(contrast, greaterThanOrEqualTo(4.5), reason: p.headerAsset);
      }
    });
  }

  testWidgets(
    'Storage scrolls behind the fixed menu without a full-width mask',
    (t) async {
      final profile = AuditFixture();
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.view.padding = t.view.viewPadding = FakeViewPadding(
        top: 47,
        bottom: 34,
      );
      addTearDown(t.view.reset);
      final boundary = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: Denoti(store: profile.store),
        ),
      );
      await t.pumpAndSettle();
      final settings = _key('tab-4');
      await t.tap(settings);
      await t.pumpAndSettle();
      final tab = t.getRect(settings);
      final title = find
          .descendant(of: _key('settings-storage'), matching: find.byType(Text))
          .first;
      final position = Scrollable.of(t.element(title)).position;

      // Follow the actual label through both clear margins of the capsule.
      for (final y in [tab.bottom + 25, tab.center.dy, tab.top - 20]) {
        position.jumpTo(position.pixels + t.getCenter(title).dy - y);
        await t.pumpAndSettle();
        expect(t.getRect(settings), tab);
        expect(t.getCenter(title).dy, closeTo(y, 1));
        if (tab.top < y && y < tab.bottom) {
          expect(title.hitTestable(), findsNothing);
          continue;
        }
        final text = t.getRect(title).deflate(2);
        final layer =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final brightPixels = await t.runAsync(() async {
          final image = await layer.toImage();
          try {
            final data = await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            var count = 0;
            for (var row = text.top.ceil(); row < text.bottom.floor(); row++) {
              for (var x = text.left.ceil(); x < text.right.floor(); x++) {
                if (data!.getUint8(4 * (row * image.width + x)) > 190) count++;
              }
            }
            return count;
          } finally {
            image.dispose();
          }
        });
        expect(brightPixels, greaterThan(30), reason: 'Storage title at y=$y');
      }
      await t.drag(_key('settings-language'), const Offset(0, -400));
      await t.pumpAndSettle();
      expect(_key('settings-storage').hitTestable(), findsOneWidget);
      expect(t.getBottomLeft(_key('settings-analytics')).dy, lessThan(tab.top));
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

  for (final theme in [...AppTheme.standard, ...holidayPalettes.values]) {
    testWidgets(
      '${theme.headerAsset} supports six tabs, a narrow phone and a wide window',
      (t) async {
        final profile = AuditFixture();
        final standard = theme is AppTheme && AppTheme.standard.contains(theme);
        if (standard) profile.store.setThemeKey(theme.name);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(
          Denoti(store: profile.store, activePalette: standard ? null : theme),
        );
        for (final (size, scale) in [
          (const Size(320, 568), 2.0),
          if (!standard) (const Size(844, 390), 1.0),
          (const Size(1040, 780), 1.0),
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
            if (tab.key == 'tab-apps') {
              final header = t.widget<JournalLandscape>(
                find.byType(JournalLandscape),
              );
              final title = t.widget<Text>(find.text('Час у застосунках'));
              expect(header.title, title.data);
              expect(header.titleStyle, title.style);
            }
            final menu = find.byType(JournalTabs);
            expect(
              t.getBottomLeft(find.byType(IndexedStack).first).dy,
              size.height,
            );
            expect(t.getBottomLeft(menu), Offset(0, size.height));
            expect(t.getBottomRight(menu), Offset(size.width, size.height));
            expect(
              t.takeException(),
              isNull,
              reason: '${theme.headerAsset} / ${tab.key} / $size',
            );
          }
        }
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
