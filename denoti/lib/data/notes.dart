part of 'journal_store.dart';

// A linked calendar date doesn't require (or create) a journal entry.
const _noteSchema = '''
  CREATE TABLE notes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    pinned INTEGER NOT NULL DEFAULT 0 CHECK (pinned IN (0, 1)),
    updated_at INTEGER NOT NULL,
    CHECK (length(title) > 0 OR length(body) > 0)
  );
  CREATE INDEX notes_recent ON notes(pinned DESC, updated_at DESC, id DESC);
  CREATE TABLE note_days (
    note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
    day TEXT NOT NULL,
    PRIMARY KEY (note_id, day)
  );
  CREATE INDEX notes_by_day ON note_days(day, note_id);
  CREATE TABLE note_areas (
    note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
    area_id TEXT NOT NULL REFERENCES areas(id) ON DELETE CASCADE
      CHECK (area_id <> 'cycle'),
    PRIMARY KEY (note_id, area_id)
  );
  CREATE INDEX notes_by_area ON note_areas(area_id, note_id);
  CREATE TABLE note_tasks (
    note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
    plan_id INTEGER NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
    occurrence_day TEXT
  );
  CREATE UNIQUE INDEX note_series ON note_tasks(note_id, plan_id)
    WHERE occurrence_day IS NULL;
  CREATE UNIQUE INDEX note_occurrences ON note_tasks(note_id, plan_id, occurrence_day)
    WHERE occurrence_day IS NOT NULL;
  CREATE INDEX notes_by_task ON note_tasks(plan_id, occurrence_day, note_id);
''';

/// A null day follows the whole series or an individual non-repeating task.
typedef NoteTaskLink = ({int planId, DateTime? day});

typedef NoteAreaSummary = ({bool active, int forDay, int total});
typedef NoteTaskSummary = ({int occurrence, int series});

// Earlier builds could leave a dated link when a series became a standalone
// task. Resolve it as a single scope on read, without writing during startup.
const _taskLinkColumns = '''
  DISTINCT note_id, plan_id, CASE WHEN occurrence_day IS NOT NULL AND EXISTS (
    SELECT 1 FROM plan_schedules AS h
    WHERE h.plan_id = note_tasks.plan_id AND h.repeat_unit <> 'once'
  ) THEN occurrence_day END AS linked_day
''';

final class NoteLinks {
  const NoteLinks({
    this._days = const [],
    this._areas = const [],
    this._tasks = const [],
  });

  final List<DateTime> _days;
  final List<String> _areas;
  final List<NoteTaskLink> _tasks;
  List<DateTime> get days => UnmodifiableListView(_days);
  List<String> get areas => UnmodifiableListView(_areas);
  List<NoteTaskLink> get tasks => UnmodifiableListView(_tasks);
  bool get isEmpty => _days.isEmpty && _areas.isEmpty && _tasks.isEmpty;
  bool get isNotEmpty => !isEmpty;

  static bool _same<T>(List<T> a, List<T> b) =>
      a.length == b.length && a.indexed.every((e) => e.$2 == b[e.$1]);

  @override
  bool operator ==(Object other) =>
      other is NoteLinks &&
      _same(_days, other._days) &&
      _same(_areas, other._areas) &&
      _same(_tasks, other._tasks);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(_days),
    Object.hashAll(_areas),
    Object.hashAll(_tasks),
  );
}

final class JournalNote {
  JournalNote({
    required this.id,
    required this.title,
    required this.body,
    required this.pinned,
    required this.updatedAt,
    required this.links,
  });

  final int id;
  final String title;
  final String body;
  final bool pinned;
  final DateTime updatedAt;
  final NoteLinks links;

  static final _lineBreak = RegExp(r'[\r\n]');

  // Cache only searchable text and counts, not a token tree per saved note.
  late final _summary = _summarize();
  ({String text, int done, int total}) _summarize() {
    final doc = NoteMarkdown.parse(body);
    return (text: doc.plain.trim(), done: doc.done, total: doc.total);
  }

  String get _plain => _summary.text;
  int get checklistDone => _summary.done;
  int get checklistTotal => _summary.total;

  // Keep raw getters for round trips. List rows summarize readable content.
  String get cardTitle {
    if (title.trim().isNotEmpty || _plain.isEmpty) return displayTitle;
    final end = _plain.indexOf(_lineBreak);
    return (end < 0 ? _plain : _plain.substring(0, end)).trimRight();
  }

