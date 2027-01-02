import 'dart:ui' as ui;

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/task_color.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

void main() {
  for (final theme in [...AppTheme.standard, ...holidayPalettes.values]) {
    testWidgets('${theme.headerAsset} limits feedback to label and ring', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final today = DateUtils.dateOnly(DateTime.now());
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk');
      addTearDown(store.close);
      final color = theme.light ? 0xffc2b0ff : null;
      final accent = color == null ? theme.mint : taskTint(color, theme);
      final id = store.addPlan(
        PlanDraft(
          title: 'План',
          start: today,
          minutes: 480,
          areaId: 'sport',
          color: color,
        ),
      );
      final boundary = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: Denoti(store: store, activePalette: theme),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(_key('tab-1'));
      await t.pumpAndSettle();

      final open = _key('plan-open-$id');
      final toggle = _key('plan-toggle-$id');
      final label = find.descendant(of: open, matching: find.text('План'));
      expect(t.element(open).palette, same(theme));
      final rect = t.getRect(open);
      final center = t.getCenter(toggle);
      expect(t.getSize(toggle).shortestSide, greaterThanOrEqualTo(48));

      // Sample blank space in the label, inside the ring and near its hit area.
      Future<List<int>> pixels() async {
        final layer =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final result = await t.runAsync(() async {
          final image = await layer.toImage();
          try {
            final bytes = (await image.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            return [
              for (final point in [
                rect.center,
                center,
                center + const Offset(21, 0),
              ])
                bytes.getUint32(
                  4 * (point.dy.floor() * image.width + point.dx.floor()),
                ),
            ];
          } finally {
            image.dispose();
          }
        });
        return result!;
      }

      Color? titleColor() =>
          DefaultTextStyle.of(t.element(label)).style
              .merge(t.widget<Text>(label).style)
              .color;

      final idle = await pixels();
      final before = titleColor();
      final mouse = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(rect.center);
      await t.pumpAndSettle();
      expect(await pixels(), idle, reason: 'Hover must not paint a rectangle');
      expect(titleColor(), accent);
      await mouse.moveTo(center);
      await t.pumpAndSettle();
      final overRing = await pixels();
      expect(overRing[1], isNot(idle[1]));
      expect(overRing[2], idle[2]);
      expect(titleColor(), before);
      await mouse.removePointer();
      await t.pumpAndSettle();

      for (final target in [open, toggle]) {
        final touch = await t.startGesture(t.getCenter(target));
        await t.pump(const Duration(milliseconds: 140));
        await t.pumpAndSettle();
        final pressed = await pixels();
        expect(pressed[0], idle[0]);
        expect(pressed[2], idle[2]);
        if (target == open) {
          expect(titleColor(), accent);
          expect(pressed[1], idle[1]);
        } else {
          expect(pressed[1], isNot(idle[1]));
          expect(titleColor(), before);
        }
        await touch.cancel();
        await t.pumpAndSettle();
        expect(await pixels(), idle);
        expect(titleColor(), before);
        expect(t.getRect(open), rect);
        expect(store.plansBetween(today, today).single.done, isFalse);
        expect(find.byType(BottomSheet), findsNothing);
      }
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
