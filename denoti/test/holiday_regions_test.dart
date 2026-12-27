import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/preference_values.dart';
import 'package:denoti/ui/holiday_regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Calendar options cover national, regional and Easter rules', () {
    final regions = {
      for (final rule in holidayCatalog)
        if (rule.region case final region?) ...[
          region,
          region.split('-').first,
        ],
      // Additional countries with a distinct Easter date.
      'BG', 'CY', 'GE', 'GR', 'MD', 'RO', 'RS',
    };
    expect(holidayRegionCodes, unorderedEquals(regions));
    expect(holidayRegionCodes, isNot(contains('RU')));
  });

  test('Every app language has distinct, readable calendar labels', () {
    final translations = <String>{};
    for (final language in languageNames.keys) {
      final labels = [
        for (final code in holidayRegionCodes)
          holidayRegionName(code, language),
      ];
      expect(
        labels.toSet(),
        hasLength(holidayRegionCodes.length),
        reason: language,
      );
      expect(labels, everyElement(isNotEmpty), reason: language);
      expect(
        labels.toSet().intersection(holidayRegionCodes.toSet()),
        isEmpty,
        reason: language,
      );
      expect(translations.add(labels.join('|')), isTrue, reason: language);
    }
  });

  test('Subdivisions, locale variants and unsupported codes', () {
    expect(holidayRegionName('UA', 'uk'), 'Україна');
    expect(holidayRegionName('PL', 'pl'), 'Polska');
    expect(holidayRegionName('GB-ENG', 'uk-UA'), 'Англія');
    expect(holidayRegionName('gb_wls', 'uk'), 'Уельс');
    expect(holidayRegionName('CA-QC', 'fr_CA'), 'Québec');
    expect(holidayRegionName('IN-WB', 'bn'), 'পশ্চিমবঙ্গ');
    expect(holidayRegionName('GB', 'xx'), 'United Kingdom');
    expect(holidayRegionName('xx-yy', 'uk'), 'xx-yy');
  });
}