  String get cardPreview {
    if (title.trim().isNotEmpty) return _plain;
    final end = _plain.indexOf(_lineBreak);
    return end < 0 ? '' : _plain.substring(end).trimLeft();
  }

  // SQLite's built-in NOCASE folds ASCII only. Filter the cached collection
  // in Dart to support Unicode without storing a second copy of the Markdown.
  bool matchesQuery(String query) {
    final text = query.trim().toLowerCase();
    return text.isEmpty ||
        title.toLowerCase().contains(text) ||
        body.toLowerCase().contains(text) ||
        _plain.toLowerCase().contains(text);
  }

  String get displayTitle {
    if (title.trim().isNotEmpty) return title.trim();
    final text = body.trimLeft();
    final end = text.indexOf(_lineBreak);
    return (end < 0 ? text : text.substring(0, end)).trimRight();
  }

  String get preview {
    if (title.trim().isNotEmpty) return body.trim();
    final text = body.trimLeft();
    final end = text.indexOf(_lineBreak);
    return end < 0 ? '' : text.substring(end).trim();
  }
}

extension NoteStore on JournalStore {
  JournalNote? noteById(int id) => _readNotes(id: id).singleOrNull;

  List<JournalNote> notes({
    String query = '',
    DateTime? day,
    String? areaId,
    NoteTaskLink? task,
  }) {
    final collection = _readNotes(day: day, areaId: areaId, task: task);
    return query.isEmpty
        ? collection
        : collection.where((note) => note.matchesQuery(query)).toList();
  }

  // Only explicit links can open the calendar beyond today's date.
  DateTime? get lastNoteDay {
    final day = _db
        .select('SELECT MAX(day) AS day FROM note_days')
        .single['day'];
    return day == null ? null : DateTime.parse(day as String);
  }

