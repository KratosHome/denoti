part of 'journal_store.dart';

const _badPlan = FormatException('Invalid synchronized plan');

DateTime _syncPlanDate(String key) {
  final date = key.length == 10 ? DateTime.tryParse(key) : null;
  if (date == null || date.year < 1 || JournalStore._key(date) != key) {
    throw _badPlan;
  }
  return date;
}

String _syncTitle(String? title) {
  if (title == null ||
      title.isEmpty ||
      title.trim() != title ||
      title.contains('\u0000') ||
      title.characters.length > PlanDraft.maxTitleLength) {
    throw _badPlan;
  }
  return title;
}

int _planNumber(String? raw) {
  final number = raw == null ? null : int.tryParse(raw);
  if (number == null || number.toString() != raw) throw _badPlan;
  return number;
}

List<List<dynamic>> _planRows(String? raw) {
  if (raw == null) throw _badPlan;
  final rows = jsonDecode(raw);
  if (rows is! List || jsonEncode(rows) != raw) throw _badPlan;
  return rows.cast<List<dynamic>>();
}

List<List<dynamic>> _planDayRows(String? raw) {
  final exceptions = _planRows(raw);
  String? lastException;
  for (final row in exceptions) {
    final override = row.length == 7;
    if (!override && row.length != 3) throw _badPlan;
    final key = row[0] as String;
    _syncPlanDate(key);
    if (lastException != null && lastException.compareTo(key) >= 0) {
      throw _badPlan;
    }
    lastException = key;
    final done = row[1] as int, skipped = row[2] as int;
    if (done < 0 ||
        skipped < 0 ||
        done + skipped > 1 ||
        (skipped == 1 && override)) {
      throw _badPlan;
    }
    if (override) {
      _syncTitle(row[3] as String);
      RangeError.checkValueInInterval(row[4] as int, 0, 1439);
      final color = row[6] as int?;
      if (color != null) {
        RangeError.checkValueInInterval(color, 0xff000000, 0xffffffff);
      }
    }
  }
  return exceptions;
}

typedef _PlanDayVersion = ({String json, String fingerprint, String? area});

Map<String, _PlanDayVersion> _planDays(List<List<dynamic>> rows) {
  final result = <String, _PlanDayVersion>{};
  for (final row in rows) {
    final json = jsonEncode(row);
    final fingerprint = row.length == 3
        ? '${row[1]}${row[2]}'
        : journalDigest(utf8.encode(json));
    result[row.first as String] = (
      json: json,
      fingerprint: fingerprint,
      area: row.length == 7 ? row[5] as String? : null,
    );
  }
  return result;
}

Recurrence _syncRule(List<dynamic> row) {
  final mask = row[4] as int;
  if (mask < 0 || mask > 127) throw _badPlan;
  return Recurrence(
    unit: RepeatUnit.values.byName(row[2] as String),
    interval: row[3] as int,
    weekdays: {
      for (var i = 0; i < 7; i++)
        if (mask & (1 << i) != 0) i + 1,
    },
    monthDay: row[5] as int?,
    ordinal: row[6] as int?,
    until: row[7] == null ? null : _syncPlanDate(row[7] as String),
    count: row[8] as int?,
  );
}

const _planBaseLimit = 64 * 1024;

