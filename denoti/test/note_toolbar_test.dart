import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/note_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: id);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget, reason: id);
    await tap(target);
    await pumpAndSettle();
  }

  Future<JournalStore> compose({
    Size size = const Size(390, 844),
    String locale = 'uk',
  }) async {
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage(locale);
    addTearDown(store.close);
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    await choose('note-create');
    return store;
  }

  TextField get body => widget<TextField>(_key('note-body'));

  Future<void> selectWord() async {
    await enterText(_key('note-body'), 'Мій день');
    body.controller!.selection = const TextSelection(
      baseOffset: 8,
      extentOffset: 4,
    );
    await pumpAndSettle();
  }
}

void main() {
  testWidgets('Quick actions keep focus and apply to the selected text', (
    t,
  ) async {
    final store = await t.compose();
    for (final name in [
      'heading',
      'bold',
      'italic',
      'bullets',
      'checklist',
      'quote',
      'code',
      'more',
    ]) {
      final control = _key('note-format-$name');
      expect(control.hitTestable(), findsOneWidget, reason: name);
      expect(t.getSize(control).shortestSide, greaterThanOrEqualTo(44));
    }
    await t.selectWord();
    await t.choose('note-format-bold');
    expect(t.body.focusNode!.hasFocus, isTrue);
    final value = t.body.controller!.value;
    expect(value.selection.textInside(value.text), 'день');
    await t.choose('note-back');
    expect(store.notes().single.body, 'Мій **день**');
  });

  testWidgets('Formatting menu previews selection and offers every format', (
    t,
  ) async {
    final store = await t.compose(size: const Size(900, 680));
    await t.selectWord();
    await t.choose('note-format-more');
    expect(t.widget<Text>(_key('note-style-selection')).data, 'день');
    for (final format in NoteFormat.values) {
      final control = _key('note-style-${format.name}');
      expect(control, findsOneWidget);
      expect(t.getSize(control).height, greaterThanOrEqualTo(44));
    }
    await t.choose('note-style-close');
    expect(t.body.controller!.text, 'Мій день');
    expect(
      t.body.controller!.selection.textInside(t.body.controller!.text),
      'день',
    );
    await t.choose('note-format-more');
    await t.choose('note-style-strike');
    expect(t.body.focusNode!.hasFocus, isTrue);
    await t.choose('note-back');
    expect(store.notes().single.body, 'Мій ~~день~~');
  });

  testWidgets('More stays pinned while scrolling in a narrow RTL editor', (
    t,
  ) async {
    final store = await t.compose(size: const Size(320, 568), locale: 'ar');
    await t.enterText(_key('note-body'), 'ملاحظة');
    t.view.viewInsets = const FakeViewPadding(bottom: 220);
    await t.pumpAndSettle();
    final more = _key('note-format-more');
    final position = t.getRect(more);
    expect(position.bottom, lessThanOrEqualTo(348));
    await t.drag(_key('note-format-italic'), const Offset(180, 0));
    await t.pumpAndSettle();
    expect(t.getRect(more), position);
    expect(_key('note-format-code').hitTestable(), findsOneWidget);
    await t.choose('note-format-more');
    expect(_key('note-style-selection'), findsNothing);
    await t.choose('note-style-numbered');
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    await t.choose('note-back');
    expect(store.notes().single.body, '1. ملاحظة');
  });
}
