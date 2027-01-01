import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/protection_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  for (final id in ['backup-password', 'backup-repeat', 'password']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'iOS keeps the caret visible after masking $id at ${scale}x',
        (t) async {
          final lock = id == 'password';
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = const Size(375, 667);
          addTearDown(t.view.reset);
          t.platformDispatcher.brieflyShowPasswordTestValue = true;
          addTearDown(t.platformDispatcher.resetBrieflyShowPassword);
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          const protection = MethodChannel('test.caret.protection');
          const backup = MethodChannel('app.denoti.journal/backup');
          final messenger = t.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(
            protection,
            (call) async => {
              'accepted': true,
              'enabled': lock,
              'biometric': false,
              'kind': 'none',
              'delay': 0,
              'retryAfter': 0,
            },
          );
          messenger.setMockMethodCallHandler(backup, (call) async => null);
          addTearDown(() {
            messenger.setMockMethodCallHandler(protection, null);
            messenger.setMockMethodCallHandler(backup, null);
          });
          final store = JournalStore.memory()..markStarted();
          addTearDown(store.close);
          await t.pumpWidget(
            Denoti(store: store, protectionChannel: protection),
          );
          await t.pumpAndSettle();
          if (!lock) {
            unawaited(
              showJournalBackup(t.element(find.byType(Scaffold).first)),
            );
            await t.pumpAndSettle();
          }
          final field = find.byKey(ValueKey('protection-$id'));
          await t.showKeyboard(field);
          t.view.viewInsets = const FakeViewPadding(bottom: 300);
          await t.pumpAndSettle();
          final phrase = scale == 2
              ? 'Тестовий пароль'
              : 'Фіолетовий ліс у горах';
          for (final suffix in ['!', 'і']) {
            await t.enterText(field, phrase);
            await t.pumpAndSettle();
            final text = phrase + suffix;
            t.testTextInput.enterText(text);
            await t.pump();
            for (var i = 0; i < 8; i++) {
              await t.pump(const Duration(milliseconds: 500));
            }
            await t.pumpAndSettle();
            void checkCaret() {
              final editor = t.state<EditableTextState>(
                find.descendant(of: field, matching: find.byType(EditableText)),
              );
              final render = editor.renderEditable;
              final selection = editor.widget.controller.selection;
              expect(editor.widget.focusNode.hasPrimaryFocus, isTrue);
              expect(editor.widget.obscureText, isTrue);
              expect(
                render.text?.toPlainText(),
                editor.widget.obscuringCharacter * text.length,
              );
              expect(selection, TextSelection.collapsed(offset: text.length));
              final caret = render.getLocalRectForCaret(selection.extent);
              expect(caret.left, greaterThanOrEqualTo(-.5));
              expect(caret.right, lessThanOrEqualTo(render.size.width + .5));
            }

            checkCaret();
            t.view.physicalSize = const Size(667, 375);
            t.view.viewInsets = const FakeViewPadding(bottom: 170);
            await t.pumpAndSettle();
            checkCaret();
            t.view.physicalSize = const Size(375, 667);
            t.view.viewInsets = const FakeViewPadding(bottom: 300);
            await t.pumpAndSettle();
            checkCaret();
          }
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}
