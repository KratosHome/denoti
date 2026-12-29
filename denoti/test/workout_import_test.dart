import 'package:denoti/health/workout_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 12, 29, 8);
  final walk = ImportedWorkout(
    uuid: '54c91bb6-1804-4026-9c37-8d8326a19c08',
    source: 'Apple Watch',
    kind: WorkoutKind.walking,
    start: start,
    end: start.add(const Duration(minutes: 20)),
    activeDuration: const Duration(minutes: 20),
  );
  ImportedWorkout run({
    String uuid = 'befd925d-3e58-4f47-a2a5-bac0a9d10fb7',
    String source = 'Garmin Connect',
    int from = 20,
    int until = 65,
    int active = 40,
    double distance = 7500,
  }) => ImportedWorkout(
    uuid: uuid,
    source: source,
    kind: WorkoutKind.running,
    start: start.add(Duration(minutes: from)),
    end: start.add(Duration(minutes: until)),
    activeDuration: Duration(minutes: active),
    distanceMeters: distance,
  );

  test('adjacent walk and run exclude pauses and repeated UUIDs', () {
    final garmin = run();
    final preview = previewWorkouts([
      garmin,
      walk,
      run(uuid: garmin.uuid.toUpperCase()),
      walk,
    ]);
    expect(preview.included.map((w) => w.uuid), [walk.uuid, garmin.uuid]);
    expect(preview.included.last.distanceMeters, 7500);
    expect(preview.needsChoice, isEmpty);
    expect(preview.activeDuration, const Duration(hours: 1));
    expect(preview.walkingDuration, const Duration(minutes: 20));
  });

  test('two sources for a run require a choice before counting it', () {
    final garmin = run();
    final watch = run(uuid: 'watch', source: 'Apple Watch', from: 21);
    final preview = previewWorkouts([watch, walk, garmin]);
    expect(preview.needsChoice, [garmin, watch]);
    expect(preview.included, [walk]);
    expect(preview.activeDuration, const Duration(minutes: 20));
    final chosen = previewWorkouts([...preview.included, garmin]);
    expect(chosen.needsChoice, isEmpty);
    expect(chosen.activeDuration, const Duration(hours: 1));
    expect(chosen.walkingDuration, const Duration(minutes: 20));
  });

  test('nested and chained overlaps remain pending in any input order', () {
    final outer = run();
    final nested = run(uuid: 'nested', from: 25, until: 30, active: 5);
    final tail = run(uuid: 'tail', from: 60, until: 100);
    final last = run(uuid: 'last', from: 99, until: 139);
    final preview = previewWorkouts([last, nested, tail, outer]);
    expect(preview.needsChoice, [outer, nested, tail, last]);
    expect(preview.included, isEmpty);
    expect(preview.activeDuration, Duration.zero);
  });

  test('invalid workout values cannot enter a preview', () {
    expect(() => run(uuid: ' '), throwsArgumentError);
    expect(() => run(source: ''), throwsArgumentError);
    expect(() => run(until: 19), throwsArgumentError);
    expect(() => run(active: 46), throwsArgumentError);
    expect(() => run(active: 0), throwsArgumentError);
    expect(() => run(distance: double.nan), throwsArgumentError);
    expect(() => run(distance: -1), throwsArgumentError);
  });
}
