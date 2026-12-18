import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../data/note_markdown.dart';

enum NoteFormat {
  plain,
  heading,
  bold,
  italic,
  bullets,
  numbered,
  checklist,
  quote,
  code,
  strike,
}

const _inline = {
  NoteFormat.bold: '**',
  NoteFormat.italic: '*',
  NoteFormat.code: '`',
  NoteFormat.strike: '~~',
};

typedef _Edit = (int start, int end, String replacement);

TextEditingValue formatNote(TextEditingValue value, NoteFormat format) {
  if (!value.composing.isCollapsed) return value;
  final text = value.text;
  final selection =
      value.selection.isValid && value.selection.end <= text.length
      ? value.selection
      : TextSelection.collapsed(offset: text.length);
  final marker = _inline[format];
  if (marker != null && selection.isCollapsed) {
    final pos = selection.start;
    final size = marker.length;
    final paired = pos >= size && text.startsWith('$marker$marker', pos - size);
    return TextEditingValue(
      text: paired
          ? text.replaceRange(pos - size, pos + size, '')
          : text.replaceRange(pos, pos, '$marker$marker'),
      selection: TextSelection.collapsed(offset: pos + (paired ? -size : size)),
    );
  }

  final blocks = NoteMarkdown.parse(text).blocks;
  final first = blocks.lastIndexWhere((b) => b.offset <= selection.start);
  final end = selection.isCollapsed
      ? first
      : blocks.lastIndexWhere((b) => b.offset < selection.end);
  final edits = <_Edit>[];
  final selected = <NoteBlock>[];
  final spans = <({int from, int to, bool marked})>[];
  for (var i = first; i <= end; i++) {
    final block = blocks[i];
    if (block.kind == NoteBlockKind.code ||
        block.kind == NoteBlockKind.divider) {
      continue;
    }
    if (block.kind == NoteBlockKind.blank && first != end) continue;
    if (marker == null) {
      selected.add(block);
    } else {
      final left = math.max(
        block.offset + block.prefix.length,
        selection.start,
      );
      final right = math.min(
        i + 1 < blocks.length ? blocks[i + 1].offset : text.length,
        selection.end,
      );
      if (left >= right) continue;
      final raw = text.substring(left, right);
      final a = right - raw.trimLeft().length;
      final b = left + raw.trimRight().length;
      if (a >= b) continue;
      final n = marker.length;
      final from = a >= n && text.startsWith(marker, a - n) ? a - n : a;
      final to = text.startsWith(marker, b) ? b + n : b;
      final marked = _wrapped(text, from, to, marker);
      spans.add((from: marked ? from : a, to: marked ? to : b, marked: marked));
    }
  }

  if (marker != null) {
    final remove = spans.every((s) => s.marked);
    for (final span in spans) {
      if (!remove && span.marked) continue;
      final width = remove ? marker.length : 0;
      final replace = remove ? '' : marker;
      edits.add((span.from, span.from + width, replace));
      edits.add((span.to - width, span.to, replace));
    }
  } else {
    _blockEdits(selected, format, edits);
  }
  return _apply(text, selection, edits);
}

bool _wrapped(String text, int start, int end, String marker) {
  if (start < 0 ||
      end > text.length ||
      end - start < 2 * marker.length ||
      !text.startsWith(marker, start) ||
      !text.startsWith(marker, end - marker.length)) {
    return false;
  }
  if (marker != '*') return true;
  // A pair of stars on either side means bold, not italic.
  var first = start, last = start + 1;
  while (first > 0 && text[first - 1] == '*') {
    first--;
  }
  while (last < end && text[last] == '*') {
    last++;
  }
  return last - first != 2;
}

