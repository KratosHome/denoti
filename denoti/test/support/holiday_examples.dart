import 'package:denoti/data/holiday_catalog.dart';

// Independent dates for exercising the installed art through the real calendar.
final holidayExamples = <Holiday, ({String region, DateTime date})>{
  Holiday.valentinesDay: (region: 'UA', date: DateTime(2027, 2, 14)),
  Holiday.easter: (region: 'UA', date: DateTime(2027, 5, 2)),
  Holiday.halloween: (region: 'UA', date: DateTime(2027, 10, 31)),
  Holiday.christmas: (region: 'UA', date: DateTime(2026, 12, 25)),
  Holiday.vyshyvanka: (region: 'UA', date: DateTime(2027, 5, 20)),
  Holiday.ukraineConstitution: (region: 'UA', date: DateTime(2027, 6, 28)),
  Holiday.ukraineIndependence: (region: 'UA', date: DateTime(2027, 8, 24)),
  Holiday.saintNicholas: (region: 'UA', date: DateTime(2027, 12, 6)),
  Holiday.springFestival: (region: 'CN', date: DateTime(2027, 2, 6)),
  Holiday.seollal: (region: 'KR', date: DateTime(2027, 2, 7)),
  Holiday.tet: (region: 'VN', date: DateTime(2027, 2, 6)),
  Holiday.songkran: (region: 'TH', date: DateTime(2027, 4, 13)),
  Holiday.eidAlFitr: (region: 'AE', date: DateTime(2026, 3, 20)),
  Holiday.eidAlAdha: (region: 'AE', date: DateTime(2026, 5, 27)),
  Holiday.diwali: (region: 'IN', date: DateTime(2027, 10, 29)),
  Holiday.holi: (region: 'IN', date: DateTime(2027, 3, 23)),
  Holiday.thanksgiving: (region: 'US', date: DateTime(2027, 11, 25)),
  Holiday.canadaDay: (region: 'CA', date: DateTime(2027, 7, 1)),
  Holiday.usIndependence: (region: 'US', date: DateTime(2027, 7, 4)),
  Holiday.quebecNationalDay: (region: 'CA-QC', date: DateTime(2027, 6, 24)),
  Holiday.bastilleDay: (region: 'FR', date: DateTime(2027, 7, 14)),
  Holiday.kingsDay: (region: 'NL', date: DateTime(2027, 4, 27)),
  Holiday.belgiumNationalDay: (region: 'BE', date: DateTime(2027, 7, 21)),
  Holiday.germanUnity: (region: 'DE', date: DateTime(2027, 10, 3)),
};
