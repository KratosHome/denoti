import '../data/journal_store.dart';
import 'health_access.dart';
import 'health_choice_journal.dart';
import 'sleep_import.dart';

typedef SleepSelection = ({SleepResult result, bool missing});

/// Absent is undecided, null is explicitly skipped. A confirmed key includes
/// the IDs of every contributing phase and awakening, never the measured time.
final class SleepChoices {
  SleepChoices([Map<String, SleepKind?> entries = const {}])
    : entries = Map.unmodifiable(entries);

  final Map<String, SleepKind?> entries;

  Map<String, SleepKind> get accepted => {
    for (final entry in entries.entries) entry.key: ?entry.value,
  };

  bool skipped(SleepSession item) =>
      entries.containsKey(item.key) && entries[item.key] == null;

  Iterable<String> _alternatives(
    SleepSession item,
    Iterable<SleepSession> sessions,
  ) sync* {
    final visible = <String>{item.key};
    final phaseIds = {...item.phaseIds};
    for (final other in sessions) {
      visible.add(other.key);
      if (other.key == item.key || !item.overlaps(other)) continue;
      phaseIds.addAll(other.phaseIds);
      yield other.key;
    }
    // A late phase can change the key of the selected session or a competing
    // source. Retire either previous decision only on explicit confirmation.
    for (final key in entries.keys) {
      if (!visible.contains(key) && key.split(',').any(phaseIds.contains)) {
        yield key;
      }
    }
  }

  bool replaces(SleepSession item, Iterable<SleepSession> sessions) =>
      _alternatives(item, sessions).any((key) => entries[key] != null);

  SleepChoices accept(SleepSession item, Iterable<SleepSession> sessions) {
    final next = {...entries};
    for (final other in _alternatives(item, sessions)) {
      next[other] = null;
    }
    next[item.key] = item.kind;
    return SleepChoices(next);
  }

  SleepChoices skip(SleepSession item) =>
      SleepChoices({...entries, item.key: null});

  SleepChoices undo(SleepSession item) =>
      SleepChoices({...entries}..remove(item.key));
}

final class SleepJournal extends HealthChoiceJournal {
  const SleepJournal(JournalStore store, String profile)
    : super(store, profile, HealthType.sleep);

  Future<SleepChoices> read(DateTime day) async {
    final raw = await readValues(day);
    return SleepChoices(
      raw.map(
        (key, value) => MapEntry(
          key,
          value == 'skipped' ? null : SleepKind.values.byName(value),
        ),
      ),
    );
  }

  Future<void> save(DateTime day, SleepChoices choices) => writeValues(
    day,
    choices.entries.map((key, kind) => MapEntry(key, kind?.name ?? 'skipped')),
  );

  /// A move across the date line can shift the local wake date by two days.
  /// Check only device-local decisions, never other days' HealthKit data.
  Future<Map<String, DateTime>> otherDates(DateTime day) async {
    if (store.localJournalGeneration() == null) return const {};
    final days = [
      for (final offset in [-2, -1, 1, 2])
        DateTime(day.year, day.month, day.day + offset),
    ];
    final choices = await Future.wait(days.map(read));
    return {
      for (final (index, records) in choices.indexed)
        for (final key in records.accepted.keys) key: days[index],
    };
  }

  Future<SleepSelection?> selected(
    DateTime day, {
    bool Function()? isCurrent,
  }) async {
    final accepted = (await read(day)).accepted;
    if (accepted.isEmpty || isCurrent?.call() == false) return null;
    final result = await const HealthAccess()
        .readSelectedSleep(accepted)
        .timeout(HealthChoiceJournal.readTimeout);
    if (isCurrent?.call() == false) return null;
    return (result: result, missing: result.sessions.length < accepted.length);
  }

  Stream<SleepSelection> watchSelected(Map<String, SleepKind> accepted) =>
      const HealthAccess()
          .watchSelectedSleep(accepted)
          .map(
            (result) => (
              result: result,
              missing: result.sessions.length < accepted.length,
            ),
          );
}