extension _SyncPlans on _ExchangeData {
  // v2 sends only current field revisions. Cache a few previous versions
  // locally so an absent day can be distinguished from a new checkmark.
  void rememberPlanBase(JournalRecord old, JournalRecord next) {
    if (next.deleted) {
      db.execute('DELETE FROM sync_plan_bases WHERE scope=? AND record_id=?', [
        scope,
        old.id,
      ]);
      return;
    }
    if (old.deleted ||
        old.conflicting('deleted') ||
        old.conflicting('exceptions')) {
      return;
    }
    final heads = old.heads['exceptions']!;
    final raw = heads.first.value!;
    if (raw.length > _planBaseLimit ||
        next.heads['exceptions']!.every((v) => v.value == raw)) {
      return;
    }
    final clock = SplayTreeMap<String, int>();
    for (final version in heads) {
      for (final e in version.clock.entries) {
        if (e.value > (clock[e.key] ?? 0)) clock[e.key] = e.value;
      }
    }
    final days = jsonEncode(
      _planDays(_planRows(raw))
          .map((day, row) => MapEntry(day, row.fingerprint)),
    );
    if (days.length > _planBaseLimit) return;
    db.execute('INSERT OR IGNORE INTO sync_plan_bases VALUES(?,?,?,?)', [
      scope,
      old.id,
      jsonEncode(clock),
      days,
    ]);
    db.execute(
      '''
      DELETE FROM sync_plan_bases WHERE rowid IN (
        SELECT rowid FROM sync_plan_bases WHERE scope=? AND record_id=?
        ORDER BY rowid DESC LIMIT -1 OFFSET 8
      )
    ''',
      [scope, old.id],
    );
  }

  SyncVariant previewPlanChoice(SyncConflict conflict, SyncVariant choice) {
    if (!localAllows('plan')) return choice;
    final record = _lookup(conflict.recordId)?.record;
    if (record == null || record.kind != 'plan') return choice;
    final versions = record.heads['exceptions']!;
    if (!conflict._matches(versions)) return choice;
    final winner = versions
        .where((v) => v.id == choice.operationId)
        .firstOrNull;
    if (winner == null) return choice;
    final joined = mergedPlanDays(record, winner: winner);
    if (joined == null) return choice;
    return SyncVariant(
      operationId: choice.operationId,
      deviceId: choice.deviceId,
      value: joined.heads['exceptions']!.single.value,
    );
  }

  JournalRecord? mergedPlanDays(JournalRecord state, {FieldRevision? winner}) {
    if (state.deleted ||
        state.conflicting('deleted') ||
        !state.conflicting('exceptions')) {
      return null;
    }
    try {
      final days = _combineDays(state, winner);
      if (days == null) return null;
      final joined = state.edit(deviceId, {
        'exceptions': days,
      }, resolving: true);
      if (joined.bytes().length > JournalRecord.maxBytes) return null;
      return joined;
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    } on StateError {
      return null;
    } on TypeError {
      return null;
    }
  }

  String? _combineDays(JournalRecord state, FieldRevision? winner) {
    final heads = state.heads['exceptions']!;
    final common = SplayTreeMap<String, int>.from(heads.first.clock);
    for (final version in heads.skip(1)) {
      common.removeWhere((key, _) => !version.clock.containsKey(key));
      common.updateAll((key, value) {
        final other = version.clock[key]!;
        return other < value ? other : value;
      });
    }
    // If two of three branches share a later edit, the common minimum
    // cannot distinguish a subsequent undo from an untouched day.
    final changed = <String>{};
    for (final version in heads) {
      for (final e in version.clock.entries) {
        if (e.value != common[e.key] && !changed.add(e.key)) return null;
      }
    }
    final base = db.select(
      'SELECT days FROM sync_plan_bases WHERE scope=? AND record_id=? AND clock=?',
      [scope, state.id, jsonEncode(common)],
    ).firstOrNull;
    if (base == null) return null;
    final before = jsonDecode(base['days'] as String) as Map<String, dynamic>;
    final branches = <Map<String, _PlanDayVersion>>[];
    var remaining = _planBaseLimit;
    for (final v in heads) {
      final raw = v.value;
      if (raw == null || raw.length > remaining) return null;
      remaining -= utf8.encode(raw).length;
      if (remaining < 0) return null;
      branches.add(_planDays(_planDayRows(raw)));
    }
    final dates = SplayTreeSet<String>.of(branches.expand((b) => b.keys));
    final result = <String>[];
    final selected = winner == null ? null : branches[heads.indexOf(winner)];
    for (final day in dates) {
      final rows = {for (final b in branches) b[day]};
      if (rows.length > 1) {
        rows.removeWhere((row) => row?.fingerprint == before[day]);
      }
      if (rows.length > 1 && winner == null) return null;
      // An explicit choice resolves only the dates changed on both sides.
      final row = rows.length == 1 ? rows.single : selected![day];
      if (row == null) continue;
      if (row.area != null) {
        final area = local('area', row.area!);
        if (area == 'love' || area == 'cycle') return null;
      }
      result.add(row.json);
    }
    return '[${result.join(',')}]';
  }

