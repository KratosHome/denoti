import 'package:denoti/data/easter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Western and Ukrainian Easter use their own civil dates', () {
    // https://www.ukrainianorthodoxchurch.org/paschalion
    for (final (year, westMonth, westDay, eastMonth, eastDay) in const [
      (2025, 4, 20, 4, 20),
      (2026, 4, 5, 4, 12),
      (2027, 3, 28, 5, 2),
      (2028, 4, 16, 4, 16),
      (2029, 4, 1, 4, 8),
      (2030, 4, 21, 4, 28),
      // Gregorian epact exceptions
      // https://www.census.gov/data/software/x13as/genhol/easter-dates.html
      // https://oleb.bible/read/paschalion
      (2049, 4, 18, 4, 25),
      (2076, 4, 19, 4, 26),
      // https://www.soc-wus.org/ourchurch/calendar.html
      (2099, 4, 12, 4, 12),
      (2100, 3, 28, 5, 2),
      (2101, 4, 17, 4, 24),
      (2102, 4, 9, 4, 9),
    ]) {
      expect(westernEaster(year), DateTime.utc(year, westMonth, westDay));
      expect(orthodoxEaster(year), DateTime.utc(year, eastMonth, eastDay));
    }
  });
}
