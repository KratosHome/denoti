part of 'journal_store.dart';

const _maxAttachmentBytes = 5 * 1024 * 1024;
const _attachmentSyncSchema = '''
  CREATE TABLE IF NOT EXISTS sync_attachment_consent(
    scope TEXT PRIMARY KEY REFERENCES sync_consent(scope) ON DELETE CASCADE
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS sync_attachment_hashes(
    id TEXT PRIMARY KEY REFERENCES attachments(id) ON DELETE CASCADE,
    digest TEXT NOT NULL
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS sync_draft_media(
    day TEXT NOT NULL REFERENCES day_drafts(day) ON DELETE CASCADE,
    kind TEXT NOT NULL, original_id TEXT,
    PRIMARY KEY(day,kind)
  ) WITHOUT ROWID;
  CREATE TRIGGER IF NOT EXISTS refresh_draft_media AFTER UPDATE OF areas ON day_drafts
  BEGIN
    DELETE FROM sync_draft_media WHERE day=NEW.day;
  END;
  CREATE TABLE IF NOT EXISTS sync_attachment_variants(
    scope TEXT NOT NULL, record_id TEXT NOT NULL, digest TEXT NOT NULL, payload BLOB NOT NULL,
    PRIMARY KEY(scope,record_id,digest),
    FOREIGN KEY(scope,record_id) REFERENCES sync_items(scope,record_id) ON DELETE CASCADE
      DEFERRABLE INITIALLY DEFERRED
  ) WITHOUT ROWID;
''';

String attachmentKey(JournalFields values) =>
    '${values['day']}/${values['kind']}';

// Only the sealed wire representation carries base64. The journal keeps
// immutable files in attachment_bytes and compact versions in sync_items.
typedef _Media = ({String digest, int duration, int size});

_Media _media(String raw) {
  if (jsonDecode(raw) case [String digest, int duration, int size]) {
    return (digest: digest, duration: duration, size: size);
  }
  throw _badSnapshot;
}

JournalRecord _mapMedia(JournalRecord record, String Function(String) map) =>
    JournalRecord(record.id, record.kind, {
      ...record.heads,
      'media': [
        for (final v in record.heads['media']!)
          v.value == null
              ? v
              : FieldRevision(v.id, v.device, v.clock, map(v.value!)),
      ],
    });

extension _SyncAttachments on _ExchangeData {
  bool get attachmentsAllowed => db.select(
    'SELECT 1 FROM sync_attachment_consent WHERE scope=?',
    [scope],
  ).isNotEmpty;

  int get oversizedAttachmentCount =>
      db
              .select(
                '''
    SELECT count(*) AS n FROM attachments JOIN attachment_bytes USING(id)
    WHERE saved_day IS NOT NULL AND length(payload)>?
  ''',
                [_maxAttachmentBytes],
              )
              .single['n']
          as int;

  void setAttachmentsEnabled(bool value) {
    if (!enabled) throw StateError('Enable journal sync first');
    if (value == attachmentsAllowed) return;
    owner._commit(() {
      if (value) {
        db.execute('INSERT INTO sync_attachment_consent(scope) VALUES(?)', [
          scope,
        ]);
        db.execute('UPDATE sync_consent SET dirty=dirty | ? WHERE scope=?', [
          _bit('attachment'),
          scope,
        ]);
      } else {
        db.execute('DELETE FROM sync_attachment_consent WHERE scope=?', [
          scope,
        ]);
        clearAttachmentTransfers();
      }
    });
    _generation++;
    owner._revision.value++;
  }

  void clearAttachmentTransfers() {
    for (final row in db.select(
      'SELECT peer FROM sync_attachment_targets WHERE scope=?',
      [scope],
    )) {
      _retire(_PeerFeature.attachments, row['peer'] as String);
    }
    // Acknowledged fragments already on disk are local data. A sender may
    // retry only the remaining suffix after consent is restored. Revoking
    // the device still drops all partial transfers via cancel(peer).
  }

  void _rememberDigest(String id, String digest) {
    db.execute(
      'INSERT OR REPLACE INTO sync_attachment_hashes(id,digest) VALUES(?,?)',
      [id, digest],
    );
  }

