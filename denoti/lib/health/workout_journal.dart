import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;

import '../data/journal_store.dart';
import 'health_access.dart';
import 'workout_import.dart';

enum WorkoutChoice { accepted, skipped }

/// Each identifier is for one immutable HealthKit object. An edit in Health
/// produces a new identifier that must be reviewed independently.
final class WorkoutChoices {
  WorkoutChoices([Map<String, WorkoutChoice> entries = const {}])
    : entries = Map.unmodifiable(entries);

  final Map<String, WorkoutChoice> entries;

  Set<String> get accepted => {
    for (final item in entries.entries)
      if (item.value == WorkoutChoice.accepted) item.key,
  };

  Iterable<ImportedWorkout> conflicts(
    ImportedWorkout next,
    Iterable<ImportedWorkout> workouts,
  ) => workouts.where(
    (item) =>
        item.uuid != next.uuid &&
        next.start.isBefore(item.end) &&
        item.start.isBefore(next.end),
  );

  WorkoutChoices choose(
    ImportedWorkout item,
    WorkoutChoice? choice,
    Iterable<ImportedWorkout> workouts,
  ) {
    final changed = {...entries};
    if (choice == null) {
      changed.remove(item.uuid);
    } else {
      if (choice == WorkoutChoice.accepted) {
        for (final overlap in conflicts(item, workouts)) {
          changed[overlap.uuid] = WorkoutChoice.skipped;
        }
      }
      changed[item.uuid] = choice;
    }
    return WorkoutChoices(changed);
  }
}

final class WorkoutJournal {
  const WorkoutJournal(this.store, this.profile);

  final JournalStore store;
  final String profile;

  Future<String?> _scope({bool create = false}) async {
    final generation = store.localJournalGeneration(create: create);
    if (generation == null) return null;
    final digest = await Sha256().hash(
      utf8.encode('denoti.workouts.v1/$generation/$profile'),
    );
    return digest.bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  String _day(DateTime day) => day.toIso8601String().split('T').first;

  Future<WorkoutChoices> read(DateTime day) async {
    final scope = await _scope();
    if (scope == null) return WorkoutChoices();
    final raw = await HealthAccess.channel.invokeMapMethod<String, String>(
      'readWorkoutChoices',
      {'scope': scope, 'day': _day(day)},
    );
    if (raw == null) throw const FormatException();
    return WorkoutChoices(
      raw.map(
        (id, value) =>
            MapEntry(id.toLowerCase(), WorkoutChoice.values.byName(value)),
      ),
    );
  }

  Future<void> save(DateTime day, WorkoutChoices choices) async {
    final scope = await _scope(create: true);
    if (scope == null) throw StateError('Journal unavailable');
    await HealthAccess.channel.invokeMethod<void>('writeWorkoutChoices', {
      'scope': scope,
      'day': _day(day),
      'choices': choices.entries.map((id, choice) => MapEntry(id, choice.name)),
    });
  }

  Future<void> clear() async {
    final scope = await _scope();
    if (scope == null) return;
    await HealthAccess.channel.invokeMethod<void>('clearWorkoutChoices', {
      'scope': scope,
    });
  }

  Future<WorkoutResult?> selected(DateTime day) async {
    final choices = await read(day);
    return const HealthAccess().readSelectedWorkouts(day, choices.accepted);
  }
}
