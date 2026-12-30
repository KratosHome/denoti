import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/sleep_journal.dart';
import 'package:denoti/health/workout_journal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const health = HealthAccess();
  const a = 'a20ac193-24e8-4e1e-b157-a493486095be';
  const b = 'bbd2ca9f-3dc8-464d-b1e9-f74b9d5adc16';
  const c = 'c2bfaf5f-fba0-40aa-8b8a-38325acecd29';
  const d = 'd161819f-65c9-482c-a132-6a6c7271e4a7';
  const extra = 'e20ac193-24e8-4e1e-b157-a493486095be';
  final first = DateTime(2024, 2, 29);
  final last = DateTime(2024, 3);
  final midnight = last.millisecondsSinceEpoch;
  final calls = <MethodCall>[];
  final subscriptions = <Object?>[];
  late JournalStore store;
  Object? reply;

  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
    calls.clear();
    subscriptions.clear();
    reply = null;
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      return reply;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
    );
  });

  void watch(
    EventChannel channel,
    void Function(int, MockStreamHandlerEventSink) send,
  ) {
    messenger.setMockStreamHandler(
      channel,
      MockStreamHandler.inline(
        onListen: (arguments, events) {
          subscriptions.add(arguments);
          send((arguments as Map)['id'] as int, events);
          events.endOfStream();
        },
      ),
    );
    addTearDown(() => messenger.setMockStreamHandler(channel, null));
  }

  Map<String, Object> batch(
    int id,
    List<Object> added, [
    List<String> deleted = const [],
  ]) => {'id': id, 'added': added, 'deleted': deleted};

  Map<String, Object> sample(String id, int start, int end) => {
    'uuid': id,
    'source': 'invalid.example',
    'sourceName': 'Test device',
    'startMs': midnight + start,
    'endMs': midnight + end,
  };

  Map<String, Object> sleep(String id, int start, int end) => {
    ...sample(id, start, end),
    'stage': 'asleepCore',
  };

  Map<String, Object> walk(String id, int start) => {
    ...sample(id, start, start + 60000),
    'kind': 'walking',
    'activeMs': 39500,
  };

  test(
    'an untouched journal or skipped choices need no HealthKit access',
    () async {
      watch(HealthAccess.statsSleepEvents, (_, _) {});
      watch(HealthAccess.statsWorkoutEvents, (_, _) {});
      expect(
        await SleepJournal(store, 'local').readAcceptedBetween(first, last),
        isEmpty,
      );
      expect(
        await WorkoutJournal(store, 'local').readAcceptedBetween(first, last),
        isEmpty,
      );
      expect(store.localJournalGeneration(), isNull);
      final sleep = await health.watchSleepStats({
        first: {a: 'skipped'},
      }).single;
      final sport = await health.watchWorkoutStats({
        last: {b: 'skipped'},
      }).single;
      expect(sleep.durations, isEmpty);
      expect(sport.durations, isEmpty);
      expect(sport.walks, isEmpty);
      expect(sleep.missing || sport.missing, isFalse);
      expect(calls, isEmpty);
      expect(subscriptions, isEmpty);
    },
  );

  test(
    'one scoped read per category covers a leap year and drops skipped items',
    () async {
      store.localJournalGeneration(create: true);
      final start = DateTime(2024, 1, 1, 10);
      final end = DateTime(2024, 12, 31, 23);
      reply = {
        '2024-01-01': {a: 'skipped'},
        '2024-02-29': {'$a,$b': 'night', c: 'skipped'},
        '2024-12-31': {d: 'nap'},
      };
      expect(
        await SleepJournal(store, 'local').readAcceptedBetween(start, end),
        {
          first: {'$a,$b': 'night'},
          DateTime(2024, 12, 31): {d: 'nap'},
        },
      );
      reply = {
        '2024-01-01': {a: 'accepted', c: 'skipped'},
      };
      expect(
        await WorkoutJournal(store, 'local').readAcceptedBetween(start, end),
        {
          DateTime(2024): {a: 'accepted'},
        },
      );
      await WorkoutJournal(
        store,
        'test-profile',
      ).readAcceptedBetween(start, end);
      expect(calls.map((call) => call.method), [
        'readSleepChoicesRange',
        'readWorkoutChoicesRange',
        'readWorkoutChoicesRange',
      ]);
      for (final call in calls) {
        expect(call.arguments, {
          'scope': matches(RegExp(r'^[a-f0-9]{64}$')),
          'first': '2024-01-01',
          'last': '2024-12-31',
        });
      }
      expect(
        calls.map((call) => call.arguments['scope']).toSet(),
        hasLength(3),
      );
    },
  );

  test(
    'invalid ranges and mismatched replies cannot broaden the query',
    () async {
      store.localJournalGeneration(create: true);
      final journal = SleepJournal(store, 'local');
      await expectLater(
        journal.readAcceptedBetween(last, first),
        throwsArgumentError,
      );
      await expectLater(
        journal.readAcceptedBetween(DateTime(2024), DateTime(2025)),
        throwsArgumentError,
      );
      expect(calls, isEmpty);
      for (final invalid in [
        {
          '2024-02-28': {a: 'night'},
        },
        {
          '2024-03-02': {a: 'night'},
        },
        {
          '2024-02-30': {a: 'night'},
        },
        {
          '2024-02-29': {a: 'accepted'},
        },
        {
          '2024-02-29': {'$a,$a': 'night'},
        },
        {
          '2024-02-29': {'$b,$a': 'night'},
        },
        {
          '2024-03-01': {a: 3},
        },
        {'2024-03-01': null},
      ]) {
        reply = invalid;
        await expectLater(
          journal.readAcceptedBetween(first, last),
          throwsFormatException,
        );
      }
      reply = {
        '2024-02-29': {a: 'night'},
      };
      await expectLater(
        WorkoutJournal(store, 'local').readAcceptedBetween(first, last),
        throwsFormatException,
      );
    },
  );

  test(
    'sleep stays on its approved dates and a shared awakening must be present',
    () async {
      watch(HealthAccess.statsSleepEvents, (id, events) {
        events.success(batch(id - 1, []));
        events.success(
          batch(id, [
            sleep(a, 0, 90300),
            sleep(b, 7200000, 7310000),
            {...sample(c, 65150, 7240000), 'stage': 'awake'},
            sleep(d, 14400000, 14422000),
            sleep(extra, 0, 18000000),
          ]),
        );
        events.success(batch(id, [], [c.toUpperCase()]));
        events.success(batch(id, [], [d]));
      });
      final values = await health.watchSleepStats({
        first: {'$a,$c': 'night', d: 'nap'},
        last: {'$b,$c': 'nap', extra: 'skipped'},
      }).toList();
      expect(calls, isEmpty);
      expect(subscriptions.single, {
        'id': isA<int>(),
        'ids': unorderedEquals([a, b, c, d]),
      });
      expect(values, hasLength(3));
      expect(values.first.durations, {
        first: const Duration(milliseconds: 87150),
        last: const Duration(seconds: 70),
      });
      expect(values.first.missing, isFalse);
      expect(values[1].durations, {first: const Duration(seconds: 22)});
      expect(values[1].missing, isTrue);
      expect(values.last.durations, isEmpty);
      expect(values.last.missing, isTrue);
    },
  );

  test(
    'duplicate sleep decisions and overlapping alternatives stay out of totals',
    () async {
      watch(HealthAccess.statsSleepEvents, (id, events) {
        events.success(
          batch(id, [
            sleep(a, 0, 90000),
            sleep(b, 110000, 200000),
            sleep(c, 120000, 130000),
            sleep(d, 210000, 250000),
          ]),
        );
      });
      final result = await health.watchSleepStats({
        first: {a: 'night', b: 'nap'},
        last: {a: 'night', c: 'nap', d: 'nap'},
      }).single;
      expect(result.missing, isTrue);
      expect(result.durations, {last: const Duration(seconds: 40)});
      expect(subscriptions.single, {
        'id': isA<int>(),
        'ids': unorderedEquals([a, b, c, d]),
      });
    },
  );

  test(
    'workouts use local start days, active time and latest UUID updates',
    () async {
      watch(HealthAccess.statsWorkoutEvents, (id, events) {
        events.success(
          batch(id, [walk(a, -30000), walk(b, 60000), walk(extra, 180000)]),
        );
        events.success(
          batch(id, [
            {
              ...walk(b.toUpperCase(), 60000),
              'kind': 'running',
              'activeMs': 55555,
            },
          ]),
        );
        events.success(batch(id, [walk(a, 0)]));
        events.success(batch(id, [], [b]));
      });
      final values = await health.watchWorkoutStats({
        first: {a: 'accepted'},
        last: {b: 'accepted', extra: 'skipped'},
      }).toList();
      expect(calls, isEmpty);
      expect(subscriptions.single, {
        'id': isA<int>(),
        'ids': unorderedEquals([a, b]),
      });
      const walking = Duration(milliseconds: 39500);
      const running = Duration(milliseconds: 55555);
      expect(values.first.durations, {first: walking, last: walking});
      expect(values.first.walks, values.first.durations);
      expect(values.first.missing, isFalse);
      expect(values[1].durations, {first: walking, last: running});
      expect(values[1].walks, {first: walking});
      expect(values[2].durations, {last: running});
      expect(values[2].walks, isEmpty);
      expect(values[2].missing, isTrue);
      expect(values.last.durations, isEmpty);
      expect(values.last.missing, isTrue);
    },
  );

  test('overlapping workouts across midnight wait for resolution', () async {
    watch(HealthAccess.statsWorkoutEvents, (id, events) {
      events.success(batch(id, [walk(a, -30000), walk(b, 0)]));
      events.success(batch(id, [], [b]));
    });
    final values = await health.watchWorkoutStats({
      first: {a: 'accepted'},
      last: {b: 'accepted'},
    }).toList();
    expect(values.first.durations, isEmpty);
    expect(values.first.walks, isEmpty);
    expect(values.first.missing, isTrue);
    expect(values.last.durations, {first: const Duration(milliseconds: 39500)});
    expect(values.last.missing, isTrue);
  });
}