  Map<String, JournalFields> readSavedAttachments() {
    final result = <String, JournalFields>{};
    for (final row in db.select(
      '''
      SELECT id, saved_day, kind, duration_ms, length(payload) AS size, digest
      FROM attachments JOIN attachment_bytes USING(id)
      LEFT JOIN sync_attachment_hashes USING(id)
      WHERE saved_day IS NOT NULL AND length(payload)<=?
    ''',
      [_maxAttachmentBytes],
    )) {
      final id = row['id'] as String;
      var digest = row['digest'] as String?;
      if (digest == null) {
        final file = db.select(
          'SELECT payload FROM attachment_bytes WHERE id=?',
          [id],
        ).single;
        digest = journalDigest(file['payload'] as Uint8List);
        _rememberDigest(id, digest);
      }
      final fields = {
        'day': row['saved_day'] as String,
        'kind': row['kind'] as String,
        'media': jsonEncode([digest, row['duration_ms'], row['size']]),
      };
      result[attachmentKey(fields)] = fields;
    }
    return result;
  }

  Uint8List _file(JournalRecord record, _Media media) {
    final fields = record.values();
    final row = db
        .select(
          '''
      SELECT payload FROM attachments JOIN attachment_bytes USING(id)
      JOIN sync_attachment_hashes USING(id)
      WHERE saved_day=? AND kind=? AND digest=?
      UNION ALL
      SELECT payload FROM sync_attachment_variants
      WHERE scope=? AND record_id=? AND digest=? LIMIT 1
    ''',
          [
            fields['day'],
            fields['kind'],
            media.digest,
            scope,
            record.id,
            media.digest,
          ],
        )
        .firstOrNull;
    final bytes = row?['payload'] as Uint8List?;
    if (bytes == null ||
        bytes.length != media.size ||
        journalDigest(bytes) != media.digest) {
      throw _badSnapshot;
    }
    return bytes;
  }

  Uint8List? attachmentWireBytes(JournalRecord state) {
    // Count the extra JSON and base64 bytes before loading any large blobs.
    final pending = <String>{};
    var size = state.bytes().length;
    for (final v in state.heads['media']!) {
      if (v.value == null) continue;
      final m = _media(v.value!);
      size += 5;
      if (pending.add(m.digest)) size += ((m.size + 2) ~/ 3) * 4;
    }
    if (size > JournalRecord.maxBytes) return null;
    return _mapMedia(state, (raw) {
      final m = _media(raw);
      return jsonEncode([
        m.digest,
        m.duration,
        m.size,
        pending.remove(m.digest) ? base64Encode(_file(state, m)) : '',
      ]);
    }).bytes();
  }

  JournalRecord unpackAttachment(
    JournalRecord state,
    Map<String, Uint8List> files,
  ) {
    final fields = state.values();
    final day = fields['day']!;
    _linkedDate(day);
    final kind = AttachmentKind.values.byName(fields['kind']!);
    if (state.conflicting('day') ||
        state.conflicting('kind') ||
        state.id !=
            journalId(owner.profileId, state.kind, attachmentKey(fields))) {
      throw _badSnapshot;
    }
    // A file and its deletion flag are one edit. Never accept a tombstone
    // carrying old file bytes, or a hidden invalid conflict variant.
    final versions = state.heads['media']!;
    final flags = state.heads['deleted']!;
    if (versions.length != flags.length) throw _badSnapshot;
    for (var i = 0; i < versions.length; i++) {
      final v = versions[i], flag = flags[i];
      if (v.id != flag.id ||
          v.device != flag.device ||
          jsonEncode(v.clock) != jsonEncode(flag.clock) ||
          (v.value == null) != (flag.value == '1')) {
        throw _badSnapshot;
      }
    }
    return _mapMedia(state, (raw) {
      if (jsonDecode(raw) case [
        String digest,
        int duration,
        int size,
        String data,
      ]) {
        if (size < 1 ||
            size > _maxAttachmentBytes ||
            duration < 0 ||
            duration > 601000 ||
            kind == AttachmentKind.ink && duration != 0) {
          throw _badSnapshot;
        }
        // A later revision can reuse bytes verified in this envelope only.
        if (data.isEmpty) {
          if (files[digest]?.length != size) throw _badSnapshot;
        } else {
          if (data.length != ((size + 2) ~/ 3) * 4) throw _badSnapshot;
          final bytes = base64Decode(data);
          if (bytes.length != size ||
              journalDigest(bytes) != digest ||
              base64Encode(bytes) != data) {
            throw _badSnapshot;
          }
          files[digest] = bytes;
        }
        return jsonEncode([digest, duration, size]);
      }
      throw _badSnapshot;
    });
  }

