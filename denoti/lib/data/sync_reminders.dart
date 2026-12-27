part of 'journal_store.dart';

const _journalReminderKey = 'journal';

int _alertNumber(String? value, int min, int max) {
  final n = _planNumber(value);
  if (n < min || n > max) throw _badSnapshot;
  return n;
}

List<dynamic> _alertTuple(String? raw, int length) {
  final parts = jsonDecode(raw!) as List;
  if (parts.length != length || jsonEncode(parts) != raw) throw _badSnapshot;
  return parts;
}

(bool, int) _customTime(String? raw) {
  final parts = _alertTuple(raw, 2);
  final minutes = parts[1] as int;
  if (minutes < 0 || minutes > 1439) throw _badSnapshot;
  return (parts[0] as bool, minutes);
}

(int, int) _goalTime(String? raw) {
  final parts = _alertTuple(raw, 2);
  final mask = parts[0] as int;
  final minutes = parts[1] as int;
  if (mask < 0 || mask > 127 || minutes < 0 || minutes > 1439) {
    throw _badSnapshot;
  }
  return (mask, minutes);
}

String _reminderSchedule(ReminderDraft draft) => jsonEncode([
  JournalStore._key(draft.start),
  draft.times,
  ..._ruleValues(draft.rule),
]);

// Anchor, times and recurrence form a single validated schedule. Mixing
// halves of two valid offline edits could leave no valid occurrence.
ReminderDraft _decodeReminder(
  String? raw, {
  String title = '',
  String? area,
  String? sound,
}) {
  final parts = _alertTuple(raw, 9);
  final draft = ReminderDraft(
    title: title,
    areaId: area,
    sound: sound,
    start: _syncPlanDate(parts[0] as String),
    times: (parts[1] as List).cast<int>(),
    rule: _syncRule(parts),
  );
  if (_reminderSchedule(draft) != raw) throw _badSnapshot;
  return draft;
}

String _planAlertKey(JournalFields fields) {
  final plan = fields['plan']!;
  final slot = fields['slot']!;
  if (!isJournalId(plan) ||
      !(slot.startsWith('start:') || slot.startsWith('day:'))) {
    throw _badSnapshot;
  }
  _syncPlanDate(slot.substring(slot.indexOf(':') + 1));
  return '$plan:$slot';
}

extension _SyncReminders on _ExchangeData {
  // Older peers carry the last alert into a moved task or the next goal
  // week. Only a local parent edit can turn that inheritance into a mute.
  String? inheritedAlertSlot(
    String kind,
    _StoredItem? old,
    JournalFields patch,
  ) {
    if (kind == 'plan' && old != null && patch.containsKey('schedules')) {
      final schedules = _planRows(old.values['schedules']);
      final latest = _planRows(patch['schedules']).last.first;
      if (schedules.any((row) => row.first == latest)) return null;
      final previous = schedules.last.first;
      final prefix = '${old.record.id}:start:';
      final id = journalId(owner.profileId, 'planAlert', '$prefix$previous');
      final alert = _lookup(id);
      if (alert != null && !alert.deleted && alert.values['offset'] != null) {
        return '$prefix$latest';
      }
    } else if (kind == 'goalVersion' && old == null) {
      final goal = patch['goal'];
      final week = patch['monday'];
      final previous = db
          .select(
            '''
        SELECT weekdays FROM goal_versions
        WHERE goal_id=? AND monday<? ORDER BY monday DESC LIMIT 1
        ''',
            [_goalId(goal), week],
          )
          .firstOrNull;
      if (previous != null && previous['weekdays'] != 0) return '$goal:$week';
    }
    return null;
  }

  Map<String, JournalFields> readJournalReminder() {
    // An untouched device must not override a configured journal.
    if (db.select('SELECT 1 FROM journal_reminder').isEmpty) return {};
    final value = store.journalReminder;
    return {
      _journalReminderKey: {
        'morning': value.morning ? '1' : '0',
        'noon': value.noon ? '1' : '0',
        'evening': value.evening ? '1' : '0',
        'customTime': jsonEncode([value.custom, value.customMinutes]),
        'weekdays': value.weekdays.toString(),
        'skipSaved': value.skipSaved ? '1' : '0',
      },
    };
  }

  Map<String, JournalFields> readReminders() => {
    for (final item in store.reminders())
      if (item.draft.areaId != 'love' && item.draft.areaId != 'cycle')
        item.id.toString(): {
          'title': item.draft.title,
          'area': item.draft.areaId == null
              ? null
              : reference('area', item.draft.areaId!),
          'schedule': _reminderSchedule(item.draft),
          'paused': item.paused ? '1' : '0',
        },
  };

  // A single occurrence can mute a series. Address its override separately
  // even when its date coincides with the start of the series.
  Map<String, JournalFields> readPlanAlerts() {
    final result = <String, JournalFields>{};
    for (final row in db.select(
      '''
      SELECT i.record_id, alerts.slot, alerts.notify_before
      FROM (
        SELECT plan_id,'start:' || start AS slot,notify_before FROM plan_schedules
        UNION ALL
        SELECT plan_id,'day:' || day,notify_before FROM plan_days WHERE title IS NOT NULL
      ) AS alerts JOIN sync_items i
        ON i.scope=? AND i.kind='plan' AND i.local_id=CAST(alerts.plan_id AS TEXT)
    ''',
      [scope],
    )) {
      final plan = row['record_id'] as String;
      final slot = row['slot'] as String;
      result['$plan:$slot'] = {
        'plan': plan,
        'slot': slot,
        'offset': row['notify_before']?.toString(),
      };
    }
    return result;
  }

