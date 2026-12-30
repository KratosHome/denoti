import '../data/journal_store.dart';
import 'health_choice_journal.dart';
import 'health_access.dart';
import 'workout_import.dart';

enum WorkoutChoice { accepted, skipped }

typedef WorkoutSelection = ({WorkoutResult? result, bool missing});

WorkoutSelection _selection(WorkoutResult? result, int expected) {
  final preview = result?.preview;
  final count = preview == null
      ? 0
      : preview.included.length + preview.needsChoice.length;
  return (result: result, missing: count < expected);
}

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

final class WorkoutJournal extends HealthChoiceJournal {
  const WorkoutJournal(JournalStore store, String profile)
    : super(store, profile, HealthType.workouts);

  Future<WorkoutChoices> read(DateTime day) async {
    final raw = await readValues(day);
    return WorkoutChoices(
      raw.map(
        (id, value) =>
            MapEntry(id.toLowerCase(), WorkoutChoice.values.byName(value)),
      ),
    );
  }

  Future<void> save(DateTime day, WorkoutChoices choices) => writeValues(
    day,
    choices.entries.map((id, choice) => MapEntry(id, choice.name)),
  );

  /// An empty HealthKit reply cannot distinguish revoked access from deletion.
  /// Keep the choices until the user explicitly clears them.
  Future<WorkoutSelection?> selected(
    DateTime day, {
    bool Function()? isCurrent,
  }) async {
    final ids = (await read(day)).accepted;
    if (ids.isEmpty || isCurrent?.call() == false) return null;
    final result = await const HealthAccess()
        .readSelectedWorkouts(day, ids)
        .timeout(HealthChoiceJournal.readTimeout);
    if (isCurrent?.call() == false) return null;
    return _selection(result, ids.length);
  }

  Stream<WorkoutSelection> watchSelected(DateTime day, Set<String> ids) =>
      const HealthAccess()
          .watchSelectedWorkouts(day, ids)
          .map((result) => _selection(result, ids.length));
}
