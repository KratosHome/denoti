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

  void validatePreference(JournalRecord state) {
    final key = state.heads['key']!.first.value;
    if (state.conflicting('key') ||
        state.heads['deleted']!.any((v) => v.value != '0') ||
        key != 'theme' && key != 'language' ||
        state.id != journalId(owner.profileId, state.kind, key!) ||
        state.heads['value']!.any(
          (v) => key == 'theme'
              ? !sharedThemeKeys.contains(v.value)
              : v.value != null && !languageNames.containsKey(v.value),
        )) {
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
      default:
        throw _badSnapshot;
    }
    return key;
  }
}
