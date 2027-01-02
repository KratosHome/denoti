import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/area_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final button = _key(id);
    await Scrollable.ensureVisible(element(button), alignment: .5);
    await pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget, reason: id);
    await tap(button);
    await pumpAndSettle();
  }

  Color fill(String id) {
    final container = widget<AnimatedContainer>(
      find.descendant(of: _key(id), matching: find.byType(AnimatedContainer)),
    );
    return (container.decoration! as BoxDecoration).color!;
  }
}

void _checkContrast(Color a, Color b) {
  final first = a.computeLuminance() + .05;
  final second = b.computeLuminance() + .05;
  expect(
    first > second ? first / second : second / first,
    greaterThanOrEqualTo(4.5),
    reason: '$a on $b',
  );
}

void main() {
  for (final theme in AppTheme.values) {
    testWidgets('${theme.name} uses the same scale for every rating picker', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk')
        ..setTrackerSettings(const TrackerSettings(cycle: true));
      addTearDown(store.close);
      await t.pumpWidget(Denoti(store: store, activePalette: theme));
      await t.pumpAndSettle();

      expect(t.element(_key('mood-1')).palette, same(theme));
      final idle = t.fill('mood-1');
      final colors = <Color>[];
      for (var score = 1; score <= 5; score++) {
        await t.choose('mood-$score');
        final color = t.fill('mood-$score');
        colors.add(color);
        final label = ratingLabel(StringsUk(), AreaScale.faces, score);
        expect(t.widget<Text>(find.text(label)).style!.color, color);
        for (final bg in [
          theme.background,
          theme.surface,
          theme.raised,
          theme.onAccent,
        ]) {
          _checkContrast(color, bg);
        }
        if (score > 1) expect(t.fill('mood-${score - 1}'), idle);
      }
      expect(colors.toSet(), hasLength(5));
      for (final bad in colors.take(2)) {
        expect(bad.r, greaterThan(bad.g));
      }
      for (final good in colors.skip(3)) {
        expect(good.g, greaterThan(good.r));
      }
      await t.choose('mood-5');
      expect(t.fill('mood-5'), idle);

      for (final area in ['work', 'sport']) {
        for (final (i, color) in colors.indexed) {
          final id = 'area-$area-rate-${i + 1}';
          await t.choose(id);
          expect(t.fill(id), color, reason: id);
        }
      }
      for (final (value, color) in [(1, colors.first), (2, colors.last)]) {
        final id = 'area-love-rate-$value';
        await t.choose(id);
        final label = find.descendant(
          of: _key(id),
          matching: find.byType(Text),
        );
        expect(t.widget<Text>(label).style!.color, color);
        _checkContrast(color, Color.alphaBlend(t.fill(id), theme.surface));
      }
      for (var i = 1; i <= 3; i++) {
        final id = 'feeling-$i';
        await t.choose(id);
        final button = t.widget<IconButton>(_key(id));
        expect(button.isSelected, isTrue);
        expect(
          button.style!.backgroundColor!.resolve({WidgetState.selected}),
          colors[i],
        );
      }

      await t.choose('area-work-expand');
      await t.choose('area-work-full-rate-2');
      expect(t.fill('area-work-full-rate-2'), colors[1]);
      expect(t.widget<Text>(find.text('2 / 5')).style!.color, colors[1]);
      await t.choose('area-work-apply');
      expect(t.fill('area-work-rate-2'), colors[1]);
      await t.choose('area-work-edit');
      await t.choose('preview-rate-3');
      expect(t.fill('preview-rate-3'), colors[2]);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
