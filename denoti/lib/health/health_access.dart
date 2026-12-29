import 'package:flutter/services.dart';

import 'sleep_import.dart';
import 'workout_import.dart';

enum HealthType { sleep, workouts }

typedef SleepResult = ({
  List<SleepSession> sessions,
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
    // Read complete neighboring dates. Assign each session once, only after
    // grouping its phases and subtracting wake intervals in absolute time.
    final start = DateTime(
      day.year,
      day.month,
      day.day - 1,
    ).millisecondsSinceEpoch;
    final end = DateTime(
      day.year,
      day.month,
      day.day + 2,
    ).millisecondsSinceEpoch;
    final data = await channel.invokeMethod<Object?>('readSamples', {
      'type': HealthType.sleep.name,
      'startMs': start,
      'endMs': end,
    });
    final rows = _sleepRows(_samples(data, HealthType.sleep, start, end));
    return _sleepResult(sleepSessions(rows.samples.values, day), rows.names);
  }

  /// Reopen the exact groups approved on this diary date. Missing wake samples
  /// would inflate the result, so an incomplete group has no displayed duration.
  Future<SleepResult> readSelectedSleep(Map<String, SleepKind> groups) async {
    if (groups.isEmpty) return _sleepResult(const [], const {});
    final ids = {for (final key in groups.keys) ...key.split(',')};
    final data = await channel.invokeMethod<Object?>('readSamples', {
      'type': HealthType.sleep.name,
      'ids': ids.toList(),
    });
    final rows = _sleepRows(
      _samples(data, HealthType.sleep).where((row) => ids.contains(row.uuid)),
    );
    final sessions = <SleepSession>[];
    for (final group in groups.entries) {
      final samples = group.key
          .split(',')
          .map((id) => rows.samples[id])
          .nonNulls;
      final session = restoreSleepSession(samples, group.value);
      if (session != null && session.key == group.key) sessions.add(session);
    }
    sessions.sort((a, b) => a.start.compareTo(b.start));
    // Fail closed if two stored alternatives can no longer be reconciled.
    final available = sessions.where(
      (item) => !sessions.any((other) => other != item && item.overlaps(other)),
    );
    return _sleepResult(available, rows.names);
  }

  ({Map<String, ImportedSleepSample> samples, Map<String, String> names})
  _sleepRows(Iterable<_Sample> rows) {
    final samples = <String, ImportedSleepSample>{};
    final names = <String, String>{};
    for (final row in rows) {
      final stage = _stages[row.fields['stage']];
      if (stage == null || stage == SleepStage.inBed) continue;
      samples[row.uuid] = ImportedSleepSample(
        uuid: row.uuid,
        source: row.source,
        stage: stage,
        start: row.start,
        end: row.end,
      );
      names[row.source] = row.name;
    }
    return (samples: samples, names: names);
  }

  SleepResult _sleepResult(
    Iterable<SleepSession> sessions,
    Map<String, String> names,
  ) {
    final items = List<SleepSession>.unmodifiable(sessions);
    return (
      sessions: items,
      sourceNames: Map<String, String>.unmodifiable({
        for (final item in items) item.source: names[item.source]!,
      }),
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
      final id = row.uuid;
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

  List<_Sample> _samples(
    Object? rows,
    HealthType type, [
    int? lower,
    int? upper,
  ]) {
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
          start < -8640000000000000 ||
          end <= start ||
          end > 8640000000000000) {
        throw PlatformException(code: 'failed');
      }
      // A confirmed sleep group is read by UUID even after a time zone change.
      final sleep = type == HealthType.sleep;
      if (upper != null && start >= upper) continue;
      if (lower != null && (sleep ? end <= lower : start < lower)) continue;
      samples.add((
        uuid: uuid.trim().toLowerCase(),
        source: source.trim(),
        name: name.trim(),
        start: DateTime.fromMillisecondsSinceEpoch(start, isUtc: true),
        end: DateTime.fromMillisecondsSinceEpoch(end, isUtc: true),
        fields: row,
      ));
    }
    return samples;
  }
}