void _blockEdits(List<NoteBlock> blocks, NoteFormat format, List<_Edit> edits) {
  final kind = switch (format) {
    NoteFormat.heading => NoteBlockKind.heading,
    NoteFormat.bullets => NoteBlockKind.bullet,
    NoteFormat.numbered => NoteBlockKind.numbered,
    NoteFormat.checklist => NoteBlockKind.checklist,
    NoteFormat.quote => NoteBlockKind.quote,
    _ => null,
  };
  final clear =
      format == NoteFormat.plain || blocks.every((b) => b.kind == kind);
  for (final (index, block) in blocks.indexed) {
    final old = block.prefix.trimLeft();
    final replacement = clear
        ? ''
        : switch (format) {
            NoteFormat.heading => '## ',
            NoteFormat.bullets => '- ',
            NoteFormat.numbered => '${index + 1}. ',
            NoteFormat.checklist => block.kind == kind ? old : '- [ ] ',
            NoteFormat.quote => '> ',
            _ => throw StateError('Unexpected block format $format'),
          };
    var offset = block.offset + block.prefix.length;
    if (old != replacement) {
      edits.add((offset - old.length, offset, replacement));
    }
    if (format == NoteFormat.plain) {
      for (final run in block.runs) {
        final end = offset + run.text.length;
        if (run.syntax && run.text != r'\') edits.add((offset, end, ''));
        offset = end;
      }
    }
  }
}

TextEditingValue _apply(
  String text,
  TextSelection selection,
  List<_Edit> edits,
) {
  final buffer = StringBuffer();
  var pos = 0;
  for (final (start, end, replacement) in edits) {
    buffer
      ..write(text.substring(pos, start))
      ..write(replacement);
    pos = end;
  }
  buffer.write(text.substring(pos));

  int remap(int offset) {
    var shift = 0;
    for (final (start, end, replacement) in edits) {
      if (offset < start) break;
      // Keep the closing marker outside the selected content.
      if (offset == start &&
          start == end &&
          !selection.isCollapsed &&
          offset == selection.end) {
        break;
      }
      shift += replacement.length - (end - start);
      if (offset <= end) return end + shift;
    }
    return offset + shift;
  }

  return TextEditingValue(
    text: buffer.toString(),
    selection: selection.copyWith(
      baseOffset: remap(selection.baseOffset),
      extentOffset: remap(selection.extentOffset),
    ),
  );
}

class NoteListFormatter extends TextInputFormatter {
  const NoteListFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = oldValue.text;
    final cursor = oldValue.selection.start;
    final next = newValue.selection.start;
    if (!oldValue.composing.isCollapsed ||
        !newValue.composing.isCollapsed ||
        !oldValue.selection.isCollapsed ||
        !newValue.selection.isCollapsed ||
        cursor < 0 ||
        cursor > text.length ||
        next > newValue.text.length ||
        next <= cursor ||
        next > cursor + 2 ||
        newValue.text.length - text.length != next - cursor) {
      return newValue;
    }
    final enter = newValue.text.substring(cursor, next);
    if (enter != '\n' && enter != '\r\n') return newValue;

    final start = cursor == 0 ? 0 : text.lastIndexOf('\n', cursor - 1) + 1;
    final newline = text.indexOf('\n', cursor);
    final end = newline < 0 ? text.length : newline;
    final crlf = end > start && text[end - 1] == '\r';
    final bodyEnd = crlf ? end - 1 : end;
    final line = text.substring(start, bodyEnd);
    if (!_candidate.hasMatch(line) ||
        cursor > bodyEnd ||
        newValue.text.replaceRange(cursor, next, '') != text) {
      return newValue;
    }
    // A fence earlier in the note may turn a list-looking line into code.
    final source = text.contains('```') || text.contains('~~~')
        ? text.substring(0, bodyEnd)
        : line;
    final block = NoteMarkdown.parse(source).blocks.last;
    if (cursor < start + block.prefix.length ||
        (block.kind != NoteBlockKind.checklist &&
            block.kind != NoteBlockKind.numbered &&
            block.kind != NoteBlockKind.bullet)) {
      return newValue;
    }
    final item = block.prefix.trimLeft();
    final indent = block.prefix.substring(0, block.prefix.length - item.length);
    final empty = block.prefix.length == line.length;
    final from = empty ? start + indent.length : cursor;
    final to = empty ? bodyEnd : cursor;
    final eol = crlf || (start >= 2 && text[start - 2] == '\r')
        ? '\r\n'
        : enter;
    final number = _number.firstMatch(item);
    final bullet = number == null
        ? item[0]
        : '${int.parse(number[1]!) + 1}${number[2]}';
    final check = block.kind == NoteBlockKind.checklist ? '[ ] ' : '';
    final insert = empty ? '' : '$eol$indent$bullet $check';
    return TextEditingValue(
      text: text.replaceRange(from, to, insert),
      selection: TextSelection.collapsed(offset: from + insert.length),
    );
  }

  static final _candidate = RegExp(r'^[ \t]*(?:[-*+]|\d{1,9}[.)])');
  static final _number = RegExp(r'^(\d{1,9})([.)])');
}
