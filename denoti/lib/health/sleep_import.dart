enum SleepStage {
  inBed,
  awake,
  asleepUnspecified,
  asleepCore,
  asleepDeep,
  asleepREM,
}

final class ImportedSleepSample {
  ImportedSleepSample({
    required String uuid,
    required String source,
    required this.stage,
    required this.start,
    required this.end,
  }) : uuid = uuid.trim().toLowerCase(),
       source = source.trim() {
    if (this.uuid.isEmpty || this.source.isEmpty) {
      throw ArgumentError('Missing sleep sample identity');
    }
    if (!end.isAfter(start)) throw ArgumentError('Invalid sleep interval');
  }

  final String uuid;
  final String source;
  final SleepStage stage;
  final DateTime start;
  final DateTime end;
}

typedef SleepInterval = ({DateTime start, DateTime end});

final class SleepPreview {
  SleepPreview._(this.intervals, this.stageDurations);

  final List<SleepInterval> intervals;
  final Map<SleepStage, Duration> stageDurations;

  Duration get duration => intervals.fold(
    Duration.zero,
    (total, interval) => total + interval.end.difference(interval.start),
  );
}

enum SleepKind { night, nap }

final class SleepSession {
  SleepSession._(
    this.source,
    this.kind,
    this.ids,
    this.phaseIds,
    this._preview,
  );

  final String source;
  final SleepKind kind;
  final Set<String> ids;
  // A long awakening may belong to two otherwise independent sessions.
  final Set<String> phaseIds;
  final SleepPreview _preview;
  late final String key = (ids.toList()..sort()).join(',');
  late final Duration duration = _preview.duration;
  Map<SleepStage, Duration> get stageDurations => _preview.stageDurations;
  DateTime get start => _preview.intervals.first.start;
  DateTime get end => _preview.intervals.last.end;

  bool overlaps(SleepSession other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  SleepSession withKind(SleepKind value) => value == kind
      ? this
      : SleepSession._(source, value, ids, phaseIds, _preview);
}

Map<String, List<ImportedSleepSample>> _bySource(
  Iterable<ImportedSleepSample> samples,
) {
  final sources = <String, List<ImportedSleepSample>>{};
  for (final sample in samples) {
    if (sample.stage == SleepStage.inBed) continue;
    (sources[sample.source] ??= []).add(sample);
  }
  return sources;
}

/// Return separate alternatives for a selected sleep window. Never combine
/// estimates from different sources or treat time in bed as time asleep.
Map<String, SleepPreview> previewSleep(Iterable<ImportedSleepSample> samples) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  return Map.unmodifiable({
    for (final entry in _bySource(byId.values).entries)
      entry.key: ?_sleepPreview(entry.value),
  });
}

bool _sameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Group before filtering by wake date so neither midnight nor noon clips sleep.
List<SleepSession> sleepSessions(
  Iterable<ImportedSleepSample> samples,
  DateTime day,
) {
  final sessions =
      groupedSleepSessions(samples)
          .where((session) => _sameDate(session.end.toLocal(), day))
          .toList()
        ..sort((a, b) {
          final order = a.start.compareTo(b.start);
          return order == 0 ? a.source.compareTo(b.source) : order;
        });
  return List.unmodifiable(sessions);
}

/// Group the whole history once. A session belongs to its local wake date.
Iterable<SleepSession> groupedSleepSessions(
  Iterable<ImportedSleepSample> samples,
) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  return _sessions(byId.values);
}

/// The caller supplies the complete set of confirmed IDs. A change of time zone
/// must not move a previously confirmed session or change its classification.
SleepSession? restoreSleepSession(
  Iterable<ImportedSleepSample> samples,
  SleepKind kind,
) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  final groups = _sessions(byId.values).toList();
  if (groups.length != 1 || groups.single.ids.length != byId.length) {
    return null;
  }
  return groups.single.withKind(kind);
}

