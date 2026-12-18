import 'package:denoti/data/note_markdown.dart';
import 'package:denoti/ui/note_format.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _value(String text, [int? base, int? extent]) =>
    TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: base ?? text.length,
        extentOffset: extent ?? base ?? text.length,
      ),
    );

TextEditingValue _enter(String text, {int? at, String newline = '\n'}) {
  final cursor = at ?? text.length;
  return const NoteListFormatter().formatEditUpdate(
    _value(text, cursor),
    _value(text.replaceRange(cursor, cursor, newline), cursor + newline.length),
  );
}

void main() {
  for (final (format, marker) in const [
    (NoteFormat.bold, '**'),
    (NoteFormat.italic, '*'),
    (NoteFormat.code, '`'),
    (NoteFormat.strike, '~~'),
  ]) {
    test('$format preserves reverse selections, including emoji', () {
      final value = _value('а 🐈 кіт!', 8, 2);
      final formatted = formatNote(value, format);
      expect(
        formatted,
        _value('а $marker🐈 кіт$marker!', 8 + marker.length, 2 + marker.length),
      );
      expect(formatNote(formatted, format), value);
      final full = _value('$markerслово$marker', 0, 5 + 2 * marker.length);
      expect(formatNote(full, format), _value('слово', 0, 5));
    });

    test('$format places the caret between the markers', () {
      final value = _value('аб', 1);
      final formatted = formatNote(value, format);
      expect(formatted, _value('а$marker$markerб', 1 + marker.length));
      expect(formatNote(formatted, format), value);
    });
  }

  test('bold and italic can coexist', () {
    final bold = _value('**раз**', 2, 5);
    final both = formatNote(bold, NoteFormat.italic);
    expect(both, _value('***раз***', 3, 6));
    expect(formatNote(both, NoteFormat.italic), bold);
    expect(formatNote(both, NoteFormat.bold), _value('*раз*', 1, 4));
  });

  test('inline styles render on each selected line without touching lists or spaces', () {
    const input = '  - [x] раз  \r\n\r\n  ## два';
    const output = '  - [x] **раз**  \r\n\r\n  ## **два**';
    final original = _value(input, input.length, 0);
    final next = formatNote(original, NoteFormat.bold);
    expect(next, _value(output, output.length - 2, 0));
    final rendered = NoteMarkdown.parse(next.text);
    expect(rendered.done, 1);
    expect(rendered.plain, 'раз  \r\n\r\nдва');
    expect(formatNote(next, NoteFormat.bold), original);
  });

  test('clearing styles follows the reader while preserving fenced code, escapes and dividers', () {
    const literal = '```dart\n- [x] **keep**\n```\n---\n';
    const text = literal + r'__one__ _two_ \*literal\* `__code__` snake_case';
    const clean = literal + r'one two \*literal\* __code__ snake_case';
    expect(
      formatNote(_value(text, 0, text.length), NoteFormat.plain),
      _value(clean, 0, clean.length),
    );
  });

  for (final (format, prefix) in const [
    (NoteFormat.heading, '## '),
    (NoteFormat.bullets, '- '),
    (NoteFormat.numbered, '1. '),
    (NoteFormat.checklist, '- [ ] '),
    (NoteFormat.quote, '> '),
  ]) {
    test('$format toggles the current line and preserves indentation', () {
      final value = _value('а\n\t раз\nб', 5);
      final formatted = formatNote(value, format);
      expect(formatted, _value('а\n\t $prefixраз\nб', 5 + prefix.length));
      expect(formatNote(formatted, format), value);
      expect(formatNote(TextEditingValue.empty, format), _value(prefix));
    });
  }

  test('numbering skips empty lines and excludes the next line at the end of the selection', () {
    const selected = '  раз\r\n\r\n\tдва\r\n';
    const numbered = '  1. раз\r\n\r\n\t2. два\r\n';
    final value = _value('$selectedтри', selected.length, 3);
    final result = formatNote(value, NoteFormat.numbered);
    expect(result, _value('$numberedтри', numbered.length, 6));
    expect(formatNote(result, NoteFormat.numbered), value);
  });

  test('converts mixed blocks without duplicating prefixes or resetting checked items', () {
    const text = '## один\n- [x] два\n3. три\n> чотири';
    final selected = _value(text, 0, text.length);
    const result = '- [ ] один\n- [x] два\n- [ ] три\n- [ ] чотири';
    expect(
      formatNote(selected, NoteFormat.checklist),
      _value(result, 6, result.length),
    );
  });

  test('plain removes line and inline markup, keeping code literals and punctuation', () {
    const text =
        '  ## **один** *два* ~~три~~ `*чотири*`\r\n- [X] ***п’ять***\r\n'
        r'#тег, -1, 2 * 3 * 4, _id, \*зірка\*, *кінець';
    const clean =
        '  один два три *чотири*\r\nп’ять\r\n'
        r'#тег, -1, 2 * 3 * 4, _id, \*зірка\*, *кінець';
    expect(
      formatNote(_value(text, 0, text.length), NoteFormat.plain),
      _value(clean, 0, clean.length),
    );
    expect(
      formatNote(_value('## а\n- **б**\n> в', 10), NoteFormat.plain),
      _value('## а\nб\n> в', 6),
    );
  });

  test('Enter preserves indentation and continues lists with a fresh unchecked box', () {
    expect(_enter('\t- [x] done'), _value('\t- [x] done\n\t- [ ] '));
    expect(_enter('  + [X] done'), _value('  + [X] done\n  + [ ] '));
    expect(_enter('9. read'), _value('9. read\n10. '));
    expect(_enter('3. [x] done'), _value('3. [x] done\n4. [ ] '));
    expect(_enter('2) run'), _value('2) run\n3) '));
    expect(_enter('* item', newline: '\r\n'), _value('* item\r\n* '));
    expect(_enter('1. a\r\n2. b'), _value('1. a\r\n2. b\r\n3. '));
    expect(_enter('- abc', at: 3), _value('- a\n- bc', 6));
  });

  test('a second Enter exits the list, leaving adjacent lines intact', () {
    expect(_enter('- [ ] '), _value(''));
    expect(_enter('  2. '), _value('  '));
    expect(_enter('* a\r\n* \r\nend', at: 7), _value('* a\r\n\r\nend', 5));
  });

  test(
    'Enter respects fenced code length and delimiter, quotes and non-list text',
    () {
      for (final text in [
        '```dart\n- list',
        '~~~~\n~~~\n1. text',
        '~~~\n```\n- [ ] ',
        '## Title',
        '> Quote',
        '2 * 3',
        '-1',
      ]) {
        expect(_enter(text), _value('$text\n'));
      }
      expect(_enter('```\n```\n- a'), _value('```\n```\n- a\n- '));
    },
  );

  test('no automatic formatting for pastes or composing IME edits', () {
    const formatter = NoteListFormatter();
    final oldValue = _value('- а');
    final pasted = _value('- а\nб');
    expect(formatter.formatEditUpdate(oldValue, pasted), same(pasted));
    final composing = _value('- а\n')
        .copyWith(composing: const TextRange(start: 2, end: 3));
    expect(formatter.formatEditUpdate(oldValue, composing), same(composing));
    expect(formatNote(composing, NoteFormat.heading), same(composing));
  });
}
