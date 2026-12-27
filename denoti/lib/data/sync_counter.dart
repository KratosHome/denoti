part of 'journal_store.dart';

const _counterKey = 'counter';

extension _SyncCounter on _ExchangeData {
  // Never serialize TrackerSettings or TrackDay as a whole. The setting excludes
  // cycle fields and counts. Only newer peers support daily contributions.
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

String _counterValueKey(JournalFields values) =>
    '${values["day"]}:${values["source"]}';

// Each device edits just its own net contribution to a calendar day.
// Concurrent taps on different devices add up. Replays replace the same
// contribution by version, so a retry cannot count a tap twice.
extension _SyncCounterValues on _ExchangeData {
  Map<String, JournalFields> readCounterValues(Iterable<Row> previous) {
    final result = <String, JournalFields>{};
    final totals = <String, int>{};
    for (final row in previous) {
      final fields = Map<String, String?>.from(
        jsonDecode(row['projection'] as String) as Map,
      );
      final day = fields['day']!;
      result[row['local_id'] as String] = fields;
      totals[day] = (totals[day] ?? 0) + int.parse(fields['delta']!);
    }
    final counts = {
      for (final row in db.select(
        'SELECT day,count FROM tracking WHERE count<>0',
      ))
        row['day'] as String: row['count'] as int,
    };
    for (final day in {...totals.keys, ...counts.keys}) {
      final total = totals[day] ?? 0;
      final count = counts[day] ?? 0;
      // A zero on a day with cycle data alone must never create a packet.
      // A return to zero on a previously counted day must reach every peer.
      if (total.clamp(0, 999) == count) continue;
      final key = '$day:$deviceId';
      final own = int.parse(result[key]?['delta'] ?? '0');
      result[key] = {
        'day': day,
        'source': deviceId,
        'delta': (own + count - total).toString(),
      };
    }
    return result;
  }

  void validateCounterValue(JournalRecord state) {
    final fields = state.values();
    final source = fields['source']!;
    _syncPlanDate(fields['day']!);
    final delta = _planNumber(fields['delta']);
    // A contribution has a single writer, including when forwarded by
    // another paired device. Clearing it is an edit, never a deletion.
    if (!isJournalId(source) ||
        state.heads.values.any(
          (heads) =>
              heads.length != 1 ||
              heads.single.device != source ||
              heads.single.clock.length != 1,
        ) ||
        state.deleted ||
        delta < -0x7fffffff ||
        delta > 0x7fffffff) {
      throw _badSnapshot;
    }
  }

  String applyCounterValue(JournalFields values, _StoredItem? old) {
    final day = values['day']!;
    final key = _counterValueKey(values);
    var others = 0;
    for (final row in db.select(
      """
      SELECT projection FROM sync_items WHERE scope=? AND kind='counterValue'
        AND local_id GLOB ? AND local_id<>?
      """,
      [scope, '$day:*', key],
    )) {
      others += int.parse(
        jsonDecode(row['projection'] as String)['delta'] as String,
      );
    }
    // Rebase a pending draft by the same change, retaining its own taps.
    final before = (others + int.parse(old?.values['delta'] ?? '0')).clamp(
      0,
      999,
    );
    final after = (others + int.parse(values['delta']!)).clamp(0, 999);
    if (before != after) {
      store._updateTracking(
        _syncPlanDate(day),
        (current) => current.adjustCount(after - before),
      );
    }
    return key;
  }
}
