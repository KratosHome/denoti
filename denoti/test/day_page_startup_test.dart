import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  Future<void> start(WidgetTester t, Size size) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti.launch(store: store));
    await t.pumpAndSettle();
    await t.tap(find.text('Почати'));
    await t.pump();
  }

  testWidgets(
    'The first day frame includes every visible card and retains the editor',
    (t) async {
      final wide = defaultTargetPlatform == TargetPlatform.macOS;
      final size = wide ? const Size(940, 650) : const Size(402, 874);
      await start(t, size);
      final note = find.descendant(
        of: _key('day-note'),
        matching: find.byType(EditableText),
      );
      final editor = t.state<EditableTextState>(note);
      final scroll = t.widget<DayPage>(find.byType(DayPage)).scrollController!;
      final first = t.getRect(_key('card-work'));
      expect(first.top, lessThan(size.height));
      final sport = _key('card-sport');
      expect(sport, wide ? findsOneWidget : findsNothing);
      expect(_key('card-love'), findsNothing);

      editor.widget.focusNode.requestFocus();
      await t.pump();
      expect(t.state(note), same(editor));
      expect(t.getRect(_key('card-work')), first);
      expect(scroll.offset, 0);
      expect(editor.widget.focusNode.hasFocus, isTrue);
      expect(t.getRect(sport).top < size.height, wide);
      final last = _key('card-love');
      expect(t.getRect(last).top, greaterThanOrEqualTo(size.height));
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(t.state(note), same(editor));
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets('A collapsed first area leaves space for the next card', (
    t,
  ) async {
    final now = DateTime.now();
    store.setAreaClosed('work', now, true, now: now);
    const size = Size(402, 874);
    await start(t, size);
    expect(_key('area-work-reopen'), findsOneWidget);
    final card = t.getRect(_key('card-sport'));
    expect(card.top, lessThan(size.height));
    expect(card.bottom, greaterThan(size.height));
    await t.pump();
    expect(t.getRect(_key('card-sport')), card);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Resizing during the transition keeps focus and undo history', (
    t,
  ) async {
    await start(t, const Size(940, 650));
    final note = find.descendant(
      of: _key('day-note'),
      matching: find.byType(EditableText),
    );
    final editor = t.state<EditableTextState>(note);
    editor.widget.focusNode.requestFocus();
    t.view.physicalSize = const Size(1040, 720);
    await t.pump();
    expect(t.state(note), same(editor));
    expect(editor.widget.focusNode.hasFocus, isTrue);
    expect(_key('card-love'), findsOneWidget);
    await t.enterText(note, 'First');
    await t.pump(const Duration(seconds: 1));
    await t.enterText(note, 'Second');
    t.view.physicalSize = const Size(940, 650);
    await t.pump(const Duration(seconds: 1));
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await t.pump();
    expect(editor.widget.controller.text, 'First');
    expect(editor.widget.focusNode.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('A restored offset keeps the full scroll range from frame one', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    final scroll = ScrollController(initialScrollOffset: 800);
    addTearDown(scroll.dispose);
    final day = DateUtils.dateOnly(DateTime.now());
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: DayPage(
            store: store,
            today: day,
            selected: day,
            scrollController: scroll,
            areaRevision: 0,
            onSelect: (_) {},
            onProgressChanged: () {},
            onAreasChanged: () {},
          ),
        ),
      ),
    );
    expect(scroll.offset, 800);
    final end = scroll.position.maxScrollExtent;
    expect(_key('card-love'), findsOneWidget);
    await t.pump();
    expect(scroll.offset, 800);
    expect(scroll.position.maxScrollExtent, end);
  });
}
