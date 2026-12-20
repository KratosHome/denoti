part of 'notes_page.dart';

extension _FormatAction on NoteFormat {
  (IconData, String) action(Strings s) => switch (this) {
    NoteFormat.plain => (Icons.format_clear_rounded, s.notesPlain),
    NoteFormat.heading => (Icons.title_rounded, s.notesHeading),
    NoteFormat.bold => (Icons.format_bold_rounded, s.notesBold),
    NoteFormat.italic => (Icons.format_italic_rounded, s.notesItalic),
    NoteFormat.bullets => (Icons.format_list_bulleted_rounded, s.notesBullets),
    NoteFormat.numbered => (
      Icons.format_list_numbered_rounded,
      s.notesNumbered,
    ),
    NoteFormat.checklist => (Icons.checklist_rounded, s.notesChecklist),
    NoteFormat.quote => (Icons.format_quote_rounded, s.notesQuote),
    NoteFormat.code => (Icons.code_rounded, s.notesCode),
    NoteFormat.strike => (Icons.format_strikethrough_rounded, s.notesStrike),
  };
}

class _NoteToolbar extends StatelessWidget {
  const _NoteToolbar({
    required this.controller,
    required this.onFormat,
    this.compact = false,
  });

  final TextEditingController controller;
  final ValueChanged<NoteFormat> onFormat;
  final bool compact;

  static const _quick = [
    NoteFormat.heading,
    NoteFormat.bold,
    NoteFormat.italic,
    NoteFormat.bullets,
    NoteFormat.checklist,
    NoteFormat.quote,
    NoteFormat.code,
  ];

  Future<void> _more(BuildContext context) async {
    final value = controller.value;
    final selection = value.selection;
    final preview =
        selection.isValid &&
            !selection.isCollapsed &&
            selection.end <= value.text.length
        ? selection
              .textInside(value.text)
              .characters
              .take(160)
              .toString()
              .trim()
        : '';
    final format = await showModalBottomSheet<NoteFormat>(
      context: context,
      backgroundColor: context.palette.surface,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _NoteFormatSheet(preview: preview),
    );
    if (context.mounted && format != null) onFormat(format);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    Widget button(NoteFormat? format) {
      final (icon, label) =
          format?.action(s) ?? (Icons.more_horiz_rounded, s.notesFormatting);
      return SizedBox.square(
        dimension: 44,
        child: IconButton(
          key: ValueKey('note-format-${format?.name ?? 'more'}'),
          tooltip: label,
          style: IconButton.styleFrom(
            foregroundColor: format == null ? palette.accent : palette.text,
            backgroundColor: format == null ? palette.softAccent : null,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: Icon(icon, size: format == null ? 24 : 22),
          onPressed: format == null
              ? () => _more(context)
              : () => onFormat(format),
        ),
      );
    }

    return TextFieldTapRegion(
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: palette.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 2 : 6),
          child: Row(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    primary: false,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: _quick.map(button).toList(),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              button(null),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteFormatSheet extends StatelessWidget {
  const _NoteFormatSheet({required this.preview});
  final String preview;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.notesFormatting,
                      style: palette.heading.copyWith(fontSize: 22),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('note-style-close'),
                    tooltip: s.close,
                    color: palette.muted,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(width: 3, color: palette.accent),
                    ),
                  ),
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  child: Text(
                    preview,
                    key: const ValueKey('note-style-selection'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: palette.label.copyWith(color: palette.accent),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final single =
                      width < MediaQuery.textScalerOf(context).scale(15) * 19;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final format in NoteFormat.values)
                        SizedBox(
                          width: single ? width : (width - 10) / 2,
                          child: _choice(context, s, format),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choice(BuildContext context, Strings s, NoteFormat format) {
    final palette = context.palette;
    final (icon, label) = format.action(s);
    return TextButton.icon(
      key: ValueKey('note-style-${format.name}'),
      onPressed: () => Navigator.pop(context, format),
      icon: Icon(icon, size: 22, color: palette.accent),
      label: Text(label, style: palette.label.copyWith(fontSize: 15)),
      style: TextButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        minimumSize: const Size(0, 56),
        backgroundColor: palette.field,
        side: BorderSide(color: palette.border),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
