part of 'journal_store.dart';

const _areaOrderKey = 'public';

extension _SyncAreaLayout on _ExchangeData {
  // Only exchange the relative order of public areas. Neither a private
  // area's presence nor the slot it occupies belongs in the packet.
  Map<String, JournalFields> readAreaOrder() {
    final order = [
      for (final row in db.select(
        "SELECT id FROM areas WHERE id NOT IN ('love','cycle') ORDER BY position",
      ))
        reference('area', row['id'] as String),
    ];
    final defaults = JournalStore._defaults
        .where((area) => _publicAreas.contains(area.id))
        .map((area) => area.id);
    if (order.join(',') == defaults.join(',') &&
        !contains(journalId(owner.profileId, 'areaOrder', _areaOrderKey))) {
      return {};
    }
    return {
      _areaOrderKey: {'order': jsonEncode(order)},
    };
  }

  List<String> _orderedIds(String? encoded) {
    final refs = (jsonDecode(encoded!) as List).cast<String>();
    if (jsonEncode(refs) != encoded ||
        refs.length != refs.toSet().length ||
        !refs.toSet().containsAll(_publicAreas)) {
      throw _badSnapshot;
    }
    return refs.map(localEntryArea).toList();
  }

  // The area definition already appends its own card on every device.
  // Do not manufacture a new choice of order just because the list grew.
  bool onlyAppendedAreas(_StoredItem? old, JournalFields patch) {
    if (old == null || !old.record.conflicting('order')) return false;
    final before = (jsonDecode(old.values['order']!) as List).cast<String>();
    final after = (jsonDecode(patch['order']!) as List).cast<String>();
    return after.length > before.length &&
        before.indexed.every((item) => after[item.$1] == item.$2);
  }

  // Older builds kept conflicting order heads after a later move. Each
  // move also wrote the live flag with the same operation ID and the full
  // clock. Only recover a move that demonstrably saw every other variant.
  String? _laterAreaOrder(JournalRecord record) {
    final live = record.heads['deleted']!.singleOrNull;
    if (live == null || live.value != '0') return null;
    final versions = record.heads['order']!;
    final latest = versions
        .where((v) => v.id == live.id && v.device == live.device)
        .singleOrNull;
    if (latest == null) return null;
    final refs = (jsonDecode(latest.value!) as List).toSet();
    for (final version in versions) {
      if (version.clock.entries.any(
        (e) => (live.clock[e.key] ?? 0) < e.value,
      )) {
        return null;
      }
      final ids = jsonDecode(version.value!) as List;
      if (ids.length != refs.length || !refs.containsAll(ids)) return null;
    }
    return latest.value;
  }

  bool recoverAreaOrder() {
    final row = db.select(
      "SELECT * FROM sync_items WHERE scope=? AND kind='areaOrder' AND local_id=? AND conflicted=1",
      [scope, _areaOrderKey],
    ).firstOrNull;
    if (row == null || !localAllows('areaOrder')) return false;
    final old = _item(row);
    final order = _laterAreaOrder(old.record);
    if (order == null) return false;
    _apply(old.record.edit(deviceId, {'order': order}, resolving: true), old);
    return true;
  }

  // Simultaneous additions on separate devices may have a compatible
  // order. Keep every ordering constraint and break ties using wire IDs.
  // A cycle means the users actually disagreed and requires a choice.
  String? mergedAreaOrder(JournalRecord record) {
    final later = _laterAreaOrder(record);
    if (later != null) return later;
    final successors = <String, Set<String>>{};
    final incoming = <String, int>{};
    for (final version in record.heads['order']!) {
      String? last;
      for (final ref in (jsonDecode(version.value!) as List).cast<String>()) {
        incoming.putIfAbsent(ref, () => 0);
        if (last != null && (successors[last] ??= {}).add(ref)) {
          incoming[ref] = incoming[ref]! + 1;
        }
        last = ref;
      }
    }
    final ready = SplayTreeSet.of(
      incoming.keys.where((id) => incoming[id] == 0),
    );
    final result = <String>[];
    while (ready.isNotEmpty) {
      final next = ready.first;
      ready.remove(next);
      result.add(next);
      for (final ref in successors[next] ?? const <String>{}) {
        final count = incoming[ref]! - 1;
        incoming[ref] = count;
        if (count == 0) ready.add(ref);
      }
    }
    return result.length == incoming.length ? jsonEncode(result) : null;
  }

  String applyAreaOrder(JournalFields values) {
    final ids = _orderedIds(values['order']);
    final included = ids.toSet();
    final slots = [
      for (final row in db.select(
        'SELECT id, position FROM areas ORDER BY position',
      ))
        if (included.contains(row['id'])) row['position'] as int,
    ];
    if (slots.length != ids.length) throw _badSnapshot;
    for (var i = 0; i < ids.length; i++) {
      db.execute('UPDATE areas SET position=? WHERE id=? AND position<>?', [
        slots[i],
        ids[i],
        slots[i],
      ]);
    }
    return _areaOrderKey;
  }

  Map<String, JournalFields> readAreaClosures() {
    final closures = <String, JournalFields>{};
    for (final row in db.select(
      "SELECT day,area_id FROM area_closures WHERE area_id NOT IN ('love','cycle')",
    )) {
      final ref = reference('area', row['area_id'] as String);
      final day = row['day'] as String;
      closures['$ref:$day'] = {'area': ref, 'day': day};
    }
    return closures;
  }

  String areaClosureKey(JournalFields values) => areaEntryKey(values);

  String applyAreaClosure(JournalFields values, bool removed) {
    final id = localEntryArea(values['area']);
    final key = values['day']!;
    final day = _linkedDate(key);
    if (removed) {
      db.execute('DELETE FROM area_closures WHERE day=? AND area_id=?', [
        key,
        id,
      ]);
    } else {
      db.execute(
        'INSERT OR IGNORE INTO area_closures(day,area_id) VALUES(?,?)',
        [key, id],
      );
      final now = DateTime.now();
      if (db.updatedRows != 0 && key.compareTo(JournalStore._key(now)) <= 0) {
        final target = WorkTarget.area(id, day);
        final timer = store.workTimer(target);
        if (timer != null && timer.runningAt(now)) {
          store._pauseTimer(timer, now);
        }
      }
    }
    return areaClosureKey(values);
  }

  void validateAreaLayout(JournalRecord record) {
    if (record.kind == 'areaOrder') {
      if (record.id != journalId(owner.profileId, record.kind, _areaOrderKey) ||
          record.heads['deleted']!.any((v) => v.value != '0')) {
        throw _badSnapshot;
      }
      for (final version in record.heads['order']!) {
        _orderedIds(version.value);
      }
    } else if (record.conflicting('day') ||
        record.conflicting('area') ||
        record.id !=
            journalId(
              owner.profileId,
              record.kind,
              areaClosureKey(record.values()),
            )) {
      throw _badSnapshot;
    }
  }
}
