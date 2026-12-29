part of 'notes_page.dart';

TextStyle _blockStyle(
  AppPalette palette,
  NoteBlock block, {
  bool large = false,
}) {
  final size = large ? 20.0 : 17.0;
  final body = TextStyle(
    fontSize: size,
    height: 1.55,
    color: palette.text,
    fontWeight: FontWeight.w500,
  );
  return switch (block.kind) {
    NoteBlockKind.heading => palette.heading.copyWith(
      fontSize:
          size +
          switch (block.level) {
            1 => 8,
            2 => 4,
            _ => 2,
          },
    ),
    NoteBlockKind.quote => body.copyWith(
      color: palette.accent,
      fontWeight: FontWeight.w600,
    ),
    NoteBlockKind.code => palette.mono.copyWith(
      color: palette.mint,
      fontSize: size - 2,
    ),
    NoteBlockKind.checklist when block.checked => body.copyWith(
      color: palette.faint,
      decoration: TextDecoration.lineThrough,
      decorationColor: palette.faint,
    ),
    _ => body,
  };
}

TextStyle _markStyle(
  AppPalette palette,
  Set<NoteMark> marks, {
  bool large = false,
}) =>
    TextStyle(
      fontWeight: marks.contains(NoteMark.bold) ? FontWeight.w900 : null,
      fontStyle: marks.contains(NoteMark.italic) ? FontStyle.italic : null,
      decoration: marks.contains(NoteMark.strike)
          ? TextDecoration.lineThrough
          : null,
    ).merge(
      marks.contains(NoteMark.code)
          ? palette.mono.copyWith(
              fontSize: large ? 18 : 15,
              color: palette.mint,
              backgroundColor: palette.mint.withValues(alpha: .09),
            )
          : null,
    );

class _NoteBodyController extends TextEditingController {
  _NoteBodyController({super.text});
  bool source = false;
  String? _parsedText;
  late NoteMarkdown _document;

  NoteMarkdown get document {
    if (_parsedText != text) {
      _document = NoteMarkdown.parse(text);
      _parsedText = text;
    }
    return _document;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final palette = context.palette;
    if (text.isEmpty ||
        (withComposing &&
            value.isComposingRangeValid &&
            !value.composing.isCollapsed)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final blocks = document.blocks;
    final lines = <InlineSpan>[];
    for (final (i, block) in blocks.indexed) {
      final next = i + 1 < blocks.length ? blocks[i + 1].offset : text.length;
      final active =
          selection.isValid &&
          selection.end >= block.offset &&
          (selection.start < next || i == blocks.length - 1);
      final accent = switch (block.kind) {
        NoteBlockKind.checklist ||
        NoteBlockKind.quote ||
        NoteBlockKind.code => palette.mint,
        _ => palette.accent,
      };
      // Preserve the exact source offsets for selection, undo, copying and IME.
      // Reveal delimiters when the caret moves into their line.
      final syntax = source || active
          ? TextStyle(
              color: source ? accent : palette.faint,
              fontSize: source ? 15 : 13,
            )
          : const TextStyle(color: Colors.transparent, fontSize: 0.1);
      final marker = switch (block.kind) {
        NoteBlockKind.checklist ||
        NoteBlockKind.bullet ||
        NoteBlockKind.numbered ||
        NoteBlockKind.quote ||
        NoteBlockKind.divider ||
        NoteBlockKind.code => palette.mono.copyWith(
          color: accent,
          decoration: TextDecoration.none,
        ),
        _ => syntax,
      };
      final spans = <InlineSpan>[
        if (block.prefix.isNotEmpty)
          TextSpan(text: block.prefix, style: marker),
      ];
      var end = block.offset + block.prefix.length;
      for (final run in block.runs) {
        end += run.text.length;
        spans.add(
          TextSpan(
            text: run.text,
            style: run.syntax
                ? syntax
                : source
                ? null
                : _markStyle(palette, run.marks),
          ),
        );
      }
      lines.add(
        TextSpan(
          style: source
              ? palette.mono.copyWith(
                  color: block.kind == NoteBlockKind.heading
                      ? palette.accent
                      : block.kind == NoteBlockKind.code ||
                            block.kind == NoteBlockKind.quote
                      ? palette.mint
                      : palette.text,
                )
              : _blockStyle(palette, block),
          children: spans,
        ),
      );
      if (end < next) lines.add(TextSpan(text: text.substring(end, next)));
    }
    return TextSpan(style: style, children: lines);
  }
}

// Keep formatting as a distinct undo step even when a button is tapped
// immediately after typing. Title and body share one bounded history.
typedef _EditStep = ({bool title, TextEditingValue value});

class _NoteHistory extends ChangeNotifier {
  _NoteHistory(this.title, this.body)
    : _lastTitle = title.value,
      _lastBody = body.value {
    title.addListener(_observeTitle);
    body.addListener(_observeBody);
  }

