part of 'journal_store.dart';

extension _SyncNoteFolders on _ExchangeData {
  Map<String, JournalFields> readFolderColors() => {
    for (final row in db.select(
      'SELECT folder_id,color FROM note_folder_colors',
    ))
      row['folder_id'] as String: {
        'folder': row['folder_id'] as String,
        'color': row['color']?.toString(),
      },
  };

  void validateFolderColor(JournalRecord record) {
    final folder = record.heads['folder']!.first.value;
    if (folder == null ||
        !isJournalId(folder) ||
        record.conflicting('folder') ||
        record.id != journalId(owner.profileId, 'noteFolderColor', folder) ||
        record.heads['color']!.any(
          (v) => !const {null, '0', '1', '2', '3'}.contains(v.value),
        )) {
      throw _badSnapshot;
    }
  }

  String applyFolderColor(JournalFields values, bool removed) {
    final folder = values['folder']!;
    if (removed) {
      db.execute('DELETE FROM note_folder_colors WHERE folder_id=?', [folder]);
    } else if (db.select('SELECT 1 FROM note_folders WHERE id=?', [
      folder,
    ]).isEmpty) {
      return '';
    } else {
      store._writeFolderColor(folder, int.tryParse(values['color'] ?? ''));
    }
    return folder;
  }

  Map<String, JournalFields> readNoteSorts() => {
    for (final row in store._sortRows(local: false))
      row.scope: {'scope': row.scope, 'mode': row.mode.name},
  };

  void validateNoteSort(JournalRecord record) {
    final key = record.heads['scope']!.first.value;
    if (key == null ||
        record.conflicting('scope') ||
        record.heads['mode']!.any((v) => !_validSortMode(key, v.value)) ||
        record.id != journalId(owner.profileId, 'noteSort', key) ||
        (_sortOwner(key) == null &&
            record.heads['deleted']!.any((v) => v.value != '0'))) {
      throw _badSnapshot;
    }
  }

  bool deletedFolderOwner(String? folder) {
    return folder != null &&
        db.select(
          "SELECT 1 FROM sync_items WHERE scope=? AND record_id=? AND kind='noteFolder' AND removed=1 AND conflicted=0",
          [scope, folder],
        ).isNotEmpty;
  }

  String applyNoteSort(JournalFields values, bool removed) {
    final key = values['scope']!;
    final folder = _sortOwner(key);
    if (removed) {
      db.execute('DELETE FROM note_sort WHERE scope=?', [key]);
    } else if (folder != null &&
        db.select('SELECT 1 FROM note_folders WHERE id=?', [folder]).isEmpty) {
      // The packet can precede its folder. Keep its clocks in sync_items
      // without projecting an orphan preference or emitting a tombstone.
      return '';
    } else {
      store._setNoteSort(key, NoteSort.values.byName(values['mode']!));
    }
    return key;
  }

  void reconcileFolderOptions(
    String folder, {
    required bool removed,
    String? except,
  }) {
    if (removed) store._deleteNoteSorts(folder);
    for (final (kind, key) in [
      ('noteSort', 'folders:$folder'),
      ('noteSort', 'notes:$folder'),
      ('noteFolderColor', folder),
    ]) {
      final id = journalId(owner.profileId, kind, key);
      final saved = _lookup(id);
      if (saved == null || saved.record.kind != kind) continue;
      if (removed && !saved.record.deleted) {
        final retired = saved.record.edit(
          deviceId,
          const {},
          deleted: true,
          resolving: true,
        );
        _save(retired, key, saved.values, true, except: except);
      } else if (!removed && saved.local == null && !saved.deleted) {
        if (kind == 'noteFolderColor') {
          applyFolderColor(saved.values, false);
        } else {
          applyNoteSort(saved.values, false);
        }
        db.execute(
          'UPDATE sync_items SET local_id=? WHERE scope=? AND record_id=?',
          [key, scope, id],
        );
      }
    }
  }

  Map<String, JournalFields> readNoteFolders() => {
    for (final row in db.select(_rankedFolders))
      row['id'] as String: {
        'name': row['name'] as String,
        'parent': row['parent_id'] as String?,
        'position': row['position']?.toString(),
      },
  };

  // The base note packet is unchanged. A reorder never touches Markdown,
  // links or timestamps, and never sends this database's integer row ID.
  Map<String, JournalFields> readNoteFilings() => {
    for (final row in db.select(
      '''
      SELECT i.record_id,f.folder_id,f.position FROM note_filings f
      -- Drive indexed lookups from filings, never rescan them for every journal record.
      CROSS JOIN sync_items i
      WHERE i.scope=? AND i.kind='note' AND i.local_id=CAST(f.note_id AS TEXT) AND i.removed=0
    ''',
      [scope],
    ))
      row['record_id'] as String: {
        'note': row['record_id'] as String,
        'folder': row['folder_id'] as String?,
        'position': row['position']?.toString(),
      },
  };