  Map<String, JournalFields> readGoalAlerts() {
    final result = <String, JournalFields>{};
    for (final row in db.select(
      '''
      SELECT i.record_id,v.monday,v.weekdays,v.reminder_minutes
      FROM goal_versions v JOIN goals g ON v.goal_id=g.id
      JOIN sync_items i ON i.scope=? AND i.kind='goal' AND i.local_id=CAST(g.id AS TEXT)
      WHERE $_publicGoal
    ''',
      [scope],
    )) {
      final goal = row['record_id'] as String;
      final week = row['monday'] as String;
      result['$goal:$week'] = {
        'goal': goal,
        'monday': week,
        'goalTime': jsonEncode([row['weekdays'], row['reminder_minutes']]),
      };
    }
    return result;
  }

  void validateReminderChange(JournalRecord state) {
    try {
      final fields = state.values();
      for (final key in const ['plan', 'slot', 'goal', 'monday']) {
        if (fields.containsKey(key) && state.conflicting(key)) {
          throw _badSnapshot;
        }
      }
      if ((state.kind == 'journalReminder' || state.kind == 'goalAlert') &&
          state.heads['deleted']!.any((v) => v.value != '0')) {
        throw _badSnapshot;
      }
      if (state.kind == 'goalAlert') {
        _goalId(fields['goal']);
        _goalMonday(fields['monday']);
      }
      if (state.kind == 'planAlert') _planAlertKey(fields);
      // Validate every alternative before persisting even an unresolved
      // conflict, so a later user choice cannot apply a malformed version.
      for (final entry in state.heads.entries) {
        for (final revision in entry.value) {
          final value = revision.value;
          switch (entry.key) {
            case 'title':
              // Older journals allow titles longer than today's editor.
              // Mirror the store constraints without truncating their text.
              if (value == null ||
                  value.isEmpty ||
                  value.trim() != value ||
                  value.contains('\u0000')) {
                throw _badSnapshot;
              }
            case 'area':
              if (value != null) localEntryArea(value);
            case 'schedule':
              if (state.kind == 'alarm') {
                _decodeAlarm(value);
              } else {
                _decodeReminder(value);
              }
            case 'ringOn':
              if (value == null || !isJournalId(value)) throw _badSnapshot;
            case 'morning' ||
                'noon' ||
                'evening' ||
                'skipSaved' ||
                'paused' ||
                'snooze':
              _alertNumber(value, 0, 1);
            case 'weekdays':
              _alertNumber(value, 1, 127);
            case 'customTime':
              _customTime(value);
            case 'offset':
              if (value != null &&
                  !PlanDraft.notificationOffsets.contains(_planNumber(value))) {
                throw _badSnapshot;
              }
            case 'goalTime':
              _goalTime(value);
          }
        }
      }
    } on Object {
      throw _badSnapshot;
    }
  }

  String applyJournalReminder(JournalFields values) {
    final (custom, minutes) = _customTime(values['customTime']);
    store._writeJournalReminder(
      JournalReminder(
        morning: values['morning'] == '1',
        noon: values['noon'] == '1',
        evening: values['evening'] == '1',
        custom: custom,
        customMinutes: minutes,
        weekdays: int.parse(values['weekdays']!),
        skipSaved: values['skipSaved'] == '1',
      ),
    );
    return _journalReminderKey;
  }

  String applyReminder(String? key, JournalFields values, bool removed) {
    final current = key == null ? null : store.reminderById(int.parse(key));
    if (removed) {
      if (current != null) store.removeReminder(current.id);
      return key ?? '';
    }
    final draft = _decodeReminder(
      values['schedule'],
      title: values['title']!,
      area: values['area'] == null ? null : localEntryArea(values['area']),
      sound: current?.draft.sound,
    );
    // A synchronized reference may be hidden or archived on this device.
    final id = current?.id ?? store._insertReminder(draft);
    if (current != null) store._replaceReminder(id, draft);
    store.pauseReminder(id, values['paused'] == '1');
    return '$id';
  }

  bool writePlanAlert(JournalFields values, bool removed) {
    final ref = values['plan']!;
    if (deletedPlan(ref)) return false;
    final plan = local('plan', ref);
    final slot = values['slot']!;
    final day = slot.substring(slot.indexOf(':') + 1);
    final offset = values['offset'];
    db.execute(
      slot.startsWith('day:')
          ? 'UPDATE plan_days SET notify_before=? WHERE plan_id=? AND day=? AND title IS NOT NULL'
          : 'UPDATE plan_schedules SET notify_before=? WHERE plan_id=? AND start=?',
      [removed || offset == null ? null : int.parse(offset), plan, day],
    );
    return db.updatedRows != 0;
  }

  String applyGoalAlert(JournalFields values) {
    final id = _goalId(values['goal']);
    final week = values['monday']!;
    final (days, minutes) = _goalTime(values['goalTime']);
    if (_isPublicGoal(id)) {
      db.execute(
        '''
        UPDATE goal_versions SET weekdays=?,reminder_minutes=?
        WHERE goal_id=? AND monday=?
      ''',
        [days, minutes, id, week],
      );
      if (db.updatedRows == 0) throw _badSnapshot;
    }
    return '${values["goal"]}:$week';
  }

  String alertTitle(_StoredItem item) {
    final values = item.values;
    if (item.record.kind == 'planAlert') {
      final title = referenceTitle('plan', values['plan']!) ?? '';
      return '$title · ${values["slot"]!.split(":").last}';
    }
    final name =
        db
            .select(
              '''
      SELECT v.name FROM goal_versions v JOIN goals g ON g.id=v.goal_id
      WHERE g.id=? AND v.monday=? AND $_publicGoal
    ''',
              [_goalId(values['goal']), values['monday']],
            )
            .firstOrNull?['name'] ??
        '';
    return '$name · ${values["monday"]}';
  }
}
