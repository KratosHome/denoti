import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('app.denoti.journal/health');
  const workoutsChannel = EventChannel('app.denoti.journal/health/workouts');
  const health = HealthAccess();
  final day = DateTime(2026, 3, 29, 16, 30);
  final midnight = DateTime(2026, 3, 29).millisecondsSinceEpoch;
  final next = DateTime(2026, 3, 30).millisecondsSinceEpoch;
  final calls = <MethodCall>[];
  const watch = {
    'uuid': 'uid',
    'source': 'app.watch',
    'sourceName': 'My Watch',
  };
  final run = {
    ...watch,
    'startMs': midnight,
    'endMs': midnight + 1800000,
    'activeMs': 1500000,
    'kind': 'running',
  };

  Matcher withCode(String code) =>
      throwsA(isA<PlatformException>().having((e) => e.code, 'code', code));

  void mock(Object? Function(MethodCall) respond) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return respond(call);
    });
  }

  void mockWorkouts(void Function(int, MockStreamHandlerEventSink) send) {
    messenger.setMockStreamHandler(
      workoutsChannel,
      MockStreamHandler.inline(
        onListen: (args, events) {
          calls.add(MethodCall('listen', args));
          send((args as Map)['id'] as int, events);
        },
      ),
    );
  }

  void snapshot(Object? added) => mockWorkouts((id, events) {
    events.success({'id': id, 'added': added, 'deleted': []});
  });

  setUp(() {
    calls.clear();
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    addTearDown(() => messenger.setMockStreamHandler(workoutsChannel, null));
  });

  test(
    'checking availability never requests access or reads samples',
    () async {
      mock((_) => false);
      expect(await health.isAvailable(), isFalse);
      expect(calls.single.method, 'isAvailable');
      expect(calls.single.arguments, isNull);
      messenger.setMockMethodCallHandler(channel, null);
      expect(await health.isAvailable(), isFalse);
    },
  );

  test('only explicitly selected types are requested', () async {
    mock((_) => null);
    await expectLater(health.requestAccess({}), withCode('invalidArguments'));
    expect(calls, isEmpty);
    await health.requestAccess({HealthType.sleep});
    await health.requestAccess({HealthType.workouts});
    await health.requestAccess({HealthType.sleep, HealthType.workouts});
    expect(calls.map((call) => call.method), everyElement('requestAccess'));
    expect(calls.map((call) => call.arguments), [
      {
        'types': ['sleep'],
      },
      {
        'types': ['workouts'],
      },
      {
        'types': ['sleep', 'workouts'],
      },
    ]);
  });

  test(
    'sleep reads neighboring days and uses local wake date without clipping',
    () async {
      final start = DateTime(2026, 3, 28);
      final end = DateTime(2026, 3, 31);
      Map<String, Object> phase(
        String id,
        DateTime from,
        DateTime to, [
        String stage = 'asleepCore',
      ]) => {
        ...watch,
        'uuid': id,
        'stage': stage,
        'startMs': from.millisecondsSinceEpoch,
        'endMs': to.millisecondsSinceEpoch,
      };
      final from = DateTime(2026, 3, 28, 23, 30);
      final to = DateTime(2026, 3, 29, 12, 20);
      mock(
        (_) => [
          phase('before', start, DateTime(2026, 3, 28, 7)),
          phase('night', from, to),
          phase('unknown', from, to, 'futureStage'),
          phase(
            'nap',
            DateTime(2026, 3, 29, 15),
            DateTime(2026, 3, 29, 15, 20),
          ),
          phase('next', DateTime(2026, 3, 29, 22), DateTime(2026, 3, 30, 6)),
        ],
      );
      final result = await health.readSleep(day);
      expect(calls.single.method, 'readSamples');
      expect(calls.single.arguments, {
        'type': 'sleep',
        'startMs': start.millisecondsSinceEpoch,
        'endMs': end.millisecondsSinceEpoch,
      });
      expect(result.sourceNames, {'app.watch': 'My Watch'});
      expect(result.sessions.map((item) => item.key), ['night', 'nap']);
      expect(result.sessions.first.start, from.toUtc());
      expect(result.sessions.first.end, to.toUtc());
      expect(result.sessions.first.duration, to.difference(from));
      expect(result.sessions.last.duration, const Duration(minutes: 20));
    },
  );

  test(
    'workout starts use a half-open local day with no clipping at midnight',
    () async {
      snapshot([
        {...run, 'uuid': 'previous', 'startMs': midnight - 1},
        run,
        {
          ...run,
          'uuid': 'late',
          'startMs': next - 60000,
          'endMs': next + 1740000,
          'kind': 'futureSport',
          'distanceMeters': 2300,
        },
        {...run, 'uuid': 'tomorrow', 'startMs': next, 'endMs': next + 1800000},
      ]);
      final result = await health.watchWorkouts(day).first;
      expect(calls.single.method, 'listen');
      expect(calls.single.arguments['startMs'], midnight);
      expect(calls.single.arguments['endMs'], next);
      expect(result.sourceNames, {'app.watch': 'My Watch'});
      final workouts = result.preview.included;
      expect(workouts.map((w) => w.uuid), ['uid', 'late']);
      expect(workouts.first.start.isUtc, isTrue);
      expect(workouts.first.kind, WorkoutKind.running);
      expect(workouts.first.distanceMeters, isNull);
      expect(workouts.last.kind, WorkoutKind.other);
      expect(workouts.last.distanceMeters, 2300);
      expect(workouts.last.end.millisecondsSinceEpoch, next + 1740000);
      expect(result.preview.activeDuration, const Duration(minutes: 50));
    },
  );

  test(
    'a confirmed overnight run keeps active time once, even after reimport',
    () async {
      final overnight = {
        ...run,
        'startMs': next - 1,
        'endMs': next + 2700000 - 1,
        'activeMs': 2400000,
      };
      final rows = [
        {...overnight, 'source': 'old', 'sourceName': 'Old', 'kind': 'walking'},
        {...overnight, 'uuid': 'UID'},
        {
          ...overnight,
          'uuid': 'other',
          'source': 'ignored',
          'sourceName': 'Ignored',
        },
      ];
      mock((_) => rows);
      for (var i = 0; i < 2; i++) {
        final result = await health.readSelectedWorkouts(day, {'uid'});
        expect(result!.preview.included.single.kind, WorkoutKind.running);
        expect(result.preview.activeDuration, const Duration(minutes: 40));
        expect(result.preview.walkingDuration, Duration.zero);
        expect(result.sourceNames, {'app.watch': 'My Watch'});
        expect(calls.last.arguments['endMs'], next);
      }
      expect(
        await health.readSelectedWorkouts(DateTime(2026, 3, 30), {'uid'}),
        isNull,
      );
      expect(calls.last.arguments['startMs'], next);
    },
  );

  test(
    'empty reads do not imply denial, block another type, or reuse old data',
    () async {
      mock((_) => []);
      snapshot([run]);
      final sleep = await health.readSleep(day);
      expect(sleep.sessions, isEmpty);
      expect(sleep.sourceNames, isEmpty);
      expect(
        (await health.watchWorkouts(day).first).preview.included,
        hasLength(1),
      );
      snapshot([]);
      final nextRead = await health.watchWorkouts(day).first;
      expect(nextRead.preview.included, isEmpty);
      expect(nextRead.sourceNames, isEmpty);
    },
  );

  test('request cancellation and read errors propagate unchanged', () async {
    mock((_) => throw PlatformException(code: 'cancelled'));
    await expectLater(
      health.requestAccess({HealthType.sleep}),
      withCode('cancelled'),
    );
    expect(calls.single.method, 'requestAccess');
    mock((_) => throw PlatformException(code: 'unavailable'));
    await expectLater(health.readSleep(day), withCode('unavailable'));
    mockWorkouts((id, events) => events.success({'id': id, 'error': 'failed'}));
    await expectLater(health.watchWorkouts(day).first, withCode('failed'));
  });

  test(
    'invalid payloads report a failure instead of empty or zero values',
    () async {
      for (final response in [
        null,
        'bad reply',
        [<String, Object>{}],
        [
          {...run, 'activeMs': 0},
        ],
        [
          {...run, 'distanceMeters': -1},
        ],
      ]) {
        snapshot(response);
        await expectLater(health.watchWorkouts(day).first, withCode('failed'));
      }
    },
  );

  test(
    'incremental batches replace, deduplicate and remove affected workouts',
    () async {
      final other = {
        ...run,
        'uuid': 'other',
        'source': 'garmin',
        'sourceName': 'Connect',
      };
      final walk = {
        ...run,
        'uuid': 'walk',
        'kind': 'walking',
        'startMs': midnight + 1800000,
        'endMs': midnight + 3000000,
        'activeMs': 1200000,
      };
      mockWorkouts((id, events) {
        void send(List<Object> added, List<String> deleted) =>
            events.success({'id': id, 'added': added, 'deleted': deleted});
        send([run, walk], []);
        send([
          {...run, 'uuid': 'UID', 'activeMs': 900000},
          walk,
        ], []);
        send([other], []);
        send([], ['UID', 'uid']);
        send(
          [
            {...run, 'uuid': 'new', 'kind': 'hiking'},
          ],
          ['other'],
        );
        send([], ['new', 'WALK', 'missing']);
      });
      final snapshots = await health.watchWorkouts(day).take(6).toList();
      expect(snapshots.map((s) => s.preview.activeDuration.inMinutes), [
        45,
        35,
        20,
        45,
        45,
        0,
      ]);
      expect(snapshots[2].preview.needsChoice, hasLength(2));
      expect(snapshots[3].preview.needsChoice, isEmpty);
      expect(snapshots[3].sourceNames['garmin'], 'Connect');
      expect(snapshots[4].sourceNames, {'app.watch': 'My Watch'});
      expect(snapshots[4].preview.included.first.kind, WorkoutKind.hiking);
      expect(snapshots[4].preview.walkingDuration.inMinutes, 20);
      expect(snapshots.last.sourceNames, isEmpty);
      expect(snapshots.last.preview.included, isEmpty);
    },
  );

  test(
    'stale sessions and broken batches never modify the current snapshot',
    () async {
      mockWorkouts((id, events) {
        events.success({
          'id': id - 1,
          'added': [run],
          'deleted': [],
        });
        events.success({'id': id, 'added': [], 'deleted': []});
        events.success({
          'id': id,
          'added': [
            run,
            {...run, 'activeMs': -1},
          ],
          'deleted': [],
        });
        events.success({
          'id': id,
          'added': [run],
          'deleted': [' '],
        });
        events.success({'id': id, 'added': [], 'deleted': []});
        events.endOfStream();
      });
      final failures = <String>[];
      final results = await health.watchWorkouts(day).handleError((
        Object error,
      ) {
        failures.add((error as PlatformException).code);
      }).toList();
      expect(failures, ['failed', 'failed']);
      expect(results, hasLength(2));
      expect(results.every((r) => r.preview.included.isEmpty), isTrue);
    },
  );
}
