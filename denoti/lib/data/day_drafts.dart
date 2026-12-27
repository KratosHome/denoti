part of 'journal_store.dart';

// A draft and its attachment links commit together, including unfinished inputs.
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
    this.attachments = const [],
  });

  final Entry entry;
  final Map<String, AreaEntry> areas;
  final TrackDay tracking;
  final List<DayAttachment> attachments;

  DaySnapshot copyWith({
    Entry? entry,
    Map<String, AreaEntry>? areas,
    TrackDay? tracking,
    List<DayAttachment>? attachments,
  }) => DaySnapshot(
    entry: entry ?? this.entry,
    areas: areas ?? this.areas,
    tracking: tracking ?? this.tracking,
    attachments: attachments ?? this.attachments,
  );

  /// After a successful commit, keep references instead of full recordings.
  DaySnapshot get stored => attachments.any((a) => a._source != null)
      ? copyWith(attachments: [for (final a in attachments) a._metadata])
      : this;

  bool get hasJournalEntry =>
      attachments.isNotEmpty ||
      entry.mood != null ||
      entry.note.trim().isNotEmpty ||
      areas.values.any((area) => !area.isEmpty);

  bool get valid =>
      _validAttachments(attachments) &&
      areas.entries.every(
        (record) =>
            record.value.validDuration(record.key) &&
            record.value.validMetric &&
            record.value.validAnswers,
      );

  /// Date markers reflect only changes to the journal, never private events.
  bool sameJournalAs(DaySnapshot other) =>
      entry == other.entry &&
      attachments.length == other.attachments.length &&
      attachments.every(other.attachments.contains) &&
      areas.length == other.areas.length &&
      areas.entries.every((e) => e.value == other.areas[e.key]);

  bool sameAs(DaySnapshot other) =>
      tracking == other.tracking && sameJournalAs(other);

  /// Only day presence, area notes and marked walks affect goals or reminders.
  bool sameProgressAs(DaySnapshot other) {
    if (hasJournalEntry != other.hasJournalEntry) return false;
    if (identical(areas, other.areas)) return true;
    for (final id in {...areas.keys, ...other.areas.keys}) {
      final before = other.areas[id];
      final after = areas[id];
      if ((before?.note.trim().isNotEmpty ?? false) !=
          (after?.note.trim().isNotEmpty ?? false)) {
        return false;
      }
      if ((before?.walk ?? false) != (after?.walk ?? false) ||
          (after?.walk == true && before?.duration != after?.duration)) {
        return false;
      }
    }
    return true;
  }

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

  factory DaySnapshot._read(
    Row row,
    List<DayAttachment> attachments, {
    bool journalOnly = false,
  }) {
    final values = jsonDecode(row['areas'] as String) as Map<String, dynamic>;
    return DaySnapshot(
      entry: (mood: row['mood'] as int?, note: row['note'] as String),
      areas: {
        for (final e in values.entries)
          e.key: JournalStore._areaEntry(e.value as Map<String, dynamic>),
      },
      tracking: journalOnly ? const TrackDay() : JournalStore._trackDay(row),
      attachments: attachments,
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
  Map<DateTime, DaySnapshot> readDrafts(
    DateTime first,
    DateTime last, {
    bool forEditing = false,
  }) {
    final rows = _db.select(
      'SELECT * FROM day_drafts WHERE day BETWEEN ? AND ? ORDER BY day',
      [JournalStore._key(first), JournalStore._key(last)],
    );
    if (rows.isEmpty) return const {};
    final attachments = _attachmentsBetween(first, last, draft: true);
    // Correcting an unrelated invalid field must not remove a file received
    // since the draft was created, or resurrect a remotely deleted file.
    if (forEditing &&
        _db
            .select("SELECT 1 FROM sqlite_schema WHERE name='sync_draft_media'")
            .isNotEmpty) {
      for (final row in _db.select(
        """
        SELECT r.day,r.kind,r.original_id,a.id,a.duration_ms FROM sync_draft_media r
        LEFT JOIN attachments a ON a.saved_day=r.day AND a.kind=r.kind
        WHERE r.day BETWEEN ? AND ?
      """,
        [JournalStore._key(first), JournalStore._key(last)],
      )) {
        final day = row['day'] as String;
        final kind = AttachmentKind.values.byName(row['kind'] as String);
        final files = attachments[day] ??= [];
        final draft = files.where((a) => a.kind == kind).firstOrNull;
        if (draft?.id != row['original_id']) continue;
        files.remove(draft);
        if (row['id'] case final String id) {
          files.add(DayAttachment._(id, kind, row['duration_ms'] as int));
        }
      }
    }
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): DaySnapshot._read(
          row,
          attachments[row['day']] ?? const [],
        ),
    };
  }

  Map<DateTime, TrackDay> readTrackingDrafts(DateTime first, DateTime last) {
    final rows = _db.select(
      'SELECT day, count, flow, feeling, pain, tired, bloating '
      'FROM day_drafts WHERE day BETWEEN ? AND ? ORDER BY day',
      [JournalStore._key(first), JournalStore._key(last)],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): JournalStore._trackDay(row),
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

  /// Only dates with journal edits belong in the general draft list.
  List<DateTime> olderJournalDraftDates(DateTime before) {
    final limit = JournalStore._key(before);
    final rows = _db.select(
      '''
      SELECT d.day, d.mood, d.note, d.areas,
             e.mood AS saved_mood, e.note AS saved_note
      FROM day_drafts d LEFT JOIN entries e USING (day)
      WHERE d.day < ? ORDER BY d.day DESC
    ''',
      [limit],
    );
    if (rows.isEmpty) return const [];
    final savedAreas = _savedDraftAreas(before: limit);
    final savedFiles = _forDraftDates(draft: false, before: limit);
    final draftFiles = _forDraftDates(draft: true, before: limit);
    final dates = <DateTime>[];
    for (final row in rows) {
      final key = row['day'] as String;
      final draft = DaySnapshot._read(
        row,
        draftFiles[key] ?? const [],
        journalOnly: true,
      );
      final saved = DaySnapshot(
        entry: (
          mood: row['saved_mood'] as int?,
          note: row['saved_note'] as String? ?? '',
        ),
        areas: savedAreas[key] ?? const {},
        attachments: savedFiles[key] ?? const [],
      );
      if (!draft.sameJournalAs(saved)) dates.add(DateTime.parse(key));
    }
    return dates;
  }

  Map<String, Map<String, AreaEntry>> _savedDraftAreas({String? before}) {
    final filter = before == null ? '' : 'WHERE day < ?';
    final saved = <String, Map<String, AreaEntry>>{};
    for (final row in _db.select(
      'SELECT * FROM area_entries WHERE day IN (SELECT day FROM day_drafts $filter)',
      [?before],
    )) {
      final byDay = saved[row['day'] as String] ??= {};
      byDay[row['area_id'] as String] = JournalStore._areaEntry(row);
    }
    return saved;
  }

  void writeDraft(DateTime day, DaySnapshot snapshot) =>
      _transaction(() => _writeDraft(day, snapshot));

  void _writeDraft(DateTime day, DaySnapshot snapshot) {
    if (snapshot.areas.containsKey('cycle')) {
      throw ArgumentError('Cycle details belong in private tracking');
    }
    final key = JournalStore._key(day);
    final tracking = snapshot.tracking;
    _db.execute(
      '''
      INSERT INTO day_drafts(
        day, mood, note, areas, count, flow, feeling, pain, tired, bloating
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(day) DO UPDATE SET
        mood = excluded.mood, note = excluded.note, areas = excluded.areas,
        count = excluded.count, flow = excluded.flow, feeling = excluded.feeling,
        pain = excluded.pain, tired = excluded.tired, bloating = excluded.bloating
      ''',
      [
        key,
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
    _replaceAttachments(key, snapshot.attachments, draft: true);
  }

  void discardDraft(DateTime day) => _db.execute(
    'DELETE FROM day_drafts WHERE day = ?',
    [JournalStore._key(day)],
  );

  /// Releases area entries and attachments, preserving independent private data.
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
    final savedAreas = _savedDraftAreas();
    final savedFiles = _forDraftDates(draft: false);
    final draftFiles = _forDraftDates(draft: true);
    final areas = listAreas();
    final settings = trackerSettings;
    final counter =
        settings.counter &&
        areas.any((area) => area.id == 'love' && area.visible);
    for (final row in rows) {
      final key = row['day'] as String;
      final day = DateTime.parse(key);
      final draft = DaySnapshot._read(row, draftFiles[key] ?? const []);
      final saved = DaySnapshot(
        entry: (
          mood: row['saved_mood'] as int?,
          note: row['saved_note'] as String? ?? '',
        ),
        areas: savedAreas[key] ?? const {},
        attachments: savedFiles[key] ?? const [],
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
        _writeDraft(day, updated);
      }
    }
  }
}
