part of 'journal_store.dart';

const _invalidNoteChange = FormatException('Invalid note or day change');

/// The content and links shown for confirmation, bound to a single conflict.
final class SyncNotePreview {
  SyncNotePreview._(this._source, this._item, this._note, this.field)
    : _generation = _source._generation;

  final _ExchangeData _source;
  final int _generation;
  final _StoredItem _item;
  final JournalNote _note;
  final String field;
  String get title => _note.title;
  String get body => _note.body;
  bool get pinned => _note.pinned;
  bool get hasLocalRelationship => _note.links.areas.contains('love');
  late final Map<String, String> links = Map.unmodifiable({
    for (final key in ['days', 'areas', 'tasks'])
      if (_item.values[key] != '[]') key: _item.values[key]!,
  });

  // Pair simultaneous title/body edits by author, not by the random order
  // of operation IDs. All replicas must keep the same text on the original.
  late final _other = field == 'title' ? 'body' : 'title';
  late final _paired = {
    if (_item.record.conflicting(_other))
      for (final v in _item.record.heads[_other]!) v.device: v.value!,
  };
  late final _heads = [..._item.record.heads[field]!]
    ..sort((a, b) => a.device.compareTo(b.device));
  late final List<({String title, String body})> versions = List.unmodifiable({
    for (final v in _heads)
      (
        title: field == 'title' ? v.value! : _paired[v.device] ?? title,
        body: field == 'body' ? v.value! : _paired[v.device] ?? body,
      ),
  });

  bool get canKeepBoth =>
      versions.length == 2 &&
      versions.every(
        (v) => v.title.trim().isNotEmpty || v.body.trim().isNotEmpty,
      ) &&
      _item.record.conflicts.every((f) => f == field || f == _other) &&
      (_paired.isEmpty ||
          _paired.length == _heads.length &&
              _heads.every((v) => _paired.containsKey(v.device)));
}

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
  if (links.isEmpty) return '[]';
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

// Only a small change set crosses isolates. A missing or stale result always
// falls back to the ordinary transactional comparison, including deletions.
typedef _NoteDelta = ({
  Map<String, JournalFields> notes,
  Map<String, int> editTimes,
  Set<String> ids,
});

Future<_NoteDelta?> _scanNoteArchive(String path, String scope) async {
  try {
    return await Isolate.run(() {
      final db = sqlite3.open(path, mode: OpenMode.readOnly);
      try {
        final editTimes = <String, int>{};
        final notes = _noteProjections(db, scope, editTimes);
        final removed = <String>{};
        for (final row in db.select(
          "SELECT local_id,projection FROM sync_items WHERE scope=? AND kind='note' AND removed=0 AND local_id IS NOT NULL",
          [scope],
        )) {
          final id = row['local_id'] as String;
          final current = notes[id];
          if (current == null) {
            removed.add(id);
          } else if (jsonEncode(current) == row['projection']) {
            notes.remove(id);
            editTimes.remove(id);
          }
        }
        if (notes.length + removed.length > 64) return null;
        return (
          notes: notes,
          editTimes: editTimes,
          ids: {...notes.keys, ...removed},
        );
      } finally {
        db.close();
      }
    }, debugName: 'Denoti note comparison');
  } on Object {
    // A busy reader, unsupported isolate or newly linked, unsynced plan
    // must not prevent a regular sync. Never log database contents.
    return null;
  }
}

