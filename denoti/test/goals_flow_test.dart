import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/goals.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));
DateTime _offset(DateTime day, int n) =>
    DateTime(day.year, day.month, day.day + n);

extension on WidgetTester {
  Future<void> open(JournalStore store) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }

  Future<Finder> reveal(String name) async {
    final control = _key(name);
    expect(control, findsOneWidget, reason: name);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    return control;
  }

  Future<void> choose(String name) async {
    await tap(await reveal(name));
    await pumpAndSettle();
  }

  Future<void> openGoals() async {
    await choose('tab-3');
    await choose('stats-goals');
  }

  Future<void> back() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  final s = StringsUk();
  late JournalStore store;
  late DateTime today;
  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  void walk(DateTime day, int minutes) {
    store.saveDay(
      day,
      (mood: 4, note: 'Дорогою додому'),
      {
        'sport': AreaEntry(
          scale: AreaScale.faces,
          walk: true,
          duration: minutes,
          note: 'Біля річки',
        ),
      },
    );
  }

  testWidgets('Creating a goal from sample stats keeps the journal empty', (
    t,
  ) async {
    await t.open(store);
    await t.openGoals();
    await t.choose('goals-add');
    expect(syncEditors(store).value, 1);
    await t.choose('day-goal-work');
    await t.enterText(await t.reveal('day-goal-name'), 'Reading');
    await t.choose('day-goal-save');
    expect(syncEditors(store).value, 0);
    expect(store.hasEntriesThrough(today), isFalse);
    expect(store.weeklyGoals(today).single.rule.name, 'Reading');
    await t.back();
    expect(_key('stats-sample'), findsOneWidget);
    expect(_key('stats-goals'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    await t.choose('tab-0');
    expect(find.text('Reading'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Goals are managed from the weekly overview only', (t) async {
    await t.open(store);
    expect(_key('day-goals'), findsNothing);
    await t.openGoals();
    expect(find.text(s.goalEmpty), findsOneWidget);
    expect(find.text(s.goalIdea), findsOneWidget);
    await t.choose('goals-add');
    await t.choose('day-goal-work');
    await t.enterText(await t.reveal('day-goal-name'), 'Підсумки дня');
    await t.choose('day-goal-days-4');
    await t.choose('day-goal-save');
    final goal = store.weeklyGoals(today).single;
    expect(goal.rule.areaId, 'work');
    expect(goal.rule.target, 4);
    expect(goal.rule.name, 'Підсумки дня');
    expect(_key('goal-current-${goal.id}'), findsOneWidget);
    expect(find.text(s.goalEmpty), findsNothing);
    await t.back();
    expect(find.text(goal.rule.name), findsOneWidget);
    await t.choose('stats-goals');
    await t.choose('goal-current-${goal.id}');
    expect(find.text(s.goalNoEntries), findsOneWidget);
    await t.back();
    await t.back();
    await t.choose('tab-4');
    expect(_key('settings-goals'), findsNothing);
    expect(find.text(s.goalsTitle), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('An ended goal stays accessible without active goals', (t) async {
    final id = store.saveWeeklyGoal(
      today,
      const GoalRule(name: 'Reading', areaId: 'work', target: 3),
    );
    store.endWeeklyGoal(today, id);
    await t.open(store);
    await t.openGoals();
    await t.choose('goal-current-$id');
    expect(find.text(s.goalEnded), findsOneWidget);
    expect(_key('goal-edit'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Open goal keeps the latest incoming schedule on rename', (
    t,
  ) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(alertsChannel, (_) async => 'ok');
    addTearDown(() => messenger.setMockMethodCallHandler(alertsChannel, null));
    GoalRule rule(String name, int minutes) => GoalRule(
      name: name,
      areaId: 'work',
      target: 3,
      weekdays: 5,
      reminderMinutes: minutes,
    );
    final id = store.saveWeeklyGoal(today, rule('Reading', 480));
    await t.open(store);
    await t.choose('tab-4');
    final incoming = t
        .widget<SettingsPage>(find.byType(SettingsPage))
        .account
        .onIncoming!;
    await t.openGoals();
    store.saveWeeklyGoal(today, rule('Books', 600), id: id);
    incoming();
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
    await t.choose('goal-current-$id');
    store.saveWeeklyGoal(today, rule('Study', 630), id: id);
    incoming();
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
    expect(find.text('Study'), findsOneWidget);
    expect(find.textContaining('10:30'), findsOneWidget);
    store.saveWeeklyGoal(today, rule('Study', 735), id: id);
    incoming();
    await t.tap(_key('goal-edit'));
    await t.pumpAndSettle();
    await t.enterText(await t.reveal('day-goal-name'), 'Learning');
    await t.choose('day-goal-save');
    expect(_key('goal-edit'), findsOneWidget);
    final saved = store.weeklyGoals(today).single.rule;
    expect(saved.name, 'Learning');
    expect(saved.weekdays, 5);
    expect(saved.reminderMinutes, 735);

    store.endWeeklyGoal(today, id);
    incoming();
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
    expect(_key('goal-edit'), findsNothing);
    expect(find.text(s.goalEnded), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Large RTL progress and ending a goal keep its saved history', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final id = store.saveWeeklyGoal(
      today,
      GoalRule(name: 'رياضة ' * 12, areaId: 'sport', minimum: 10, target: 1),
    );
    walk(today, 1440);
    final clock = ValueNotifier(today);
    addTearDown(clock.dispose);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGoals(context, store, clock),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.choose('goal-current-$id');
    expect(_key('goal-entry-${today.day}'), findsOneWidget);
    expect(_key('goal-reward'), findsOneWidget);
    await t.choose('goal-edit');
    await t.choose('day-goal-remove');
    await t.choose('day-goal-confirm-remove');
    expect(store.weeklyGoals(today), isEmpty);
    expect(store.weeklyGoals(today, includeEnded: true).single.minutes, 1440);
    await t.choose('goal-current-$id');
    expect(_key('goal-edit'), findsNothing);
    expect(_key('goal-entry-${today.day}'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('An editor left open on Sunday writes the new rule on Monday', (
    t,
  ) async {
    final sunday = DateTime(2026, 12, 13);
    final monday = _offset(sunday, 1);
    final clock = ValueNotifier(sunday);
    addTearDown(clock.dispose);
    final id = store.saveWeeklyGoal(
      sunday,
      const GoalRule(name: 'Walk', areaId: 'sport', minimum: 20, target: 3),
    );
    walk(sunday, 30);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showGoals(context, store, clock),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.choose('goal-current-$id');
    await t.choose('goal-edit');
    await t.choose('day-goal-minutes-45');
    clock.value = monday;
    await t.pumpAndSettle();
    await t.choose('day-goal-save');
    expect(store.weeklyGoals(sunday).single.minutes, 30);
    expect(store.weeklyGoals(sunday).single.rule.minimum, 20);
    expect(store.weeklyGoals(monday).single.rule.minimum, 45);
    await t.back();
    await t.choose('goal-previous-$id');
    expect(_key('goal-edit'), findsNothing);
    expect(_key('goal-entry-13'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Archived week retains its rules and links to the saved day', (
    t,
  ) async {
    final monday = _offset(DayGoal.monday(today), -7);
    final id = store.saveWeeklyGoal(
      monday,
      const GoalRule(
        name: 'Більше гуляти',
        areaId: 'sport',
        target: 3,
        minimum: 20,
      ),
    );
    walk(monday, 30);
    walk(_offset(monday, 2), 30);
    walk(_offset(monday, 6), 45);
    store.saveWeeklyGoal(
      today,
      const GoalRule(
        name: 'Довгі прогулянки',
        areaId: 'sport',
        target: 5,
        minimum: 45,
      ),
      id: id,
    );
    await t.open(store);
    await t.choose('tab-3');
    await t.choose('stats-goals');
    await t.choose('goal-previous-$id');
    expect(
      find.textContaining(s.dayGoalProgress('3', '3'), findRichText: true),
      findsWidgets,
    );
    expect(_key('goal-reward'), findsOneWidget);
    for (final offset in [0, 2, 6]) {
      expect(_key('goal-entry-${_offset(monday, offset).day}'), findsOneWidget);
    }
    await t.choose('goal-entry-${monday.day}');
    expect(find.text(s.calendarDayDetails), findsOneWidget);
    expect(find.text('Дорогою додому'), findsOneWidget);
    expect(find.text(s.dayReadOnly), findsOneWidget);
    expect(_key('archive-edit'), findsNothing);
    await t.choose('archive-close');
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Editing a credited day recalculates immediately and keeps the reward',
    (t) async {
      final yesterday = _offset(today, -1);
      final week = today.weekday == DateTime.monday ? 'previous' : 'current';
      final id = store.saveWeeklyGoal(
        yesterday,
        const GoalRule(
          name: 'Щоденна прогулянка',
          areaId: 'sport',
          target: 1,
          minimum: 20,
        ),
      );
      walk(yesterday, 45);
      await t.open(store);
      await t.openGoals();
      await t.choose('goal-$week-$id');
      await t.choose('goal-entry-${yesterday.day}');
      await t.choose('archive-edit');
      expect(_key('day-note'), findsOneWidget);
      expect(store.weeklyGoals(yesterday).single.minutes, 45);
      await t.enterText(await t.reveal('area-sport-duration'), '15');
      await t.pumpAndSettle();
      expect(store.weeklyGoals(yesterday).single.entries, isEmpty);
      expect(store.goalReward?.id, id);
      await t.openGoals();
      await t.choose('goal-$week-$id');
      expect(_key('goal-entry-${yesterday.day}'), findsNothing);
      expect(find.text(s.goalNoEntries), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Cold notification opens the matching goal among multiple goals',
    (t) async {
      store.saveWeeklyGoal(
        today,
        const GoalRule(name: 'Робочий тиждень', areaId: 'work', target: 5),
      );
      final id = store.saveWeeklyGoal(
        today,
        const GoalRule(
          name: 'Прогулянки',
          areaId: 'sport',
          target: 2,
          minimum: 20,
        ),
      );
      walk(today, 30);
      const channel = MethodChannel('app.denoti.journal/navigation');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'takePending');
        return 'goal:$id';
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await t.open(store);
      expect(_key('goal-entry-${today.day}'), findsOneWidget);
      expect(find.text(s.goalCounted), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
