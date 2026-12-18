import 'package:characters/characters.dart';

enum NoteBlockKind {
  paragraph,
  heading,
  quote,
  bullet,
  numbered,
  checklist,
  code,
  divider,
  blank,
}

enum NoteMark { bold, italic, strike, code }

final class NoteRun {
  const NoteRun._(this.text, {this.marks = const {}, this.syntax = false});

  final String text;
  final Set<NoteMark> marks;
  final bool syntax;
}

final class NoteBlock {
  NoteBlock._(
    this.kind,
    this.offset,
    this.prefix,
    List<NoteRun> runs, {
    this.level = 0,
    this.checkOffset,
    this.checked = false,
  }) : runs = List.unmodifiable(runs);

  final NoteBlockKind kind;
  final int offset;
  final String prefix;
  final List<NoteRun> runs;
  final int level;
  final int? checkOffset;
  final bool checked;

  String get plain => runs.where((r) => !r.syntax).map((r) => r.text).join();
}

/// Offsets use UTF-16 like TextEditingValue. Very dense documents use literal
/// chunks instead of allocating a separate block for every source line.
final class NoteMarkdown {
  NoteMarkdown._(
    this._source,
    List<NoteBlock> blocks,
    this.total,
    this.done, {
    this._literal = false,
  }) : blocks = List.unmodifiable(blocks);

  final String _source;
  final bool _literal;
  final List<NoteBlock> blocks;
  final int total;
  final int done;

  static final _newline = RegExp(r'\r\n?|\n');
  static final _structure = RegExp(r'\r\n?|\n|[\\*_`~-]');

  // A small Markdown file can still create millions of blocks and text spans.
  // Cap work before building token lists or evaluating block expressions.
  static bool _tooDense(String source) {
    const maxLines = 16384, maxMarkers = 16384, maxLineLength = 65536;
    if (source.length < maxLines) return false;
    var lines = 1, markers = 0, start = 0;
    for (final match in _structure.allMatches(source)) {
      if (match.start - start > maxLineLength) return true;
      if (source[match.start] == '\n' || source[match.start] == '\r') {
        if (++lines > maxLines) return true;
        start = match.end;
      } else if (++markers > maxMarkers) {
        return true;
      }
    }
    return source.length - start > maxLineLength;
  }

  static NoteMarkdown _asText(String source) {
    final blocks = <NoteBlock>[];
    var offset = 0;
    while (offset < source.length) {
      final limit = offset + 4096;
      final end = limit >= source.length
          ? source.length
          : source.length - CharacterRange.at(source, limit).stringAfterLength;
      // Literal blocks bypass title promotion, checklist actions and automatic
      // block formatting. Keep all source characters, including line endings.
      blocks.add(
        NoteBlock._(NoteBlockKind.code, offset, '', [
          NoteRun._(source.substring(offset, end)),
        ]),
      );
      offset = end;
    }
    return NoteMarkdown._(source, blocks, 0, 0, literal: true);
  }

  factory NoteMarkdown.parse(String source) {
    if (_tooDense(source)) return _asText(source);
    final parser = _BlockParser();
    final blocks = <NoteBlock>[];
    var offset = 0, total = 0, done = 0;
    void append(int end) {
      final block = parser.line(source.substring(offset, end), offset);
      blocks.add(block);
      if (block.checkOffset != null) total++;
      if (block.checked) done++;
    }

    for (final newline in _newline.allMatches(source)) {
      append(newline.start);
      offset = newline.end;
    }
    append(source.length);
    return NoteMarkdown._(source, blocks, total, done);
  }

  String toggle(int checkOffset) {
    for (final block in blocks) {
      if (block.offset > checkOffset) break;
      if (block.checkOffset == checkOffset) {
        return _source.replaceRange(
          checkOffset,
          checkOffset + 1,
          block.checked ? ' ' : 'x',
        );
      }
    }
    return _source;
  }

  String get plain {
    if (_literal) return _source;
    final text = StringBuffer();
    var index = 0;
    for (final newline in _newline.allMatches(_source)) {
      text
        ..write(blocks[index++].plain)
        ..write(newline[0]);
    }
    text.write(blocks.last.plain);
    return text.toString();
  }
}

final class _BlockParser {
  static final _indent = RegExp(r'[ \t]*');
  static final _fence = RegExp(r'`{3,}|~{3,}');
  static final _divider = RegExp(r'([-*_])(?:[ \t]*\1){2,}[ \t]*$');
  static final _heading = RegExp(r'(#{1,6})(?:[ \t]+|$)');
  static final _quote = RegExp(r'>[ \t]*');
  static final _list = RegExp(r'([*+-]|\d{1,9}[.)])(?:[ \t]+|$)');
  static final _check = RegExp(r'\[([ xX])\](?:[ \t]+|$)');
  String? _openFence;

