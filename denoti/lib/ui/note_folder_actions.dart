part of 'notes_page.dart';

enum _FolderAction { create, rename, move, delete }

String _folderPath(Map<String, NoteFolder> folders, NoteFolder folder) {
  final names = [folder.name];
  var parent = folders[folder.parentId];
  while (parent != null) {
    names.add(parent.name);
    parent = folders[parent.parentId];
  }
  return names.reversed.join(' / ');
}

typedef _FolderDetails = ({String name, int? color});

Future<_FolderDetails?> _folderDetails(
  BuildContext context, {
  NoteFolder? initial,
}) {
  final s = Strings.of(context);
  var name = initial?.name ?? '';
  var color = initial?.color;
  return showDialog<_FolderDetails>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, refresh) {
        void save() {
          if (name.trim().isEmpty) return;
          Navigator.pop(dialog, (name: name.trim(), color: color));
        }

        final title = initial == null ? s.notesNewFolder : s.notesEditFolder;
        final short =
            MediaQuery.sizeOf(context).height -
                MediaQuery.viewInsetsOf(context).bottom <
            400;
        return AlertDialog(
          backgroundColor: context.palette.surface,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          scrollable: true,
          semanticLabel: short ? title : null,
          title: short ? const SizedBox.shrink() : Text(title),
          titlePadding: short ? EdgeInsets.zero : null,
          contentPadding: short
              ? const EdgeInsets.fromLTRB(20, 12, 20, 8)
              : null,
          actionsPadding: short
              ? const EdgeInsets.fromLTRB(12, 0, 12, 8)
              : null,
          content: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('folder-name'),
                  autofocus: true,
                  initialValue: name,
                  maxLength: 120,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: s.notesFolderName,
                    counterText: short && name.length < 100 ? '' : null,
                  ),
                  onChanged: (value) => refresh(() => name = value),
                  onFieldSubmitted: (_) => save(),
                ),
                const SizedBox(height: 12),
                ColorChoicePicker(
                  title: s.notesFolderColor,
                  keyPrefix: 'folder-color',
                  value: color,
                  choices: {
                    for (final shade in FolderColor.values)
                      shade.index: (
                        shade.label(s),
                        shade.tint(context.palette),
                      ),
                  },
                  onChanged: (value) => refresh(() => color = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(s.cancel),
            ),
            FilledButton(
              key: const ValueKey('folder-save'),
              style: short
                  ? FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    )
                  : null,
              onPressed: name.trim().isEmpty ? null : save,
              child: Text(s.save),
            ),
          ],
        );
      },
    ),
  );
}

Future<bool> _deleteFolder(BuildContext context, NoteFolder folder) async {
  final s = Strings.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: dialog.palette.surface,
          scrollable: true,
          title: Text(s.notesDeleteFolder),
          content: Text('${folder.name}\n\n${s.notesDeleteFolderHint}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(s.cancel),
            ),
            TextButton(
              key: const ValueKey('folder-confirm-delete'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(
                MaterialLocalizations.of(context).deleteButtonTooltip,
                style: TextStyle(color: context.palette.danger),
              ),
            ),
          ],
        ),
      ) ??
      false;
}

