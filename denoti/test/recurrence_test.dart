import 'package:denoti/data/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 12, 16);
  final end = DateTime(2027, 1, 31);

  test('Single day uses the given calendar date, ignoring time and zone', () {
    final once = Recurrence(unit: RepeatUnit.once);
    final late = DateTime.utc(2026, 12, 16, 23, 59);
    expect(once.repeating, isFalse);
    expect(once.onOrAfter(late, DateTime(2026)), start);
    expect(once.matches(start, late), isTrue);
    expect(once.onOrAfter(start, DateTime(2026, 12, 17)), isNull);
    expect(once.lastDate(late), start);
    expect(once.datesBetween(start, end, start), isEmpty);
  });

  test('Inclusive upper bound never produces a date before the start', () {
    final stop = DateTime(2026, 12, 20, 19);
    final rule = Recurrence(unit: RepeatUnit.day, interval: 2, until: stop);
    expect(rule.datesBetween(start, DateTime(2026), end), [
      start,
      DateTime(2026, 12, 18),
      DateTime(2026, 12, 20),
    ]);
    expect(rule.lastDate(start), DateTime(2026, 12, 20));
    expect(rule.onOrAfter(end, start), isNull);
    expect(rule.onOrAfter(start, end), isNull);
    expect(rule.onOrAfter(start, stop), DateTime(2026, 12, 20));
    expect(rule.remainingCount(start, start), isNull);
    expect(rule.startingAt(start, start), same(rule));
  });

  test(
    'Daily intervals keep calendar parity across daylight saving changes',
    () {
      final rule = Recurrence(unit: RepeatUnit.day, interval: 2);
      for (final month in [3, 10]) {
        final anchor = DateTime(2026, month, 1);
        final limit = DateTime(2026, month + 1, 2);
        final dates = [
          for (var day = 1; day <= 33; day += 2) DateTime(2026, month, day),
        ];
        expect(rule.datesBetween(anchor, anchor, limit), dates);
        for (final day in dates) {
          expect(rule.onOrAfter(anchor, day), day);
        }
      }
    },
  );

  test('Every second week starts Monday even with a Wednesday anchor', () {
    final rule = Recurrence(
      unit: RepeatUnit.week,
      interval: 2,
      weekdays: {2, 5, 1},
    );
    expect(rule.datesBetween(start, start, DateTime(2027, 1, 12)), [
      DateTime(2026, 12, 18),
      DateTime(2026, 12, 28),
      DateTime(2026, 12, 29),
      DateTime(2027, 1, 1),
      DateTime(2027, 1, 11),
      DateTime(2027, 1, 12),
    ]);
    expect(
      rule.datesBetween(start, DateTime(2026, 12, 21), DateTime(2026, 12, 27)),
      isEmpty,
    );
    expect(rule.onOrAfter(start, DateTime(2026, 12, 30)), DateTime(2027, 1, 1));
    expect(rule.onOrAfter(start, DateTime(2027, 1, 2)), DateTime(2027, 1, 11));
  });

  test(
    'Count applies to dates across weeks, preserving the split occurrence',
    () {
      final rule = Recurrence(
        unit: RepeatUnit.week,
        interval: 2,
        weekdays: {1, 2, 5},
        count: 4,
      );
      final split = DateTime(2026, 12, 29);
      final last = DateTime(2027, 1, 1);
      expect(rule.datesBetween(start, split, end), [split, last]);
      expect(rule.remainingCount(start, split), 2);
      final future = rule.startingAt(start, split);
      expect(future.count, 2);
      expect(future.datesBetween(split, split, end), [split, last]);
      expect(future.lastDate(split), last);
      expect(rule.lastDate(start), last);
      expect(rule.matches(start, last), isTrue);
      expect(rule.matches(start, DateTime(2027, 1, 11)), isFalse);
      expect(rule.remainingCount(start, end), 0);
      expect(() => rule.startingAt(start, end), throwsStateError);
    },
  );

  test(
    'The 31st uses the last day in short months and recovers afterwards',
    () {
      final rule = Recurrence(unit: RepeatUnit.month, monthDay: 31, count: 4);
      expect(rule.datesBetween(start, start, DateTime(2027, 12)), [
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 31),
        DateTime(2027, 2, 28),
        DateTime(2027, 3, 31),
      ]);
      expect(rule.lastDate(start), DateTime(2027, 3, 31));
      final alternate = Recurrence(unit: RepeatUnit.month, interval: 2);
      expect(
        alternate.onOrAfter(end, DateTime(2027, 4)),
        DateTime(2027, 5, 31),
      );
      final short = Recurrence(
        unit: RepeatUnit.month,
        interval: 12,
        monthDay: 31,
      );
      final february = DateTime(2027, 2, 1);
      expect(short.onOrAfter(february, february), DateTime(2027, 2, 28));
      final past = Recurrence(
        unit: RepeatUnit.month,
        monthDay: 10,
        interval: 2,
      );
      expect(past.onOrAfter(start, start), DateTime(2027, 2, 10));
    },
  );

  test('Splitting on a shortened month retains the date and end condition', () {
    final february = DateTime(2027, 2, 28);
    final march = DateTime(2027, 3, 31);
    for (final rule in [
      Recurrence(unit: RepeatUnit.month),
      Recurrence(unit: RepeatUnit.month, count: 3),
      Recurrence(unit: RepeatUnit.month, until: march),
      Recurrence(unit: RepeatUnit.month, monthDay: 31, count: 3),
    ]) {
      final future = rule.startingAt(end, february);
      expect(future.monthDay, 31);
      expect(future.until, rule.until);
      expect(future.count, rule.count == null ? null : 2);
      expect(future.datesBetween(february, february, march), [february, march]);
    }
  });

  test('First Mon, Wed, Thu are emitted in date order, one count per day', () {
    final anchor = DateTime(2026, 12);
    final rule = Recurrence(
      unit: RepeatUnit.month,
      ordinal: 1,
      weekdays: {4, 1, 3},
      count: 5,
    );
    expect(rule.weekdays.toList(), [1, 3, 4]);
    expect(rule.weekday, isNull);
    expect(rule.datesBetween(anchor, anchor, end), [
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 7),
      DateTime(2027, 1, 4),
      DateTime(2027, 1, 6),
    ]);
    final split = DateTime(2026, 12, 7);
    final future = rule.startingAt(anchor, split);
    expect(future.weekdays, rule.weekdays);
    expect(future.count, 3);
    expect(future.lastDate(split), DateTime(2027, 1, 6));
    expect(future.matches(split, DateTime(2027, 1, 7)), isFalse);
  });

  test('Last selected weekdays of alternate months respect partial ranges', () {
    final anchor = DateTime(2027, 1, 26);
    final rule = Recurrence(
      unit: RepeatUnit.month,
      ordinal: -1,
      interval: 2,
      weekdays: {1, 3, 4},
      until: DateTime(2027, 3, 29),
    );
    expect(rule.datesBetween(anchor, anchor, DateTime(2028)), [
      DateTime(2027, 1, 27),
      DateTime(2027, 1, 28),
      DateTime(2027, 3, 25),
      DateTime(2027, 3, 29),
    ]);
  });

  test('Fourth and last weekdays differ when a month has five Fridays', () {
    for (final entry in {1: 1, 2: 8, 3: 15, 4: 22, -1: 29}.entries) {
      final rule = Recurrence(
        unit: RepeatUnit.month,
        weekday: DateTime.friday,
        ordinal: entry.key,
      );
      expect(
        rule.onOrAfter(start, DateTime(2027)),
        DateTime(2027, 1, entry.value),
      );
    }
    final rule = Recurrence(
      unit: RepeatUnit.month,
      weekday: 5,
      ordinal: -1,
      count: 3,
    );
    expect(rule.weekday, 5);
    expect(rule.weekdays, {5});
    expect(
      rule,
      Recurrence(unit: RepeatUnit.month, weekdays: {5}, ordinal: -1, count: 3),
    );
    expect(rule.lastDate(start), DateTime(2027, 2, 26));
  });

  test(
    'February 29 uses February 28 and returns to leap day after a split',
    () {
      final leap = DateTime(2096, 2, 29);
      final rule = Recurrence(unit: RepeatUnit.year, count: 9);
      expect(rule.lastDate(leap), DateTime(2104, 2, 29));
      final short = DateTime(2100, 2, 28);
      expect(rule.matches(leap, short), isTrue);
      expect(rule.matches(leap, DateTime(2100, 3)), isFalse);
      final future = rule.startingAt(leap, short);
      expect(future.count, 5);
      expect(future.monthDay, 29);
      expect(future.lastDate(short), DateTime(2104, 2, 29));
      final unlimited = Recurrence(unit: RepeatUnit.year)
          .startingAt(leap, short);
      expect(unlimited.onOrAfter(short, DateTime(2104)), DateTime(2104, 2, 29));
      final stepped = Recurrence(unit: RepeatUnit.year, interval: 3);
      expect(stepped.onOrAfter(leap, DateTime(2097)), DateTime(2099, 2, 28));
      expect(stepped.onOrAfter(leap, DateTime(2107)), DateTime(2108, 2, 29));
    },
  );

  test('Long requests jump without drifting or overflowing year 9999', () {
    final last = DateTime(9999, 12, 31);
    final after = DateTime(10000);
    final daily = Recurrence(unit: RepeatUnit.day);
    expect(daily.onOrAfter(DateTime(1), last), last);
    expect(daily.onOrAfter(last, after), isNull);
    expect(daily.datesBetween(last, last, after), [last]);
    final yearly = Recurrence(unit: RepeatUnit.year, interval: 99, count: 99);
    expect(yearly.lastDate(DateTime(1)), DateTime(9703));
    expect(yearly.lastDate(last), isNull);
    expect(yearly.onOrAfter(last, after), isNull);
    expect(
      Recurrence(unit: RepeatUnit.month).onOrAfter(DateTime(1, 1, 31), last),
      last,
    );
  });

  test(
    'Each subrange agrees with the corresponding slice of the full rule',
    () {
      final anchor = DateTime(2024, 2, 29);
      final limit = DateTime(2033);
      for (final rule in [
        Recurrence(unit: RepeatUnit.day, interval: 9),
        Recurrence(unit: RepeatUnit.week, weekdays: {1, 3, 4, 7}, interval: 3),
        Recurrence(unit: RepeatUnit.week, weekdays: {4, 7}, count: 37),
        Recurrence(unit: RepeatUnit.month, monthDay: 31, interval: 7),
        Recurrence(unit: RepeatUnit.month, weekday: 2, ordinal: 3, interval: 5),
        Recurrence(unit: RepeatUnit.month, weekday: 2, ordinal: -1, count: 41),
        Recurrence(unit: RepeatUnit.month, weekdays: {1, 4, 7}, ordinal: -1),
        Recurrence(unit: RepeatUnit.year),
      ]) {
        final full = rule.datesBetween(anchor, anchor, limit).toList();
        for (var offset = 0; offset < 110; offset += 3) {
          final first = DateTime(2024, offset + 1, 15);
          final last = DateTime(2024, offset + 2, 20);
          if (last.isAfter(limit)) break;
          expect(
            rule.datesBetween(anchor, first, last),
            full.where((date) => !date.isBefore(first) && !date.isAfter(last)),
          );
        }
      }
    },
  );

  test('Values are immutable and weekday order does not affect equality', () {
    final days = {7, 1, 4};
    final rule = Recurrence(unit: RepeatUnit.week, weekdays: days);
    days.clear();
    expect(rule.weekdays.toList(), [1, 4, 7]);
    expect(() => rule.weekdays.add(5), throwsUnsupportedError);
    expect({
      rule,
      Recurrence(unit: RepeatUnit.week, weekdays: {1, 4, 7}),
    }, hasLength(1));
    expect(rule, isNot(Recurrence(unit: RepeatUnit.week, weekdays: {1, 2, 7})));
  });

  test('Invalid combinations are rejected before persistence', () {
    for (final invalid in [
      () => Recurrence(unit: RepeatUnit.day, interval: 0),
      () => Recurrence(unit: RepeatUnit.year, interval: 100),
      () => Recurrence(unit: RepeatUnit.day, count: 0),
      () => Recurrence(unit: RepeatUnit.day, count: 100),
      () => Recurrence(unit: RepeatUnit.day, count: 1, until: end),
      () => Recurrence(unit: RepeatUnit.day, until: DateTime(10000)),
      () => Recurrence(unit: RepeatUnit.once, count: 1),
      () => Recurrence(unit: RepeatUnit.once, interval: 2),
      () => Recurrence(unit: RepeatUnit.week),
      () => Recurrence(unit: RepeatUnit.week, weekdays: {8}),
      () => Recurrence(unit: RepeatUnit.day, weekdays: {1}),
      () => Recurrence(unit: RepeatUnit.month, monthDay: 32),
      () => Recurrence(unit: RepeatUnit.month, weekday: 1),
      () => Recurrence(unit: RepeatUnit.month, ordinal: 1),
      () => Recurrence(unit: RepeatUnit.month, ordinal: 5, weekday: 1),
      () => Recurrence(unit: RepeatUnit.month, ordinal: 1, weekday: 0),
      () => Recurrence(
        unit: RepeatUnit.month,
        ordinal: 1,
        weekday: 1,
        monthDay: 2,
      ),
      () => Recurrence(unit: RepeatUnit.month, weekdays: {1, 4}),
      () => Recurrence(
        unit: RepeatUnit.month,
        ordinal: -1,
        weekdays: {1, 4},
        weekday: 1,
      ),
      () => Recurrence(unit: RepeatUnit.week, ordinal: 2, weekdays: {1}),
      () => Recurrence(unit: RepeatUnit.year, ordinal: 1, weekdays: {1}),
      () => Recurrence(unit: RepeatUnit.year, monthDay: 0),
      () => Recurrence(unit: RepeatUnit.day, monthDay: 1),
    ]) {
      expect(invalid, throwsArgumentError);
    }
  });
}
