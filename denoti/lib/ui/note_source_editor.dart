import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show AreaNoteLimit, isAreaBeingEdited;
import 'area_style.dart';
import 'sync_editor.dart';

String noteSourceTitle(Strings s, NoteSource source) =>
    source.area == null ? s.note : areaTitle(s, source.area!);

Future<void> editNoteSource(
  BuildContext context,
  JournalStore store,
  NoteSource source,
) => withSyncEditor(
  store,
  () => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _SourceDialog(store, source),
  ),
);

class _SourceDialog extends StatefulWidget {
  const _SourceDialog(this.store, this.source);
  final JournalStore store;
  final NoteSource source;

  @override
  State<_SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends State<_SourceDialog> {
  late final _controller = TextEditingController(text: widget.source.body);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    try {
      if (widget.store.updateNoteSource(widget.source, _controller.text)) {
        Navigator.pop(context);
      } else {
        setState(() => _error = s.syncStale);
      }
    } on Object {
      setState(() => _error = s.notesSaveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final source = widget.source;
    final readOnly =
        !source.editable ||
        isAreaBeingEdited(widget.store, source.day, source.areaId);
    final changed = _controller.text != source.body;
    final deleting = _controller.text.trim().isEmpty;
    final title = noteSourceTitle(s, source);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final size = MediaQuery.sizeOf(context);
    final height = size.height - keyboard;
    final compact = keyboard > 0 && height < 440;
    final stacked =
        size.width < 440 && MediaQuery.textScalerOf(context).scale(16) > 20;
    // Reserve space for the actions without turning a multiline editor into
    // a single-line field that would strip line breaks on the next keystroke.
    final editorHeight = (height - (stacked ? 140 : 84)).clamp(58.0, 400.0);
    return PopScope(
      canPop: !changed,
      child: AlertDialog(
        key: const ValueKey('note-source-dialog'),
        backgroundColor: palette.surface,
        insetPadding: EdgeInsets.all(compact ? 6 : 12),
        scrollable: true,
        titlePadding: compact ? EdgeInsets.zero : null,
        contentPadding: compact ? const EdgeInsets.all(8) : null,
        actionsPadding: compact ? const EdgeInsets.fromLTRB(8, 0, 8, 8) : null,
        title: compact
            ? const SizedBox.shrink()
            : Text(title, style: palette.pageTitle(21)),
        content: SizedBox(
          width: 500,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact) ...[
                Text(
                  [
                    DateFormat.yMMMMd(s.localeName).format(source.day),
                    if (source.areaId == 'love') s.localOnly,
                    if (readOnly) s.dayReadOnly,
                  ].join(' · '),
                  style: TextStyle(color: palette.muted),
                ),
                const SizedBox(height: 14),
              ],
              Semantics(
                label: title,
                child: TextField(
                  key: const ValueKey('note-source-body'),
                  controller: _controller,
                  readOnly: readOnly,
                  minLines: compact ? 1 : 4,
                  maxLines: 10,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: source.area == null
                      ? null
                      : const [AreaNoteLimit()],
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: palette.text,
                  ),
                  cursorColor: palette.accent,
                  decoration: InputDecoration(
                    isDense: compact,
                    constraints: compact
                        ? BoxConstraints(maxHeight: editorHeight)
                        : null,
                    contentPadding: compact ? const EdgeInsets.all(8) : null,
                    filled: true,
                    fillColor: palette.field,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    errorText: _error,
                    errorMaxLines: 5,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
              ),
              if (!source.editable) ...[
                const SizedBox(height: 10),
                Text(s.dayReadOnlyHint, style: TextStyle(color: palette.muted)),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(changed ? s.cancel : s.close),
          ),
          if (!readOnly)
            FilledButton(
              key: const ValueKey('note-source-save'),
              style: FilledButton.styleFrom(
                backgroundColor: deleting ? palette.danger : palette.accent,
                foregroundColor: palette.onAccent,
                minimumSize: const Size(72, 48),
              ),
              onPressed: changed ? _save : null,
              child: Text(deleting ? s.notesDelete : s.save),
            ),
        ],
      ),
    );
  }
}
