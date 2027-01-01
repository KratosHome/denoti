import 'workout_import.dart';

/// The only HealthKit values shared with other devices. No sample identifiers,
/// source names, absolute times, distances or individual sleep phases.
final class HealthDaySummary {
  const HealthDaySummary({
    this.night = Duration.zero,
    this.nap = Duration.zero,
    this.workouts = const {},
  });

  final Duration night, nap;
  final Map<WorkoutKind, Duration> workouts;

  Duration get sleep => night + nap;
  Duration get sport => workouts.values.fold(Duration.zero, (a, b) => a + b);
  Duration get walk => workouts[WorkoutKind.walking] ?? Duration.zero;
  bool get isEmpty => sleep == Duration.zero && workouts.isEmpty;

  HealthDaySummary copyWith({
    Duration? night,
    Duration? nap,
    Map<WorkoutKind, Duration>? workouts,
  }) => HealthDaySummary(
    night: night ?? this.night,
    nap: nap ?? this.nap,
    workouts: workouts ?? this.workouts,
  );

  Map<String, dynamic> toJson() => {
    if (night > Duration.zero) 'night': night.inMilliseconds,
    if (nap > Duration.zero) 'nap': nap.inMilliseconds,
    if (workouts.isNotEmpty)
      'workouts': {
        for (final kind in WorkoutKind.values)
          if (workouts[kind] case final time?) kind.name: time.inMilliseconds,
      },
  };

  factory HealthDaySummary.fromJson(Map<String, dynamic> json) {
    const error = FormatException('Invalid health summary');
    // Allow overnight shifts, daylight saving changes and endurance events.
    const limit = Duration(days: 7);
    Duration time(Object? value) {
      if (value is! int || value <= 0 || value > limit.inMilliseconds) {
        throw error;
      }
      return Duration(milliseconds: value);
    }

    if (json.keys.any(
      (key) => !const {'night', 'nap', 'workouts'}.contains(key),
    )) {
      throw error;
    }
    final workouts = <WorkoutKind, Duration>{};
    if (json.containsKey('workouts')) {
      final items = json['workouts'];
      if (items is! Map<String, dynamic> || items.isEmpty) throw error;
      for (final entry in items.entries) {
        final kind = WorkoutKind.values.asNameMap()[entry.key];
        if (kind == null) throw error;
        workouts[kind] = time(entry.value);
      }
    }
    final summary = HealthDaySummary(
      night: json.containsKey('night') ? time(json['night']) : Duration.zero,
      nap: json.containsKey('nap') ? time(json['nap']) : Duration.zero,
      workouts: Map.unmodifiable(workouts),
    );
    if (summary.sport > limit || summary.sleep > limit) throw error;
    return summary;
  }

  @override
  bool operator ==(Object other) =>
      other is HealthDaySummary &&
      night == other.night &&
      nap == other.nap &&
      workouts.length == other.workouts.length &&
      workouts.entries.every((item) => other.workouts[item.key] == item.value);

  @override
  int get hashCode => Object.hash(
    night,
    nap,
    Object.hashAllUnordered(
      workouts.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
