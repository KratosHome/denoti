import 'package:flutter/services.dart';

import 'sleep_import.dart';
import 'workout_import.dart';

enum HealthType { sleep, workouts }

typedef SleepResult = ({
  Map<String, SleepPreview> previews,
  Map<String, String> sourceNames,
});

typedef WorkoutResult = ({
  WorkoutPreview preview,
  Map<String, String> sourceNames,
});

typedef _Sample = ({
  String uuid,
  String source,
  String name,
  DateTime start,
  DateTime end,
  Map<Object?, Object?> fields,
});

class HealthAccess {
  const HealthAccess();

  static const channel = MethodChannel('app.denoti.journal/health');
  static const workoutEvents = EventChannel(
    'app.denoti.journal/health/workouts',
  );
  static int _nextWatch = 0;
  static final _stages = SleepStage.values.asNameMap();
  static final _kinds = WorkoutKind.values.asNameMap();

  Future<bool> isAvailable() async {
    try {
      return await channel.invokeMethod<bool>('isAvailable') == true;
    } on MissingPluginException {
      return false;
    }
  }

  /// Completion only means the system finished handling the request.
  Future<void> requestAccess(Set<HealthType> types) async {
    if (types.isEmpty) throw PlatformException(code: 'invalidArguments');
    await channel.invokeMethod<void>('requestAccess', {
      'types': [for (final type in types) type.name],
    });
  }

  Future<SleepResult> readSleep(DateTime day) async {
    final start = DateTime(
      day.year,
      day.month,
      day.day - 1,
      12,
    ).millisecondsSinceEpoch;
    final end = DateTime(
      day.year,
      day.month,
      day.day,
      12,
    ).millisecondsSinceEpoch;
    final data = await channel.invokeMethod<Object?>('readSamples', {
      'type': HealthType.sleep.name,
      'startMs': start,
      'endMs': end,
    });
    final rows = _samples(data, HealthType.sleep, start, end);
    final samples = <ImportedSleepSample>[];
    final names = <String, String>{};
    for (final row in rows) {
      final stage = _stages[row.fields['stage']];
      if (stage == null) continue;
      samples.add(
        ImportedSleepSample(
          uuid: row.uuid,
          source: row.source,
          stage: stage,
          start: row.start,
          end: row.end,
        ),
      );
      names[row.source] = row.name;
    }
    final previews = previewSleep(samples);
    names.removeWhere((source, _) => !previews.containsKey(source));
    return (
      previews: previews,
      sourceNames: Map<String, String>.unmodifiable(names),
    );
  }

  /// Reopen only the records the user explicitly attached to this day.
  Future<WorkoutResult?> readSelectedWorkouts(
    DateTime day,
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return null;
    final start = DateTime(day.year, day.month, day.day).millisecondsSinceEpoch;
    final end = DateTime(
      day.year,
      day.month,
      day.day + 1,
    ).millisecondsSinceEpoch;
    final data = await channel.invokeMethod<Object?>('readSamples', {
      'type': HealthType.workouts.name,
      'startMs': start,
      'endMs': end,
      'ids': ids.toList(),
    });
    final selected = <String, ({ImportedWorkout workout, String name})>{};
    for (final row in _samples(data, HealthType.workouts, start, end)) {
      final id = row.uuid.trim().toLowerCase();
      if (!ids.contains(id)) continue;
      selected[id] = (workout: _workout(row), name: row.name);
    }
    if (selected.isEmpty) return null;
    return _workoutResult(selected.values);
  }

  WorkoutResult _workoutResult(
    Iterable<({ImportedWorkout workout, String name})> rows,
  ) {
    return (
      preview: previewWorkouts(rows.map((row) => row.workout)),
      sourceNames: Map<String, String>.unmodifiable({
        for (final row in rows) row.workout.source: row.name,
      }),
    );
  }

  /// One active day at a time. Closing the preview discards the entire index.
  Stream<WorkoutResult> watchWorkouts(DateTime day) {
    final id = ++_nextWatch;
    final start = DateTime(day.year, day.month, day.day).millisecondsSinceEpoch;
    final end = DateTime(
      day.year,
      day.month,
      day.day + 1,
    ).millisecondsSinceEpoch;
    final byId = <String, ({ImportedWorkout workout, String name})>{};
    return workoutEvents
        .receiveBroadcastStream({'id': id, 'startMs': start, 'endMs': end})
        .where((event) => event is! Map || event['id'] == id)
        .map((event) {
          if (event is! Map<Object?, Object?>) {
            throw PlatformException(code: 'failed');
          }
          if (event['error'] case final String code) {
            throw PlatformException(code: code);
          }
          final deleted = event['deleted'];
          if (deleted is! List<Object?> ||
              deleted.any((uuid) => uuid is! String || uuid.trim().isEmpty)) {
            throw PlatformException(code: 'failed');
          }
          // Validate the full update before changing any existing entries.
          final additions = [
            for (final row in _samples(
              event['added'],
              HealthType.workouts,
              start,
              end,
            ))
              (workout: _workout(row), name: row.name),
          ];
          for (final entry in additions) {
            byId[entry.workout.uuid] = entry;
          }
          for (final uuid in deleted.cast<String>()) {
            byId.remove(uuid.trim().toLowerCase());
          }
          return _workoutResult(byId.values);
        });
  }

  ImportedWorkout _workout(_Sample row) {
    final active = row.fields['activeMs'];
    final distance = row.fields['distanceMeters'];
    if (active is! int ||
        active <= 0 ||
        active > row.end.difference(row.start).inMilliseconds ||
        distance != null &&
            (distance is! num || !distance.isFinite || distance < 0)) {
      throw PlatformException(code: 'failed');
    }
    return ImportedWorkout(
      uuid: row.uuid,
      source: row.source,
      kind: _kinds[row.fields['kind']] ?? WorkoutKind.other,
      start: row.start,
      end: row.end,
      activeDuration: Duration(milliseconds: active),
      distanceMeters: (distance as num?)?.toDouble(),
    );
  }

  List<_Sample> _samples(Object? rows, HealthType type, int lower, int upper) {
    if (rows is! List<Object?>) throw PlatformException(code: 'failed');

    final samples = <_Sample>[];
    for (final row in rows) {
      if (row is! Map<Object?, Object?>) {
        throw PlatformException(code: 'failed');
      }
      final uuid = row['uuid'];
      final source = row['source'];
      final name = row['sourceName'];
      final start = row['startMs'];
      final end = row['endMs'];
      if (uuid is! String ||
          uuid.trim().isEmpty ||
          source is! String ||
          source.trim().isEmpty ||
          name is! String ||
          name.trim().isEmpty ||
          start is! int ||
          end is! int ||
          end <= start ||
          end > 8640000000000000) {
        throw PlatformException(code: 'failed');
      }
      // Clip overlapping sleep samples. Workouts belong to their start date.
      final sleep = type == HealthType.sleep;
      if (start >= upper || (sleep ? end <= lower : start < lower)) continue;
      samples.add((
        uuid: uuid,
        source: source.trim(),
        name: name.trim(),
        start: DateTime.fromMillisecondsSinceEpoch(
          start < lower ? lower : start,
          isUtc: true,
        ),
        end: DateTime.fromMillisecondsSinceEpoch(
          sleep && end > upper ? upper : end,
          isUtc: true,
        ),
        fields: row,
      ));
    }
    return samples;
  }
}
