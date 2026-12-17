import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/period_history.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  final today = DateUtils.dateOnly(DateTime.now());
  final past = DateTime(today.year, today.month - 2, 10);
  late JournalStore store;
  late Strings s;
  int changes = 0;
  setUp(() {
    store = JournalStore.memory()
      ..setTrackerSettings(const TrackerSettings(cycle: true, counter: true));
    changes = 0;
    addTearDown(store.close);
  });

  Future<void> open(
    WidgetTester tester, {
    DateTime? initial,
    String language = 'uk',
    bool narrow = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = narrow
        ? const Size(320, 568)
        : const Size(402, 874);
    addTearDown(tester.view.reset);
    if (narrow) {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: const Scaffold(),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold));
    s = Strings.of(context);
    showPeriodHistory(context, store, () => changes++, initialDay: initial);
    await tester.pumpAndSettle();
  }

  String iso(DateTime day) => day.toIso8601String().split('T').first;
  String cell(DateTime day) => 'cycle-date-${iso(day)}';
  Finder key(String id) => find.byKey(ValueKey(id));
  Future<void> tap(WidgetTester tester, String id) async {
    final f = key(id);
    await Scrollable.ensureVisible(tester.element(f), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Backfill a missed day, preserve the counter and never create a journal day',
    (tester) async {
      store.saveCounter(past, 2);
      store.writeDraft(past, const DaySnapshot(tracking: TrackDay(count: 3)));
      await open(tester, initial: past);
      expect(find.text(s.noPeriods), findsOneWidget);
      final dot = key('cycle-dot-${iso(past)}');
      expect(dot, findsNothing);
      expect(key('cycle-draft-${iso(past)}'), findsNothing);
      await tap(tester, cell(past));
      expect(find.text(s.privateNoData), findsOneWidget);
      await tap(tester, 'private-flow-2');
      await tap(tester, 'private-symptom-tired');
      await tap(tester, 'cycle-day-save');
      expect(dot, findsOneWidget);
      expect(changes, 1);
      expect(
        store.readTracking(past, past)[past],
        const TrackDay(count: 2, flow: 2, tired: true),
      );
      expect(store.readBetween(past, past), isEmpty);
      await tap(tester, 'cycle-checkins');
      await tap(tester, 'cycle-checkin-${iso(past)}');
      await tap(tester, 'private-flow-2');
      await tap(tester, 'private-symptom-tired');
      await tap(tester, 'cycle-day-save');
      expect(store.readTracking(past, past)[past], const TrackDay(count: 2));
      expect(find.text(s.monthEmpty), findsOneWidget);
      expect(changes, 2);
    },
  );

  testWidgets(
    'Publishing a cycle check-in keeps other private and journal drafts intact',
    (tester) async {
      store.writeDraft(
        today,
        const DaySnapshot(
          entry: (mood: 4, note: 'not published'),
          tracking: TrackDay(count: 5, feeling: 3),
        ),
      );
      await open(tester);
      final draft = key('cycle-draft-${iso(today)}');
      expect(draft, findsOneWidget);
      expect(key('cycle-dot-${iso(today)}'), findsNothing);
      await tap(tester, cell(today));
      expect(find.text(s.privateDraft), findsOneWidget);
      await tap(tester, 'cycle-day-save');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(feeling: 3),
      );
      expect(draft, findsNothing);
      expect(key('cycle-dot-${iso(today)}'), findsOneWidget);
      expect(store.readDraft(today)?.entry.note, 'not published');
      expect(store.readDraft(today)?.tracking.count, 5);
      expect(store.readBetween(today, today), isEmpty);
    },
  );

  testWidgets('A missed estimate never fills gaps with new dates', (
    tester,
  ) async {
    store.setTrackerSettings(
      const TrackerSettings(cycle: true, cycleLength: 21),
    );
    store.putPeriod(Period(start: past, end: past));
    await open(tester);
    expect(find.text(s.cycleMissed), findsOneWidget);
    expect(key('cycle-forecast'), findsNothing);
    expect(store.periods(), hasLength(1));
    expect(
      tester.widget<IconButton>(key('cycle-calendar-next')).onPressed,
      isNull,
    );
  });

  testWidgets(
    'Insufficient history and an ongoing period have distinct hints',
    (tester) async {
      store.putPeriod(Period(start: past, end: past));
      await open(tester);
      expect(find.text(s.cycleNoEstimate), findsOneWidget);
      await tap(tester, 'period-add');
      await tap(tester, 'period-save');
      expect(find.text(s.cycleOpen), findsOneWidget);
      expect(find.text(s.cycleNoEstimate), findsNothing);
    },
  );

  for (final language in ['uk', 'de', 'ar']) {
    testWidgets(
      'Estimated start is accessible, separate and read-only on narrow screens in $language',
      (tester) async {
        final next = DateTime(today.year, today.month + 1, 8);
        store.setTrackerSettings(
          TrackerSettings(cycle: true, cycleLength: dayDistance(today, next)),
        );
        store.putPeriod(Period(start: today, end: today));
        await open(tester, narrow: true, language: language);
        final current = tester.widget<Semantics>(key(cell(today)));
        expect(current.properties.label, contains(s.periodDay));
        await tap(tester, 'cycle-forecast');
        final forecast = tester.widget<Semantics>(key(cell(next)));
        expect(forecast.properties.label, contains(s.estimatedStart));
        expect(forecast.properties.label, isNot(contains(s.periodDay)));
        expect(forecast.properties.enabled, isFalse);
        expect(
          tester.widget<IconButton>(key('cycle-calendar-next')).onPressed,
          isNull,
        );
        await tap(tester, 'cycle-calendar-prev');
        await tap(tester, cell(today));
        await tap(tester, 'private-feeling-2');
        await tap(tester, 'cycle-day-save');
        expect(store.readTracking(today, today)[today]?.feeling, 2);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
