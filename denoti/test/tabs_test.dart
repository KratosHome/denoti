import 'dart:ui' show PointerDeviceKind;

import 'package:denoti/l10n/generated/strings_ar.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets(
      'Icon tabs keep centered targets, tooltips and selected semantics in $direction',
      (t) async {
        final rtl = direction == TextDirection.rtl;
        final s = rtl ? StringsAr() : StringsUk();
        final labels = [s.day, s.plans, s.notes, s.stats, s.apps, s.settings];
        var selected = 0;
        await t.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: direction,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: rtl ? 320 : 720,
                  child: StatefulBuilder(
                    builder: (context, update) => JournalTabs(
                      labels: labels,
                      selected: selected,
                      onSelect: (index) => update(() => selected = index),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        Finder tab(int index) =>
            find.byKey(ValueKey(JournalTabs.items[index].key));
        expect(find.byType(Text), findsNothing);
        expect(find.byType(Icon), findsNWidgets(labels.length));
        for (final (i, label) in labels.indexed) {
          final button = tab(i);
          final icon = find.descendant(
            of: button,
            matching: find.byIcon(JournalTabs.items[i].icon),
          );
          expect(
            (t.getCenter(icon) - t.getCenter(button)).distance,
            lessThan(.01),
          );
          expect(t.getSize(icon).width, greaterThanOrEqualTo(24));
          expect(t.getSize(button).shortestSide, greaterThanOrEqualTo(44));
          final tooltip = find.ancestor(
            of: button,
            matching: find.byType(Tooltip),
          );
          expect(t.widget<Tooltip>(tooltip).message, label);
          expect(
            t.getSemantics(button),
            isSemantics(
              label: label,
              isButton: true,
              hasTapAction: true,
              isSelected: i == selected,
            ),
          );
        }
        expect(t.getCenter(tab(0)).dx > t.getCenter(tab(5)).dx, rtl);
        await t.tap(tab(4));
        await t.pumpAndSettle();
        expect(selected, 4);
        expect(t.getSemantics(tab(4)), isSemantics(isSelected: true));
        await t.tap(tab(2));
        await t.pumpAndSettle();
        expect(selected, 2);
        expect(t.getSemantics(tab(0)), isSemantics(isSelected: false));
        expect(t.getSemantics(tab(2)), isSemantics(isSelected: true));
        expect(find.byType(Text), findsNothing);

        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer();
        await mouse.moveTo(t.getCenter(tab(5)));
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        expect(find.text(s.settings, findRichText: true), findsOneWidget);
        await mouse.removePointer();
        await t.pumpAndSettle();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}
