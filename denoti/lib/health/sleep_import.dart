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

/// Return separate alternatives for a selected sleep window. Never combine
/// estimates from different sources or treat time in bed as time asleep.
Map<String, SleepPreview> previewSleep(Iterable<ImportedSleepSample> samples) {
  final byId = {for (final sample in samples) sample.uuid: sample};
  final sources = <String, List<ImportedSleepSample>>{};
  for (final sample in byId.values) {
    if (sample.stage == SleepStage.inBed) continue;
    (sources[sample.source] ??= []).add(sample);
  }
  return Map.unmodifiable({
    for (final entry in sources.entries)
      if (_sleepIntervals(entry.value) case final intervals
          when intervals.isNotEmpty)
        entry.key: SleepPreview._(List.unmodifiable(intervals)),
  });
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
