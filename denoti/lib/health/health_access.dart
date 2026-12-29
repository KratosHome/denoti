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
    final rows = await _read(
      HealthType.sleep,
      DateTime(day.year, day.month, day.day - 1, 12),
      DateTime(day.year, day.month, day.day, 12),
    );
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

  Future<WorkoutResult> readWorkouts(DateTime day) async {
    final rows = await _read(
      HealthType.workouts,
      DateTime(day.year, day.month, day.day),
      DateTime(day.year, day.month, day.day + 1),
    );
    final workouts = <ImportedWorkout>[];
    final names = <String, String>{};
    for (final row in rows) {
      final active = row.fields['activeMs'];
      final distance = row.fields['distanceMeters'];
      if (active is! int ||
          active <= 0 ||
          active > row.end.difference(row.start).inMilliseconds ||
          distance != null &&
              (distance is! num || !distance.isFinite || distance < 0)) {
        throw PlatformException(code: 'failed');
      }
      workouts.add(
        ImportedWorkout(
          uuid: row.uuid,
          source: row.source,
          kind: _kinds[row.fields['kind']] ?? WorkoutKind.other,
          start: row.start,
          end: row.end,
          activeDuration: Duration(milliseconds: active),
          distanceMeters: (distance as num?)?.toDouble(),
        ),
      );
      names[row.source] = row.name;
    }
    return (
      preview: previewWorkouts(workouts),
      sourceNames: Map<String, String>.unmodifiable(names),
    );
  }

  Future<List<_Sample>> _read(
    HealthType type,
    DateTime from,
    DateTime until,
  ) async {
    final lower = from.millisecondsSinceEpoch;
    final upper = until.millisecondsSinceEpoch;
    final rows = await channel.invokeMethod<Object?>('readSamples', {
      'type': type.name,
      'startMs': lower,
      'endMs': upper,
    });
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
