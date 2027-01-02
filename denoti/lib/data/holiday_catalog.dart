import 'easter.dart';
import 'preference_values.dart';

/// Stable identifiers. Declaration order is the last catalogue tie-breaker.
/// Only entries with an installed palette take part in theme selection.
enum Holiday {
  easter,
  christmas,
  valentinesDay,
  halloween,
  vyshyvanka,
  ukraineConstitution,
  ukraineIndependence,
  saintNicholas,
  springFestival,
  seollal,
  tet,
  songkran,
  eidAlFitr,
  eidAlAdha,
  diwali,
  holi,
  thanksgiving,
  canadaDay,
  usIndependence,
  quebecNationalDay,
  bastilleDay,
  kingsDay,
  belgiumNationalDay,
  germanUnity,
  polandConstitution,
  polandIndependence,
  italyRepublic,
  ferragosto,
  threeKings,
  spainNationalDay,
  portugalFreedom,
  portugalDay,
  brazilCarnival,
  brazilIndependence,
  mexicoIndependence,
  dayOfTheDead,
  lanternFestival,
  dragonBoat,
  midAutumn,
  chuseok,
  greeneryDay,
  childrensDay,
  marineDay,
  mountainDay,
  hangulDay,
  tetTrungThu,
  vietnamIndependence,
  loyKrathong,
  indiaRepublic,
  indiaIndependence,
  durgaPuja,
  bengaliNewYear,
  nyepi,
  waisak,
  indonesiaIndependence,
  bangladeshIndependence,
  uaeUnion,
  shamElNessim,
  turkeyChildren,
  turkeyRepublic,
  saintDavid,
  saintGeorge,
  womensDay,
  labourDay,
  newYear,
  saintPatrick,
  aprilFools,
  internationalCatDay,
  internationalDogDay,
  worldTourismDay,
  internationalCoffeeDay,
  worldSmileDay,
  internationalMusicDay,
  worldAnimalDay,
  worldKindnessDay,
  internationalMensDay,
  birthday,
  internationalHappinessDay,
  worldHealthDay,
  earthDay,
  worldBookDay,
  mothersDay,
  internationalFamilyDay,
  worldOceansDay,
  fathersDay,
  internationalYogaDay,
  internationalFriendshipDay,
  internationalPeaceDay,
  worldMentalHealthDay,
  worldChildrensDay,
  worldMeditationDay,
  ukraineUnity,
  ukraineTrinity,
  ivanKupala,
  ukraineStatehood,
  ukraineFlag,
  ukraineDefenders,
  ukraineArmedForces,
}

/// Civil dates use UTC midnight as a storage convention, never as an instant.
/// A missing year in a confirmed table deliberately produces no event.
class HolidayRule {
  const HolidayRule(this.holiday, this.region, this.start, {this.days = 1})
    : assert(days > 0);

  /// A yearless personal date. Validate against a leap year so that Dart
  /// cannot silently roll an invalid month or day into the next one.
  factory HolidayRule.birthday(HolidayBirthday? date) {
    if (date == null || !isValidHolidayBirthday(date)) {
      return HolidayRule(Holiday.birthday, null, (_, _) => null);
    }
    final (:month, :day) = date;
    return HolidayRule(
      Holiday.birthday,
      null,
      (year, _) => month == 2 && day == 29
          ? DateTime.utc(year, 3, 0)
          : DateTime.utc(year, month, day),
    );
  }

  final Holiday holiday;
  final String? region;
  final DateTime? Function(int year, String country) start;
  final int days;

  int get margin => holiday == Holiday.birthday ? 0 : 7;
}

HolidayRule _fixed(
  Holiday holiday,
  String? region,
  int month,
  int day, {
  int days = 1,
}) => HolidayRule(
  holiday,
  region,
  (year, _) => DateTime.utc(year, month, day),
  days: days,
);

HolidayRule _confirmed(
  Holiday holiday,
  String region,
  Map<int, (int, int)> dates, {
  int days = 1,
}) => HolidayRule(holiday, region, (year, _) {
  final date = dates[year];
  return date == null ? null : DateTime.utc(year, date.$1, date.$2);
}, days: days);

DateTime _weekday(int year, int month, int weekday, int week) {
  final first = DateTime.utc(year, month);
  return DateTime.utc(
    year,
    month,
    1 + (weekday - first.weekday) % 7 + 7 * (week - 1),
  );
}