  void validateNoteFolder(JournalRecord record) {
    void checkRef(String field) {
      for (final version in record.heads[field]!) {
        final value = version.value;
        if (value != null && (!isJournalId(value) || value == record.id)) {
          throw _badSnapshot;
        }
      }
    }

    for (final version in record.heads['position'] ?? const <FieldRevision>[]) {
      final raw = version.value;
      if (raw == null) continue;
      final value = int.tryParse(raw);
      if (value == null ||
          value < 0 ||
          value > 2147483647 ||
          value.toString() != raw) {
        throw _badSnapshot;
      }
    }
    if (record.kind == 'noteFolder') {
      checkRef('parent');
      if (record.heads['name']!.any((v) => !_validFolderName(v.value ?? ''))) {
        throw _badSnapshot;
      }
      return;
    }
    checkRef('folder');
    final note = record.heads['note']!.first.value;
    if (record.conflicting('note') ||
        note == null ||
        !isJournalId(note) ||
        record.id != journalId(owner.profileId, 'noteFiling', note)) {
      throw _badSnapshot;
    }
  }

  // The accepted move reset its rank in the same operation. An offline
  // reorder at the old parent has no meaning in the destination.
  bool staleFolderRank(JournalRecord record) {
    final location = record.kind == 'noteFolder' ? 'parent' : 'folder';
    final move = record.heads[location]!.singleOrNull;
    final ranks = record.heads['position'];
    if (move == null ||
        ranks == null ||
        record.deleted ||
        record.conflicting('deleted')) {
      return false;
    }
    return record.conflicting('position') &&
        ranks.any((v) => v.value == null && v.id == move.id);
  }

  String applyNoteFolder(String id, JournalFields values, bool removed) {
    if (removed) {
      // Promotions and unfilings have their own clocks. Until they arrive
      // the view treats an unresolved parent as root and its notes as loose.
      db.execute('DELETE FROM note_folders WHERE id=?', [id]);
    } else {
      db.execute(
        '''
        INSERT INTO note_folders(id,name,parent_id) VALUES(?,?,?)
        ON CONFLICT(id) DO UPDATE SET name=excluded.name,parent_id=excluded.parent_id
      ''',
        [id, values['name'], values['parent']],
      );
      final position = values['position'];
      if (position == null) {
        db.execute('DELETE FROM note_folder_order WHERE folder_id=?', [id]);
      } else {
        db.execute(NoteFolderStore._folderRankUpsert, [
          id,
          int.parse(position),
        ]);
      }
    }
    return id;
  }

  String applyNoteFiling(JournalFields values, bool removed) {
    final note = values['note']!;
    final row = db.select(
      "SELECT local_id,removed FROM sync_items WHERE scope=? AND record_id=? AND kind='note'",
      [scope, note],
    ).firstOrNull;
    // A filing that arrives first has no local_id until the note arrives.
    // Rescans skip it instead of broadcasting a false deletion on restart.
    if (row == null || row['removed'] == 1) return '';
    final id = int.parse(row['local_id'] as String);
    if (removed) {
      db.execute('DELETE FROM note_filings WHERE note_id=?', [id]);
    } else {
      store._writeFiling(
        id,
        values['folder'],
        int.tryParse(values['position'] ?? ''),
      );
    }
    return note;
  }

  // Cache just the stable reference. Local IDs and arrival timestamps may
  // disagree on two devices, even for identical note contents.
  void rememberFilingKey(String note) {
    db.execute(
      '''
      UPDATE note_filings SET order_key=?1
      WHERE note_id=(SELECT CAST(local_id AS INTEGER) FROM sync_items
        WHERE scope=?2 AND kind='note' AND record_id=?1)
        AND order_key IS NOT ?1
    ''',
      [note, scope],
    );
  }

  bool deletedFilingOwner(String note) => db.select(
    "SELECT 1 FROM sync_items WHERE scope=? AND kind='note' AND record_id=? AND removed=1 AND conflicted=0",
    [scope, note],
  ).isNotEmpty;

  void reconcileFiling(
    String note, {
    required bool removed,
    required bool restored,
  }) {
    final id = journalId(owner.profileId, 'noteFiling', note);
    final filing = _lookup(id);
    if (filing == null || filing.record.kind != 'noteFiling') return;
    if (removed) {
      // The move and its tombstone can arrive before the note deletion.
      // Resolve only the obsolete link, never a conflicting note deletion.
      if (filing.record.conflicts.isNotEmpty) {
        final retired = filing.record.edit(
          deviceId,
          const {},
          deleted: true,
          resolving: true,
        );
        _save(retired, null, filing.values, true);
      }
      return;
    }
    // Deleting the note also retired its filing. Keeping the note must
    // supersede that deletion, even if the old packet is delivered again.
    if (restored &&
        filing.record.deleted &&
        !deletedFolderOwner(filing.values['folder'])) {
      _apply(filing.record.edit(deviceId, const {}), filing);
      return;
    }
    if (filing.local != null && !restored) return;
    applyNoteFiling(filing.values, filing.deleted);
    if (!filing.deleted) rememberFilingKey(note);
    db.execute(
      'UPDATE sync_items SET local_id=? WHERE scope=? AND record_id=?',
      [note, scope, id],
    );
  }
}
