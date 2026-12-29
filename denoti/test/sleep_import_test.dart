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
