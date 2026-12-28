import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<JournalStore> openJournal() async {
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    addTearDown(view.reset);
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    return store;
  }

  Future<void> rotate(Size size, {double keyboard = 0}) async {
    final side = size.width < 800 ? 0.0 : 59.0;
    final bottom = side > 0 ? 21.0 : 0.0;
    view.physicalSize = size;
    view.viewPadding = FakeViewPadding(left: side, right: side, bottom: bottom);
    view.padding = FakeViewPadding(
      left: side,
      right: side,
      bottom: keyboard > 0 ? 0 : bottom,
    );
    view.viewInsets = FakeViewPadding(bottom: keyboard);
    await pumpAndSettle();
    expect(takeException(), isNull);
  }

  Future<void> pressKeyed(String name) async {
    final target = _key(name);
    expect(target.hitTestable(), findsOneWidget, reason: name);
    await tap(target);
    await pumpAndSettle();
  }

  void expectVisibleCursor(String field) {
    final editable = find.descendant(
      of: _key(field),
      matching: find.byType(EditableText),
    );
    final state = this.state<EditableTextState>(editable);
    expect(state.widget.focusNode.hasFocus, isTrue);
    final RenderEditable render = state.renderEditable;
    final cursor = render.getLocalRectForCaret(
      state.widget.controller.selection.extent,
    );
    final top = render.localToGlobal(cursor.topLeft);
    final bottom = render.localToGlobal(cursor.bottomRight);
    final visibleHeight = view.physicalSize.height - view.viewInsets.bottom;
    expect(top.dx, greaterThanOrEqualTo(view.padding.left));
    expect(
      bottom.dx,
      lessThanOrEqualTo(view.physicalSize.width - view.padding.right),
    );
    expect(top.dy, greaterThanOrEqualTo(0));
    expect(bottom.dy, lessThanOrEqualTo(visibleHeight));
    expect(
      editable.hitTestable(
        at: Alignment(
          2 * cursor.center.dx / render.size.width - 1,
          2 * cursor.center.dy / render.size.height - 1,
        ),
      ),
      findsOneWidget,
      reason: 'Caret at $top to $bottom in $field',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(
    () => (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load(),
  );
  testWidgets('Day saves before dismissing the keyboard', (t) async {
    final db = await t.openJournal();
    final today = DateUtils.dateOnly(DateTime.now());
    const size = Size(390, 844);
    const keyboard = 336.0;
    const text = 'Ще редагую';
    await t.ensureVisible(_key('day-note'));
    await t.enterText(_key('day-note'), text);
    expect(_key('hide-keyboard'), findsNothing);
    await t.rotate(size, keyboard: keyboard);
    expect(_key('save-day'), findsNothing);
    expect(db.readBetween(today, today)[today]!.note, text);
    final hide = t.getRect(_key('hide-keyboard'));
    expect(size.height - keyboard - hide.bottom, inInclusiveRange(0, 8));
    expect(hide.center.dx, greaterThan(size.width / 2));
    expect(hide.shortestSide, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('Сховати клавіатуру'), findsOneWidget);
    await t.pressKeyed('hide-keyboard');
    expect(t.testTextInput.isVisible, isFalse);
    await t.rotate(size);
    expect(_key('hide-keyboard'), findsNothing);
    expect(_key('tab-2').hitTestable(), findsOneWidget);
    expect(db.readDraft(today), isNull);
    expect(find.text(text), findsOneWidget);
    expect(db.readBetween(today, today)[today]!.note, text);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  for (final (size, keyboard) in [
    (const Size(667, 375), 260.0),
    (const Size(852, 393), 228.0),
    (const Size(874, 402), 240.0),
    (const Size(956, 440), 260.0),
  ]) {
    testWidgets('Day rotation preserves text, cursor and autosave at $size', (
      t,
    ) async {
      final db = await t.openJournal();
      final today = DateUtils.dateOnly(DateTime.now());
      await t.ensureVisible(_key('day-note'));
      await t.enterText(_key('day-note'), 'Перший рядок');
      await t.rotate(const Size(390, 844), keyboard: 310);
      await t.rotate(size, keyboard: keyboard);
      expect(_key('hide-keyboard').hitTestable(), findsOneWidget);
      expect(_key('tab-2'), findsNothing);
      t.expectVisibleCursor('day-note');
      const note = 'Перший рядок\nДругий рядок\nІ ще один рядок\nГотово';
      t.testTextInput.enterText(note);
      await t.pumpAndSettle();
      t.expectVisibleCursor('day-note');
      expect(db.readBetween(today, today)[today]!.note, note);
      await t.pressKeyed('hide-keyboard');
      await t.rotate(size);
      expect(_key('edit-day'), findsNothing);
      expect(db.readBetween(today, today)[today]!.note, note);
      for (final i in [1, 2, 3, 'apps', 4, 0]) {
        await t.pressKeyed('tab-$i');
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets(
      'Notes keep the caret and actions above a landscape keyboard at $size',
      (t) async {
        final db = await t.openJournal();
        await t.pressKeyed('tab-2');
        await t.pressKeyed('notes-tab-all');
        await t.pressKeyed('note-create');
        await t.enterText(_key('note-body'), 'Текст');
        await t.rotate(const Size(390, 844), keyboard: 310);
        await t.rotate(size, keyboard: keyboard);
        t.expectVisibleCursor('note-body');
        expect(_key('hide-keyboard').hitTestable(), findsOneWidget);
        final body = List.filled(14, 'Рядок').join('\n');
        t.testTextInput.enterText(body);
        await t.pumpAndSettle();
        t.expectVisibleCursor('note-body');
        expect(_key('note-format-more').hitTestable(), findsOneWidget);
        await t.pressKeyed('note-done');
        await t.rotate(size);
        expect(db.notes().single.body, body);
        await t.pressKeyed('note-back');
        await t.enterText(_key('note-search'), 'Рядок');
        await t.rotate(size, keyboard: keyboard);
        t.expectVisibleCursor('note-search');
        await t.rotate(const Size(390, 844), keyboard: 310);
        t.expectVisibleCursor('note-search');
        expect(_key('note-open-${db.notes().single.id}'), findsOneWidget);
        await t.pressKeyed('hide-keyboard');
        expect(t.testTextInput.isVisible, isFalse);
        await t.rotate(const Size(390, 844));
        expect(find.text('Рядок'), findsWidgets);
        expect(_key('hide-keyboard'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }
}
