part of 'journal_store.dart';

// The same immutable attachment may be referenced by the saved day and its
// draft. Keeping bytes separate makes reference changes and calendar queries
// independent of the size of an audio recording.
const _attachmentSchema = '''
  CREATE TABLE attachments (
    id TEXT NOT NULL PRIMARY KEY,
    kind TEXT NOT NULL CHECK (kind IN ('voice', 'ink')),
    duration_ms INTEGER NOT NULL CHECK (duration_ms >= 0 AND (kind = 'voice' OR duration_ms = 0)),
    saved_day TEXT REFERENCES entries(day) ON DELETE SET NULL,
    draft_day TEXT REFERENCES day_drafts(day) ON DELETE SET NULL,
    CHECK (saved_day IS NULL OR draft_day IS NULL OR saved_day = draft_day),
    UNIQUE(saved_day, kind),
    UNIQUE(draft_day, kind)
  );
  CREATE TABLE attachment_bytes (
    id TEXT NOT NULL PRIMARY KEY REFERENCES attachments(id) ON DELETE CASCADE,
    payload BLOB NOT NULL CHECK (length(payload) > 0)
  );
  CREATE TRIGGER release_attachment
  AFTER UPDATE OF saved_day, draft_day ON attachments
  WHEN NEW.saved_day IS NULL AND NEW.draft_day IS NULL
  BEGIN
    DELETE FROM attachments WHERE id = NEW.id;
  END;
''';

enum AttachmentKind { voice, ink }

final class DayAttachment {
  const DayAttachment._(this.id, this.kind, this.durationMs, [this._source]);

  static final _random = Random.secure();

  factory DayAttachment.create(
    AttachmentKind kind,
    Uint8List bytes, {
    int durationMs = 0,
  }) {
    if (bytes.isEmpty) throw ArgumentError('Attachment is empty');
    if (durationMs < 0 || kind == AttachmentKind.ink && durationMs != 0) {
      throw ArgumentError.value(durationMs, 'durationMs');
    }
    final id = base64Url.encode(List.generate(18, (_) => _random.nextInt(256)));
    return DayAttachment._(
      id,
      kind,
      durationMs,
      Uint8List.fromList(bytes).asUnmodifiableView(),
    );
  }

  final String id;
  final AttachmentKind kind;
  final int durationMs;
  final Uint8List? _source;

  DayAttachment get _metadata =>
      _source == null ? this : DayAttachment._(id, kind, durationMs);

  @override
  bool operator ==(Object other) => other is DayAttachment && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

bool _validAttachments(List<DayAttachment> values) =>
    values.length <= AttachmentKind.values.length &&
    (values.length < 2 || values.first.kind != values.last.kind);

extension AttachmentStore on JournalStore {
  Map<DateTime, List<DayAttachment>> readAttachments(
    DateTime first,
    DateTime last,
  ) => {
    for (final e in _attachmentsBetween(first, last, draft: false).entries)
      DateTime.parse(e.key): e.value,
  };

  Uint8List attachmentBytes(DayAttachment value) {
    if (value._source case final bytes?) return bytes;
    final rows = _db.select(
      'SELECT payload FROM attachment_bytes WHERE id = ?',
      [value.id],
    );
    if (rows.isEmpty) throw StateError('Attachment is unavailable');
    return (rows.single['payload'] as Uint8List).asUnmodifiableView();
  }

  Map<String, List<DayAttachment>> _attachmentsBetween(
    DateTime first,
    DateTime last, {
    required bool draft,
  }) => _attachmentRows(draft, 'BETWEEN ? AND ?', [
    JournalStore._key(first),
    JournalStore._key(last),
  ]);

  Map<String, List<DayAttachment>> _forDraftDates({
    required bool draft,
    String? before,
  }) {
    final filter = before == null ? '' : 'WHERE day < ?';
    return _attachmentRows(draft, 'IN (SELECT day FROM day_drafts $filter)', [
      ?before,
    ]);
  }

  Map<String, List<DayAttachment>> _attachmentRows(
    bool draft,
    String filter,
    List<Object?> params,
  ) {
    final owner = draft ? 'draft_day' : 'saved_day';
    final rows = _db.select(
      'SELECT $owner AS day, id, kind, duration_ms FROM attachments '
      'WHERE $owner $filter ORDER BY $owner, kind DESC',
      params,
    );
    final result = <String, List<DayAttachment>>{};
    for (final row in rows) {
      (result[row['day'] as String] ??= []).add(
        DayAttachment._(
          row['id'] as String,
          AttachmentKind.values.byName(row['kind'] as String),
          row['duration_ms'] as int,
        ),
      );
    }
    return result;
  }

  // Called after writing the owner row, before dropping any draft references.
  void _replaceAttachments(
    String key,
    List<DayAttachment> values, {
    required bool draft,
  }) {
    if (!_validAttachments(values)) {
      throw ArgumentError('Duplicate attachment kind');
    }
    final owner = draft ? 'draft_day' : 'saved_day';
    final previous = _db.select('SELECT id FROM attachments WHERE $owner = ?', [
      key,
    ]);
    final ids = {for (final row in previous) row['id'] as String};
    for (final id in ids) {
      if (!values.any((v) => v.id == id)) {
        _db.execute('UPDATE attachments SET $owner = NULL WHERE id = ?', [id]);
      }
    }
    for (final value in values) {
      if (ids.contains(value.id)) continue;
      final existing = _db.select(
        'SELECT coalesce(saved_day, draft_day) AS day FROM attachments WHERE id = ?',
        [value.id],
      );
      if (existing.isNotEmpty) {
        if (existing.single['day'] != key) {
          throw ArgumentError('Attachment belongs to another date');
        }
        _db.execute('UPDATE attachments SET $owner = ? WHERE id = ?', [
          key,
          value.id,
        ]);
        continue;
      }
      final source = value._source;
      if (source == null) throw StateError('Attachment is unavailable');
      _db.execute(
        'INSERT INTO attachments(id, kind, duration_ms, $owner) VALUES (?, ?, ?, ?)',
        [value.id, value.kind.name, value.durationMs, key],
      );
      _db.execute('INSERT INTO attachment_bytes(id, payload) VALUES (?, ?)', [
        value.id,
        source,
      ]);
    }
  }
}
