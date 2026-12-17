import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void _expectValue(String id, String text) {
  expect(
    find.descendant(of: _key(id), matching: find.text(text), matchRoot: true),
    findsOneWidget,
    reason: id,
  );
}

extension on WidgetTester {
  Future<void> choose(String id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Future<Strings> openTip(JournalStore store, {bool previous = false}) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    if (previous) await choose('stats-previous');
    await choose('stats-tip');
    return Strings.of(element(_key('tip-back')));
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
  late DateTime today;
  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('en');
    addTearDown(store.close);
  });

  DateTime lastWeek(int weekday) {
    final monday = DayGoal.monday(today);
    return DateTime(monday.year, monday.month, monday.day - 7 + weekday - 1);
  }

  String chip(DateTime day) =>
      'tip-day-${day.toIso8601String().split('T').first}';

  testWidgets(
    'The selected week compares unrounded mood averages and opens its source days',
    (t) async {
      const moods = [3, 3, 4, 3, 4, 4, 4];
      for (final (index, mood) in moods.indexed) {
        store.saveDay(
          lastWeek(index + 1),
          (mood: mood, note: 'Day ${index + 1}'),
          {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              rating: 5,
              walk: index < 3,
              duration: index == 0 ? null : 20,
            ),
          },
        );
      }
      store.save(today, (mood: 1, note: 'Outside this week'));
      final s = await t.openTip(store, previous: true);
      _expectValue('tip-with-count', '3');
      _expectValue('tip-without-count', '4');
      _expectValue('tip-with-average', '3.3 / 5');
      _expectValue('tip-without-average', '3.8 / 5');
      // 10/3 - 15/4 rounds to -0.4, while 3.3 - 3.8 would be -0.5.
      _expectValue('tip-difference', '-0.4');
      expect(find.textContaining(s.statsWalkCaution), findsOneWidget);
      expect(find.textContaining(s.statsLocalTip), findsOneWidget);
      expect(_key(chip(today)), findsNothing);
      await t.choose(chip(lastWeek(DateTime.monday)));
      expect(_key('archive-day'), findsOneWidget);
      expect(find.text('Day 1'), findsOneWidget);
      await t.choose('archive-close');
      await t.choose('tip-back');
      expect(_key('stats-current'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Unrated walks, drafts and private events cannot create a comparison',
    (t) async {
      store
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..save(lastWeek(1), (mood: 3, note: ''))
        ..saveDay(
          lastWeek(2),
          (mood: null, note: 'No rating'),
          const {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              walk: true,
              duration: 30,
            ),
          },
        )
        ..saveDay(
          lastWeek(3),
          (mood: null, note: ''),
          const {},
          tracking: const TrackDay(count: 1, flow: 1),
        )
        ..writeDraft(
          lastWeek(4),
          const DaySnapshot(entry: (mood: 1, note: 'Draft')),
        );
      final s = await t.openTip(store, previous: true);
      _expectValue('tip-with-count', '0');
      _expectValue('tip-without-count', '1');
      for (final key in [
        'tip-difference',
        'tip-with-average',
        'tip-without-average',
      ]) {
        expect(_key(key), findsNothing);
      }
      for (final day in [2, 3, 4]) {
        expect(_key(chip(lastWeek(day))), findsNothing);
      }
      expect(find.textContaining(s.statsWalkMissing), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'A suggestion opens a walk editor and creates a plan only on save',
    (t) async {
      store.save(today, (mood: 4, note: ''));
      await t.openTip(store);
      await t.choose('tip-plan');
      expect(store.weeklyGoals(today), isEmpty);
      await t.choose('day-goal-minutes-30');
      await t.choose('day-goal-save');
      final rule = store.weeklyGoals(today).single.rule;
      expect(rule.areaId, 'sport');
      expect(rule.minimum, 30);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'The suggestion uses the active walk preferences and opens that goal',
    (t) async {
      store
        ..saveWeeklyGoal(
          today,
          const GoalRule(name: 'Work log', areaId: 'work', target: 2),
        )
        ..saveWeeklyGoal(
          today,
          const GoalRule(
            name: 'Music walk',
            areaId: 'sport',
            target: 3,
            minimum: 30,
            preferences: {'music'},
          ),
        )
        ..saveDay(
          today,
          (mood: 3, note: ''),
          const {'sport': AreaEntry(scale: AreaScale.faces, walk: true)},
        );
      final s = await t.openTip(store);
      _expectValue('tip-with-count', '1');
      _expectValue('tip-without-count', '0');
      expect(_key('tip-difference'), findsNothing);
      expect(find.textContaining(s.goalMusicHint), findsOneWidget);
      expect(find.textContaining(s.goalParkHint), findsNothing);
      expect(find.textContaining(s.goalFriendsHint), findsNothing);
      await t.choose('tip-plan');
      expect(_key('goal-edit'), findsOneWidget);
      expect(find.text('Music walk'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
