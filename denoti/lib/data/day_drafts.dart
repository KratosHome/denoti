part of 'journal_store.dart';

// A single row is an atomic snapshot, including unfinished numeric inputs.
// Drafts deliberately do not reference entries or participate in statistics.
const _dayDraftSchema = '''
  CREATE TABLE day_drafts (
    day TEXT NOT NULL PRIMARY KEY,
    mood INTEGER CHECK (mood BETWEEN 1 AND 5),
    note TEXT NOT NULL,
    areas TEXT NOT NULL,
    count INTEGER NOT NULL,
    flow INTEGER NOT NULL,
    feeling INTEGER NOT NULL,
    pain INTEGER NOT NULL,
    tired INTEGER NOT NULL,
    bloating INTEGER NOT NULL
  );
''';

final class DaySnapshot {
  const DaySnapshot({
    this.entry = (mood: null, note: ''),
    this.areas = const {},
    this.tracking = const TrackDay(),
  });

  final Entry entry;
  final Map<String, AreaEntry> areas;
  final TrackDay tracking;

  DaySnapshot copyWith({
    Entry? entry,
    Map<String, AreaEntry>? areas,
    TrackDay? tracking,
  }) => DaySnapshot(
    entry: entry ?? this.entry,
    areas: areas ?? this.areas,
    tracking: tracking ?? this.tracking,
  );

  bool get hasJournalEntry =>
      entry.mood != null ||
      entry.note.trim().isNotEmpty ||
      areas.values.any((area) => !area.isEmpty);

  bool get valid => areas.entries.every(
    (record) =>
        record.value.validDuration(record.key) &&
        record.value.validMetric &&
        record.value.validAnswers,
  );

  bool sameAs(DaySnapshot other) =>
      entry == other.entry &&
      tracking == other.tracking &&
      areas.length == other.areas.length &&
      areas.entries.every((e) => e.value == other.areas[e.key]);

  /// Removed inputs and disabled trackers retain their saved history only.
  DaySnapshot reconciled({
    required DaySnapshot saved,
    required List<Area> areas,
    required bool cycle,
    required bool counter,
  }) {
    final active = {for (final area in areas) area.id};
    final restored = {
      for (final e in saved.areas.entries)
        if (!active.contains(e.key)) e.key: e.value,
      for (final e in this.areas.entries)
        if (active.contains(e.key)) e.key: e.value,
    };
    // Hidden fields must not prevent saving other changes.
    for (final area in areas) {
      final id = area.id;
      var value = restored[id];
      if (value == null) continue;
      final original = saved.areas[id];
      if (!area.visible && !value.validDuration(id)) {
        value = value.copyWith(duration: original?.duration);
      }
      if (!area.visible && !value.validMetric) {
        value = value.copyWith(
          metric: original?.metric,
          field: original?.field ?? '',
          unit: original?.unit ?? '',
        );
      }
      if (!value.validAnswers) {
        final editable = {
          if (area.visible)
            for (final f in area.allFields) f.id: f.kind,
        };
        final previous = {
          for (final a in original?.allAnswers ?? const <AreaAnswer>[])
            a.field.id: a,
        };
        final answers = <String, AreaAnswer>{};
        for (final answer in value.answers) {
          final field = answer.field;
          if (answer.valid || editable[field.id] == field.kind) {
            answers[field.id] = answer;
          } else if (previous[field.id] case final savedAnswer?) {
            answers[field.id] = savedAnswer;
          }
        }
        value = value.copyWith(answers: answers.values.toList());
      }
      if (value.isEmpty) {
        restored.remove(id);
      } else {
        restored[id] = value;
      }
    }
    return copyWith(
      areas: restored,
      tracking: (cycle ? tracking : saved.tracking).copyWith(
        count: counter ? tracking.count : saved.tracking.count,
      ),
    );
  }

  factory DaySnapshot._read(Row row) {
    final values = jsonDecode(row['areas'] as String) as Map<String, dynamic>;
    return DaySnapshot(
      entry: (mood: row['mood'] as int?, note: row['note'] as String),
      areas: {
        for (final e in values.entries)
          e.key: JournalStore._areaEntry(e.value as Map<String, dynamic>),
      },
      tracking: JournalStore._trackDay(row),
    );
  }

