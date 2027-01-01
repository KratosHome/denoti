import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void _expectValue(String key, String value) {
  expect(
    find.descendant(of: _key(key), matching: find.text(value), matchRoot: true),
    findsOneWidget,
    reason: key,
  );
}

extension on WidgetTester {
  Future<void> openStats(
    JournalStore store,
    DateTime today, {
    ValueChanged<DateTime>? onEdit,
    VoidCallback? onGoals,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    await pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: StatsPage(
            store: store,
            today: today,
            revision: 0,
            active: true,
            showCalendar: false,
            onEdit: onEdit ?? (_) => fail('Unexpected edit'),
            onViewChanged: (_) => fail('Unexpected calendar switch'),
            onGoals: onGoals,
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> choose(String id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> chooseMonth() async {
    await choose('stats-period');
    await choose('stats-period-month');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('en')
      ..markStarted();
    addTearDown(store.close);
  });

  testWidgets('The first-week example never creates journal entries', (
    t,
  ) async {
    final today = DateTime(2026, 1, 1);
    DateTime? editing;
    store
      ..writeDraft(
        today,
        const DaySnapshot(entry: (mood: 5, note: 'Private draft')),
      )
      ..save(DateTime(2026, 1, 2), (mood: 1, note: 'Future'));
    var openedGoals = false;
    await t.openStats(
      store,
      today,
      onEdit: (day) => editing = day,
      onGoals: () => openedGoals = true,
    );
    expect(_key('stats-sample'), findsOneWidget);
    expect(find.text('Example · Weekly overview'), findsOneWidget);
    _expectValue('stats-goals', 'My goals');
    expect(find.text('Private draft'), findsNothing);
    expect(find.text('Future'), findsNothing);
    await t.choose('stats-start');
    expect(editing, today);
    expect(store.hasEntriesThrough(today), isFalse);
    expect(store.weeklyGoals(today), isEmpty);
    await t.choose('stats-goals');
    expect(openedGoals, isTrue);
    expect(store.weeklyGoals(today), isEmpty);
    expect(store.hasEntriesThrough(today), isFalse);
  });

  testWidgets(
    'A partial week compares only shared rated weekdays across New Year',
    (t) async {
      final today = DateTime(2026, 1, 1);
      store
        ..save(DateTime(2025, 12, 1), (mood: 3, note: 'Earlier'))
        ..save(DateTime(2025, 12, 22), (mood: 4, note: 'Previous Monday'))
        ..save(DateTime(2025, 12, 24), (mood: 1, note: 'Previous Wednesday'))
        ..save(DateTime(2025, 12, 26), (mood: 5, note: 'Previous Friday'))
        ..save(DateTime(2025, 12, 28), (mood: 2, note: 'Sunday'))
        ..save(DateTime(2025, 12, 29), (mood: 5, note: 'Monday'))
        ..save(DateTime(2025, 12, 31), (mood: null, note: 'Text only'))
        ..save(today, (mood: 3, note: 'Thursday'))
        ..save(DateTime(2026, 1, 2), (mood: 1, note: 'Future'));

      await t.openStats(store, today);
      expect(t.widget<IconButton>(_key('stats-next')).onPressed, isNull);
      _expectValue('stats-average', '4.0');
      _expectValue('stats-entries', '3');
      _expectValue('stats-ratings', '2');
      _expectValue('stats-change', '+1.0');
      expect(_key('recent-2025-12-29'), findsOneWidget);
      expect(_key('recent-2025-12-31'), findsOneWidget);
      expect(_key('recent-2026-01-01'), findsOneWidget);
      expect(_key('recent-2025-12-28'), findsNothing);
      expect(_key('recent-2026-01-02'), findsNothing);
      expect(_key('stats-day-2025-12-29'), findsOneWidget);
      expect(_key('stats-day-2026-01-04'), findsOneWidget);
      expect(t.widget<InkWell>(_key('stats-day-2026-01-02')).onTap, isNull);
      await t.choose('stats-day-2025-12-31');
      expect(_key('archive-day'), findsOneWidget);
      expect(find.text('Text only'), findsOneWidget);
      await t.choose('archive-close');

      await t.choose('stats-previous');
      _expectValue('stats-average', '3.0');
      _expectValue('stats-entries', '4');
      expect(_key('recent-2025-12-28'), findsOneWidget);
      expect(_key('recent-2025-12-29'), findsNothing);
      expect(_key('stats-change'), findsNothing);
      await t.choose('stats-previous');
      expect(find.text('No entries this week.'), findsOneWidget);
      expect(_key('stats-sample'), findsNothing);
      expect(_key('stats-change'), findsNothing);
      await t.choose('stats-next');
      expect(_key('recent-2025-12-28'), findsOneWidget);
      await t.choose('stats-current');
      expect(_key('stats-current'), findsNothing);
      _expectValue('stats-change', '+1.0');
    },
  );

  testWidgets(
    'Goal rules follow the displayed week without counting future notes',
    (t) async {
      final today = DateTime(2026, 12, 17);
      final goal = store.saveWeeklyGoal(
        DateTime(2026, 12, 7),
        const GoalRule(name: 'Earlier goal', areaId: 'work', target: 2),
      );
      store.saveWeeklyGoal(
        today,
        const GoalRule(name: 'Revised goal', areaId: 'work', target: 3),
        id: goal,
      );
      for (final day in [7, 13, 14, 18]) {
        store.saveDay(
          DateTime(2026, 12, day),
          (mood: 4, note: ''),
          const {
            'work': AreaEntry(scale: AreaScale.points, note: 'Work journal'),
          },
        );
      }
      await t.openStats(store, today);
      _expectValue('stats-goals', 'Revised goal');
      _expectValue('stats-goals', '1 of 3');
      await t.choose('stats-previous');
      _expectValue('stats-goals', 'Earlier goal');
      _expectValue('stats-goals', '2 of 2');
    },
  );

  testWidgets('Each week shows its own goal rule with progress through today', (
    t,
  ) async {
    final today = DateTime(2026, 12, 17);
    final monday = DateTime(2026, 12, 7);
    store
      ..saveDayGoal(monday, DayGoalKind.walk, 3, minutes: 20)
      ..saveDayGoal(today, DayGoalKind.walk, 2, minutes: 30);
    for (final day in [7, 8, 9, 14, 15, 18]) {
      store.saveDay(
        DateTime(2026, 12, day),
        (mood: 4, note: ''),
        {
          'sport': AreaEntry(
            scale: AreaScale.faces,
            walk: true,
            duration: day == 14 ? 25 : 30,
          ),
        },
      );
    }
    await t.openStats(store, today);
    _expectValue('stats-goals', '1 of 2');
    _expectValue('stats-goals', 'Exercise · Walks of at least 30 min');
    await t.choose('stats-previous');
    _expectValue('stats-goals', '3 of 3');
    _expectValue('stats-goals', 'Exercise · Walks of at least 20 min');
    await t.choose('stats-day-2026-12-08');
    expect(_key('archive-day'), findsOneWidget);
    await t.choose('archive-close');
    _expectValue('stats-goals', '3 of 3');
  });

  testWidgets('Disjoint weekdays and note-only weeks have no mood change', (
    t,
  ) async {
    final today = DateTime(2026, 12, 17);
    store
      ..save(DateTime(2026, 12, 3), (mood: null, note: 'Only a note'))
      ..save(DateTime(2026, 12, 7), (mood: 1, note: 'Monday'))
      ..save(today, (mood: 5, note: 'Thursday'));
    await t.openStats(store, today);
    expect(_key('stats-change'), findsNothing);
    await t.choose('stats-previous');
    expect(_key('stats-change'), findsNothing);
    await t.choose('stats-previous');
    _expectValue('stats-entries', '1');
    _expectValue('stats-ratings', '0');
    expect(_key('stats-change'), findsNothing);
    expect(find.text('Highest mood · 0 out of 5'), findsNothing);
    expect(find.text('Only a note'), findsOneWidget);
  });

  testWidgets(
    'The month denominator stops today and excludes drafts and private events',
    (t) async {
      final today = DateTime(2026, 12, 17);
      store
        ..save(DateTime(2026, 12, 1), (mood: 5, note: 'Rated'))
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..saveDay(
          DateTime(2026, 12, 2),
          (mood: null, note: ''),
          const {},
          tracking: const TrackDay(count: 2, flow: 1),
        )
        ..writeDraft(
          DateTime(2026, 12, 3),
          const DaySnapshot(entry: (mood: 1, note: 'Draft')),
        )
        ..save(DateTime(2026, 12, 15), (mood: null, note: 'Unrated'))
        ..save(today, (mood: 3, note: 'Today'))
        ..save(DateTime(2026, 12, 18), (mood: 2, note: 'Future'));
      await t.openStats(store, today);
      await t.chooseMonth();
      _expectValue('stats-average', '4.0');
      _expectValue('stats-entries', '3');
      _expectValue('stats-ratings', '2');
      expect(find.text('Rated days · 2 of 17'), findsOneWidget);
      expect(find.text('You rated 1 of 2 days 4 or 5.'), findsOneWidget);
      for (var score = 1; score <= 5; score++) {
        final bar = find.descendant(
          of: _key('stats-month-score-$score'),
          matching: find.byType(LinearProgressIndicator),
        );
        expect(
          t.widget<LinearProgressIndicator>(bar).value,
          score == 3 || score == 5 ? .5 : 0,
        );
      }
      expect(_key('recent-2026-12-18'), findsNothing);
      expect(find.text('Draft'), findsNothing);
    },
  );

  testWidgets(
    'A leap month opens its last day and all entries including an old note',
    (t) async {
      for (var day = 1; day <= 12; day++) {
        store.save(DateTime(2024, 2, day), (
          mood: day == 1 ? null : 4,
          note: 'February note $day',
        ));
      }
      store
        ..save(DateTime(2024, 2, 29), (mood: 5, note: 'Leap day'))
        ..save(DateTime(2024, 3, 1), (mood: 1, note: 'Next month'));
      await t.openStats(store, DateTime(2024, 3, 1));
      await t.chooseMonth();
      await t.choose('stats-previous');
      expect(find.text('Rated days · 12 of 29'), findsOneWidget);
      _expectValue('stats-entries', '13');
      expect(_key('recent-2024-02-01'), findsNothing);
      await t.choose('stats-month-2024-02-29');
      expect(_key('archive-day'), findsOneWidget);
      expect(find.text('Leap day'), findsOneWidget);
      await t.choose('archive-close');

      await t.choose('stats-month-entries');
      expect(_key('recent-2024-02-29').hitTestable(), findsOneWidget);
      expect(find.text('Next month'), findsNothing);
      await t.scrollUntilVisible(
        _key('recent-2024-02-01'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.choose('recent-2024-02-01');
      expect(_key('archive-day'), findsOneWidget);
      expect(find.text('February note 1'), findsOneWidget);
      expect(_key('archive-edit'), findsNothing);
      await t.choose('archive-close');
      expect(_key('recent-2024-02-01').hitTestable(), findsOneWidget);
      await t.choose('stats-entries-back');
      expect(find.text('Rated days · 12 of 29'), findsOneWidget);
      await t.choose('stats-current');
      expect(_key('recent-2024-03-01'), findsOneWidget);
    },
  );
}
