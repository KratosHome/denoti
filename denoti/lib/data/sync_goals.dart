part of 'journal_store.dart';

const _firstReward = 'first';

// A goal may change its area over time. Keep the whole history local if
// even one version is private, including its title, stop date and reward.
const _publicGoal = """
  NOT EXISTS (SELECT 1 FROM goal_versions p
    WHERE p.goal_id=g.id AND p.area_id IN ('love','cycle'))
""";

String _goalMonday(String? raw) {
  if (raw == null || _linkedDate(raw).weekday != DateTime.monday) {
    throw _badSnapshot;
  }
  return raw;
}

int _goalNumber(String? raw, int min) {
  final n = int.tryParse(raw ?? '');
  if (n == null || n < min || n > 7 || n.toString() != raw) throw _badSnapshot;
  return n;
}

extension _SyncGoals on _ExchangeData {
  Map<String, JournalFields> readGoals() => {
    for (final row in db.select('''
      SELECT id, stop_monday FROM goals g
      WHERE $_publicGoal AND EXISTS (SELECT 1 FROM goal_versions WHERE goal_id=g.id)
    '''))
      row['id'].toString(): {'stop': row['stop_monday'] as String?},
  };

  Map<String, JournalFields> readGoalVersions() {
    final result = <String, JournalFields>{};
    final refs = <int, String>{};
    for (final row in db.select('''
      SELECT v.goal_id,v.monday,v.name,v.area_id,v.minimum,v.target,v.preferences
      FROM goal_versions v JOIN goals g ON v.goal_id=g.id WHERE $_publicGoal
    ''')) {
      final id = row['goal_id'] as int;
      final goal = refs.putIfAbsent(id, () => reference('goal', '$id'));
      final week = row['monday'] as String;
      final area = reference('area', row['area_id'] as String);
      // Name, area and minimum are a single invariant. An unnamed walking
      // template cannot turn into an unnamed note on another area.
      result['$goal:$week'] = {
        'goal': goal,
        'monday': week,
        'rule': jsonEncode([row['name'], area, row['minimum']]),
        'target': row['target'].toString(),
        'preferences': row['preferences'].toString(),
      };
    }
    return result;
  }

  Map<String, JournalFields> readGoalReward() {
    final reward = store.goalReward;
    if (reward == null || !_isPublicGoal(reward.id)) return {};
    final goal = reference('goal', reward.id.toString());
    return {
      _firstReward: {'award': '${JournalStore._key(reward.monday)}/$goal'},
    };
  }

  bool _isPublicGoal(int id) => db.select(
    'SELECT 1 FROM goals g WHERE g.id=? AND $_publicGoal',
    [id],
  ).isNotEmpty;

  bool privateGoal(String kind, String key, JournalFields values) {
    final id = switch (kind) {
      'goal' => int.parse(key),
      'goalVersion' || 'goalAlert' => _goalId(values['goal']),
      'goalReward' => _goalId(values['award']!.substring(11)),
      _ => throw _badSnapshot,
    };
    return !_isPublicGoal(id);
  }

  int _goalId(String? ref) {
    if (ref == null || !isJournalId(ref)) throw _badSnapshot;
    return int.parse(local('goal', ref));
  }

  (int, String) _reward(String? raw) {
    if (raw == null || raw.length != 47 || raw[10] != '/') throw _badSnapshot;
    final week = _goalMonday(raw.substring(0, 10));
    final id = _goalId(raw.substring(11));
    if (db.select(
      'SELECT 1 FROM goal_versions WHERE goal_id=? AND monday<=? LIMIT 1',
      [id, week],
    ).isEmpty) {
      throw _badSnapshot;
    }
    return (id, week);
  }

  GoalRule _decodeGoalRule(String? raw) {
    final parts = jsonDecode(raw!) as List;
    if (parts.length != 3 || jsonEncode(parts) != raw) throw _badSnapshot;
    final rule = GoalRule(
      name: parts[0] as String,
      areaId: localEntryArea(parts[1] as String),
      minimum: parts[2] as int,
      target: 1,
    );
    rule._validate();
    if (rule.name.trim() != rule.name) throw _badSnapshot;
    return rule;
  }

