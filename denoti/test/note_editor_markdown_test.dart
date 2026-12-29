import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

Finder _k(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final target = _k(key);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget, reason: key);
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> open(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    await choose('notes-tab-all');
  }

  TextEditingController get body =>
      widget<TextField>(_k('note-body')).controller!;

  Future<void> shortcut(LogicalKeyboardKey key, {bool shift = false}) async {
    await sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) await sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await sendKeyEvent(key);
    if (shift) await sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await pumpAndSettle();
  }
}

void main() {
  JournalStore setup({Directory? directory}) {
    final store = directory == null
        ? JournalStore.memory()
        : JournalStore.open(directory);
    addTearDown(store.close);
    return store
      ..markStarted()
      ..setLanguage('uk');
  }

  testWidgets(
    'Toggle identical checklist items without rewriting links, fences or CRLF',
    (t) async {
      final store = setup();
      final date = DateUtils.dateOnly(DateTime.now());
      final task = store.addPlan(
        PlanDraft(title: 'Похід', start: date, minutes: 480),
      );
      final links = NoteLinks(
        areas: ['sport'],
        days: [date],
        tasks: [(planId: task, day: null)],
      );
      const body =
          '- [ ] 🏔 **Вода**\r\n- [ ] 🏔 **Вода**\r\n~~~\r\n- [x] код\r\n~~~\r\n';
      final note = store.saveNote(title: '', body: body, links: links);
      store.setNotePinned(note.id, true);
      await t.open(store);
      expect(find.text('🏔 Вода'), findsOneWidget);
      await t.choose('note-open-${note.id}');
      expect(find.text('0 із 2'), findsOneWidget);
      expect(_k('note-check-2'), findsNothing);
      await t.choose('note-check-1');
      expect(find.text('1 із 2'), findsOneWidget);
      const checked =
          '- [ ] 🏔 **Вода**\r\n- [x] 🏔 **Вода**\r\n~~~\r\n- [x] код\r\n~~~\r\n';
      final saved = store.notes().single;
      expect(saved.body, checked);
      expect(saved.links, links);
      expect(saved.pinned, isTrue);
      expect(store.plansBetween(date, date).single.done, isFalse);
      await t.choose('note-mode-markdown');
      expect(t.body.text, checked);
      await t.choose('note-mode-read');
      await t.choose('note-back');
      expect(find.text('1/2'), findsOneWidget);
      await t.choose('note-open-${note.id}');
      await t.choose('note-check-1');
      expect(store.notes().single.body, body);
    },
  );

  testWidgets('Keep selection across modes, undo and redo just the format', (
    t,
  ) async {
    final store = setup();
    await t.open(store);
    await t.choose('note-create');
    await t.enterText(_k('note-body'), 'Ранкова кава');
    const select = TextSelection(baseOffset: 8, extentOffset: 12);
    t.body.selection = select;
    await t.pump();
    await t.choose('note-format-bold');
    expect(t.body.text, 'Ранкова **кава**');
    final value = t.body.value;
    await t.choose('note-mode-markdown');
    expect(t.body.value, value);
    await t.choose('note-undo');
    expect(t.body.text, 'Ранкова кава');
    expect(t.body.selection, select);
    await t.choose('note-redo');
    expect(t.body.value, value);
    await t.choose('note-mode-text');
    await t.choose('note-mode-read');
    expect(find.text('Ранкова кава'), findsOneWidget);
    await t.choose('note-back');
    expect(store.notes(query: 'ранкова кава').single.body, 'Ранкова **кава**');
    expect(store.notes(query: '**кава**'), hasLength(1));
    expect(find.text('Ранкова кава'), findsOneWidget);
  });

  testWidgets(
    'Keyboard formatting and undo use the same history as the toolbar',
    (t) async {
      final store = setup();
      await t.open(store, size: const Size(1040, 700));
      await t.choose('note-create');
      await t.enterText(_k('note-title'), 'Зустріч');
      await t.enterText(_k('note-body'), 'План');
      t.body.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
      await t.pump();
      await t.shortcut(LogicalKeyboardKey.keyI);
      expect(t.body.text, '*План*');
      await t.shortcut(LogicalKeyboardKey.keyZ);
      expect(t.body.text, 'План');
      await t.choose('note-redo');
      expect(t.body.text, '*План*');
      await t.choose('note-undo');
      await t.choose('note-format-checklist');
      expect(t.widget<IconButton>(_k('note-redo')).onPressed, isNull);
      await t.pump(const Duration(milliseconds: 500));
      expect(store.notes().single.body, '- [ ] План');
      await t.choose('note-done');
      expect(find.text('0 із 1'), findsOneWidget);
    },
  );

  testWidgets('An outdated checkbox cannot replace newer text or links', (
    t,
  ) async {
    final store = setup();
    final note = store.saveNote(
      title: '',
      body: '- [ ] Перший',
      links: const NoteLinks(),
    );
    await t.open(store);
    await t.choose('note-open-${note.id}');
    const links = NoteLinks(areas: ['sport']);
    store.saveNote(
      id: note.id,
      title: 'Нове',
      body: '- [ ] Інший',
      links: links,
    );
    await t.choose('note-check-0');
    expect(store.notes().single.body, '- [ ] Інший');
    expect(find.text('Нове'), findsOneWidget);
    await t.choose('note-check-0');
    expect(store.notes().single.body, '- [x] Інший');
    expect(store.notes().single.links, links);
    expect(syncEditors(store).value, 0);
  });

  testWidgets(
    'A checklist write failure can retry without producing a second note',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('denoti_markdown_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = setup(directory: dir);
      final note = store.saveNote(
        title: 'План',
        body: '- [ ] Зарядка',
        links: const NoteLinks(),
      );
      final sql = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(sql.close);
      sql.execute(
        "CREATE TRIGGER fail_toggle BEFORE UPDATE ON notes BEGIN SELECT RAISE(ABORT,'fail'); END",
      );
      await t.open(store);
      await t.choose('note-open-${note.id}');
      await t.choose('note-check-0');
      expect(_k('note-retry'), findsOneWidget);
      expect(syncEditors(store).value, 1);
      syncUpdates(store).value++;
      await t.pumpAndSettle();
      expect(store.notes().single.body, note.body);
      sql.execute('DROP TRIGGER fail_toggle');
      await t.choose('note-retry');
      expect(syncEditors(store).value, 0);
      expect(_k('note-retry'), findsNothing);
      expect(store.notes().single.body, '- [x] Зарядка');
      await t.choose('note-edit');
      expect(t.body.text, '- [x] Зарядка');
    },
  );

  testWidgets(
    'Rich editor spans are lossless including composing text and empty lines',
    (t) async {
      final store = setup();
      const body = '## Київ\r\n\r\n> **Місто** і ~~~\n  * текст 🐈\n\n';
      final note = store.saveNote(
        title: 'Фото',
        body: body,
        links: const NoteLinks(),
      );
      await t.open(store);
      await t.choose('note-open-${note.id}');
      await t.choose('note-edit');
      void check() {
        final span = t.body.buildTextSpan(
          context: t.element(_k('note-body')),
          style: null,
          withComposing: true,
        );
        expect(span.toPlainText(), body);
      }

      check();
      t.body.value = t.body.value.copyWith(
        composing: const TextRange(start: 3, end: 7),
      );
      check();
      t.body.clearComposing();
      await t.choose('note-mode-markdown');
      check();
      await t.choose('note-back');
      expect(store.notes().single.updatedAt, note.updatedAt);
    },
  );

  testWidgets(
    'Compact reading, large text and list continuation keep the first task',
    (t) async {
      final store = setup();
      final note = store.saveNote(
        title: '',
        body: '- [x] Лист',
        links: const NoteLinks(),
      );
      await t.open(store, size: const Size(320, 568));
      await t.choose('note-open-${note.id}');
      await t.choose('note-read-size');
      expect(find.text('1 із 1'), findsOneWidget);
      await t.choose('note-edit');
      t.body.selection = TextSelection.collapsed(offset: t.body.text.length);
      await t.pump();
      await t.enterText(_k('note-body'), '- [x] Лист\n');
      expect(t.body.text, '- [x] Лист\n- [ ] ');
      await t.enterText(_k('note-body'), '- [x] Лист\n- [ ] Спорт');
      await t.choose('note-done');
      expect(find.text('1 із 2'), findsOneWidget);
      await t.choose('note-check-1');
      expect(store.notes().single.body, '- [x] Лист\n- [x] Спорт');
    },
  );
}
