import 'dart:io';
import 'dart:ui' as ui;

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/holiday_themes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:denoti/ui/theme_picker.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';
import 'support/theme_day_scenes.dart';
import 'support/theme_editor_scenes.dart';
import 'support/theme_entry_scenes.dart';
import 'support/theme_gallery.dart';
import 'support/theme_note_scenes.dart';
import 'support/theme_plan_scenes.dart';
import 'support/theme_settings_scenes.dart';
import 'support/theme_stats_health_scenes.dart';
import 'support/theme_system_scenes.dart';
import 'support/theme_usage_scenes.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mode = Platform.environment['DENOTI_THEME_GALLERY'];
  if (mode == null) {
    test(
      'Saved gallery covers every base theme and both platform layouts',
      ThemeGallery.checkBaseline,
    );
    return;
  }

  final holidays = mode == 'holidays';
  final uk = lookupStrings(const Locale('uk'));
  final choices = <String, ({AppPalette palette, String title})>{
    if (holidays)
      for (final MapEntry(key: holiday, value: palette)
          in holidayPalettes.entries)
        holiday.name: (palette: palette, title: holiday.label(uk))
    else
      for (final theme in AppTheme.standard)
        theme.name: (palette: theme, title: theme.label(uk)),
  };
  final gallery = ThemeGallery(
    mode,
    choices.map((key, value) => MapEntry(key, value.title)),
  );
  setUpAll(() async {
    await AuditFixture.loadFont();
    // flutter_tester substitutes square glyphs for the editor's list markers.
    if (Platform.isMacOS) {
      final menlo = File('/System/Library/Fonts/Menlo.ttc');
      if (await menlo.exists()) {
        await (FontLoader(
          'Menlo',
        )..addFont(menlo.readAsBytes().then(ByteData.sublistView))).load();
      }
    }
    for (final (name, file) in [
      ('Lora', 'assets/Lora.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(name)..addFont(rootBundle.load(file))).load();
    }
  });

  for (final MapEntry(key: name, value: choice) in choices.entries) {
    final palette = choice.palette;
    final theme = holidays ? AppTheme.orbit : palette as AppTheme;
    for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
      testWidgets(
        '$name ${platform.name} visual references',
        (t) async {
          JournalClock.debugNow = DateTime(2026, 12, 25, 9, 41);
          addTearDown(() => JournalClock.debugNow = null);
          final phone = platform == TargetPlatform.iOS;
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = phone
              ? const Size(390, 844)
              : const Size(940, 650);
          if (phone) {
            t.view.padding = t.view.viewPadding = const FakeViewPadding(
              top: 47,
              bottom: 34,
            );
          }
          addTearDown(t.view.reset);
          final frame = GlobalKey();
          BuildContext context() => t.element(find.byType(Navigator).first);
          Future<void> mount(JournalStore store) async {
            await t.pumpWidget(
              RepaintBoundary(
                key: frame,
                // Compare the same journal date without saving a holiday ID
                // as a base theme or waiting for that holiday's actual date.
                child: holidays
                    ? Denoti(store: store, activePalette: palette)
                    : Denoti(store: store, holidays: const HolidayThemes()),
              ),
            );
            await t.pumpAndSettle();
          }

          Future<void> tap(Finder target) async {
            await Scrollable.ensureVisible(t.element(target), alignment: .5);
            await t.pumpAndSettle();
            await t.tap(target);
            await t.pumpAndSettle();
          }

          Future<void> capture(String id, String state) async {
            await t.pump();
            expect(context().palette, palette, reason: id);
            expect(context().selectedTheme, theme, reason: id);
            final material = Theme.of(context());
            expect(
              material.scaffoldBackgroundColor,
              palette.background,
              reason: id,
            );
            expect(material.colorScheme.primary, palette.accent, reason: id);
            expect(material.colorScheme.surface, palette.surface, reason: id);
            expect(material.colorScheme.onSurface, palette.text, reason: id);
            for (final picker in t.widgetList<CalendarDatePicker>(
              find.byType(CalendarDatePicker),
            )) {
              expect(
                picker.currentDate,
                AuditFixture.day,
                reason: '$id / $state',
              );
            }
            // The full catalogue exceeds the image cache. Wait for the
            // mounted artwork, including the picker cards painted by Ink.
            final providers = {
              for (final image in t.widgetList<Image>(find.byType(Image)))
                image.image,
              for (final ink in t.widgetList<Ink>(find.byType(Ink)))
                if (ink.decoration case BoxDecoration(
                  image: DecorationImage(:final image),
                ))
                  image,
            };
            final ready = await t.runAsync(() async {
              await Future.wait([
                for (final provider in providers)
                  precacheImage(
                    provider,
                    context(),
                    onError: (e, _) => throw e,
                  ),
              ]);
              return true;
            });
            expect(ready, isTrue);
            await t.pump();
            final layer =
                frame.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final png = await t.runAsync(() async {
              final image = await layer.toImage();
              try {
                final data = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                return data!.buffer.asUint8List();
              } finally {
                image.dispose();
              }
            });
            await gallery.add(platform, name, id, state, png!);
          }

          final fresh = JournalStore.memory()
            ..setLanguage('uk')
            ..setThemeKey(theme.name);
          addTearDown(fresh.close);
          await mount(fresh);
          final strings = Strings.of(context());
          for (final item in [
            _key('welcome-language'),
            _key('welcome-brand'),
            find.text(strings.start),
          ]) {
            expect(item.hitTestable(), findsOneWidget);
          }
          await capture('welcome', 'first-launch');
          await tap(_key('welcome-language'));
          await capture('language', 'from-welcome');
          await tap(_key('language-uk'));
          await tap(find.text(strings.sync));
          await capture('storage', 'from-welcome');
          await tap(find.text(strings.goJournal));
          await capture('day', 'empty');
          await t.pumpWidget(const SizedBox.shrink());

          if (!phone) t.view.physicalSize = const Size(1040, 780);
          final profile = AuditFixture();
          profile.store.setThemeKey(theme.name);
          await mount(profile.store);
          expect(
            t.widget<DayPage>(find.byType(DayPage)).selected,
            AuditFixture.day,
          );
          expect(_key('day-actions'), findsOneWidget);
          await capture('day', 'entry');
          await tap(_key('day-theme'));
          await capture('theme-picker', 'from-day');
          await tap(_key('theme-tab-holidays'));
          await capture('theme-picker', 'holidays');
          if (holidays) {
            await tap(_key('holiday-birthday'));
            await capture('theme-picker', 'birthday');
            await tap(_key('birthday-month'));
            await capture('theme-picker', 'birthday-month');
            await t.binding.handlePopRoute();
            await t.pumpAndSettle();
            await tap(_key('theme-back'));
            await tap(_key('holiday-calendar'));
            await capture('theme-picker', 'regions');
            await tap(_key('holiday-region-UA'));
            await tap(_key('holiday-browse'));
            await capture('theme-picker', 'catalog');
            await tap(_key('holiday-preview-$name'));
            expect(HolidayControls.maybeOf(context())?.preview?.name, name);
            await capture('day', 'holiday-preview');
            await tap(_key('holiday-end-preview'));
            expect(profile.store.themeKey, theme.name);
          } else {
            await tap(_key('theme-close'));
          }
          for (final (tab, id, index) in [
            ('1', 'plans', 1),
            ('2', 'notes', 2),
            ('3', 'stats', 3),
            ('apps', 'apps', 4),
            ('4', 'settings', 5),
          ]) {
            await tap(_key('tab-$tab'));
            expect(
              t.widget<JournalTabs>(find.byType(JournalTabs)).selected,
              index,
            );
            await capture(id, 'overview');
          }
          await tap(_key('settings-theme'));
          await capture('theme-picker', 'from-settings');
          await tap(_key('theme-close'));
          await captureSettingsScenes(t, capture);
          await t.pumpWidget(const SizedBox.shrink());
          await mount(AuditFixture().store..setThemeKey(theme.name));
          await captureEditorScenes(t, capture);
          await t.pumpWidget(const SizedBox.shrink());
          for (final run in [
            captureDayScenes,
            capturePlanScenes,
            captureNoteScenes,
            captureUsageScenes,
            captureStatsHealthScenes,
          ]) {
            final store = AuditFixture().store..setThemeKey(theme.name);
            await mount(store);
            await run(t, store, capture);
            await t.pumpWidget(const SizedBox.shrink());
          }
          await captureSystemScenes(
            t,
            theme,
            mount,
            capture,
            includeLoading: holidays,
          );
          if (!phone) t.view.physicalSize = const Size(940, 650);
          await captureEntryScenes(t, theme, mount, capture);
          gallery.finish(platform, name);
        },
        variant: TargetPlatformVariant.only(platform),
        timeout: const Timeout(Duration(minutes: 4)),
      );
    }
  }
  tearDownAll(gallery.verify);
}
