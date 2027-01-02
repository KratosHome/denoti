import 'holiday_catalog.dart';
import 'preference_values.dart';

/// Explicit calendar > system region > unambiguous language > international.
/// A language alone never selects a province or a constituent country.
String? holidayRegion({
  String? selected,
  String? systemRegion,
  required String language,
}) {
  for (final value in [selected, systemRegion]) {
    final code = value?.trim().toUpperCase().replaceAll('_', '-');
    if (code != null && code.isNotEmpty) return code;
  }
  return switch (language.toLowerCase().split(RegExp('[-_]')).first) {
    'uk' => 'UA',
    'pl' => 'PL',
    'ja' => 'JP',
    'ko' => 'KR',
    'vi' => 'VN',
    'th' => 'TH',
    'tr' => 'TR',
    'hi' => 'IN',
    'id' => 'ID',
    'it' => 'IT',
    _ => null,
  };
}

/// [nextChange] is a civil day encoded at UTC midnight. Read its date fields
/// directly, without converting it to the device's timezone.
typedef HolidaySchedule = ({
  Holiday? active,
  DateTime? nextChange,
  Holiday? next,
});

class HolidayCalendar {
  HolidayCalendar({
    required Set<Holiday> available,
    required String? region,
    HolidayBirthday? birthday,
    Iterable<HolidayRule>? catalog,
  }) : _country = region?.split('-').first ?? '',
       _rules = [
         for (final rule in catalog ?? holidayCatalog)
           if (available.contains(rule.holiday) &&
               (rule.region == null ||
                   rule.region == region ||
                   region?.startsWith('${rule.region}-') == true))
             rule.holiday == Holiday.birthday
                 ? HolidayRule.birthday(birthday)
                 : rule,
       ];

  final String _country;
  final List<HolidayRule> _rules;

  /// Date of the celebration, distinct from the first day of its theme.
  /// Keep showing this occurrence through the end of its display window.
  DateTime? celebration(Holiday holiday, DateTime local) {
    final today = DateTime.utc(local.year, local.month, local.day);
    DateTime? earliest;
    for (final rule in _rules) {
      if (rule.holiday != holiday) continue;
      for (var year = today.year - 1; year <= today.year + 1; year++) {
        final date = rule.start(year, _country);
        if (date == null ||
            date.difference(today).inDays + rule.days - 1 < -rule.margin) {
          continue;
        }
        if (earliest == null || date.isBefore(earliest)) earliest = date;
      }
    }
    return earliest;
  }

  List<_Event> _events(DateTime today) {
    final events = <_Event>[];
    for (final rule in _rules) {
      for (var year = today.year - 1; year <= today.year + 1; year++) {
        final start = rule.start(year, _country);
        if (start == null) continue;
        final offset = start.difference(today).inDays;
        final end = offset + rule.days - 1;
        if (end >= -rule.margin) events.add(_Event(rule, offset, end));
      }
    }
    return events;
  }

  /// The first day back on the base theme, including any holiday handovers.
  DateTime? baseReturnDate(HolidaySchedule schedule) {
    if (schedule.active == null) return null;
    final change = schedule.nextChange;
    if (change == null || schedule.next == null) return change;

    // Merge touching windows. Their winners can change within the interval
    // but the base theme cannot appear until the first uncovered civil day.
    final events = _events(change)..sort((a, b) => a.first.compareTo(b.first));
    var firstFree = 0;
    for (final event in events) {
      if (event.first > firstFree) break;
      if (event.last >= firstFree) firstFree = event.last + 1;
    }
    return change.add(Duration(days: firstFree));
  }

  HolidaySchedule resolve(DateTime local) {
    // Count calendar days, not elapsed hours between local midnights.
    final today = DateTime.utc(local.year, local.month, local.day);
    final events = _events(today);
    final current = _winner(events, 0);
    int? change;
    Holiday? next;
    if (current == null) {
      // Jump straight to the first upcoming window.
      for (final event in events) {
        if (change == null || event.first < change) change = event.first;
      }
      if (change != null) next = _winner(events, change)?.rule.holiday;
    } else {
      // A neighbouring event can take over before this window expires.
      var last = current.last;
      for (var day = 1; day <= last + 1; day++) {
        final winner = _winner(events, day);
        if (winner == null || winner.rule.holiday != current.rule.holiday) {
          next = winner?.rule.holiday;
          change = day;
          break;
        }
        // Consecutive rules may share one palette.
        if (winner.last > last) last = winner.last;
      }
    }
    return (
      active: current?.rule.holiday,
      nextChange: change == null ? null : today.add(Duration(days: change)),
      next: next,
    );
  }
}

class _Event {
  const _Event(this.rule, this.start, this.end);
  final HolidayRule rule;
  final int start, end;

  int get first => start - rule.margin;
  int get last => end + rule.margin;

  int distance(int day) => day < start
      ? start - day
      : day > end
      ? day - end
      : 0;

  int get specificity => switch (rule.region) {
    null => 0,
    final code => code.contains('-') ? 2 : 1,
  };

  // Coffee and Music share October 1. Give Coffee the lead-in and Music
  // the day itself and after. Smile takes the date if it is also Friday.
  int? _sameDatePriority(int day) => switch (rule.holiday) {
    Holiday.internationalCoffeeDay => day < start ? 2 : 1,
    Holiday.worldSmileDay => day == start ? 3 : 0,
    Holiday.internationalMusicDay => day < start ? 1 : 2,
    // Both fall on December 6. Keep St Nicholas until the eve, then
    // switch to Armed Forces Day for the rest of the shared window.
    Holiday.saintNicholas => day < start ? 2 : 1,
    Holiday.ukraineArmedForces => day < start ? 1 : 2,
    _ => null,
  };

  bool precedes(_Event other, int day) {
    final gap = distance(day);
    final otherGap = other.distance(day);
    if (gap != otherGap) return gap < otherGap;
    if ((start > day) != (other.start > day)) return start > day;
    if (specificity != other.specificity) {
      return specificity > other.specificity;
    }
    if (start == other.start) {
      final priority = _sameDatePriority(day);
      final otherPriority = other._sameDatePriority(day);
      if (priority != null &&
          otherPriority != null &&
          priority != otherPriority) {
        return priority > otherPriority;
      }
    }
    final id = rule.holiday;
    final otherId = other.rule.holiday;
    if (id.index != otherId.index) return id.index < otherId.index;
    return id.name.compareTo(otherId.name) < 0;
  }
}

_Event? _winner(List<_Event> events, int day) {
  _Event? best;
  for (final event in events) {
    if (day < event.first || day > event.last) continue;
    if (event.rule.holiday == Holiday.birthday) return event;
    if (best == null || event.precedes(best, day)) best = event;
  }
  return best;
}
