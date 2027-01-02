import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const health = HealthAccess();
  final day = DateTime(2026, 12, 29);
  final next = DateTime(2026, 12, 30);

  int at(int minutes) =>
      DateTime(2026, 12, 29, 0, minutes).millisecondsSinceEpoch;
  Map<String, Object> row(
    String id,
    int start,
    int end, {
    String source = 'watch',
    String? kind,
    String stage = 'asleepCore',
    int? active,
  }) => {
    'uuid': id,
    'source': source,
    'startMs': at(start),
    'endMs': at(end),
    if (kind != null) ...{
      'kind': kind,
      'activeMs': Duration(minutes: active ?? (end - start)).inMilliseconds,
    } else
      'stage': stage,
  };

  Map<String, Object> batch(
    List<Object> added, {
    List<String> remove = const [],
    bool partial = false,
  }) => {'added': added, 'deleted': remove, if (partial) 'partial': true};

  void fixture(EventChannel channel, List<Map<String, Object>> changes) {
    messenger.setMockStreamHandler(
      channel,
      MockStreamHandler.inline(
        onListen: (args, events) {
          final id = (args as Map)['id'] as int;
          expect(args, {'id': id});
          events.success({'id': id - 1, 'error': 'stale'});
          for (final change in changes) {
            events.success({'id': id, ...change});
          }
          events.endOfStream();
        },
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(channel, null));
  }

  test(
    'previous requests and limited dates are checked without prompting',
    () async {
      final calls = <String>[];
      messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
        calls.add(call.method);
        if (call.method == 'requestedTypes') return ['sleep', 'unknown'];
        expect(call.method, 'historyStart');
        return call.arguments['type'] == 'sleep' ? at(808) : null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
      );
      expect(await health.requestedTypes(), {HealthType.sleep});
      expect(await health.historyStart(HealthType.sleep), day);
      expect(await health.historyStart(HealthType.workouts), isNull);
      expect(calls, ['requestedTypes', 'historyStart', 'historyStart']);
    },
  );

  test(
    'paged sleep history waits for complete nights and counts only one source',
    () async {
      final night = row('night', -60, 420);
      final alternative = row(
        'second',
        -60,
        420,
        source: 'another',
        stage: 'asleepUnspecified',
      );
      fixture(HealthAccess.historySleepEvents, [
        batch([night, alternative], partial: true),
        batch([
          row('awake', 15, 35, stage: 'awake'),
          row('bed', 600, 770, stage: 'inBed'),
          row('nap', 790, 818),
          row('evening', 1390, 1439),
        ], partial: true),
        batch([row('morning', 1440, 1800)]),
        batch([alternative, night]),
        batch([], remove: ['morning']),
        batch([], remove: ['NIGHT', 'evening']),
        batch([], remove: ['second', 'nap']),
      ]);
      final snapshots = await health.watchHistory(HealthType.sleep).toList();
      expect(snapshots, hasLength(4));
      expect(snapshots.first, {
        day: const HealthDaySummary(
          night: Duration(minutes: 460),
          nap: Duration(minutes: 28),
        ),
        next: const HealthDaySummary(night: Duration(minutes: 409)),
      });
      expect(snapshots[1].keys, [day]);
      expect(snapshots[1][day]!.nap, const Duration(minutes: 77));
      expect(snapshots[2][day]!.night, const Duration(hours: 8));
      expect(snapshots.last, isEmpty);
    },
  );

  test('one workout source, multiple kinds, time updates and deletions by start date', () async {
    final run = row('run', 1380, 1445, kind: 'running', active: 52);
    final repeated = row('copy', 1380, 1445, source: 'garmin', kind: 'other');
    final walk = row('walk', 1445, 1465, kind: 'walking');
    final bike = row('ride', 900, 920, kind: 'cycling');
    final walkAgain = row('second', 1500, 1510, kind: 'walking');
    fixture(HealthAccess.historyWorkoutEvents, [
      batch([walk, run, repeated, bike, walkAgain]),
      batch([repeated, run, bike, walk]),
      batch([
        {...run, 'uuid': 'RUN', 'activeMs': 1800000},
      ]),
      batch([], remove: ['ride', 'run', 'copy']),
      batch([], remove: ['second', 'walk']),
    ]);
    final snapshots = await health.watchHistory(HealthType.workouts).toList();
    expect(snapshots, hasLength(4));
    expect(snapshots.first, {
      day: HealthDaySummary.fromWorkouts(const [
        (kind: WorkoutKind.cycling, duration: Duration(minutes: 20)),
        (kind: WorkoutKind.running, duration: Duration(minutes: 52)),
      ]),
      next: HealthDaySummary.fromWorkouts(const [
        (kind: WorkoutKind.walking, duration: Duration(minutes: 20)),
        (kind: WorkoutKind.walking, duration: Duration(minutes: 10)),
      ]),
    });
    expect(snapshots[1][day]!.sport, const Duration(minutes: 50));
    expect(snapshots[2].keys, [next]);
    expect(snapshots.last, isEmpty);
  });

  test(
    'sessions keep start order and update even when total time is unchanged',
    () async {
      final first = row('first', 150, 180, kind: 'running', active: 22);
      final last = row('last', 220, 250, kind: 'running', active: 27);
      final walk = row('walk', 180, 205, kind: 'walking');
      fixture(HealthAccess.historyWorkoutEvents, [
        batch([last, first, walk], partial: true),
        batch([row('copy', 150, 180, source: 'garmin', kind: 'other')]),
        batch([first, last, walk]),
        batch([
          {...first, 'activeMs': 27 * 60000},
          {...last, 'activeMs': 22 * 60000},
        ]),
        batch([], remove: ['first', 'copy', 'walk']),
      ]);
      final snapshots = await health.watchHistory(HealthType.workouts).toList();
      expect(snapshots, hasLength(3));
      final original = snapshots.first[day]!;
      expect(original.sport.inMinutes, 74);
      expect(original.walk.inMinutes, 25);
      expect(original.workoutSessions, const [
        (kind: WorkoutKind.running, duration: Duration(minutes: 22)),
        (kind: WorkoutKind.walking, duration: Duration(minutes: 25)),
        (kind: WorkoutKind.running, duration: Duration(minutes: 27)),
      ]);
      final revised = snapshots[1][day]!;
      expect(revised.workouts, original.workouts);
      expect(revised.workoutSessions, original.workoutSessions.reversed);
      expect(snapshots.last[day]!.workoutSessions, [
        original.workoutSessions.first,
      ]);
    },
  );

  test('a bridging duplicate cannot erase two separate workouts', () async {
    fixture(HealthAccess.historyWorkoutEvents, [
      batch([
        row('a', 200, 230, kind: 'strength'),
        row('b', 226, 240, kind: 'other', source: 'garmin'),
        row('c', 230, 260, kind: 'rowing'),
      ]),
    ]);
    final result = await health.watchHistory(HealthType.workouts).single;
    expect(result[day]!.workouts, {
      WorkoutKind.strength: const Duration(minutes: 30),
      WorkoutKind.rowing: const Duration(minutes: 30),
    });
  });

  test('large histories group sleep phases across page boundaries', () async {
    fixture(HealthAccess.historySleepEvents, [
      batch([
        for (var minute = 0; minute < 1024; minute++)
          row('phase$minute', minute - 600, minute - 599),
      ], partial: true),
      batch([row('last', 424, 440), row('wake', 33, 53, stage: 'awake')]),
    ]);
    expect(await health.watchHistory(HealthType.sleep).single, {
      day: const HealthDaySummary(night: Duration(minutes: 1020)),
    });
  });

  test(
    'a failed page never publishes a partial history as an empty day',
    () async {
      fixture(HealthAccess.historyWorkoutEvents, [
        batch([row('a', 1, 25, kind: 'yoga')], partial: true),
        {'error': 'unavailable'},
      ]);
      await expectLater(
        health.watchHistory(HealthType.workouts).first,
        throwsA(
          isA<PlatformException>().having((e) => e.code, 'code', 'unavailable'),
        ),
      );
    },
  );
}
