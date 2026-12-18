import 'package:denoti/data/note_markdown.dart';
import 'package:denoti/ui/note_format.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  NoteMarkdown parse(String source) {
    final markdown = NoteMarkdown.parse(source);
    final lines = source.split(RegExp(r'\r\n?|\n'));
    expect(markdown.blocks, hasLength(lines.length));
    for (final (index, block) in markdown.blocks.indexed) {
      final raw = block.prefix + block.runs.map((r) => r.text).join();
      expect(raw, lines[index]);
      expect(source.startsWith(raw, block.offset), isTrue);
    }
    return markdown;
  }

  test('All block types retain prefixes, heading levels and whitespace', () {
    final doc = parse(
      [
        for (var i = 1; i <= 6; i++) '  ${'#' * i}\tНазва $i',
        '####### Too many',
        '#tag',
        '  звичайний текст   ',
        ' > **цитата**',
        '- одне',
        ' * два',
        '\t+ три',
        '12. список',
        '2) пункт',
        ' --- ',
        '* * *',
        '____',
        '\t  ',
        '',
      ].join('\n'),
    );
    expect(doc.blocks.take(6).map((b) => b.level), [1, 2, 3, 4, 5, 6]);
    expect(
      doc.blocks.take(6).every((b) => b.kind == NoteBlockKind.heading),
      isTrue,
    );
    expect(doc.blocks[2].prefix, '  ###\t');
    expect(doc.blocks[9].plain, 'цитата');
    expect(doc.blocks.skip(6).map((b) => b.kind), [
      ...List.filled(3, NoteBlockKind.paragraph),
      NoteBlockKind.quote,
      ...List.filled(3, NoteBlockKind.bullet),
      NoteBlockKind.numbered,
      NoteBlockKind.numbered,
      ...List.filled(3, NoteBlockKind.divider),
      NoteBlockKind.blank,
      NoteBlockKind.blank,
    ]);
    expect(parse('').blocks.single.offset, 0);
  });

  test(
    'Only genuine checklist cells toggle, preserving UTF-16 and mixed EOLs',
    () {
      const raw =
          '🍒 Заголовок\r\n  - [ ]  ранок\n* [X] вечір\r+ [x]\r\n'
          '1. [ ] пункт\n- [y] текст\n- [x]слово\n';
      final doc = parse(raw);
      final first = doc.blocks[1];
      expect(first.offset, raw.indexOf('  -'));
      expect(first.kind, NoteBlockKind.checklist);
      expect(first.prefix, '  - [ ]  ');
      expect(first.checkOffset, raw.indexOf('[ ]') + 1);
      expect(first.checked, isFalse);
      expect(doc.blocks[2].checked, isTrue);
      expect(doc.blocks[3].checked, isTrue);
      expect(doc.blocks.last.offset, raw.length);
      expect(doc.total, 4);
      expect(doc.done, 2);
      final next = doc.toggle(first.checkOffset!);
      expect(next, raw.replaceFirst('[ ]', '[x]'));
      expect(parse(next).done, 3);
      expect(parse(next).toggle(first.checkOffset!), raw);
      expect(
        doc.toggle(doc.blocks[2].checkOffset!),
        raw.replaceFirst('[X]', '[ ]'),
      );
      for (final index in [
        -1,
        raw.length,
        raw.indexOf('[y]') + 1,
        first.offset,
      ]) {
        expect(doc.toggle(index), raw);
      }
    },
  );

  test('Emphasis composes, code shields delimiters, syntax is reversible', () {
    const raw =
        'Тут **жирний _курсив_ і ~~інше~~** *так* ***усе*** '
        '``a`**b**`` _ок_ та `x_y`';
    final doc = parse(raw);
    final block = doc.blocks.single;
    expect(block.plain, 'Тут жирний курсив і інше так усе a`**b** ок та x_y');
    Set<NoteMark> marks(String text) =>
        block.runs.singleWhere((r) => r.text == text && !r.syntax).marks;
    expect(marks('жирний '), {NoteMark.bold});
    expect(marks('курсив'), {NoteMark.bold, NoteMark.italic});
    expect(marks('інше'), {NoteMark.bold, NoteMark.strike});
    expect(marks('так'), {NoteMark.italic});
    expect(marks('усе'), {NoteMark.bold, NoteMark.italic});
    expect(marks('a`**b**'), {NoteMark.code});
    expect(marks('ок'), {NoteMark.italic});
    expect(marks('x_y'), {NoteMark.code});
    expect(block.runs.where((r) => r.syntax).first.text, '**');
    expect(() => marks('ок').clear(), throwsUnsupportedError);
    expect(() => doc.blocks.clear(), throwsUnsupportedError);
    expect(() => block.runs.clear(), throwsUnsupportedError);
  });

  test('Fences require a matching delimiter and tolerate unfinished input', () {
    const raw =
        '  ````dart\n- [x] literal\n\n```\n~~~\n  **abc**\n'
        '`````  \n- [ ] real\n~~~\n* [X] code\n';
    final doc = parse(raw);
    expect(doc.total, 1);
    expect(doc.done, 0);
    expect(doc.blocks[0].runs, isEmpty);
    expect(doc.blocks[6].runs, isEmpty);
    expect(doc.blocks[8].runs, isEmpty);
    for (final index in [1, 2, 3, 4, 5, 9, 10]) {
      final block = doc.blocks[index];
      expect(block.kind, NoteBlockKind.code);
      expect(block.runs.single.marks, {NoteMark.code});
      expect(block.checkOffset, isNull);
    }
    expect(doc.blocks[5].plain, '  **abc**');
    expect(doc.toggle(raw.indexOf('[x]') + 1), raw);
  });

  test(
    'Escaped punctuation, filenames and unpaired delimiters remain visible',
    () {
      const raw =
          r'\- [x] keep'
          '\r\n'
          r'\* [ ] keep'
          '\n'
          r'- \[x] literal'
          '\r'
          r'\# title \*text\* and \_word\_ and \~\~'
          '\r\n'
          r'файл_з_даними and one_two_three C:\Data\file'
          '\n'
          '**open _open ~~open `open';
      final doc = parse(raw);
      expect(doc.total, 0);
      expect(
        doc.plain,
        '- [x] keep\r\n* [ ] keep\n[x] literal\r'
        '# title *text* and _word_ and ~~\r\n'
        r'файл_з_даними and one_two_three C:\Data\file'
        '\n'
        '**open _open ~~open `open',
      );
      expect(doc.blocks.last.runs.single.syntax, isFalse);
    },
  );

  test('Dense unclosed Markdown is handled without recursive descent', () {
    final raw = '*a _b ~~c ' * 4000;
    final block = parse(raw).blocks.single;
    expect(block.plain, raw);
    expect(block.runs, hasLength(1));
  });

  test('large but ordinary notes retain Markdown and checklist behavior', () {
    final text = '## Початок\n${'звичайний рядок\r\n' * 15000}- [ ] останній';
    final doc = NoteMarkdown.parse(text);
    expect(doc.blocks.first.kind, NoteBlockKind.heading);
    expect(doc.blocks, hasLength(15002));
    expect(doc.total, 1);
    expect(
      doc.toggle(doc.blocks.last.checkOffset!),
      text.replaceFirst('[ ]', '[x]'),
    );
  });

  test('dense notes have bounded literal chunks at exact editor offsets', () {
    for (final raw in [
      'a${'\n' * (2 * 1024 * 1024 - 1)}',
      '- [x] start\r\n${'*a* `b`\n' * 10000}',
      '${'*' * 16385}a',
      '${'a' * 65537}\r\n- [x] end',
    ]) {
      final doc = NoteMarkdown.parse(raw);
      expect(doc.blocks.length, lessThanOrEqualTo(512));
      expect(doc.total, 0);
      expect(doc.done, 0);
      expect(doc.plain, raw);
      expect(doc.toggle(raw.indexOf('[x]') + 1), raw);
      var offset = 0;
      for (final block in doc.blocks) {
        expect(block.offset, offset);
        expect(block.prefix, isEmpty);
        expect(block.kind, NoteBlockKind.code);
        expect(block.runs.single.syntax, isFalse);
        expect(raw.startsWith(block.plain, offset), isTrue);
        offset += block.plain.length;
      }
      expect(offset, raw.length);
    }
  });

  test(
    'literal chunks preserve graphemes and CRLF while formatting stays local',
    () {
      const family = '👩‍👩‍👧‍👧';
      final text = '${'a' * 4095}$family${'b' * 4095}\r\n${'x\n' * 20000}';
      final doc = NoteMarkdown.parse(text);
      expect(doc.blocks.first.plain.endsWith(family), isTrue);
      expect(doc.blocks[1].plain.endsWith('\r\n'), isTrue);
      final value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length - 1),
      );
      expect(formatNote(value, NoteFormat.heading), value);
      final next = formatNote(value, NoteFormat.bold);
      expect(next.text, '${text.substring(0, text.length - 1)}****\n');
      expect(NoteMarkdown.parse(next.text).plain, next.text);
      expect(NoteMarkdown.parse('## Заголовок').plain, 'Заголовок');
    },
  );
}
