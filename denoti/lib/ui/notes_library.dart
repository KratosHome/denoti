part of 'notes_page.dart';

enum _NotesTab { folders, day, all }

// Date paths are indexes. Only independent notes belong to a user folder.
class _LibraryItem {
  _LibraryItem.note(JournalNote value) : note = value, source = null;
  _LibraryItem.source(NoteSource value) : source = value, note = null;
  final JournalNote? note;
  final NoteSource? source;

  bool get pinned => note?.pinned ?? false;
  DateTime get modified => note?.updatedAt ?? source!.updatedAt;
  String get key =>
      note != null ? 'note-row-${note!.id}' : 'note-source-${source!.key}';
  String title(Strings s) => note?.cardTitle ?? noteSourceTitle(s, source!);
}

// Unicode code point order places Є, І, Ї and Ґ outside the Ukrainian alphabet.
String _nameKey(String text) {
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

String _isoDay(DateTime date) => date.toIso8601String().split('T').first;

class _NotesLibrary {
  _NotesLibrary(this.tab);

  _NotesTab tab;
  DateTime day = DateUtils.dateOnly(DateTime.now());
  String? areaId;
  String? folder;
  bool archive = false;
  bool unfiled = false;
  bool get browsing => tab == _NotesTab.folders;
  bool get inFolder => browsing && (folder != null || unfiled);
  bool get directory => browsing && !inFolder;
  bool get byDay => tab == _NotesTab.day;
  final expanded = <String>{};
  List<Area> areas = const [];
  List<NoteSource> sources = const [];
  Map<String, NoteFolder> folders = const {};
  Map<int, String> filings = const {};
  Map<DateTime, int> days = const {};
  Set<String> marks = const {};
  Map<String?, int> counts = const {};
  Map<String, DateTime> _latest = const {};
  Map<String, NoteSortPreference> prefs = const {};
  Map<int, int> _positions = const {};
  Map<String?, List<NoteFolder>> _children = const {};
  String get scope => inFolder ? 'notes:${folder ?? "-"}' : tab.name;
  String get folderScope => 'folders:${folder ?? "-"}';
  NoteSort get sort {
    final saved = prefs[scope]?.sort;
    if (saved == NoteSort.manual && !inFolder) return NoteSort.newest;
    return saved ?? (inFolder ? NoteSort.manual : NoteSort.newest);
  }

  NoteSort get folderSort => _folderSortFor(folder);
  NoteSort _folderSortFor(String? parent) =>
      prefs['folders:${parent ?? "-"}']?.sort ?? NoteSort.manual;

  bool _hasFolderOrder(String? parent) =>
      _children[parent]?.any((f) => f.position != null) ?? false;

  bool get oldest => prefs['dates']?.sort == NoteSort.oldest;
  Area? get area => areas.where((a) => a.id == areaId).firstOrNull;

  void show(
    _NotesTab next, {
    String? id,
    bool unfiled = false,
    bool archive = false,
  }) {
    tab = next;
    this.unfiled = unfiled;
    this.archive = archive;
    folder = id;
    String? current = id;
    while (current != null && folders.containsKey(current)) {
      expanded.add(current);
      current = folders[current]?.parentId;
    }
  }

  void load(
    JournalStore store,
    List<JournalNote> notes, {
    required bool root,
    required List<NoteSource> originals,
  }) {
    sources = originals;
    folders = {for (final f in store.noteFolders()) f.id: f};
    filings = store.noteFolderIds();
    if (folder != null && !folders.containsKey(folder)) {
      show(_NotesTab.folders, unfiled: true);
    }
    if (!root) return;
    prefs = store.noteSortPreferences();
    final ids = {
      for (final n in notes) ...n.links.areas,
      for (final src in originals) ?src.areaId,
    };
    areas = store
        .listAreas(includeRemoved: true)
        .where((a) => a.id != 'cycle' && (a.visible || ids.contains(a.id)))
        .toList();
    if (area == null) areaId = null;
    marks = {};
    _children = {};
    for (final f in folders.values) {
      (_children[f.parentId] ??= []).add(f);
    }
    days = {};
    counts = {};
    _latest = {};
    void addDate(DateTime d) => days[d] = (days[d] ?? 0) + 1;
    for (final src in originals) {
      addDate(src.day);
      if (areaId == null || src.areaId == areaId) marks.add(_isoDay(src.day));
    }
    for (final note in notes) {
      for (final d in note.links.days) {
        addDate(d);
        if (areaId == null || note.links.areas.contains(areaId)) {
          marks.add(_isoDay(d));
        }
      }
      final id = filings[note.id];
      counts[id] = (counts[id] ?? 0) + 1;
      if (id != null &&
          (_latest[id] == null || _latest[id]!.isBefore(note.updatedAt))) {
        _latest[id] = note.updatedAt;
      }
    }
    // Count each note once in its subtree, without copying it into the parent.
    final queue = [...?_children[null]];
    for (var i = 0; i < queue.length; i++) {
      queue.addAll(_children[queue[i].id] ?? const []);
    }
    for (final child in queue.reversed) {
      final parent = child.parentId;
      if (parent == null) continue;
      counts[parent] = (counts[parent] ?? 0) + (counts[child.id] ?? 0);
      final timestamp = _latest[child.id];
      if (timestamp != null &&
          (_latest[parent] == null || timestamp.isAfter(_latest[parent]!))) {
        _latest[parent] = timestamp;
      }
    }
    // Until the first drag, keep the original pinned/recent order.
    _positions = const {};
    if (inFolder && sort == NoteSort.manual && store.hasOrderedNotes(folder)) {
      _positions = {
        for (final (i, id) in store.orderedFolderNotes(folder).indexed) id: i,
      };
    }
  }

  bool hasChildren(String id) => _children[id]?.isNotEmpty == true;

  Iterable<(NoteFolder, int)> tree() sync* {
    final stack = [for (final f in children(null).reversed) (f, 0)];
    while (stack.isNotEmpty) {
      final (f, depth) = stack.removeLast();
      yield (f, depth);
      if (expanded.contains(f.id)) {
        for (final child in children(f.id).reversed) {
          stack.add((child, depth + 1));
        }
      }
    }
  }

  bool canReorderFolders(String? parent) =>
      _folderSortFor(parent) == NoteSort.manual &&
      (_children[parent]?.length ?? 0) > 1;

  List<NoteFolder> children(String? parent, {String query = ''}) {
    final pref = prefs['folders:${parent ?? "-"}'];
    final mode = _folderSortFor(parent);
    // +88 stored local order only. Prefer ranks delivered by a peer.
    final ranked = mode == NoteSort.manual && _hasFolderOrder(parent);
    final positions = <String, int>{
      if (!ranked)
        for (final (i, id) in (pref?.order ?? const <String>[]).indexed) id: i,
    };
    final data = query.isEmpty
        ? [...?_children[parent]]
        : folders.values
              .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
              .toList();
    return data..sort((a, b) {
      if (ranked && (a.position != null || b.position != null)) {
        if (a.position == null) return 1;
        if (b.position == null) return -1;
        final rank = a.position!.compareTo(b.position!);
        return rank != 0 ? rank : a.id.compareTo(b.id);
      }
      final rank = switch (mode) {
        NoteSort.manual => (positions[a.id] ?? positions.length).compareTo(
          positions[b.id] ?? positions.length,
        ),
        NoteSort.newest || NoteSort.oldest =>
          (_latest[b.id]?.microsecondsSinceEpoch ?? 0).compareTo(
            _latest[a.id]?.microsecondsSinceEpoch ?? 0,
          ),
        _ => 0,
      };
      if (rank != 0) return mode == NoteSort.oldest ? -rank : rank;
      final name = _nameKey(a.name).compareTo(_nameKey(b.name));
      return name == 0
          ? a.id.compareTo(b.id)
          : mode == NoteSort.reverseName
          ? -name
          : name;
    });
  }

  List<_LibraryItem> items(List<JournalNote> notes, String query, Strings s) {
    if (archive || directory) return [];
    final q = query.toLowerCase();
    final items = <_LibraryItem>[
      for (final n in notes)
        if ((!byDay ||
                n.links.days.contains(day) &&
                    (areaId == null || n.links.areas.contains(areaId))) &&
            (!inFolder || filings[n.id] == folder) &&
            (q.isEmpty || n.matchesQuery(q)))
          _LibraryItem.note(n),
      if (!inFolder)
        for (final src in sources)
          if ((!byDay ||
                  src.day == day && (areaId == null || src.areaId == areaId)) &&
              (q.isEmpty ||
                  src.matchesQuery(q) ||
                  noteSourceTitle(s, src).toLowerCase().contains(q)))
            _LibraryItem.source(src),
    ];
    final mode = sort;
    final names = <_LibraryItem, String>{};
    if (mode == NoteSort.name || mode == NoteSort.reverseName) {
      for (final item in items) {
        names[item] = _nameKey(item.title(s));
      }
    }
    items.sort((a, b) {
      if (mode == NoteSort.manual && _positions.isNotEmpty) {
        return (_positions[a.note?.id] ?? _positions.length).compareTo(
          _positions[b.note?.id] ?? _positions.length,
        );
      }
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final cmp = switch (mode) {
        NoteSort.name => names[a]!.compareTo(names[b]!),
        NoteSort.reverseName => names[b]!.compareTo(names[a]!),
        NoteSort.oldest => a.modified.compareTo(b.modified),
        _ => b.modified.compareTo(a.modified),
      };
      if (cmp != 0) return cmp;
      return a.note != null && b.note != null
          ? b.note!.id.compareTo(a.note!.id)
          : a.key.compareTo(b.key);
    });
    return items;
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({required this.source, required this.onOpen});
  final NoteSource source;
  final VoidCallback onOpen;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    final id = source.areaId;
    final color = id == null ? p.gold : areaColor(id, p);
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(p.radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    id == null
                        ? Icons.menu_book_rounded
                        : Icons.layers_outlined,
                    size: 19,
                    color: color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      noteSourceTitle(s, source),
                      style: p.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.muted),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                _NoteCard._excerpt(source.body.trim()),
                style: p.bodyStyle.copyWith(fontSize: 15, color: p.muted),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                '${id == null ? s.myDay : noteSourceTitle(s, source)}  ·  ${DateFormat.yMMMd(s.localeName).format(source.day)}',
                style: p.meta.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
