part of 'journal_store.dart';

const _counterKey = 'counter';

extension _SyncCounter on _ExchangeData {
  // Never serialize TrackerSettings or TrackDay as a whole. All cycle fields
  // and recorded counts are private, even on peers supporting this setting.
  Map<String, JournalFields> readCounterSettings() {
    final settings = store.trackerSettings;
    return {
      _counterKey: {
        'enabled': settings.counter ? '1' : '0',
        'emoji': TrackerSettings.counterEmojis.contains(settings.emoji)
            ? settings.emoji
            : null,
      },
    };
  }

  void validateCounterChange(JournalRecord state) {
    if (state.heads['deleted']!.any((v) => v.value != '0') ||
        state.heads['enabled']!.any((v) => v.value != '0' && v.value != '1') ||
        state.heads['emoji']!.any(
          (v) =>
              v.value != null &&
              !TrackerSettings.counterEmojis.contains(v.value),
        )) {
      throw _badSnapshot;
    }
  }

  String applyCounterSettings(JournalFields values) {
    // An explicit local decision to hide/archive an area stays local.
    // Do not rewrite other settings, private history or unfinished day drafts.
    db.execute(
      'UPDATE tracker_settings SET counter=?,emoji=coalesce(?,emoji) WHERE id=1',
      [values['enabled'] == '1' ? 1 : 0, values['emoji']],
    );
    return _counterKey;
  }
}
