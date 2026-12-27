part of 'journal_store.dart';

const _invalidNoteChange = FormatException('Invalid note or day change');

DateTime _linkedDate(String value) {
  final day = value.length == 10 ? DateTime.tryParse(value) : null;
  if (day == null || day.year < 1 || JournalStore._key(day) != value) {
    throw _invalidNoteChange;
  }
  return day;
}

String _noteText(String? value) {
  if (value == null || value.contains('\u0000')) throw _invalidNoteChange;
  return value;
}

// Wire order depends on stable references, never a device's row IDs.
String _linkSet(Iterable<Object> links) {
  final sorted = links.map(jsonEncode).toList()..sort();
  return '[${sorted.join(',')}]';
}

List<Object?> _decodeLinks(String? value) {
  if (value == null) throw _invalidNoteChange;
  try {
    final links = jsonDecode(value);
    if (links is! List || jsonEncode(links) != value) {
      throw _invalidNoteChange;
    }
    String? previous;
    for (final link in links) {
      final current = jsonEncode(link);
      if (previous != null && previous.compareTo(current) >= 0) {
        throw _invalidNoteChange;
      }
      previous = current;
    }
    return links;
  } on FormatException {
    // The decoder's original error may contain private text.
    throw _invalidNoteChange;
  }
}

extension _SyncNotes on _ExchangeData {
  Map<String, Map<String, String?>> readNotes() => {
    for (final item in store.notes())
      item.id.toString(): {
        'title': item.title,
        'body': item.body,
        'pinned': item.pinned ? '1' : '0',
        'days': _linkSet(item.links.days.map(JournalStore._key)),
        'areas': _linkSet([
          for (final area in item.links.areas)
            if (area != 'cycle' && area != 'love') reference('area', area),
        ]),
        'tasks': _linkSet([
          for (final link in item.links.tasks)
            [
              reference('plan', link.planId.toString()),
              link.day == null ? null : JournalStore._key(link.day!),
            ],
        ]),
      },
  };

  String applyNote(String? localId, Map<String, String?> fields, bool deleted) {
    final id = localId == null ? null : int.parse(localId);
    final title = _noteText(fields['title']);
    final body = _noteText(fields['body']);
    final pinned = fields['pinned'];
    if (fields.length != 6 ||
        (title.trim().isEmpty && body.trim().isEmpty) ||
        (pinned != '0' && pinned != '1')) {
      throw _invalidNoteChange;
    }

    final days = <String>[];
    for (final day in _decodeLinks(fields['days'])) {
      if (day is! String) throw _invalidNoteChange;
      _linkedDate(day);
      days.add(day);
    }
    final areas = <String>[];
    for (final ref in _decodeLinks(fields['areas'])) {
      if (ref is! String || !(_publicAreas.contains(ref) || isJournalId(ref))) {
        throw _invalidNoteChange;
      }
      // A deleted note may outlive the records it once referenced.
      if (deleted) continue;
      final area = local('area', ref);
      if (area == 'cycle' || area == 'love') throw _invalidNoteChange;
      // A saved link can outlive the visibility of its sphere.
      store._checkNoteArea(area, allowHidden: true);
      areas.add(area);
    }
    final tasks = <(int, String?), String>{};
    var normalized = false;
    for (final pair in _decodeLinks(fields['tasks'])) {
      if (pair case [String ref, String? day]) {
        if (!isJournalId(ref)) throw _invalidNoteChange;
        final date = day == null ? null : _linkedDate(day);
        if (deleted) continue;
        // A note written offline can still point at a removed occurrence.
        // Keep the note and its other links, including completed tasks.
        if (deletedPlan(ref) ||
            date != null && obsoletePlanDay(ref, date, allowDone: true)) {
          normalized = true;
          continue;
        }
        final plan = int.parse(local('plan', ref));
        final validated = store._validatedTaskDay((planId: plan, day: date));
        if (validated != day) normalized = true;
        tasks[(plan, validated)] = ref;
      } else {
        throw _invalidNoteChange;
      }
    }

    if (deleted) {
      if (id != null) db.execute('DELETE FROM notes WHERE id=?', [id]);
      return localId ?? '';
    }
    if (normalized) {
      fields['tasks'] = _linkSet([
        for (final item in tasks.entries) [item.value, item.key.$2],
      ]);
    }
    db.execute(
      '''
      INSERT INTO notes(id,title,body,pinned,updated_at) VALUES(?,?,?,?,?)
      ON CONFLICT(id) DO UPDATE SET title=excluded.title, body=excluded.body, pinned=excluded.pinned,
        updated_at=CASE WHEN notes.title <> excluded.title OR notes.body <> excluded.body
          THEN excluded.updated_at ELSE notes.updated_at END
    ''',
      [
        id,
        title,
        body,
        pinned == '1' ? 1 : 0,
        DateTime.now().microsecondsSinceEpoch,
      ],
    );
    final key = id ?? db.lastInsertRowId;
    if (id != null) {
      db.execute('DELETE FROM note_days WHERE note_id=?', [key]);
      db.execute('DELETE FROM note_tasks WHERE note_id=?', [key]);
      db.execute(
        "DELETE FROM note_areas WHERE note_id=? AND area_id NOT IN ('love','cycle')",
        [key],
      );
    }
    for (final day in days) {
      db.execute('INSERT INTO note_days(note_id,day) VALUES(?,?)', [key, day]);
    }
    for (final area in areas) {
      db.execute('INSERT INTO note_areas(note_id,area_id) VALUES(?,?)', [
        key,
        area,
      ]);
    }
    for (final (plan, day) in tasks.keys) {
      db.execute(
        'INSERT INTO note_tasks(note_id,plan_id,occurrence_day) VALUES(?,?,?)',
        [key, plan, day],
      );
    }
    return key.toString();
  }

