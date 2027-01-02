import 'workout_import.dart';

typedef WorkoutSession = ({WorkoutKind kind, Duration duration});

/// The only HealthKit values shared with other devices. No sample identifiers,
/// source names, absolute times, distances or individual sleep phases.
final class HealthDaySummary {
  const HealthDaySummary({
    this.night = Duration.zero,
    this.nap = Duration.zero,
    this.workouts = const {},
  }) : _sessions = const [];

  const HealthDaySummary._(this.night, this.nap, this.workouts, this._sessions);

  // One workout already fits the original daily summary. If a source splits
  // a day into an excessive number of fragments, keep all its totals.
  static const maxSessions = 1024;
  static const _limit = Duration(days: 7);
  static const _error = FormatException('Invalid health summary');
  static final _kinds = WorkoutKind.values.asNameMap();

  factory HealthDaySummary.fromWorkouts(Iterable<WorkoutSession> sessions) {
    final totals = <WorkoutKind, Duration>{};
    final ordered = <WorkoutSession>[];
    for (final session in sessions) {
      totals[session.kind] =
          (totals[session.kind] ?? Duration.zero) + session.duration;
      if (ordered.length <= maxSessions) ordered.add(session);
    }
    return HealthDaySummary._(
      Duration.zero,
      Duration.zero,
      Map.unmodifiable(totals),
      ordered.length > 1 && ordered.length <= maxSessions
          ? List.unmodifiable(ordered)
          : const [],
    );
  }

  final Duration night, nap;
  final Map<WorkoutKind, Duration> workouts;
  final List<WorkoutSession> _sessions;

  List<WorkoutSession> get workoutSessions => _sessions.isNotEmpty
      ? _sessions
      : List.unmodifiable(
          workouts.entries.map((e) => (kind: e.key, duration: e.value)),
        );

  Duration get sleep => night + nap;
  Duration get sport => workouts.values.fold(Duration.zero, (a, b) => a + b);
  Duration get walk => workouts[WorkoutKind.walking] ?? Duration.zero;
  bool get isEmpty => sleep == Duration.zero && workouts.isEmpty;

  HealthDaySummary copyWith({
    Duration? night,
    Duration? nap,
    Map<WorkoutKind, Duration>? workouts,
  }) => HealthDaySummary._(
    night ?? this.night,
    nap ?? this.nap,
    workouts ?? this.workouts,
    workouts == null ? _sessions : const [],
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

  // Kept separate so peers supporting only day totals see the same v1 data.
  List<List<Object>>? workoutJson() => _sessions.isEmpty
      ? null
      : [
          for (final session in _sessions)
            [session.kind.name, session.duration.inMilliseconds],
        ];

  static Duration _time(Object? value) {
    // Allow overnight shifts, daylight saving changes and endurance events.
    if (value is! int || value <= 0 || value > _limit.inMilliseconds) {
      throw _error;
    }
    return Duration(milliseconds: value);
  }

  factory HealthDaySummary.fromWorkoutJson(Object? json) {
    if (json is! List || json.length < 2 || json.length > maxSessions) {
      throw _error;
    }
    final summary = HealthDaySummary.fromWorkouts(
      json.map((item) {
        if (item case [String type, int ms]) {
          final kind = _kinds[type] ?? (throw _error);
          return (kind: kind, duration: _time(ms));
        }
        throw _error;
      }),
    );
    if (summary.sport > _limit) throw _error;
    return summary;
  }

  factory HealthDaySummary.fromJson(Map<String, dynamic> json) {
    if (json.keys.any(
      (key) => !const {'night', 'nap', 'workouts'}.contains(key),
    )) {
      throw _error;
    }
    final workouts = <WorkoutKind, Duration>{};
    if (json.containsKey('workouts')) {
      final items = json['workouts'];
      if (items is! Map<String, dynamic> || items.isEmpty) throw _error;
      for (final entry in items.entries) {
        final kind = _kinds[entry.key] ?? (throw _error);
        workouts[kind] = _time(entry.value);
      }
    }
    final summary = HealthDaySummary(
      night: json.containsKey('night') ? _time(json['night']) : Duration.zero,
      nap: json.containsKey('nap') ? _time(json['nap']) : Duration.zero,
      workouts: Map.unmodifiable(workouts),
    );
    if (summary.sport > _limit || summary.sleep > _limit) throw _error;
    return summary;
  }

  bool sameWorkoutTotals(HealthDaySummary other) =>
      workouts.length == other.workouts.length &&
      workouts.entries.every((item) => other.workouts[item.key] == item.value);

  @override
  bool operator ==(Object other) =>
      other is HealthDaySummary &&
      night == other.night &&
      nap == other.nap &&
      sameWorkoutTotals(other) &&
      _sessions.length == other._sessions.length &&
      _sessions.indexed.every((e) => other._sessions[e.$1] == e.$2);

  @override
  int get hashCode => Object.hash(
    night,
    nap,
    Object.hashAllUnordered(
      workouts.entries.map((e) => Object.hash(e.key, e.value)),
    ),
    Object.hashAll(_sessions),
  );
}
