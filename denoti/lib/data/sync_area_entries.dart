part of 'journal_store.dart';

// A draft is a full snapshot. Only fields edited since the previous save
// should override an incoming value, including when the edit is still invalid.
Map<String, AreaEntry> mergeAreaEdits(
  Map<String, AreaEntry> edited,
  Map<String, AreaEntry> saved,
  Map<String, AreaEntry> latest,
) {
  if (identical(edited, saved)) return latest;
  Map<String, AreaEntry>? result;
  for (final id in {...edited.keys, ...saved.keys}) {
    final next = _mergeAreaEdit(edited[id], saved[id], latest[id]);
    if (next == latest[id]) continue;
    result ??= {...latest};
    if (next == null) {
      result.remove(id);
    } else {
      result[id] = next;
    }
  }
  return result ?? latest;
}

AreaEntry? _mergeAreaEdit(
  AreaEntry? edit,
  AreaEntry? saved,
  AreaEntry? latest,
) {
  if (edit == saved || edit == latest) return latest;
  if (saved == latest) return edit;
  // Clearing the last field removes the row from the local snapshot, but
  // other fields might have arrived while the editor was still open.
  final empty = AreaEntry(scale: edit?.scale ?? saved!.scale);
  edit ??= empty;
  final before = saved ?? empty;
  final remote = latest ?? empty;
  final ratingChanged =
      edit.rating != before.rating || edit.scale != before.scale;
  final metricChanged =
      (edit.metric, edit.field, edit.unit) !=
      (before.metric, before.field, before.unit);
  Map<String, AreaAnswer> answers(AreaEntry entry) => {
    for (final answer in entry.answers) answer.field.id: answer,
  };
  final local = answers(edit),
      original = answers(before),
      merged = answers(remote);
  for (final id in {...local.keys, ...original.keys}) {
    if (local[id] == original[id]) continue;
    final change = local[id];
    if (change == null) {
      merged.remove(id);
    } else {
      merged[id] = change;
    }
  }
  final value = remote.copyWith(
    note: edit.note != before.note ? edit.note : remote.note,
    rating: ratingChanged ? edit.rating : remote.rating,
    scale: ratingChanged ? edit.scale : remote.scale,
    duration: edit.duration != before.duration
        ? edit.duration
        : remote.duration,
    walk: edit.walk != before.walk ? edit.walk : remote.walk,
    metric: metricChanged ? edit.metric : remote.metric,
    field: metricChanged ? edit.field : remote.field,
    unit: metricChanged ? edit.unit : remote.unit,
    answers: merged.values.toList(),
  );
  return value.isEmpty ? null : value;
}

// Keep the historical scale with its rating and the legacy units with their
// measurement. Editing the area's description never rewrites history.
JournalFields _entryFields(String ref, String day, AreaEntry entry) => {
  'area': ref,
  'day': day,
  'rating': jsonEncode({'scale': entry.scale.name, 'rating': entry.rating}),
  'note': entry.note,
  'duration': entry.duration?.toString(),
  'walk': entry.walk ? '1' : '0',
  'metric': jsonEncode({
    'metric': entry.metric,
    'field': entry.field,
    'unit': entry.unit,
  }),
  'answers': jsonEncode(entry.answers),
};

AreaEntry _decodeEntry(String id, JournalFields values) {
  try {
    final rating = jsonDecode(values['rating']!) as Map<String, dynamic>;
    final metric = jsonDecode(values['metric']!) as Map<String, dynamic>;
    final entry = AreaEntry(
      scale: AreaScale.values.byName(rating['scale'] as String),
      rating: rating['rating'] as int?,
      note: _noteText(values['note']),
      duration: values['duration'] == null
          ? null
          : int.parse(values['duration']!),
      walk: values['walk'] == '1',
      metric: metric['metric'] as int?,
      field: _noteText(metric['field'] as String),
      unit: _noteText(metric['unit'] as String),
      answers: JournalStore._readList(values['answers'], AreaAnswer.fromJson),
    );
    JournalStore._validate(id, entry);
    final canonical = _entryFields(values['area']!, values['day']!, entry);
    if (canonical.entries.any((e) => values[e.key] != e.value)) {
      throw _badSnapshot;
    }
    return entry;
  } on Object {
    // Decoder exceptions can contain the original journal text.
    throw _badSnapshot;
  }
}

const _entryContent = [
  'note',
  'rating',
  'duration',
  'walk',
  'metric',
  'answers',
];

bool _hasEntryValue(String field, String? value) => switch (field) {
  'note' => value!.trim().isNotEmpty,
  'duration' => value != null,
  'walk' => value == '1',
  'rating' || 'metric' => jsonDecode(value!)[field] != null,
  'answers' => value != '[]',
  _ => false,
};

