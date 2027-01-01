part of 'notes_page.dart';

extension _NotesBrowser on _NotesPageState {
  Widget _tabs(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final (tab, label) in [
              (_NotesTab.folders, s.notesFolders),
              (_NotesTab.day, s.notesForDayFilter),
              (_NotesTab.all, s.notesAllTab),
            ])
              Expanded(
                child: Semantics(
                  selected: _library.tab == tab,
                  button: true,
                  child: Material(
                    color: _library.tab == tab
                        ? p.softAccent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('notes-tab-${tab.name}'),
                      onTap: () => _navigate(tab),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(5),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: p.label.copyWith(
                            fontSize: 14,
                            color: _library.tab == tab ? p.accent : p.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _searchField(BuildContext context) => TextField(
    key: const ValueKey('note-search'),
    controller: _search,
    onChanged: (_) => _filter(),
    textInputAction: TextInputAction.search,
    decoration: _searchDecoration(
      context,
      _library.directory ? _strings!.notesFolderSearch : _strings!.notesSearch,
      _search.text.isEmpty ? null : _clear,
    ),
  );

  Widget _sort({bool folders = false, bool compact = false}) {
    final lib = _library;
    return _SortButton(
      value: folders ? lib.folderSort : lib.sort,
      compact: compact,
      folders: folders,
      canArrange: (folders || lib.inFolder) && _search.text.isEmpty,
      onChange: (mode) => _update(() {
        widget.store.setNoteSort(folders ? lib.folderScope : lib.scope, mode);
      }),
    );
  }

  Widget _browserHeader(
    BuildContext context,
    Widget create, {
    required bool sidebar,
  }) {
    final p = context.palette;
    final s = Strings.of(context);
    final lib = _library;
    final folder = lib.folders[lib.folder];
    final detail = lib.inFolder || lib.archive;
    final tabs = _tabs(context);
    final controls = IconButtonTheme(
      data: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(44),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          foregroundColor: p.accent,
          iconSize: 21,
        ),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (folder != null)
            _FolderMenu(
              folder: folder,
              onSelect: (action) => _folderAction(action, folder),
            ),
          if (lib.browsing && !lib.unfiled)
            IconButton(
              key: const ValueKey('folder-create'),
              tooltip: s.notesNewFolder,
              onPressed: () => _folderAction(_FolderAction.create, folder),
              icon: const Icon(Icons.create_new_folder_outlined),
            ),
          if (!lib.archive && !_failed) ...[
            if (lib.byDay && !sidebar)
              IconButton(
                key: const ValueKey('notes-by-date'),
                tooltip: s.notesByDate,
                onPressed: () => _navigate(_NotesTab.day, archive: true),
                icon: const Icon(Icons.calendar_view_month_outlined),
              ),
            if (hasAppleServices && _canCreate)
              IconButton(
                key: const ValueKey('notes-import'),
                tooltip: s.notesImportFile,
                onPressed: _importFile,
                icon: const Icon(Icons.file_open_outlined),
              ),
            if (lib.byDay && _canCreate)
              IconButton(
                key: const ValueKey('notes-attach'),
                tooltip: s.notesLinkExisting,
                onPressed: _chooseExisting,
                icon: const Icon(Icons.add_link_rounded),
              ),
            if (lib.tab == _NotesTab.all) ...[
              IconButton(
                key: const ValueKey('notes-tasks'),
                tooltip: s.notesForTask,
                onPressed: _pickTask,
                icon: const Icon(Icons.task_alt_rounded),
              ),
              IconButton(
                key: const ValueKey('notes-areas'),
                tooltip: s.notesForArea,
                onPressed: _pickArea,
                icon: Icon(Icons.layers_outlined, color: p.mint),
              ),
              IconButton(
                key: const ValueKey('notes-calendar'),
                tooltip: s.notesForDay,
                onPressed: _pickDay,
                icon: const Icon(Icons.calendar_month_outlined),
              ),
            ],
          ],
          if (!lib.archive && _canCreate) create,
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, b) {
        final roomy =
            b.maxWidth >= 690 &&
            MediaQuery.textScalerOf(context).scale(16) < 21;
        final query = _search.text.trim();
        final inlineSearch =
            roomy && !detail && b.maxWidth >= (lib.byDay ? 730 : 825);
        // Reserve space for Back, the four actions and a readable title.
        final stackActions =
            folder != null &&
            hasAppleServices &&
            b.maxWidth <
                48 + 4 * 44 + MediaQuery.textScalerOf(context).scale(120);
        final title = Text(
          lib.inFolder ? folder?.name ?? s.notesUnfiled : s.notes,
          style: p.pageTitle(detail ? 23 : 28, height: 1.3),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (detail)
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('folder-back'),
                    tooltip: s.back,
                    onPressed: _folderBack,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: p.accent,
                      size: 19,
                    ),
                  ),
                  Expanded(child: title),
                  if (!stackActions) controls,
                ],
              )
            else
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: 6,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  title,
                  if (roomy)
                    SizedBox(width: inlineSearch ? 245 : 282, child: tabs),
                  if (inlineSearch)
                    SizedBox(width: 196, child: _searchField(context)),
                  controls,
                ],
              ),
            if (stackActions)
              Align(alignment: AlignmentDirectional.centerEnd, child: controls),
            if (!roomy || detail) ...[const SizedBox(height: 10), tabs],
            if (lib.archive) ...[
              const SizedBox(height: 12),
              _archive(false),
            ] else ...[
              if (!inlineSearch &&
                  (!lib.byDay || roomy || query.isNotEmpty)) ...[
                const SizedBox(height: 12),
                _searchField(context),
              ],
              if (lib.byDay) ...[
                const SizedBox(height: 12),
                NotesDateHeader(
                  day: lib.day,
                  areas: lib.areas,
                  areaId: lib.areaId,
                  markedDays: lib.marks,
                  onDay: (day) {
                    lib.day = day;
                    _resetList();
                  },
                  onArea: (id) {
                    lib.areaId = id;
                    _resetList();
                  },
                  trailing: _sort(compact: !roomy),
                ),
              ],
              if (lib.directory ||
                  (folder != null &&
                      query.isEmpty &&
                      lib.children(folder.id).isNotEmpty))
                _folderList(context),
              if (!lib.directory &&
                  !lib.byDay &&
                  (_items.isNotEmpty || query.isNotEmpty))
                _section(
                  context,
                  query.isNotEmpty
                      ? s.notesResults
                      : _items.firstOrNull?.pinned == true &&
                            lib.sort != NoteSort.manual
                      ? s.notesPinned
                      : lib.inFolder
                      ? s.notes
                      : lib.sort == NoteSort.newest
                      ? s.notesRecent
                      : s.notesAll,
                  _sort(),
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _section(BuildContext context, String label, Widget action) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: context.palette.label)),
        Flexible(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: action,
          ),
        ),
      ],
    ),
  );

  Widget _archive(bool compact) => NotesArchive(
    counts: _library.days,
    day: _library.day,
    oldestFirst: _library.oldest,
    compact: compact,
    onDay: (d) => _navigate(_NotesTab.day, day: d),
    onSort: () => _update(
      () => widget.store.setNoteSort(
        'dates',
        _library.oldest ? NoteSort.newest : NoteSort.oldest,
      ),
    ),
  );

  Widget _folderRow(
    BuildContext context,
    NoteFolder? f, {
    bool tree = false,
    int depth = 0,
    Widget? handle,
    String? path,
  }) {
    final lib = _library;
    final p = context.palette;
    final id = f?.id;
    final selected = lib.inFolder && lib.folder == id;
    final nested = f != null && lib.hasChildren(id!);
    final color = f?.tint(p) ?? (selected ? p.accent : p.muted);
    final open = lib.expanded.contains(id);
    return Material(
      key: ValueKey('${tree ? "tree" : "folder"}-${id ?? "none"}'),
      color: selected
          ? p.softAccent
          : tree
          ? Colors.transparent
          : p.surface,
      borderRadius: BorderRadius.circular(tree ? 11 : 15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            _navigate(_NotesTab.folders, folder: id, unfiled: f == null),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            tree ? 6 + (depth * 14).clamp(0, 50).toDouble() : 13,
            tree ? 1 : 5,
            6,
            tree ? 1 : 5,
          ),
          child: Row(
            children: [
              if (tree && nested)
                IconButton(
                  key: ValueKey('tree-toggle-$id'),
                  onPressed: () => _redraw(() {
                    if (open) {
                      lib.expanded.remove(id);
                    } else {
                      lib.expanded.add(id);
                    }
                  }),
                  tooltip: open
                      ? MaterialLocalizations.of(context).collapsedHint
                      : MaterialLocalizations.of(context).expandedHint,
                  icon: Icon(
                    open ? Icons.expand_more : Icons.chevron_right,
                    size: 18,
                    color: p.muted,
                  ),
                ),
              Icon(
                f == null
                    ? Icons.inbox_outlined
                    : selected
                    ? Icons.folder_open_outlined
                    : Icons.folder_outlined,
                size: tree ? 19 : 23,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  path ?? f?.name ?? _strings!.notesUnfiled,
                  style: p.label.copyWith(
                    fontSize: tree ? 14 : 16,
                    color: selected ? p.accent : p.text,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${lib.counts[id] ?? 0}',
                style: p.meta.copyWith(color: p.muted),
              ),
              if (!tree && f != null)
                _FolderMenu(folder: f, onSelect: (a) => _folderAction(a, f)),
              if (handle != null)
                handle
              else if (!tree && f == null)
                SizedBox.square(
                  dimension: 48,
                  child: Icon(Icons.chevron_right_rounded, color: p.muted),
                )
              else
                const SizedBox(width: 8, height: 44),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grip(BuildContext context, {bool compact = false}) => MouseRegion(
    cursor: SystemMouseCursors.grab,
    child: Tooltip(
      message: _strings!.notesSortManual,
      child: SizedBox(
        width: compact ? 32 : 44,
        height: 48,
        child: Icon(
          Icons.drag_indicator_rounded,
          size: compact ? 18 : 21,
          color: context.palette.muted,
        ),
      ),
    ),
  );

  Widget _handle(BuildContext context, int index, String key) =>
      ReorderableDragStartListener(
        key: ValueKey(key),
        index: index,
        child: _grip(context),
      );

  bool get _canReorderNotes =>
      _library.inFolder &&
      _library.sort == NoteSort.manual &&
      _search.text.isEmpty &&
      _items.length > 1;

  void _reorderNotes(int from, int to) {
    if (!_canReorderNotes || from == to) return;
    _update(() {
      final ids = _items.map((i) => i.note!.id).toList();
      ids.insert(to, ids.removeAt(from));
      widget.store.orderFolderNotes(_library.folder, ids);
    });
  }

  void _reorderFolders(List<NoteFolder> siblings, int from, int to) {
    if (from == to ||
        from < 0 ||
        to < 0 ||
        _search.text.isNotEmpty ||
        !_library.canReorderFolders(siblings.first.parentId)) {
      return;
    }
    _update(() {
      final order = siblings.map((f) => f.id).toList();
      order.insert(to, order.removeAt(from));
      widget.store.orderNoteFolders(siblings.first.parentId, order);
    });
  }

  // Drop on the sibling row, regardless of how tall its expanded subtree is.
  Widget _treeRow(BuildContext context, NoteFolder folder, int depth) {
    if (_search.text.isNotEmpty ||
        !_library.canReorderFolders(folder.parentId)) {
      return _folderRow(context, folder, tree: true, depth: depth);
    }
    final p = context.palette;
    final row = _folderRow(
      context,
      folder,
      tree: true,
      depth: depth,
      handle: Draggable<NoteFolder>(
        key: ValueKey('tree-drag-${folder.id}'),
        data: folder,
        axis: Axis.vertical,
        feedback: Material(
          color: p.softAccent,
          borderRadius: BorderRadius.circular(9),
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 172),
              child: Text(
                folder.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: p.label,
              ),
            ),
          ),
        ),
        child: _grip(context, compact: true),
      ),
    );
    return DragTarget<NoteFolder>(
      key: ValueKey('tree-target-${folder.id}'),
      onWillAcceptWithDetails: (d) =>
          d.data.id != folder.id && d.data.parentId == folder.parentId,
      onAcceptWithDetails: (d) {
        final siblings = _library.children(folder.parentId);
        _reorderFolders(
          siblings,
          siblings.indexWhere((f) => f.id == d.data.id),
          siblings.indexWhere((f) => f.id == folder.id),
        );
      },
      builder: (context, candidates, _) {
        if (candidates.isEmpty) return row;
        final siblings = _library.children(folder.parentId);
        final above =
            siblings.indexWhere((f) => f.id == folder.id) <
            siblings.indexWhere((f) => f.id == candidates.first!.id);
        final line = BorderSide(color: p.accent, width: 2);
        return DecoratedBox(
          decoration: BoxDecoration(
            border: above ? Border(top: line) : Border(bottom: line),
          ),
          position: DecorationPosition.foreground,
          child: row,
        );
      },
    );
  }

  Widget _folderList(BuildContext context) {
    final lib = _library;
    final s = Strings.of(context);
    final query = lib.directory ? _search.text.trim() : '';
    final children = lib.children(lib.folder, query: query);
    final unfiled =
        lib.directory &&
        (query.isEmpty ||
            s.notesUnfiled.toLowerCase().contains(query.toLowerCase()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(
          context,
          lib.directory ? s.notesMyFolders : s.notesSubfolders,
          _sort(folders: true),
        ),
        if (_search.text.isEmpty && lib.canReorderFolders(lib.folder))
          ReorderableListView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: children.length,
            itemBuilder: (context, index) => Padding(
              key: ValueKey(children[index].id),
              padding: const EdgeInsets.only(bottom: 4),
              child: _folderRow(
                context,
                children[index],
                handle: _handle(
                  context,
                  index,
                  'folder-drag-${children[index].id}',
                ),
              ),
            ),
            onReorderItem: (from, to) => _reorderFolders(children, from, to),
          )
        else
          for (final f in children) ...[
            _folderRow(
              context,
              f,
              path: query.isEmpty ? null : _folderPath(lib.folders, f),
            ),
            const SizedBox(height: 4),
          ],
        if (unfiled) _folderRow(context, null),
        if (!unfiled && children.isEmpty)
          Padding(
            padding: const EdgeInsets.all(18),
            child: Text(s.notesNoResults, textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _sidebar(BuildContext context) {
    final p = context.palette;
    final lib = _library;
    return SizedBox(
      width: 258,
      child: ListView(
        primary: false,
        padding: EdgeInsets.fromLTRB(
          10,
          6,
          10,
          JournalTabs.contentInset(context),
        ),
        children: [
          Row(
            children: [
              Expanded(child: Text(_strings!.notesMyFolders, style: p.label)),
              IconButton(
                key: const ValueKey('tree-folder-create'),
                tooltip: _strings!.notesNewFolder,
                onPressed: () => _folderAction(_FolderAction.create),
                icon: Icon(Icons.create_new_folder_outlined, color: p.accent),
              ),
            ],
          ),
          for (final (f, depth) in lib.tree()) _treeRow(context, f, depth),
          _folderRow(context, null, tree: true),
          Divider(height: 26, color: p.border),
          _archive(true),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, int index) {
    final lib = _library;
    final item = _items[index];
    final note = item.note;
    final s = _strings!;
    final scope = _currentScope;
    final searching = _search.text.isNotEmpty;
    final start =
        index == 0 || (_items[index - 1].pinned != item.pinned && !searching);
    final pinned = item.pinned && !searching;
    final group =
        (_scope != null || lib.byDay && pinned || index > 0 && !lib.byDay) &&
        lib.sort != NoteSort.manual;
    final area = note == null
        ? null
        : lib.areas.where((a) => note.links.areas.contains(a.id)).firstOrNull;
    return Column(
      key: ValueKey(item.key),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (start && group)
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 10),
            child: Text(
              searching
                  ? s.notesResults
                  : pinned
                  ? s.notesPinned
                  : lib.sort == NoteSort.newest
                  ? s.notesRecent
                  : s.notesAll,
              style: context.palette.label,
            ),
          ),
        if (note == null)
          _SourceCard(
            source: item.source!,
            onOpen: () => _openSource(item.source!),
          )
        else
          Row(
            children: [
              Expanded(
                child: _NoteCard(
                  note: note,
                  folder: lib.folders[lib.filings[note.id]],
                  area: area == null ? null : areaTitle(s, area),
                  onOpen: () => _open(note),
                  onAction: (a) => _act(note, a),
                  choosing: widget.choosing,
                  canUnlink: scope != null && (!scope.isDay || !scope.allDates),
                ),
              ),
              if (_canReorderNotes)
                _handle(context, index, 'note-drag-${note.id}'),
            ],
          ),
        const SizedBox(height: 10),
      ],
    );
  }
}
