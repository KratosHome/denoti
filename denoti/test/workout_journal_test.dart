import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/health/workout_journal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const a = 'a20ac193-24e8-4e1e-b157-a493486095be';
  const b = 'bbd2ca9f-3dc8-464d-b1e9-f74b9d5adc16';
  const c = 'c2bfaf5f-fba0-40aa-8b8a-38325acecd29';
  const accept = WorkoutChoice.accepted;
  const skip = WorkoutChoice.skipped;
  final day = DateTime(2026, 3, 29, 16, 30);
  final tomorrow = DateTime(2026, 3, 30);
  final start = DateTime(2026, 3, 29).millisecondsSinceEpoch;
  final end = tomorrow.millisecondsSinceEpoch;
  final calls = <MethodCall>[];
  final samples = <Map<String, Object>>[];

  JournalStore memory() {
    final store = JournalStore.memory();
    addTearDown(store.close);
    return store;
  }

  setUp(() {
    calls.clear();
    samples.clear();
    final saved = <(String, String), Map<String, String>>{};
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      if (call.method == 'readSamples') return samples;
      final args = call.arguments as Map;
      final scope = args['scope'] as String;
      if (call.method == 'clearWorkoutChoices') {
        saved.removeWhere((key, _) => key.$1 == scope);
        return null;
      }
      final key = (scope, args['day'] as String);
      switch (call.method) {
        case 'readWorkoutChoices':
          return saved[key] ?? <String, String>{};
        case 'writeWorkoutChoices':
          saved[key] = Map<String, String>.from(args['choices'] as Map);
          return null;
        default:
          throw UnsupportedError(call.method);
      }
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
    );
  });

  test('only direct overlaps are skipped and undo affects one decision', () {
    ImportedWorkout workout(String id, int from, int to) => ImportedWorkout(
      uuid: id,
      source: 'watch',
      kind: WorkoutKind.walking,
      start: day.add(Duration(minutes: from)),
      end: day.add(Duration(minutes: to)),
      activeDuration: Duration(minutes: to - from),
    );
    final first = workout(a, 0, 20);
    final middle = workout(b, 10, 30);
    final last = workout(c, 20, 40);
    final all = [first, middle, last];
    final original = WorkoutChoices();
    expect(original.conflicts(first, all), [middle]);
    final separate = original
        .choose(first, accept, all)
        .choose(last, accept, all);
    expect(separate.entries, {a: accept, b: skip, c: accept});
    final replacement = separate.choose(middle, accept, all);
    expect(replacement.entries, {a: skip, b: accept, c: skip});
    expect(replacement.choose(middle, null, all).entries, {a: skip, c: skip});
    expect(separate.choose(middle, null, all).entries, {a: accept, c: accept});
    expect(separate.accepted, {a, c});
    expect(original.entries, isEmpty);
  });

  test(
    'an untouched journal needs no scope, platform call or permission',
    () async {
      final store = memory();
      final journal = WorkoutJournal(store, 'local');
      expect((await journal.read(day)).entries, isEmpty);
      expect(await journal.selected(day), isNull);
      await journal.save(day, WorkoutChoices());
      await journal.clear();
      expect(await const HealthAccess().readSelectedWorkouts(day, {}), isNull);
      expect(store.localJournalGeneration(), isNull);
      expect(calls, isEmpty);
    },
  );

  test(
    'choices are scoped to the journal and profile, indexed by local date',
    () async {
      final store = memory();
      final first = WorkoutJournal(store, 'first');
      final second = WorkoutJournal(store, 'second');
      final another = WorkoutJournal(memory(), 'first');
      await first.save(day, WorkoutChoices({a: accept, b: skip}));
      final scope = calls.single.arguments['scope'] as String;
      expect(scope, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(calls.single.arguments, {
        'scope': scope,
        'day': '2026-03-29',
        'choices': {a: 'accepted', b: 'skipped'},
      });
      expect((await second.read(day)).entries, isEmpty);
      expect((await first.read(tomorrow)).entries, isEmpty);
      await first.save(tomorrow, WorkoutChoices({c: accept}));
      await second.save(day, WorkoutChoices({b: accept}));
      await another.save(day, WorkoutChoices({a: skip}));
      final reopened = WorkoutJournal(store, 'first');
      expect((await reopened.read(DateTime(2026, 3, 29))).entries, {
        a: accept,
        b: skip,
      });
      expect((await reopened.read(tomorrow)).accepted, {c});
      await reopened.clear();
      expect(calls.last.arguments, {'scope': scope});
      expect((await first.read(day)).entries, isEmpty);
      expect((await first.read(tomorrow)).entries, isEmpty);
      expect((await second.read(day)).accepted, {b});
      expect((await another.read(day)).entries, {a: skip});
    },
  );

  test('skipped or removed choices never cause HealthKit reads', () async {
    final journal = WorkoutJournal(memory(), 'local');
    await journal.save(day, WorkoutChoices({a: skip}));
    expect(await journal.selected(day), isNull);
    await journal.save(day, WorkoutChoices());
    expect(await journal.selected(day), isNull);
    expect(calls.map((call) => call.method), [
      'writeWorkoutChoices',
      'readWorkoutChoices',
      'writeWorkoutChoices',
      'readWorkoutChoices',
    ]);
  });

  test(
    'clearing one day leaves another day and another profile untouched',
    () async {
      final store = memory();
      final one = WorkoutJournal(store, 'one');
      final two = WorkoutJournal(store, 'two');
      await one.save(day, WorkoutChoices({a: accept, b: skip}));
      await one.save(tomorrow, WorkoutChoices({c: accept}));
      await two.save(day, WorkoutChoices({a: skip}));
      await one.save(day, WorkoutChoices());
      expect((await one.read(day)).entries, isEmpty);
      expect((await one.read(tomorrow)).entries, {c: accept});
      expect((await two.read(day)).entries, {a: skip});
      expect(calls.where((call) => call.method == 'readSamples'), isEmpty);
    },
  );

  test(
    'closing a day before local choices return prevents a HealthKit read',
    () async {
      final journal = WorkoutJournal(memory(), 'local');
      await journal.save(day, WorkoutChoices({a: accept}));
      var open = true;
      final pending = journal.selected(day, isCurrent: () => open);
      open = false;
      expect(await pending, isNull);
      expect(calls.map((call) => call.method), [
        'writeWorkoutChoices',
        'readWorkoutChoices',
      ]);
    },
  );

  test(
    'only accepted IDs starting within the selected day are hydrated',
    () async {
      final journal = WorkoutJournal(memory(), 'local');
      await journal.save(day, WorkoutChoices({a: accept, b: skip, c: accept}));
      Map<String, Object> row(String id, int time, String source) => {
        'uuid': id,
        'source': source,
        'sourceName': source,
        'startMs': time,
        'endMs': time + 1200000,
        'activeMs': 900000,
        'kind': 'running',
      };
      samples.addAll([
        row(a.toUpperCase(), start, 'watch'),
        row(b, start, 'skipped'),
        row(c, start - 1, 'previous'),
        row(c, end, 'next'),
      ]);
      final selection = await journal.selected(day);
      expect(selection!.missing, isTrue);
      final result = selection.result;
      expect(calls.map((call) => call.method), [
        'writeWorkoutChoices',
        'readWorkoutChoices',
        'readSamples',
      ]);
      expect(calls.last.arguments, {
        'type': 'workouts',
        'startMs': start,
        'endMs': end,
        'ids': [a, c],
      });
      expect(result!.sourceNames, {'watch': 'watch'});
      expect(result.preview.included.single.uuid, a);
      expect(result.preview.activeDuration, const Duration(minutes: 15));
      expect(result.preview.needsChoice, isEmpty);

      samples.clear();
      expect(await journal.selected(day), (result: null, missing: true));
      expect((await journal.read(day)).accepted, {a, c});
    },
  );
}
