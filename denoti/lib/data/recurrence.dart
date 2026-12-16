enum RepeatUnit { once, day, week, month, year }

// UTC here represents calendar coordinates, not a change of time zone.
// Each arithmetic day then has the same length across DST transitions.
DateTime _civil(DateTime date) => DateTime.utc(date.year, date.month, date.day);
DateTime _local(DateTime date) => DateTime(date.year, date.month, date.day);

/// A date rule shared by plans, reminders and alarms. The caller supplies
/// the anchor date and schedules the time of day separately.
final class Recurrence {
  Recurrence({
    required this.unit,
    this.interval = 1,
    Set<int> weekdays = const {},
    this.monthDay,
    this.ordinal,
    int? weekday,
    DateTime? until,
    this.count,
  }) : weekdays = Set.unmodifiable(
         weekday == null ? (weekdays.toList()..sort()) : [weekday],
       ),
       until = until == null ? null : _local(until) {
    RangeError.checkValueInInterval(interval, 1, 99, 'interval');
    if (until != null) {
      RangeError.checkValueInInterval(until.year, 1, 9999, 'until.year');
      if (count != null) throw ArgumentError('Choose one end condition');
    }
    if (count case final int n) {
      RangeError.checkValueInInterval(n, 1, 99, 'count');
    }
    if (!repeating && (interval != 1 || until != null || count != null)) {
      throw ArgumentError('A single date cannot have an interval or end');
    }
    if (weekday != null &&
        (ordinal == null ||
            (weekdays.isNotEmpty &&
                (weekdays.length != 1 || weekdays.single != weekday)))) {
      throw ArgumentError('weekday aliases a single monthly weekday');
    }
    if ((unit == RepeatUnit.week || ordinal != null) !=
        this.weekdays.isNotEmpty) {
      throw ArgumentError('Choose weekdays for weekly or ordinal rules');
    }
    for (final day in this.weekdays) {
      RangeError.checkValueInInterval(day, 1, 7, 'weekdays');
    }
    if (ordinal != null &&
        (unit != RepeatUnit.month ||
            !const {-1, 1, 2, 3, 4}.contains(ordinal))) {
      throw ArgumentError.value(ordinal, 'ordinal');
    }
    if (monthDay case final int day) {
      if ((unit != RepeatUnit.month && unit != RepeatUnit.year) ||
          ordinal != null) {
        throw ArgumentError('Use a month day or ordinal weekdays');
      }
      RangeError.checkValueInInterval(day, 1, 31, 'monthDay');
    }
  }

  final RepeatUnit unit;
  final int interval;
  final Set<int> weekdays;
  final int? monthDay;

  /// First to fourth occurrence of each day in [weekdays], or -1 for the last.
  final int? ordinal;
  int? get weekday =>
      ordinal != null && weekdays.length == 1 ? weekdays.single : null;
  final DateTime? until;
  final int? count;

  bool get repeating => unit != RepeatUnit.once;
  static final _last = DateTime.utc(9999, 12, 31);

  DateTime? onOrAfter(DateTime start, DateTime from) =>
      datesBetween(start, from, _last).firstOrNull;

  bool matches(DateTime start, DateTime day) =>
      datesBetween(start, day, day).isNotEmpty;

  /// All dates in the inclusive range, in chronological order. A count
  /// applies to the whole series, even when the query starts in the middle.
  Iterable<DateTime> datesBetween(
    DateTime start,
    DateTime first,
    DateTime last,
  ) sync* {
    if (start.year < 1 || start.year > 9999) return;
    final anchor = _civil(start);
    final from = _civil(first);
    var end = last.year > 9999 ? _last : _civil(last);
    if (until case final DateTime limit) {
      final stop = _civil(limit);
      if (stop.isBefore(end)) end = stop;
    }
    if (from.isAfter(end) || anchor.isAfter(end)) return;

    // Counted schedules cover at most 99 dates. For all other schedules
    // skip directly to the requested period.
    final lower = count == null && from.isAfter(anchor) ? from : anchor;
    var emitted = 0;
    for (final day in _candidates(anchor, lower, end)) {
      if (day.isBefore(lower)) continue;
      if (day.isAfter(end)) return;
      final local = _local(day);
      if (local.day != day.day) continue;
      if (!day.isBefore(from)) yield local;
      if (++emitted == count) return;
    }
  }

