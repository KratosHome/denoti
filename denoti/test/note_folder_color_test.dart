import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> openFolders(JournalStore store, {double width = 390}) async {
    view.devicePixelRatio = 1;
    view.physicalSize = Size(width, 844);
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await go('tab-2');
  }

  Future<void> go(String id) async {
    final target = _key(id);
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(target), alignment: .5);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget, reason: id);
    await tap(target);
    await pumpAndSettle();
  }

  void expectFolderTint(String id, Color color, {bool selected = false}) {
    final icon = find.descendant(
      of: _key(id),
      matching: find.byIcon(
        selected ? Icons.folder_open_outlined : Icons.folder_outlined,
      ),
    );
    expect(
      widget<Icon>(icon).color ?? IconTheme.of(element(icon)).color,
      color,
      reason: id,
    );
  }

  Future<void> editFolder(String id) async {
    await go('folder-menu-$id');
    await go('folder-rename-action');
  }
}

void main() {
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  testWidgets('Color is saved with the folder, cancellable and resettable', (
    t,
  ) async {
    await t.openFolders(store);
    await t.go('folder-create');
    expect(t.widget<FilledButton>(_key('folder-save')).onPressed, isNull);
    expect(
      t.getSemantics(_key('folder-color-auto')),
      isSemantics(label: 'Автоматично', isSelected: true, isButton: true),
    );
    await t.enterText(_key('folder-name'), ' Робота ');
    await t.go('folder-color-1');
    expect(
      t.getSemantics(_key('folder-color-1')),
      isSemantics(label: 'Золотистий', isSelected: true, hasTapAction: true),
    );
    expect(t.getSize(_key('folder-color-1')), const Size.square(48));
    await t.go('folder-save');
    final folder = store.noteFolders().single;
    expect(folder.name, 'Робота');
    expect(folder.color, 1);
    expect(
      t.widget<Icon>(find.byIcon(Icons.folder_open_rounded)).color,
      AppTheme.orbit.gold,
    );
    await t.editFolder(folder.id);
    expect(syncEditors(store).value, 1);
    expect(find.text('Колір папки · Золотистий'), findsOneWidget);
    await t.go('folder-color-2');
    await t.tap(find.text('Скасувати'));
    await t.pumpAndSettle();
    expect(syncEditors(store).value, 0);
    expect(store.noteFolders().single.color, 1);
    await t.editFolder(folder.id);
    await t.go('folder-color-3');
    await t.go('folder-save');
    expect(syncEditors(store).value, 0);
    expect(store.noteFolders().single.color, 3);
    await t.go('folder-back');
    t.expectFolderTint('folder-${folder.id}', AppTheme.orbit.pink);
    await t.editFolder(folder.id);
    await t.enterText(_key('folder-name'), 'Подорожі');
    await t.go('folder-color-auto');
    await t.go('folder-save');
    expect(store.noteFolders().single.name, 'Подорожі');
    expect(store.noteFolders().single.color, isNull);
    const theme = AppTheme.orbit;
    t.expectFolderTint(
      'folder-${folder.id}',
      [
        theme.accent,
        theme.gold,
        theme.mint,
        theme.pink,
      ][folder.id.codeUnitAt(0) % 4],
    );
  });

  testWidgets(
    'Desktop tree, card, editor and destination use the same theme tint',
    (t) async {
      const theme = AppTheme.porcelain;
      store.setThemeKey(theme.name);
      final folder = store.createNoteFolder('Архів', color: 2);
      final note = store.saveNote(
        title: 'План',
        body: '',
        links: const NoteLinks(),
        initialFolderId: folder,
      );
      await t.openFolders(store, width: 1080);
      t.expectFolderTint('tree-$folder', theme.mint);
      t.expectFolderTint('folder-$folder', theme.mint);
      await t.go('folder-$folder');
      t.expectFolderTint('tree-$folder', theme.mint, selected: true);
      t.expectFolderTint('note-row-${note.id}', theme.mint);
      await t.go('note-open-${note.id}');
      t.expectFolderTint('note-folder', theme.mint);
      await t.go('note-folder');
      t.expectFolderTint('folder-destination-$folder', theme.mint);
      await t.go('folder-picker-create');
      await t.enterText(_key('folder-name'), 'Плани');
      await t.go('folder-color-0');
      await t.go('folder-save');
      final id = store.noteFolderIds()[note.id];
      expect(store.noteFolders().singleWhere((f) => f.id == id).color, 0);
      t.expectFolderTint('note-folder', theme.accent);
      await t.go('note-back');
      await t.go('notes-tab-all');
      t.expectFolderTint('note-row-${note.id}', theme.accent);
    },
  );

  testWidgets(
    'A narrow dialog keeps the draft and keyboard focus as insets change',
    (t) async {
      final id = store.createNoteFolder('Робота');
      await t.openFolders(store, width: 320);
      await t.editFolder(id);
      const name = 'Планування весняної подорожі до Карпат';
      await t.enterText(_key('folder-name'), name);
      await t.pumpAndSettle();
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      t.view.physicalSize = const Size(320, 568);
      t.view.viewInsets = const FakeViewPadding(bottom: 220);
      await t.pumpAndSettle();
      final text = find.descendant(
        of: _key('folder-name'),
        matching: find.byType(EditableText),
      );
      expect(t.widget<EditableText>(text).controller.text, name);
      expect(t.widget<EditableText>(text).focusNode.hasFocus, isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        t.getSemantics(_key('folder-color-auto')),
        isSemantics(isFocused: true),
      );
      await t.go('folder-color-2');
      await t.go('folder-save');
      expect(store.noteFolders().single.name, name);
      expect(store.noteFolders().single.color, 2);
      expect(t.takeException(), isNull);
    },
  );
}
