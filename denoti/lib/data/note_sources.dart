part of 'journal_store.dart';

// Use the same Unicode whitespace as String.trim() for cards and SQL counts.
const _hasNoteText = '''
  note <> '' AND trim(note, char(9,10,11,12,13,32,133,160,5760,8192,8193,8194,8195,8196,
                  8197,8198,8199,8200,8201,8202,8232,8233,8239,8287,12288,65279)) <> ''
''';
const _dayTexts = 'SELECT day, note FROM entries WHERE $_hasNoteText';
const _areaTexts =
    "SELECT day, area_id, note FROM area_entries WHERE area_id <> 'cycle' AND $_hasNoteText";

/// A saved journal field, never a copy in notes. Its date is a calendar
/// coordinate, independent of time zone. Legacy journal rows have no clock.
final class NoteSource {
  const NoteSource._(this.day, this.area, this.body);

  final DateTime day;
  final Area? area;
  final String body;
  String? get areaId => area?.id;
  DateTime get updatedAt => day;
  String get key => area == null
      ? 'day:${JournalStore._key(day)}'
      : 'area:${JournalStore._key(day)}:$areaId';

  bool matchesQuery(String query) =>
      body.toLowerCase().contains(query.trim().toLowerCase());

  bool get editable {
    final age = dayDistance(day, DateTime.now());
    return age >= 0 && age <= 5;
  }
}

extension NoteSourceStore on JournalStore {
  List<NoteSource> noteSources({
    DateTime? day,
    DateTime? through,
    String? areaId,
    String query = '',
  }) {
    if (areaId == 'cycle') return const [];
    final today = through ?? DateTime.now();
    if (day != null && dayDistance(day, today) < 0) return const [];
    final args = [JournalStore._key(day ?? today), ?areaId];
    final byDay = day == null ? ' AND day <= ?1' : ' AND day = ?1';
    final byArea = areaId == null ? '' : ' AND area_id = ?';
    final sources = [
      if (areaId == null)
        'SELECT day, NULL AS area_id, note FROM ($_dayTexts$byDay)',
      '$_areaTexts$byDay$byArea',
    ].join(' UNION ALL ');
    final rows = _db.select('$sources ORDER BY day DESC, area_id', args);
    if (rows.isEmpty) return const [];
    final areas = {for (final a in historyAreas()) a.id: a};
    final results = <NoteSource>[];
    for (final row in rows) {
      final area = areas[row['area_id']];
      if (area == null && row['area_id'] != null) continue;
      final source = NoteSource._(
        DateTime.parse(row['day'] as String),
        area,
        row['note'] as String,
      );
      if (query.isEmpty || source.matchesQuery(query)) results.add(source);
    }
    return results;
  }

  /// Change a single field under a write lock. A stale editor cannot overwrite
  /// another writer's text, resurrect a removed row, or publish a draft.
  bool updateNoteSource(NoteSource source, String body) {
    if (!source.editable || body.contains('\u0000')) return false;
    final day = source.day;
    final date = JournalStore._key(day);
    final id = source.areaId;
    final text = body.trim().isEmpty ? '' : body;
    var changed = false;
    _transaction(() {
      final draft = readDraft(day);
      if (draft != null) {
        final previous = id == null ? draft.entry.note : draft.areas[id]?.note;
        if (previous != source.body) return;
      }
      if (id == null) {
        _db.execute('UPDATE entries SET note = ? WHERE day = ? AND note = ?', [
          text,
          date,
          source.body,
        ]);
        if (_db.updatedRows == 0) return;
        if (draft != null) {
          _db.execute('UPDATE day_drafts SET note = ? WHERE day = ?', [
            text,
            date,
          ]);
        }
      } else {
        final row = _db.select(
          'SELECT * FROM area_entries WHERE day = ? AND area_id = ? AND note = ?',
          [date, id, source.body],
        ).singleOrNull;
        if (row == null) return;
        final next = JournalStore._areaEntry(row).copyWith(note: text);
        if (next.isEmpty) {
          _db.execute(
            'DELETE FROM area_entries WHERE day = ? AND area_id = ?',
            [date, id],
          );
        } else {
          _db.execute(
            'UPDATE area_entries SET note = ? WHERE day = ? AND area_id = ?',
            [text, date, id],
          );
        }
        if (draft != null) {
          final updated = draft.areas[id]!.copyWith(note: text);
          final areas = {...draft.areas}..remove(id);
          if (!updated.isEmpty) areas[id] = updated;
          _db.execute('UPDATE day_drafts SET areas = ? WHERE day = ?', [
            draft.copyWith(areas: areas)._encodedAreas,
            date,
          ]);
        }
      }
      if (text.isEmpty) {
        _db.execute(
          '''
          DELETE FROM entries WHERE day = ?1 AND mood IS NULL AND NOT ($_hasNoteText)
            AND NOT EXISTS(SELECT 1 FROM area_entries WHERE day = ?1)
            AND NOT EXISTS(SELECT 1 FROM attachments WHERE saved_day = ?1)
        ''',
          [date],
        );
      }
      changed = true;
    });
    if (changed) {
      _noteDaysRevision.value++;
      if (id != null) _noteAreasRevision.value++;
      _noteSourcesRevision.value++;
    }
    return changed;
  }
}
