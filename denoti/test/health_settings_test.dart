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
  late MockStreamHandlerEventSink changes;
  late int watchId;
  late List<Object>? initial;
  int stopped = 0;

  void update({
    List<Object> added = const [],
    List<String> deleted = const [],
  }) {
    changes.success({'id': watchId, 'added': added, 'deleted': deleted});
  }

  setUp(() {
    calls.clear();
    stopped = 0;
    initial = [run];
    JournalClock.debugNow = day.add(const Duration(hours: 14));
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    respond = (call) async => switch (call.method) {
      'isAvailable' => true,
      'requestAccess' => null,
      'readSamples' => [sleep],
      _ => throw StateError('Unexpected operation'),
    };
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      return respond(call);
    });
    messenger.setMockStreamHandler(
      HealthAccess.workoutEvents,
      MockStreamHandler.inline(
        onListen: (args, events) {
          calls.add(MethodCall('listen', args));
          watchId = (args as Map)['id'] as int;
          changes = events;
          if (initial case final rows?) update(added: rows);
        },
        onCancel: (_) => stopped++,
      ),
    );
    addTearDown(() {
      JournalClock.debugNow = null;
      messenger.setMockMethodCallHandler(HealthAccess.channel, null);
      messenger.setMockStreamHandler(HealthAccess.workoutEvents, null);
      store.close();
    });
  });

  Future<void> open(
    WidgetTester t, {
    bool ios = true,
    double scale = 1,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store, activePalette: theme));
    await t.pumpAndSettle();
    await t.choose(_key('tab-4'));
    expect(calls, isEmpty);
    if (ios) await t.choose(_key('settings-health'));
  }

  testWidgets('iOS checks availability only and reads the explicit selection', (
    t,
  ) async {
    const manual = {
      'sleep': AreaEntry(scale: AreaScale.faces, duration: 6),
      'sport': AreaEntry(scale: AreaScale.faces, walk: true, duration: 20),
    };
    store.saveDay(day, (mood: 4, note: 'Manual'), manual);
    await open(t);
    expect(calls.single.method, 'isAvailable');
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNull);
    await t.choose(_key('health-sleep'));
    expect(calls, hasLength(1));
    await t.choose(_key('health-read'));
    expect(calls.map((e) => e.method), [
      'isAvailable',
      'requestAccess',
      'readSamples',
    ]);
    expect(calls[1].arguments, {
      'types': ['sleep'],
    });
    expect(calls.last.arguments['type'], 'sleep');
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    await t.choose(_key('health-workouts'));
    expect(find.text('Example Watch'), findsNothing);
    await t.choose(_key('health-read'));
    expect(calls[3].arguments, {
      'types': ['workouts'],
    });
    expect(find.textContaining('40 хв · 7,5 км'), findsOneWidget);
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    await t.choose(find.byTooltip(s.back));
    await t.choose(_key('settings-health'));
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
      expect(find.textContaining('Example Watch'), findsOneWidget);
      expect(find.textContaining('Second watch'), findsOneWidget);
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
      final normal = respond;
      var failed = false;
      respond = (call) async {
        if (call.method == 'readSamples' && call.arguments['type'] == 'sleep') {
          if (failed) {
            throw PlatformException(code: 'failed', message: 'secret');
          }
          return [];
        }
        return normal(call);
      };
      await t.choose(_key('health-read'));
      expect(find.text(s.healthEmpty), findsOneWidget);
      expect(find.text(s.healthHelp), findsOneWidget);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      failed = true;
      await t.choose(_key('health-read'));
      expect(find.text(s.healthEmpty), findsNothing);
      expect(find.text(s.healthError), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      expect(find.textContaining('7,5 км'), findsOneWidget);
      respond = normal;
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
    await open(t);
    expect(find.text(s.healthUnavailable), findsOneWidget);
    expect(_key('health-read'), findsNothing);
    respond = normal;
    await t.choose(find.text(s.retry));
    expect(calls.map((e) => e.method), ['isAvailable', 'isAvailable']);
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
    expect(calls.length, 2);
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
    expect(calls.map((e) => e.method), ['isAvailable', 'requestAccess']);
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
    'backgrounding removes the preview, resume does not request data',
    (t) async {
      await open(t);
      await t.choose(_key('health-sleep'));
      await t.choose(_key('health-read'));
      expect(find.text('Example Watch'), findsOneWidget);
      await backgroundAndResume(t);
      expect(find.text('Example Watch'), findsNothing);
      expect(calls, hasLength(3));
    },
    variant: ios,
  );

  testWidgets('a pending read cannot restore the preview after backgrounding', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-sleep'));
    final response = Completer<Object?>();
    final normal = respond;
    respond = (call) =>
        call.method == 'readSamples' ? response.future : normal(call);
    await t.ensureVisible(_key('health-read'));
    await t.pumpAndSettle();
    await t.tap(_key('health-read'));
    await t.pump();
    expect(calls.last.method, 'readSamples');
    await backgroundAndResume(t);
    response.complete([sleep]);
    await t.pumpAndSettle();
    expect(find.text('Example Watch'), findsNothing);
    expect(t.widget<FilledButton>(_key('health-read')).onPressed, isNotNull);
    expect(calls, hasLength(3));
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
    expect(calls, hasLength(3));
    expect(stopped, 0);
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
    expect(find.text('Прогулянка · 20 хв'), findsOneWidget);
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
    expect(calls, hasLength(3));
    await t.choose(find.byTooltip(s.back));
    expect(stopped, 1);
    expect(store.readDraft(day), isNull);
  }, variant: ios);

  testWidgets('backgrounding stops workouts and discards late events', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-read'));
    final oldId = watchId;
    expect(find.textContaining('7,5 км'), findsOneWidget);
    await backgroundAndResume(t);
    expect(stopped, 1);
    expect(calls, hasLength(3));
    expect(find.textContaining('7,5 км'), findsNothing);
    initial = [];
    await t.choose(_key('health-read'));
    expect(watchId, isNot(oldId));
    changes.success({
      'id': oldId,
      'added': [run],
      'deleted': [],
    });
    await t.pumpAndSettle();
    expect(find.text(s.healthEmpty), findsOneWidget);
    await t.choose(_key('health-workouts'));
    expect(stopped, 2);
  }, variant: ios);

  testWidgets('workout failure drops stale totals and preserves sleep', (
    t,
  ) async {
    await open(t);
    await t.choose(_key('health-workouts'));
    await t.choose(_key('health-sleep'));
    await t.choose(_key('health-read'));
    expect(find.textContaining('7,5 км'), findsOneWidget);
    changes.success({'id': watchId, 'error': 'failed'});
    await t.pumpAndSettle();
    expect(find.textContaining('7,5 км'), findsNothing);
    expect(find.textContaining('7 год 40 хв'), findsOneWidget);
    expect(find.text(s.healthError), findsOneWidget);
    expect(stopped, 1);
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
    expect(stopped, 1);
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
      expect(calls, hasLength(3));
      expect(stopped, 1);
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
