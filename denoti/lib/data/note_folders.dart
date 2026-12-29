part of 'journal_store.dart';

// Optional v16 tables, installed on the first edit, restore or sync. A folder
// reference can arrive before its folder. Only resolved IDs reach the UI.
const _noteFolderSchema = '''
  CREATE TABLE IF NOT EXISTS note_folders (
    id TEXT PRIMARY KEY NOT NULL CHECK(length(id)=36),
    name TEXT NOT NULL CHECK(length(trim(name))>0),
    parent_id TEXT CHECK(length(parent_id)=36 AND parent_id<>id)
  );
  CREATE TABLE IF NOT EXISTS note_folder_order (
    folder_id TEXT PRIMARY KEY NOT NULL REFERENCES note_folders(id) ON DELETE CASCADE,
    position INTEGER NOT NULL CHECK(position BETWEEN 0 AND 2147483647)
  );
  CREATE TABLE IF NOT EXISTS note_folder_colors (
    folder_id TEXT PRIMARY KEY NOT NULL REFERENCES note_folders(id) ON DELETE CASCADE,
    color INTEGER CHECK(color IS NULL OR (typeof(color)='integer' AND color BETWEEN 0 AND 3))
  );
  CREATE TABLE IF NOT EXISTS note_filings (
    note_id INTEGER PRIMARY KEY REFERENCES notes(id) ON DELETE CASCADE,
    folder_id TEXT CHECK(length(folder_id)=36),
    position INTEGER CHECK(position BETWEEN 0 AND 2147483647),
    order_key TEXT CHECK(length(order_key)=36)
  );
  CREATE INDEX IF NOT EXISTS notes_by_folder ON note_filings(folder_id,position);
''';

final class NoteFolder {
  const NoteFolder({
    required this.id,
    required this.name,
    this.parentId,
    this.position,
    this.color,
  });

  final String id;
  final String name;
  final String? parentId;
  final int? position;
  final int? color;
}

const _rankedFolders = '''
  SELECT f.*,o.position FROM note_folders f
  LEFT JOIN note_folder_order o ON o.folder_id=f.id
''';

bool _validFolderName(String name) =>
    name.isNotEmpty &&
    name == name.trim() &&
    !name.contains(RegExp(r'[\x00-\x1f\x7f]')) &&
    name.characters.length <= 120;

// Unicode code point order places Є, І, Ї and Ґ outside the Ukrainian alphabet.
String noteNameKey(String text) {
  const alphabet = 'абвгґдеєжзиіїйклмнопрстуфхцчшщьюя';
  final lower = text.trimLeft().toLowerCase();
  return String.fromCharCodes(
    lower.codeUnits.map((c) {
      if (c < 0x400 || c > 0x4ff) return c;
      final index = alphabet.indexOf(String.fromCharCode(c));
      return index < 0 ? c : 0x500 + index;
    }),
  );
}

int compareNoteTies(JournalNote a, JournalNote b) {
  final title = a.title.compareTo(b.title);
  if (title != 0) return title;
  final body = a.body.compareTo(b.body);
  if (body != 0) return body;
  String days(JournalNote note) =>
      (note.links.days.map(JournalStore._key).toList()..sort()).join(',');
  return days(a).compareTo(days(b));
}

extension NoteFolderStore on JournalStore {
  bool _hasFolderTable(String name) => _db.select(
    "SELECT 1 FROM sqlite_schema WHERE type='table' AND name=?",
    [name],
  ).isNotEmpty;
  bool get _hasFolders => _hasFolderTable('note_folders');

  List<NoteFolder> noteFolders() {
    if (!_hasFolders) return const [];
    // Older journals can be opened read-only before the first edit or sync.
    final ranked = _hasFolderTable('note_folder_order');
    final colored = _hasFolderTable('note_folder_colors');
    final rows = _db.select('''
      SELECT f.*,${ranked ? "o.position" : "NULL AS position"},
        ${colored ? "c.color" : "NULL AS color"}
      FROM note_folders f
      ${ranked ? 'LEFT JOIN note_folder_order o ON o.folder_id=f.id' : ''}
      ${colored ? 'LEFT JOIN note_folder_colors c ON c.folder_id=f.id' : ''}
      ORDER BY position IS NULL,position,
        CASE WHEN position IS NOT NULL THEN id END,
        name COLLATE NOCASE,id
    ''');
    final parents = {
      for (final row in rows) row['id'] as String: row['parent_id'] as String?,
    };
    // Two valid offline moves can jointly form a cycle. Break one edge
    // deterministically in the view, without manufacturing a new sync edit.
    final seen = <String>{};
    for (final id in parents.keys) {
      if (seen.contains(id)) continue;
      final path = <String>{};
      String? current = id;
      while (current != null &&
          parents.containsKey(current) &&
          seen.add(current)) {
        path.add(current);
        current = parents[current];
      }
      if (current != null && path.contains(current)) {
        final root = path
            .skipWhile((key) => key != current)
            .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
        parents[root] = null;
      }
    }
    return [
      for (final row in rows)
        NoteFolder(
          id: row['id'] as String,
          name: row['name'] as String,
          position: row['position'] as int?,
          color: row['color'] as int?,
          parentId: parents.containsKey(parents[row['id']])
              ? parents[row['id']]
              : null,
        ),
    ];
  }

