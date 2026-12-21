import 'package:material_ui/material_ui.dart' show DateTimeRange, DateUtils;

import '../data/journal_store.dart' show DayGoal;

enum UsagePeriod {
  day,
  week,
  month;

  DateTime start(DateTime date) => switch (this) {
    day => DateUtils.dateOnly(date),
    week => DayGoal.monday(date),
    month => DateTime(date.year, date.month),
  };

  DateTime shift(DateTime first, int step) => switch (this) {
    day => DateTime(first.year, first.month, first.day + step),
    week => DateTime(first.year, first.month, first.day + 7 * step),
    month => DateTime(first.year, first.month + step),
  };
}

int usageDayNumber(DateTime value) =>
    value.year * 10000 + value.month * 100 + value.day;

DateTime? _readDay(Object? value) {
  if (value is! int || value < 19000101 || value > 99991231) return null;
  final day = DateTime(value ~/ 10000, value ~/ 100 % 100, value % 100);
  return usageDayNumber(day) == value ? day : null;
}

// Count local calendar days, including both endpoints and days with a DST change.
int limitDays(DateTimeRange range) {
  DateTime utc(DateTime date) => DateTime.utc(date.year, date.month, date.day);
  return utc(range.end).difference(utc(range.start)).inDays + 1;
}

int maxLimitMinutes(UsagePeriod? period, DateTimeRange? custom) =>
    Duration.minutesPerDay *
    switch (period) {
      UsagePeriod.day => 1,
      UsagePeriod.week => 7,
      UsagePeriod.month => 31,
      null => limitDays(custom!),
    };

final class UsageLimit {
  static const warningMinutes = [5, 10, 15, 30];

  const UsageLimit({
    required this.id,
    required this.minutes,
    required this.enabled,
    this.period,
    this.custom,
    this.notifyBefore,
    this.restrictAccess = false,
    this.restricted = false,
    this.name,
    this.usedMs,
    this.areaId,
    this.planId,
  }) : assert((period == null) != (custom == null));

  final String id;
  final int minutes;
  final bool enabled;
  final UsagePeriod? period;
  final DateTimeRange? custom;
  // Null is silent. Zero only notifies at the limit.
  final int? notifyBefore;
  // Only Screen Time can confirm that a configured restriction is active.
  final bool restrictAccess;
  final bool restricted;

  // Screen Time renders both fields in native views.
  final String? name;
  final int? usedMs;
  // Local report fields only. A saved limit can outlive the chart selection.
  final String? areaId;
  final int? planId;

  DateTimeRange range(DateTime today) {
    if (custom != null) return custom!;
    final start = period!.start(today);
    return DateTimeRange(
      start: start,
      end: DateUtils.addDaysToDate(period!.shift(start, 1), -1),
    );
  }

  Map<String, Object> settings({bool? active}) => {
    'id': id,
    'period': period?.name ?? 'custom',
    'minutes': minutes,
    'enabled': active ?? enabled,
    'notifyBefore': ?notifyBefore,
    if (restrictAccess) 'restrictAccess': true,
    if (custom case final range?) ...{
      'start': usageDayNumber(range.start),
      'end': usageDayNumber(range.end),
    },
  };

  static Map<String, UsageLimit> decode(Object? data) {
    final limits = <String, UsageLimit>{};
    if (data is! List) return limits;
    for (final row in data) {
      if (row case {
        'id': String id,
        'period': String raw,
        'minutes': int minutes,
        'enabled': bool enabled,
      }) {
        final period = UsagePeriod.values.asNameMap()[raw];
        DateTimeRange? custom;
        if (period == null) {
          final start = _readDay(row['start']), end = _readDay(row['end']);
          if (raw != 'custom' ||
              start == null ||
              end == null ||
              end.isBefore(start)) {
            continue;
          }
          custom = DateTimeRange(start: start, end: end);
        }
        if (id.isEmpty ||
            minutes < 1 ||
            minutes > maxLimitMinutes(period, custom)) {
          continue;
        }
        final lead = row['notifyBefore'];
        limits[id] = UsageLimit(
          id: id,
          minutes: minutes,
          enabled: enabled,
          restrictAccess: row['restrictAccess'] == true,
          restricted: row['restricted'] == true,
          notifyBefore:
              lead is int &&
                  lead < minutes &&
                  (lead == 0 || warningMinutes.contains(lead))
              ? lead
              : null,
          period: period,
          custom: custom,
          name: row['name'] as String?,
          usedMs: row['usedMs'] as int?,
          areaId: row['areaID'] as String?,
          planId: row['planID'] as int?,
        );
      }
    }
    return limits;
  }
}
