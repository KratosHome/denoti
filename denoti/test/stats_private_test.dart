import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/insights.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

Finder _key(String id) => find.byKey(ValueKey('stats-private$id'));

extension on WidgetTester {
  Future<void> selectItem(Finder button) async {
    await Scrollable.ensureVisible(element(button), alignment: .5);
    await pumpAndSettle();
    await tap(button);
    await pumpAndSettle();
    expect(takeException(), isNull);
  }

  String amount(String id) => widget<Text>(_key(id)).data!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);
  final today = DateTime(2026, 12, 27);
  final monday = DateTime(2026, 12, 21);
  late JournalStore store;
  late ProtectionController access;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setTrackerSettings(const TrackerSettings(counter: true, emoji: '🔥'))
      ..saveDay(
        monday,
        (mood: 4, note: 'private text'),
        {},
        tracking: const TrackDay(count: 2),
      )
      ..saveCounter(DateTime(2026, 12, 20), 5)
      ..saveCounter(DateTime(2026, 11, 30), 7)
      ..saveCounter(today, 1)
      ..save(DateTime(2026, 12, 22), (mood: 2, note: ''))
      ..writeDraft(monday, const DaySnapshot(tracking: TrackDay(count: 980)));
    access = ProtectionController(store, protectionChannel)
      ..enabled = true
      ..locked = false
      ..loading = false;
    addTearDown(store.close);
    addTearDown(access.dispose);
  });
  Future<void> open(
    WidgetTester t, {
    double width = 390,
    double scale = 1,
  }) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 850);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProtectionScope(
        notifier: access,
        child: ThemeScope(
          selected: width > 700 ? AppTheme.porcelain : AppTheme.orbit,
          onChange: (_) {},
          child: MaterialApp(
            locale: const Locale('uk'),
            supportedLocales: Strings.supportedLocales,
            localizationsDelegates: Strings.localizationsDelegates,
            theme: ThemeData(fontFamily: 'Manrope'),
            home: Scaffold(
              body: StatsPage(
                store: store,
                today: today,
                onEdit: (_) {},
                revision: 0,
                showCalendar: false,
                active: true,
                onViewChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'Closed by default, weekly counts ignore drafts, lock and re-entry hide private history',
    (t) async {
      await open(t);
      await t.selectItem(_key(''));
      expect(_key('-total'), findsNothing);
      expect(find.text('🔥'), findsNothing);
      await t.selectItem(_key('-reveal'));
      expect(t.amount('-total'), '3');
      expect(t.amount('-active'), '2');
      expect(_key('-day-2026-12-20'), findsNothing);
      expect(find.text('980'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Середній настрій'),
        ),
        findsOneWidget,
      );
      await t.selectItem(_key('-day-2026-12-21'));
      expect(t.amount('-selected'), contains('🔥'));
      expect(t.amount('-selected'), contains('2'));
      await t.selectItem(_key('-hide'));
      expect(_key('-total'), findsNothing);
      await t.selectItem(_key('-reveal'));
      await t.selectItem(_key('-close'));
      await t.selectItem(_key(''));
      expect(_key('-total'), findsNothing);
      await t.selectItem(_key('-reveal'));
      access.lock();
      await t.pumpAndSettle();
      expect(_key('-total'), findsNothing);
    },
  );
  testWidgets(
    'Period summary remains stable when browsing and refreshes after sync',
    (t) async {
      await open(t, width: 1064);
      await t.selectItem(find.byKey(const ValueKey('stats-period')));
      await t.selectItem(find.byKey(const ValueKey('stats-period-year')));
      await t.selectItem(_key(''));
      await t.selectItem(_key('-reveal'));
      expect(t.amount('-total'), '15');
      expect(t.amount('-active'), '4');
      await t.selectItem(_key('-prev'));
      expect(_key('-day-2026-11-30'), findsOneWidget);
      expect(t.amount('-total'), '15');
      expect(t.amount('-selected'), contains('7'));
      store.saveCounter(DateTime(2026, 11, 30), 12);
      syncUpdates(store).value++;
      await t.pumpAndSettle();
      expect(t.amount('-total'), '20');
      expect(t.amount('-selected'), contains('12'));
      await t.selectItem(_key('-next'));
      expect(_key('-day-2026-12-28'), findsNothing);
      store.setTrackerSettings(const TrackerSettings());
      syncUpdates(store).value++;
      await t.pumpAndSettle();
      expect(_key('-total'), findsNothing);
      expect(_key('-reveal'), findsNothing);
    },
  );
  testWidgets('Background resets the narrow private sheet with enlarged text', (
    t,
  ) async {
    store.saveCounter(monday, 999);
    await open(t, width: 320, scale: 2);
    await t.selectItem(_key(''));
    await t.selectItem(_key('-reveal'));
    expect(_key('-total'), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pumpAndSettle();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(_key('-total'), findsNothing);
    expect(_key('-reveal'), findsOneWidget);
  });

  testWidgets(
    'All time reveals earlier counter-only dates, never cycle-only dates',
    (t) async {
      store.saveDay(
        DateTime(2024, 12),
        (mood: null, note: ''),
        {},
        tracking: const TrackDay(flow: 2),
      );
      await open(t);
      await t.selectItem(find.byKey(const ValueKey('stats-period')));
      await t.selectItem(find.byKey(const ValueKey('stats-period-all')));
      await t.selectItem(_key(''));
      expect(_key('-total'), findsNothing);
      await t.selectItem(_key('-reveal'));
      expect(t.amount('-total'), '15');
      await t.selectItem(_key('-prev'));
      expect(_key('-day-2026-11-30'), findsOneWidget);
      expect(_key('-day-2026-11-29'), findsNothing);
      expect(t.widget<IconButton>(_key('-prev')).onPressed, isNull);
    },
  );
}
