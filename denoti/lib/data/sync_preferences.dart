part of 'journal_store.dart';

// Keep the v16 appearance row intact, including on journals from older builds.
const _appearanceSchema = '''
  CREATE TABLE IF NOT EXISTS appearance(
    id INTEGER PRIMARY KEY CHECK (id=1), theme TEXT NOT NULL
  );
  CREATE TABLE IF NOT EXISTS local_appearance(
    id INTEGER PRIMARY KEY CHECK (id=1), theme TEXT NOT NULL
  );
''';

const _holidayAppearanceSchema = '''
  CREATE TABLE IF NOT EXISTS holiday_appearance(
    local INTEGER PRIMARY KEY CHECK(local IN (0,1)),
    enabled INTEGER CHECK(enabled IN (0,1)),
    region TEXT
  )
''';

extension _SyncPreferences on _ExchangeData {
  Map<String, JournalFields> readPreferences(Map<String, Row> previous) {
    final theme = canonicalThemeKey(store._theme(local: false));
    final language = store.language;
    // A fresh device has no vote. An explicit change back to System after a
    // language was shared is a real revision, even though both read as null.
    return {
      if (theme != null)
        'theme': {'key': 'theme', 'value': theme}
      else if (previous['theme'] case final row?)
        'theme': _item(row).values,
      if (languageNames.containsKey(language) ||
          language == null && previous.containsKey('language'))
        'language': {'key': 'language', 'value': language}
      else if (previous['language'] case final row?)
        'language': _item(row).values,
    };
  }

  Map<String, JournalFields> readHolidayPreferences() {
    final settings = store._holidayPreferences(local: false);
    return {
      if (settings.enabled case final enabled?)
        'holidayEnabled': {
          'key': 'holidayEnabled',
          'value': enabled ? '1' : '0',
        },
      if (settings.hasRegion &&
          (settings.region == null ||
              sharedHolidayRegions.contains(settings.region)))
        'holidayRegion': {'key': 'holidayRegion', 'value': settings.region},
    };
  }

  void validatePreference(JournalRecord state) {
    final key = state.heads['key']!.first.value;
    bool valid(String? value) => switch ((state.kind, key)) {
      ('preference', 'theme') => sharedThemeKeys.contains(value),
      ('preference', 'language') =>
        value == null || languageNames.containsKey(value),
      ('holidayPreference', 'holidayEnabled') => value == '0' || value == '1',
      ('holidayPreference', 'holidayRegion') =>
        value == null || sharedHolidayRegions.contains(value),
      _ => false,
    };
    if (key == null ||
        state.conflicting('key') ||
        state.heads['deleted']!.any((v) => v.value != '0') ||
        state.id != journalId(owner.profileId, state.kind, key) ||
        state.heads['value']!.any((v) => !valid(v.value))) {
      throw _badSnapshot;
    }
  }

  String applyPreference(JournalFields values) {
    final key = values['key']!;
    switch (key) {
      case 'theme':
        store._writeTheme(values['value']!, local: false);
      case 'language':
        store._writeLanguage(values['value']);
      case 'holidayEnabled':
        store._writeHolidayPreference(
          local: false,
          enabled: values['value'] == '1',
        );
      case 'holidayRegion':
        store._writeHolidayPreference(
          local: false,
          region: values['value'] ?? '',
        );
      default:
        throw _badSnapshot;
    }
    return key;
  }
}