// Older clients materialize the default fields on every metadata update, even
// when they receive an unfamiliar custom area. An untouched default must not
// compete with a real definition during the first exchange after an upgrade.
String? _definition(
  String id,
  String field,
  String unit,
  List<AreaField>? fields,
) {
  final defaults = Area(id: id, scale: AreaScale.points);
  if (fields != null && defaults.copyWith(fields: fields) == defaults) {
    fields = null;
  }
  if (fields == null && field.isEmpty && unit.isEmpty) return null;
  return jsonEncode({'field': field, 'unit': unit, 'fields': fields});
}

({String field, String unit, String? fields}) _decodeDefinition(
  String id,
  String? raw,
) {
  try {
    final data = jsonDecode(raw!) as Map<String, dynamic>;
    final field = _noteText(data['field'] as String);
    final unit = _noteText(data['unit'] as String);
    final fields = data['fields'] == null
        ? null
        : JournalStore._readList(data['fields'], AreaField.fromJson);
    final ids = <String>{};
    if (fields != null && fields.any((f) => !f.valid || !ids.add(f.id)) ||
        _definition(id, field, unit, fields) != raw) {
      throw _badSnapshot;
    }
    return (
      field: field,
      unit: unit,
      fields: fields == null ? null : jsonEncode(fields),
    );
  } on Object {
    throw _badSnapshot;
  }
}

extension _SyncAreaEntries on _ExchangeData {
  String localEntryArea(String? ref) {
    if (ref == null || !(_publicAreas.contains(ref) || isJournalId(ref))) {
      throw _badSnapshot;
    }
    final id = local('area', ref);
    if (id == 'love' ||
        id == 'cycle' ||
        (_publicAreas.contains(id) && id != ref)) {
      throw _badSnapshot;
    }
    return id;
  }

  String areaFieldsKey(JournalFields values) {
    localEntryArea(values['area']);
    return values['area']!;
  }

  String areaEntryKey(JournalFields values) {
    _linkedDate(values['day']!);
    return '${areaFieldsKey(values)}:${values['day']}';
  }

  // Validate every variant before it can enter sync_items or be forwarded,
  // including alternatives hidden by a local conflict selection.
  void validateAreaChange(JournalRecord incoming) {
    final entry = incoming.kind == 'areaEntry';
    if (incoming.conflicting('area') ||
        (entry && incoming.conflicting('day'))) {
      throw _badSnapshot;
    }
    final values = incoming.values();
    final key = entry ? areaEntryKey(values) : areaFieldsKey(values);
    if (incoming.id != journalId(owner.profileId, incoming.kind, key)) {
      throw _badSnapshot;
    }
    final id = localEntryArea(values['area']);
    if (!entry) {
      for (final version in incoming.heads['fields']!) {
        _decodeDefinition(id, version.value);
      }
      return;
    }
    final value = _decodeEntry(id, values);
    if (value.isEmpty && !incoming.deleted && incoming.conflicts.isEmpty) {
      throw _badSnapshot;
    }
    // All six fields are independently valid. Test alternatives against a
    // tiny baseline rather than repeatedly decoding a large answers array.
    final baseline = _entryFields(
      values['area']!,
      values['day']!,
      const AreaEntry(scale: AreaScale.faces),
    );
    for (final field in _entryContent) {
      for (final variant in incoming.heads[field]!) {
        if (variant.value != values[field]) {
          _decodeEntry(id, {...baseline, field: variant.value});
        }
      }
    }
  }

  bool clearsAreaEntry(JournalFields previous, JournalFields values) =>
      _entryContent.any(
        (field) =>
            previous[field] != values[field] &&
            _hasEntryValue(field, previous[field]) &&
            !_hasEntryValue(field, values[field]),
      );

  void keepAreaEntryContent(JournalRecord state, JournalFields values) {
    if (_entryContent.any((field) => _hasEntryValue(field, values[field]))) {
      return;
    }
    for (final field in _entryContent) {
      if (!state.conflicting(field)) continue;
      for (final variant in state.heads[field]!) {
        if (_hasEntryValue(field, variant.value)) {
          values[field] = variant.value;
          return;
        }
      }
    }
  }

  Map<String, JournalFields> readAreaFields() {
    final result = <String, JournalFields>{};
    for (final row in db.select('''
      SELECT id, field, unit, fields FROM areas
      WHERE id NOT IN ('love','cycle')
        AND (fields IS NOT NULL OR field <> '' OR unit <> '')
    ''')) {
      final id = row['id'] as String;
      final value = _definition(
        id,
        row['field'] as String,
        row['unit'] as String,
        row['fields'] == null
            ? null
            : JournalStore._readList(row['fields'], AreaField.fromJson),
      );
      if (value == null) continue;
      final ref = reference('area', id);
      result[ref] = {'area': ref, 'fields': value};
    }
    return result;
  }

