import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('app.denoti.journal/health');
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

  test('sleep uses local noon boundaries, clips both ends and ignores unknown stages', () async {
    final start = DateTime(2026, 3, 28, 12);
    final end = DateTime(2026, 3, 29, 12);
    mock(
      (_) => [
        {
          ...watch,
          'stage': 'asleepCore',
          'startMs': start.millisecondsSinceEpoch - 120000,
          'endMs': start.millisecondsSinceEpoch + 60000,
        },
        {
          ...watch,
          'uuid': 'rem',
          'stage': 'asleepREM',
          'startMs': end.millisecondsSinceEpoch - 120000,
          'endMs': end.millisecondsSinceEpoch + 60000,
        },
        {
          ...watch,
          'uuid': 'unknown',
          'stage': 'futureStage',
          'startMs': midnight,
          'endMs': midnight + 3600000,
        },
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
    final sleep = result.previews['app.watch']!;
    expect(sleep.intervals.first.start, start.toUtc());
    expect(sleep.intervals.last.end, end.toUtc());
    expect(sleep.duration, const Duration(minutes: 3));
  });

  test(
    'workout starts use a half-open local day with no clipping at midnight',
    () async {
      mock(
        (_) => [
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
          {
            ...run,
            'uuid': 'tomorrow',
            'startMs': next,
            'endMs': next + 1800000,
          },
        ],
      );
      final result = await health.readWorkouts(day);
      expect(calls.single.method, 'readSamples');
      expect(calls.single.arguments, {
        'type': 'workouts',
        'startMs': midnight,
        'endMs': next,
      });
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
    'empty reads do not imply denial, block another type, or reuse old data',
    () async {
      mock(
        (call) => (call.arguments as Map)['type'] == 'workouts' ? [run] : [],
      );
      final sleep = await health.readSleep(day);
      expect(sleep.previews, isEmpty);
      expect(sleep.sourceNames, isEmpty);
      expect((await health.readWorkouts(day)).preview.included, hasLength(1));
      mock((_) => []);
      final nextRead = await health.readWorkouts(day);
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
    mock((_) => throw PlatformException(code: 'failed'));
    await expectLater(health.readWorkouts(day), withCode('failed'));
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
        mock((_) => response);
        await expectLater(health.readWorkouts(day), withCode('failed'));
      }
    },
  );
}