  Map<DateTime, int> noteCountsBetween(
    DateTime first,
    DateTime last, {
    DateTime? through,
  }) {
    final today = through ?? DateTime.now();
    final end = dayDistance(today, last) > 0 ? today : last;
    final rows = _db.select(
      '''
      SELECT day, COUNT(*) AS total FROM (
        SELECT day FROM note_days WHERE day BETWEEN ?1 AND ?2
        UNION ALL SELECT day FROM ($_dayTexts) WHERE day BETWEEN ?1 AND ?3
        UNION ALL SELECT day FROM ($_areaTexts) WHERE day BETWEEN ?1 AND ?3
      ) GROUP BY day ORDER BY day
      ''',
      [
        JournalStore._key(first),
        JournalStore._key(last),
        JournalStore._key(end),
      ],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): row['total'] as int,
    };
  }

  Map<String, int> noteCountsByArea() {
    final rows = _db.select(
      '''
      SELECT area_id, COUNT(*) AS total FROM (
        SELECT area_id FROM note_areas
        UNION ALL SELECT area_id FROM ($_areaTexts) WHERE day <= ?
      ) GROUP BY area_id
    ''',
      [JournalStore._key(DateTime.now())],
    );
    return {
      for (final row in rows) row['area_id'] as String: row['total'] as int,
    };
  }

  NoteAreaSummary noteAreaSummary(String areaId, DateTime day) {
    final row = _db
        .select(
          '''
      WITH matches AS (
        SELECT d.day FROM note_areas n
        LEFT JOIN note_days d ON d.note_id = n.note_id AND d.day = ?2
        WHERE n.area_id = ?1
        UNION ALL SELECT day FROM ($_areaTexts) WHERE area_id = ?1 AND day <= ?3
      )
      SELECT visible = 1 AND removed = 0 AS active,
             (SELECT COUNT(*) FROM matches) AS total,
             (SELECT COUNT(*) FROM matches WHERE day = ?2) AS for_day
      FROM areas WHERE id = ?1 AND id <> 'cycle'
      ''',
          [areaId, JournalStore._key(day), JournalStore._key(DateTime.now())],
        )
        .singleOrNull;
    if (row == null) return (active: false, forDay: 0, total: 0);
    return (
      active: row['active'] == 1,
      forDay: row['for_day'] as int,
      total: row['total'] as int,
    );
  }

  /// A note linked to both this date and the entire series gets one badge.
  Map<int, int> noteCountsForTasks(DateTime day) {
    final rows = _db.select(
      '''
      SELECT s.*, COUNT(DISTINCT n.note_id) AS total
      FROM plan_schedules AS s
      JOIN note_tasks AS n ON n.plan_id = s.plan_id
        AND (n.occurrence_day IS NULL OR n.occurrence_day = ?1)
      WHERE s.start <= ?1 AND (s.through_day IS NULL OR s.through_day >= ?1)
        AND NOT EXISTS (
          SELECT 1 FROM plan_days AS d
          WHERE d.plan_id = s.plan_id AND d.day = ?1 AND d.skipped = 1
        )
      GROUP BY s.plan_id, s.start
    ''',
      [JournalStore._key(day)],
    );
    return {
      for (final row in rows)
        if (_readRule(row).matches(DateTime.parse(row['start'] as String), day))
          row['plan_id'] as int: row['total'] as int,
    };
  }

  NoteTaskSummary noteTaskSummary(int planId, DateTime day) {
    if (!noteTaskIsSeries(planId)) {
      final row = _db.select(
        'SELECT COUNT(DISTINCT note_id) AS total FROM note_tasks WHERE plan_id = ?',
        [planId],
      ).single;
      return (occurrence: 0, series: row['total'] as int);
    }
    final row = _db
        .select(
          '''
      SELECT COUNT(occurrence_day) AS occurrence,
        COUNT(*) - COUNT(occurrence_day) AS series
      FROM note_tasks WHERE plan_id = ?
        AND (occurrence_day IS NULL OR occurrence_day = ?)
    ''',
          [planId, JournalStore._key(day)],
        )
        .single;
    return (occurrence: row['occurrence'] as int, series: row['series'] as int);
  }

  List<JournalNote> _readNotes({
    int? id,
    DateTime? day,
    String? areaId,
    NoteTaskLink? task,
  }) {
    final series = task != null && noteTaskIsSeries(task.planId);
    if (task?.day != null && !series) return [];
    final args = <Object?>[?id];
    String bind(Object? value) {
      args.add(value);
      return '?${args.length}';
    }

    final targets = [
      if (day != null)
        'SELECT note_id FROM note_days WHERE day = ${bind(JournalStore._key(day))}',
      if (areaId != null)
        'SELECT note_id FROM note_areas WHERE area_id = ${bind(areaId)}',
      if (task != null)
        [
          'SELECT note_id FROM note_tasks WHERE plan_id = ${bind(task.planId)}',
          if (series)
            'AND occurrence_day IS ${bind(task.day == null ? null : JournalStore._key(task.day!))}',
        ].join(' '),
    ];

    // A match must have each requested link. Return all of its other links too.
    String filter(String table) {
      if (args.isEmpty) return '';
      final column = table == 'notes' ? 'id' : 'note_id';
      final match = [
        if (id != null) '$column = ?1',
        for (final target in targets) '$column IN ($target)',
      ].join(' AND ');
      if (table != 'note_tasks') return 'WHERE $match';
      // Both task indexes are partial. Split the predicate so SQLite can
      // use note_series and note_occurrences instead of scanning every task.
      return 'WHERE ($match AND occurrence_day IS NULL) '
          'OR ($match AND occurrence_day IS NOT NULL)';
    }

    final rows = _db.select(
      'SELECT * FROM notes ${filter('notes')} '
      'ORDER BY pinned DESC, updated_at DESC, id DESC',
      args,
    );
    if (rows.isEmpty) return [];

    Map<int, List<T>> links<T>(
      String table,
      T Function(Row) read, {
      String columns = '*',
    }) {
      final grouped = <int, List<T>>{};
      for (final row in _db.select(
        'SELECT $columns FROM $table ${filter(table)} ORDER BY rowid',
        args,
      )) {
        (grouped[row['note_id'] as int] ??= []).add(read(row));
      }
      return grouped;
    }

    final days = links(
      'note_days',
      (row) => DateTime.parse(row['day'] as String),
    );
    final areas = links('note_areas', (row) => row['area_id'] as String);
    final tasks = links<NoteTaskLink>(
      'note_tasks',
      (row) => (
        planId: row['plan_id'] as int,
        day: row['linked_day'] == null
            ? null
            : DateTime.parse(row['linked_day'] as String),
      ),
      columns: _taskLinkColumns,
    );
    return [
      for (final row in rows)
        JournalNote(
          id: row['id'] as int,
          title: row['title'] as String,
          body: row['body'] as String,
          pinned: row['pinned'] == 1,
          updatedAt: DateTime.fromMicrosecondsSinceEpoch(
            row['updated_at'] as int,
          ),
          links: NoteLinks(
            days: days[row['id']] ?? const [],
            areas: areas[row['id']] ?? const [],
            tasks: tasks[row['id']] ?? const [],
          ),
        ),
    ];
  }

  JournalNote saveNote({
    int? id,
    String? initialFolderId,
    required String title,
    required String body,
    required NoteLinks links,
  }) {
    if (title.trim().isEmpty && body.trim().isEmpty) {
      throw ArgumentError('A note needs a title or text');
    }
    if (title.contains('\u0000') || body.contains('\u0000')) {
      throw ArgumentError('A note cannot contain null characters');
    }
    late JournalNote saved;
    var daysChanged = false;
    var areasChanged = false;
    var tasksChanged = false;
    _transaction(() {
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final int key;
      if (id == null) {
        _db.execute('INSERT INTO notes(title,body,updated_at) VALUES (?,?,?)', [
          title,
          body,
          stamp,
        ]);
        key = _db.lastInsertRowId;
        if (initialFolderId != null) {
          _requireFolder(initialFolderId);
          _writeFiling(key, initialFolderId, null);
        }
      } else {
        _db.execute(
          '''
          UPDATE notes SET title=?1,body=?2,
            updated_at=CASE WHEN title<>?1 OR body<>?2 THEN ?3 ELSE updated_at END
          WHERE id=?4
          ''',
          [title, body, stamp, id],
        );
        if (_db.updatedRows == 0) throw StateError('Note no longer exists');
        key = id;
      }
      saved = noteById(key)!;
      // A text autosave usually leaves all links untouched.
      if (saved.links != links) {
        final previous = saved.links;
        _saveLinks(saved, links);
        saved = noteById(key)!;
        daysChanged = !NoteLinks._same(previous.days, saved.links.days);
        areasChanged =
            previous.areas.length != saved.links.areas.length ||
            !previous.areas.toSet().containsAll(saved.links.areas);
        tasksChanged =
            previous.tasks.length != saved.links.tasks.length ||
            !previous.tasks.toSet().containsAll(saved.links.tasks);
      }
    });
    if (daysChanged) _noteDaysRevision.value++;
    if (areasChanged) _noteAreasRevision.value++;
    if (tasksChanged) _noteTasksRevision.value++;
    return saved;
  }

  void _saveLinks(JournalNote saved, NoteLinks links) {
    final id = saved.id;
    for (final table in ['note_days', 'note_areas', 'note_tasks']) {
      _db.execute('DELETE FROM $table WHERE note_id = ?', [id]);
    }
    for (final day in links.days.map(JournalStore._key).toSet()) {
      _db.execute('INSERT INTO note_days(note_id, day) VALUES (?, ?)', [
        id,
        day,
      ]);
    }
    for (final area in links.areas.toSet()) {
      // Old links survive hiding and restoring a sphere, but a new link
      // can only target an available, non-private sphere.
      if (!saved.links.areas.contains(area)) _checkNoteArea(area);
      _db.execute('INSERT INTO note_areas(note_id, area_id) VALUES (?, ?)', [
        id,
        area,
      ]);
    }
    for (final link in links.tasks.toSet()) {
      _db.execute(
        '''
        INSERT INTO note_tasks(note_id, plan_id, occurrence_day)
        VALUES (?, ?, ?) ON CONFLICT DO NOTHING
      ''',
        [id, link.planId, _validatedTaskDay(link)],
      );
    }
  }

  PlanDraft? noteTask(NoteTaskLink link) => link.day != null
      ? noteTaskOccurrence(link)?.plan
      : latestPlan(link.planId);

  bool noteTaskIsSeries(int planId) => _db.select(
    "SELECT 1 FROM plan_schedules WHERE plan_id = ? AND repeat_unit <> 'once' LIMIT 1",
    [planId],
  ).isNotEmpty;

  Set<DateTime> noteTaskDates(int planId, DateTime first, DateTime last) => {
    for (final item in _occurrences(
      _planDay(first),
      _planDay(last),
      id: planId,
    ))
      item.date,
  };

  /// Exact links never jump to another date. A series opens on the first
  /// available date from the requested day, or the latest available past date.
  PlanOccurrence? noteTaskOccurrence(
    NoteTaskLink link, {
    DateTime? preferredDay,
  }) {
    PlanOccurrence? onDate(DateTime date) =>
        _occurrences(date, date, id: link.planId).singleOrNull;
    if (link.day case final day?) return onDate(_planDay(day));
    final from = _planDay(preferredDay ?? DateTime.now());
    final segments = _db.select(
      'SELECT * FROM plan_schedules WHERE plan_id = ? ORDER BY start',
      [link.planId],
    );
    if (segments.isEmpty) return null;
    final skipped = _db
        .select('SELECT day FROM plan_days WHERE plan_id = ? AND skipped = 1', [
          link.planId,
        ])
        .map((row) => row['day'])
        .toSet();
    bool visible(DateTime date) => !skipped.contains(JournalStore._key(date));
    DateTime end(Row row) => row['through_day'] == null
        ? DateTime(9999, 12, 31)
        : DateTime.parse(row['through_day'] as String);
    for (final row in segments) {
      final last = end(row);
      if (last.isBefore(from)) continue;
      final start = DateTime.parse(row['start'] as String);
      final next = _readRule(row)
          .datesBetween(start, from, last)
          .where(visible)
          .firstOrNull;
      if (next != null) return onDate(next);
    }
    for (final row in segments.reversed) {
      final start = DateTime.parse(row['start'] as String);
      if (!start.isBefore(from)) continue;
      final last = end(row);
      final rule = _readRule(row);
      // Look back one recurrence interval at a time so even centuries of
      // history have a bounded cost, apart from explicitly skipped dates.
      final span =
          rule.interval *
          switch (rule.unit) {
            RepeatUnit.once || RepeatUnit.day => 1,
            RepeatUnit.week => 7,
            RepeatUnit.month => 31,
            RepeatUnit.year => 366,
          };
      final first = DateTime.utc(start.year, start.month, start.day);
      var until = last.isBefore(from)
          ? DateTime.utc(last.year, last.month, last.day)
          : DateTime.utc(from.year, from.month, from.day - 1);
      while (!until.isBefore(first)) {
        final lower = until.subtract(Duration(days: span - 1));
        final previous = rule
            .datesBetween(start, lower, until)
            .where(visible)
            .lastOrNull;
        if (previous != null) return onDate(previous);
        until = lower.subtract(const Duration(days: 1));
      }
    }
    return null;
  }

  String? _validatedTaskDay(NoteTaskLink task) {
    if (task.day == null) {
      if (noteTask(task) == null) throw ArgumentError('Task unavailable');
      return null;
    }
    final item = noteTaskOccurrence(task);
    if (item == null) throw ArgumentError('Task occurrence unavailable');
    return item.supportsNoteOccurrences ? JournalStore._key(item.date) : null;
  }

  void setNoteTask(int id, NoteTaskLink task, {required bool linked}) {
    late bool changed;
    _transaction(() {
      final day = _validatedTaskDay(task);
      if (day == null && !noteTaskIsSeries(task.planId)) {
        _collapseOneOffLinks(task.planId);
      }
      _db.execute(
        linked
            ? 'INSERT INTO note_tasks(note_id, plan_id, occurrence_day) '
                  'SELECT id, ?2, ?3 FROM notes WHERE id = ?1 ON CONFLICT DO NOTHING'
            : 'DELETE FROM note_tasks WHERE note_id = ? AND plan_id = ? AND occurrence_day IS ?',
        [id, task.planId, day],
      );
      changed = _noteChanged(id);
    });
    if (changed) _noteTasksRevision.value++;
  }

  void _collapseOneOffLinks(int planId) {
    _db.execute(
      'UPDATE OR IGNORE note_tasks SET occurrence_day = NULL '
      'WHERE plan_id = ? AND occurrence_day IS NOT NULL',
      [planId],
    );
    // Rows skipped by the unique index now duplicate a whole-task link.
    _db.execute(
      'DELETE FROM note_tasks WHERE plan_id = ? AND occurrence_day IS NOT NULL',
      [planId],
    );
  }

  void _reconcileNoteOccurrences(PlanOccurrence current, PlanDraft draft) {
    final planId = current.id;
    if (!current.supportsNoteOccurrences) {
      _collapseOneOffLinks(planId);
      return;
    }
    final from = JournalStore._key(current.date);
    final first = JournalStore._key(draft.firstDate);
    if (!current.series.repeating && from != first) {
      // A moved one-off may have its own date link when earlier versions
      // of the same plan ID still belong to a recurring series.
      _db.execute(
        'UPDATE note_tasks SET occurrence_day = ? WHERE plan_id = ? AND occurrence_day = ?',
        [first, planId, from],
      );
    }
    if (!draft.repeating && !noteTaskIsSeries(planId)) {
      // Standalone one-offs have a single scope. Collapse duplicates where
      // both the former series and its surviving date linked the same note.
      _db.execute(
        'DELETE FROM note_tasks WHERE plan_id = ? AND occurrence_day <> ?',
        [planId, first],
      );
      _collapseOneOffLinks(planId);
      return;
    }
    final dates = _db.select(
      'SELECT DISTINCT occurrence_day FROM note_tasks WHERE plan_id = ? AND occurrence_day >= ?',
      [planId, from],
    );
    for (final row in dates) {
      final day = row['occurrence_day'] as String;
      if (!draft.rule.matches(draft.start, DateTime.parse(day))) {
        _db.execute(
          'DELETE FROM note_tasks WHERE plan_id = ? AND occurrence_day = ?',
          [planId, day],
        );
      }
    }
  }

  void setNoteDay(int id, DateTime day, {required bool linked}) {
    if (_setNoteDay(id, day, linked: linked)) _noteDaysRevision.value++;
  }

  bool _setNoteDay(int id, DateTime day, {required bool linked}) {
    _db.execute(
      linked
          ? 'INSERT INTO note_days(note_id, day) '
                'SELECT id, ?2 FROM notes WHERE id = ?1 ON CONFLICT DO NOTHING'
          : 'DELETE FROM note_days WHERE note_id = ? AND day = ?',
      [id, JournalStore._key(day)],
    );
    return _noteChanged(id);
  }

  void _checkNoteArea(String areaId, {bool allowHidden = false}) {
    if (areaId == 'cycle' ||
        _db.select(
          'SELECT 1 FROM areas WHERE id = ? AND (? OR (visible = 1 AND removed = 0))',
          [areaId, allowHidden ? 1 : 0],
        ).isEmpty) {
      throw ArgumentError('Area unavailable');
    }
  }

  /// A dated attachment adds both links atomically. Removing an area never
  /// removes an independent calendar link, even from a date-filtered list.
  void setNoteArea(
    int id,
    String areaId, {
    required bool linked,
    DateTime? day,
  }) {
    var areaChanged = false;
    var dayChanged = false;
    _transaction(() {
      final args = [id, areaId];
      final attached =
          linked &&
          _db
              .select(
                'SELECT 1 FROM note_areas WHERE note_id = ? AND area_id = ?',
                args,
              )
              .isNotEmpty;
      if (attached && day == null) return;
      _checkNoteArea(areaId, allowHidden: !linked);
      if (!attached) {
        _db.execute(
          linked
              ? 'INSERT INTO note_areas(note_id, area_id) SELECT id, ?2 FROM notes WHERE id = ?1'
              : 'DELETE FROM note_areas WHERE note_id = ? AND area_id = ?',
          args,
        );
        areaChanged = _noteChanged(id);
      }
      if (linked && day != null) {
        dayChanged = _setNoteDay(id, day, linked: true);
      }
    });
    if (dayChanged) _noteDaysRevision.value++;
    if (areaChanged) _noteAreasRevision.value++;
  }

  void setNotePinned(int id, bool pinned) {
    _db.execute('UPDATE notes SET pinned = ?1 WHERE id = ?2 AND pinned <> ?1', [
      pinned ? 1 : 0,
      id,
    ]);
    _noteChanged(id);
  }

  // A repeated action is harmless, but a deleted note cannot be edited.
  bool _noteChanged(int id) {
    if (_db.updatedRows > 0) return true;
    if (_db.select('SELECT 1 FROM notes WHERE id = ?', [id]).isEmpty) {
      throw StateError('Note no longer exists');
    }
    return false;
  }

  void deleteNote(int id) {
    late Row links;
    _transaction(() {
      links = _db.select(
        'SELECT EXISTS(SELECT 1 FROM note_days WHERE note_id = ?1) AS days, '
        'EXISTS(SELECT 1 FROM note_areas WHERE note_id = ?1) AS areas, '
        'EXISTS(SELECT 1 FROM note_tasks WHERE note_id = ?1) AS tasks',
        [id],
      ).single;
      _db.execute('DELETE FROM notes WHERE id = ?', [id]);
    });
    if (links['days'] == 1) _noteDaysRevision.value++;
    if (links['areas'] == 1) _noteAreasRevision.value++;
    if (links['tasks'] == 1) _noteTasksRevision.value++;
  }
}
