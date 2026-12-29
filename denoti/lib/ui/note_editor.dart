part of 'notes_page.dart';

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.store,
    required this.initial,
    required this.origin,
    this.folder,
    this.initialLinks,
  });
  final JournalStore store;
  final JournalNote? initial;
  final _NoteScope? origin;
  final NoteFolder? folder;
  final NoteLinks? initialLinks;

  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

enum _SaveState { idle, pending, failed, empty, erasedDraft }

class _NoteEditorState extends State<_NoteEditor> with WidgetsBindingObserver {
  late JournalNote? _saved = widget.initial;
  late NoteFolder? _folder = widget.folder;
  late NoteLinks _links =
      _saved?.links ??
      widget.initialLinks ??
      widget.origin?.initialLinks ??
      const NoteLinks();
  late bool _creating = widget.initial == null;
  late bool _editing = _creating;
  late final _title = TextEditingController(text: _saved?.title);
  late final _body = _NoteBodyController(text: _saved?.body);
  late final _history = _NoteHistory(_title, _body);
  final _titleFocus = FocusNode();
  bool _large = false;
  final _scroll = ScrollController();
  final _bodyFocus = FocusNode();
  Timer? _timer;
  _SaveState _state = _SaveState.idle;
  bool _leaving = false;
  bool _holdingSync = false;

