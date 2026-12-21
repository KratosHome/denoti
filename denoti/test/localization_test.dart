import 'dart:convert';
import 'dart:io';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/languages.dart';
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
  test('No missing or empty strings in any supported language', () {
    Map<String, String> source(String code) {
      final arb = jsonDecode(
        File('lib/l10n/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(arb['@@locale'], code);
      return {
        for (final entry in arb.entries)
          if (!entry.key.startsWith('@')) entry.key: entry.value as String,
      };
    }

    final placeholder = RegExp(r'\{\w+\}');
    List<String> parameters(String message) =>
        placeholder.allMatches(message).map((m) => m[0]!).toList()..sort();

    final reference = source('en');
    expect(
      Strings.supportedLocales.map((l) => l.languageCode).toSet(),
      languageNames.keys.toSet(),
    );
    for (final code in languageNames.keys) {
      final translated = source(code);
      expect(translated.keys.toSet(), reference.keys.toSet(), reason: code);
      for (final key in translated.keys) {
        final text = translated[key]!;
        expect(text.trim().isNotEmpty, isTrue, reason: '$code.$key');
        expect(
          parameters(text),
          parameters(reference[key]!),
          reason: '$code.$key',
        );
      }
    }
  });

  for (final code in languageNames.keys) {
    testWidgets('Welcome, Day, Plans, Notes, Stats, Apps, Settings in $code', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 712);
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          expect(call.method, 'androidUsage');
          return {'enabled': false, 'apps': []};
        },
      );
      final store = JournalStore.memory()
        ..setLanguage(code)
        ..saveDay(
          DateTime.now(),
          (mood: 5, note: 'Мій запис'),
          const {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              rating: 4,
              walk: true,
              duration: 45,
              note: 'Тренування',
            ),
            'love': AreaEntry(scale: AreaScale.hearts, rating: 2),
          },
        );
      addTearDown(store.close);
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold).first);
      final s = Strings.of(context);
      expect(s.localeName, code);
      expect(
        Directionality.of(context),
        code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(find.text(s.welcomeTitle), findsOneWidget);
      expect(find.text(s.welcomeJournal), findsOneWidget);
      expect(find.text(s.welcomePlans), findsOneWidget);
      expect(find.text(s.welcomeStats), findsOneWidget);
      expect(find.text(s.start).hitTestable(), findsOneWidget);
      await tester.tap(find.text(s.start));
      await tester.pumpAndSettle();
      expect(find.text(s.myDay), findsOneWidget);
      for (final i in [1, 2, 3, 'apps', 4]) {
        await tester.tap(find.byKey(ValueKey('tab-$i')));
        await tester.pumpAndSettle();
        Future<void> tap(String id) async {
          final target = find.byKey(ValueKey(id));
          if (target.hitTestable().evaluate().isEmpty) {
            await Scrollable.ensureVisible(
              tester.element(target),
              alignment: .5,
            );
            await tester.pumpAndSettle();
          }
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        if (i == 1) {
          expect(find.text(s.planEmpty), findsOneWidget);
          await tap('plan-add');
          expect(find.text(s.planNew), findsOneWidget);
          await tap('plan-weekly');
          expect(find.byKey(const ValueKey('plan-weekday-7')), findsOneWidget);
          await tap('plan-repeat-row');
          await tap('repeat-custom');
          expect(find.text(s.repeatCustom), findsOneWidget);
          await tap('repeat-unit-month');
          await tap('repeat-by-weekday');
          await tap('repeat-ordinal--1');
          await tap('repeat-ordinal-done');
          await tap('repeat-end');
          await tap('repeat-end-count');
          await tap('repeat-end-done');
          await tap('repeat-apply');
          expect(find.text(s.planNew), findsOneWidget);
          await tap('plan-back');
          await tap('plans-alarms');
          expect(find.text(s.alarmEmpty), findsOneWidget);
          await tap('alarm-add');
          expect(find.text(s.alarmNew), findsOneWidget);
          expect(find.byKey(const ValueKey('alarm-title')), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
        if (i == 2) {
          expect(find.byKey(const ValueKey('note-create')), findsOneWidget);
          expect(
            tester.getSemantics(find.byKey(const ValueKey('tab-2'))),
            isSemantics(label: s.notes, isButton: true, isSelected: true),
          );
        }
        if (i == 'apps') {
          expect(find.text(s.appTimeTitle), findsOneWidget);
          expect(find.text(s.appTimeAndroidConsent), findsOneWidget);
          expect(find.text(s.appTimeAndroidSettings), findsOneWidget);
          await tap('app-time-week');
          await tap('app-time-month');
        }
        if (i == 3) {
          await tap('stats-period');
          await tap('stats-period-year');
          expect(find.text(s.year), findsOneWidget);
          await tap('stats-calendar');
          await tap('calendar-filter');
          await tap('calendar-filter-love');
          expect(
            find.byKey(const ValueKey('calendar-mode-hearts')),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
      }
      expect(find.text(s.language), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets(
    'A manual language overrides the system, auto mode follows it again',
    (tester) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      tester.platformDispatcher.localesTestValue = const [
        Locale('xx'),
        Locale('de', 'DE'),
      ];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      expect(find.text('Loslegen'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('welcome-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-uk')));
      await tester.pumpAndSettle();
      expect(find.text('Почати'), findsOneWidget);
      expect(store.language, 'uk');
      await tester.tap(find.byKey(const ValueKey('welcome-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-')));
      await tester.pumpAndSettle();
      expect(store.language, isNull);
      expect(find.text('Loslegen'), findsOneWidget);
    },
  );
}
