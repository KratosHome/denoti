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
  SleepPreview._(this.intervals);

  final List<SleepInterval> intervals;

  Duration get duration => intervals.fold(
    Duration.zero,
    (total, interval) => total + interval.end.difference(interval.start),
  );
}

enum SleepKind { night, nap }

final class SleepSession {
  SleepSession._(this.source, this.kind, this.ids, this._preview);

  final String source;
  final SleepKind kind;
  final Set<String> ids;
  final SleepPreview _preview;
  late final String key = (ids.toList()..sort()).join(',');
  late final Duration duration = _preview.duration;
  DateTime get start => _preview.intervals.first.start;
  DateTime get end => _preview.intervals.last.end;

  bool overlaps(SleepSession other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  SleepSession withKind(SleepKind value) =>
      value == kind ? this : SleepSession._(source, value, ids, _preview);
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
      if (_sleepIntervals(entry.value) case final intervals
          when intervals.isNotEmpty)
        entry.key: SleepPreview._(List.unmodifiable(intervals)),
  });
}

bool _sameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Group before filtering by wake date so neither midnight nor noon clips sleep.
List<SleepSession> sleepSessions(
  Iterable<ImportedSleepSample> samples,
  DateTime day,
) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  final sessions =
      _sessions(byId.values)
          .where((session) => _sameDate(session.end.toLocal(), day))
          .toList()
        ..sort((a, b) {
          final order = a.start.compareTo(b.start);
          return order == 0 ? a.source.compareTo(b.source) : order;
        });
  return List.unmodifiable(sessions);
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
      final group = [
        ...phases.getRange(first, i),
        for (final wake in wakes)
          if (wake.start.isBefore(end) && wake.end.isAfter(start)) wake,
      ];
      final intervals = _sleepIntervals(group);
      if (intervals.isEmpty) continue;
      final from = intervals.first.start.toLocal();
      final to = intervals.last.end.toLocal();
      final kind = from.hour < 6 || !_sameDate(from, to)
          ? SleepKind.night
          : SleepKind.nap;
      yield SleepSession._(
        source.key,
        kind,
        Set.unmodifiable(group.map((sample) => sample.uuid)),
        SleepPreview._(intervals),
      );
    }
  }
}

List<SleepInterval> _sleepIntervals(List<ImportedSleepSample> samples) {
  final events = <DateTime, ({int asleep, int awake})>{};
  void add(DateTime time, bool awake, int delta) {
    final instant = time.toUtc();
    final counts = events[instant] ?? (asleep: 0, awake: 0);
    events[instant] = (
      asleep: counts.asleep + (awake ? 0 : delta),
      awake: counts.awake + (awake ? delta : 0),
    );
  }

  for (final sample in samples) {
    final awake = sample.stage == SleepStage.awake;
    add(sample.start, awake, 1);
    add(sample.end, awake, -1);
  }

  // Apply simultaneous boundaries together. Explicit wake periods override
  // overlapping sleep summaries, including a single all-night sample.
  final result = <SleepInterval>[];
  var asleep = 0;
  var awake = 0;
  DateTime? start;
  for (final time in events.keys.toList()..sort()) {
    final event = events[time]!;
    asleep += event.asleep;
    awake += event.awake;
    if (asleep > 0 && awake == 0) {
      start ??= time;
    } else if (start != null) {
      result.add((start: start, end: time));
      start = null;
    }
  }
  return result;
}