  bool get _blank => _title.text.trim().isEmpty && _body.text.trim().isEmpty;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    syncUpdates(widget.store).addListener(_refreshReader);
    _updateSyncPause();
  }

  // Reading and editing share a route. Only a draft needs a stable snapshot.
  void _updateSyncPause() {
    final hold = !_leaving && (_editing || _state != _SaveState.idle);
    if (_holdingSync == hold) return;
    _holdingSync = hold;
    syncEditors(widget.store).value += hold ? 1 : -1;
  }

  bool _refreshReader() {
    if (_leaving || !mounted) return false;
    if (_editing || _state != _SaveState.idle) return true;
    try {
      final current = widget.store.noteById(_saved!.id);
      if (current == null) {
        // A linked list or picker may be above the deleted note.
        final route = ModalRoute.of(context)!;
        if (route.isCurrent) {
          _exit();
        } else if (route.isActive) {
          _leaving = true;
          Navigator.of(context).removeRoute(route);
        }
        return false;
      }
      final folder = widget.store.noteFolderLabel(current.id);
      _history.load(current);
      setState(() {
        _saved = current;
        _links = current.links;
        _folder = folder;
      });
      return true;
    } on Object {
      _reportError(context);
      return false;
    }
  }

  @override
  Future<AppExitResponse> didRequestAppExit() async =>
      _flush(closing: true) ? AppExitResponse.exit : AppExitResponse.cancel;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _state == _SaveState.pending) {
      _flush();
    }
  }

  @override
  void dispose() {
    syncUpdates(widget.store).removeListener(_refreshReader);
    _leaving = true;
    _updateSyncPause();
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _scroll.dispose();
    _history.dispose();
    _titleFocus.dispose();
    _title.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _timer?.cancel();
    if (_state != _SaveState.pending) {
      setState(() => _state = _SaveState.pending);
    }
    _timer = Timer(const Duration(milliseconds: 400), _flush);
  }

  void _updateLinks(NoteLinks original, NoteLinks value) {
    if (!_refreshReader()) return;
    if (value == _links) return;
    if (_links != original) {
      _reportError(context);
      return;
    }
    setState(() {
      _links = value;
      _state = _SaveState.pending;
    });
    _flush();
  }

  bool _flush({bool closing = false}) {
    _timer?.cancel();
    if (_leaving || _state == _SaveState.idle) return true;
    try {
      if (_blank) {
        if (_creating && _saved != null) {
          // Only abandon an erased draft when its creator leaves the editor.
          if (!closing) {
            setState(() => _state = _SaveState.erasedDraft);
            return false;
          }
          widget.store.deleteNote(_saved!.id);
          _saved = null;
        }
        final empty = _saved == null;
        setState(() => _state = empty ? _SaveState.idle : _SaveState.empty);
        return empty;
      }
      final note = widget.store.saveNote(
        id: _saved?.id,
        initialFolderId: _saved == null ? _folder?.id : null,
        title: _title.text,
        body: _body.text,
        links: _links,
      );
      setState(() {
        _saved = note;
        _links = note.links;
        _state = _SaveState.idle;
      });
      return true;
    } on Object {
      setState(() => _state = _SaveState.failed);
      return false;
    } finally {
      _updateSyncPause();
    }
  }

  void _exit() {
    if (_leaving) return;
    _timer?.cancel();
    _leaving = true;
    Navigator.of(context).pop();
  }

  void _back() {
    if (_flush(closing: true)) _exit();
  }

  void _done() {
    if (!_flush(closing: true)) return;
    if (_saved == null) {
      _exit();
      return;
    }
    FocusScope.of(context).unfocus();
    _scroll.jumpTo(0);
    setState(() {
      _editing = false;
      _creating = false;
    });
    _updateSyncPause();
  }

  void _selectMode(_NoteMode mode) {
    if (mode == _NoteMode.read) {
      if (!_blank) _done();
      return;
    }
    // The shell may still be batching the latest incoming change.
    if (!_refreshReader()) return;
    setState(() {
      _editing = true;
      _body.source = mode == _NoteMode.markdown;
    });
    _updateSyncPause();
  }

  void _format(NoteFormat format) {
    final next = formatNote(_body.value, format);
    if (next != _body.value) {
      _history.command(next);
      _changed(next.text);
    }
    _bodyFocus.requestFocus();
  }

  void _restore({required bool redo}) {
    final title = _history.restore(redo: redo);
    if (title == null) return;
    (title ? _titleFocus : _bodyFocus).requestFocus();
    _changed('');
  }

  void _toggleCheck(String displayedBody, int offset) {
    if (!_refreshReader() || _body.text != displayedBody) return;
    final text = _body.document.toggle(offset);
    if (_leaving || text == _body.text) return;
    _history.command(
      _body.value.copyWith(text: text, composing: TextRange.empty),
    );
    _state = _SaveState.pending;
    _flush();
  }

  void _openTask(NoteTaskLink link) {
    try {
      final item = widget.store.noteTaskOccurrence(
        link,
        preferredDay: widget.origin?.day ?? _links.days.singleOrNull,
      );
      if (item != null) {
        _openScope(
          _NoteScope.task(
            _TaskTarget(item),
            series: link.day == null && item.supportsNoteOccurrences,
          ),
        );
        return;
      }
      final plan = widget.store.noteTask(link);
      if (link.day == null && plan != null) {
        _openScope(_NoteScope.task(_TaskTarget.ended(link.planId, plan)));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.of(context).notesTaskUnavailable)),
      );
    } on Object {
      _reportError(context);
    }
  }

  void _openArea(Area area) {
    final origin = widget.origin;
    final selected = origin?.filterDay;
    final day = origin == null
        ? _links.days.singleOrNull
        : _links.days.contains(selected)
        ? selected
        : null;
    _openScope(
      _NoteScope(
        day ?? origin?.day ?? JournalClock.now(),
        area: area,
        allDates: day == null,
      ),
    );
  }

  Future<void> _openScope(_NoteScope scope) async {
    if (_leaving || _editing || !_flush()) return;
    if (widget.origin != null) {
      // Reuse the filtered list under this editor instead of stacking more routes.
      _leaving = true;
      Navigator.pop(context, scope);
      return;
    }
    final id = _saved!.id;
    await _showNotes(context, widget.store, scope, returnToNote: id);
    _refreshReader();
  }

  Future<void> _chooseFolder() async {
    if (_leaving || !_flush()) return;
    try {
      final store = widget.store;
      final choice = await _pickFolder(context, store, selected: _folder?.id);
      if (!mounted || _leaving || choice == null) return;
      final target = choice.id == null
          ? null
          : store.noteFolders().firstWhere((f) => f.id == choice.id);
      if (_saved case final note?) store.moveNoteToFolder(note.id, choice.id);
      setState(() => _folder = target);
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Future<void> _action(_NoteAction action) async {
    if (!_refreshReader()) return;
    if (action == _NoteAction.move) return _chooseFolder();
    if (action == _NoteAction.export) {
      if (!_leaving && _flush()) await _showExport(context, _saved!);
      return;
    }
    final note = _saved!;
    try {
      if (action == _NoteAction.delete) {
        if (!await _confirmRemoval(context) || !mounted || _leaving) return;
        widget.store.deleteNote(note.id);
        _exit();
      } else {
        widget.store.setNotePinned(note.id, !note.pinned);
        final updated = widget.store.noteById(note.id)!;
        setState(() => _saved = updated);
      }
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Widget _writing(BuildContext context, Widget links) {
    final palette = context.palette;
    final s = Strings.of(context);
    final source = _body.source;
    final input = TextField(
      key: const ValueKey('note-body'),
      controller: _body,
      focusNode: _bodyFocus,
      autofocus: true,
      keyboardType: TextInputType.multiline,
      minLines: 10,
      maxLines: null,
      textCapitalization: source
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      autocorrect: !source,
      enableSuggestions: !source,
      smartQuotesType: SmartQuotesType.disabled,
      smartDashesType: SmartDashesType.disabled,
      onChanged: _changed,
      inputFormatters: const [NoteListFormatter()],
      style: source ? palette.mono : palette.bodyStyle,
      decoration: InputDecoration.collapsed(
        hintText: s.notesBody,
        hintStyle: (source ? palette.mono : palette.bodyStyle).copyWith(
          color: palette.faint,
        ),
      ),
    );
    return Actions(
      actions: {
        UndoTextIntent: CallbackAction<UndoTextIntent>(
          onInvoke: (_) => _restore(redo: false),
        ),
        RedoTextIntent: CallbackAction<RedoTextIntent>(
          onInvoke: (_) => _restore(redo: true),
        ),
      },
      child: SingleChildScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListenableBuilder(
              listenable: _history,
              builder: (context, _) => _NoteModes(
                source: source,
                onSelect: _selectMode,
                canRead: !_blank,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              key: const ValueKey('note-title'),
              controller: _title,
              focusNode: _titleFocus,
              style: source
                  ? palette.mono.copyWith(
                      fontSize: 19,
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    )
                  : palette.heading,
              maxLines: null,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _changed,
              onSubmitted: (_) => _bodyFocus.requestFocus(),
              decoration: InputDecoration.collapsed(
                hintText: s.notesTitle,
                hintStyle: (source ? palette.mono : palette.heading).copyWith(
                  color: palette.faint,
                ),
              ),
            ),
            const SizedBox(height: 16),
            links,
            const SizedBox(height: 22),
            CallbackShortcuts(
              bindings: {
                for (final meta in [false, true])
                  for (final (key, format) in [
                    (LogicalKeyboardKey.keyB, NoteFormat.bold),
                    (LogicalKeyboardKey.keyI, NoteFormat.italic),
                    (LogicalKeyboardKey.keyE, NoteFormat.code),
                  ])
                    SingleActivator(key, meta: meta, control: !meta): () =>
                        _format(format),
              },
              child: input,
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, {required bool compact}) {
    final palette = context.palette;
    final s = Strings.of(context);
    final note = _saved;
    return TextFieldTapRegion(
      child: Padding(
        padding: compact
            ? const EdgeInsetsDirectional.fromSTEB(0, 0, 6, 2)
            : const EdgeInsetsDirectional.fromSTEB(4, 6, 16, 10),
        child: Row(
          children: [
            if (compact)
              IconButton(
                key: const ValueKey('note-back'),
                tooltip: s.notes,
                onPressed: _back,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 19,
                  color: palette.accent,
                ),
              )
            else
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('note-back'),
                    onPressed: _back,
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 19,
                      color: palette.accent,
                    ),
                    label: Text(
                      s.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: palette.label.copyWith(color: palette.accent),
                    ),
                  ),
                ),
              ),
            if (_editing) ...[
              ListenableBuilder(
                listenable: _history,
                builder: (context, child) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: const ValueKey('note-undo'),
                      tooltip: s.notesUndo,
                      onPressed: _history.canUndo
                          ? () => _restore(redo: false)
                          : null,
                      icon: const Icon(Icons.undo_rounded),
                    ),
                    IconButton(
                      key: const ValueKey('note-redo'),
                      tooltip: s.notesRedo,
                      onPressed: _history.canRedo
                          ? () => _restore(redo: true)
                          : null,
                      icon: const Icon(Icons.redo_rounded),
                    ),
                  ],
                ),
              ),
              if (compact)
                Expanded(
                  flex: 3,
                  child: _NoteToolbar(
                    controller: _body,
                    onFormat: _format,
                    compact: true,
                  ),
                ),
              const SizedBox(width: 6),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton(
                    key: const ValueKey('note-done'),
                    onPressed: _done,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accent,
                      foregroundColor: palette.onAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: const Size(80, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      s.done,
                      style: palette.label.copyWith(color: palette.onAccent),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ] else if (note != null) ...[
              IconButton(
                key: const ValueKey('note-read-size'),
                tooltip: _large ? s.notesNormalText : s.notesLargerText,
                isSelected: _large,
                style: IconButton.styleFrom(
                  foregroundColor: _large ? palette.accent : palette.muted,
                  backgroundColor: _large ? palette.softAccent : null,
                ),
                onPressed: () => setState(() => _large = !_large),
                icon: const Icon(Icons.text_fields_rounded),
              ),
              IconButton(
                key: const ValueKey('note-mode-markdown'),
                tooltip: 'Markdown',
                icon: Icon(Icons.code_rounded, color: palette.muted),
                onPressed: () => _selectMode(_NoteMode.markdown),
              ),
              _NoteMenu(note: note, onAction: _action),
              const SizedBox(width: 4),
              _PrimaryIcon(
                key: const ValueKey('note-edit'),
                icon: Icons.edit_outlined,
                label: s.notesEdit,
                onPressed: () => _selectMode(_NoteMode.text),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final note = _saved;
    final error = _state == _SaveState.failed || _state == _SaveState.empty;
    final displayedLinks = _links;
    final links = NoteLinksBar(
      store: widget.store,
      links: displayedLinks,
      onChanged: (value) => _updateLinks(displayedLinks, value),
      folder: _folder,
      onFolder: _chooseFolder,
      onOpenDay: _editing ? null : (day) => _openScope(_NoteScope(day)),
      onOpenArea: _editing ? null : _openArea,
      onOpenTask: _editing ? null : _openTask,
    );
    final usableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom -
        MediaQuery.paddingOf(context).vertical;
    final compact =
        _editing &&
        usableHeight < 250 &&
        MediaQuery.sizeOf(context).width -
                MediaQuery.paddingOf(context).horizontal >=
            500;
    return PopScope<_NoteScope>(
      canPop: _state == _SaveState.idle,
      onPopInvokedWithResult: (popped, _) {
        if (popped) {
          _leaving = true;
          _updateSyncPause();
        } else {
          _back();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: Column(
                children: [
                  _header(context, compact: compact),
                  Expanded(
                    child: _editing
                        ? _writing(context, links)
                        : _NoteReader(
                            note: note!,
                            document: _body.document,
                            links: links,
                            scroll: _scroll,
                            large: _large,
                            onToggle: (offset) =>
                                _toggleCheck(note.body, offset),
                          ),
                  ),
                  if (error)
                    Material(
                      color: palette.surface,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight:
                              usableHeight.clamp(0, double.infinity) * .33,
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _state == _SaveState.empty
                                    ? s.notesEmptyError
                                    : s.notesSaveError,
                                style: palette.label.copyWith(
                                  fontSize: 14,
                                  color: palette.danger,
                                ),
                              ),
                              Wrap(
                                alignment: WrapAlignment.end,
                                children: [
                                  TextButton(
                                    key: const ValueKey('note-discard'),
                                    onPressed: _exit,
                                    child: Text(s.dayDiscard),
                                  ),
                                  if (_state == _SaveState.failed)
                                    TextButton(
                                      key: const ValueKey('note-retry'),
                                      onPressed: _backOrRetry,
                                      child: Text(s.retry),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (_editing &&
                      usableHeight > 330 &&
                      _state != _SaveState.erasedDraft &&
                      (note != null || _state == _SaveState.pending))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
                      child: Row(
                        children: [
                          Icon(
                            _state == _SaveState.pending
                                ? Icons.schedule_rounded
                                : Icons.done_all_rounded,
                            color: _state == _SaveState.pending
                                ? palette.faint
                                : palette.mint,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _state == _SaveState.pending
                                  ? s.notesSaving
                                  : s.savedState,
                              style: palette.meta.copyWith(
                                color: palette.muted,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_editing && !compact && !error && usableHeight > 178)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: _NoteToolbar(controller: _body, onFormat: _format),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _backOrRetry() {
    if (_blank && _creating) {
      _back();
    } else {
      _flush();
    }
  }
}