  String get _encodedAreas => jsonEncode({
    for (final e in areas.entries)
      e.key: {
        'scale': e.value.scale.name,
        'rating': e.value.rating,
        'note': e.value.note,
        'duration': e.value.duration,
        'walk': e.value.walk ? 1 : 0,
        'metric': e.value.metric,
        'field': e.value.field,
        'unit': e.value.unit,
        if (e.value.answers.isNotEmpty) 'answers': e.value.answers,
      },
  });
}

extension DayDraftStore on JournalStore {
  Map<DateTime, DaySnapshot> readDrafts(DateTime first, DateTime last) {
    final rows = _db.select(
      'SELECT * FROM day_drafts WHERE day BETWEEN ? AND ? ORDER BY day',
      [JournalStore._key(first), JournalStore._key(last)],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): DaySnapshot._read(row),
    };
  }

  DaySnapshot? readDraft(DateTime date) =>
      readDrafts(date, date).values.firstOrNull;

  List<DateTime> olderDraftDates(DateTime before) => [
    for (final row in _db.select(
      'SELECT day FROM day_drafts WHERE day < ? ORDER BY day DESC',
      [JournalStore._key(before)],
    ))
      DateTime.parse(row['day'] as String),
  ];

  void writeDraft(DateTime day, DaySnapshot snapshot) {
    final tracking = snapshot.tracking;
    _db.execute(
      '''
      INSERT OR REPLACE INTO day_drafts(
        day, mood, note, areas, count, flow, feeling, pain, tired, bloating
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''',
      [
        JournalStore._key(day),
        snapshot.entry.mood,
        snapshot.entry.note,
        snapshot._encodedAreas,
        tracking.count,
        tracking.flow,
        tracking.feeling,
        tracking.pain ? 1 : 0,
        tracking.tired ? 1 : 0,
        tracking.bloating ? 1 : 0,
      ],
    );
  }

  void discardDraft(DateTime day) => _db.execute(
    'DELETE FROM day_drafts WHERE day = ?',
    [JournalStore._key(day)],
  );

  /// Cascades to area_entries only. Private tracking and periods are independent.
  void deleteDay(DateTime day) {
    _transaction(() {
      discardDraft(day);
      _db.execute('DELETE FROM entries WHERE day = ?', [
        JournalStore._key(day),
      ]);
    });
  }

  // Called in the same transaction as the settings change. Include even old
  // drafts no longer in the editor so restoring an area cannot revive edits.
  void _reconcileStoredDrafts() {
    final rows = _db.select('''
      SELECT d.*, e.mood AS saved_mood, e.note AS saved_note
      FROM day_drafts d LEFT JOIN entries e USING (day)
    ''');
    if (rows.isEmpty) return;
    final savedTracking = {
      for (final row in _db.select(
        'SELECT * FROM tracking WHERE day IN (SELECT day FROM day_drafts)',
      ))
        row['day'] as String: JournalStore._trackDay(row),
    };
    final savedAreas = <String, Map<String, AreaEntry>>{};
    for (final row in _db.select(
      'SELECT * FROM area_entries WHERE day IN (SELECT day FROM day_drafts)',
    )) {
      final byDay = savedAreas[row['day'] as String] ??= {};
      byDay[row['area_id'] as String] = JournalStore._areaEntry(row);
    }
    final areas = listAreas();
    final settings = trackerSettings;
    final counter =
        settings.counter &&
        areas.any((area) => area.id == 'love' && area.visible);
    for (final row in rows) {
      final key = row['day'] as String;
      final day = DateTime.parse(key);
      final draft = DaySnapshot._read(row);
      final saved = DaySnapshot(
        entry: (
          mood: row['saved_mood'] as int?,
          note: row['saved_note'] as String? ?? '',
        ),
        areas: savedAreas[key] ?? const {},
        tracking: savedTracking[key] ?? const TrackDay(),
      );
      final updated = draft.reconciled(
        saved: saved,
        areas: areas,
        cycle: settings.cycle,
        counter: counter,
      );
      if (updated.sameAs(saved)) {
        discardDraft(day);
      } else if (!updated.sameAs(draft)) {
        writeDraft(day, updated);
      }
    }
  }
}