  // Both optional records use the stable plan ID, never SQLite row numbers.
  // An override can share a date with the start of its series.
  Map<String, JournalFields> readPlanSlots(
    String field,
    String? Function(Row) value,
  ) {
    final result = <String, JournalFields>{};
    for (final row in db.select(
      '''
      SELECT i.record_id,s.slot,s.notify_before,s.area_id
      FROM (
        SELECT plan_id,'start:' || start AS slot,notify_before,area_id FROM plan_schedules
        UNION ALL
        SELECT plan_id,'day:' || day,notify_before,area_id FROM plan_days WHERE title IS NOT NULL
      ) AS s JOIN sync_items i
        ON i.scope=? AND i.kind='plan' AND i.local_id=CAST(s.plan_id AS TEXT)
    ''',
      [scope],
    )) {
      final plan = row['record_id'] as String;
      final slot = row['slot'] as String;
      result['$plan:$slot'] = {'plan': plan, 'slot': slot, field: value(row)};
    }
    return result;
  }

  String? inheritedPlanSlot(
    String kind,
    _StoredItem? old,
    JournalFields patch,
    String child,
    bool Function(JournalFields) enabled,
  ) {
    if (kind != 'plan' || old == null || !patch.containsKey('schedules')) {
      return null;
    }
    final schedules = _planRows(old.values['schedules']);
    final latest = _planRows(patch['schedules']).last.first;
    if (schedules.any((row) => row.first == latest)) return null;
    final previous = schedules.last.first;
    final prefix = '${old.record.id}:start:';
    final id = journalId(owner.profileId, child, '$prefix$previous');
    final prior = _lookup(id);
    if (prior == null || prior.deleted || !enabled(prior.values)) return null;
    return '$prefix$latest';
  }

  Row? _knownPlan(String ref) => db.select(
    "SELECT local_id,removed FROM sync_items WHERE scope=? AND kind='plan' AND record_id=?",
    [scope, ref],
  ).firstOrNull;

  bool deletedPlan(String ref) => _knownPlan(ref)?['removed'] == 1;

  // Unknown parents must retry. Only a known change to the task can
  // invalidate work that was created offline against an older schedule.
  bool obsoletePlanDay(String planRef, DateTime day) {
    final row = _knownPlan(planRef);
    if (row == null) return false;
    if (row['removed'] == 1) return true;
    final id = int.parse(row['local_id'] as String);
    return store._occurrences(day, day, id: id).isEmpty;
  }

  // A standalone task can move while its subtask is queued offline. Bind
  // it to the task itself, reserving a date for a particular repeat.
  DateTime _subtaskDay(String? day, int planId) {
    if (day != null) return _syncPlanDate(day);
    final schedule = store.noteTask((planId: planId, day: null));
    if (schedule == null ||
        schedule.repeating ||
        store.noteTaskIsSeries(planId)) {
      throw _badPlan;
    }
    return schedule.firstDate;
  }

  bool obsoleteSubtask(JournalFields fields) {
    final ref = fields['plan']!;
    final date = fields['day'];
    if (date != null) return obsoletePlanDay(ref, _syncPlanDate(date));
    final row = _knownPlan(ref);
    if (row == null) return false;
    if (row['removed'] == 1) return true;
    final id = int.parse(row['local_id'] as String);
    if (store.noteTaskIsSeries(id)) return true;
    return obsoletePlanDay(ref, _subtaskDay(null, id));
  }

