enum WorkoutKind {
  walking,
  running,
  cycling,
  swimming,
  strength,
  hiking,
  yoga,
  hiit,
  elliptical,
  rowing,
  pilates,
  other,
}

final class ImportedWorkout {
  ImportedWorkout({
    required String uuid,
    required String source,
    required this.kind,
    required this.start,
    required this.end,
    required this.activeDuration,
    this.distanceMeters,
  }) : uuid = uuid.trim().toLowerCase(),
       source = source.trim() {
    if (this.uuid.isEmpty || this.source.isEmpty) {
      throw ArgumentError('Missing workout identity');
    }
    if (activeDuration <= Duration.zero ||
        activeDuration > end.difference(start)) {
      throw ArgumentError('Invalid workout duration');
    }
    final distance = distanceMeters;
    if (distance != null && (!distance.isFinite || distance < 0)) {
      throw ArgumentError('Invalid workout distance');
    }
  }

  final String uuid;
  final String source;
  final WorkoutKind kind;
  final DateTime start;
  final DateTime end;
  final Duration activeDuration;
  final double? distanceMeters;
}

final class WorkoutPreview {
  WorkoutPreview._(
    this.included,
    this.needsChoice,
    this.activeDuration,
    this.walkingDuration,
  );

  final List<ImportedWorkout> included;
  final List<ImportedWorkout> needsChoice;
  final Duration activeDuration;
  final Duration walkingDuration;
}

/// Only unambiguous workouts contribute to the totals. After a source choice,
/// run the preview again with the rejected UUIDs removed.
WorkoutPreview previewWorkouts(Iterable<ImportedWorkout> samples) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  final sorted = byId.values.toList()
    ..sort((a, b) {
      final order = a.start.compareTo(b.start);
      return order == 0 ? a.uuid.compareTo(b.uuid) : order;
    });
  final included = <ImportedWorkout>[];
  final needsChoice = <ImportedWorkout>[];
  var active = Duration.zero;
  var walking = Duration.zero;
  var i = 0;
  while (i < sorted.length) {
    final first = i;
    final workout = sorted[i++];
    var end = workout.end;
    // Keep the entire overlapping group pending, including nested intervals.
    while (i < sorted.length && sorted[i].start.isBefore(end)) {
      final next = sorted[i++];
      if (next.end.isAfter(end)) end = next.end;
    }
    if (i > first + 1) {
      needsChoice.addAll(sorted.getRange(first, i));
      continue;
    }
    included.add(workout);
    active += workout.activeDuration;
    if (workout.kind == WorkoutKind.walking) walking += workout.activeDuration;
  }
  return WorkoutPreview._(
    List.unmodifiable(included),
    List.unmodifiable(needsChoice),
    active,
    walking,
  );
}