  Iterable<DateTime> _candidates(
    DateTime anchor,
    DateTime lower,
    DateTime end,
  ) sync* {
    switch (unit) {
      case RepeatUnit.once:
        yield anchor;
      case RepeatUnit.day:
        final offset = lower.difference(anchor).inDays % interval;
        var day = lower.subtract(Duration(days: offset));
        final step = Duration(days: interval);
        for (; !day.isAfter(end); day = day.add(step)) {
          yield day;
        }
      case RepeatUnit.week:
        final monday = anchor.subtract(Duration(days: anchor.weekday - 1));
        final step = Duration(days: interval * 7);
        final skip = lower.difference(monday).inDays ~/ step.inDays;
        var week = monday.add(step * skip);
        for (; !week.isAfter(end); week = week.add(step)) {
          for (final weekday in weekdays) {
            yield week.add(Duration(days: weekday - 1));
          }
        }
      case RepeatUnit.month:
      case RepeatUnit.year:
        final step = interval * (unit == RepeatUnit.month ? 1 : 12);
        final elapsed =
            (lower.year - anchor.year) * 12 + lower.month - anchor.month;
        var month = anchor.month + elapsed ~/ step * step;
        final lastMonth = (end.year - anchor.year) * 12 + end.month;
        for (; month <= lastMonth; month += step) {
          yield* _monthDates(anchor.year, month, anchor.day);
        }
    }
  }

  Iterable<DateTime> _monthDates(int year, int month, int defaultDay) sync* {
    final last = DateTime.utc(year, month + 1, 0);
    if (ordinal == null) {
      // Clamp only this occurrence. The next month keeps its original day.
      final day = monthDay ?? defaultDay;
      yield day >= last.day ? last : DateTime.utc(year, month, day);
      return;
    }
    // Scanning the seven dates in order also handles weeks crossing Sunday.
    final first = ordinal == -1 ? last.day - 6 : (ordinal! - 1) * 7 + 1;
    for (var i = first; i < first + 7; i++) {
      final date = DateTime.utc(year, month, i);
      if (weekdays.contains(date.weekday)) yield date;
    }
  }

  /// Upper bound for indexed queries. An open series has no upper bound.
  DateTime? lastDate(DateTime start) {
    if (start.year < 1 || start.year > 9999) return null;
    if (!repeating) return _local(start);
    if (count == null) return until;
    return datesBetween(start, start, _last).skip(count! - 1).firstOrNull;
  }

  int? remainingCount(DateTime start, DateTime from) =>
      count == null ? null : datesBetween(start, from, _last).length;

  /// Split a series at an occurrence without restarting its counter.
  Recurrence startingAt(DateTime start, DateTime from) {
    final remaining = remainingCount(start, from);
    if (remaining == 0) throw StateError('The schedule has ended');
    final preserveDay =
        (unit == RepeatUnit.month || unit == RepeatUnit.year) &&
        ordinal == null &&
        monthDay == null &&
        start.day != from.day;
    if (!preserveDay && remaining == count) return this;
    return Recurrence(
      unit: unit,
      interval: interval,
      weekdays: weekdays,
      monthDay: preserveDay ? start.day : monthDay,
      ordinal: ordinal,
      until: until,
      count: remaining,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Recurrence &&
      unit == other.unit &&
      interval == other.interval &&
      weekdays.length == other.weekdays.length &&
      weekdays.containsAll(other.weekdays) &&
      monthDay == other.monthDay &&
      ordinal == other.ordinal &&
      until == other.until &&
      count == other.count;

  @override
  int get hashCode => Object.hash(
    unit,
    interval,
    Object.hashAllUnordered(weekdays),
    monthDay,
    ordinal,
    until,
    count,
  );
}
