import 'package:intl/intl.dart' show NumberFormat;

import '../health/workout_import.dart';
import '../l10n/generated/strings.dart';

String healthDuration(Strings s, Duration duration) {
  final format = NumberFormat.decimalPattern(s.localeName).format;
  final minutes = duration.inMinutes.remainder(60);
  return [
    if (duration.inHours > 0) '${format(duration.inHours)} ${s.hours}',
    if (minutes > 0) '${format(minutes)} ${s.minutes}',
    if (duration.inMinutes == 0) '<${format(1)} ${s.minutes}',
  ].join(' ');
}

String workoutLabel(Strings s, WorkoutKind kind) => switch (kind) {
  WorkoutKind.walking => s.healthWalking,
  WorkoutKind.running => s.healthRunning,
  WorkoutKind.cycling => s.healthCycling,
  WorkoutKind.swimming => s.healthSwimming,
  WorkoutKind.strength => s.healthStrength,
  WorkoutKind.hiking => s.healthHiking,
  WorkoutKind.yoga => s.healthYoga,
  WorkoutKind.hiit => s.healthHiit,
  WorkoutKind.elliptical => s.healthElliptical,
  WorkoutKind.rowing => s.healthRowing,
  WorkoutKind.pilates => s.healthPilates,
  WorkoutKind.other => s.healthOtherWorkout,
};
