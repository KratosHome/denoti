import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final control = _key(key).last;
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    expect(control.hitTestable(), findsOneWidget, reason: key);
    await tap(control);
    await pumpAndSettle();
  }

  String? total(String group) =>
      widget<Text>(_key('app-time-group-total-$group')).data;
}

void main() {
  late JournalStore store;
  late DateTime today;
  late int plan;

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    plan = store.addPlan(
      PlanDraft(title: 'Реліз', areaId: 'work', start: today, minutes: 540),
    );
  });

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets(
    'A removed task never grants its former area the entire app history',
    (t) async {
      store.removePlan(
        store.plansBetween(today, today).single,
        onlyThis: false,
      );
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          if (call.method == 'macAppIcon') return null;
          if (call.method == 'macSetUsageLink') {
            throw PlatformException(code: 'storage');
          }
          return {
            'enabled': false,
            'apps': [
              {
                'bundleID': 'browser',
                'name': 'Browser',
                'milliseconds': 120000,
                'areaID': 'work',
                'planID': plan,
                'taskDays': {'20261220': 45000},
              },
              {
                'bundleID': 'reader',
                'name': 'Reader',
                'milliseconds': 60000,
                'areaID': 'sleep',
              },
            ],
          };
        },
      );
      await open(t);
      await t.choose('tab-apps');
      await t.choose('app-time-group-areas');
      expect(t.total('unlinked'), '00:03:00');
      expect(_key('app-time-group-total-area:work'), findsNothing);
      expect(_key('app-time-group-total-area:sleep'), findsNothing);
      await t.choose('app-time-group-apps');
      await t.choose('app-time-link-browser');
      await t.choose('app-link-unlink');
      expect(find.byType(SnackBar), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Mac splits linked time once, including on a selected day, without editing timers',
    (t) async {
      final links = <String, Map>{};
      String day(DateTime date) =>
          date.toIso8601String().substring(0, 10).replaceAll('-', '');
      final monday = DateUtils.addDaysToDate(DayGoal.monday(today), -7);
      final first = day(monday);
      final second = day(DateUtils.addDaysToDate(monday, 1));
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          if (call.method == 'macAppIcon') return null;
          final args = call.arguments as Map;
          if (call.method == 'macSetUsageLink') {
            links[args['bundleID'] as String] = args;
            return true;
          }
          expect(call.method, 'macUsage');
          final history = args['from'] == monday.millisecondsSinceEpoch;
          final date = history ? first : day(today);
          return {
            'enabled': true,
            'apps': [
              {
                'bundleID': 'browser',
                'name': 'Browser',
                'milliseconds': history ? 270000 : 180000,
                'days': {date: 180000, if (history) second: 90000},
                ...?links['browser'],
                if (links['browser']?['planID'] == plan)
                  'taskDays': {date: 60000, if (history) second: 30000},
              },
              {
                'bundleID': 'editor',
                'name': 'Editor',
                'milliseconds': 120000,
                'days': {date: 120000},
                ...?links['editor'],
              },
            ],
          };
        },
      );

      await open(t);
      await t.choose('tab-apps');
      await t.choose('app-time-link-editor');
      await t.choose('app-link-area');
      await t.choose('app-link-area-work');
      await t.choose('app-link-save');
      expect(links['editor'], {'bundleID': 'editor', 'areaID': 'work'});
      await t.choose('app-time-link-browser');
      await t.choose('app-link-task');
      await t.choose('note-link-task-$plan');
      await t.choose('app-link-save');
      expect(links['browser']?['planID'], plan);
      await t.choose('app-time-group-areas');
      expect(t.total('area:work'), '00:03:00');
      expect(t.total('unlinked'), '00:02:00');
      expect(t.widget<Text>(_key('app-time-total')).data, '00:05:00');

      await t.choose('app-time-week');
      await t.choose('app-time-previous');
      expect(t.total('area:work'), '00:03:30');
      expect(t.total('unlinked'), '00:03:00');
      await t.choose('app-time-bar-$second');
      expect(t.total('area:work'), '00:00:30');
      expect(t.total('unlinked'), '00:01:00');

      await t.choose('app-time-group-apps');
      await t.choose('app-time-link-browser');
      await t.choose('app-link-unlink');
      expect(links['browser'], {'bundleID': 'browser'});
      await t.choose('app-time-group-areas');
      expect(_key('app-time-group-total-area:work'), findsNothing);
      expect(t.total('unlinked'), '00:01:30');
      expect(store.workTimer(WorkTarget.plan(plan, today)), isNull);
      expect(store.workTimer(WorkTarget.area('work', today)), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Mac receives parent and subtask intervals while the journal is open',
    (t) async {
      final snapshots = <List>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          expect(call.method, 'macUsageTimers');
          snapshots.add(call.arguments as List);
          return true;
        },
      );
      final parent = WorkTarget.plan(plan, today);
      store.addSubtask(plan, today, title: 'Підготовка');
      final child = WorkTarget.subtask(
        store.addSubtask(plan, today, title: 'Перевірка'),
      );
      await open(t);
      final now = DateTime.now();
      final start = now.subtract(const Duration(minutes: 3));
      final end = now.add(const Duration(minutes: 5));
      store.startWorkTimer(WorkTarget.area('work', today), now: start);
      await t.pump();
      expect(snapshots, isEmpty);

      store.startWorkTimer(parent, now: start, endsAt: end);
      await t.pump();
      final mainTimer = {
        'planID': plan,
        'from': start.millisecondsSinceEpoch,
        'to': end.millisecondsSinceEpoch,
      };
      expect(snapshots.last, [mainTimer]);
      store.startWorkTimer(child, now: now);
      await t.pump();
      final childTimer = {'planID': plan, 'from': now.millisecondsSinceEpoch};
      expect(snapshots.last, unorderedEquals([mainTimer, childTimer]));
      store.pauseWorkTimer(parent, now: now);
      await t.pump();
      expect(snapshots.last, [childTimer]);
      store.pauseWorkTimer(child, now: now);
      await t.pump();
      expect(snapshots.last, isEmpty);
      expect(store.workTimer(parent)!.accumulated, const Duration(minutes: 3));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Screen Time includes task groups in their area and preserves them on cancel',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (_) async => 'approved',
      );
      messenger.setMockMethodCallHandler(AppTimeAccess.links, (call) async {
        if (call.method == 'usageGroups') {
          return {'plan:$plan': 2, 'area:work': 1};
        }
        expect(call.method, 'selectUsageApps');
        expect(call.arguments, 'area:work');
        return false;
      });
      Map params() =>
          t.widget<UiKitView>(find.byType(UiKitView)).creationParams as Map;
      await open(t);
      await t.choose('tab-apps');
      await t.choose('app-time-filter');
      await t.choose('app-time-filter-area:work');
      expect(params()['group'], 'area:work');
      expect(params()['taskGroups'], ['plan:$plan']);
      expect(_key('app-time-clear-group'), findsNothing);
      await t.choose('app-time-select-apps');
      await t.choose('app-link-area');
      await t.choose('app-link-area-work');
      await t.choose('app-link-save');
      expect(params()['taskGroups'], ['plan:$plan']);
      await t.choose('app-time-filter');
      await t.choose('app-time-filter-plan:$plan');
      expect(params()['group'], 'plan:$plan');
      expect(params(), isNot(contains('taskGroups')));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS filters the native report by group and restores all apps on unlink',
    (t) async {
      const channel = MethodChannel('app.denoti.journal/app-time-links');
      final groups = <String, int>{};
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (_) async => 'approved',
      );
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'usageGroups') return groups;
        expect(call.arguments, 'area:work');
        if (call.method == 'selectUsageApps') {
          groups['area:work'] = 2;
        } else {
          expect(call.method, 'clearUsageGroup');
          groups.clear();
        }
        return true;
      });
      Map params() =>
          t.widget<UiKitView>(find.byType(UiKitView)).creationParams as Map;

      await open(t);
      await t.choose('tab-apps');
      expect(params(), isNot(contains('group')));
      await t.choose('app-time-select-apps');
      await t.choose('app-link-area');
      await t.choose('app-link-area-work');
      await t.choose('app-link-save');
      expect(params()['group'], 'area:work');
      await t.choose('app-time-week');
      expect(params()['group'], 'area:work');
      await t.choose('app-time-clear-group');
      expect(groups, isEmpty);
      expect(params(), isNot(contains('group')));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