  // A live reader only needs the folder label, not the ordered folder tree.
  NoteFolder? noteFolderLabel(int noteId) {
    if (!_hasFolders) return null;
    final colored = _hasFolderTable('note_folder_colors');
    final row = _db
        .select(
          '''
      SELECT f.id, f.name, ${colored ? 'c.color' : 'NULL AS color'}
      FROM note_filings n JOIN note_folders f ON f.id=n.folder_id
      ${colored ? 'LEFT JOIN note_folder_colors c ON c.folder_id=f.id' : ''}
      WHERE n.note_id=?
      ''',
          [noteId],
        )
        .singleOrNull;
    if (row == null) return null;
    return NoteFolder(
      id: row['id'] as String,
      name: row['name'] as String,
      color: row['color'] as int?,
    );
  }

  Map<int, String> noteFolderIds() => !_hasFolders
      ? const {}
      : {
          for (final row in _db.select(
            'SELECT note_id,folder_id FROM note_filings JOIN note_folders ON id=folder_id',
          ))
            row['note_id'] as int: row['folder_id'] as String,
        };

  void _requireFolder(String? id) {
    if (id != null &&
        (!_hasFolders ||
            _db.select('SELECT 1 FROM note_folders WHERE id=?', [
              id,
            ]).isEmpty)) {
      throw StateError('Folder no longer exists');
    }
  }

  String _folderName(String name) {
    final value = name.trim();
    if (!_validFolderName(value)) throw ArgumentError('Invalid folder name');
    return value;
  }

  String createNoteFolder(String name, {String? parentId, int? color}) {
    final id = SyncChange.uuid();
    _transaction(() {
      _db.execute(_noteFolderSchema);
      _requireFolder(parentId);
      _db.execute('INSERT INTO note_folders(id,name,parent_id) VALUES(?,?,?)', [
        id,
        _folderName(name),
        parentId,
      ]);
      if (color != null) _writeFolderColor(id, color);
    });
    return id;
  }

  void _writeFolderColor(String id, int? color) {
    if (color != null && (color < 0 || color > 3)) {
      throw ArgumentError.value(color, 'color');
    }
    _db.execute(
      '''
      INSERT INTO note_folder_colors(folder_id,color) VALUES(?,?)
      ON CONFLICT(folder_id) DO UPDATE SET color=excluded.color
      WHERE color IS NOT excluded.color
    ''',
      [id, color],
    );
  }

  void _renameNoteFolder(String id, String name) {
    _requireFolder(id);
    _db.execute(
      'UPDATE note_folders SET name=?1 WHERE id=?2 AND name IS NOT ?1',
      [_folderName(name), id],
    );
  }

  void renameNoteFolder(String id, String name) =>
      _transaction(() => _renameNoteFolder(id, name));

  void editNoteFolder(String id, String name, {required int? color}) {
    _transaction(() {
      _renameNoteFolder(id, name);
      _db.execute(_noteFolderSchema);
      if (color == null) {
        // Reset an explicit override without broadcasting untouched defaults.
        _db.execute(
          'UPDATE note_folder_colors SET color=NULL WHERE folder_id=? AND color IS NOT NULL',
          [id],
        );
      } else {
        _writeFolderColor(id, color);
      }
    });
  }

  void moveNoteFolder(String id, String? parentId) {
    _transaction(() {
      _requireFolder(id);
      _requireFolder(parentId);
      final parents = {for (final f in noteFolders()) f.id: f.parentId};
      for (var cursor = parentId; cursor != null; cursor = parents[cursor]) {
        if (cursor == id) throw ArgumentError('Folder cycle');
      }
      _setParent(id, parentId);
    });
  }

  void _setParent(String id, String? parentId) {
    _db.execute(
      'UPDATE note_folders SET parent_id=?1 WHERE id=?2 AND parent_id IS NOT ?1',
      [parentId, id],
    );
    if (_db.updatedRows != 0 && _hasFolderTable('note_folder_order')) {
      _db.execute('DELETE FROM note_folder_order WHERE folder_id=?', [id]);
    }
  }

  void deleteNoteFolder(String id) {
    _transaction(() {
      _requireFolder(id);
      final folders = noteFolders();
      final parent = folders.firstWhere((f) => f.id == id).parentId;
      for (final child in folders.where((f) => f.parentId == id)) {
        _setParent(child.id, parent);
      }
      _db.execute(
        'UPDATE note_filings SET folder_id=NULL,position=NULL WHERE folder_id=?',
        [id],
      );
      _db.execute('DELETE FROM note_folders WHERE id=?', [id]);
      _deleteNoteSorts(id);
    });
  }

