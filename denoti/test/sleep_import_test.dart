import 'package:denoti/health/sleep_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final night = DateTime.utc(2026, 12, 28, 23, 30);
  ImportedSleepSample sample(
    String id,
    SleepStage stage,
    int from,
    int to, {
    String source = 'watch',
  }) => ImportedSleepSample(
    uuid: id,
    source: source,
    stage: stage,
    start: night.add(Duration(minutes: from)),
    end: night.add(Duration(minutes: to)),
  );

  test('overlapping stages and UUID replays count once across midnight', () {
    final samples = [
      sample('bed', SleepStage.inBed, -30, 515),
      sample('all', SleepStage.asleepUnspecified, 0, 480),
      sample('core', SleepStage.asleepCore, 0, 180),
      sample('deep', SleepStage.asleepDeep, 180, 300),
      sample('rem', SleepStage.asleepREM, 300, 480),
      sample('wake', SleepStage.awake, 200, 215),
      sample('wake2', SleepStage.awake, 210, 220),
    ];
    final preview = previewSleep([...samples.reversed, ...samples])['watch']!;
    expect(preview.duration, const Duration(hours: 7, minutes: 40));
    expect(preview.stageDurations, {
      SleepStage.asleepCore: const Duration(minutes: 180),
      SleepStage.asleepDeep: const Duration(minutes: 100),
      SleepStage.asleepREM: const Duration(minutes: 180),
    });
    expect(preview.intervals, [
      (start: night, end: DateTime.utc(2026, 12, 29, 2, 50)),
      (
        start: DateTime.utc(2026, 12, 29, 3, 10),
        end: DateTime.utc(2026, 12, 29, 7, 30),
      ),
    ]);
  });

  test('adjacent stages join and a nap remains a separate interval', () {
    final preview = previewSleep([
      sample('nap', SleepStage.asleepUnspecified, 840, 865),
      sample('core', SleepStage.asleepCore, 0, 240),
      sample('rem', SleepStage.asleepREM, 240, 420),
    ])['watch']!;
    expect(preview.intervals, hasLength(2));
    expect(preview.duration, const Duration(hours: 7, minutes: 25));
  });

  test('a second device is an alternative, including its own wake periods', () {
    final previews = previewSleep([
      sample('a', SleepStage.asleepCore, 0, 455),
      sample('b', SleepStage.asleepUnspecified, 0, 480, source: 'garmin'),
      sample('c', SleepStage.awake, 60, 70, source: 'garmin'),
    ]);
    expect(previews['watch']!.duration, const Duration(minutes: 455));
    expect(previews['garmin']!.duration, const Duration(minutes: 470));
    expect(previews['watch']!.stageDurations, {
      SleepStage.asleepCore: const Duration(minutes: 455),
    });
    expect(previews['garmin']!.stageDurations, {
      SleepStage.asleepUnspecified: const Duration(minutes: 470),
    });
  });

  test('conflicting phases count once and keep sub-minute precision', () {
    final preview = previewSleep([
      sample('core', SleepStage.asleepCore, 0, 60),
      sample('deep', SleepStage.asleepDeep, 40, 90),
      sample('rem', SleepStage.asleepREM, 50, 55),
      ImportedSleepSample(
        uuid: 'wake',
        source: 'watch',
        stage: SleepStage.awake,
        start: night.add(const Duration(minutes: 51)),
        end: night.add(const Duration(minutes: 51, seconds: 20)),
      ),
    ])['watch']!;
    expect(preview.stageDurations, {
      SleepStage.asleepCore: const Duration(minutes: 40),
      SleepStage.asleepUnspecified: const Duration(minutes: 19, seconds: 40),
      SleepStage.asleepDeep: const Duration(minutes: 30),
    });
    expect(preview.duration, const Duration(minutes: 89, seconds: 40));
    expect(preview.intervals, hasLength(2));
  });

  test('no readable sleep never produces a zero-hour suggestion', () {
    expect(previewSleep([]), isEmpty);
    expect(
      previewSleep([
        sample('bed', SleepStage.inBed, 0, 500),
        sample('awake', SleepStage.awake, 0, 10),
      ]),
      isEmpty,
    );
  });

  test('elapsed duration uses instants across a clock change', () {
    final preview = previewSleep([
      ImportedSleepSample(
        uuid: 'dst',
        source: 'watch',
        stage: SleepStage.asleepUnspecified,
        start: DateTime.parse('2026-03-28T23:30:00+02:00'),
        end: DateTime.parse('2026-03-29T07:30:00+03:00'),
      ),
    ])['watch']!;
    expect(preview.duration, const Duration(hours: 7));
  });

  group('sleep sessions', () {
    final day = DateTime(2026, 12, 29);
    DateTime at(int minutes) => DateTime(2026, 12, 29, 0, minutes);
    ImportedSleepSample local(
      String id,
      int start,
      int end, {
      SleepStage stage = SleepStage.asleepUnspecified,
      String source = 'watch',
    }) => ImportedSleepSample(
      uuid: id,
      source: source,
      stage: stage,
      start: at(start),
      end: at(end),
    );

    test('one night and an afternoon nap belong to the local wake day', () {
      final rows = [
        local('bed', -65, 480, stage: SleepStage.inBed),
        local('all', -30, 450),
        local('Deep', -30, 150, stage: SleepStage.asleepDeep),
        local('REM', 150, 450, stage: SleepStage.asleepREM),
        local('awake', 140, 160, stage: SleepStage.awake),
        local('nap', 810, 842),
        local('later', 1380, 1830),
      ];
      final sessions = sleepSessions([...rows.reversed, ...rows], day);
      expect(sessions, hasLength(2));
      final rest = sessions.first;
      expect(rest.start, at(-30).toUtc());
      expect(rest.end, at(450).toUtc());
      expect(rest.duration, const Duration(hours: 7, minutes: 40));
      expect(rest.kind, SleepKind.night);
      expect(rest.ids, {'deep', 'rem', 'all', 'awake'});
      expect(rest.key, 'all,awake,deep,rem');
      expect(sessions.last.kind, SleepKind.nap);
      expect(sessions.last.duration, const Duration(minutes: 32));
      expect(sleepSessions(rows, at(-1)), isEmpty);
      expect(sleepSessions(rows, at(1440)).single.key, 'later');
    });

    test('Oura phases survive replay, reclassification and restore', () {
      final rows = [
        local('summary', 0, 480, source: 'Oura'),
        local('core', 10, 120, stage: SleepStage.asleepCore, source: 'Oura'),
        local('more', 90, 180, stage: SleepStage.asleepCore, source: 'Oura'),
        local('deep', 180, 300, stage: SleepStage.asleepDeep, source: 'Oura'),
        local('REM', 300, 470, stage: SleepStage.asleepREM, source: 'Oura'),
        local('wake', 295, 305, stage: SleepStage.awake, source: 'Oura'),
      ];
      final session = sleepSessions([
        local('bed', -15, 495, stage: SleepStage.inBed, source: 'Oura'),
        local('rem', 120, 350, stage: SleepStage.asleepREM, source: 'Oura'),
        ...rows,
      ], day).single;
      expect(session.ids, {'summary', 'core', 'more', 'deep', 'rem', 'wake'});
      expect(session.duration, const Duration(minutes: 470));
      expect(session.stageDurations, {
        SleepStage.asleepUnspecified: const Duration(minutes: 20),
        SleepStage.asleepCore: const Duration(minutes: 170),
        SleepStage.asleepDeep: const Duration(minutes: 115),
        SleepStage.asleepREM: const Duration(minutes: 165),
      });
      expect(
        session.stageDurations.values.reduce((a, b) => a + b),
        session.duration,
      );
      expect(session.stageDurations.clear, throwsUnsupportedError);
      final changed = session.withKind(SleepKind.nap);
      final restored = restoreSleepSession(rows.reversed, changed.kind)!;
      expect(changed.stageDurations, session.stageDurations);
      expect(restored.kind, SleepKind.nap);
      expect(restored.key, session.key);
      expect(restored.stageDurations, session.stageDurations);
    });

    test('short wake gaps join phases without inflating duration', () {
      final sessions = sleepSessions([
        local('a', 150, 180),
        local('gap', 180, 240, stage: SleepStage.awake),
        local('b', 240, 300),
        local('c', 300, 340),
        local('long', 340, 401, stage: SleepStage.awake),
        local('d', 401, 440),
      ], day);
      expect(sessions, hasLength(2));
      expect(sessions.first.kind, SleepKind.night);
      expect(sessions.first.key, 'a,b,c,gap');
      expect(sessions.first.duration, const Duration(minutes: 130));
      expect(sessions.last.key, 'd');
      expect(sessions.last.kind, SleepKind.nap);
      expect(sessions.last.duration, const Duration(minutes: 39));
    });

    test('effective wake date includes an exact midnight boundary', () {
      final rows = [
        local('late', -120, 5),
        local('awake', 0, 5, stage: SleepStage.awake),
      ];
      expect(sleepSessions(rows, at(-1)), isEmpty);
      final midnight = sleepSessions(rows, day).single;
      expect(midnight.end, day.toUtc());
      expect(midnight.duration, const Duration(hours: 2));
      expect(midnight.kind, SleepKind.night);
      rows.add(local('AWAKE', -1, 5, stage: SleepStage.awake));
      expect(sleepSessions(rows, day), isEmpty);
      expect(sleepSessions(rows, at(-1)).single.end, at(-1).toUtc());
    });

    test('independent sources overlap only on positive time spans', () {
      final rows = [
        local('a', -90, 480),
        local('b', -90, 475, source: 'garmin'),
        local('c', 480, 540, source: 'third'),
        local('d', 480, 540, source: 'empty'),
        local('wake', 470, 600, source: 'empty', stage: SleepStage.awake),
      ];
      final sessions = sleepSessions(rows, day);
      expect(sessions.map((s) => s.source), ['garmin', 'watch', 'third']);
      expect(sessions.first.overlaps(sessions[1]), isTrue);
      expect(sessions[1].overlaps(sessions.last), isFalse);
      expect(sessions.last.overlaps(sessions[1]), isFalse);
      final changed = sessions.last.withKind(SleepKind.night);
      expect(changed.key, sessions.last.key);
      expect(changed.duration, sessions.last.duration);
      expect(changed.kind, SleepKind.night);
      expect(sessions.last.kind, SleepKind.nap);
    });

    test(
      'restoring across DST keeps elapsed time and saved classification',
      () {
        final dst = ImportedSleepSample(
          uuid: 'dst',
          source: 'watch',
          stage: SleepStage.asleepUnspecified,
          start: DateTime.parse('2026-10-24T23:30:00+03:00'),
          end: DateTime.parse('2026-10-25T07:30:00+02:00'),
        );
        final restored = restoreSleepSession([dst, dst], SleepKind.nap)!;
        expect(restored.duration, const Duration(hours: 9));
        expect(restored.kind, SleepKind.nap);
        expect(restored.key, 'dst');
      },
    );

    test('restoring requires exactly one consistent group of records', () {
      final core = local('core', -60, 420, stage: SleepStage.asleepCore);
      final wake = local('wake', 30, 45, stage: SleepStage.awake);
      final session = restoreSleepSession([core, wake], SleepKind.night)!;
      expect(session.duration, const Duration(minutes: 465));
      expect(session.key, 'core,wake');
      expect(restoreSleepSession([], SleepKind.night), isNull);
      expect(restoreSleepSession([wake], SleepKind.night), isNull);
      for (final extra in [
        local('other', 0, 360, source: 'garmin'),
        local('nap', 720, 750),
        local('bed', -60, 420, stage: SleepStage.inBed),
        local('unrelated', 720, 750, stage: SleepStage.awake),
      ]) {
        expect(restoreSleepSession([core, extra], SleepKind.night), isNull);
      }
    });
  });

  test('invalid samples are rejected', () {
    expect(() => sample('', SleepStage.asleepCore, 0, 1), throwsArgumentError);
    expect(() => sample('a', SleepStage.asleepCore, 1, 1), throwsArgumentError);
    expect(() => sample('b', SleepStage.awake, 2, 1), throwsArgumentError);
    expect(
      () => sample('c', SleepStage.awake, 0, 1, source: '  '),
      throwsArgumentError,
    );
  });
}