// Project stored calendar keys directly. Hydrating editor models here
// would parse every linked day into local time just to format it again.
Map<String, JournalFields> _noteProjections(
  Database db,
  String scope,
  Map<String, int> editTimes,
) {
  final notes = db.select('SELECT id,title,body,pinned,updated_at FROM notes');
  if (notes.isEmpty) return {};

  final days = <int, List<String>>{};
  final areas = <int, List<String>>{};
  final tasks = <int, List<List<String?>>>{};
  final areaRefs = <String, String>{};
  final planRefs = <int, String>{};
  for (final row in db.select('SELECT note_id,day FROM note_days')) {
    (days[row['note_id'] as int] ??= []).add(row['day'] as String);
  }
  for (final row in db.select(
    "SELECT note_id,area_id FROM note_areas WHERE area_id NOT IN ('cycle','love')",
  )) {
    final id = row['area_id'] as String;
    final ref = areaRefs.putIfAbsent(
      id,
      () => _wireReference(db, scope, 'area', id),
    );
    (areas[row['note_id'] as int] ??= []).add(ref);
  }
  // Use the same occurrence/series normalization as the note editor.
  for (final row in db.select('SELECT $_taskLinkColumns FROM note_tasks')) {
    final id = row['plan_id'] as int;
    final ref = planRefs.putIfAbsent(
      id,
      () => _wireReference(db, scope, 'plan', '$id'),
    );
    (tasks[row['note_id'] as int] ??= []).add([
      ref,
      row['linked_day'] as String?,
    ]);
  }

  final result = <String, JournalFields>{};
  for (final row in notes) {
    final id = row['id'] as int;
    // Keep the projection unchanged so upgrading does not resend the archive.
    editTimes['$id'] = row['updated_at'] as int;
    result['$id'] = {
      'title': row['title'] as String,
      'body': row['body'] as String,
      'pinned': row['pinned'] == 1 ? '1' : '0',
      'days': _linkSet(days[id] ?? const []),
      'areas': _linkSet(areas[id] ?? const []),
      'tasks': _linkSet(tasks[id] ?? const []),
    };
  }
  return result;
}

// Vector clocks already selected the content. Only date the visible versions,
// including equal concurrent edits and independently merged title/body edits.
int? _noteEditTime(
  JournalRecord state,
  _StoredItem? old,
  JournalFields fields,
) {
  int? latest;
  var newText = old == null || old.deleted;
  for (final field in const ['title', 'body']) {
    final previous = old?.record.heads[field];
    var dated = false;
    for (final revision in state.heads[field]!) {
      if (revision.value != fields[field]) continue;
      final stamp = revision.noteEditMicros;
      if (stamp == null) continue;
      dated = true;
      if (latest == null || stamp > latest) latest = stamp;
      if (previous == null || !previous.any((v) => v.id == revision.id)) {
        newText = true;
      }
    }
    // An older client changed this field. Never borrow an unrelated time
    // from the other field or roll it back on a later pin/link update.
    if (!dated && old != null && fields[field] != old.values[field]) {
      return null;
    }
  }
  return newText ? latest : null;
}

extension _SyncNotes on _ExchangeData {
  SyncNotePreview? previewNote(SyncConflict conflict) {
    final field = conflict.field;
    if (conflict.kind != 'note' ||
        field != 'title' && field != 'body' ||
        !_consented() ||
        !localAllows('note')) {
      return null;
    }
    final item = _lookup(conflict.recordId);
    if (item == null ||
        item.record.kind != 'note' ||
        item.local == null ||
        item.deleted ||
        !item.record.conflicts.contains(field)) {
      return null;
    }
    final heads = item.record.heads[field]!;
    final variants = {
      for (final v in conflict.variants) (v.operationId, v.deviceId, v.value),
    };
    if (heads.length != conflict.variants.length ||
        heads.any((v) => !variants.contains((v.id, v.device, v.value)))) {
      return null;
    }
    for (final key in ['title', 'body']) {
      if (item.record.heads[key]!.any((v) => v.value == null)) return null;
    }
    final note = store.noteById(int.parse(item.local!));
    if (note == null ||
        note.title != conflict.title ||
        note.title != item.values['title'] ||
        note.body != item.values['body'] ||
        note.pinned != (item.values['pinned'] == '1')) {
      return null;
    }
    // A local edit can precede capture. Never confirm old link destinations.
    try {
      final links = note.links;
      if (item.values['days'] != _linkSet(links.days.map(JournalStore._key)) ||
          item.values['areas'] !=
              _linkSet([
                for (final area in links.areas)
                  if (area != 'love' && area != 'cycle')
                    reference('area', area),
              ]) ||
          item.values['tasks'] !=
              _linkSet([
                for (final task in links.tasks)
                  [
                    reference('plan', task.planId.toString()),
                    task.day == null ? null : JournalStore._key(task.day!),
                  ],
              ])) {
        return null;
      }
    } on StateError {
      // A newly linked task or area has not yet received a sync ID.
      return null;
    }
    return SyncNotePreview._(this, item, note, field);
  }

