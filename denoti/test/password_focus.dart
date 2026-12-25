import 'package:denoti/l10n/generated/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final passwordPlatforms = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

Size get passwordWindow => defaultTargetPlatform == TargetPlatform.iOS
    ? const Size(390, 844)
    : const Size(1040, 780);

Future<void> checkPasswordFocus(
  WidgetTester t,
  List<String> ids, {
  required Finder submit,
}) async {
  Finder field(String id) => find.byKey(ValueKey('protection-$id'));
  EditableText editor(String id) => t.widget<EditableText>(
    find.descendant(of: field(id), matching: find.byType(EditableText)),
  );
  final strings = Strings.of(t.element(field(ids.first)));

  void expectField(String id, String action) {
    expect(
      editor(id).focusNode.hasPrimaryFocus,
      isTrue,
      reason: '$action → $id',
    );
    for (final key in ids) {
      expect(editor(key).obscureText, isTrue);
    }
  }

  Future<void> tab({bool reverse = false}) async {
    if (reverse) await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    if (reverse) await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pumpAndSettle();
  }

  await t.showKeyboard(field(ids.first));
  await t.pumpAndSettle();
  expectField(ids.first, 'Start');
  for (var i = 1; i < ids.length; i++) {
    expect(editor(ids[i - 1]).textInputAction, TextInputAction.next);
    await tab();
    expectField(ids[i], 'Tab');
    await tab(reverse: true);
    expectField(ids[i - 1], 'Shift+Tab');
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await t.testTextInput.receiveAction(TextInputAction.next);
      await t.pumpAndSettle();
      expectField(ids[i], 'Next');
    } else {
      await tab();
      expectField(ids[i], 'Tab');
    }
  }
  expect(editor(ids.last).textInputAction, TextInputAction.done);

  for (final id in ids) {
    await tab();
    final button = find.descendant(
      of: field(id),
      matching: find.byType(IconButton),
    );
    expect(
      t.getSemantics(button),
      isSemantics(
        isButton: true,
        isFocused: true,
        hasTapAction: true,
        tooltip: strings.protectShow,
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    for (final key in ids) {
      expect(editor(key).obscureText, key != id);
    }
    final hide = t.getSemantics(button);
    expect(hide, isSemantics(tooltip: strings.protectHide, hasTapAction: true));
    t.semantics.tap(find.semantics.byPredicate((node) => node.id == hide.id));
    await t.pumpAndSettle();
    expect(editor(id).obscureText, isTrue);
  }
  await tab();
  expect(t.getSemantics(submit), isSemantics(isFocused: true, isEnabled: true));
}