Iterable<SleepSession> _sessions(Iterable<ImportedSleepSample> samples) sync* {
  const maxGap = Duration(hours: 1);
  for (final source in _bySource(samples).entries) {
    final phases = <ImportedSleepSample>[];
    final wakes = <ImportedSleepSample>[];
    for (final sample in source.value) {
      (sample.stage == SleepStage.awake ? wakes : phases).add(sample);
    }
    phases.sort((a, b) => a.start.compareTo(b.start));
    wakes.sort((a, b) => a.start.compareTo(b.start));
    // Scan each wake once. A long awakening may affect consecutive sessions.
    final activeWakes = <ImportedSleepSample>[];
    var wakeIndex = 0;
    var i = 0;
    while (i < phases.length) {
      final first = i;
      final start = phases[first].start;
      var end = phases[i++].end;
      // A short gap keeps the session together without counting the gap as sleep.
      // A wake record cannot extend a session or bridge two distant naps.
      while (i < phases.length && phases[i].start.difference(end) <= maxGap) {
        final next = phases[i++];
        if (next.end.isAfter(end)) end = next.end;
      }
      final sleep = phases.getRange(first, i);
      while (wakeIndex < wakes.length && wakes[wakeIndex].start.isBefore(end)) {
        activeWakes.add(wakes[wakeIndex++]);
      }
      activeWakes.removeWhere((wake) => !wake.end.isAfter(start));
      final group = [...sleep, ...activeWakes];
      final preview = _sleepPreview(group);
      if (preview == null) continue;
      final from = preview.intervals.first.start.toLocal();
      final to = preview.intervals.last.end.toLocal();
      final kind = from.hour < 6 || !_sameDate(from, to)
          ? SleepKind.night
          : SleepKind.nap;
      final ids = Set<String>.unmodifiable(group.map((sample) => sample.uuid));
      yield SleepSession._(
        source.key,
        kind,
        ids,
        group.length == sleep.length
            ? ids
            : Set.unmodifiable(sleep.map((sample) => sample.uuid)),
        preview,
      );
    }
  }
}

SleepPreview? _sleepPreview(List<ImportedSleepSample> samples) {
  final events = <DateTime, Map<SleepStage, int>>{};
  void add(DateTime time, SleepStage stage, int delta) {
    final counts = events[time.toUtc()] ??= {};
    counts[stage] = (counts[stage] ?? 0) + delta;
  }

  for (final sample in samples) {
    add(sample.start, sample.stage, 1);
    add(sample.end, sample.stage, -1);
  }

  final intervals = <SleepInterval>[];
  final totals = <SleepStage, Duration>{};
  final active = <SleepStage, int>{};
  DateTime? start;
  final times = events.keys.toList()..sort();
  for (var i = 0; i < times.length; i++) {
    final time = times[i];
    for (final event in events[time]!.entries) {
      final count = (active[event.key] ?? 0) + event.value;
      if (count == 0) {
        active.remove(event.key);
      } else {
        active[event.key] = count;
      }
    }
    if (i + 1 < times.length &&
        active.isNotEmpty &&
        !active.containsKey(SleepStage.awake)) {
      start ??= time;
      final stage = _sleepStage(active.keys);
      final elapsed = times[i + 1].difference(time);
      totals[stage] = (totals[stage] ?? Duration.zero) + elapsed;
    } else if (start != null) {
      intervals.add((start: start, end: time));
      start = null;
    }
  }
  if (intervals.isEmpty) return null;
  return SleepPreview._(List.unmodifiable(intervals), Map.unmodifiable(totals));
}

// Prefer a specific phase over the all-night summary. Conflicting phases
// still count as sleep, but we cannot assign them to a particular stage.
SleepStage _sleepStage(Iterable<SleepStage> active) {
  SleepStage? phase;
  for (final stage in active) {
    if (stage == SleepStage.asleepUnspecified) continue;
    if (phase != null) return SleepStage.asleepUnspecified;
    phase = stage;
  }
  return phase ?? SleepStage.asleepUnspecified;
}
