import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/welcome_page.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart'
    show RenderParagraph, RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/holiday_examples.dart';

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
    ('iPhone mini', const Size(375, 812), 44.0, 34.0),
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
      if (size.width <= 402 || name == 'Mac') {
        final detail = find.text('${s.syncDetail}\n${s.syncPrivacy}');
        expect(s.syncDetail, contains(r'$5'));
        expect(s.syncPrivacy, contains('зашифровані зміни'));
        expect(s.syncPrivacy, contains('30 днів'));
        expect(detail.hitTestable(), findsOneWidget);
        expect(tester.getRect(detail).bottom, lessThan(button.top - 18));
      }
      expect(button.bottom, lessThanOrEqualTo(size.height - bottom + .1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Tourism artwork fades out on a physical pixel boundary', (
    t,
  ) async {
    addTearDown(t.view.reset);
    final store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
    final palette = holidayPalettes[Holiday.worldTourismDay]!;
    for (final ratio in [1.0, 2.0, 3.0]) {
      t.view.devicePixelRatio = ratio;
      t.view.physicalSize = const Size(390, 844) * ratio;
      t.view.padding = FakeViewPadding(top: 47 * ratio, bottom: 34 * ratio);
      await t.pumpWidget(Denoti.launch(store: store, activePalette: palette));
      await t.pumpAndSettle();
      final view = MediaQuery.of(t.element(find.byType(WelcomePage)));
      final art = find.image(WelcomePage.artwork(palette, view));
      final bottom = t.getRect(art).bottom * ratio;
      expect(bottom, closeTo(bottom.round(), .0001), reason: 'DPR $ratio');
    }
  });

  testWidgets('Arabic welcome keeps the sync disclosure above Start', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    t.view.padding = t.view.viewPadding = const FakeViewPadding(
      top: 47,
      bottom: 34,
    );
    addTearDown(t.view.reset);
    final store = JournalStore.memory()..setLanguage('ar');
    addTearDown(store.close);
    await t.pumpWidget(
      Denoti.launch(
        store: store,
        activePalette: holidayPalettes[Holiday.uaeUnion]!,
      ),
    );
    await t.pumpAndSettle();
    final s = Strings.of(t.element(find.byType(Scaffold)));
    final detail = find.text('${s.syncDetail}\n${s.syncPrivacy}');
    expect(
      t.getRect(detail).bottom,
      lessThan(t.getRect(find.byType(FilledButton)).top - 18),
    );
    expect(find.text(s.start).hitTestable(), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  for (final language in ['uk', 'ar']) {
    testWidgets('Day actions clear the portraits in $language', (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final store = JournalStore.memory()
        ..setLanguage(language)
        ..markStarted();
      addTearDown(store.close);
      final palette = holidayPalettes[Holiday.womensDay]!;
      for (final size in const [
        Size(390, 844),
        Size(320, 568),
        Size(1040, 780),
      ]) {
        t.view.physicalSize = size;
        await t.pumpWidget(Denoti(store: store, activePalette: palette));
        await t.pumpAndSettle();
        final art = t.getRect(find.image(AssetImage(palette.headerAsset)));
        final action = t.getRect(find.byKey(const ValueKey('day-theme')));
        // The last face reaches 90% of the original artwork's width.
        final gap = language == 'ar'
            ? art.left + art.width * .1 - action.right
            : action.left - (art.left + art.width * .9);
        expect(gap, greaterThanOrEqualTo(0), reason: '$size');
      }
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final holiday in [
    Holiday.uaeUnion,
    Holiday.turkeyChildren,
    Holiday.turkeyRepublic,
    Holiday.saintGeorge,
  ]) {
    testWidgets(
      'Arabic day preserves the orientation of ${holiday.name} artwork',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(390, 844);
        addTearDown(t.view.reset);
        final store = JournalStore.memory()
          ..setLanguage('ar')
          ..markStarted();
        addTearDown(store.close);
        final palette = holidayPalettes[holiday]!;
        await t.pumpWidget(Denoti(store: store, activePalette: palette));
        await t.pumpAndSettle();
        final flag = find.image(AssetImage(palette.headerAsset));
        expect(Directionality.of(t.element(flag)), TextDirection.rtl);
        expect(t.widget<Image>(flag).matchTextDirection, isFalse);
        expect(t.getCenter(flag).dx, lessThan(195));
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final (language, size, holiday) in [
    ('ar', const Size(780, 520), Holiday.canadaDay),
    ('en', const Size(900, 510), Holiday.usIndependence),
    ('uk', const Size(390, 844), Holiday.saintPatrick),
    ('uk', const Size(940, 650), Holiday.aprilFools),
    ('ar', const Size(780, 520), Holiday.internationalCatDay),
    ('uk', const Size(320, 568), Holiday.internationalDogDay),
    ('uk', const Size(390, 844), Holiday.worldTourismDay),
    ('ar', const Size(780, 520), Holiday.internationalCoffeeDay),
    ('uk', const Size(320, 568), Holiday.worldSmileDay),
    ('uk', const Size(940, 650), Holiday.internationalMusicDay),
    ('uk', const Size(390, 844), Holiday.worldAnimalDay),
    ('ar', const Size(780, 520), Holiday.worldKindnessDay),
    ('uk', const Size(320, 568), Holiday.internationalMensDay),
    ('uk', const Size(940, 650), Holiday.birthday),
    ('uk', const Size(320, 568), Holiday.internationalHappinessDay),
    ('ar', const Size(780, 520), Holiday.worldHealthDay),
    ('uk', const Size(390, 844), Holiday.earthDay),
    ('uk', const Size(940, 650), Holiday.worldBookDay),
    ('uk', const Size(390, 844), Holiday.mothersDay),
    ('uk', const Size(320, 568), Holiday.internationalFamilyDay),
    ('ar', const Size(780, 520), Holiday.worldOceansDay),
    ('uk', const Size(940, 650), Holiday.fathersDay),
    ('uk', const Size(390, 844), Holiday.internationalYogaDay),
    ('uk', const Size(320, 568), Holiday.internationalFriendshipDay),
    ('ar', const Size(780, 520), Holiday.internationalPeaceDay),
    ('uk', const Size(940, 650), Holiday.worldMentalHealthDay),
    ('uk', const Size(390, 844), Holiday.worldChildrensDay),
    ('uk', const Size(320, 568), Holiday.worldMeditationDay),
    ('ar', const Size(780, 520), Holiday.ukraineUnity),
    ('uk', const Size(940, 650), Holiday.ukraineTrinity),
    ('uk', const Size(320, 568), Holiday.ivanKupala),
    ('uk', const Size(390, 844), Holiday.ukraineStatehood),
    ('ar', const Size(780, 520), Holiday.ukraineFlag),
    ('uk', const Size(940, 650), Holiday.ukraineDefenders),
    ('uk', const Size(390, 844), Holiday.ukraineArmedForces),
  ]) {
    testWidgets('Denoti title contrasts with cropped ${holiday.name} artwork', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      addTearDown(t.view.reset);
      final store = JournalStore.memory()..setLanguage(language);
      addTearDown(store.close);
      final key = GlobalKey();
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: Denoti.launch(
            store: store,
            activePalette: holidayPalettes[holiday]!,
          ),
        ),
      );
      await t.pumpAndSettle();
      final label = find.byKey(const ValueKey('welcome-brand'));
      final context = t.element(label);
      final artwork = WelcomePage.artwork(
        context.palette,
        MediaQuery.of(context),
      );
      await t.runAsync(
        () => precacheImage(artwork, context, onError: (e, _) => throw e),
      );
      await t.pumpAndSettle();

      // Sample the artwork under the label without including the glyphs.
      final rect = t.getRect(label);
      final paragraph = t.renderObject<RenderParagraph>(label);
      final span = paragraph.text as TextSpan;
      final foreground = span.style!.color!.computeLuminance() + .05;
      paragraph.text = TextSpan(
        text: span.text,
        style: span.style!.copyWith(color: Colors.transparent),
      );
      await t.pump();
      final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final worst = await t.runAsync(() async {
        final image = await layer.toImage();
        try {
          final pixels = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          var minimum = 21.0;
          for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
            for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
              final rgb = pixels.getUint32(4 * (y * image.width + x)) >> 8;
              final background =
                  Color(0xff000000 | rgb).computeLuminance() + .05;
              final ratio = foreground / background;
              minimum = math.min(minimum, math.max(ratio, 1 / ratio));
            }
          }
          return minimum;
        } finally {
          image.dispose();
        }
      });
      expect(worst, greaterThanOrEqualTo(4.5));
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final MapEntry(key: holiday, value: example)
      in holidayExamples.entries) {
    testWidgets(
      'The installed ${holiday.name} portrait switches to its own day header',
      (t) async {
        JournalClock.debugNow = example.date;
        addTearDown(() => JournalClock.debugNow = null);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final phone = defaultTargetPlatform == TargetPlatform.iOS;
        t.view.physicalSize = phone
            ? const Size(390, 844)
            : const Size(940, 650);
        final store = JournalStore.memory()
          ..setLanguage('uk')
          ..setThemeKey('orbit')
          ..setHolidayCalendarRegion(example.region)
          ..setHolidayThemesEnabled(true)
          ..markStarted();
        if (holiday == Holiday.birthday) {
          store.setHolidayBirthday((
            month: example.date.month,
            day: example.date.day,
          ));
        }
        addTearDown(store.close);
        final palette = holidayPalettes[holiday]!;
        final portrait = find.image(
          ResizeImage(AssetImage(palette.welcomeAsset), width: 540),
        );
        final header = find.image(AssetImage(palette.headerAsset));
        await t.pumpWidget(Denoti.launch(store: store));
        await t.pumpAndSettle();
        expect(portrait, findsOneWidget);
        expect(header, findsNothing);
        expect(t.element(portrait).palette, same(palette));
        expect(
          Theme.of(t.element(portrait)).scaffoldBackgroundColor,
          palette.background,
        );
        await t.tap(find.text('Почати'));
        await t.pumpAndSettle();
        expect(portrait, findsNothing);
        expect(header, findsOneWidget);
        expect(t.element(find.byType(DayPage)).palette, same(palette));
        expect(store.themeKey, 'orbit');
        await t.pumpWidget(const SizedBox.shrink());
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  testWidgets(
    'First tap on the first welcome frame opens today exactly once',
    (t) async {
      final store = JournalStore.memory()
        ..setLanguage('uk')
        ..markStarted();
      addTearDown(store.close);
      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(402, 874)
          : const Size(940, 650);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(Denoti.launch(store: store));
      final start = find.text('Почати');
      if (start.evaluate().isEmpty) await t.pump();
      expect(start.hitTestable(), findsOneWidget);
      final day = find.byType(DayPage, skipOffstage: false);
      expect(day, findsNothing);

      await t.tap(start);
      await t.pump();
      expect(start, findsNothing);
      expect(day, findsOneWidget);
      final opened = t.element(day);
      final page = t.widget<DayPage>(day);
      expect(page.selected, page.today);
      await t.pumpAndSettle();
      expect(t.element(day), same(opened));
      expect(find.text('Мій день').hitTestable(), findsOneWidget);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets('The logo reuses one cache key across layouts and densities', (
    t,
  ) async {
    const icon = AssetImage('assets/icon.png');
    final key = await t.runAsync(
      () => ResizeImage(icon, width: 512).obtainKey(ImageConfiguration.empty),
    );
    await load(t, const Size(402, 874));
    for (final (size, ratio, width) in [
      (const Size(402, 874), 1.0, 44.0),
      (const Size(402, 874), 3.0, 44.0),
      (const Size(874, 402), 3.0, 52.0),
      (const Size(940, 650), 2.0, 52.0),
    ]) {
      t.view.devicePixelRatio = ratio;
      t.view.physicalSize = size * ratio;
      await t.pumpAndSettle();
      final target = find.image(ResizeImage(icon, width: 512));
      final logo = t.widget<Image>(target);
      final config = createLocalImageConfiguration(t.element(target));
      expect(await logo.image.obtainKey(config), key);
      expect(logo.width, width);
    }
  });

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

  testWidgets('Storage can start the journal after rotating on first launch', (
    t,
  ) async {
    await load(t, const Size(390, 844));
    final s = Strings.of(t.element(find.byType(Scaffold)));
    await t.ensureVisible(find.text(s.sync));
    await t.pumpAndSettle();
    await t.tap(find.text(s.sync));
    await t.pumpAndSettle();
    t.view.physicalSize = const Size(844, 390);
    t.view.padding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await t.pumpAndSettle();
    await t.tap(find.text(s.goJournal));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('tab-0')), findsOneWidget);
    expect(t.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final (size, side, keyboard) in [
    (const Size(667, 375), 0.0, 260.0),
    (const Size(844, 390), 47.0, 230.0),
  ]) {
    testWidgets(
      'Language search keeps its focus and results on rotation to $size',
      (t) async {
        await load(t, Size(size.height, size.width));
        await t.tap(find.byKey(const ValueKey('welcome-language')));
        await t.pumpAndSettle();
        final search = find.byType(TextField);
        await t.enterText(search, 'en');
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        t.view.physicalSize = size;
        t.view.padding = FakeViewPadding(left: side, right: side);
        t.view.viewPadding = FakeViewPadding(
          left: side,
          right: side,
          bottom: side == 0 ? 0 : 21,
        );
        t.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final input = t.widget<EditableText>(find.byType(EditableText));
        expect(input.focusNode.hasFocus, isTrue);
        expect(input.controller.text, 'en');
        final english = find.byKey(const ValueKey('language-en'));
        for (final item in [search, english]) {
          expect(item.hitTestable(), findsOneWidget);
          final box = t.getRect(item);
          expect(box.left, greaterThanOrEqualTo(side));
          expect(box.right, lessThanOrEqualTo(size.width - side));
          expect(box.bottom, lessThanOrEqualTo(size.height - keyboard));
        }
        await t.tap(english);
        t.view.resetViewInsets();
        t.view.padding = t.view.viewPadding;
        await t.pumpAndSettle();
        final s = Strings.of(t.element(find.byType(Scaffold).first));
        expect(s.localeName, 'en');
        expect(find.text(s.start).hitTestable(), findsOneWidget);
        expect(t.getSize(find.text('Denoti')).height, lessThanOrEqualTo(43));
        expect(t.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