  // Undo also restores the existing work on peers that used to delete it.
  // Reuse the same record IDs, clocks, and category routing as normal edits.
  void queueReopenedWork(_StoredItem plan, JournalFields values) {
    final before = plan.values['exceptions'];
    if (before == values['exceptions'] || before == '[]') return;
    final closed = {
      for (final row in _planRows(values['exceptions']))
        if (row[1] == 1 || row[2] == 1) row.first as String,
    };
    final id = int.parse(plan.local!);
    void queueTimer(String key) {
      final ref = journalId(owner.profileId, 'timer', key);
      if (contains(ref)) _enqueueRecord('timer', ref);
    }

    for (final row in _planRows(before)) {
      final day = row.first as String;
      if (row[1] != 1 ||
          closed.contains(day) ||
          !store._planIsOpen(id, DateTime.parse(day))) {
        continue;
      }
      queueTimer('plan:${plan.record.id}:$day');
      for (final child in db.select(
        '''
        SELECT i.record_id FROM plan_subtasks s JOIN sync_items i
          ON i.scope=? AND i.kind='subtask' AND i.local_id=CAST(s.id AS TEXT)
        WHERE s.plan_id=? AND s.day=? AND i.removed=0
        ''',
        [scope, id, day],
      )) {
        final ref = child['record_id'] as String;
        _enqueueRecord('subtask', ref);
        queueTimer('subtask:$ref');
      }
    }
  }

  // Local work may not have reached the editor that changed the task.
  // Apply the same completion/skip rules as on the originating device.
  void _reconcileRemotePlan(int id, PlanOccurrence? oneOff, PlanDraft latest) {
    if (oneOff != null &&
        oneOff.date != latest.firstDate &&
        store._occurrences(oneOff.date, oneOff.date, id: id).isEmpty) {
      store._reconcilePlanWork(oneOff, latest);
      store._reconcileNoteOccurrences(oneOff, latest);
    }
    final dates = db.select(
      """
      SELECT day FROM work_timers WHERE plan_id=?1
      UNION SELECT day FROM plan_subtasks WHERE plan_id=?1
      UNION SELECT occurrence_day FROM note_tasks WHERE plan_id=?1 AND occurrence_day IS NOT NULL
    """,
      [id],
    );
    final now = DateTime.now();
    for (final row in dates) {
      final key = row['day'] as String;
      final day = DateTime.parse(key);
      final item = store._occurrences(day, day, id: id).singleOrNull;
      if (item?.done == true) store._pausePlanWork(id, key, now);
      if (item == null) {
        store._removePlanWork(id, key);
        db.execute(
          'DELETE FROM note_tasks WHERE plan_id=? AND occurrence_day=?',
          [id, key],
        );
      }
    }
    if (dates.isNotEmpty && !store.noteTaskIsSeries(id)) {
      store._collapseOneOffLinks(id);
    }
  }

  String? _areaRef(Row row) {
    final id = row['area_id'] as String?;
    if (id == null || id == 'love' || id == 'cycle') return null;
    return reference('area', id);
  }

  // A series is one stable entity. The latest title, time, area and color
  // merge separately. Closed segments keep their own historical values.
  Map<String, Map<String, String?>> readPlans() {
    final segments = <String, List<Row>>{};
    final exceptions = <String, List<List<Object?>>>{};
    for (final row in db.select('''
      SELECT s.*${PlanStore._colorColumn(true)} FROM plan_schedules AS s
      ORDER BY s.plan_id,s.start
    ''')) {
      (segments[row['plan_id'].toString()] ??= []).add(row);
    }
    for (final row in db.select('''
      SELECT *${PlanStore._colorColumn(true, single: true)} FROM plan_days
      ORDER BY plan_id,day
    ''')) {
      (exceptions[row['plan_id'].toString()] ??= []).add([
        row['day'],
        row['done'],
        row['skipped'],
        if (row['title'] != null) ...[
          row['title'],
          row['minutes'],
          _areaRef(row),
          row['plan_color'],
        ],
      ]);
    }

    final result = <String, Map<String, String?>>{};
    for (final item in segments.entries) {
      final latest = item.value.last;
      result[item.key] = {
        'title': latest['title'] as String,
        'minutes': latest['minutes'].toString(),
        'color': latest['plan_color']?.toString(),
        'area': _areaRef(latest),
        'schedules': jsonEncode([
          for (final row in item.value)
            [
              row['start'],
              row['through_day'],
              row['repeat_unit'],
              row['repeat_interval'],
              row['weekdays'],
              row['month_day'],
              row['ordinal'],
              row['until_day'],
              row['repeat_count'],
              if (row != latest) ...[
                row['title'],
                row['minutes'],
                _areaRef(row),
                row['plan_color'],
              ],
            ],
        ]),
        'exceptions': jsonEncode(exceptions[item.key] ?? const []),
      };
    }
    return result;
  }

