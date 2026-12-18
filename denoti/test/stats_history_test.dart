import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  testWidgets('Mac statistics show the saved diary after reopening the app', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final directory = Directory.systemTemp.createTempSync('denoti_history_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final today = DateUtils.dateOnly(DateTime.now());
    final previous = DateTime(today.year, today.month, 0);
    final initial = JournalStore.open(directory);
    try {
      initial
        ..setLanguage('uk')
        ..markStarted()
        ..save(today, (mood: 5, note: 'Власний запис'));
      for (var d = 1; d <= previous.day; d++) {
        initial.saveDay(
          DateTime(previous.year, previous.month, d),
          (mood: 4, note: 'День $d'),
          const {'work': AreaEntry(scale: AreaScale.points, rating: 3)},
        );
      }
    } finally {
      initial.close();
    }
    final store = JournalStore.open(directory);
    addTearDown(store.close);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();

    Future<void> tap(String id) async {
      final control = _key(id);
      await Scrollable.ensureVisible(tester.element(control), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(control);
      await tester.pumpAndSettle();
    }

    await tap('tab-4');
    expect(_key('settings-demo'), findsNothing);
    await tap('tab-3');
    expect(find.text('Власний запис'), findsOneWidget);
    await tap('stats-calendar');
    expect(_key('calendar-edit'), findsOneWidget);
    await tap('calendar-previous');
    for (var d = 1; d <= previous.day; d++) {
      final iso = DateTime(
        previous.year,
        previous.month,
        d,
      ).toIso8601String().split('T').first;
      expect(_key('calendar-mark-$iso'), findsOneWidget);
    }
    expect(find.text('День ${previous.day}'), findsOneWidget);
    expect(_key('calendar-area-work'), findsOneWidget);
    await tap('calendar-next');
    expect(find.text('Власний запис'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Phone settings have no demo entry point', (tester) async {
    final store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    await tester.tap(_key('tab-4'));
    await tester.pumpAndSettle();
    expect(_key('settings-demo'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
