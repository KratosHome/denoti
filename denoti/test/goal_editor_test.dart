import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: id);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: id);
    await tap(control);
    await pumpAndSettle();
  }

  String get title => widget<TextField>(_key('day-goal-name')).controller!.text;
  bool get canSave =>
      widget<FilledButton>(_key('day-goal-save')).onPressed != null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final s = StringsUk();
  final today = DateTime.now();
  final requests = <bool>[];
  late JournalStore store;
  bool? changed;

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  setUp(() {
    store = JournalStore.memory()..setLanguage('uk');
    changed = null;
    requests.clear();
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'sync') {
        requests.add(call.arguments['requestPermission'] as bool);
        return 'ok';
      }
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  Future<void> open(WidgetTester t, {bool rtl = false}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    if (rtl) {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    }
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(rtl ? 'ar' : 'uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () async {
                changed = await editWeeklyGoal(
                  context,
                  store,
                  () => today,
                  goal: store.weeklyGoals(today).firstOrNull,
                );
              },
              child: const Text('Edit'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.choose('open');
  }

  testWidgets('Names follow the template until edited, reminders are opt-in', (
    t,
  ) async {
    store
      ..setTrackerSettings(const TrackerSettings(cycle: true))
      ..putArea(const Area(id: 'art', name: 'Art', scale: AreaScale.faces));
    await open(t);
    expect(t.title, s.dayGoalWork);
    expect(_key('day-goal-cycle'), findsNothing);
    expect(_key('goal-time'), findsNothing);
    await t.choose('day-goal-walk');
    expect(t.title, s.dayGoalWalk);
    await t.choose('goal-rule-note');
    expect(_key('day-goal-minutes-20'), findsNothing);
    await t.enterText(_key('day-goal-name'), '   ');
    await t.pump();
    expect(t.canSave, isFalse);
    await t.enterText(_key('day-goal-name'), ' My notes ');
    await t.pump();
    await t.choose('day-goal-art');
    expect(t.title, ' My notes ');
    await t.choose('day-goal-save');
    expect(changed, isTrue);
    final rule = store.weeklyGoals(today).single.rule;
    expect(rule.name, 'My notes');
    expect(rule.areaId, 'art');
    expect(rule.weekdays, 0);
    expect(rule.minimum, 0);
    expect(rule.target, 3);
    expect(requests, isEmpty);
  });

  testWidgets('Walk reminders retain time and sound when switching area', (
    t,
  ) async {
    await open(t);
    await t.choose('day-goal-walk');
    await t.choose('day-goal-minutes-45');
    await t.choose('goal-pref-music');
    await t.choose('goal-pref-park');
    await t.choose('goal-reminders');
    await t.choose('goal-weekday-1');
    await t.choose('goal-weekday-3');
    await t.choose('goal-weekday-5');
    expect(t.canSave, isFalse);
    await t.choose('goal-weekday-6');
    await t.choose('goal-time');
    await t.drag(_key('goal-clock-minute'), const Offset(0, -92));
    await t.pumpAndSettle();
    await t.choose('goal-clock-apply');
    await t.choose('goal-sound');
    await t.choose('sound-item-silent');
    expect(requests, isEmpty);
    await t.choose('day-goal-save');
    expect(requests, [true]);
    final walk = store.weeklyGoals(today).single;
    expect(walk.rule.preferences, {'park', 'music'});
    expect(walk.rule.minimum, 45);
    expect(walk.rule.weekdays, 32);
    expect(walk.rule.reminderMinutes, isNot(1260));
    expect(walk.rule.sound, 'silent');

    await t.choose('open');
    expect(find.text(s.soundSilent), findsOneWidget);
    await t.choose('day-goal-work');
    await t.choose('day-goal-save');
    final work = store.weeklyGoals(today).single;
    expect(work.id, walk.id);
    expect(work.rule.name, s.dayGoalWork);
    expect(work.rule.areaId, 'work');
    expect(work.rule.preferences, isEmpty);
    expect(work.rule.minimum, 0);
    expect(work.rule.weekdays, 32);
    expect(work.rule.reminderMinutes, walk.rule.reminderMinutes);
    expect(work.rule.sound, 'silent');
    expect(requests, [true, false]);

    await t.choose('open');
    await t.choose('goal-sound');
    await t.choose('sound-item-inherit');
    await t.choose('goal-reminders');
    await t.choose('day-goal-save');
    final disabled = store.weeklyGoals(today).single.rule;
    expect(disabled.sound, isNull);
    expect(disabled.weekdays, 0);
    expect(requests, [true, false, false]);
  });

  testWidgets('Compact RTL editor supports a keyboard and cancels cleanly', (
    t,
  ) async {
    await open(t, rtl: true);
    await t.enterText(_key('day-goal-name'), 'Weekly goal');
    t.view.viewInsets = const FakeViewPadding(bottom: 280);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    await t.choose('day-goal-walk');
    await t.choose('goal-pref-friends');
    await t.choose('goal-reminders');
    await t.choose('goal-weekday-7');
    await t.choose('goal-time');
    await t.choose('goal-clock-apply');
    await t.choose('repeat-back');
    expect(changed, isFalse);
    expect(store.weeklyGoals(today), isEmpty);
    expect(requests, isEmpty);
    expect(t.takeException(), isNull);
  });
}