// Sources and the meaning of each regional date are in docs/holiday-themes.md.
// Keep regional tables separate even when some of their dates coincide.
final holidayCatalog = List<HolidayRule>.unmodifiable([
  HolidayRule(
    Holiday.easter,
    null,
    (year, country) => switch (country) {
      'UA' ||
      'EG' ||
      'GR' ||
      'RO' ||
      'BG' ||
      'CY' ||
      'RS' ||
      'MD' ||
      'GE' => orthodoxEaster(year),
      _ => westernEaster(year),
    },
  ),
  _fixed(Holiday.christmas, null, 12, 25),
  _fixed(Holiday.newYear, null, 1, 1),
  _fixed(Holiday.valentinesDay, null, 2, 14),
  _fixed(Holiday.halloween, null, 10, 31),

  HolidayRule(
    Holiday.vyshyvanka,
    'UA',
    (y, _) => _weekday(y, 5, DateTime.thursday, 3),
  ),
  _fixed(Holiday.ukraineConstitution, 'UA', 6, 28),
  _fixed(Holiday.ukraineIndependence, 'UA', 8, 24),
  _fixed(Holiday.saintNicholas, 'UA', 12, 6),

  _confirmed(Holiday.springFestival, 'CN', {2026: (2, 17), 2027: (2, 6)}),
  _confirmed(Holiday.seollal, 'KR', {2026: (2, 17), 2027: (2, 7)}),
  _confirmed(Holiday.tet, 'VN', {2026: (2, 17), 2027: (2, 6)}),
  _fixed(Holiday.songkran, 'TH', 4, 13, days: 3),

  _confirmed(Holiday.eidAlFitr, 'TR', {2026: (3, 20), 2027: (3, 9)}, days: 3),
  _confirmed(Holiday.eidAlAdha, 'TR', {2026: (5, 27), 2027: (5, 16)}, days: 4),
  for (final region in ['EG', 'SA', 'AE']) ...[
    _confirmed(Holiday.eidAlFitr, region, {2026: (3, 20)}),
    _confirmed(Holiday.eidAlAdha, region, {2026: (5, 27)}),
  ],
  for (final region in ['ID', 'IN', 'BD']) ...[
    _confirmed(Holiday.eidAlFitr, region, {2026: (3, 21)}),
    _confirmed(Holiday.eidAlAdha, region, {
      2026: (5, region == 'ID' ? 27 : 28),
    }),
  ],
  _confirmed(Holiday.diwali, 'IN', {2026: (11, 8), 2027: (10, 29)}),
  _confirmed(Holiday.holi, 'IN', {2026: (3, 4), 2027: (3, 23)}),

  HolidayRule(
    Holiday.thanksgiving,
    'US',
    (y, _) => _weekday(y, 11, DateTime.thursday, 4),
  ),
  HolidayRule(
    Holiday.thanksgiving,
    'CA',
    (y, _) => _weekday(y, 10, DateTime.monday, 2),
  ),
  _fixed(Holiday.canadaDay, 'CA', 7, 1),
  _fixed(Holiday.usIndependence, 'US', 7, 4),
  _fixed(Holiday.quebecNationalDay, 'CA-QC', 6, 24),

  _fixed(Holiday.bastilleDay, 'FR', 7, 14),
  HolidayRule(Holiday.kingsDay, 'NL', (y, _) {
    final birthday = DateTime.utc(y, 4, 27);
    return birthday.weekday == DateTime.sunday
        ? DateTime.utc(y, 4, 26)
        : birthday;
  }),
  _fixed(Holiday.belgiumNationalDay, 'BE', 7, 21),
  _fixed(Holiday.germanUnity, 'DE', 10, 3),

  _fixed(Holiday.polandConstitution, 'PL', 5, 3),
  _fixed(Holiday.polandIndependence, 'PL', 11, 11),
  _fixed(Holiday.italyRepublic, 'IT', 6, 2),
  _fixed(Holiday.ferragosto, 'IT', 8, 15),

  _fixed(Holiday.threeKings, 'ES', 1, 6),
  _fixed(Holiday.spainNationalDay, 'ES', 10, 12),
  _fixed(Holiday.portugalFreedom, 'PT', 4, 25),
  _fixed(Holiday.portugalDay, 'PT', 6, 10),

  HolidayRule(
    Holiday.brazilCarnival,
    'BR',
    (y, _) => westernEaster(y).subtract(const Duration(days: 47)),
  ),
  _fixed(Holiday.brazilIndependence, 'BR', 9, 7),
  _fixed(Holiday.mexicoIndependence, 'MX', 9, 16),
  _fixed(Holiday.dayOfTheDead, 'MX', 11, 1, days: 2),

  _confirmed(Holiday.lanternFestival, 'CN', {2026: (3, 3), 2027: (2, 20)}),
  _confirmed(Holiday.dragonBoat, 'CN', {2026: (6, 19), 2027: (6, 9)}),
  _confirmed(Holiday.midAutumn, 'CN', {2026: (9, 25), 2027: (9, 15)}),
  _confirmed(Holiday.chuseok, 'KR', {2026: (9, 25), 2027: (9, 15)}),

  _fixed(Holiday.greeneryDay, 'JP', 5, 4),
  _fixed(Holiday.childrensDay, 'JP', 5, 5),
  HolidayRule(
    Holiday.marineDay,
    'JP',
    (y, _) => _weekday(y, 7, DateTime.monday, 3),
  ),
  _fixed(Holiday.mountainDay, 'JP', 8, 11),

  _fixed(Holiday.hangulDay, 'KR', 10, 9),
  _confirmed(Holiday.tetTrungThu, 'VN', {2026: (9, 25), 2027: (9, 15)}),
  _fixed(Holiday.vietnamIndependence, 'VN', 9, 2),
  _confirmed(Holiday.loyKrathong, 'TH', {2026: (11, 24), 2027: (11, 13)}),

  _fixed(Holiday.indiaRepublic, 'IN', 1, 26),
  _fixed(Holiday.indiaIndependence, 'IN', 8, 15),
  _confirmed(Holiday.durgaPuja, 'IN', {2026: (10, 19), 2027: (10, 7)}),
  _confirmed(Holiday.durgaPuja, 'BD', {2026: (10, 20), 2027: (10, 9)}, days: 2),
  _fixed(Holiday.bengaliNewYear, 'BD', 4, 14),
  _confirmed(Holiday.bengaliNewYear, 'IN-WB', {2026: (4, 15), 2027: (4, 15)}),

  _confirmed(Holiday.nyepi, 'ID', {2026: (3, 19), 2027: (3, 8)}),
  _confirmed(Holiday.waisak, 'ID', {2026: (5, 31), 2027: (5, 20)}),
  _fixed(Holiday.indonesiaIndependence, 'ID', 8, 17),
  _fixed(Holiday.bangladeshIndependence, 'BD', 3, 26),

  _fixed(Holiday.uaeUnion, 'AE', 12, 2),
  HolidayRule(
    Holiday.shamElNessim,
    'EG',
    (y, _) => orthodoxEaster(y).add(const Duration(days: 1)),
  ),
  _fixed(Holiday.turkeyChildren, 'TR', 4, 23),
  _fixed(Holiday.turkeyRepublic, 'TR', 10, 29),

  _fixed(Holiday.saintDavid, 'GB-WLS', 3, 1),
  _fixed(Holiday.saintGeorge, 'GB-ENG', 4, 23),
  _fixed(Holiday.womensDay, null, 3, 8),
  _fixed(Holiday.labourDay, null, 5, 1),

  _fixed(Holiday.saintPatrick, null, 3, 17),
  _fixed(Holiday.aprilFools, null, 4, 1),
  _fixed(Holiday.internationalCatDay, null, 8, 8),
  _fixed(Holiday.internationalDogDay, null, 8, 26),

  _fixed(Holiday.worldTourismDay, null, 9, 27),
  _fixed(Holiday.internationalCoffeeDay, null, 10, 1),
  HolidayRule(
    Holiday.worldSmileDay,
    null,
    (y, _) => _weekday(y, 10, DateTime.friday, 1),
  ),
  _fixed(Holiday.internationalMusicDay, null, 10, 1),

  _fixed(Holiday.worldAnimalDay, null, 10, 4),
  _fixed(Holiday.worldKindnessDay, null, 11, 13),
  _fixed(Holiday.internationalMensDay, null, 11, 19),
  // Keep the palette discoverable even when the personal date is unset.
  HolidayRule.birthday(null),

  _fixed(Holiday.internationalHappinessDay, null, 3, 20),
  _fixed(Holiday.worldHealthDay, null, 4, 7),
  _fixed(Holiday.earthDay, null, 4, 22),
  _fixed(Holiday.worldBookDay, null, 4, 23),

  HolidayRule(
    Holiday.mothersDay,
    null,
    (y, _) => _weekday(y, 5, DateTime.sunday, 2),
  ),
  _fixed(Holiday.internationalFamilyDay, null, 5, 15),
  _fixed(Holiday.worldOceansDay, null, 6, 8),
  HolidayRule(
    Holiday.fathersDay,
    null,
    (y, _) => _weekday(y, 6, DateTime.sunday, 3),
  ),

  _fixed(Holiday.internationalYogaDay, null, 6, 21),
  _fixed(Holiday.internationalFriendshipDay, null, 7, 30),
  _fixed(Holiday.internationalPeaceDay, null, 9, 21),
  _fixed(Holiday.worldMentalHealthDay, null, 10, 10),
  _fixed(Holiday.worldChildrensDay, null, 11, 20),
  _fixed(Holiday.worldMeditationDay, null, 12, 21),

  _fixed(Holiday.ukraineUnity, 'UA', 1, 22),
  HolidayRule(
    Holiday.ukraineTrinity,
    'UA',
    (y, _) => orthodoxEaster(y).add(const Duration(days: 49)),
  ),
  _fixed(Holiday.ivanKupala, 'UA', 6, 24),
  _fixed(Holiday.ukraineStatehood, 'UA', 7, 15),
  _fixed(Holiday.ukraineFlag, 'UA', 8, 23),
  _fixed(Holiday.ukraineDefenders, 'UA', 10, 1),
  _fixed(Holiday.ukraineArmedForces, 'UA', 12, 6),
]);
