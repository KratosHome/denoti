import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/day_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('The time changes at the minute boundary and on resume', (
    t,
  ) async {
    var now = DateTime(2026, 12, 25, 8, 59, 59, 500);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: DayClock(
          date: '25 грудня',
          style: const TextStyle(),
          now: () => now,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('08:59 · 25 грудня'), findsOneWidget);
    now = DateTime(2026, 12, 25, 9);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('09:00 · 25 грудня'), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = DateTime(2026, 12, 25, 12, 31, 10);
    await t.pump(const Duration(minutes: 5));
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(find.text('12:31 · 25 грудня'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('The time is shown only for today on the active Day tab', (
    t,
  ) async {
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    Future<void> choose(String key) async {
      await t.tap(find.byKey(ValueKey(key)));
      await t.pumpAndSettle();
    }

    expect(find.byType(DayClock), findsOneWidget);
    await choose('day-1');
    expect(find.byType(DayClock), findsNothing);
    expect(find.textContaining('Учора · '), findsOneWidget);
    await choose('day-0');
    await choose('tab-4');
    expect(find.byType(DayClock, skipOffstage: false), findsNothing);
    await choose('tab-0');
    expect(find.byType(DayClock), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
