part of 'journal_store.dart';

enum NoteSort { newest, oldest, name, reverseName, manual }

typedef NoteSortPreference = ({NoteSort sort, List<String> order});

const _noteSortSchema = '''
  CREATE TABLE IF NOT EXISTS note_sort(scope TEXT PRIMARY KEY, mode TEXT NOT NULL, ids TEXT NOT NULL)
''';

String? _sortOwner(String key) {
  final split = key.indexOf(':');
  if (split < 0) return null;
  final id = key.substring(split + 1);
  return id == '-' ? null : id;
}

bool _validSortMode(String key, String? mode, {bool legacy = false}) {
  if (!NoteSort.values.any((v) => v.name == mode)) return false;
  if (legacy && key == 'folders') return true;
  if (key == 'all' || key == 'day') return mode != 'manual';
  if (key == 'dates') return mode == 'newest' || mode == 'oldest';
  if (!key.startsWith('folders:') && !key.startsWith('notes:')) return false;
  final id = _sortOwner(key);
  return id == null || isJournalId(id);
}

/// Only explicit scope/mode choices travel. Legacy ID lists remain on-device.
extension NoteSortStore on JournalStore {
  Iterable<({String scope, NoteSort mode, String ids})> _sortRows({
    required bool local,
  }) sync* {
    if (local && !_hasFolderTable('note_sort')) return;
    final withFolders = !local || _hasFolders;
    final rows = _db.select('''
      SELECT s.scope,s.mode,${local ? 's.ids' : "'' AS ids"},
        ${withFolders ? 'f.id' : 'NULL AS id'}
      FROM note_sort s
      ${withFolders ? "LEFT JOIN note_folders f ON f.id=substr(s.scope,instr(s.scope,':')+1)" : ''}
    ''');
    for (final row in rows) {
      final key = row['scope'];
      final mode = row['mode'];
      if (key is! String ||
          mode is! String ||
          !_validSortMode(key, mode, legacy: local) ||
          _sortOwner(key) != null && row['id'] == null) {
        continue;
      }
      yield (
        scope: key,
        mode: NoteSort.values.byName(mode),
        ids: row['ids'] is String ? row['ids'] as String : '',
      );
    }
  }

  Map<String, NoteSortPreference> noteSortPreferences() => {
    for (final row in _sortRows(local: true))
      row.scope: (
        sort: row.mode,
        order: row.ids.split('\n').where((v) => v.isNotEmpty).toList(),
      ),
  };

  void setNoteSort(String scope, NoteSort sort, {List<String>? folderOrder}) {
    if (!_validSortMode(scope, sort.name, legacy: true)) {
      throw ArgumentError('Invalid note sort');
    }
    _transaction(() {
      _requireFolder(_sortOwner(scope));
      _setNoteSort(scope, sort, folderOrder: folderOrder);
    });
  }

  void _setNoteSort(String scope, NoteSort sort, {List<String>? folderOrder}) {
    _db.execute(_noteSortSchema);
    final ids = folderOrder?.join('\n');
    _db.execute(
      '''
        INSERT INTO note_sort(scope,mode,ids) VALUES(?1,?2,coalesce(?3,''))
        ON CONFLICT(scope) DO UPDATE SET mode=excluded.mode,ids=coalesce(?3,ids)
        WHERE mode IS NOT excluded.mode OR (?3 IS NOT NULL AND ids IS NOT ?3)
      ''',
      [scope, sort.name, ids],
    );
  }

  void _deleteNoteSorts(String folder) {
    if (_hasFolderTable('note_sort')) {
      _db.execute('DELETE FROM note_sort WHERE scope IN (?,?)', [
        'notes:$folder',
        'folders:$folder',
      ]);
    }
  }
}
