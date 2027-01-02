import 'package:flutter/foundation.dart' show compute, mapEquals;
import 'package:flutter/services.dart';

import 'health_summary.dart';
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

typedef _WorkoutRow = ({ImportedWorkout workout, String name});
typedef _Window = ({int start, int end});
typedef _History = Map<DateTime, HealthDaySummary>;

DateTime _localDay(DateTime instant) {
  final local = instant.toLocal();
  return DateTime(local.year, local.month, local.day);
}

// Weighted interval scheduling keeps the most non-overlapping coverage. At a
// tie prefer detailed measurements, then stable source order. The span is a
// selection weight only. Totals always use actual sleep or active workout time.
typedef _Interval<T> = ({
  DateTime start,
  DateTime end,
  String key,
  Duration detail,
  T value,
});

Iterable<T> _nonOverlapping<T>(List<_Interval<T>> intervals) sync* {
  intervals.sort((a, b) {
    final order = a.end.compareTo(b.end);
    if (order != 0) return order;
    final start = a.start.compareTo(b.start);
    return start != 0 ? start : a.key.compareTo(b.key);
  });
  final best = [(span: Duration.zero, detail: Duration.zero)];
  final takeFrom = <int>[];
  for (final (index, item) in intervals.indexed) {
    var first = 0, last = index;
    while (first < last) {
      final mid = (first + last) ~/ 2;
      if (intervals[mid].end.isAfter(item.start)) {
        last = mid;
      } else {
        first = mid + 1;
      }
    }
    final span = best[first].span + item.end.difference(item.start);
    final detail = best[first].detail + item.detail;
    final take =
        span > best.last.span ||
        span == best.last.span && detail > best.last.detail;
    best.add(take ? (span: span, detail: detail) : best.last);
    takeFrom.add(take ? first : -1);
  }
  var count = intervals.length;
  while (count > 0) {
    final index = --count;
    if (takeFrom[index] < 0) continue;
    yield intervals[index].value;
    count = takeFrom[index];
  }
}

_History _sleepHistory(List<ImportedSleepSample?> samples) {
  final days = <DateTime, HealthDaySummary>{};
  for (final session in _nonOverlapping<SleepSession>([
    for (final item in groupedSleepSessions(samples.nonNulls))
      (
        start: item.start,
        end: item.end,
        key: item.source,
        detail:
            item.duration -
            (item.stageDurations[SleepStage.asleepUnspecified] ??
                Duration.zero),
        value: item,
      ),
  ])) {
    final day = _localDay(session.end);
    final before = days[day] ?? const HealthDaySummary();
    days[day] = session.kind == SleepKind.night
        ? before.copyWith(night: before.night + session.duration)
        : before.copyWith(nap: before.nap + session.duration);
  }
  return Map.unmodifiable(days);
}

_History _workoutHistory(List<ImportedWorkout> items) {
  final days = <DateTime, List<WorkoutSession>>{};
  for (final workout in _nonOverlapping<ImportedWorkout>([
    for (final item in items)
      (
        start: item.start,
        end: item.end,
        key: '${item.source}/${item.uuid}',
        detail: item.kind == WorkoutKind.other
            ? Duration.zero
            : item.end.difference(item.start),
        value: item,
      ),
  ])) {
    final sessions = days[_localDay(workout.start)] ??= [];
    sessions.add((kind: workout.kind, duration: workout.activeDuration));
  }
  return Map.unmodifiable({
    for (final day in days.entries)
      // The interval selection backtracks from the last activity of the day.
      day.key: HealthDaySummary.fromWorkouts(day.value.reversed),
  });
}

// HealthKit can supply the same display name for different sources. Keep
// labels stable across event order without displaying bundle identifiers.
Map<String, String> _sourceLabels(Map<String, String> names) {
  final grouped = <String, List<String>>{};
  for (final entry in names.entries) {
    (grouped[entry.value] ??= []).add(entry.key);
  }
  for (final group in grouped.entries) {
    if (group.value.length < 2) continue;
    final ids = group.value..sort();
    for (final (index, id) in ids.indexed) {
      names[id] = '${group.key} (${index + 1})';
    }
  }
  return Map.unmodifiable(names);
}

class HealthAccess {
  const HealthAccess();

