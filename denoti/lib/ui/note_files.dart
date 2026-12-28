part of 'notes_page.dart';

const _fileChannel = MethodChannel('app.denoti.journal/markdown');

Future<JournalNote?> _pickMarkdown(
  BuildContext context,
  JournalStore store,
  List<JournalNote> notes, {
  required String? folderId,
  required NoteLinks links,
}) async {
  while (context.mounted) {
    late final String name;
    late final MarkdownFile file;
    try {
      final picked = await _fileChannel.invokeMapMethod<String, Object?>(
        'pick',
      );
      if (picked == null) return null;
      name = picked['name'] as String;
      file = MarkdownFile.decode(name, picked['bytes'] as Uint8List);
    } on Object catch (error) {
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
        return null;
      }
      final retry = await _fileError(context, error);
      if (!retry) return null;
      continue;
    }
    if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
      return null;
    }
    final duplicate = notes.any(
      (n) => n.title == file.title && n.body == file.body,
    );
    return Navigator.of(context).push<JournalNote>(
      MaterialPageRoute(
        builder: (_) => _ImportPreview(
          name: name,
          file: file,
          store: store,
          duplicate: duplicate,
          folderId: folderId,
          links: links,
        ),
      ),
    );
  }
  return null;
}

Future<bool> _fileError(BuildContext context, Object error) async {
  final s = Strings.of(context);
  final message = switch (error) {
    MarkdownFileIssue.tooLarge ||
    PlatformException(code: 'tooLarge') => s.notesFileTooLarge,
    MarkdownFileIssue.invalid ||
    PlatformException(code: 'unsupported') => s.notesFileInvalid,
    MarkdownFileIssue.empty => s.notesFileEmpty,
    MissingPluginException() => s.notesFileUnsupported,
    _ => s.notesFileReadError,
  };
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: dialog.palette.surface,
          scrollable: true,
          icon: Icon(
            Icons.description_outlined,
            color: dialog.palette.danger,
            size: 36,
          ),
          title: Text(
            s.notesFileReadError,
            style: dialog.palette.heading.copyWith(fontSize: 20),
          ),
          content: message == s.notesFileReadError
              ? null
              : Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: dialog.palette.muted, height: 1.5),
                ),
          actions: [
            TextButton(
              key: const ValueKey('note-file-cancel'),
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            if (error is! MissingPluginException)
              TextButton(
                key: const ValueKey('note-file-repick'),
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(s.notesFileChooseAnother),
              ),
          ],
        ),
      ) ??
      false;
}

class _ImportPreview extends StatefulWidget {
  const _ImportPreview({
    required this.name,
    required this.file,
    required this.store,
    required this.duplicate,
    required this.folderId,
    required this.links,
  });
  final String name;
  final MarkdownFile file;
  final JournalStore store;
  final bool duplicate;
  final String? folderId;
  final NoteLinks links;

  @override
  State<_ImportPreview> createState() => _ImportPreviewState();
}

class _ImportPreviewState extends State<_ImportPreview> {
  late final _document = NoteMarkdown.parse(widget.file.body);
  bool _adding = false;

