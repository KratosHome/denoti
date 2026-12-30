import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/sleep_import.dart';
import 'package:denoti/health/sleep_journal.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const health = HealthAccess();
  const watch = '1dc097e7-9016-43a5-9520-7279b88320c3';
  const awake = '2efc4aa5-d6c1-4144-90af-7ea7466a6ea4';
  const garmin = '3b3cad7e-1ff3-47e9-9d33-b7ce20b5fbe1';
  const nap = '4f860426-bc84-426d-b712-7e58936bcabd';
  const nightKey = '$watch,$awake';
  final day = DateTime(2026, 12, 29);
  final tomorrow = DateTime(2026, 12, 30);
  final calls = <MethodCall>[];
  final samples = <Map<String, Object>>[];
  late JournalStore store;
  late SleepJournal journal;

  Map<String, Object> row(
    String id,
    int from,
    int to, {
    String source = 'watch',
    String stage = 'asleepUnspecified',
  }) => {
    'uuid': id,
    'source': source,
    'sourceName': 'Device $source',
    'stage': stage,
    'startMs': day.add(Duration(minutes: from)).millisecondsSinceEpoch,
    'endMs': day.add(Duration(minutes: to)).millisecondsSinceEpoch,
  };

  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
    journal = SleepJournal(store, 'first');
    calls.clear();
    samples.clear();
    final saved = <(String, String), Map<String, String>>{};
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      calls.add(call);
      if (call.method == 'readSamples') return samples;
      final args = call.arguments as Map;
      final scope = args['scope'] as String;
      if (call.method == 'clearSleepChoices') {
        saved.removeWhere((key, _) => key.$1 == scope);
        return null;
      }
      final key = (scope, args['day'] as String);
      switch (call.method) {
        case 'readSleepChoices':
          return saved[key] ?? <String, String>{};
        case 'writeSleepChoices':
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

  test(
    'an unconfirmed, skipped or closed day never queries HealthKit',
    () async {
      expect(await journal.selected(day), isNull);
      expect((await health.readSelectedSleep({})).sessions, isEmpty);
      await journal.clearDay(day);
      expect(store.localJournalGeneration(), isNull);
      expect(calls, isEmpty);
      await journal.save(day, SleepChoices({nightKey: null}));
      expect(await journal.selected(day), isNull);
      await journal.save(day, SleepChoices({nightKey: SleepKind.night}));
      expect(await journal.selected(day, isCurrent: () => false), isNull);
      expect(calls.map((call) => call.method), [
        'writeSleepChoices',
        'readSleepChoices',
        'writeSleepChoices',
        'readSleepChoices',
      ]);
    },
  );

  test('replacing the overnight source preserves an independent nap', () async {
    samples.addAll([
      row(watch, -30, 450),
      row(awake, 180, 200, stage: 'awake'),
      row(garmin, -15, 455, source: 'garmin'),
      row(nap, 840, 865),
    ]);
    final sessions = (await health.readSleep(day)).sessions;
    final first = sessions.first, second = sessions[1], rest = sessions.last;
    final original = SleepChoices()
        .accept(first, sessions)
        .accept(rest, sessions);
    expect(original.skipped(second), isTrue);
    expect(original.replaces(second, sessions), isTrue);
    final changed = original.accept(second, sessions);
    expect(changed.skipped(first), isTrue);
    expect(changed.accepted, {garmin: SleepKind.night, nap: SleepKind.nap});
    expect(original.accepted, {nightKey: SleepKind.night, nap: SleepKind.nap});
    await journal.save(day, changed);
    expect(calls.last.arguments['choices'], {
      nightKey: 'skipped',
      garmin: 'night',
      nap: 'nap',
    });
    final reopened = await journal.read(day);
    expect(reopened.skipped(first), isTrue);
    expect(reopened.undo(first).entries.containsKey(first.key), isFalse);
    expect(reopened.skip(rest).accepted, {garmin: SleepKind.night});
    final selected = (await journal.selected(day))!;
    expect(selected.missing, isFalse);
    expect(selected.result.sessions.map((s) => s.key), [garmin, nap]);
    expect(calls.last.arguments['ids'], unorderedEquals([garmin, nap]));
  });

  test('an unavailable wake sample hides only the incomplete group', () async {
    final choices = SleepChoices({
      nightKey: SleepKind.night,
      nap: SleepKind.nap,
    });
    await journal.save(day, choices);
    samples.addAll([
      row(watch.toUpperCase(), -30, 450),
      row(nap, 840, 865, source: 'ring'),
      row(garmin, -15, 455, source: 'unconfirmed'),
    ]);
    final partial = (await journal.selected(day))!;
    expect(partial.missing, isTrue);
    expect(
      partial.result.sessions.single.duration,
      const Duration(minutes: 25),
    );
    expect(partial.result.sourceNames, {'ring': 'Device ring'});
    samples.clear();
    final empty = (await journal.selected(day))!;
    expect(empty.missing, isTrue);
    expect(empty.result.sessions, isEmpty);
    expect((await journal.read(day)).entries, choices.entries);
    samples.addAll([
      row(watch, -30, 450),
      row(awake, 180, 200, stage: 'awake'),
      row(nap, 840, 865, source: 'ring'),
    ]);
    final complete = (await journal.selected(day))!;
    expect(complete.missing, isFalse);
    expect(
      complete.result.sessions.first.duration,
      const Duration(minutes: 460),
    );
    expect(calls.where((c) => c.method == 'writeSleepChoices'), hasLength(1));
  });

  test(
    'the saved day and classification survive a changed local wake date',
    () async {
      // In the current zone the same records now wake just after midnight tomorrow.
      samples.add(row(watch, 1000, 1450));
      final sessions = (await health.readSleep(tomorrow)).sessions;
      final night = sessions.single;
      expect(night.kind, SleepKind.night);
      final original = SleepChoices().accept(night, sessions);
      final asNap = night.withKind(SleepKind.nap);
      expect(original.replaces(asNap, sessions), isFalse);
      await journal.save(day, original.accept(asNap, sessions));
      expect(await journal.selected(tomorrow), isNull);
      expect((await journal.otherDates(tomorrow))[night.key], day);
      final selected = (await SleepJournal(store, 'first').selected(day))!;
      expect(selected.missing, isFalse);
      expect(selected.result.sessions.single.kind, SleepKind.nap);
      expect(
        selected.result.sessions.single.end.toLocal(),
        tomorrow.add(const Duration(minutes: 10)),
      );
      expect(calls.last.arguments, {
        'type': 'sleep',
        'ids': [watch],
      });
    },
  );

  test('day and profile reset are scoped to the current journal', () async {
    final second = SleepJournal(store, 'second');
    final anotherStore = JournalStore.memory();
    addTearDown(anotherStore.close);
    final another = SleepJournal(anotherStore, 'first');
    await journal.save(day, SleepChoices({nightKey: SleepKind.night}));
    expect(calls.single.arguments['scope'], matches(RegExp(r'^[0-9a-f]{64}$')));
    expect(calls.single.arguments['day'], '2026-12-29');
    await journal.save(tomorrow, SleepChoices({nap: SleepKind.nap}));
    await second.save(day, SleepChoices({garmin: null}));
    await another.save(day, SleepChoices({watch: SleepKind.night}));
    await journal.clearDay(day);
    expect((await journal.read(day)).entries, isEmpty);
    expect((await journal.read(tomorrow)).accepted, {nap: SleepKind.nap});
    await journal.clear();
    expect((await journal.read(tomorrow)).entries, isEmpty);
    expect((await second.read(day)).entries, {garmin: null});
    expect((await another.read(day)).accepted, {watch: SleepKind.night});
    expect(calls.where((c) => c.method == 'readSamples'), isEmpty);
  });

  test(
    'a changed phase set requires a new choice and retires its old key',
    () async {
      final original = SleepChoices({
        watch: SleepKind.night,
        nap: SleepKind.nap,
      });
      samples.addAll([
        row(watch, -30, 450),
        row(awake, 180, 200, stage: 'awake'),
      ]);
      final sessions = (await health.readSleep(day)).sessions;
      final changed = sessions.single;
      expect(original.replaces(changed, sessions), isTrue);
      final updated = original.accept(changed, sessions);
      expect(updated.accepted, {nightKey: SleepKind.night, nap: SleepKind.nap});
      expect(updated.entries[watch], isNull);
    },
  );

  test(
    'switching to Polar after a late Oura stage retires the old night only',
    () async {
      samples.addAll([
        row(watch, -30, 450, source: 'oura'),
        row(nap, 840, 865, source: 'oura'),
      ]);
      final original = (await health.readSleep(day)).sessions;
      final saved = SleepChoices()
          .accept(original.first, original)
          .accept(original.last, original);
      samples.addAll([
        row('deep', 0, 90, source: 'oura', stage: 'asleepDeep'),
        row('polar', -15, 450, source: 'polar'),
      ]);
      final updated = (await health.readSleep(day)).sessions;
      final polar = updated.singleWhere((item) => item.source == 'polar');
      expect(saved.replaces(polar, updated), isTrue);
      expect(saved.accepted, {watch: SleepKind.night, nap: SleepKind.nap});
      final chosen = saved.accept(polar, updated);
      expect(chosen.skipped(original.first), isTrue);
      expect(chosen.skipped(updated.first), isTrue);
      await journal.save(day, chosen);
      final reopened = (await journal.selected(day))!;
      expect(reopened.missing, isFalse);
      expect(reopened.result.sessions.map((s) => s.key), ['polar', nap]);
    },
  );

  test(
    'stored overlaps fail closed without discarding unrelated sleep',
    () async {
      samples.addAll([
        row(watch, -30, 450),
        row(garmin, -15, 455, source: 'garmin'),
        row(nap, 840, 865),
      ]);
      final result = await health.readSelectedSleep({
        watch: SleepKind.night,
        garmin: SleepKind.night,
        nap: SleepKind.nap,
      });
      expect(result.sessions.single.key, nap);
      expect(result.sourceNames, {'watch': 'Device watch'});
    },
  );

  test(
    'an awakening shared by two separate sessions is not a duplicate',
    () async {
      samples.addAll([
        row(watch, -30, 450),
        row(awake, 445, 845, stage: 'awake'),
        row(nap, 840, 865),
      ]);
      final sessions = (await health.readSleep(day)).sessions;
      final first = sessions.first, last = sessions.last;
      expect(first.overlaps(last), isFalse);
      final choices = SleepChoices().accept(first, sessions);
      expect(choices.replaces(last, sessions), isFalse);
      await journal.save(day, choices.accept(last, sessions));
      final selected = (await journal.selected(day))!;
      expect(selected.result.sessions.map((s) => s.duration.inMinutes), [
        475,
        20,
      ]);
      expect(calls.last.arguments['ids'], unorderedEquals([watch, awake, nap]));
    },
  );
}