  // An entry with only attachments or area details must not disclose a day.
  Map<String, Map<String, String?>> readDays() => {
    for (final row in db.select(
      'SELECT day,mood,note FROM entries ORDER BY day',
    ))
      if (row['mood'] != null || (row['note'] as String).trim().isNotEmpty)
        row['day'] as String: {
          'day': row['day'] as String,
          'mood': row['mood']?.toString(),
          'note': row['note'] as String,
        },
  };

  String applyDay(String? localId, Map<String, String?> fields, bool deleted) {
    final key = _noteText(fields['day']);
    _linkedDate(key);
    final mood = fields['mood'];
    if (fields.length != 3 ||
        !fields.containsKey('mood') ||
        localId != null && localId != key ||
        mood != null && !const {'1', '2', '3', '4', '5'}.contains(mood)) {
      throw _invalidNoteChange;
    }
    final note = _noteText(fields['note']);
    if (deleted && localId == null) return '';
    final nextMood = deleted || mood == null ? null : int.parse(mood);
    // Drafts are full snapshots. Update only fields inherited from the
    // previous saved day so finishing a draft cannot undo a remote choice.
    db.execute(
      '''
      UPDATE day_drafts SET
        mood = CASE WHEN mood IS (SELECT mood FROM entries WHERE day=?1)
                    THEN ?2 ELSE mood END,
        note = CASE WHEN note = COALESCE((SELECT note FROM entries WHERE day=?1), '')
                    THEN ?3 ELSE note END
      WHERE day=?1
      ''',
      [key, nextMood, deleted ? '' : note],
    );
    if (deleted) {
      // Never call deleteDay here. Its cascades also clear local-only data.
      db.execute(
        '''
        DELETE FROM entries WHERE day=?1
          AND NOT EXISTS(SELECT 1 FROM area_entries WHERE day=?1)
          AND NOT EXISTS(SELECT 1 FROM attachments WHERE saved_day=?1)
      ''',
        [key],
      );
      if (db.updatedRows == 0) {
        db.execute("UPDATE entries SET mood=NULL,note='' WHERE day=?", [key]);
      }
      return key;
    }
    store._writeEntry(key, (mood: nextMood, note: note), false);
    return key;
  }
}
