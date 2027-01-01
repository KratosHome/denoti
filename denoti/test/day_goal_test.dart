import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/day_goal.dart';
import 'package:denoti/ui/goals.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _empty = (mood: null, note: '');
final _wed = DateTime(2026, 12, 9);
final _fri = DateTime(2026, 12, 11);
final _sun = DateTime(2026, 12, 13);
final _mon = DateTime(2026, 12, 14);
const _walk = DayGoalKind.walk;
const _work = DayGoalKind.work;

Map<String, AreaEntry> _sport(int minutes, {bool walk = true}) => {
  'sport': AreaEntry(scale: AreaScale.faces, walk: walk, duration: minutes),
};

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> openSummary(JournalStore store, Locale locale) async {
    final clock = ValueNotifier(_wed);
    addTearDown(clock.dispose);
    await pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) => GoalSummaryCard(
                goals: store.weeklyGoals(_wed),
                onTap: () => showGoals(context, store, clock),
              ),
            ),
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> tapGoal(String name) async {
    final widget = _key(name);
    await Scrollable.ensureVisible(element(widget), alignment: .5);
    await pumpAndSettle();
    await tap(widget);
    await pumpAndSettle();
  }
}

void main() {
  test('Only saved walks qualify once per date, including Sunday', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    store.saveDayGoal(_wed, _walk, 3);
    DayGoal weekly() => store.dayGoals(_wed).singleWhere((g) => g.active);
    store.writeDraft(_wed, DaySnapshot(areas: _sport(30)));
    expect(weekly().dates, isEmpty);
    store.saveDay(_wed, _empty, _sport(30));
    store.saveDay(_fri, _empty, _sport(30));
    store.saveDay(_sun, _empty, _sport(45));
    store.saveDay(_sun, _empty, _sport(45));
    store.saveDay(_mon, _empty, _sport(45));
    store.saveDay(DateTime(2026, 12, 10), _empty, _sport(60, walk: false));
    expect(weekly().dates, [_wed, _fri, _sun]);
    expect(weekly().minutes, 105);
    store.writeDraft(_sun, DaySnapshot(areas: _sport(15)));
    expect(weekly().minutes, 105);
    store.saveDay(_sun, _empty, _sport(15));
    expect(weekly().dates, [_wed, _fri]);
    expect(weekly().minutes, 60);
    store.deleteDay(_fri);
    expect(weekly().dates, [_wed]);
    expect(store.dayGoals(_mon).first.dates, [_mon]);
  });

  test('Work notes and walks persist independently with historical rules', () {
    final dir = Directory.systemTemp.createTempSync('denoti_goals_');
    addTearDown(() => dir.deleteSync(recursive: true));
    JournalStore.open(dir)
      ..saveDayGoal(_wed, _work, 7)
      ..saveDayGoal(_wed, _walk, 1, minutes: 10)
      ..saveDay(_wed, _empty, {
        ..._sport(10),
        'work': const AreaEntry(scale: AreaScale.points, note: 'Summary'),
      })
      ..saveDay(_fri, _empty, {
        'work': const AreaEntry(
          scale: AreaScale.points,
          rating: 4,
          note: '  \t\n',
        ),
      })
      ..saveDayGoal(_mon, _walk, 2, minutes: 45)
      ..removeDayGoal(_mon, _work)
      ..close();
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    final before = store.dayGoals(_sun);
    expect(before.map((g) => g.target), [1, 7]);
    expect(before.map((g) => g.dates), [
      [_wed],
      [_wed],
    ]);
    final after = store.dayGoals(_mon);
    expect(after.first.target, 2);
    expect(after.first.minimum, 45);
    expect(after.last.active, isFalse);
    expect(
      store.dayGoals(DateTime(2026, 12, 6)).where((g) => g.active),
      isEmpty,
    );
    expect(store.readAreasBetween(_wed, _wed)[_wed]!['work']!.note, 'Summary');
  });

  test(
    'Hidden and removed templates are excluded and invalid rules rejected',
    () {
      final store = JournalStore.memory();
      addTearDown(store.close);
      expect(() => store.saveDayGoal(_wed, _walk, 0), throwsRangeError);
      expect(() => store.saveDayGoal(_wed, _work, 8), throwsRangeError);
      expect(
        () => store.saveDayGoal(_wed, _walk, 3, minutes: 12),
        throwsArgumentError,
      );
      store.saveDayGoal(_wed, _walk, 4);
      store.removeArea('sport');
      expect(store.dayGoals(_wed).single.kind, _work);
      expect(() => store.saveDayGoal(_wed, _walk, 3), throwsStateError);
      final work = store.listAreas().singleWhere((a) => a.id == 'work');
      store.putArea(work.copyWith(visible: false));
      expect(store.dayGoals(_wed), isEmpty);
      store.restoreArea('sport');
      expect(store.dayGoals(_wed).single.target, 4);
    },
  );

  testWidgets(
    'Create both goals, change the target, cancel and confirm removal',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      final store = JournalStore.memory();
      addTearDown(store.close);
      await t.openSummary(store, const Locale('uk'));
      await t.tapGoal('stats-goals');
      await t.tapGoal('goals-add');
      await t.tapGoal('day-goal-walk');
      await t.tapGoal('day-goal-minutes-30');
      await t.tapGoal('day-goal-days-7');
      await t.tapGoal('day-goal-save');
      expect(store.dayGoals(_wed).first.target, 7);
      expect(store.dayGoals(_wed).first.minimum, 30);
      store.saveDay(_wed, _empty, _sport(30));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.openSummary(store, const Locale('uk'));
      expect(find.textContaining('1 із 7'), findsOneWidget);
      await t.tapGoal('stats-goals');
      await t.tapGoal('goals-add');
      await t.tapGoal('day-goal-work');
      await t.tapGoal('day-goal-save');
      final walk = store
          .weeklyGoals(_wed)
          .singleWhere((g) => g.rule.areaId == 'sport');
      await t.tapGoal('goal-current-${walk.id}');
      await t.tapGoal('goal-edit');
      await t.tapGoal('day-goal-days-1');
      await t.tapGoal('day-goal-save');
      expect(store.dayGoals(_wed).first.target, 1);
      await t.tapGoal('goal-edit');
      await t.tapGoal('day-goal-remove');
      await t.tap(find.text('Скасувати'));
      await t.pumpAndSettle();
      expect(store.dayGoals(_wed).first.active, isTrue);
      await t.tapGoal('day-goal-remove');
      await t.tapGoal('day-goal-confirm-remove');
      expect(store.dayGoals(_wed).first.active, isFalse);
      expect(store.dayGoals(_wed).last.active, isTrue);
      expect(_key('goals-add'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Work template with large text and RTL layout', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final store = JournalStore.memory();
    addTearDown(store.close);
    await t.openSummary(store, const Locale('ar'));
    await t.tapGoal('stats-goals');
    await t.tapGoal('goals-add');
    expect(
      Directionality.of(t.element(_key('day-goal-work'))),
      TextDirection.rtl,
    );
    await t.tapGoal('day-goal-work');
    expect(_key('day-goal-minutes-20'), findsNothing);
    await t.tapGoal('day-goal-days-4');
    await t.tapGoal('day-goal-save');
    expect(store.dayGoals(_wed).last.target, 4);
    expect(t.takeException(), isNull);
  });
}
