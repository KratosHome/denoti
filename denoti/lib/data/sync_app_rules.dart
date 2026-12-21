part of 'journal_store.dart';

/// Only the user-supplied name, portable limit and journal reference travel.
/// Each installation selects its application independently.
final class AppRule {
  const AppRule._(
    this.id,
    this.name,
    this.settings,
    this.version,
    this.areaId,
    this.planId,
    this.unavailableLink,
    this.conflicted,
  );
  final String id;
  final String name;
  final Map<String, Object> settings;
  final String version;
  final String? areaId;
  final int? planId;
  final bool unavailableLink;
  final bool conflicted;
}

const _invalidRule = FormatException('Invalid app rule');

Map<String, Object> _ruleSettings(Object? value) {
  if (value is! Map || value['enabled'] is! bool || value['minutes'] is! int) {
    throw _invalidRule;
  }
  DateTime day(Object? raw) {
    if (raw is! int || raw < 19000101 || raw > 99991231) throw _invalidRule;
    final date = DateTime.utc(raw ~/ 10000, raw ~/ 100 % 100, raw % 100);
    if (date.year * 10000 + date.month * 100 + date.day != raw) {
      throw _invalidRule;
    }
    return date;
  }

  final period = value['period'];
  final minutes = value['minutes'] as int;
  final days = switch (period) {
    'day' => 1,
    'week' => 7,
    'month' => 31,
    'custom' => day(value['end']).difference(day(value['start'])).inDays + 1,
    _ => throw _invalidRule,
  };
  final lead = value['notifyBefore'];
  if (minutes < 1 ||
      minutes > Duration.minutesPerDay * days ||
      lead != null &&
          (lead is! int ||
              lead >= minutes ||
              !const {0, 5, 10, 15, 30}.contains(lead))) {
    throw _invalidRule;
  }
  final settings = <String, Object>{
    'period': period as String,
    'minutes': minutes,
    'enabled': value['enabled'] as bool,
    'notifyBefore': ?lead,
    if (period == 'custom') ...{'start': value['start'], 'end': value['end']},
  };
  if (settings.length != value.length) throw _invalidRule;
  return settings;
}

extension _SyncRules on _ExchangeData {
  String applyAppRule(JournalRecord record, bool removed) {
    for (final head in record.heads['name']!) {
      final name = head.value;
      if (name == null ||
          name.isEmpty ||
          name.length > 512 ||
          name.characters.length > 64 ||
          name.trim() != name ||
          name.contains(RegExp(r'[\x00-\x1f\x7f]'))) {
        throw _invalidRule;
      }
    }
    for (final head in record.heads['limit']!) {
      final raw = head.value;
      if (raw == null ||
          raw.length > 256 ||
          jsonEncode(_ruleSettings(jsonDecode(raw))) != raw) {
        throw _invalidRule;
      }
    }
    for (final head in record.heads['link']!) {
      final link = head.value;
      if (link == null) continue;
      final parts = link.split(':');
      if (parts.length != 2 ||
          !const {'area', 'plan'}.contains(parts.first) ||
          !(isJournalId(parts.last) ||
              parts.first == 'area' && _publicAreas.contains(parts.last))) {
        throw _invalidRule;
      }
    }
    if (removed) {
      db.execute('DELETE FROM sync_app_bindings WHERE scope=? AND rule_id=?', [
        scope,
        record.id,
      ]);
    }
    return record.id;
  }

  AppRule rule(_StoredItem item) {
    final link = item.values['link']?.split(':');
    String? areaId;
    int? planId;
    if (link != null) {
      final key = _publicAreas.contains(link.last)
          ? link.last
          : db.select(
                  'SELECT local_id FROM sync_items WHERE scope=? AND kind=? AND record_id=? AND removed=0',
                  [scope, link.first, link.last],
                ).firstOrNull?['local_id']
                as String?;
      if (link.first == 'area') {
        if (key != null &&
            key != 'love' &&
            key != 'cycle' &&
            store.listAreas().any((a) => a.id == key && a.visible)) {
          areaId = key;
        }
      } else if (key != null) {
        final id = int.tryParse(key);
        final plan = id == null ? null : store.latestPlan(id);
        if (plan != null && plan.areaId != 'love' && plan.areaId != 'cycle') {
          planId = id;
        }
      }
    }
    return AppRule._(
      item.record.id,
      item.values['name']!,
      Map.unmodifiable(_ruleSettings(jsonDecode(item.values['limit']!))),
      journalDigest(item.record.bytes()),
      areaId,
      planId,
      link != null && areaId == null && planId == null,
      item.record.conflicts.isNotEmpty,
    );
  }
}

