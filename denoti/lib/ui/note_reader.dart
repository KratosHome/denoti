part of 'notes_page.dart';

class _NoteReader extends StatelessWidget {
  const _NoteReader({
    required JournalNote this.note,
    required this.document,
    required Widget this.links,
    required this.scroll,
    required this.large,
    required ValueChanged<int> this.onToggle,
  }) : previewTitle = null;

  const _NoteReader.preview({
    required String this.previewTitle,
    required this.document,
  }) : note = null,
       links = null,
       scroll = null,
       onToggle = null,
       large = false;

  final String? previewTitle;
  final JournalNote? note;
  final NoteMarkdown document;
  final Widget? links;
  final ScrollController? scroll;
  final bool large;
  final ValueChanged<int>? onToggle;

  @override
  Widget build(BuildContext context) {
    final blocks = document.blocks;
    final titleText = (note?.title ?? previewTitle!).trim();
    final first = blocks.indexWhere(
      (block) => block.kind != NoteBlockKind.blank,
    );
    final promote =
        titleText.isEmpty &&
        first >= 0 &&
        (blocks[first].kind == NoteBlockKind.paragraph ||
            blocks[first].kind == NoteBlockKind.heading) &&
        blocks[first].plain.trim().isNotEmpty;
    final start = promote ? first + 1 : 0;
    final checks = <int, int>{};
    if (document.total != 0) {
      for (final block in blocks) {
        if (block.checkOffset case final offset?) {
          checks[offset] = checks.length;
        }
      }
    }
    return SelectionArea(
      child: ListView.builder(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        itemCount: 1 + blocks.length - start,
        itemBuilder: (context, i) {
          if (i == 0) {
            final title = promote ? blocks[first].plain.trim() : titleText;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title.isNotEmpty) ...[
                  Text(
                    title,
                    style: context.palette.heading.copyWith(
                      fontSize: large ? 31 : 27,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (note case final saved?) ...[
                  Row(
                    children: [
                      if (saved.pinned) ...[
                        Icon(
                          Icons.push_pin_rounded,
                          size: 16,
                          color: context.palette.accent,
                        ),
                        const SizedBox(width: 7),
                      ],
                      Expanded(
                        child: Text(
                          _timestamp(context, saved.updatedAt, full: true),
                          style: context.palette.meta,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  links!,
                ],
                if (document.total > 0) ...[
                  const SizedBox(height: 18),
                  _ChecklistProgress(document),
                ],
                const SizedBox(height: 20),
              ],
            );
          }
          final index = start + i - 1;
          final block = blocks[index];
          return _renderLine(context, block, checks[block.checkOffset]);
        },
      ),
    );
  }

  Widget _renderLine(BuildContext context, NoteBlock block, int? check) {
    final palette = context.palette;
    final kind = block.kind;
    if (kind == NoteBlockKind.blank) return SizedBox(height: large ? 20 : 15);
    if (kind == NoteBlockKind.divider) {
      return Divider(color: palette.border, height: 32);
    }
    if (kind == NoteBlockKind.code && block.runs.isEmpty) {
      return const SizedBox(height: 8);
    }
    final label = Text.rich(
      TextSpan(
        children: [
          for (final run in block.runs)
            if (!run.syntax)
              TextSpan(
                text: run.text,
                style: _markStyle(palette, run.marks, large: large),
              ),
        ],
      ),
      style: _blockStyle(palette, block, large: large),
    );
    if (check != null) {
      final toggle = onToggle == null
          ? null
          : () => onToggle!(block.checkOffset!);
      return Semantics(
        checked: block.checked,
        label: block.plain.isEmpty
            ? Strings.of(context).notesChecklist
            : block.plain,
        onTap: toggle,
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey(
            toggle == null ? 'note-preview-check-$check' : 'note-check-$check',
          ),
          onTap: toggle,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: large ? 4 : 2,
                      end: 12,
                      start: 2,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 23,
                      height: 23,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7),
                        color: block.checked ? palette.mint : null,
                        border: Border.all(
                          color: block.checked ? palette.mint : palette.faint,
                          width: 1.7,
                        ),
                      ),
                      child: block.checked
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: palette.onAccent,
                            )
                          : null,
                    ),
                  ),
                  Expanded(child: label),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return switch (kind) {
      NoteBlockKind.heading => Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 9),
          child: label,
        ),
      ),
      NoteBlockKind.code => ColoredBox(
        color: palette.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: label,
        ),
      ),
      NoteBlockKind.quote => Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 3, 0, 3),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: palette.accent, width: 3),
          ),
        ),
        child: label,
      ),
      NoteBlockKind.bullet || NoteBlockKind.numbered => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kind == NoteBlockKind.bullet ? '•' : block.prefix.trim(),
              style: _blockStyle(
                palette,
                block,
                large: large,
              ).copyWith(color: palette.accent, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 11),
            Expanded(child: label),
          ],
        ),
      ),
      _ => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: label,
      ),
    };
  }
}

class _ChecklistProgress extends StatelessWidget {
  const _ChecklistProgress(this.document);
  final NoteMarkdown document;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return Row(
      children: [
        Icon(Icons.checklist_rounded, color: palette.mint, size: 20),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            s.notesChecklistProgress(document.done, document.total),
            key: const ValueKey('note-check-progress'),
            style: palette.label.copyWith(color: palette.mint, fontSize: 14),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 4,
          child: LinearProgressIndicator(
            value: document.done / document.total,
            backgroundColor: palette.border,
            color: palette.mint,
            minHeight: 5,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ],
    );
  }
}
