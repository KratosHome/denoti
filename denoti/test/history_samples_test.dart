import 'package:flutter_test/flutter_test.dart';

import '../tool/history_samples.dart';

void main() {
  test('Every local date is present, including Feb 29 and clock changes', () {
    final year = historySamples(DateTime(2024), DateTime(2024, 12, 31));
    expect(year.entries.keys, [
      for (var i = 1; i <= 366; i++) DateTime(2024, 1, i),
    ]);
    final february = historySamples(DateTime(2024, 2), DateTime(2024, 2, 29));
    expect(february.entries.length, 29);
    for (final day in february.entries.keys) {
      expect(february.entries[day], year.entries[day]);
      expect(february.byDay[day], year.byDay[day]);
    }
  });

  test(
    'Public samples use their own scales, measurements and unrated notes',
    () {
      final sample = historySamples(DateTime(2026), DateTime(2026, 12, 16));
      expect(sample.areas.map((a) => a.id), ['work', 'sport', 'love', 'sleep']);
      expect(sample.entries.values.map((e) => e.mood).toSet(), {
        null,
        1,
        2,
        3,
        4,
        5,
      });
      expect(sample.byDay.values.map((v) => v['love']?.rating).toSet(), {
        null,
        1,
        2,
      });
      expect(
        sample.byDay[DateTime(2026, 12, 16)]!.length,
        greaterThanOrEqualTo(3),
      );
      expect(sample.byDay[DateTime(2026, 12, 7)]!['sport']!.rating, isNull);
      for (final values in sample.byDay.values) {
        for (final item in values.entries) {
          final area = sample.areas.singleWhere((a) => a.id == item.key);
          final value = item.value;
          expect(value.scale, area.scale);
          if (value.rating != null) {
            expect(value.rating, inInclusiveRange(1, area.scale.maxRating));
          }
          expect(value.isEmpty, isFalse);
          expect(value.validDuration(area.id), isTrue);
          expect(value.validMetric, isTrue);
          expect(value.unit, area.unit);
        }
      }
    },
  );
}
