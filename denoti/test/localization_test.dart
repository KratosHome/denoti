import 'dart:convert';
import 'dart:io';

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
    Map<String, dynamic> source(String code) =>
        jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
            as Map<String, dynamic>;
    final reference = source('en');
    expect(
      Strings.supportedLocales.map((l) => l.languageCode).toSet(),
      languageNames.keys.toSet(),
    );
    for (final code in languageNames.keys) {
      final translated = source(code);
      expect(translated.keys.toSet(), reference.keys.toSet(), reason: code);
      expect(translated['@@locale'], code);
      for (final text in translated.values) {
        expect((text as String).trim().isNotEmpty, isTrue, reason: code);
      }
    }
  });

  for (final code in languageNames.keys) {
    testWidgets('Welcome, Day, Calendar, Stats, Settings in $code', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 712);
      addTearDown(tester.view.reset);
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
      await tester.ensureVisible(find.text(s.start));
      await tester.tap(find.text(s.start));
      await tester.pumpAndSettle();
      expect(find.text(s.myDay), findsOneWidget);
      for (int i = 1; i < 4; i++) {
        await tester.tap(find.byKey(ValueKey('tab-$i')));
        await tester.pumpAndSettle();
        if (i == 1 || i == 2) {
          final calendar = i == 1;
          await tester.tap(
            find.byKey(ValueKey(calendar ? 'calendar-filter' : 'stats-period')),
          );
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(
              ValueKey(calendar ? 'calendar-filter-love' : 'stats-period-year'),
            ),
          );
          await tester.pumpAndSettle();
          if (calendar) {
            expect(
              find.byKey(const ValueKey('calendar-mode-hearts')),
              findsOneWidget,
            );
          } else {
            expect(find.text(s.year), findsOneWidget);
          }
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
