part of 'journal_store.dart';

extension _SyncRelationshipLinks on _ExchangeData {
  Map<String, JournalFields> readRelationshipLinks() =>
      readPlanSlots('linked', (row) => row['area_id'] == 'love' ? '1' : '0');

  String? inheritedRelationshipSlot(
    String kind,
    _StoredItem? old,
    JournalFields patch,
  ) => inheritedPlanSlot(
    kind,
    old,
    patch,
    'relationshipLink',
    (values) => values['linked'] == '1',
  );

  void validateRelationshipLink(JournalRecord state) {
    if (state.conflicting('plan') ||
        state.conflicting('slot') ||
        state.heads['linked']!.any((v) => v.value != '0' && v.value != '1')) {
      throw _badSnapshot;
    }
    _planAlertKey(state.values());
  }

  // Changing a public area or moving a task changes the local columns before
  // the matching link records arrive. Advancing our clock here would create
  // a false conflict on the next edit, especially when reusing a date.
  void projectRelationshipSlots(String plan, Map<String, bool> slots) {
    for (final row in db.select(
      "SELECT local_id,removed,projection FROM sync_items "
      "WHERE scope=? AND kind='relationshipLink' AND local_id GLOB ?",
      [scope, '$plan:*'],
    )) {
      final key = row['local_id'] as String;
      final slot = key.substring(plan.length + 1);
      final linked = slots[slot];
      final projection = linked == null
          ? row['projection']
          : jsonEncode({
              'plan': plan,
              'slot': slot,
              'linked': linked ? '1' : '0',
            });
      final removed = linked == null ? 1 : 0;
      if (row['removed'] == removed && row['projection'] == projection) {
        continue;
      }
      db.execute(
        "UPDATE sync_items SET projection=?,removed=? "
        "WHERE scope=? AND kind='relationshipLink' AND local_id=?",
        [projection, removed, scope, key],
      );
    }
  }

  String? applyRelationshipLink(
    String? key,
    JournalFields values,
    bool removed,
  ) {
    final natural = _planAlertKey(values);
    if (key != null && key != natural) throw _badSnapshot;
    final ref = values['plan']!;
    if (deletedPlan(ref)) return null;
    final plan = local('plan', ref);
    final slot = values['slot']!;
    final args = [plan, slot.substring(slot.indexOf(':') + 1)];
    final (table, where) = slot.startsWith('day:')
        ? ('plan_days', 'plan_id=? AND day=? AND title IS NOT NULL')
        : ('plan_schedules', 'plan_id=? AND start=?');
    final row = db
        .select('SELECT area_id FROM $table WHERE $where', args)
        .firstOrNull;
    if (row == null) {
      // Earlier versions are covered by the slot's tombstone. A newer
      // link can precede a move back to this date, so wait for its parent.
      if (!removed) throw _badSnapshot;
      return null;
    }
    final area = row['area_id'];
    final linked = !removed && values['linked'] == '1';
    if (area != null && area != 'love') {
      // Wait for the plan to release its public area. A late unlink must
      // never clear a different area chosen in the meantime.
      if (linked) throw _badSnapshot;
      return natural;
    }
    if (linked != (area == 'love')) {
      db.execute('UPDATE $table SET area_id=? WHERE $where', [
        linked ? 'love' : null,
        ...args,
      ]);
    }
    return natural;
  }
}