  Map<String, Map<String, String?>> readSubtasks() => {
    for (final row in db.select(
      '''
      SELECT id,plan_id,title,details,CASE WHEN EXISTS (
        SELECT 1 FROM plan_schedules s WHERE s.plan_id=t.plan_id AND s.repeat_unit<>'once'
      ) THEN day END AS day
      FROM plan_subtasks t ORDER BY id
      ''',
    ))
      row['id'].toString(): {
        'plan': reference('plan', row['plan_id'].toString()),
        'day': row['day'] as String?,
        'title': row['title'] as String,
        'details': row['details'] as String,
      },
  };

  String applyPlan(
    String? localId,
    Map<String, String?> fields,
    bool deleted, {
    required bool separateAlerts,
    required bool separateRelationships,
  }) {
    final previousId = localId == null ? null : int.parse(localId);
    if (deleted) {
      if (previousId != null) {
        db.execute('DELETE FROM plans WHERE id=?', [previousId]);
      }
      return localId ?? '';
    }
    final segments = _planRows(fields['schedules']);
    final exceptions = _planDayRows(fields['exceptions']);
    if (fields.length != 6 ||
        segments.isEmpty ||
        !fields.containsKey('area') ||
        !fields.containsKey('color')) {
      throw _badPlan;
    }

    // Replace just the schedule and exception rows, never the parent task.
    // Keep matching offsets until the corresponding alert record arrives.
    PlanOccurrence? oneOff;
    final oldSchedules = <String, Row>{};
    final oldDays = <String, Row>{};
    if (previousId != null) {
      for (final row in db.select(
        'SELECT start,area_id,notify_before,repeat_unit FROM plan_schedules WHERE plan_id=? ORDER BY start',
        [previousId],
      )) {
        oldSchedules[row['start'] as String] = row;
      }
      for (final row in db.select(
        'SELECT day,area_id,notify_before FROM plan_days WHERE plan_id=? AND title IS NOT NULL',
        [previousId],
      )) {
        oldDays[row['day'] as String] = row;
      }
      if (oldSchedules.values.lastOrNull?['repeat_unit'] == 'once') {
        final date = _syncPlanDate(oldSchedules.keys.last);
        oneOff = store._occurrences(date, date, id: previousId).singleOrNull;
      }
      db.execute('DELETE FROM plan_schedules WHERE plan_id=?', [previousId]);
      db.execute('DELETE FROM plan_days WHERE plan_id=?', [previousId]);
    }
    db.execute('INSERT INTO plans(id) VALUES (?) ON CONFLICT(id) DO NOTHING', [
      previousId,
    ]);
    final id = previousId ?? db.lastInsertRowId;

    final relationshipSlots = <String, bool>{};
    String? linkedArea(String? ref, Row? previous, String slot) {
      final linked = previous?['area_id'] == 'love';
      if (separateRelationships && previousId != null) {
        relationshipSlots[slot] = linked && ref == null;
      }
      if (ref == null) return linked ? 'love' : null;
      final area = local('area', ref);
      if (area == 'love' || area == 'cycle') throw _badPlan;
      return area;
    }

    late PlanDraft latest;
    DateTime? previousEnd;
    for (final (index, row) in segments.indexed) {
      final last = index == segments.length - 1;
      if (row.length != (last ? 9 : 13)) throw _badPlan;
      final start = _syncPlanDate(row[0] as String);
      final through = row[1] == null ? null : _syncPlanDate(row[1] as String);
      if (index > 0 && (previousEnd == null || !start.isAfter(previousEnd))) {
        throw _badPlan;
      }
      previousEnd = through;
      final rule = _syncRule(row);
      final previous =
          oldSchedules[row[0]] ??
          (last ? oldSchedules.values.lastOrNull : null);
      final draft = PlanDraft(
        title: _syncTitle(last ? fields['title'] : row[9] as String),
        minutes: last ? _planNumber(fields['minutes']) : row[10] as int,
        areaId: linkedArea(
          last ? fields['area'] : row[11] as String?,
          separateRelationships ? oldSchedules[row[0]] : previous,
          'start:${row[0]}',
        ),
        color: last
            ? (fields['color'] == null ? null : _planNumber(fields['color']))
            : row[12] as int?,
        start: start,
        rule: rule,
        notifyBefore:
            (separateAlerts ? oldSchedules[row[0]] : previous)?['notify_before']
                as int?,
      );
      if (last) latest = draft;
      final lastDay = rule.lastDate(start);
      if ((through != null && through.isBefore(draft.firstDate)) ||
          (lastDay != null && (through == null || through.isAfter(lastDay)))) {
        throw _badPlan;
      }
      store._insertSchedule(id, draft);
      if (through != lastDay) {
        db.execute(
          'UPDATE plan_schedules SET through_day=? WHERE plan_id=? AND start=?',
          [row[1], id, row[0]],
        );
      }
    }

    for (final row in exceptions) {
      final override = row.length == 7;
      final key = row[0] as String;
      final done = row[1] as int, skipped = row[2] as int;
      final old = oldDays[key];
      final color = override ? row[6] as int? : null;
      db.execute(
        '''
        INSERT INTO plan_days(plan_id,day,done,skipped,title,minutes,area_id,notify_before)
        VALUES(?,?,?,?,?,?,?,?)
      ''',
        [
          id,
          key,
          done,
          skipped,
          override ? row[3] as String : null,
          override ? row[4] as int : null,
          override ? linkedArea(row[5] as String?, old, 'day:$key') : null,
          override ? (old?['notify_before']) : null,
        ],
      );
      if (color != null) store._writePlanColor(id, key, color, single: true);
    }
    if (previousId != null) {
      if (separateRelationships) {
        projectRelationshipSlots(reference('plan', '$id'), relationshipSlots);
      }
      // Removing a final one-off exposes older history rather than moving
      // its work backwards onto the preceding segment.
      final moved = oldSchedules.containsKey(JournalStore._key(latest.start))
          ? null
          : oneOff;
      _reconcileRemotePlan(id, moved, latest);
    }
    return id.toString();
  }

  String applySubtask(
    String? localId,
    Map<String, String?> fields,
    bool deleted,
  ) {
    final id = localId == null ? null : int.parse(localId);
    if (deleted) {
      if (id != null) db.execute('DELETE FROM plan_subtasks WHERE id=?', [id]);
      return localId ?? '';
    }
    if (fields.length != 4) throw _badPlan;
    final plan = int.parse(local('plan', fields['plan']!));
    final day = _subtaskDay(fields['day'], plan);
    final title = _syncTitle(fields['title']), details = fields['details']!;
    store._checkSubtask(title, details);
    if (store._occurrences(day, day, id: plan).isEmpty) throw _badPlan;
    db.execute(
      '''
      INSERT INTO plan_subtasks(id,plan_id,day,title,details) VALUES(?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET
        plan_id=excluded.plan_id,day=excluded.day,title=excluded.title,details=excluded.details
    ''',
      [id, plan, JournalStore._key(day), title, details],
    );
    return (id ?? db.lastInsertRowId).toString();
  }
}