  void validateGoalChange(JournalRecord state) {
    try {
      if (state.heads['deleted']!.any((v) => v.value != '0')) {
        throw _badSnapshot;
      }
      final values = state.values();
      switch (state.kind) {
        case 'goal':
          for (final v in state.heads['stop']!) {
            if (v.value != null) _goalMonday(v.value);
          }
        case 'goalVersion':
          if (state.conflicting('goal') || state.conflicting('monday')) {
            throw _badSnapshot;
          }
          _goalId(values['goal']);
          final week = _goalMonday(values['monday']);
          if (state.id !=
              journalId(
                owner.profileId,
                state.kind,
                '${values["goal"]}:$week',
              )) {
            throw _badSnapshot;
          }
          for (final v in state.heads['rule']!) {
            _decodeGoalRule(v.value);
          }
          for (final v in state.heads['target']!) {
            _goalNumber(v.value, 1);
          }
          for (final v in state.heads['preferences']!) {
            _goalNumber(v.value, 0);
          }
        case 'goalReward':
          if (state.id !=
              journalId(owner.profileId, state.kind, _firstReward)) {
            throw _badSnapshot;
          }
          for (final v in state.heads['award']!) {
            _reward(v.value);
          }
      }
    } on Object {
      // Do not expose a title or invalid payload through decoder errors.
      throw _badSnapshot;
    }
  }

  String applyGoal(String? key, JournalFields values) {
    final id = key == null ? store._newGoal() : int.parse(key);
    if (_isPublicGoal(id)) {
      db.execute('UPDATE goals SET stop_monday=? WHERE id=?', [
        values['stop'],
        id,
      ]);
    }
    return '$id';
  }

  String applyGoalVersion(
    String? key,
    JournalFields values, {
    required bool separateAlerts,
  }) {
    final id = _goalId(values['goal']);
    final week = values['monday']!;
    final natural = '${values["goal"]}:$week';
    if (key != null && natural != key) throw _badSnapshot;
    if (!_isPublicGoal(id)) return natural;
    final rule = _decodeGoalRule(values['rule']);
    final mask = _goalNumber(values['preferences'], 0);
    // Legacy peers have no alert record. Only inherit their schedule
    // across weeks. The sound always follows this device's preference.
    final local = db
        .select(
          '''
      SELECT monday,weekdays,reminder_minutes,sound FROM goal_versions
      WHERE goal_id=? AND monday<=? ORDER BY monday DESC LIMIT 1
    ''',
          [id, week],
        )
        .firstOrNull;
    final schedule = !separateAlerts || local?['monday'] == week ? local : null;
    store._writeGoalVersion(
      id,
      week,
      GoalRule(
        name: rule.name,
        areaId: rule.areaId,
        minimum: rule.minimum,
        target: _goalNumber(values['target'], 1),
        preferences: {
          for (final (bit, key) in GoalRule.preferenceKeys.indexed)
            if (mask & (1 << bit) != 0) key,
        },
        weekdays: schedule?['weekdays'] as int? ?? 0,
        reminderMinutes: schedule?['reminder_minutes'] as int? ?? 1260,
        sound: local?['sound'] as String?,
      ),
    );
    // Newest weeks are sent first. This bounds each earlier rule by the
    // following one before it can award a week of existing entries.
    store._awardExistingProgress(id: id, since: week);
    return natural;
  }

  String applyGoalReward(JournalFields values) {
    final (id, week) = _reward(values['award']);
    final current = store.goalReward;
    if (_isPublicGoal(id) && (current == null || _isPublicGoal(current.id))) {
      db.execute(
        '''
        INSERT INTO goal_rewards(id,goal_id,monday) VALUES(1,?,?)
        ON CONFLICT(id) DO UPDATE SET goal_id=excluded.goal_id,monday=excluded.monday
      ''',
        [id, week],
      );
    }
    return _firstReward;
  }

  String goalTitle(_StoredItem item) {
    if (item.record.kind == 'goalVersion') {
      final rule = _decodeGoalRule(item.values['rule']);
      return '${rule.name} · ${item.values["monday"]}';
    }
    return db
                .select(
                  '''
      SELECT v.name FROM goal_versions v JOIN goals g ON g.id=v.goal_id
      WHERE g.id=? AND $_publicGoal ORDER BY v.monday DESC LIMIT 1
    ''',
                  [item.local],
                )
                .firstOrNull?['name']
            as String? ??
        '';
  }
}
