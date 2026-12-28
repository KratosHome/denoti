part of 'sync_conflicts.dart';

class _NoteResolution extends StatefulWidget {
  const _NoteResolution({
    required this.sync,
    required this.conflict,
    required this.preview,
    required this.keepBoth,
    required this.onConfirm,
  });

  final JournalSync sync;
  final SyncConflict conflict;
  final SyncNotePreview preview;
  final bool keepBoth;
  final Future<void> Function(String? text) onConfirm;

  @override
  State<_NoteResolution> createState() => _NoteResolutionState();
}

class _NoteResolutionState extends State<_NoteResolution> {
  bool get _title => widget.preview.field == 'title';
  late final _text = TextEditingController(
    text: widget.keepBoth
        ? null
        : widget.preview.versions
              .map((v) => _title ? v.title : v.body)
              .toSet()
              .where((value) => value.isNotEmpty)
              .join(_title ? ' · ' : '\n\n'),
  );
  late bool _previewing = widget.keepBoth;
  bool _saving = false;
  bool _stale = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _preview(Strings s) {
    FocusScope.of(context).unfocus();
    final other = _title ? widget.preview.body : widget.preview.title;
    setState(() {
      _error = _text.text.trim().isEmpty && other.trim().isEmpty
          ? s.notesEmptyError
          : null;
      _previewing = _error == null;
    });
  }

  Future<void> _confirm(Strings s) async {
    if (_saving) return;
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await widget.onConfirm(widget.keepBoth ? null : _text.text);
      if (mounted) Navigator.pop(context, true);
    } on StateError {
      if (!mounted) return;
      if (widget.keepBoth) {
        Navigator.pop(context, false);
      } else {
        // Never discard a draft or apply it to versions the author hasn't seen.
        setState(() {
          _saving = false;
          _previewing = false;
          _stale = true;
          _error = s.syncStale;
        });
      }
    } on Object {
      // Keep the edited text available if local persistence fails.
      if (mounted) {
        setState(() {
          _saving = false;
          _error = s.saveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final preview = widget.preview;
    final both = widget.keepBoth;
    final versions = both
        ? preview.versions
        : [
            (
              title: _title ? _text.text : preview.title,
              body: _title ? preview.body : _text.text,
            ),
          ];
    final canEdit = _previewing && !both;
    return PopScope<bool>(
      canPop: !_saving && !canEdit,
      onPopInvokedWithResult: (popped, _) {
        if (popped || _saving || !canEdit) return;
        setState(() {
          _previewing = false;
          _error = null;
        });
      },
      child: AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          both ? s.syncKeepBoth : s.syncMergeManually,
          style: _heading,
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (!_previewing)
                TextField(
                  key: const ValueKey('sync-merge-text'),
                  controller: _text,
                  readOnly: _stale,
                  minLines: _title ? 1 : 4,
                  maxLines: _title ? 1 : 10,
                  decoration: InputDecoration(
                    labelText: _field(s, widget.conflict),
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                )
              else ...[
                Text(s.syncPreview, style: TextStyle(color: p.accent)),
                for (final (index, version) in versions.indexed)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: p.raised,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        if (both)
                          Text(
                            index == 0 ? s.syncOriginal : s.syncCopy,
                            style: TextStyle(
                              color: p.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (version.title.isNotEmpty)
                          Text(
                            version.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        if (version.body.isNotEmpty) Text(version.body),
                      ],
                    ),
                  ),
                if (preview.pinned) Text(s.notesPinned),
                Text(s.syncLinks, style: TextStyle(color: p.accent)),
                if (preview.links.isEmpty && !preview.hasLocalRelationship)
                  Text(s.syncNoLinks),
                for (final link in preview.links.entries)
                  Text(
                    [
                      switch (link.key) {
                        'days' => s.notesForDay,
                        'areas' => s.notesForArea,
                        _ => s.notesForTask,
                      },
                      _displayValue(
                        context,
                        widget.sync,
                        widget.conflict,
                        link.value,
                        linkField: link.key,
                      ),
                    ].join(' · '),
                  ),
                if (preview.hasLocalRelationship)
                  Text('${s.love} · ${s.syncLocalVersion}'),
              ],
              if (_error case final error?)
                Semantics(
                  liveRegion: true,
                  child: Text(error, style: TextStyle(color: p.danger)),
                ),
              if (_saving) const LinearProgressIndicator(),
            ],
          ),
        ),
        actions: [
          if (!_stale)
            TextButton(
              onPressed: _saving ? null : () => Navigator.maybePop(context),
              child: Text(canEdit ? s.back : s.cancel),
            ),
          if (_stale)
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.syncCompare, textAlign: TextAlign.center),
            )
          else if (_previewing)
            FilledButton(
              key: const ValueKey('sync-confirm'),
              onPressed: _saving ? null : () => _confirm(s),
              child: Text(s.confirm, textAlign: TextAlign.center),
            )
          else
            FilledButton(
              key: const ValueKey('sync-preview'),
              onPressed: () => _preview(s),
              child: Text(s.syncPreview, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }
}