  final TextEditingController title, body;
  final _undo = <_EditStep>[], _redo = <_EditStep>[];
  TextEditingValue _lastTitle, _lastBody;
  bool _replaying = false;
  bool? _typing;
  Timer? _group;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void _observeTitle() {
    _record(true, _lastTitle, title.value);
    _lastTitle = title.value;
  }

  void _observeBody() {
    _record(false, _lastBody, body.value);
    _lastBody = body.value;
  }

  void _record(bool isTitle, TextEditingValue before, TextEditingValue after) {
    if (_replaying) return;
    if (before.text == after.text) {
      if (before.selection != after.selection) _typing = null;
      return;
    }
    if (_typing != isTitle) {
      _undo.add((title: isTitle, value: before));
      var size = 0;
      for (var i = _undo.length - 1; i >= 0; i--) {
        size += _undo[i].value.text.length;
        if (_undo.length - i > 64 || (size > 2000000 && i < _undo.length - 1)) {
          _undo.removeRange(0, i + 1);
          break;
        }
      }
      _typing = isTitle;
      _group?.cancel();
      _group = Timer(const Duration(milliseconds: 750), () => _typing = null);
    }
    _redo.clear();
    notifyListeners();
  }

  void command(TextEditingValue next) {
    _typing = null;
    body.value = next;
    _typing = null;
  }

  void load(JournalNote note) {
    if (title.text == note.title && body.text == note.body) return;
    // Undo must never restore a snapshot from before a remote edit.
    _group?.cancel();
    _typing = null;
    _undo.clear();
    _redo.clear();
    _replaying = true;
    try {
      title.text = note.title;
      body.text = note.body;
    } finally {
      _replaying = false;
    }
    notifyListeners();
  }

  bool? restore({required bool redo}) {
    final from = redo ? _redo : _undo;
    if (from.isEmpty) return null;
    final step = from.removeLast();
    final target = step.title ? title : body;
    (redo ? _undo : _redo).add((title: step.title, value: target.value));
    _typing = null;
    _replaying = true;
    try {
      target.value = step.value.copyWith(composing: TextRange.empty);
    } finally {
      _replaying = false;
    }
    notifyListeners();
    return step.title;
  }

  @override
  void dispose() {
    title.removeListener(_observeTitle);
    body.removeListener(_observeBody);
    _group?.cancel();
    super.dispose();
  }
}

enum _NoteMode { text, markdown, read }

class _NoteModes extends StatelessWidget {
  const _NoteModes({
    required this.source,
    required this.onSelect,
    required this.canRead,
  });
  final bool source;
  final bool canRead;
  final ValueChanged<_NoteMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final current = source ? _NoteMode.markdown : _NoteMode.text;
    return TextFieldTapRegion(
      child: Material(
        color: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: palette.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              for (final mode in _NoteMode.values)
                Expanded(
                  child: Semantics(
                    selected: mode == current,
                    child: TextButton(
                      key: ValueKey('note-mode-${mode.name}'),
                      onPressed: !canRead && mode == _NoteMode.read
                          ? null
                          : () => onSelect(mode),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          vertical: 7,
                          horizontal: 3,
                        ),
                        backgroundColor: current == mode
                            ? palette.softAccent
                            : null,
                        foregroundColor: current == mode
                            ? palette.accent
                            : palette.muted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: Text(
                        switch (mode) {
                          _NoteMode.text => s.notesTextMode,
                          _NoteMode.markdown => 'Markdown',
                          _NoteMode.read => s.notesReadMode,
                        },
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
