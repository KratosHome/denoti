import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/stats_ai.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void _duration(String id, String duration) {
  expect(
    find.descendant(
      of: _key(id),
      matchRoot: true,
      matching: find.textContaining(duration),
    ),
    findsOneWidget,
    reason: '$id · $duration',
  );
}

extension on WidgetTester {
  Future<void> choose(String id) async {
    final control = _key(id);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    await tap(control);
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

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final day = DateTime(2026, 12, 29);
  const date = '2026-12-29';
  const sleep = HealthAccess.statsSleepEvents;
  const workouts = HealthAccess.statsWorkoutEvents;
  const source = {'source': 'test.watch', 'sourceName': 'Test Watch'};
  final night = {
    ...source,
    'uuid': 'night',
    'stage': 'asleepUnspecified',
    'startMs': DateTime(2026, 12, 28, 23, 30).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 7, 30).millisecondsSinceEpoch,
  };
  final wake = {
    ...source,
    'uuid': 'wake',
    'stage': 'awake',
    'startMs': DateTime(2026, 12, 29, 3, 10).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 3, 30).millisecondsSinceEpoch,
  };
  final walk = {
    ...source,
    'uuid': 'walk',
    'kind': 'walking',
    'startMs': DateTime(2026, 12, 29, 8).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 8, 20).millisecondsSinceEpoch,
    'activeMs': const Duration(minutes: 20).inMilliseconds,
  };
  final run = {
    ...source,
    'uuid': 'run',
    'kind': 'running',
    'startMs': DateTime(2026, 12, 29, 9).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 9, 45).millisecondsSinceEpoch,
    'activeMs': const Duration(minutes: 40).inMilliseconds,
  };
  final calls = <MethodCall>[];
  final watches =
      <
        EventChannel,
        ({Map<Object?, Object?> args, MockStreamHandlerEventSink sink})
      >{};
  late JournalStore store;

  void update(
    EventChannel channel, {
    List<Object> added = const [],
    List<String> deleted = const [],
    int? id,
  }) {
    final watch = watches[channel]!;
    watch.sink.success({
      'id': id ?? watch.args['id'],
      'added': added,
      'deleted': deleted,
    });
  }

  setUp(() {
    calls.clear();
    watches.clear();
    JournalClock.debugNow = DateTime(2026, 12, 29, 14);
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk')
      ..restoreArea('sleep')
      ..localJournalGeneration(create: true);
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'readSleepChoices':
        case 'readWorkoutChoices':
          return <String, String>{};
        case 'firstSleepChoicesDay':
        case 'firstWorkoutChoicesDay':
          expect(call.arguments.keys, ['scope']);
          return {'day': date};
        case 'readSleepChoicesRange':
        case 'readWorkoutChoicesRange':
          final first = call.arguments['first'] as String;
          final last = call.arguments['last'] as String;
          if (date.compareTo(first) < 0 || date.compareTo(last) > 0) return {};
          return {
            date: call.method == 'readSleepChoicesRange'
                ? {'night,wake': 'night', 'nap': 'skipped'}
                : {'walk': 'accepted', 'run': 'accepted', 'ride': 'skipped'},
          };
        default:
          throw StateError('Unexpected health request ${call.method}');
      }
    });

    addTearDown(() {
      for (final channel in [sleep, workouts]) {
        messenger.setMockStreamHandler(channel, null);
      }
      messenger.setMockMethodCallHandler(HealthAccess.channel, null);
      JournalClock.debugNow = null;
      store.close();
    });
  });

  Future<void> open(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    for (final channel in [sleep, workouts]) {
      messenger.setMockStreamHandler(
        channel,
        MockStreamHandler.inline(
          onListen: (args, sink) {
            watches[channel] = (
              args: args as Map<Object?, Object?>,
              sink: sink,
            );
            update(
              channel,
              added: channel == sleep ? [night, wake] : [walk, run],
            );
          },
          onCancel: (_) {
            watches.remove(channel);
          },
        ),
      );
    }
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    expect(watches, isEmpty);
    await t.choose('tab-3');
    await t.choose('stats-overview');
  }

  testWidgets(
    'Mac refreshes synced cards and an open report without reading HealthKit',
    (t) async {
      void receive(int minutes) => store.updateHealthDays(
        'local',
        day,
        day,
        {
          day: HealthDaySummary(
            night: const Duration(hours: 7, minutes: 40),
            workouts: {WorkoutKind.running: Duration(minutes: minutes)},
          ),
        },
        sleep: true,
        workouts: true,
      );
      await open(t);
      receive(40);
      await t.pumpAndSettle();
      _duration('weekly-area-sport', '40 хв');
      _duration('weekly-area-sleep', '7 год 40 хв');
      await t.choose('weekly-area-sport');
      await t.choose('report-day-$date');
      _duration('archive-area-sport', '40 хв');
      receive(35);
      await t.pumpAndSettle();
      _duration('archive-area-sport', '35 хв');
      await t.choose('archive-close');
      await t.choose('report-back');
      await t.choose('tab-0');
      expect(find.text('Біг'), findsOneWidget);
      expect(find.text('00:35:00'), findsOneWidget);
      expect(find.text('Нічний сон'), findsOneWidget);
      expect(find.text('07:40:00'), findsOneWidget);
      expect(_key('sport-health'), findsNothing);
      expect(_key('sleep-health'), findsNothing);
      expect(calls, isEmpty);
      expect(watches, isEmpty);
      expect(store.readAreasBetween(day, day), isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'confirmed days appear in empty history without requesting or saving data',
    (t) async {
      await open(t);
      _duration('weekly-area-sleep', '7 год 40 хв');
      _duration('weekly-area-sport', '60 хв');
      expect(_key('stats-sample'), findsNothing);
      expect(watches[sleep]!.args['ids'], unorderedEquals(['night', 'wake']));
      expect(watches[workouts]!.args['ids'], unorderedEquals(['walk', 'run']));
      for (final watch in watches.values) {
        expect(watch.args.keys, unorderedEquals(['id', 'ids']));
      }
      for (final call in calls.where((call) => call.method.endsWith('Range'))) {
        expect(call.arguments['first'], '2026-12-26');
        expect(call.arguments['last'], date);
      }
      await t.choose('weekly-area-sport');
      _duration('report-walk-total', '20 хв');
      update(
        workouts,
        added: [
          {...walk, 'activeMs': const Duration(minutes: 12).inMilliseconds},
        ],
      );
      await t.pumpAndSettle();
      _duration('report-walk-total', '12 хв');
      await t.choose('report-day-$date');
      _duration('archive-area-sport', '52 хв');
      _duration('archive-area-sleep', '7 год 40 хв');
      await t.choose('archive-close');
      await t.choose('report-back');
      expect(store.readBetween(day, day), isEmpty);
      expect(store.readAreasBetween(day, day), isEmpty);
      expect(store.readDraft(day), isNull);
      expect(
        calls.map((call) => call.method),
        everyElement(
          isIn(const [
            'readSleepChoices',
            'readWorkoutChoices',
            'readSleepChoicesRange',
            'readWorkoutChoicesRange',
          ]),
        ),
      );
    },
    variant: ios,
  );

  testWidgets(
    'confirmed sleep replaces manual hours only in statistics and sport adds active minutes',
    (t) async {
      const entry = (mood: 4, note: 'Saved day');
      const manual = {
        'sleep': AreaEntry(scale: AreaScale.faces, duration: 6, rating: 3),
        'sport': AreaEntry(
          scale: AreaScale.faces,
          duration: 15,
          note: 'Stretching',
        ),
      };
      store.saveDay(day, entry, manual);
      await open(t);
      _duration('weekly-area-sleep', '7 год 40 хв');
      _duration('weekly-area-sport', '75 хв');
      await t.choose('weekly-area-sport');
      _duration('report-walk-total', '20 хв');
      await t.choose('report-day-$date');
      _duration('archive-area-sport', '75 хв');
      _duration('archive-area-sleep', '7 год 40 хв');
      expect(find.text('Saved day'), findsOneWidget);
      expect(find.text('Stretching'), findsOneWidget);
      await t.choose('archive-close');
      await t.choose('report-back');
      update(sleep, deleted: ['wake']);
      update(workouts, deleted: ['walk', 'run']);
      await t.pumpAndSettle();
      _duration('weekly-area-sleep', '6 год');
      _duration('weekly-area-sport', '15 хв');
      expect(store.readBetween(day, day)[day], entry);
      expect(store.readAreasBetween(day, day)[day], manual);
      expect(store.readDraft(day), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'Health refreshes cards and open reports while AI uses only manual time',
    (t) async {
      store
        ..setStatsMetrics([StatsMetric.sleep, StatsMetric.activity])
        ..saveDay(
          day,
          (mood: null, note: ''),
          const {
            'sleep': AreaEntry(scale: AreaScale.faces, duration: 6),
            'sport': AreaEntry(scale: AreaScale.faces, duration: 15),
          },
        );
      await open(t);
      _duration('stats-card-sleep', '7 год 40 хв');
      _duration('stats-card-activity', '1 год 15 хв');
      await t.choose('stats-areas');
      _duration('stats-area-sport', '1 год 15 хв');
      await t.choose('stats-area-sport');
      expect(find.text('1 год 15 хв'), findsWidgets);
      update(workouts, deleted: ['walk']);
      await t.pumpAndSettle();
      expect(find.text('1 год 15 хв'), findsNothing);
      expect(find.text('55 хв'), findsWidgets);
      await t.choose('report-back');
      _duration('stats-area-sport', '55 хв');
      await t.choose('stats-ai');
      final snapshot = t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot;
      expect(snapshot.forExport, isTrue);
      expect(snapshot.totals.sleep, 6);
      expect(snapshot.totals.activity, 15);
      expect(snapshot.totals.walks, 0);
      expect(watches, isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'All time includes earlier Health days only on the local dashboard',
    (t) async {
      final today = DateTime(2027, 1, 12);
      JournalClock.debugNow = today;
      store
        ..setStatsMetrics([StatsMetric.sleep, StatsMetric.activity])
        ..save(today, (mood: 4, note: 'Today'));
      await open(t);
      expect(watches, isEmpty);
      await t.choose('stats-period');
      await t.choose('stats-period-all');
      _duration('stats-card-sleep', '7 год 40 хв');
      _duration('stats-card-activity', '1 год');
      await t.choose('stats-areas');
      await t.choose('stats-area-sport');
      await t.drag(find.byType(ListView).last, const Offset(0, -600));
      await t.pumpAndSettle();
      expect(_key('report-entry-$date'), findsOneWidget);
      await t.choose('report-back');
      await t.choose('stats-ai');
      final report = t.widget<StatsAiView>(find.byType(StatsAiView)).snapshot;
      expect(report.first, today);
      expect(report.totals.sleep, isNull);
      expect(report.totals.activity, isNull);
      expect(watches, isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'a removed area keeps its manual history without reading its HealthKit data',
    (t) async {
      store.saveDay(
        day,
        (mood: null, note: ''),
        const {'sport': AreaEntry(scale: AreaScale.faces, duration: 12)},
      );
      store.removeArea('sport');
      await open(t);
      _duration('weekly-area-sport', '12 хв');
      _duration('weekly-area-sleep', '7 год 40 хв');
      expect(watches.containsKey(workouts), isFalse);
      expect(
        calls.where((c) => c.method == 'readWorkoutChoicesRange'),
        isEmpty,
      );
    },
    variant: ios,
  );

  testWidgets(
    'month, year and calendar include confirmed time without creating a mood or streak',
    (t) async {
      await open(t);
      await t.choose('stats-period');
      await t.choose('stats-period-month');
      _duration('overview-area-sleep', '7 год 40 хв');
      _duration('overview-area-sport', '60 хв');
      await t.choose('stats-month-$date');
      _duration('archive-area-sleep', '7 год 40 хв');
      await t.choose('archive-close');
      await t.choose('stats-period');
      calls.clear();
      await t.choose('stats-period-year');
      _duration('overview-area-sport', '60 хв');
      expect(t.widget<Text>(_key('stats-year-streak')).data, '0');
      for (final method in [
        'readSleepChoicesRange',
        'readWorkoutChoicesRange',
      ]) {
        final ranges = calls.where((c) => c.method == method);
        var start = DateTime.utc(2025, 1, 3);
        for (final call in ranges) {
          expect(
            call.arguments['first'],
            start.toIso8601String().split('T').first,
          );
          final last = DateTime.parse("${call.arguments['last']}T00:00:00Z");
          expect(last.difference(start).inDays, inInclusiveRange(0, 365));
          start = last.add(const Duration(days: 1));
        }
        expect(start, DateTime.utc(2026, 12, 30));
      }
      await t.choose('stats-calendar');
      await t.choose('calendar-day-$date');
      _duration('calendar-area-sleep', '7 год 40 хв');
      _duration('calendar-area-sport', '60 хв');
      expect(store.readBetween(day, day), isEmpty);
      expect(store.readAreasBetween(day, day), isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'backgrounding clears an open report and resumes with a fresh snapshot',
    (t) async {
      await open(t);
      await t.choose('weekly-area-sleep');
      final previous = watches[sleep]!.args['id'];
      _duration('stats-fields', 'Усього · 7 год 40 хв');
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump();
      expect(watches, isEmpty);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(watches[sleep]!.args['id'], isNot(previous));
      _duration('stats-fields', 'Усього · 7 год 40 хв');
      expect(calls.where((call) => call.method == 'requestAccess'), isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'mood comparisons use confirmed walking without marking the diary',
    (t) async {
      final monday = DateTime(2026, 12, 28);
      store
        ..save(monday, (mood: 2, note: ''))
        ..save(day, (mood: 5, note: ''));
      await open(t);
      await t.choose('stats-tip');
      expect(t.widget<Text>(_key('tip-with-average')).data, '5,0 / 5');
      expect(t.widget<Text>(_key('tip-without-average')).data, '2,0 / 5');
      await t.choose('tip-back');
      update(workouts, deleted: ['walk']);
      await t.pumpAndSettle();
      _duration('weekly-area-sport', '40 хв');
      await t.choose('stats-tip');
      expect(t.widget<Text>(_key('tip-with-count')).data, '0');
      expect(t.widget<Text>(_key('tip-without-count')).data, '2');
      expect(_key('tip-difference'), findsNothing);
      expect(store.readAreasBetween(monday, day), isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'live totals ignore unconfirmed events, replace UUIDs and stop outside the selected week',
    (t) async {
      await open(t);
      final previous = watches[workouts]!.args['id'] as int;
      update(
        workouts,
        deleted: ['walk'],
        added: [
          {...walk, 'uuid': 'ride', 'kind': 'cycling'},
          {...run, 'activeMs': const Duration(minutes: 35).inMilliseconds},
        ],
      );
      await t.pumpAndSettle();
      _duration('weekly-area-sport', '35 хв');
      _duration('weekly-area-sleep', '7 год 40 хв');
      await t.choose('stats-previous');
      expect(watches, isEmpty);
      expect(_key('weekly-area-sport'), findsNothing);
      expect(_key('weekly-area-sleep'), findsNothing);
      await t.choose('stats-current');
      _duration('weekly-area-sport', '60 хв');
      update(workouts, id: previous, deleted: ['run']);
      await t.pumpAndSettle();
      _duration('weekly-area-sport', '60 хв');
      await t.choose('tab-0');
      expect(watches, isEmpty);
    },
    variant: ios,
  );
}
