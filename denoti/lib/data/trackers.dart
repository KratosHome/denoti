class TrackerSettings {
  const TrackerSettings({
    this.counter = false,
    this.cycle = false,
    this.emoji = '❤️‍🔥',
    this.cycleLength,
    this.periodLength,
    this.reminders = false,
    this.reminderMinutes = 540,
  });

  static const counterEmojis = ['❤️‍🔥', '🔥', '💋', '🍒', '✨'];

  final bool counter, cycle, reminders;
  final String emoji;
  final int? cycleLength, periodLength;
  final int reminderMinutes;

  static const _unchanged = Object();

  TrackerSettings copyWith({
    bool? counter,
    bool? cycle,
    String? emoji,
    Object? cycleLength = _unchanged,
    Object? periodLength = _unchanged,
    bool? reminders,
    int? reminderMinutes,
  }) => TrackerSettings(
    counter: counter ?? this.counter,
    cycle: cycle ?? this.cycle,
    emoji: emoji ?? this.emoji,
    cycleLength: identical(cycleLength, _unchanged)
        ? this.cycleLength
        : cycleLength as int?,
    periodLength: identical(periodLength, _unchanged)
        ? this.periodLength
        : periodLength as int?,
    reminders: reminders ?? this.reminders,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is TrackerSettings &&
      counter == other.counter &&
      cycle == other.cycle &&
      emoji == other.emoji &&
      cycleLength == other.cycleLength &&
      periodLength == other.periodLength &&
      reminders == other.reminders &&
      reminderMinutes == other.reminderMinutes;

  @override
  int get hashCode => Object.hash(
    counter,
    cycle,
    emoji,
    cycleLength,
    periodLength,
    reminders,
    reminderMinutes,
  );
}

class TrackDay {
  const TrackDay({
    this.count = 0,
    this.flow = 0,
    this.feeling = 0,
    this.pain = false,
    this.tired = false,
    this.bloating = false,
  });

  final int count, flow, feeling;
  final bool pain, tired, bloating;

  bool get hasCycleData =>
      flow != 0 || feeling != 0 || pain || tired || bloating;
  bool get isEmpty => count == 0 && !hasCycleData;

  TrackDay adjustCount(int delta) =>
      copyWith(count: (count + delta).clamp(0, 999));

  TrackDay copyWith({
    int? count,
    int? flow,
    int? feeling,
    bool? pain,
    bool? tired,
    bool? bloating,
  }) => TrackDay(
    count: count ?? this.count,
    flow: flow ?? this.flow,
    feeling: feeling ?? this.feeling,
    pain: pain ?? this.pain,
    tired: tired ?? this.tired,
    bloating: bloating ?? this.bloating,
  );

  @override
  bool operator ==(Object other) =>
      other is TrackDay &&
      count == other.count &&
      flow == other.flow &&
      feeling == other.feeling &&
      pain == other.pain &&
      tired == other.tired &&
      bloating == other.bloating;

  @override
  int get hashCode => Object.hash(count, flow, feeling, pain, tired, bloating);
}

class Period {
  const Period({required this.start, this.end});

  final DateTime start;
  final DateTime? end;

  bool contains(DateTime day) =>
      dayDistance(start, day) >= 0 &&
      (end == null || dayDistance(day, end!) >= 0);

  @override
  bool operator ==(Object other) =>
      other is Period && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);
}

// Elapsed hours between local midnights can be 23 or 25 at a DST change.
int dayDistance(DateTime from, DateTime to) {
  DateTime midnight(DateTime day) => DateTime.utc(day.year, day.month, day.day);
  return midnight(to).difference(midnight(from)).inDays;
}

/// Uses consecutive starts in chronological order, as returned by periods().
DateTime? nextPeriod(List<Period> periods, TrackerSettings settings) {
  if (periods.isEmpty) return null;
  final latest = periods.last;
  final intervals = (periods.length - 1).clamp(0, 6);
  var length = settings.cycleLength;
  if (intervals >= 3) {
    final oldest = periods[periods.length - 1 - intervals];
    length = (dayDistance(oldest.start, latest.start) / intervals).round();
  }
  if (length == null || length < 1) return null;
  final start = latest.start;
  final estimate = DateTime(start.year, start.month, start.day + length);
  if (latest.end != null && dayDistance(latest.end!, estimate) <= 0) {
    return null;
  }
  return estimate;
}
