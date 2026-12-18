import 'dart:convert';
import 'dart:typed_data';

import 'package:characters/characters.dart';

import 'note_markdown.dart';

enum MarkdownFileIssue { invalid, tooLarge, empty }

final class MarkdownFile {
  const MarkdownFile._(this.title, this.body);

  static const maxBytes = 2 * 1024 * 1024;
  static final _extension = RegExp(r'\.(?:md|markdown)$', caseSensitive: false);
  static final _binary = RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f\x7f-\x9f]');
  static final _heading = RegExp(r'^# ([^\r\n]+)(?:\r\n\r\n|\n\n|\r\r|$)');
  static final _newline = RegExp(r'\r\n?|\n');

  final String title;
  final String body;

  factory MarkdownFile.decode(String name, Uint8List bytes) {
    if (!_extension.hasMatch(name)) throw MarkdownFileIssue.invalid;
    if (bytes.length > maxBytes) throw MarkdownFileIssue.tooLarge;
    final String text;
    try {
      text = utf8.decode(bytes, allowMalformed: false);
    } on FormatException {
      throw MarkdownFileIssue.invalid;
    }
    if (text.trim().isEmpty) throw MarkdownFileIssue.empty;
    if (_binary.hasMatch(text)) throw MarkdownFileIssue.invalid;

    final match = _heading.firstMatch(text);
    // Keep a very long heading in the body for the reader's chunked layout.
    if (match != null && match.end <= 4096) {
      final title = match[1]!;
      final file = MarkdownFile._(title, text.substring(match.end));
      // Only title and body survive a save. Keep ambiguous separators verbatim.
      if (title.trim() == title && file._source == text) return file;
    }
    return MarkdownFile._('', text);
  }

  factory MarkdownFile.fromNote({
    required String title,
    required String body,
  }) => MarkdownFile._(title, body);

  String get _source {
    if (title.isEmpty) return body;
    if (body.isEmpty) return '# $title';
    final eol =
        _newline.firstMatch(body)?[0] ?? _newline.firstMatch(title)?[0] ?? '\n';
    return '# $title$eol$eol$body';
  }

  Uint8List encode() => utf8.encode(_source);

  String get suggestedName {
    if (title.trim().isNotEmpty) return safeName(title);
    // Limit the Markdown preview even when exporting a very large local note.
    final start = body.trimLeft();
    final preview = start.length > 4096 ? start.substring(0, 4096) : start;
    for (final block in NoteMarkdown.parse(preview).blocks) {
      final line = block.plain.trim();
      if (line.isNotEmpty) return safeName(line);
    }
    return 'Denoti.md';
  }

  static final _unsafe = RegExp(
    r'[\x00-\x1f\x7f-\x9f<>:"/\\|?*\u061c\u200b\u200e\u200f'
    r'\u202a-\u202e\u2060-\u206f\ufeff]|\s+|\.{2,}',
  );
  static final _edges = RegExp(r'^[ .]+|[ .]+$');
  static final _extensions = RegExp(
    r'(?:\.(?:md|markdown))+$',
    caseSensitive: false,
  );

  static String safeName(String name) {
    final cleaned = name
        .replaceAll(_unsafe, ' ')
        .replaceAll(RegExp(' +'), ' ')
        .trim();
    const extension = '.md';
    // Reserve room for the extension and for a suffix added by a file picker.
    var remaining = 200 - extension.length;
    final out = StringBuffer();
    for (final cluster in cleaned.characters) {
      remaining -= utf8.encode(cluster).length;
      if (remaining < 0) break;
      out.write(cluster);
    }
    final base = out
        .toString()
        .replaceFirst(_extensions, '')
        .replaceAll(_edges, '');
    return '${base.isEmpty ? 'Denoti' : base}$extension';
  }
}
