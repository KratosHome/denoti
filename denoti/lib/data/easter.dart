// Both rules return Gregorian civil dates encoded at UTC midnight.
// E. G. Richards, Calendars, §15.11.5, algorithms 9 and 10
// https://aa.usno.navy.mil/downloads/c15_usb_online.pdf#page=37

DateTime westernEaster(int year) {
  final century = year ~/ 100;
  final cycle = year % 19;
  final solar = century - century ~/ 4;
  final lunar = (8 * century + 13) ~/ 25;
  final offset = (19 * cycle + 15 + solar - lunar) % 30;
  // The two exceptional Gregorian epacts move the full moon back one day.
  final earlier = offset == 29 || (offset == 28 && cycle >= 11);
  return _easterSunday(year, earlier ? offset - 1 : offset);
}

DateTime orthodoxEaster(int year) {
  final offset = (19 * (year % 19) + 15) % 30;
  // The Julian March equinox shifts by another day in 2100, 2200, 2300…
  final calendarGap = year ~/ 100 - year ~/ 400 - 2;
  return _easterSunday(year, offset + calendarGap);
}

DateTime _easterSunday(int year, int daysAfterMarch21) {
  final moon = DateTime.utc(year, 3, 21 + daysAfterMarch21);
  // Easter is strictly after the ecclesiastical full moon, even on a Sunday.
  return moon.add(Duration(days: 7 - moon.weekday % 7));
}
