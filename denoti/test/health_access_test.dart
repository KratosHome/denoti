import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/sleep_import.dart';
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
  final night = {
    'uuid': 'night',
    'source': 'garmin',
    'sourceName': 'Garmin Connect',
    'stage': 'asleepUnspecified',
    'startMs': midnight - 3600000,
    'endMs': midnight + 7 * 3600000,
  };
  final wake = {
    ...night,
    'uuid': 'wake',
    'stage': 'awake',
    'startMs': midnight,
    'endMs': midnight + 1200000,
  };

  Matcher withCode(String code) =>
      throwsA(isA<PlatformException>().having((e) => e.code, 'code', code));

  void mock(Object? Function(MethodCall) respond) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return respond(call);
    });
  }

  void mockEvents(
    EventChannel target,
    void Function(int, MockStreamHandlerEventSink) send,
  ) {
    messenger.setMockStreamHandler(
      target,
      MockStreamHandler.inline(
        onListen: (args, events) {
          calls.add(MethodCall('listen', args));
          send((args as Map)['id'] as int, events);
        },
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(target, null));
  }

  void mockWorkouts(void Function(int, MockStreamHandlerEventSink) send) =>
      mockEvents(workoutsChannel, send);

  Map<String, Object> batch(
    int id,
    List<Object> added, [
    List<String> deleted = const [],
  ]) => {'id': id, 'added': added, 'deleted': deleted};

  void snapshot(Object? added) => mockWorkouts((id, events) {
    events.success({'id': id, 'added': added, 'deleted': []});
  });

  setUp(() {
    calls.clear();
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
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
    'equal display names have distinct labels independent of event order',
    () async {
      final rows = [
        {...run, 'source': 'private.b'},
        {...run, 'uuid': 'second', 'source': 'private.a'},
      ];
      const labels = {'private.a': 'My Watch (1)', 'private.b': 'My Watch (2)'};
      mockWorkouts((id, events) {
        events.success(batch(id, rows));
        events.success(batch(id, [], ['uid', 'second']));
        events.success(batch(id, rows.reversed.toList()));
      });
      final results = await health.watchWorkouts(day).take(3).toList();
      expect(results.first.sourceNames, labels);
      expect(results.last.sourceNames, labels);
      expect(results.first.preview.hasPossibleDuplicate, isTrue);
      mock(
        (_) => [
          for (final row in rows) {...row, 'stage': 'asleepUnspecified'},
        ],
      );
      expect((await health.readSleep(day)).sourceNames, labels);
    },
  );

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
    'Garmin sleep updates by UUID and removes wake time on the local wake day',
    () async {
      mockEvents(HealthAccess.sleepEvents, (id, events) {
        events.success(batch(id, []));
        events.success(
          batch(id, [
            night,
            {...night, 'uuid': 'NIGHT'},
          ]),
        );
        events.success(batch(id, [wake]));
        events.success(
          batch(id, [
            {...wake, 'uuid': 'WAKE', 'endMs': midnight + 600000},
          ]),
        );
        events.success(batch(id, [], ['WAKE']));
        events.success(batch(id, [], ['night']));
        events.endOfStream();
      });
      final results = await health.watchSleep(day).toList();
      expect(calls.single.arguments, {
        'id': isA<int>(),
        'startMs': DateTime(2026, 3, 28).millisecondsSinceEpoch,
        'endMs': DateTime(2026, 3, 31).millisecondsSinceEpoch,
      });
      expect(results, hasLength(6));
      expect(results.first.sessions, isEmpty);
      expect(results[1].sourceNames, {'garmin': 'Garmin Connect'});
      expect(results[2].sessions.single.key, 'night,wake');
      expect(
        results
            .skip(1)
            .take(4)
            .map((r) => r.sessions.single.duration.inMinutes),
        [480, 460, 470, 480],
      );
      expect(results.last.sessions, isEmpty);
      expect(results.last.sourceNames, isEmpty);
    },
  );

  test('a late phase can move a session to the following wake day', () async {
    final evening = {
      ...night,
      'startMs': next - 3600000,
      'endMs': next - 60000,
    };
    final morning = {
      ...night,
      'uuid': 'morning',
      'startMs': next,
      'endMs': next + 6 * 3600000,
    };
    mockEvents(HealthAccess.sleepEvents, (id, events) {
      events.success(batch(id, [evening]));
      events.success(batch(id, [morning]));
      events.success(batch(id, [], ['morning']));
      events.endOfStream();
    });
    final results = await health.watchSleep(day).toList();
    expect(results.map((r) => r.sessions.length), [1, 0, 1]);
    expect(results.last.sessions.single.key, 'night');
  });

  test(
    'stale and malformed sleep updates leave the last valid batch intact',
    () async {
      mockEvents(HealthAccess.sleepEvents, (id, events) {
        events.success(batch(id, [night]));
        events.success(batch(id - 1, [], ['night']));
        events.success(
          batch(id, [
            wake,
            {...night, 'startMs': 'bad'},
          ]),
        );
        events.success(batch(id, [wake], [' ']));
        events.success(batch(id, []));
        events.endOfStream();
      });
      final failures = <String>[];
      final results = await health.watchSleep(day).handleError((Object error) {
        failures.add((error as PlatformException).code);
      }).toList();
      expect(failures, ['failed', 'failed']);
      expect(results.map((r) => r.sessions.single.key), ['night', 'night']);
    },
  );

  test(
    'confirmed sleep requires every approved phase and wake sample',
    () async {
      mockEvents(HealthAccess.selectedSleepEvents, (id, events) {
        events.success(
          batch(id, [
            night,
            wake,
            {...wake, 'uuid': 'other'},
          ]),
        );
        events.success(batch(id, [], ['wake']));
        events.success(batch(id, [wake]));
        events.success(batch(id, [], ['NIGHT']));
        events.endOfStream();
      });
      final results = await health.watchSelectedSleep({
        'night,wake': SleepKind.nap,
      }).toList();
      expect(calls.single.arguments, {
        'id': isA<int>(),
        'ids': unorderedEquals(['night', 'wake']),
      });
      expect(results.first.sessions.single.kind, SleepKind.nap);
      expect(results.first.sessions.single.duration.inMinutes, 460);
      expect(results[1].sessions, isEmpty);
      expect(results[1].sourceNames, isEmpty);
      expect(results[2].sessions.single.key, 'night,wake');
      expect(results.last.sessions, isEmpty);
    },
  );

  test(
    'confirmed Garmin workouts ignore other routes and disappear on deletion',
    () async {
      final garmin = {
        ...run,
        'source': 'garmin',
        'sourceName': 'Garmin Connect',
        'uuid': 'garmin-run',
        'endMs': midnight + 2700000,
        'activeMs': 2400000,
      };
      final walk = {
        ...run,
        'uuid': 'walk',
        'kind': 'walking',
        'startMs': midnight + 2700000,
        'endMs': midnight + 3900000,
        'activeMs': 1200000,
      };
      mockEvents(HealthAccess.selectedWorkoutEvents, (id, events) {
        events.success(batch(id, [garmin, walk, run]));
        events.success(batch(id, [garmin], ['WALK']));
        events.success(batch(id, [], ['garmin-run']));
        events.endOfStream();
      });
      final results = await health.watchSelectedWorkouts(day, {
        'walk',
        'garmin-run',
      }).toList();
      expect(calls.single.arguments, {
        'id': isA<int>(),
        'startMs': midnight,
        'endMs': next,
        'ids': unorderedEquals(['walk', 'garmin-run']),
      });
      expect(results.first!.preview.activeDuration.inMinutes, 60);
      expect(results.first!.preview.walkingDuration.inMinutes, 20);
      expect(results[1]!.preview.activeDuration.inMinutes, 40);
      expect(results[1]!.sourceNames, {'garmin': 'Garmin Connect'});
      expect(results.last, isNull);
    },
  );

  test('empty selections never start a HealthKit query', () async {
    for (final target in [
      HealthAccess.selectedSleepEvents,
      HealthAccess.selectedWorkoutEvents,
    ]) {
      mockEvents(target, (id, events) => events.endOfStream());
    }
    expect((await health.watchSelectedSleep({}).single).sessions, isEmpty);
    expect(await health.watchSelectedWorkouts(day, {}).single, isNull);
    expect(calls, isEmpty);
  });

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
