import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> waitForSaveErrorToClear() async {
    await pump(widget<SnackBar>(find.byType(SnackBar)).duration);
    await pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  }

  Future<void> choose(Finder target) async {
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final day = DateTime(2026, 12, 29);
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final s = lookupStrings(const Locale('uk'));
  final calls = <MethodCall>[];
  final source = {
    'uuid': 'a',
    'source': 'test.device',
    'sourceName': 'Example Watch',
  };
  final sleep = {
    ...source,
    'stage': 'asleepUnspecified',
    'startMs': DateTime(2026, 12, 28, 23, 30).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 7, 10).millisecondsSinceEpoch,
  };
  final run = {
    ...source,
    'kind': 'running',
    'startMs': DateTime(2026, 12, 29, 9).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 9, 45).millisecondsSinceEpoch,
    'activeMs': 2400000,
    'distanceMeters': 7500,
  };
  late JournalStore store;
  late Future<Object?> Function(MethodCall) respond;
  const workouts = HealthAccess.workoutEvents;
  const nights = HealthAccess.sleepEvents;
  const dayWorkouts = HealthAccess.selectedWorkoutEvents;
  const daySleep = HealthAccess.selectedSleepEvents;
  const historyWorkouts = HealthAccess.historyWorkoutEvents;
  const historySleep = HealthAccess.historySleepEvents;
  final previousAccess = <String>[];
  final sinks = <EventChannel, MockStreamHandlerEventSink>{};
  final ids = <EventChannel, int>{};
  final failing = <EventChannel>{};
  final silent = <EventChannel>{};
  final cancelled = <EventChannel>[];
  late List<Object>? initial;
  late List<Object> sleepRows;
  final sleepDecisions = <String, Map<String, String>>{};
  final nap = {
    ...sleep,
    'uuid': 'nap',
    'startMs': DateTime(2026, 12, 29, 13).millisecondsSinceEpoch,
    'endMs': DateTime(2026, 12, 29, 13, 25).millisecondsSinceEpoch,
  };
  const dateKey = '2026-12-29';
  final decisions = <String, String>{};
  void update({
    EventChannel channel = workouts,
    int? id,
    List<Object> added = const [],
    List<String> deleted = const [],
  }) {
    sinks[channel]!.success({
      'id': id ?? ids[channel],
      'added': added,
      'deleted': deleted,
    });
  }

  setUp(() {
    calls.clear();
    previousAccess.clear();
    decisions.clear();
    sleepDecisions.clear();
    sleepRows = [sleep];
    sinks.clear();
    ids.clear();
    failing.clear();
    silent.clear();
    cancelled.clear();
    initial = [run];
    JournalClock.debugNow = day.add(const Duration(hours: 14));
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    respond = (call) async {
      switch (call.method) {
        case 'isAvailable':
          return true;
        case 'requestedTypes':
          return previousAccess;
        case 'historyStart':
          return null;
        case 'requestAccess':
          return null;
        case 'readSleepChoices':
          return sleepDecisions[call.arguments['day']] ?? <String, String>{};
        case 'writeSleepChoices':
          sleepDecisions[call.arguments['day'] as String] =
              Map<String, String>.from(call.arguments['choices'] as Map);
          return null;
        case 'clearSleepChoices':
          sleepDecisions.clear();
          return null;
        case 'readWorkoutChoices':
          return {...decisions};
        case 'writeWorkoutChoices':
          decisions
            ..clear()
            ..addAll(
              Map<String, String>.from(call.arguments['choices'] as Map),
            );
          return null;
        case 'clearWorkoutChoices':
          decisions.clear();
          return null;
        default:
          throw StateError('Unexpected operation');
      }
    };
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      return respond(call);
    });
    addTearDown(() {
      JournalClock.debugNow = null;
      messenger.setMockMethodCallHandler(HealthAccess.channel, null);
      store.close();
    });
  });

  void mockWatches() {
    void mockWatch(
      EventChannel channel,
      String method,
      List<Object>? Function() rows,
    ) {
      messenger.setMockStreamHandler(
        channel,
        MockStreamHandler.inline(
          onListen: (args, events) {
            calls.add(MethodCall(method, args));
            ids[channel] = (args as Map)['id'] as int;
            sinks[channel] = events;
            if (silent.contains(channel)) return;
            if (failing.contains(channel)) {
              events.error(code: 'failed', message: 'private detail');
            } else if (rows() case final data?) {
              update(channel: channel, added: data);
            }
          },
          onCancel: (_) {
            cancelled.add(channel);
          },
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(channel, null));
    }

    mockWatch(workouts, 'listen', () => initial);
    mockWatch(nights, 'listenSleep', () => sleepRows);
    mockWatch(dayWorkouts, 'selectedWorkouts', () => initial);
    mockWatch(daySleep, 'selectedSleep', () => sleepRows);
    mockWatch(historyWorkouts, 'historyWorkouts', () => initial);
    mockWatch(historySleep, 'historySleep', () => sleepRows);
  }

  Future<void> open(
    WidgetTester t, {
    bool ios = true,
    bool manual = true,
    double scale = 1,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    mockWatches();
    await t.pumpWidget(Denoti(store: store, activePalette: theme));
    await t.pumpAndSettle();
    await t.choose(_key('tab-4'));
    expect(calls, isEmpty);
    if (ios) {
      expect(find.text('${s.sleep} · ${s.healthWorkouts}'), findsOneWidget);
      await t.choose(_key('settings-health'));
      if (manual) await t.choose(_key('health-manual'));
    }
  }

  Future<void> returnToDay(WidgetTester t) async {
    await t.choose(find.byTooltip(s.back));
    await t.choose(_key('tab-0'));
    expect(_key('sleep-health'), findsNothing);
    expect(_key('sport-health'), findsNothing);
  }

  Future<void> reopenPreview(WidgetTester t, HealthType type) async {
    await t.choose(_key('tab-4'));
    await t.choose(_key('settings-health'));
    await t.choose(_key('health-manual'));
    await t.choose(_key('health-${type.name}'));
    await t.choose(_key('health-read'));
  }

  testWidgets('iOS checks prior requests and reads the explicit selection', (
    t,
  ) async {
    const manual = {
      'sleep': AreaEntry(scale: AreaScale.faces, duration: 6),
      'sport': AreaEntry(scale: AreaScale.faces, walk: true, duration: 20),
    };
    store.saveDay(day, (mood: 4, note: 'Manual'), manual);
    await open(t);
    expect(calls.map((c) => c.method), ['isAvailable', 'requestedTypes']);
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNull);
    await t.choose(_key('health-sleep'));
    expect(calls, hasLength(2));
    await t.choose(_key('health-read'));
    expect(calls.map((e) => e.method), [
      'isAvailable',
      'requestedTypes',
      'requestAccess',
      'listenSleep',
    ]);
    expect(calls[2].arguments, {
      'types': ['sleep'],
    });
    expect(
      calls.last.arguments['startMs'],
      DateTime(2026, 12, 28).millisecondsSinceEpoch,
    );
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    expect(find.text(s.healthSleepStages), findsNothing);
    await t.choose(_key('health-workouts'));
    expect(find.text('Example Watch'), findsNothing);
    await t.choose(_key('health-read'));
    expect(calls[4].arguments, {
      'types': ['workouts'],
    });
    expect(find.textContaining('40 хв · 7,5 км'), findsOneWidget);
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    await t.choose(find.byTooltip(s.back));
    await t.choose(_key('settings-health'));
    await t.choose(_key('health-manual'));
    expect(find.text('Example Watch'), findsNothing);
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNull);
    expect(store.readAreasBetween(day, day)[day], manual);
    expect(store.readBetween(day, day)[day]?.note, 'Manual');
    expect(store.readDraft(day), isNull);
  }, variant: ios);

  testWidgets(
    'overlapping sources are shown separately and excluded from the total',
    (t) async {
      await open(t);
      await t.choose(_key('health-workouts'));
      initial = [
        run,
        run,
        {
          ...run,
          'uuid': 'b',
          'source': 'test.second',
          'sourceName': 'Second watch',
        },
      ];
      await t.choose(_key('health-read'));
      expect(find.text(s.healthOverlap), findsOneWidget);
      expect(find.text('${s.healthRunning} · Example Watch'), findsOneWidget);
      expect(find.text('${s.healthRunning} · Second watch'), findsOneWidget);
      expect(find.textContaining(s.healthTotal), findsNothing);
      update(deleted: ['B']);
      await t.pumpAndSettle();
      expect(find.text(s.healthOverlap), findsNothing);
      expect(find.textContaining('Second watch'), findsNothing);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      expect(calls.where((call) => call.method == 'listen'), hasLength(1));
    },
    variant: ios,
  );

  testWidgets(
    'partial data, per-type error and recovery preserve the usable preview',
    (t) async {
      await open(t, scale: 1.5, theme: AppTheme.porcelain);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-sleep'));
      sleepRows = [];
      await t.choose(_key('health-read'));
      expect(find.text(s.healthEmpty), findsOneWidget);
      expect(find.text(s.healthHelp), findsOneWidget);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      failing.add(nights);
      await t.choose(_key('health-read'));
      expect(find.text(s.healthEmpty), findsNothing);
      expect(find.text(s.healthError), findsOneWidget);
      expect(find.textContaining('private detail'), findsNothing);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      failing.remove(nights);
      sleepRows = [sleep];
      await t.choose(_key('health-read'));
      expect(find.text(s.healthHelp), findsNothing);
      expect(find.textContaining('7 год 40 хв'), findsOneWidget);
      expect(
        calls.where((call) => call.method == 'requestAccess'),
        hasLength(1),
      );
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('an unavailable device can retry without asking for access', (
    t,
  ) async {
    final normal = respond;
    respond = (_) async => false;
    await open(t, manual: false);
    expect(find.text(s.healthUnavailable), findsOneWidget);
    expect(_key('health-read'), findsNothing);
    respond = normal;
    await t.choose(find.text(s.retry));
    expect(calls.map((e) => e.method), [
      'isAvailable',
      'isAvailable',
      'requestedTypes',
    ]);
    expect(_key('health-sleep'), findsOneWidget);
  }, variant: ios);

  testWidgets('cancel avoids reads and a second attempt can succeed', (
    t,
  ) async {
    await open(t);
    final normal = respond;
    respond = (_) async => throw PlatformException(code: 'cancelled');
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    expect(find.text(s.healthCancelled), findsOneWidget);
    expect(calls.length, 3);
    respond = normal;
    await t.choose(_key('health-read'));
    expect(find.textContaining('7,5 км'), findsOneWidget);
    expect(find.text(s.healthCancelled), findsNothing);
    expect(calls.last.method, 'listen');
  }, variant: ios);

  testWidgets('leaving a pending request never starts a read', (t) async {
    await open(t);
    final response = Completer<void>();
    respond = (_) async {
      await response.future;
      return null;
    };
    await t.choose(_key('health-sleep'));
    await t.ensureVisible(_key('health-read'));
    await t.pumpAndSettle();
    await t.tap(_key('health-read'));
    await t.pump();
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNull);
    await t.tap(find.byTooltip(s.back));
    await t.pumpAndSettle();
    response.complete();
    await t.pumpAndSettle();
    expect(calls.map((e) => e.method), [
      'isAvailable',
      'requestedTypes',
      'requestAccess',
    ]);
    expect(t.takeException(), isNull);
  }, variant: ios);

  Future<void> backgroundAndResume(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
  }

  testWidgets(
    'automatic import fills previous days and refreshes the selected day',
    (t) async {
      previousAccess.addAll(['sleep', 'workouts']);
      final yesterday = DateTime(2026, 12, 28);
      final previousRun = {
        ...run,
        'uuid': 'earlier-run',
        'startMs': DateTime(2026, 12, 28, 9).millisecondsSinceEpoch,
        'endMs': DateTime(2026, 12, 28, 9, 45).millisecondsSinceEpoch,
      };
      final previousNight = {
        ...sleep,
        'uuid': 'earlier-night',
        'startMs': DateTime(2026, 12, 27, 23).millisecondsSinceEpoch,
        'endMs': DateTime(2026, 12, 28, 7, 15).millisecondsSinceEpoch,
      };
      initial = [previousRun];
      sleepRows = [previousNight, sleep];
      await open(t, manual: false, scale: 1.5);
      expect(sinks, isEmpty);
      expect(store.healthImportSettings(), isNull);
      expect(_key('health-read'), findsNothing);
      await t.choose(_key('health-connect'));
      expect(store.healthImportSettings(), (
        profile: 'local',
        sleep: true,
        workouts: true,
      ));
      expect(sinks.keys, unorderedEquals([historyWorkouts, historySleep]));
      expect(_key('health-manual'), findsNothing);
      await returnToDay(t);
      expect(find.text(s.healthNight), findsOneWidget);
      expect(find.text('07:40:00'), findsOneWidget);
      expect(_key('area-sport-health-summary'), findsNothing);
      await t.choose(_key('day-1'));
      expect(find.text(s.healthRunning), findsOneWidget);
      expect(find.text('00:40:00'), findsOneWidget);
      expect(find.text(s.healthNight), findsOneWidget);
      expect(find.text('08:15:00'), findsOneWidget);
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(_key('area-sport-duration'), findsNothing);
      expect(_key('area-sleep-duration'), findsNothing);
      update(
        channel: historyWorkouts,
        added: [
          {...previousRun, 'kind': 'swimming', 'activeMs': 1800000},
        ],
      );
      update(channel: historySleep, deleted: ['earlier-night']);
      await t.pumpAndSettle();
      expect(find.text(s.healthSwimming), findsOneWidget);
      expect(find.text('00:30:00'), findsOneWidget);
      expect(find.text(s.healthRunning), findsNothing);
      expect(find.text('00:40:00'), findsNothing);
      expect(_key('area-sleep-duration'), findsOneWidget);
      expect(_key('area-sleep-health-summary'), findsNothing);
      expect(store.readAreasBetween(yesterday, day), isEmpty);
      expect(store.readDrafts(yesterday, day), isEmpty);
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      expect(calls.where((c) => c.method == 'historySleep'), hasLength(1));
      expect(calls.where((c) => c.method == 'historyWorkouts'), hasLength(1));
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'workout import resumes automatically and disconnect keeps manual time',
    (t) async {
      const manual = {
        'sport': AreaEntry(scale: AreaScale.faces, duration: 20, note: 'Keep'),
      };
      store.saveDay(day, (mood: 4, note: 'Journal'), manual);
      await open(t, manual: false);
      expect(t.widget<FilledButton>(_key('health-connect')).onPressed, isNull);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-connect'));
      expect(sinks.keys, [historyWorkouts]);
      await returnToDay(t);
      expect(find.text('${s.healthRunning} · 40 хв'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('area-sport-health-summary'),
          matching: find.text(s.healthTotal),
        ),
        findsOneWidget,
      );
      expect(find.text('01:00:00'), findsOneWidget);
      initial = [
        {...run, 'activeMs': 1200000},
      ];
      await backgroundAndResume(t);
      expect(cancelled, [historyWorkouts]);
      expect(find.text('${s.healthRunning} · 20 хв'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('area-sport-health-summary'),
          matching: find.text(s.healthTotal),
        ),
        findsOneWidget,
      );
      expect(find.text('00:40:00'), findsOneWidget);

      await t.pumpWidget(const SizedBox.shrink());
      initial = [];
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      expect(find.text('${s.healthRunning} · 20 хв'), findsOneWidget);
      expect(calls.where((c) => c.method == 'historyWorkouts'), hasLength(3));
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      await t.choose(_key('tab-4'));
      await t.choose(_key('settings-health'));
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-connect'));
      await t.choose(find.text(s.cancel));
      expect(store.healthDays('local', day, day), isNotEmpty);
      await t.choose(_key('health-connect'));
      await t.choose(_key('health-auto-confirm'));
      await returnToDay(t);
      expect(store.healthDays('local', day, day), isEmpty);
      expect(_key('area-sport-health-summary'), findsNothing);
      expect(store.readAreasBetween(day, day)[day], manual);
      expect(store.readBetween(day, day)[day]?.note, 'Journal');
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('setup guides and an unsubmitted selection never start a query', (
    t,
  ) async {
    await open(t, scale: 1.5);
    await t.choose(_key('health-source-setup'));
    expect(find.text(s.healthGarminGuide), findsOneWidget);
    expect(find.text(s.healthSourceReview), findsOneWidget);
    for (final (app, guide) in [
      ('Strava', s.healthStravaGuide),
      ('Polar Flow', s.healthPolarGuide),
      ('Oura', s.healthOuraGuide),
      ('Garmin Connect', s.healthGarminGuide),
    ]) {
      await t.choose(find.widgetWithText(ChoiceChip, app));
      expect(find.text(guide), findsOneWidget);
      expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNull);
    }
    await t.choose(_key('health-sleep'));
    await backgroundAndResume(t);
    expect(calls.map((c) => c.method), ['isAvailable', 'requestedTypes']);
    expect(sinks, isEmpty);
    expect(t.takeException(), isNull);
  }, variant: ios);

  testWidgets(
    'a locked journal resumes the open preview only after unlocking',
    (t) async {
      const protection = MethodChannel('test.denoti.health.protection');
      messenger.setMockMethodCallHandler(
        protection,
        (call) async => {
          'accepted': true,
          'enabled': true,
          'biometric': false,
          'kind': 'none',
          'delay': 0,
          'retryAfter': 0,
        },
      );
      addTearDown(() => messenger.setMockMethodCallHandler(protection, null));
      Future<void> unlock() async {
        final field = find.descendant(
          of: _key('protection-password'),
          matching: find.byType(EditableText),
          matchRoot: true,
        );
        await t.enterText(field, 'Test journal');
        await t.pumpAndSettle();
        await t.choose(_key('protection-open'));
      }

      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      mockWatches();
      await t.pumpWidget(Denoti(store: store, protectionChannel: protection));
      await t.pumpAndSettle();
      await unlock();
      await t.choose(_key('tab-4'));
      await t.choose(_key('settings-health'));
      await t.choose(_key('health-manual'));
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      expect(find.text('Example Watch'), findsOneWidget);
      sleepRows = [nap];
      await backgroundAndResume(t);
      expect(cancelled, [nights]);
      expect(calls.where((c) => c.method == 'listenSleep'), hasLength(1));
      expect(find.text('Example Watch', skipOffstage: false), findsNothing);
      await unlock();
      expect(find.textContaining('25 хв'), findsOneWidget);
      expect(calls.where((c) => c.method == 'listenSleep'), hasLength(2));
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
    },
    variant: ios,
  );

  testWidgets(
    'returning from Garmin refreshes only the open preview without prompting again',
    (t) async {
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      expect(find.text('Example Watch'), findsOneWidget);
      final oldId = ids[nights];
      sleepRows = [
        {...sleep, 'source': 'garmin', 'sourceName': 'Garmin Connect'},
      ];
      await backgroundAndResume(t);
      expect(find.text('Example Watch'), findsNothing);
      expect(find.text('Garmin Connect'), findsOneWidget);
      expect(ids[nights], isNot(oldId));
      expect(cancelled, [nights]);
      expect(calls.map((c) => c.method), [
        'isAvailable',
        'requestedTypes',
        'requestAccess',
        'listenSleep',
        'listenSleep',
      ]);
      expect(sleepDecisions, isEmpty);
    },
    variant: ios,
  );

  testWidgets('a pending read cannot restore the preview after backgrounding', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-sleep'));
    silent.add(nights);
    await t.ensureVisible(_key('health-read'));
    await t.pumpAndSettle();
    await t.tap(_key('health-read'));
    await t.pump();
    expect(calls.last.method, 'listenSleep');
    await backgroundAndResume(t);
    expect(cancelled, [nights]);
    update(channel: nights, added: [sleep]);
    await t.pumpAndSettle();
    expect(find.text('Example Watch'), findsNothing);
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNotNull);
    expect(calls, hasLength(4));
  }, variant: ios);

  testWidgets('workouts change without polling or duplicating walking time', (
    t,
  ) async {
    initial = [];
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    expect(find.text(s.healthEmpty), findsOneWidget);
    await t.pump(const Duration(minutes: 5));
    expect(calls, hasLength(4));
    expect(cancelled, isEmpty);
    final walk = {
      ...source,
      'uuid': 'walk',
      'kind': 'walking',
      'startMs': DateTime(2026, 12, 29, 8).millisecondsSinceEpoch,
      'endMs': DateTime(2026, 12, 29, 8, 20).millisecondsSinceEpoch,
      'activeMs': 1200000,
    };
    update(added: [run, walk, walk]);
    await t.pumpAndSettle();
    expect(find.text('Разом · 1 год'), findsOneWidget);
    expect(find.text('Ходьба · 20 хв'), findsOneWidget);
    expect(find.text('Ходьба · Example Watch'), findsOneWidget);
    update(
      added: [
        {...run, 'kind': 'strength', 'activeMs': 1800000},
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Разом · 50 хв'), findsOneWidget);
    expect(find.textContaining(s.healthStrength), findsOneWidget);
    update(deleted: ['walk', 'a']);
    await t.pumpAndSettle();
    expect(find.text(s.healthEmpty), findsOneWidget);
    expect(find.textContaining(s.healthTotal), findsNothing);
    expect(calls, hasLength(4));
    await t.choose(find.byTooltip(s.back));
    expect(cancelled, [workouts]);
    expect(store.readDraft(day), isNull);
  }, variant: ios);

  testWidgets('Strava and Polar filters preserve cross-source decisions', (
    t,
  ) async {
    initial = [
      {...run, 'source': 'test.polar', 'sourceName': 'Polar Flow'},
      {...run, 'uuid': 'b', 'source': 'test.strava', 'sourceName': 'Strava'},
    ];
    await open(t, scale: 1.5, theme: AppTheme.porcelain);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    await t.choose(find.widgetWithText(ChoiceChip, 'Strava'));
    expect(find.text('${s.healthRunning} · Polar Flow'), findsNothing);
    expect(find.text('${s.healthRunning} · Strava'), findsOneWidget);
    expect(find.textContaining('40 хв · 7,5 км'), findsOneWidget);
    expect(find.text(s.healthWorkoutDuplicate), findsOneWidget);
    expect(decisions, isEmpty);
    await t.choose(_key('health-add-1'));
    expect(decisions, {'a': 'skipped', 'b': 'accepted'});
    expect(_key('health-skipped'), findsNothing);
    await t.choose(find.widgetWithText(ChoiceChip, 'Polar Flow'));
    await t.choose(_key('health-skipped'));
    await t.choose(_key('health-add-0'));
    expect(find.text(s.healthReplace), findsOneWidget);
    expect(decisions['b'], 'accepted');
    await t.choose(_key('health-confirm-0'));
    expect(decisions, {'a': 'accepted', 'b': 'skipped'});
    update(deleted: ['a']);
    await t.pumpAndSettle();
    expect(find.text(s.healthAllSources), findsNothing);
    expect(find.text('${s.healthRunning} · Strava'), findsOneWidget);
    expect(calls.where((call) => call.method == 'listen'), hasLength(1));
    expect(t.takeException(), isNull);
  }, variant: ios);

  testWidgets(
    'sleep and workout filters are independent and reset on backgrounding',
    (t) async {
      store.restoreArea('sleep');
      initial = [
        {...run, 'source': 'test.strava', 'sourceName': 'Strava'},
        {
          ...run,
          'uuid': 'b',
          'source': 'test.polar',
          'sourceName': 'Polar Flow',
        },
      ];
      sleepRows = [
        {...sleep, 'source': 'test.oura', 'sourceName': 'Oura'},
        {
          ...sleep,
          'uuid': 'b',
          'source': 'test.polar',
          'sourceName': 'Polar Flow',
        },
      ];
      await open(t);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      await t.choose(find.widgetWithText(ChoiceChip, 'Oura'));
      expect(_key('health-sleep-add-1'), findsNothing);
      expect(_key('health-add-1'), findsOneWidget);
      await t.choose(find.widgetWithText(ChoiceChip, 'Strava'));
      expect(_key('health-sleep-add-1'), findsNothing);
      expect(_key('health-add-1'), findsNothing);
      await backgroundAndResume(t);
      expect(_key('health-sleep-add-1'), findsOneWidget);
      expect(_key('health-add-1'), findsOneWidget);
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      expect(decisions, isEmpty);
      expect(sleepDecisions, isEmpty);
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('two routes for one Garmin run and a timer count only once', (
    t,
  ) async {
    final timer = WorkTarget.area('sport', day);
    store
      ..startWorkTimer(timer, now: day.add(const Duration(hours: 9)))
      ..pauseWorkTimer(
        timer,
        now: day.add(const Duration(hours: 9, minutes: 40)),
      );
    final garmin = {...run, 'source': 'garmin', 'sourceName': 'Garmin Connect'};
    initial = [
      {
        ...garmin,
        'uuid': 'walk',
        'kind': 'walking',
        'startMs': day.add(const Duration(hours: 8)).millisecondsSinceEpoch,
        'endMs': day
            .add(const Duration(hours: 8, minutes: 20))
            .millisecondsSinceEpoch,
        'activeMs': 1200000,
        'distanceMeters': 1300,
      },
      garmin,
      {...run, 'uuid': 'strava', 'source': 'strava', 'sourceName': 'Strava'},
    ];
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    expect(find.text(s.healthWorkoutDuplicate), findsOneWidget);
    expect(decisions, isEmpty);
    for (final index in [0, 1]) {
      await t.choose(_key('health-add-$index'));
      expect(find.text('${s.workTimer} · 40 хв'), findsOneWidget);
      await t.choose(_key('health-confirm-$index'));
    }
    expect(decisions, {
      'walk': 'accepted',
      'a': 'accepted',
      'strava': 'skipped',
    });
    expect(find.text(s.healthWorkoutDuplicate), findsNothing);
    await returnToDay(t);

    void expectDay() {
      expect(find.text('${s.healthFrom} · 1 год'), findsOneWidget);
      expect(find.text('${s.healthWalking} · 20 хв'), findsOneWidget);
      expect(find.textContaining('Strava'), findsNothing);
      expect(store.workTimer(timer)?.accumulated, const Duration(minutes: 40));
      expect(store.readAreasBetween(day, day), isEmpty);
    }

    expectDay();
    await backgroundAndResume(t);
    expectDay();
    expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
  }, variant: ios);

  testWidgets(
    'Sport adds a local total without changing manual time or timer',
    (t) async {
      const manual = {
        'sport': AreaEntry(
          scale: AreaScale.faces,
          rating: 4,
          note: 'Keep',
          duration: 20,
        ),
      };
      final target = WorkTarget.area('sport', day);
      store
        ..saveDay(day, (mood: 4, note: 'Manual'), manual)
        ..startWorkTimer(target, now: day.add(const Duration(hours: 8)))
        ..pauseWorkTimer(
          target,
          now: day.add(const Duration(hours: 8, minutes: 10)),
        );
      await open(t, scale: 1.5, theme: AppTheme.porcelain);
      await t.choose(_key('health-workouts'));
      expect(calls.where((c) => c.method == 'requestAccess'), isEmpty);
      await t.choose(_key('health-read'));
      await t.choose(_key('health-add-0'));
      expect(find.text(s.healthConflict), findsOneWidget);
      expect(find.text('${s.healthManual} · 20 хв'), findsOneWidget);
      expect(find.text('${s.workTimer} · 10 хв'), findsOneWidget);
      expect(decisions, isEmpty);
      await t.choose(_key('health-confirm-0'));
      expect(decisions, {'a': 'accepted'});
      expect(find.text(s.healthAdded), findsOneWidget);
      await returnToDay(t);
      expect(find.text('${s.healthFrom} · 40 хв'), findsOneWidget);
      expect(find.text('Разом · 1 год'), findsOneWidget);
      expect(calls.last.arguments['ids'], ['a']);
      expect(store.readAreasBetween(day, day)[day], manual);
      expect(store.workTimer(target)?.accumulated, const Duration(minutes: 10));
      expect(store.readDraft(day), isNull);
      await reopenPreview(t, HealthType.workouts);
      expect(_key('health-add-0'), findsNothing);
      await t.choose(_key('health-undo-0'));
      await returnToDay(t);
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(decisions, isEmpty);
      expect(store.readAreasBetween(day, day)[day], manual);
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'keep manual remembers the decision and keeps an invalid draft intact',
    (t) async {
      const draft = DaySnapshot(
        entry: (mood: null, note: 'Draft'),
        areas: {
          'sport': AreaEntry(
            scale: AreaScale.faces,
            duration: 1441,
            note: 'Preserve',
          ),
        },
      );
      store.writeDraft(day, draft);
      await open(t);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-add-0'));
      await t.choose(_key('health-keep-0'));
      expect(decisions, {'a': 'skipped'});
      await t.choose(_key('health-read'));
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(_key('health-skipped'), findsOneWidget);
      await t.choose(_key('health-clear'));
      expect(decisions, isNotEmpty);
      await t.choose(_key('health-clear-confirm'));
      expect(decisions, isEmpty);
      expect(store.readDraft(day)?.sameJournalAs(draft), isTrue);
      expect(store.readAreasBetween(day, day), isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'a hidden Sport area and replacing a duplicate both require a choice',
    (t) async {
      store.removeArea('sport');
      initial = [
        run,
        {...run, 'uuid': 'b', 'source': 'second', 'sourceName': 'Second'},
      ];
      await open(t);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      expect(_key('health-add-0'), findsNothing);
      expect(store.listAreas().any((a) => a.id == 'sport'), isFalse);
      await t.choose(_key('health-show-sport'));
      expect(
        store.listAreas().any((a) => a.id == 'sport' && a.visible),
        isTrue,
      );
      await t.choose(_key('health-add-0'));
      expect(decisions, {'a': 'accepted', 'b': 'skipped'});
      expect(find.text(s.healthOverlap), findsNothing);
      await t.choose(_key('health-skipped'));
      await t.choose(_key('health-add-1'));
      expect(find.text(s.healthReplace), findsOneWidget);
      expect(decisions['a'], 'accepted');
      await t.choose(_key('health-confirm-1'));
      expect(decisions, {'a': 'skipped', 'b': 'accepted'});
      expect(find.text(s.healthAdded), findsOneWidget);
      expect(store.readDraft(day), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'a removed workout cancels pending confirmation and failed saves can retry',
    (t) async {
      store.saveDay(
        day,
        (mood: null, note: ''),
        const {'sport': AreaEntry(scale: AreaScale.faces, walk: true)},
      );
      await open(t);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-add-0'));
      expect(_key('health-confirm-0'), findsOneWidget);
      update(deleted: ['a']);
      await t.pumpAndSettle();
      expect(_key('health-confirm-0'), findsNothing);
      expect(decisions, isEmpty);
      update(added: [run]);
      await t.pumpAndSettle();
      final normal = respond;
      respond = (call) async {
        if (call.method == 'writeWorkoutChoices') {
          throw PlatformException(code: 'failed', message: 'secret');
        }
        return normal(call);
      };
      await t.choose(_key('health-skip-0'));
      expect(find.text(s.saveError), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      expect(decisions, isEmpty);
      respond = normal;
      await t.waitForSaveErrorToClear();
      await t.choose(_key('health-skip-0'));
      expect(decisions, {'a': 'skipped'});
    },
    variant: ios,
  );

  Future<void> addRunToDay(WidgetTester t) async {
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    await t.choose(_key('health-add-0'));
    if (_key('health-confirm-0').evaluate().isNotEmpty) {
      await t.choose(_key('health-confirm-0'));
    }
    expect(decisions, {'a': 'accepted'});
    await returnToDay(t);
    expect(find.textContaining('Example Watch'), findsOneWidget);
  }

  testWidgets(
    'empty reads remove stale totals without inferring denial or erasing the choice',
    (t) async {
      const manual = {'sport': AreaEntry(scale: AreaScale.faces, duration: 20)};
      store.saveDay(day, (mood: 4, note: 'Keep'), manual);
      await addRunToDay(t);
      expect(find.text('Разом · 1 год'), findsOneWidget);
      initial = [];
      await backgroundAndResume(t);
      expect(find.text(s.healthMissing), findsOneWidget);
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(find.text('Разом · 1 год'), findsNothing);
      expect(find.text(s.healthError), findsNothing);
      expect(decisions, {'a': 'accepted'});
      initial = [run, run];
      await backgroundAndResume(t);
      expect(find.text(s.healthMissing), findsNothing);
      expect(find.text('Разом · 1 год'), findsOneWidget);
      expect(find.textContaining('Example Watch'), findsOneWidget);
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      expect(store.readAreasBetween(day, day)[day], manual);
    },
    variant: ios,
  );

  testWidgets(
    'clear just this day works offline and without HealthKit access',
    (t) async {
      await addRunToDay(t);
      final normal = respond;
      respond = (call) async =>
          call.method == 'isAvailable' ? false : normal(call);
      await t.choose(_key('tab-4'));
      await t.choose(_key('settings-health'));
      expect(find.text(s.healthUnavailable), findsOneWidget);
      await t.choose(_key('health-clear-day'));
      await t.choose(find.text(s.cancel));
      expect(decisions, {'a': 'accepted'});
      await t.choose(_key('health-clear-day'));
      await t.choose(_key('health-clear-confirm'));
      expect(decisions, isEmpty);
      expect(
        calls.where((call) => call.method == 'clearWorkoutChoices'),
        isEmpty,
      );
      expect(
        calls
            .lastWhere((call) => call.method == 'writeWorkoutChoices')
            .arguments['day'],
        '2026-12-29',
      );
      await returnToDay(t);
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(find.text(s.healthMissing), findsNothing);
      expect(store.readDraft(day), isNull);
      expect(store.readAreasBetween(day, day), isEmpty);
    },
    variant: ios,
  );

  testWidgets(
    'reading a selected day can retry without exposing errors or opening authorization',
    (t) async {
      await addRunToDay(t);
      failing.add(dayWorkouts);
      await backgroundAndResume(t);
      expect(find.textContaining('Example Watch'), findsNothing);
      expect(find.textContaining('private detail'), findsNothing);
      expect(find.text(s.healthError), findsOneWidget);
      failing.remove(dayWorkouts);
      await t.choose(_key('sport-health-retry'));
      expect(find.textContaining('Example Watch'), findsOneWidget);
      expect(
        calls.where((call) => call.method == 'requestAccess'),
        hasLength(1),
      );
      expect(decisions, {'a': 'accepted'});
    },
    variant: ios,
  );

  testWidgets('an edit after an import persists just the typed duration', (
    t,
  ) async {
    await addRunToDay(t);
    final input = _key('area-sport-duration');
    await Scrollable.ensureVisible(t.element(input), alignment: .5);
    await t.pumpAndSettle();
    await t.enterText(input, '15');
    await t.pumpAndSettle();
    expect(find.text('Разом · 55 хв'), findsOneWidget);
    final sport = store.readAreasBetween(day, day)[day]!['sport']!;
    expect(sport.duration, 15);
    expect(sport.walk, isFalse);
    expect(sport.note, isEmpty);
    expect(sport.allAnswers, isEmpty);
    expect(store.readDraft(day), isNull);
  }, variant: ios);

  testWidgets(
    'large text and assistive actions distinguish overlapping sources',
    (t) async {
      await open(t, scale: 2);
      initial = [
        run,
        {...run, 'uuid': 'b', 'source': 'second', 'sourceName': 'Second watch'},
      ];
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      for (final (index, device) in ['Example Watch', 'Second watch'].indexed) {
        final button = _key('health-add-$index');
        await Scrollable.ensureVisible(t.element(button), alignment: .5);
        await t.pumpAndSettle();
        final label = t.getSemantics(button).label;
        expect(label, contains(s.healthAdd));
        expect(label, contains(device));
        expect(label, contains(s.healthRunning));
        expect(label, contains('09:00'));
      }
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  Future<void> openSleep(WidgetTester t) async {
    store.restoreArea('sleep');
    await open(t);
    await t.choose(_key('health-sleep'));
    expect(calls.map((c) => c.method), ['isAvailable', 'requestedTypes']);
    await t.choose(_key('health-read'));
    expect(calls.firstWhere((c) => c.method == 'requestAccess').arguments, {
      'types': ['sleep'],
    });
  }

  testWidgets(
    'Oura stages and Polar sleep remain independent on the same night',
    (t) async {
      final oura = {...sleep, 'source': 'test.oura', 'sourceName': 'Oura'};
      sleepRows = [
        oura,
        {
          ...oura,
          'uuid': 'deep',
          'stage': 'asleepDeep',
          'endMs': day.add(const Duration(minutes: 30)).millisecondsSinceEpoch,
        },
        {
          ...oura,
          'uuid': 'rem',
          'stage': 'asleepREM',
          'startMs': day.add(const Duration(hours: 6)).millisecondsSinceEpoch,
        },
        {
          ...sleep,
          'uuid': 'polar',
          'source': 'test.polar',
          'sourceName': 'Polar Flow',
        },
      ];
      await openSleep(t);
      await t.choose(find.widgetWithText(ChoiceChip, 'Polar Flow'));
      expect(find.text(s.healthSleepStages), findsNothing);
      expect(find.text(s.healthSleepOverlap), findsOneWidget);
      expect(_key('health-sleep-add-0'), findsNothing);
      await t.choose(find.widgetWithText(ChoiceChip, 'Oura'));
      void expectStages() {
        expect(find.text(s.healthSleepStages), findsOneWidget);
        expect(find.text('${s.healthSleepDeep} · 1 год'), findsOneWidget);
        expect(find.text('${s.healthSleepREM} · 1 год 10 хв'), findsOneWidget);
        expect(
          find.text('${s.healthSleepUnspecified} · 5 год 30 хв'),
          findsOneWidget,
        );
        expect(find.textContaining('7 год 40 хв'), findsOneWidget);
      }

      expectStages();
      await t.choose(_key('health-sleep-add-0'));
      expect(sleepDecisions[dateKey], {
        'a,deep,rem': 'night',
        'polar': 'skipped',
      });
      await t.choose(find.widgetWithText(ChoiceChip, s.healthAllSources));
      expect(_key('health-sleep-skipped'), findsOneWidget);
      await returnToDay(t);
      expect(find.textContaining('7 год 40 хв'), findsOneWidget);
      expect(find.text(s.healthSleepStages), findsNothing);
      expect(find.text('Polar Flow'), findsNothing);
      expect(find.text('Oura'), findsOneWidget);
      expect(
        calls.where((call) => call.method == 'requestAccess'),
        hasLength(1),
      );
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('a new wake interval invalidates a pending sleep confirmation', (
    t,
  ) async {
    const manual = {'sleep': AreaEntry(scale: AreaScale.faces, duration: 6)};
    store.saveDay(day, (mood: 4, note: 'Keep'), manual);
    await openSleep(t);
    await t.choose(_key('health-sleep-add-0'));
    expect(_key('health-sleep-confirm-0'), findsOneWidget);
    update(
      channel: nights,
      added: [
        {
          ...sleep,
          'uuid': 'wake',
          'stage': 'awake',
          'startMs': day.millisecondsSinceEpoch,
          'endMs': day.add(const Duration(minutes: 20)).millisecondsSinceEpoch,
        },
      ],
    );
    await t.pumpAndSettle();
    expect(_key('health-sleep-confirm-0'), findsNothing);
    expect(find.textContaining('7 год 20 хв'), findsOneWidget);
    expect(sleepDecisions, isEmpty);
    await t.choose(_key('health-sleep-add-0'));
    await t.choose(_key('health-sleep-confirm-0'));
    expect(sleepDecisions[dateKey], {'a,wake': 'night'});
    expect(store.readAreasBetween(day, day)[day], manual);
  }, variant: ios);

  testWidgets(
    'day cards react independently to confirmed deletions and reject new IDs',
    (t) async {
      store.restoreArea('sleep');
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-sleep-add-0'));
      await t.choose(_key('health-add-0'));
      await returnToDay(t);
      expect(cancelled, unorderedEquals([workouts, nights]));
      expect(find.text('${s.healthNight} · 7 год 40 хв'), findsOneWidget);
      expect(find.text('${s.healthFrom} · 40 хв'), findsOneWidget);
      update(channel: daySleep, added: [nap], deleted: ['a']);
      await t.pumpAndSettle();
      expect(find.text(s.healthSleepMissing), findsOneWidget);
      expect(find.textContaining('7 год 40 хв'), findsNothing);
      expect(find.textContaining('25 хв'), findsNothing);
      expect(find.text('${s.healthFrom} · 40 хв'), findsOneWidget);
      update(channel: daySleep, added: [sleep]);
      update(
        channel: dayWorkouts,
        deleted: ['a'],
        added: [
          {...run, 'uuid': 'later'},
        ],
      );
      await t.pumpAndSettle();
      expect(find.text(s.healthSleepMissing), findsNothing);
      expect(find.text('${s.healthNight} · 7 год 40 хв'), findsOneWidget);
      expect(find.text(s.healthMissing), findsOneWidget);
      expect(find.text('${s.healthFrom} · 40 хв'), findsNothing);
      expect(sleepDecisions[dateKey], {'a': 'night'});
      expect(decisions, {'a': 'accepted'});
      expect(calls.where((c) => c.method == 'selectedSleep'), hasLength(1));
      expect(calls.where((c) => c.method == 'selectedWorkouts'), hasLength(1));
      await t.choose(_key('tab-4'));
      expect(
        cancelled,
        unorderedEquals([workouts, nights, daySleep, dayWorkouts]),
      );
    },
    variant: ios,
  );

  testWidgets(
    'sleep timeout leaves the workout stream active without polling',
    (t) async {
      silent.add(nights);
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-workouts'));
      await t.ensureVisible(_key('health-read'));
      await t.pumpAndSettle();
      await t.tap(_key('health-read'));
      await t.pump();
      await t.pump(const Duration(seconds: 16));
      await t.pumpAndSettle();
      expect(find.text(s.healthError), findsOneWidget);
      expect(cancelled, [nights]);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      update(deleted: ['a']);
      await t.pumpAndSettle();
      expect(find.text(s.healthEmpty), findsOneWidget);
      expect(find.textContaining('7,5 км'), findsNothing);
      expect(calls.where((c) => c.method == 'listen'), hasLength(1));
    },
    variant: ios,
  );

  testWidgets(
    'a hidden sleep area requires opt-in before a night and a nap can be added independently',
    (t) async {
      sleepRows = [sleep, nap];
      await open(t, scale: 1.5, theme: AppTheme.porcelain);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      expect(_key('health-sleep-add-0'), findsNothing);
      expect(find.text(s.healthNight), findsOneWidget);
      expect(find.text(s.healthNap), findsOneWidget);
      await t.choose(_key('health-show-sleep'));
      await t.choose(_key('health-sleep-add-0'));
      expect(sleepDecisions[dateKey], {'a': 'night'});
      await t.choose(_key('health-sleep-add-1'));
      expect(sleepDecisions[dateKey], {'a': 'night', 'nap': 'nap'});
      await returnToDay(t);
      expect(find.text('${s.healthNight} · 7 год 40 хв'), findsOneWidget);
      expect(find.text('${s.healthNap} · 25 хв'), findsOneWidget);
      expect(find.text('${s.healthTotal} · 8 год 5 хв'), findsOneWidget);
      expect(store.readAreasBetween(day, day), isEmpty);
      expect(store.readDraft(day), isNull);
      expect(t.takeException(), isNull);
    },
    variant: ios,
  );

  testWidgets('choosing another source replaces only the overlapping night', (
    t,
  ) async {
    sleepRows = [
      sleep,
      {
        ...sleep,
        'uuid': 'g',
        'source': 'other',
        'sourceName': 'Other device',
        'startMs': DateTime(2026, 12, 28, 23, 40).millisecondsSinceEpoch,
      },
      nap,
    ];
    await openSleep(t);
    expect(find.text(s.healthSleepOverlap), findsOneWidget);
    await t.choose(_key('health-sleep-add-2'));
    await t.choose(_key('health-sleep-add-0'));
    expect(sleepDecisions[dateKey], {
      'a': 'night',
      'g': 'skipped',
      'nap': 'nap',
    });
    await t.choose(_key('health-sleep-skipped'));
    await t.choose(_key('health-sleep-add-1'));
    expect(find.text(s.healthSleepReplace), findsOneWidget);
    expect(sleepDecisions[dateKey]!['a'], 'night');
    await t.choose(_key('health-sleep-confirm-1'));
    expect(sleepDecisions[dateKey], {
      'g': 'night',
      'a': 'skipped',
      'nap': 'nap',
    });
    await returnToDay(t);
    expect(find.text('${s.healthNight} · 7 год 30 хв'), findsOneWidget);
    expect(find.text('${s.healthTotal} · 7 год 55 хв'), findsOneWidget);
    expect(find.text('Other device'), findsOneWidget);
  }, variant: ios);

  testWidgets(
    'manual data stays separate when adding, relabelling and removing sleep',
    (t) async {
      const manual = {
        'sleep': AreaEntry(
          scale: AreaScale.faces,
          rating: 4,
          duration: 6,
          note: 'Keep my note',
        ),
      };
      store.saveDay(day, (mood: 3, note: 'Keep'), manual);
      await openSleep(t);
      await t.choose(_key('health-sleep-add-0'));
      expect(find.text(s.healthSleepManual), findsOneWidget);
      expect(find.text('${s.healthManual} · 6 год'), findsOneWidget);
      expect(sleepDecisions, isEmpty);
      await t.choose(_key('health-sleep-confirm-0'));
      await t.choose(_key('health-sleep-kind-0'));
      await returnToDay(t);
      expect(find.text('${s.healthNap} · 7 год 40 хв'), findsOneWidget);
      expect(find.textContaining('13 год 40 хв'), findsNothing);
      expect(store.readAreasBetween(day, day)[day], manual);
      await reopenPreview(t, HealthType.sleep);
      expect(_key('health-sleep-add-0'), findsNothing);
      expect(find.text(s.healthNap), findsOneWidget);
      await t.choose(_key('health-sleep-undo-0'));
      expect(sleepDecisions[dateKey], isEmpty);
      expect(store.readAreasBetween(day, day)[day], manual);
      expect(store.readDraft(day), isNull);
    },
    variant: ios,
  );

  testWidgets(
    'keeping a manual sleep draft suppresses a duplicate without rewriting it',
    (t) async {
      store.restoreArea('sleep');
      const draft = DaySnapshot(
        areas: {
          'sleep': AreaEntry(
            scale: AreaScale.faces,
            duration: 25,
            note: 'Draft',
          ),
        },
      );
      store.writeDraft(day, draft);
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-sleep-add-0'));
      await t.choose(_key('health-sleep-keep-0'));
      await t.choose(_key('health-read'));
      expect(_key('health-sleep-skipped'), findsOneWidget);
      expect(find.text('Example Watch'), findsNothing);
      expect(sleepDecisions[dateKey], {'a': 'skipped'});
      expect(store.readDraft(day)?.sameJournalAs(draft), isTrue);
    },
    variant: ios,
  );

  testWidgets(
    'lost access hides stale sleep and a day reset never touches workouts',
    (t) async {
      await openSleep(t);
      await t.choose(_key('health-sleep-add-0'));
      await returnToDay(t);
      expect(find.text('${s.healthNight} · 7 год 40 хв'), findsOneWidget);
      sleepRows = [];
      await backgroundAndResume(t);
      expect(find.text(s.healthSleepMissing), findsOneWidget);
      expect(find.textContaining('7 год 40 хв'), findsNothing);
      expect(sleepDecisions[dateKey], {'a': 'night'});
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      final normal = respond;
      respond = (call) async =>
          call.method == 'isAvailable' ? false : normal(call);
      await t.choose(_key('tab-4'));
      await t.choose(_key('settings-health'));
      await t.choose(_key('health-clear-sleep-day'));
      await t.choose(_key('health-clear-confirm'));
      expect(sleepDecisions[dateKey], isEmpty);
      expect(calls.where((c) => c.method == 'requestAccess'), hasLength(1));
      expect(
        calls.where(
          (c) =>
              c.method == 'writeWorkoutChoices' ||
              c.method == 'clearWorkoutChoices',
        ),
        isEmpty,
      );
    },
    variant: ios,
  );

  testWidgets(
    'a night already assigned before travelling cannot be added to a second day',
    (t) async {
      store.restoreArea('sleep');
      await open(t);
      store.localJournalGeneration(create: true);
      sleepDecisions['2026-12-28'] = {'a': 'night'};
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      expect(find.textContaining(s.healthAdded), findsOneWidget);
      expect(_key('health-sleep-add-0'), findsNothing);
      update(
        channel: nights,
        added: [
          {...sleep, 'uuid': 'deep', 'stage': 'asleepDeep'},
        ],
      );
      await t.pumpAndSettle();
      expect(find.textContaining(s.healthAdded), findsOneWidget);
      expect(_key('health-sleep-add-0'), findsNothing);
      expect(sleepDecisions.containsKey(dateKey), isFalse);
      expect(calls.where((c) => c.method == 'listenSleep'), hasLength(1));
    },
    variant: ios,
  );

  testWidgets(
    'failed sleep decisions can retry without exposing details or discarding a workout',
    (t) async {
      store.restoreArea('sleep');
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-add-0'));
      final normal = respond;
      respond = (call) async {
        if (call.method == 'writeSleepChoices') {
          throw PlatformException(
            code: 'failed',
            message: 'private sleep data',
          );
        }
        return normal(call);
      };
      await t.choose(_key('health-sleep-add-0'));
      expect(find.text(s.saveError), findsOneWidget);
      expect(find.textContaining('private sleep data'), findsNothing);
      expect(sleepDecisions, isEmpty);
      respond = normal;
      await t.waitForSaveErrorToClear();
      await t.choose(_key('health-sleep-add-0'));
      expect(sleepDecisions[dateKey], {'a': 'night'});
      await t.choose(_key('health-clear-sleep-day'));
      await t.choose(_key('health-clear-confirm'));
      expect(sleepDecisions[dateKey], isEmpty);
      expect(decisions, {'a': 'accepted'});
    },
    variant: ios,
  );

  testWidgets('backgrounding stops workouts and discards late events', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    final oldId = ids[workouts];
    initial = [];
    expect(find.textContaining('7,5 км'), findsOneWidget);
    await backgroundAndResume(t);
    expect(cancelled, [workouts]);
    expect(calls.map((c) => c.method), [
      'isAvailable',
      'requestedTypes',
      'requestAccess',
      'listen',
      'listen',
    ]);
    expect(find.textContaining('7,5 км'), findsNothing);
    expect(ids[workouts], isNot(oldId));
    update(id: oldId, added: [run]);
    await t.pumpAndSettle();
    expect(find.text(s.healthEmpty), findsOneWidget);
    await t.choose(_key('health-workouts'));
    expect(cancelled, [workouts, workouts]);
  }, variant: ios);

  testWidgets('workout failure drops stale totals and preserves sleep', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-sleep'));
    await t.choose(_key('health-read'));
    expect(find.textContaining('7,5 км'), findsOneWidget);
    sinks[workouts]!.success({'id': ids[workouts], 'error': 'failed'});
    await t.pumpAndSettle();
    expect(find.textContaining('7,5 км'), findsNothing);
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    expect(find.text(s.healthError), findsOneWidget);
    expect(cancelled, [workouts]);
    await t.choose(_key('health-read'));
    expect(find.textContaining('7,5 км'), findsOneWidget);
    expect(find.text(s.healthError), findsNothing);
  }, variant: ios);

  testWidgets('timeout only applies to the first workout batch', (t) async {
    initial = null;
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.ensureVisible(_key('health-read'));
    await t.pumpAndSettle();
    await t.tap(_key('health-read'));
    await t.pump();
    await t.pump(const Duration(seconds: 16));
    await t.pumpAndSettle();
    expect(find.text(s.healthError), findsOneWidget);
    expect(cancelled, [workouts]);
  }, variant: ios);

  testWidgets(
    'changing the date clears results and reads only after confirmation',
    (t) async {
      await open(t);
      await t.choose(_key('health-workouts'));
      await t.choose(_key('health-read'));
      await t.choose(_key('health-date'));
      await t.tap(find.text('28').last);
      await t.pumpAndSettle();
      await t.tap(find.text(s.done).last);
      await t.pumpAndSettle();
      expect(find.textContaining('7,5 км'), findsNothing);
      expect(calls, hasLength(4));
      expect(cancelled, [workouts]);
      await t.choose(_key('health-read'));
      expect(
        calls.last.arguments['startMs'],
        DateTime(2026, 12, 28).millisecondsSinceEpoch,
      );
      expect(find.text(s.healthEmpty), findsOneWidget);
    },
    variant: ios,
  );

  testWidgets(
    'other platforms do not offer iOS HealthKit',
    (t) async {
      await open(t, ios: false);
      expect(_key('settings-health'), findsNothing);
      expect(calls, isEmpty);
    },
    variant: TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );
}