  void _add() {
    if (_adding || ModalRoute.of(context)?.isCurrent != true) return;
    _adding = true;
    final JournalNote note;
    try {
      note = widget.store.saveNote(
        title: widget.file.title,
        body: widget.file.body,
        links: widget.links,
        initialFolderId: widget.folderId,
      );
    } on Object {
      _adding = false;
      _reportError(context);
      return;
    }
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 10, 20, 12),
                  child: Row(
                    children: [
                      _FileClose(),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.description_outlined,
                        color: palette.accent,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              style: palette.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.notesFilePreview,
                              style: palette.meta.copyWith(color: palette.mint),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: palette.border),
                Expanded(
                  child: _NoteReader.preview(
                    previewTitle: widget.file.title,
                    document: _document,
                  ),
                ),
                Divider(height: 1, color: palette.border),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .4,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _FileHint(
                          text: widget.duplicate
                              ? s.notesFileDuplicate
                              : s.notesFileCopyHint,
                          icon: widget.duplicate
                              ? Icons.info_outline_rounded
                              : Icons.copy_rounded,
                          color: widget.duplicate ? palette.gold : palette.mint,
                        ),
                        const SizedBox(height: 16),
                        _FileButton(
                          key: const ValueKey('note-import-confirm'),
                          icon: Icons.add_rounded,
                          label: s.notesFileAdd,
                          onPressed: _add,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showExport(
  BuildContext context,
  JournalNote note, {
  bool fromList = false,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _MarkdownExport(
      file: MarkdownFile.fromNote(title: note.title, body: note.body),
      fromList: fromList,
    ),
  );
}

class _MarkdownExport extends StatefulWidget {
  const _MarkdownExport({required this.file, required this.fromList});
  final MarkdownFile file;
  final bool fromList;

  @override
  State<_MarkdownExport> createState() => _MarkdownExportState();
}

class _MarkdownExportState extends State<_MarkdownExport> {
  late final _name = TextEditingController(text: widget.file.suggestedName);
  String? _saved;
  bool _busy = false, _failed = false, _unsupported = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || _saved != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _failed = false;
    });
    final name = MarkdownFile.safeName(_name.text);
    _name.text = name;
    try {
      _saved = await _fileChannel.invokeMethod<String>('save', {
        'name': name,
        'bytes': widget.file.encode(),
      });
    } on Object catch (error) {
      _unsupported = error is MissingPluginException;
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_saved case final saved?) ...[
                const SizedBox(height: 12),
                Icon(Icons.check_circle_rounded, color: palette.mint, size: 54),
                const SizedBox(height: 14),
                Text(
                  s.notesFileSaved,
                  style: palette.heading.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  saved,
                  style: palette.label.copyWith(color: palette.muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _FileButton(
                  key: const ValueKey('note-file-back'),
                  icon: Icons.done_rounded,
                  label: widget.fromList ? s.notes : s.notesFileBack,
                  onPressed: () => Navigator.pop(context),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.notesFileExportTitle,
                        style: palette.heading.copyWith(fontSize: 22),
                      ),
                    ),
                    _FileClose(disabled: _busy),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const ValueKey('note-export-name'),
                  controller: _name,
                  enabled: !_busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: (_) => _save(),
                  decoration: InputDecoration(
                    labelText: s.notesFileName,
                    prefixIcon: Icon(
                      Icons.description_outlined,
                      color: palette.accent,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    helperText: 'Markdown  ·  UTF-8',
                    helperStyle: palette.meta,
                  ),
                ),
                const SizedBox(height: 20),
                _FileHint(
                  text: s.notesFileExportHint,
                  icon: Icons.lock_open_rounded,
                ),
                if (_failed) ...[
                  const SizedBox(height: 14),
                  _FileHint(
                    text: _unsupported
                        ? s.notesFileUnsupported
                        : s.notesFileWriteError,
                    icon: Icons.error_outline_rounded,
                    color: palette.danger,
                  ),
                ],
                const SizedBox(height: 20),
                _FileButton(
                  key: const ValueKey('note-export-save'),
                  icon: Icons.save_alt_rounded,
                  label: s.notesExportFile,
                  onPressed: _busy || _unsupported ? null : _save,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FileClose extends StatelessWidget {
  const _FileClose({this.disabled = false})
    : super(key: const ValueKey('note-file-cancel'));
  final bool disabled;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Strings.of(context).cancel,
    onPressed: disabled ? null : () => Navigator.pop(context),
    icon: Icon(Icons.close_rounded, color: context.palette.muted),
  );
}

class _FileHint extends StatelessWidget {
  const _FileHint({required this.text, required this.icon, this.color});
  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color ?? context.palette.accent, size: 20),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: context.palette.meta.copyWith(
            color: color ?? context.palette.muted,
            height: 1.5,
            fontSize: 14,
          ),
        ),
      ),
    ],
  );
}

class _FileButton extends StatelessWidget {
  const _FileButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      backgroundColor: context.palette.accent,
      foregroundColor: context.palette.onAccent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    icon: Icon(icon, size: 22),
    label: Text(
      label,
      textAlign: TextAlign.center,
      style: context.palette.label.copyWith(color: context.palette.onAccent),
    ),
  );
}