  Future<void> resolveNote(SyncNotePreview preview, {String? text}) async {
    owner._commit(() {
      if (!identical(preview._source, this) ||
          preview._generation != _generation ||
          !enabled ||
          !_consented() ||
          !localAllows('note')) {
        throw StateError('Sync changed');
      }
      _capture();
      final before = preview._item;
      final current = _lookup(before.record.id);
      final note = store.noteById(preview._note.id);
      if (current == null ||
          current.local != before.local ||
          current.record.encode() != before.record.encode() ||
          note == null ||
          note.title != preview.title ||
          note.body != preview.body ||
          note.pinned != preview.pinned ||
          note.links != preview._note.links) {
        throw StateError('Note changed');
      }
      final JournalFields patch;
      if (text != null) {
        final other = current.values[preview._other]!;
        if (_noteText(text).trim().isEmpty && other.trim().isEmpty) {
          throw _invalidNoteChange;
        }
        patch = {preview.field: text};
      } else {
        if (!preview.canKeepBoth) throw StateError('Ambiguous note versions');
        final [original, copy] = preview.versions;
        patch = {
          if (current.record.conflicting('title')) 'title': original.title,
          if (current.record.conflicting('body')) 'body': original.body,
        };
        // Both devices may independently keep both variants while offline.
        // A shared copy ID also covers delivery of the copy before its source.
        final id = journalId(
          owner.profileId,
          'note',
          jsonEncode([
            'copy',
            current.record.id,
            for (final field in patch.keys)
              for (final v in current.record.heads[field]!) v.id,
          ]),
        );
        final fields = {
          ...current.values,
          'title': copy.title,
          'body': copy.body,
        };
        final existing = _lookup(id);
        if (existing == null) {
          _applyNoteResolution(
            JournalRecord(id, 'note', {}).edit(deviceId, fields),
            null,
          );
          // The copy belongs in the same visible folder, with no duplicate
          // rank. An earlier delivery of its own filing takes precedence.
          db.execute(
            '''
            INSERT INTO note_filings(note_id,folder_id)
            SELECT ?,folder_id FROM note_filings JOIN note_folders ON id=folder_id
            WHERE note_id=? ON CONFLICT(note_id) DO NOTHING
          ''',
            [local('note', id), note.id],
          );
          if (db.updatedRows != 0) _capture(only: const {'noteFiling'});
        } else if (existing.record.kind != 'note' ||
            existing.deleted ||
            existing.record.conflicts.isNotEmpty ||
            fields.entries.any((e) => existing.values[e.key] != e.value)) {
          throw StateError('Copy changed');
        }
        if (preview.hasLocalRelationship) {
          db.execute(
            "INSERT OR IGNORE INTO note_areas(note_id,area_id) VALUES(?, 'love')",
            [local('note', id)],
          );
        }
      }
      final next = current.record.edit(deviceId, patch, resolving: true);
      _applyNoteResolution(next, current);
    });
    // Both notes and their delivery jobs are already durable. The channel
    // prepares and retries them independently of the confirmation dialog.
    _notify();
  }

  void _applyNoteResolution(JournalRecord next, _StoredItem? current) {
    // The outgoing queue cannot deliver oversized rows. Reject both writes
    // together before the transaction commits a local-only resolution.
    if (next.bytes().length > JournalRecord.maxBytes) throw _invalidNoteChange;
    _apply(next, current);
  }

  String applyNote(
    JournalRecord state,
    _StoredItem? old,
    JournalFields fields,
    bool deleted,
  ) {
    final localId = old?.local;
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
    final editedAt = _noteEditTime(state, old, fields);
    db.execute(
      '''
      INSERT INTO notes(id,title,body,pinned,updated_at) VALUES(?1,?2,?3,?4,COALESCE(?5,?6))
      ON CONFLICT(id) DO UPDATE SET title=excluded.title, body=excluded.body, pinned=excluded.pinned,
        updated_at=CASE WHEN ?5 IS NOT NULL OR notes.title <> excluded.title OR notes.body <> excluded.body
          THEN excluded.updated_at ELSE notes.updated_at END
    ''',
      [
        id,
        title,
        body,
        pinned == '1' ? 1 : 0,
        editedAt,
        editedAt == null ? DateTime.now().microsecondsSinceEpoch : null,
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
