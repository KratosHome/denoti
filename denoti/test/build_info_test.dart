import 'dart:io';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/main.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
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

  testWidgets('Arabic keeps the build number in reading order in Settings', (
    t,
  ) async {
    final store = JournalStore.memory()..setLanguage('ar');
    addTearDown(store.close);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti.launch(store: store));
    await t.pumpAndSettle();
    expect(find.textContaining(buildVersion), findsNothing);
    await t.tap(find.byType(FilledButton));
    await t.pumpAndSettle();
    expect(find.textContaining(buildVersion), findsNothing);
    await t.tap(_key('tab-4'));
    await t.pumpAndSettle();
    final label = _key('settings-build');
    await t.ensureVisible(label);
    await t.pumpAndSettle();
    expect(Directionality.of(t.element(label)), TextDirection.rtl);
    final paragraph = t.renderObject<RenderParagraph>(label);
    final start = paragraph.text.toPlainText().indexOf(buildVersion);
    expect(start, greaterThanOrEqualTo(0));
    double left(int offset) => paragraph
        .getBoxesForSelection(
          TextSelection(baseOffset: offset, extentOffset: offset + 1),
        )
        .single
        .left;
    expect(left(start), lessThan(left(start + buildVersion.length - 1)));
    await t.pumpWidget(const SizedBox.shrink());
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

  testWidgets('Only Settings shows the build on narrow and wide screens', (
    t,
  ) async {
    await launch(t);
    await t.enterText(_key('day-note'), 'Чернетка дня');
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in [const Size(320, 568), const Size(940, 650)]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      expect(find.textContaining(buildVersion), findsNothing);
      await t.tap(_key('tab-4'));
      await t.pumpAndSettle();
      final label = find.text('Збірка $buildVersion');
      await t.ensureVisible(label);
      await t.pumpAndSettle();
      expect(label.hitTestable(), findsOneWidget);
      expect(t.getRect(label).right, lessThanOrEqualTo(size.width));
      expect(
        t.getBottomLeft(label).dy,
        lessThan(t.getTopLeft(_key('tab-4')).dy),
      );
      expect(
        t.getTopLeft(label).dy,
        greaterThan(t.getBottomLeft(_key('settings-analytics')).dy),
      );
      await t.tap(_key('tab-0'));
      await t.pumpAndSettle();
      expect(find.text('Чернетка дня'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });

  for (final size in [const Size(390, 844), const Size(940, 650)]) {
    testWidgets('Launch shows intro and restores the inline timer on $size', (
      t,
    ) async {
      final store = JournalStore.memory()..setLanguage('uk');
      addTearDown(store.close);
      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final day = DateUtils.dateOnly(DateTime.now());
      final target = WorkTarget.area('work', day);
      final toggle = _key('work-toggle-${target.key}');
      final readout = _key('work-status-${target.key}');
      WorkTimer? previous;
      for (var i = 0; i < 3; i++) {
        await t.pumpWidget(Denoti.launch(store: store));
        await t.pumpAndSettle();
        expect(_key('welcome-brand').hitTestable(), findsOneWidget);
        expect(find.textContaining(buildVersion), findsNothing);
        expect(_key('day-theme'), findsNothing);
        expect(store.started, i != 0);
        await t.tap(find.text('Почати'));
        await t.pumpAndSettle();
        expect(_key('welcome-brand'), findsNothing);
        expect(_key('day-theme').hitTestable(), findsOneWidget);
        expect(find.textContaining(buildVersion), findsNothing);
        await Scrollable.ensureVisible(t.element(toggle), alignment: .5);
        await t.pumpAndSettle();
        expect(toggle.hitTestable(), findsOneWidget);
        expect(_key('work-timer-${target.key}').hitTestable(), findsOneWidget);
        expect(readout, findsOneWidget);
        if (previous == null) {
          expect(
            find.descendant(
              of: readout,
              matching: find.text('00:00:00'),
              matchRoot: true,
            ),
            findsOneWidget,
          );
        } else {
          final restored = store.workTimer(target)!;
          final now = DateTime.now();
          expect(restored.startedAt, previous.startedAt);
          expect(restored.elapsed(now), previous.elapsed(now));
        }
        // Start, pause after the first relaunch, resume after the second.
        await t.tap(toggle);
        await t.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(Dialog), findsNothing);
        previous = store.workTimer(target)!;
        expect(previous.runningAt(DateTime.now()), i != 1);
        await t.tap(_key('tab-1'));
        await t.pumpAndSettle();
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await t.pump();
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pumpAndSettle();
        expect(_key('plan-add'), findsOneWidget);
        expect(_key('welcome-brand'), findsNothing);
        await t.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets(
    'Hot reload and direct journal entry open today, resuming keeps the tab',
    (t) async {
      final store = await launch(t);
      await t.tap(_key('day-1'));
      await t.pumpAndSettle();
      await t.tap(_key('tab-2'));
      await t.pumpAndSettle();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(_key('day-theme'), findsNothing);

      await hotReload(t);
      expect(_key('day-theme').hitTestable(), findsOneWidget);
      final day = t.widget<DayPage>(find.byType(DayPage));
      expect(day.selected, day.today);

      await t.tap(_key('tab-1'));
      await t.pumpAndSettle();
      expect(_key('day-theme'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      expect(_key('day-theme').hitTestable(), findsOneWidget);
    },
  );

  testWidgets('Hot reload leaves an unfinished editor in place', (t) async {
    await launch(t);
    await t.tap(_key('tab-1'));
    await t.pumpAndSettle();
    await t.tap(_key('plan-add'));
    await t.pumpAndSettle();
    await t.enterText(_key('plan-title'), 'Підготувати звіт');
    await hotReload(t);
    expect(find.text('Підготувати звіт'), findsOneWidget);
    expect(_key('day-theme'), findsNothing);
  });
}