  JournalFields resolveAttachment(JournalRecord old, FieldRevision winner) {
    if (!attachmentsAllowed) throw StateError('Attachment sync disabled');
    return {
      'media': old.heads['media']!.singleWhere((v) => v.id == winner.id).value,
    };
  }

  void pruneAttachmentVariants(JournalRecord state, {bool shadowed = false}) {
    final keep = {
      if (state.conflicts.isNotEmpty || shadowed)
        for (final v in state.heads['media']!)
          if (v.value != null) _media(v.value!).digest,
    };
    db.execute(
      '''
      DELETE FROM sync_attachment_variants WHERE scope=? AND record_id=?
      AND digest NOT IN (${keep.map((_) => '?').join(',')})
    ''',
      [scope, state.id, ...keep],
    );
  }

  String applyAttachment(
    JournalRecord state,
    JournalFields fields,
    bool removed,
    Map<String, Uint8List> files,
  ) {
    final key = attachmentKey(fields);
    final day = fields['day']!;
    final kind = AttachmentKind.values.byName(fields['kind']!);
    final existing = db
        .select(
          '''
      SELECT id, duration_ms, digest, length(payload) AS size FROM attachments
      JOIN attachment_bytes USING(id) LEFT JOIN sync_attachment_hashes USING(id)
      WHERE saved_day=? AND kind=?
    ''',
          [day, kind.name],
        )
        .firstOrNull;
    final localOnly =
        existing != null && (existing['size'] as int) > _maxAttachmentBytes;
    if (!removed && fields['media'] == null) {
      fields['media'] = state.heads['media']!
          .firstWhere((v) => v.value != null)
          .value;
    }
    // Keep alternate bytes until a conflict is resolved. An oversized local
    // recording must never be overwritten by an incoming file or deletion.
    if (state.conflicts.isNotEmpty || localOnly) {
      for (final version in state.heads['media']!) {
        if (version.value == null) continue;
        final m = _media(version.value!);
        db.execute(
          'INSERT OR IGNORE INTO sync_attachment_variants VALUES(?,?,?,?)',
          [scope, state.id, m.digest, files[m.digest] ?? _file(state, m)],
        );
      }
    }
    if (!localOnly) {
      final m = removed ? null : _media(fields['media']!);
      if (m == null ||
          existing?['digest'] != m.digest ||
          existing?['duration_ms'] != m.duration) {
        final bytes = m == null ? null : files[m.digest] ?? _file(state, m);
        // A draft contains a full snapshot. Preserve the raw draft, but
        // remember which references were merely inherited from the day.
        db.execute(
          """
          INSERT OR IGNORE INTO sync_draft_media(day,kind,original_id)
          SELECT d.day,?2,?3 FROM day_drafts d
          LEFT JOIN attachments a ON a.draft_day=d.day AND a.kind=?2
          WHERE d.day=?1 AND a.id IS ?3
        """,
          [day, kind.name, existing?['id']],
        );
        if (existing != null) {
          db.execute('UPDATE attachments SET saved_day=NULL WHERE id=?', [
            existing['id'],
          ]);
        }
        if (m != null) {
          db.execute(
            "INSERT INTO entries(day,note) VALUES(?, '') ON CONFLICT(day) DO NOTHING",
            [day],
          );
          final date = _linkedDate(day);
          final file = DayAttachment.create(
            kind,
            bytes!,
            durationMs: m.duration,
          );
          store._replaceAttachments(day, [
            ...?store.readAttachments(date, date)[date],
            file,
          ], draft: false);
          _rememberDigest(file.id, m.digest);
        } else {
          removeEmptyEntry(day);
        }
      }
    }
    if (localOnly) fields['media'] = null;
    pruneAttachmentVariants(state, shadowed: localOnly);
    return key;
  }
}