  static const _folderRankUpsert = '''
      INSERT INTO note_folder_order(folder_id,position) VALUES(?,?)
      ON CONFLICT(folder_id) DO UPDATE SET position=excluded.position
      WHERE position IS NOT excluded.position
    ''';

  void orderNoteFolders(String? parentId, List<String> ids) {
    _transaction(() {
      _db.execute(_noteFolderSchema);
      _requireFolder(parentId);
      final remaining = {
        for (final folder in noteFolders())
          if (folder.parentId == parentId) folder.id,
      };
      for (final id in ids) {
        if (!remaining.remove(id)) {
          throw ArgumentError('Invalid sibling selection');
        }
      }
      final write = _db.prepare(_folderRankUpsert);
      try {
        var position = 0;
        for (final id in ids.followedBy(remaining)) {
          write.execute([id, position++]);
        }
      } finally {
        write.close();
      }
      _setNoteSort('folders:${parentId ?? "-"}', NoteSort.manual);
    });
  }

  static const _filingUpsert = '''
      INSERT INTO note_filings(note_id,folder_id,position) VALUES(?,?,?)
      ON CONFLICT(note_id) DO UPDATE SET folder_id=excluded.folder_id,position=excluded.position
      WHERE folder_id IS NOT excluded.folder_id OR position IS NOT excluded.position
    ''';

  void _writeFiling(int noteId, String? folderId, int? position) =>
      _db.execute(_filingUpsert, [noteId, folderId, position]);

  void moveNoteToFolder(int noteId, String? folderId) {
    _transaction(() {
      _db.execute(_noteFolderSchema);
      _requireFolder(folderId);
      if (_db.select('SELECT 1 FROM notes WHERE id=?', [noteId]).isEmpty) {
        throw StateError('Note no longer exists');
      }
      final current = _db.select(
        'SELECT folder_id FROM note_filings WHERE note_id=?',
        [noteId],
      );
      if (current.firstOrNull?['folder_id'] != folderId) {
        _writeFiling(noteId, folderId, null);
      }
    });
  }

  bool hasOrderedNotes(String? folderId) =>
      _hasFolders &&
      _db.select(
        'SELECT 1 FROM note_filings WHERE folder_id IS ? AND position IS NOT NULL LIMIT 1',
        [folderId],
      ).isNotEmpty;

  List<int> orderedFolderNotes(String? folderId) {
    final folders = noteFolderIds();
    return manualNoteOrder(
      folderId,
      notes().where((n) => folders[n.id] == folderId),
    );
  }

  // Keep explicit ranks first. Arrival times and local row IDs can differ
  // between devices, so neither is an ordering key for unranked notes.
  List<int> manualNoteOrder(String? folderId, Iterable<JournalNote> members) {
    final remaining = {for (final n in members) n.id: n};
    if (remaining.length < 2) return remaining.keys.toList();
    final ranked = <int>[];
    if (_hasFolders) {
      for (final row in _db.select(
        '''
        SELECT note_id FROM note_filings
        WHERE folder_id IS ? AND position IS NOT NULL
        ORDER BY position,order_key
      ''',
        [folderId],
      )) {
        final id = row['note_id'] as int;
        if (remaining.remove(id) != null) ranked.add(id);
      }
    }
    final tail =
        [
          for (final n in remaining.values)
            (note: n, key: noteNameKey(n.cardTitle)),
        ]..sort((a, b) {
          if (a.note.pinned != b.note.pinned) return a.note.pinned ? -1 : 1;
          final name = a.key.compareTo(b.key);
          return name != 0 ? name : compareNoteTies(a.note, b.note);
        });
    return ranked..addAll(tail.map((e) => e.note.id));
  }

  void orderFolderNotes(String? folderId, List<int> noteIds) {
    _transaction(() {
      _db.execute(_noteFolderSchema);
      _requireFolder(folderId);
      // A normal drag supplies every member. Validate IDs without loading
      // the Markdown and links for the entire journal inside the transaction.
      final remaining = {
        for (final row in _db.select(
          folderId == null
              ? '''SELECT n.id FROM notes n
                  LEFT JOIN note_filings f ON f.note_id=n.id
                  LEFT JOIN note_folders d ON d.id=f.folder_id
                  WHERE d.id IS NULL'''
              : 'SELECT note_id AS id FROM note_filings WHERE folder_id=?',
          [?folderId],
        ))
          row['id'] as int,
      };
      for (final id in noteIds) {
        if (!remaining.remove(id)) {
          throw ArgumentError('Invalid folder selection');
        }
      }
      final tail = remaining.isEmpty
          ? const <int>[]
          : orderedFolderNotes(folderId).where(remaining.contains);
      final write = _db.prepare(_filingUpsert);
      try {
        var position = 0;
        for (final id in noteIds.followedBy(tail)) {
          write.execute([id, folderId, position++]);
        }
      } finally {
        write.close();
      }
      _setNoteSort('notes:${folderId ?? "-"}', NoteSort.manual);
    });
  }
}