  static const channel = MethodChannel('app.denoti.journal/health');
  static const workoutEvents = EventChannel(
    'app.denoti.journal/health/workouts',
  );
  static const sleepEvents = EventChannel('app.denoti.journal/health/sleep');
  static const selectedSleepEvents = EventChannel(
    'app.denoti.journal/health/selectedSleep',
  );
  static const selectedWorkoutEvents = EventChannel(
    'app.denoti.journal/health/selectedWorkouts',
  );
  static const statsSleepEvents = EventChannel(
    'app.denoti.journal/health/statsSleep',
  );
  static const statsWorkoutEvents = EventChannel(
    'app.denoti.journal/health/statsWorkouts',
  );
  static const historySleepEvents = EventChannel(
    'app.denoti.journal/health/historySleep',
  );
  static const historyWorkoutEvents = EventChannel(
    'app.denoti.journal/health/historyWorkouts',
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

  /// A previous prompt does not imply read permission. This never prompts.
  Future<Set<HealthType>> requestedTypes() async {
    try {
      final names = await channel.invokeListMethod<String>('requestedTypes');
      return {
        for (final type in HealthType.values)
          if (names?.contains(type.name) == true) type,
      };
    } on MissingPluginException {
      return const {};
    }
  }

  /// A missing lower bound means either full access or no access.
  Future<DateTime?> historyStart(HealthType type) async {
    final ms = await channel.invokeMethod<int>('historyStart', {
      'type': type.name,
    });
    return ms == null
        ? null
        : _localDay(DateTime.fromMillisecondsSinceEpoch(ms));
  }

  /// Independent of the preview and explicit-selection channels. The initial
  /// paged read emits once, then only changes to complete daily totals emit.
  Stream<Map<DateTime, HealthDaySummary>> watchHistory(HealthType type) {
    Stream<_History> watch<T>(
      EventChannel events,
      T Function(_Sample) decode,
      _History Function(List<T>) summarize,
    ) => _updates(events, type, decode, history: true)
        .asyncMap<_History>(
          (items) => items.length < 1024
              ? summarize(items)
              : compute(summarize, items),
        )
        .distinct(mapEquals);

    return switch (type) {
      HealthType.sleep => watch(
        historySleepEvents,
        _sleepSample,
        _sleepHistory,
      ),
      HealthType.workouts => watch(
        historyWorkoutEvents,
        _workout,
        _workoutHistory,
      ),
    };
  }

  /// Completion only means the system finished handling the request.
  Future<void> requestAccess(Set<HealthType> types) async {
    if (types.isEmpty) throw PlatformException(code: 'invalidArguments');
    await channel.invokeMethod<void>('requestAccess', {
      'types': [for (final type in types) type.name],
    });
  }

  // Use local calendar boundaries, including on days with a clock change.
  // Group sleep across adjacent dates before filtering by wake date.
  _Window _window(DateTime day, HealthType type) {
    final extra = type == HealthType.sleep ? 1 : 0;
    return (
      start: DateTime(
        day.year,
        day.month,
        day.day - extra,
      ).millisecondsSinceEpoch,
      end: DateTime(
        day.year,
        day.month,
        day.day + 1 + extra,
      ).millisecondsSinceEpoch,
    );
  }

  Future<Iterable<_Sample>> _read(
    HealthType type, {
    _Window? window,
    Set<String>? ids,
  }) async {
    final data = await channel.invokeMethod<Object?>('readSamples', {
      'type': type.name,
      if (window != null) ...{'startMs': window.start, 'endMs': window.end},
      if (ids != null) 'ids': ids.toList(),
    });
    return _samples(
      data,
      type,
      window?.start,
      window?.end,
    ).where((row) => ids == null || ids.contains(row.uuid));
  }

  Future<SleepResult> readSleep(DateTime day) async {
    final rows = await _read(
      HealthType.sleep,
      window: _window(day, HealthType.sleep),
    );
    return _previewSleep(day, rows);
  }

  Stream<SleepResult> watchSleep(DateTime day) => _updates(
    sleepEvents,
    HealthType.sleep,
    (row) => row,
    window: _window(day, HealthType.sleep),
  ).map((rows) => _previewSleep(day, rows));

  SleepResult _previewSleep(DateTime day, Iterable<_Sample> samples) {
    final rows = _sleepRows(samples);
    return _sleepResult(sleepSessions(rows.samples.values, day), rows.names);
  }

  Set<String> _sleepIds(Map<String, SleepKind> groups) => {
    for (final key in groups.keys) ...key.split(','),
  };

  Future<SleepResult> readSelectedSleep(Map<String, SleepKind> groups) async {
    if (groups.isEmpty) return _sleepResult(const [], const {});
    final rows = await _read(HealthType.sleep, ids: _sleepIds(groups));
    return _selectedSleep(groups, rows);
  }

  Stream<SleepResult> watchSelectedSleep(Map<String, SleepKind> groups) {
    if (groups.isEmpty) return Stream.value(_sleepResult(const [], const {}));
    final approved = Map<String, SleepKind>.unmodifiable(groups);
    return _updates(
      selectedSleepEvents,
      HealthType.sleep,
      (row) => row,
      ids: _sleepIds(approved),
    ).map((rows) => _selectedSleep(approved, rows));
  }

  Stream<({Map<DateTime, Duration> durations, bool missing})> watchSleepStats(
    Map<DateTime, Map<String, String>> accepted,
  ) {
    final groups = <MapEntry<String, SleepKind>>[];
    final dates = <String, DateTime>{};
    for (final day in accepted.entries) {
      for (final choice in day.value.entries) {
        if (choice.value == 'skipped') continue;
        groups.add(MapEntry(choice.key, SleepKind.values.byName(choice.value)));
        dates[choice.key] = day.key;
      }
    }
    if (groups.isEmpty) {
      return Stream.value((
        durations: const <DateTime, Duration>{},
        missing: false,
      ));
    }
    return _updates(
      statsSleepEvents,
      HealthType.sleep,
      (row) => row,
      ids: {for (final key in dates.keys) ...key.split(',')},
    ).map((rows) {
      final samples = _sleepRows(rows).samples;
      final durations = <DateTime, Duration>{};
      var count = 0;
      for (final session in _restoredSleep(groups, samples)) {
        // Travel must not reassign a confirmed session to a new wake date.
        final day = dates[session.key]!;
        durations[day] = (durations[day] ?? Duration.zero) + session.duration;
        count++;
      }
      return (
        durations: Map<DateTime, Duration>.unmodifiable(durations),
        missing: count < groups.length,
      );
    });
  }

  // If a wake sample goes missing, displaying a partial group would inflate sleep.
  SleepResult _selectedSleep(
    Map<String, SleepKind> groups,
    Iterable<_Sample> samples,
  ) {
    final rows = _sleepRows(samples);
    return _sleepResult(
      _restoredSleep(groups.entries, rows.samples),
      rows.names,
    );
  }

  Iterable<SleepSession> _restoredSleep(
    Iterable<MapEntry<String, SleepKind>> groups,
    Map<String, ImportedSleepSample> byId,
  ) sync* {
    final sessions = <SleepSession>[];
    final phases = <String>{};
    final repeated = <String>{};
    for (final group in groups) {
      final samples = group.key.split(',').map((id) => byId[id]).nonNulls;
      final session = restoreSleepSession(samples, group.value);
      if (session == null || session.key != group.key) continue;
      // An awakening may span two sessions. A sleep phase belongs to only one.
      for (final id in session.phaseIds) {
        if (!phases.add(id)) repeated.add(id);
      }
      sessions.add(session);
    }
    sessions.sort((a, b) => a.start.compareTo(b.start));
    // Check all stored alternatives in one pass, including nested overlaps.
    DateTime? latestEnd;
    for (final (index, session) in sessions.indexed) {
      final overlapsPrevious =
          latestEnd != null && session.start.isBefore(latestEnd);
      if (latestEnd == null || session.end.isAfter(latestEnd)) {
        latestEnd = session.end;
      }
      if (overlapsPrevious ||
          index + 1 < sessions.length &&
              session.overlaps(sessions[index + 1]) ||
          session.phaseIds.any(repeated.contains)) {
        continue;
      }
      yield session;
    }
  }

  ImportedSleepSample? _sleepSample(_Sample row) {
    final stage = _stages[row.fields['stage']];
    if (stage == null || stage == SleepStage.inBed) return null;
    return ImportedSleepSample(
      uuid: row.uuid,
      source: row.source,
      stage: stage,
      start: row.start,
      end: row.end,
    );
  }

  ({Map<String, ImportedSleepSample> samples, Map<String, String> names})
  _sleepRows(Iterable<_Sample> rows) {
    final samples = <String, ImportedSleepSample>{};
    final names = <String, String>{};
    for (final row in rows) {
      final sample = _sleepSample(row);
      if (sample == null) continue;
      samples[row.uuid] = sample;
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
      sourceNames: _sourceLabels({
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
    final rows = await _read(
      HealthType.workouts,
      window: _window(day, HealthType.workouts),
      ids: ids,
    );
    final selected = {for (final row in rows) row.uuid: _workoutRow(row)};
    return _selectedWorkouts(selected.values);
  }

  Stream<WorkoutResult?> watchSelectedWorkouts(DateTime day, Set<String> ids) {
    if (ids.isEmpty) return Stream.value(null);
    return _updates(
      selectedWorkoutEvents,
      HealthType.workouts,
      _workoutRow,
      window: _window(day, HealthType.workouts),
      ids: Set.unmodifiable(ids),
    ).map(_selectedWorkouts);
  }

  Stream<
    ({
      Map<DateTime, Duration> durations,
      Map<DateTime, Duration> walks,
      bool missing,
    })
  >
  watchWorkoutStats(Map<DateTime, Map<String, String>> accepted) {
    final approved = <DateTime, Set<String>>{};
    final ids = <String>{};
    var expected = 0;
    for (final day in accepted.entries) {
      for (final choice in day.value.entries) {
        if (choice.value != 'accepted') continue;
        (approved[day.key] ??= {}).add(choice.key);
        ids.add(choice.key);
        expected++;
      }
    }
    if (ids.isEmpty) {
      const empty = <DateTime, Duration>{};
      return Stream.value((durations: empty, walks: empty, missing: false));
    }
    return _updates(
      statsWorkoutEvents,
      HealthType.workouts,
      _workout,
      ids: ids,
    ).map((items) {
      // Check the original date before resolving overlaps across midnight.
      final preview = previewWorkouts(
        items.where(
          (item) =>
              approved[_localDay(item.start)]?.contains(item.uuid) == true,
        ),
      );
      final durations = <DateTime, Duration>{};
      final walks = <DateTime, Duration>{};
      for (final item in preview.included) {
        final day = _localDay(item.start);
        durations[day] =
            (durations[day] ?? Duration.zero) + item.activeDuration;
        if (item.kind == WorkoutKind.walking) {
          walks[day] = (walks[day] ?? Duration.zero) + item.activeDuration;
        }
      }
      return (
        durations: Map<DateTime, Duration>.unmodifiable(durations),
        walks: Map<DateTime, Duration>.unmodifiable(walks),
        missing: preview.included.length < expected,
      );
    });
  }

  Stream<WorkoutResult> watchWorkouts(DateTime day) => _updates(
    workoutEvents,
    HealthType.workouts,
    _workoutRow,
    window: _window(day, HealthType.workouts),
  ).map(_workoutResult);

  _WorkoutRow _workoutRow(_Sample row) =>
      (workout: _workout(row), name: row.name);

  WorkoutResult? _selectedWorkouts(Iterable<_WorkoutRow> rows) =>
      rows.isEmpty ? null : _workoutResult(rows);

  WorkoutResult _workoutResult(Iterable<_WorkoutRow> rows) {
    return (
      preview: previewWorkouts(rows.map((row) => row.workout)),
      sourceNames: _sourceLabels({
        for (final row in rows) row.workout.source: row.name,
      }),
    );
  }

  /// A watch owns one in-memory snapshot for its scope. The first event is
  /// complete, subsequent events contain only additions and deletions.
  Stream<List<T>> _updates<T>(
    EventChannel events,
    HealthType type,
    T Function(_Sample) decode, {
    _Window? window,
    Set<String>? ids,
    bool history = false,
  }) {
    final id = ++_nextWatch;
    final byId = <String, T>{};
    return events
        .receiveBroadcastStream({
          'id': id,
          if (window != null) ...{'startMs': window.start, 'endMs': window.end},
          if (ids != null) 'ids': ids.toList(),
        })
        .where((event) => event is! Map || event['id'] == id)
        .expand<List<T>>((event) {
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
          // Decode the whole batch before touching the previous snapshot.
          final rows = _samples(
            event['added'],
            type,
            window?.start,
            window?.end,
            history,
          );
          final additions = {
            for (final row in rows)
              if (ids == null || ids.contains(row.uuid)) row.uuid: decode(row),
          };
          byId.addAll(additions);
          for (final uuid in deleted.cast<String>()) {
            byId.remove(uuid.trim().toLowerCase());
          }
          if (history && event['partial'] == true) return const [];
          return [List<T>.unmodifiable(byId.values)];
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
    bool history = false,
  ]) {
    if (rows is! List<Object?>) throw PlatformException(code: 'failed');

    final samples = <_Sample>[];
    for (final row in rows) {
      if (row is! Map<Object?, Object?>) {
        throw PlatformException(code: 'failed');
      }
      final uuid = row['uuid'];
      final source = row['source'];
      final name = history ? source : row['sourceName'];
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
