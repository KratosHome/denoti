import 'dart:ui' as ui;

import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:denoti/ui/theme_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/holiday_examples.dart';

// A temporary theme has artwork and colors but no key that can be persisted.
final _temporary = AppPalette(
  headerAsset: 'assets/holidays/test_header.webp',
  welcomeAsset: 'assets/holidays/test_welcome.webp',
  dateRadius: 12,
  radius: 17,
  titleFont: 'Lora',
  light: true,
  background: AppTheme.porcelain.background,
  surface: AppTheme.porcelain.surface,
  raised: AppTheme.porcelain.raised,
  field: AppTheme.porcelain.field,
  border: AppTheme.porcelain.border,
  text: AppTheme.porcelain.text,
  muted: AppTheme.porcelain.muted,
  accent: const Color(0xff6043ab),
  onAccent: AppTheme.porcelain.onAccent,
  softAccent: AppTheme.porcelain.softAccent,
  red: AppTheme.porcelain.red,
  coral: AppTheme.porcelain.coral,
  green: AppTheme.porcelain.green,
  mint: AppTheme.porcelain.mint,
  blue: AppTheme.porcelain.blue,
  gold: AppTheme.porcelain.gold,
  pink: AppTheme.porcelain.pink,
  danger: AppTheme.porcelain.danger,
  sky: AppTheme.porcelain.sky,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  test(
    'Each installed palette ships distinct portrait and landscape artwork',
    () async {
      expect(holidayPalettes.keys, unorderedEquals(Holiday.values));
      expect(holidayExamples.keys, unorderedEquals(holidayPalettes.keys));
      expect(holidayPalettes[Holiday.newYear], same(AppTheme.shchedryk));
      expect(AppTheme.standard, isNot(contains(AppTheme.shchedryk)));
      final all = <String>{};
      final portraitsTwoByThree = {
        holidayPalettes[Holiday.uaeUnion]!,
        holidayPalettes[Holiday.shamElNessim]!,
        holidayPalettes[Holiday.turkeyChildren]!,
        holidayPalettes[Holiday.turkeyRepublic]!,
        holidayPalettes[Holiday.saintDavid]!,
        holidayPalettes[Holiday.saintGeorge]!,
        holidayPalettes[Holiday.womensDay]!,
        holidayPalettes[Holiday.labourDay]!,
      };
      final headerHeights = {
        holidayPalettes[Holiday.greeneryDay]!: 511,
        holidayPalettes[Holiday.childrensDay]!: 511,
        holidayPalettes[Holiday.marineDay]!: 511,
        holidayPalettes[Holiday.mountainDay]!: 512,
        holidayPalettes[Holiday.hangulDay]!: 512,
        holidayPalettes[Holiday.tetTrungThu]!: 512,
        holidayPalettes[Holiday.vietnamIndependence]!: 511,
        holidayPalettes[Holiday.loyKrathong]!: 511,
        holidayPalettes[Holiday.indiaRepublic]!: 512,
        holidayPalettes[Holiday.indiaIndependence]!: 511,
        holidayPalettes[Holiday.durgaPuja]!: 511,
        holidayPalettes[Holiday.bengaliNewYear]!: 512,
        holidayPalettes[Holiday.nyepi]!: 511,
        holidayPalettes[Holiday.waisak]!: 511,
        holidayPalettes[Holiday.indonesiaIndependence]!: 511,
        holidayPalettes[Holiday.bangladeshIndependence]!: 511,
      };
      for (final theme in [...AppTheme.standard, ...holidayPalettes.values]) {
        for (final path in [theme.welcomeAsset, theme.headerAsset]) {
          expect(all.add(path), isTrue, reason: path);
          final asset = await rootBundle.load(path);
          final buffer = await ui.ImmutableBuffer.fromUint8List(
            Uint8List.sublistView(asset),
          );
          final image = await ui.ImageDescriptor.encoded(buffer);
          try {
            if (path == theme.welcomeAsset) {
              expect(
                (image.width, image.height),
                (portraitsTwoByThree.contains(theme) ? 1280 : 1343, 1920),
                reason: path,
              );
            } else if (theme is AppTheme) {
              expect(
                (image.width, image.height),
                (887, theme == AppTheme.shchedryk ? 350 : 351),
              );
            } else {
              expect(image.width, 1310, reason: path);
              expect(
                image.height,
                headerHeights[theme] ?? inInclusiveRange(513, 517),
                reason: path,
              );
            }
          } finally {
            image.dispose();
            buffer.dispose();
          }
        }
      }
    },
  );

  testWidgets(
    'Launch selects one illustration for the actual panel and pixel density',
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final store = JournalStore.memory()..setLanguage('uk');
      addTearDown(store.close);
      for (final theme in AppTheme.standard) {
        store.setThemeKey(theme.name);
        t.view.physicalSize = const Size(940, 650);
        await t.pumpWidget(Denoti(store: store));
        await t.pumpAndSettle();
        final portrait = AssetImage(theme.welcomeAsset);
        final header = AssetImage(theme.headerAsset);
        expect(find.image(ResizeImage(portrait, width: 540)), findsOneWidget);
        expect(find.image(header), findsNothing);
        t.view.devicePixelRatio = 2;
        t.view.physicalSize = const Size(2560, 1800);
        await t.pumpAndSettle();
        expect(find.image(portrait), findsOneWidget);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(390, 844);
        await t.pumpAndSettle();
        expect(find.image(ResizeImage(portrait, width: 540)), findsOneWidget);
        expect(find.image(header), findsNothing);
        t.view.devicePixelRatio = 3;
        t.view.physicalSize = const Size(1206, 2622);
        t.view.padding = t.view.viewPadding = const FakeViewPadding(
          top: 186,
          bottom: 102,
        );
        await t.pumpAndSettle();
        final scene = find.image(ResizeImage(portrait, width: 1080));
        expect(scene, findsOneWidget);
        final focus = t.getCenter(scene);
        for (final label in ['welcome-language', 'welcome-brand']) {
          final control = find.byKey(ValueKey(label));
          expect(control.hitTestable(), findsOneWidget);
          expect(t.getRect(control).right, lessThan(focus.dx - 34));
        }
        t.view.resetPadding();
        t.view.resetViewPadding();
        t.view.devicePixelRatio = 1;
        expect(find.text('Почати').hitTestable(), findsOneWidget);
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Missing artwork leaves a usable welcome page and keeps the stored theme',
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final store = JournalStore.memory()
        ..setLanguage('uk')
        ..setThemeKey('matcha');
      addTearDown(store.close);
      for (final size in [const Size(940, 650), const Size(390, 844)]) {
        t.view.physicalSize = size;
        await t.pumpWidget(Denoti(store: store, activePalette: _temporary));
        await t.pumpAndSettle();
        final art = t
            .widgetList<Image>(find.byType(Image))
            .firstWhere((i) => i.errorBuilder != null);
        await t.runAsync(
          () => precacheImage(
            art.image,
            t.element(find.byType(Scaffold)),
            onError: (_, _) {},
          ),
        );
        await t.pumpAndSettle();
        expect(
          t
              .widgetList<ColoredBox>(find.byType(ColoredBox))
              .any((w) => w.color == _temporary.sky),
          isTrue,
        );
        expect(find.text('Почати').hitTestable(), findsOneWidget);
        expect(
          find.byKey(const ValueKey('welcome-language')).hitTestable(),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      }
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      expect(t.element(find.byType(Scaffold)).palette, AppTheme.matcha);
      expect(store.themeKey, 'matcha');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'An open picker tracks the saved theme beneath a temporary palette',
    (t) async {
      final active = ValueNotifier<AppPalette?>(null);
      final selected = ValueNotifier(AppTheme.orbit);
      addTearDown(active.dispose);
      addTearDown(selected.dispose);
      final saved = <AppTheme>[];

      await t.pumpWidget(
        ListenableBuilder(
          listenable: Listenable.merge([active, selected]),
          builder: (context, child) => ThemeScope(
            selected: selected.value,
            activePalette: active.value,
            onChange: saved.add,
            child: child!,
          ),
          child: Builder(
            builder: (context) => MaterialApp(
              locale: const Locale('uk'),
              supportedLocales: Strings.supportedLocales,
              localizationsDelegates: Strings.localizationsDelegates,
              theme: context.palette.material,
              themeAnimationDuration: Duration.zero,
              home: Scaffold(
                body: Builder(
                  builder: (context) => Column(
                    children: [
                      const TextField(),
                      TextButton(
                        onPressed: () => showThemePicker(context),
                        child: const Text('Open'),
                      ),
                      JournalTabs(
                        selected: 0,
                        labels: [
                          for (final item in JournalTabs.items) item.key,
                        ],
                        onSelect: (_) {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Моя чернетка');
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();

      void check(AppTheme base, AppPalette visible) {
        final context = t.element(find.byKey(const ValueKey('theme-picker')));
        expect(context.selectedTheme, base);
        expect(context.palette, visible);
        expect(Theme.of(context).colorScheme.primary, visible.accent);
        expect(
          t.widget<Icon>(find.byIcon(JournalTabs.items.first.icon)).color,
          visible.accent,
        );
        expect(
          t
              .widget<Text>(find.text(Strings.of(context).themeTitle))
              .style
              ?.color,
          visible.text,
        );
        expect(
          find.descendant(
            of: find.byKey(ValueKey('theme-${base.name}')),
            matching: find.byIcon(Icons.check_rounded),
          ),
          findsOneWidget,
        );
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        expect(saved, isEmpty);
      }

      check(AppTheme.orbit, AppTheme.orbit);
      active.value = _temporary;
      await t.pumpAndSettle();
      check(AppTheme.orbit, _temporary);
      selected.value = AppTheme.matcha;
      await t.pumpAndSettle();
      check(AppTheme.matcha, _temporary);
      active.value = null;
      await t.pumpAndSettle();
      check(AppTheme.matcha, AppTheme.matcha);
      await t.tap(find.byKey(const ValueKey('theme-close')));
      await t.pumpAndSettle();
      expect(find.text('Моя чернетка'), findsOneWidget);
      expect(saved, isEmpty);
    },
  );
}
