import 'dart:convert';
import 'dart:typed_data';

import 'package:denoti/data/markdown_file.dart';
import 'package:flutter_test/flutter_test.dart';

MarkdownFile _decode(String text, [String name = 'note.md']) =>
    MarkdownFile.decode(name, utf8.encode(text));

// Recreate from the fields stored in SQLite, without any extra file metadata.
String _export(MarkdownFile file) => utf8.decode(
  MarkdownFile.fromNote(title: file.title, body: file.body).encode(),
);

void main() {
  test('accepts UTF-8 with BOM and case-insensitive Markdown extensions', () {
    const text = '# Подорож 🏔️\n\n- [x] **Речі**  \n- [ ] `Квиток`';
    for (final name in ['план.md', 'ПЛАН.MD', 'план.MarkDown']) {
      final file = _decode('\ufeff$text', name);
      expect(file.title, 'Подорож 🏔️');
      expect(file.body, '- [x] **Речі**  \n- [ ] `Квиток`');
      expect(file.encode(), utf8.encode(text));
      expect(_export(file), text);
    }
  });

  test('a CRLF document keeps its line endings, spaces and final newline', () {
    const text = '# Плани\r\n\r\n> Цитата  \r\n\r\nТекст\t \r\n';
    final file = _decode(text);
    expect(file.title, 'Плани');
    expect(file.body, '> Цитата  \r\n\r\nТекст\t \r\n');
    expect(_export(file), text);
  });

  test('ambiguous headings and body-only notes stay intact', () {
    for (final text in [
      'A',
      '🐈',
      '#',
      '# Заголовок\n',
      '# Заголовок\n\n',
      '# Назва\nТекст',
      '## Назва\n\nТекст',
      '  # Назва\n\nТекст',
      '# Тема  \n\nТекст',
      '# Тема\r\n\r\nТекст',
      '# Тема\n\nТекст\r\nДалі',
      '---\ntitle: One\n---\n',
      '\n\n- [ ] текст  \r\n',
      '```\n# Приклад\n```',
    ]) {
      final file = _decode(text);
      expect(file.title, isEmpty, reason: text);
      expect(file.body, text);
      expect(_export(file), text);
    }
  });

  test(
    'title only, multiline titles and whitespace are exported without trimming',
    () {
      final titleOnly = _decode('# Вступ');
      expect(titleOnly.title, 'Вступ');
      expect(titleOnly.body, isEmpty);
      expect(_export(titleOnly), '# Вступ');
      final file = MarkdownFile.fromNote(
        title: ' Назва  \nДалі',
        body: '  Перше\r\nДруге  ',
      );
      expect(_export(file), '#  Назва  \nДалі\r\n\r\n  Перше\r\nДруге  ');
      expect(_export(_decode(_export(file))), _export(file));
    },
  );

  test(
    'rejects non-Markdown names, invalid UTF-8, binary data and empty files',
    () {
      for (final name in [
        'a',
        'file.txt',
        'file.mdx',
        'file.md.pdf',
        'file.md ',
      ]) {
        expect(
          () => _decode('текст', name),
          throwsA(MarkdownFileIssue.invalid),
        );
      }
      for (final bytes in [
        Uint8List.fromList([0xc0, 0xaf]),
        Uint8List.fromList([0xfe, 0xff, 0x41]),
        utf8.encode('A\x00B'),
        utf8.encode('A\x1bB'),
      ]) {
        expect(
          () => MarkdownFile.decode('a.md', bytes),
          throwsA(MarkdownFileIssue.invalid),
        );
      }
      for (final text in ['', '\ufeff', ' \t\r\n', '\ufeff\u00a0 ']) {
        expect(() => _decode(text), throwsA(MarkdownFileIssue.empty));
      }
    },
  );

  test(
    'the 2 MiB import limit applies to raw bytes, without truncating exports',
    () {
      final body = 'я' * (MarkdownFile.maxBytes ~/ 2);
      expect(_decode(body).body, body);
      final large = MarkdownFile.fromNote(title: '', body: '${body}x').encode();
      expect(large.length, MarkdownFile.maxBytes + 1);
      expect(
        () => MarkdownFile.decode('a.md', large),
        throwsA(MarkdownFileIssue.tooLarge),
      );
    },
  );

  test(
    'suggests a readable name without Markdown syntax or checklist markers',
    () {
      expect(
        _decode('\n---\r\n- [X] **Список** `продуктів`\nще щось').suggestedName,
        'Список продуктів.md',
      );
      expect(_decode('## ~~Рецепт~~ 🍞').suggestedName, 'Рецепт 🍞.md');
      expect(_decode('# Назва\n\nТекст').suggestedName, 'Назва.md');
      expect(_decode('---\n   ').suggestedName, 'Denoti.md');
    },
  );

  test(
    'filenames remove path traversal, control characters and bidi overrides',
    () {
      final name = MarkdownFile.safeName(
        '../.\\..//🏠: "план"\u202e\u2066\u0000\n | ? <>*',
      );
      expect(name, '🏠 план.md');
      expect(MarkdownFile.safeName('План.MARKDOWN.md'), 'План.md');
      expect(MarkdownFile.safeName('  . hidden  '), 'hidden.md');
      for (final value in ['', '...', ' ../: ', '.md', '\u202e\u0000']) {
        expect(MarkdownFile.safeName(value), 'Denoti.md');
      }
    },
  );

  test('UTF-8 byte budget never cuts a visible character in half', () {
    const family = '👨‍👩‍👧‍👧';
    for (final cluster in [family, '🇺🇦', 'ї\u0301']) {
      final name = MarkdownFile.safeName(cluster * 100);
      expect(utf8.encode(name).length, lessThanOrEqualTo(200));
      expect(name.endsWith('.md'), isTrue);
      expect(
        name.substring(0, name.length - 3).replaceAll(cluster, ''),
        isEmpty,
      );
      expect(name.startsWith(cluster), isTrue);
    }
  });
}