  String applyAreaFields(String? key, JournalFields values, bool removed) {
    final ref = areaFieldsKey(values);
    if (key != null && key != ref) throw _badSnapshot;
    final id = localEntryArea(ref);
    final data = removed ? null : _decodeDefinition(id, values['fields']);
    db.execute('UPDATE areas SET field=?, unit=?, fields=? WHERE id=?', [
      data?.field ?? '',
      data?.unit ?? '',
      data?.fields,
      id,
    ]);
    if (db.updatedRows != 1) throw _badSnapshot;
    return ref;
  }

  Map<String, JournalFields> readAreaEntries() {
    final result = <String, JournalFields>{};
    final refs = <String, String>{};
    for (final row in db.select('''
      SELECT * FROM area_entries WHERE area_id NOT IN ('love','cycle')
    ''')) {
      final id = row['area_id'] as String;
      final ref = refs.putIfAbsent(id, () => reference('area', id));
      final day = row['day'] as String;
      result['$ref:$day'] = _entryFields(
        ref,
        day,
        JournalStore._areaEntry(row),
      );
    }
    return result;
  }

  void removeEmptyEntry(String day) {
    final orphan = db
        .select(
          '''
        SELECT note FROM entries WHERE day=?1 AND mood IS NULL
          AND NOT EXISTS(SELECT 1 FROM area_entries WHERE day=?1)
          AND NOT EXISTS(SELECT 1 FROM attachments WHERE saved_day=?1)
      ''',
          [day],
        )
        .firstOrNull;
    if (orphan != null && (orphan['note'] as String).trim().isEmpty) {
      db.execute('DELETE FROM entries WHERE day=?', [day]);
    }
  }

  void _refreshAreaDraft(String day, String id, AreaEntry? incoming) {
    final row = db.select('SELECT * FROM day_drafts WHERE day=?', [
      day,
    ]).singleOrNull;
    if (row == null) return;
    final prior = db.select(
      'SELECT * FROM area_entries WHERE day=? AND area_id=?',
      [day, id],
    ).singleOrNull;
    final draft = DaySnapshot._read(row, const []);
    final local = draft.areas[id];
    final next = _mergeAreaEdit(
      local,
      prior == null ? null : JournalStore._areaEntry(prior),
      incoming,
    );
    if (next == local) return;
    final areas = {...draft.areas}..remove(id);
    if (next != null) areas[id] = next;
    // The refresh_draft_media trigger resets inherited links on an editor
    // write. This remote patch must retain them until the user edits again.
    final links = db.select(
      'SELECT kind, original_id FROM sync_draft_media WHERE day=?',
      [day],
    );
    db.execute('UPDATE day_drafts SET areas=? WHERE day=?', [
      draft.copyWith(areas: areas)._encodedAreas,
      day,
    ]);
    for (final link in links) {
      db.execute(
        'INSERT INTO sync_draft_media(day,kind,original_id) VALUES(?,?,?)',
        [day, link['kind'], link['original_id']],
      );
    }
  }

  String applyAreaEntry(String? key, JournalFields values, bool removed) {
    final natural = areaEntryKey(values);
    if (key != null && key != natural) throw _badSnapshot;
    final id = localEntryArea(values['area']);
    final day = values['day']!;
    // saveDay replaces the whole day and drops its draft. A remote change
    // owns one (date, area) pair only, even for a hidden or archived area.
    if (removed) {
      _refreshAreaDraft(day, id, null);
      db.execute('DELETE FROM area_entries WHERE day=? AND area_id=?', [
        day,
        id,
      ]);
      if (db.updatedRows == 0) return natural;
      removeEmptyEntry(day);
      return natural;
    }
    final entry = _decodeEntry(id, values);
    if (entry.isEmpty) throw _badSnapshot;
    _refreshAreaDraft(day, id, entry);
    db.execute(
      "INSERT INTO entries(day,note) VALUES(?, '') ON CONFLICT(day) DO NOTHING",
      [day],
    );
    db.execute(
      '''
      INSERT INTO area_entries(day, area_id, scale, rating, note, duration,
        walk, metric, field, unit, answers) VALUES(?,?,?,?,?,?,?,?,?,?,?)
      ON CONFLICT(day,area_id) DO UPDATE SET
        scale=excluded.scale, rating=excluded.rating, note=excluded.note,
        duration=excluded.duration, walk=excluded.walk, metric=excluded.metric,
        field=excluded.field, unit=excluded.unit, answers=excluded.answers
    ''',
      [
        day,
        id,
        entry.scale.name,
        entry.rating,
        entry.note,
        entry.duration,
        entry.walk ? 1 : 0,
        entry.metric,
        entry.field,
        entry.unit,
        jsonEncode(entry.answers),
      ],
    );
    store._awardSavedWeek(_linkedDate(day));
    return natural;
  }
}