// A null result means cancellation. A null destination explicitly unfiles.
typedef _Destination = ({String? id});
Future<_Destination?> _pickFolder(
  BuildContext context,
  JournalStore store, {
  String? selected,
  String? moving,
}) async {
  final s = Strings.of(context);
  final folders = {for (final f in store.noteFolders()) f.id: f};
  bool eligible(NoteFolder f) {
    if (moving == null) return true;
    NoteFolder? current = f;
    while (current != null) {
      if (current.id == moving) return false;
      current = folders[current.parentId];
    }
    return true;
  }

  final paths = {
    for (final f in folders.values.where(eligible))
      f.id: _folderPath(folders, f),
  };
  final choices = paths.keys.toList()
    ..sort((a, b) => noteNameKey(paths[a]!).compareTo(noteNameKey(paths[b]!)));
  var query = '';
  return showModalBottomSheet<_Destination>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    constraints: const BoxConstraints(maxWidth: 550),
    builder: (sheet) => StatefulBuilder(
      builder: (context, refresh) {
        final p = context.palette;
        final ids = <String?>[
          if (query.isEmpty) null,
          for (final id in choices)
            if (paths[id]!.toLowerCase().contains(query)) id,
        ];
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .74,
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                itemCount: ids.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                moving == null
                                    ? s.notesMove
                                    : s.notesMoveFolder,
                                style: p.heading.copyWith(fontSize: 20),
                              ),
                            ),
                            if (moving == null)
                              IconButton(
                                key: const ValueKey('folder-picker-create'),
                                tooltip: s.notesNewFolder,
                                icon: const Icon(
                                  Icons.create_new_folder_outlined,
                                ),
                                onPressed: () async {
                                  final details = await _folderDetails(sheet);
                                  if (details == null || !sheet.mounted) return;
                                  try {
                                    final id = store.createNoteFolder(
                                      details.name,
                                      color: details.color,
                                    );
                                    Navigator.pop(sheet, (id: id));
                                  } on Object {
                                    if (sheet.mounted) _reportError(sheet);
                                  }
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const ValueKey('folder-picker-search'),
                          decoration: _searchDecoration(
                            context,
                            s.notesFolderSearch,
                            null,
                          ),
                          onChanged: (v) =>
                              refresh(() => query = v.toLowerCase().trim()),
                        ),
                        if (ids.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(18),
                            child: Text(s.notesNoResults),
                          ),
                      ],
                    );
                  }
                  final id = ids[i - 1];
                  return ListTile(
                    key: ValueKey('folder-destination-${id ?? "none"}'),
                    leading: Icon(
                      id == null ? Icons.inbox_outlined : Icons.folder_outlined,
                      color: folders[id]?.tint(p) ?? p.accent,
                    ),
                    title: Text(
                      id == null
                          ? (moving == null ? s.notesUnfiled : s.notesMyFolders)
                          : paths[id]!,
                    ),
                    trailing: selected == id
                        ? Icon(Icons.check_rounded, color: p.mint)
                        : null,
                    onTap: () => Navigator.pop(sheet, (id: id)),
                  );
                },
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _FolderMenu extends StatelessWidget {
  const _FolderMenu({required this.folder, required this.onSelect});
  final NoteFolder folder;
  final ValueChanged<_FolderAction> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return PopupMenuButton<_FolderAction>(
      key: ValueKey('folder-menu-${folder.id}'),
      icon: Icon(Icons.more_horiz_rounded, color: p.muted),
      color: p.surface,
      onSelected: onSelect,
      itemBuilder: (_) => [
        for (final (action, label, icon) in [
          (
            _FolderAction.create,
            s.notesNewFolder,
            Icons.create_new_folder_outlined,
          ),
          (_FolderAction.rename, s.notesEditFolder, Icons.edit_outlined),
          (
            _FolderAction.move,
            s.notesMoveFolder,
            Icons.drive_file_move_outlined,
          ),
          (
            _FolderAction.delete,
            MaterialLocalizations.of(context).deleteButtonTooltip,
            Icons.delete_outline_rounded,
          ),
        ])
          PopupMenuItem(
            value: action,
            key: ValueKey('folder-${action.name}-action'),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: action == _FolderAction.delete ? p.danger : p.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Flexible(child: Text(label)),
              ],
            ),
          ),
      ],
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({
    required this.value,
    required this.onChange,
    this.canArrange = false,
    this.compact = false,
    this.folders = false,
  });
  final NoteSort value;
  final ValueChanged<NoteSort> onChange;
  final bool canArrange, compact, folders;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    IconData icon(NoteSort mode) => switch (mode) {
      NoteSort.name => Icons.sort_by_alpha_rounded,
      NoteSort.reverseName => Icons.south_rounded,
      NoteSort.manual => Icons.drag_indicator_rounded,
      NoteSort.oldest => Icons.history_rounded,
      NoteSort.newest => Icons.sort_rounded,
    };
    return PopupMenuButton<NoteSort>(
      key: ValueKey(folders ? 'folders-sort' : 'notes-sort'),
      color: p.surface,
      tooltip: value.label(s),
      onSelected: onChange,
      itemBuilder: (_) => [
        for (final mode in NoteSort.values)
          if (canArrange || mode != NoteSort.manual)
            PopupMenuItem(
              key: ValueKey('sort-${mode.name}'),
              value: mode,
              child: Row(
                children: [
                  Icon(icon(mode), size: 19, color: p.accent),
                  const SizedBox(width: 8),
                  Expanded(child: Text(mode.label(s))),
                  if (mode == value)
                    Icon(Icons.check_rounded, size: 18, color: p.mint),
                ],
              ),
            ),
      ],
      child: Container(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        width: compact ? 44 : null,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact) ...[
              Flexible(
                child: Text(
                  value.label(s),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.meta.copyWith(color: p.accent),
                ),
              ),
              const SizedBox(width: 5),
            ],
            Icon(icon(value), size: 19, color: p.accent),
          ],
        ),
      ),
    );
  }
}