extension AppRuleSync on JournalSync {
  List<AppRule> get appRules {
    if (!enabled) return const [];
    return [
      for (final row in _db.select(
        "SELECT * FROM sync_items WHERE scope=? AND kind='appRule' AND removed=0",
        [_scope],
      ))
        _exchange.rule(_exchange._item(row)),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  AppRule? appRule(String id) {
    if (!enabled) return null;
    final item = _exchange._lookup(id);
    return item == null || item.deleted || item.record.kind != 'appRule'
        ? null
        : _exchange.rule(item);
  }

  AppRule saveAppRule({
    String? id,
    required String name,
    required Map<String, Object> settings,
    String? areaId,
    int? planId,
  }) {
    if (!enabled) throw StateError('Sync disabled');
    final key = id ?? SyncChange.uuid();
    _commit(() {
      _exchange._capture();
      final old = _exchange._lookup(key);
      if (id != null &&
          (old == null ||
              old.deleted ||
              old.record.kind != 'appRule' ||
              old.record.conflicts.isNotEmpty)) {
        throw StateError('App rule changed');
      }
      String? link;
      if (planId != null) {
        final plan = _store.latestPlan(planId);
        if (areaId != null ||
            plan == null ||
            plan.areaId == 'love' ||
            plan.areaId == 'cycle') {
          throw _invalidRule;
        }
        link = 'plan:${_exchange.reference('plan', planId.toString())}';
      } else if (areaId != null) {
        if (areaId == 'love' ||
            areaId == 'cycle' ||
            !_store.listAreas().any((a) => a.id == areaId && a.visible)) {
          throw _invalidRule;
        }
        link = 'area:${_exchange.reference('area', areaId)}';
      }
      final values = <String, String?>{
        'name': name.trim(),
        'limit': jsonEncode(_ruleSettings(settings)),
        'link': link,
      };
      final patch = {
        for (final e in values.entries)
          if (old == null || old.values[e.key] != e.value) e.key: e.value,
      };
      if (patch.isEmpty) return;
      final next = (old?.record ?? JournalRecord(key, 'appRule', {})).edit(
        deviceId,
        patch,
      );
      _exchange.applyAppRule(next, false);
      _exchange._save(next, key, values, false);
    });
    _revision.value++;
    return appRule(key)!;
  }

  void deleteAppRule(String id) {
    if (!enabled) throw StateError('Sync disabled');
    _commit(() {
      final old = _exchange._lookup(id);
      if (old == null ||
          old.record.kind != 'appRule' ||
          old.deleted ||
          old.record.conflicts.isNotEmpty) {
        throw StateError('App rule changed');
      }
      final next = old.record.edit(deviceId, const {}, deleted: true);
      _exchange.applyAppRule(next, true);
      _exchange._save(next, id, old.values, true);
    });
    _revision.value++;
  }

  // Local application identifiers never enter a JournalRecord.
  void bindAppRule(String appId, AppRule rule, {bool alertsAllowed = false}) {
    if (appId.isEmpty ||
        rule.conflicted ||
        rule.unavailableLink ||
        appRule(rule.id)?.version != rule.version) {
      throw StateError('App rule changed');
    }
    _db.execute(
      'INSERT OR REPLACE INTO sync_app_bindings(scope,app_id,rule_id,applied,alerts) VALUES(?,?,?,?,?)',
      [_scope, appId, rule.id, rule.version, alertsAllowed ? 1 : 0],
    );
  }

  void unbindAppRule(String appId) {
    if (enabled) {
      _db.execute('DELETE FROM sync_app_bindings WHERE scope=? AND app_id=?', [
        _scope,
        appId,
      ]);
    }
  }

  Row? _binding(String appId) => !enabled
      ? null
      : _db.select(
          'SELECT rule_id,applied,alerts FROM sync_app_bindings WHERE scope=? AND app_id=?',
          [_scope, appId],
        ).firstOrNull;

  AppRule? boundAppRule(String appId) {
    final id = _binding(appId)?['rule_id'] as String?;
    return id == null ? null : appRule(id);
  }

  bool appRuleAlertsAllowed(String appId) => _binding(appId)?['alerts'] == 1;

  bool appRulePending(String appId) {
    final row = _binding(appId);
    return row != null &&
        row['applied'] != appRule(row['rule_id'] as String)?.version;
  }

  List<String> get boundAppIds => !enabled
      ? const []
      : [
          for (final row in _db.select(
            'SELECT app_id FROM sync_app_bindings WHERE scope=?',
            [_scope],
          ))
            row['app_id'] as String,
        ];
}