  NoteBlock line(String raw, int offset) {
    final indent = _indent.matchAsPrefix(raw)!.end;
    final fence = _fence.matchAsPrefix(raw, indent);
    final open = _openFence;
    if (fence != null) {
      final marker = fence[0]!;
      final tail = raw.substring(fence.end);
      if (open == null && (marker[0] == '~' || !tail.contains('`'))) {
        _openFence = marker;
        return NoteBlock._(NoteBlockKind.code, offset, raw, const []);
      }
      if (open != null && marker.startsWith(open) && tail.trim().isEmpty) {
        _openFence = null;
        return NoteBlock._(NoteBlockKind.code, offset, raw, const []);
      }
    }
    if (open != null) {
      return NoteBlock._(NoteBlockKind.code, offset, '', [
        NoteRun._(raw, marks: const {NoteMark.code}),
      ]);
    }
    if (indent == raw.length) {
      return NoteBlock._(NoteBlockKind.blank, offset, raw, const []);
    }
    if (_divider.matchAsPrefix(raw, indent) != null) {
      return NoteBlock._(NoteBlockKind.divider, offset, raw, const []);
    }

    var kind = NoteBlockKind.paragraph;
    var start = indent, level = 0;
    int? checkOffset;
    var checked = false;
    if (_heading.matchAsPrefix(raw, start) case final heading?) {
      kind = NoteBlockKind.heading;
      level = heading[1]!.length;
      start = heading.end;
    } else if (_quote.matchAsPrefix(raw, start) case final quote?) {
      kind = NoteBlockKind.quote;
      start = quote.end;
    } else if (_list.matchAsPrefix(raw, start) case final list?) {
      kind = list[1]!.length == 1
          ? NoteBlockKind.bullet
          : NoteBlockKind.numbered;
      start = list.end;
      if (_check.matchAsPrefix(raw, start) case final check?) {
        kind = NoteBlockKind.checklist;
        checkOffset = offset + start + 1;
        checked = check[1] != ' ';
        start = check.end;
      }
    }
    return NoteBlock._(
      kind,
      offset,
      raw.substring(0, start),
      _inline(raw.substring(start)),
      level: level,
      checkOffset: checkOffset,
      checked: checked,
    );
  }
}

final _tokens = RegExp(r'\\[!-/:-@\[-`{-~]|`+|\*+|_+|~+');
final _space = RegExp(r'\s');
final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);
typedef _Edge = ({int size, NoteMark? mark, bool opens});

List<NoteRun> _inline(String text) {
  if (text.isEmpty) return const [];
  final tokens = _tokens.allMatches(text).toList();
  if (tokens.isEmpty) return [NoteRun._(text)];

  // Pair equal-length backtick runs without searching the rest of the line
  // again for every unmatched opener. Code spans consume their contents.
  final nextTick = <int, int>{};
  final ticks = <int, int>{};
  for (var i = tokens.length - 1; i >= 0; i--) {
    final token = tokens[i];
    if (text[token.start] != '`') continue;
    final width = token.end - token.start;
    if (ticks[width] case final next?) nextTick[i] = next;
    ticks[width] = i;
  }

  final edges = <int, _Edge>{};
  final stack = <({String marker, int end, int size})>[];
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    final start = token.start, end = token.end;
    final marker = text[start];
    final size = end - start;
    if (marker == r'\') {
      edges[start] = (size: 1, mark: null, opens: false);
      continue;
    }
    if (marker == '`') {
      if (nextTick[i] case final next?) {
        edges[start] = (size: size, mark: NoteMark.code, opens: true);
        i = next;
        edges[tokens[i].start] = (
          size: size,
          mark: NoteMark.code,
          opens: false,
        );
      }
      continue;
    }
    if (marker == '~' ? size != 2 : size > 3) continue;
    final before = start > 0 ? text[start - 1] : '';
    final after = end < text.length ? text[end] : '';
    if (marker == '_' && _word.hasMatch(before) && _word.hasMatch(after)) {
      continue;
    }
    var cursor = start;
    if (before.isNotEmpty && !_space.hasMatch(before)) {
      while (cursor < end && stack.isNotEmpty && stack.last.marker == marker) {
        final open = stack.removeLast();
        final width = open.size >= 2 && end - cursor >= 2 ? 2 : 1;
        final mark = marker == '~'
            ? NoteMark.strike
            : width == 2
            ? NoteMark.bold
            : NoteMark.italic;
        final left = open.end - width;
        edges[left] = (size: width, mark: mark, opens: true);
        edges[cursor] = (size: width, mark: mark, opens: false);
        if (open.size > width) {
          stack.add((marker: marker, end: left, size: open.size - width));
        }
        cursor += width;
      }
    }
    if (cursor < end && after.isNotEmpty && !_space.hasMatch(after)) {
      stack.add((marker: marker, end: end, size: end - cursor));
    }
  }
  // Only matched pairs become syntax. Incomplete input stays visible.
  if (edges.isEmpty) return [NoteRun._(text)];
  final runs = <NoteRun>[];
  final active = <NoteMark, int>{};
  var start = 0;
  void emit(int end) {
    if (start < end) {
      runs.add(
        NoteRun._(
          text.substring(start, end),
          marks: Set.unmodifiable(active.keys),
        ),
      );
    }
  }

  for (var i = 0; i < text.length;) {
    final edge = edges[i];
    if (edge == null) {
      i++;
      continue;
    }
    emit(i);
    start = i + edge.size;
    runs.add(NoteRun._(text.substring(i, start), syntax: true));
    if (edge.mark case final mark?) {
      final count = (active[mark] ?? 0) + (edge.opens ? 1 : -1);
      if (count == 0) {
        active.remove(mark);
      } else {
        active[mark] = count;
      }
    }
    i = start;
  }
  emit(text.length);
  return runs;
}
