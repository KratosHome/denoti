import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

typedef _Layout = ({Size size, double side, double bottom, double keyboard});

extension on WidgetTester {
  void fit(_Layout layout, {bool typing = false}) {
    view.physicalSize = layout.size;
    view.viewPadding = FakeViewPadding(
      left: layout.side,
      right: layout.side,
      bottom: layout.bottom,
    );
    view.padding = FakeViewPadding(
      left: layout.side,
      right: layout.side,
      bottom: typing ? 0 : layout.bottom,
    );
    view.viewInsets = FakeViewPadding(bottom: typing ? layout.keyboard : 0);
  }

  Future<void> choose(String id, {_Layout? aboveKeyboard}) async {
    final control = _key(id);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    expect(control.hitTestable(), findsOneWidget, reason: id);
    if (aboveKeyboard != null) {
      final rect = getRect(control);
      expect(rect.top, greaterThanOrEqualTo(0), reason: id);
      expect(
        rect.bottom,
        lessThanOrEqualTo(
          aboveKeyboard.size.height - aboveKeyboard.keyboard + .1,
        ),
        reason: id,
      );
    }
    await tap(control);
    await pumpAndSettle();
  }

  void expectCaret(String id, _Layout layout) {
    final field = find.descendant(
      of: _key(id),
      matching: find.byType(EditableText),
    );
    final editor = state<EditableTextState>(field);
    expect(editor.widget.focusNode.hasFocus, isTrue, reason: id);
    final render = editor.renderEditable;
    final position = editor.widget.controller.selection.extent;
    final caret = render
        .getLocalRectForCaret(position)
        .shift(render.localToGlobal(Offset.zero));
    final viewport = getRect(
      find
          .ancestor(of: field, matching: find.byType(SingleChildScrollView))
          .first,
    );
    final visible = viewport
        .intersect(
          Rect.fromLTRB(
            layout.side,
            0,
            layout.size.width - layout.side,
            layout.size.height - layout.keyboard,
          ),
        )
        .inflate(1);
    expect(
      visible.contains(caret.topLeft) && visible.contains(caret.bottomRight),
      isTrue,
      reason: '$id caret $caret outside $visible',
    );
  }

  Future<void> typeWithKeyboard(String id, String text, _Layout layout) async {
    final field = find.descendant(
      of: _key(id),
      matching: find.byType(EditableText),
    );
    await Scrollable.ensureVisible(element(field), alignment: .5);
    await pumpAndSettle();
    await tap(field);
    await pumpAndSettle();
    fit(layout, typing: true);
    await pumpAndSettle();
    expectCaret(id, layout);
    testTextInput.enterText(text);
    await pumpAndSettle();
    expectCaret(id, layout);
    expect(widget<EditableText>(field).controller.text, text);
  }
}

void main() {
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted()
      ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true));
    addTearDown(store.close);
  });

  Future<void> open(WidgetTester t, _Layout layout) async {
    t.view.devicePixelRatio = 1;
    t.fit(layout);
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  for (final layout in const <_Layout>[
    (size: Size(667, 375), side: 0, bottom: 0, keyboard: 260),
    (size: Size(844, 390), side: 47, bottom: 21, keyboard: 230),
  ]) {
    group('Landscape ${layout.size}', () {
      testWidgets('rotating mid-edit keeps the area name and focus', (t) async {
        const portrait = (
          size: Size(390, 844),
          side: 0.0,
          bottom: 34.0,
          keyboard: 300.0,
        );
        await open(t, portrait);
        await t.choose('area-work-edit');
        await t.typeWithKeyboard('area-name', 'Навчання', portrait);
        t.fit(layout, typing: true);
        await t.pumpAndSettle();
        t.expectCaret('area-name', layout);
        await t.choose('area-save', aboveKeyboard: layout);
        expect(
          store.listAreas().singleWhere((area) => area.id == 'work').name,
          'Навчання',
        );
      });

      testWidgets('area question and save from the area manager', (t) async {
        await open(t, layout);
        await t.choose('tab-4');
        await t.choose('settings-areas');
        await t.choose('manage-work');
        await t.typeWithKeyboard('area-question', 'Що вдалося?', layout);
        await t.choose('area-save', aboveKeyboard: layout);
        expect(
          store.listAreas().singleWhere((area) => area.id == 'work').question,
          'Що вдалося?',
        );
      });

      testWidgets('custom field keeps focus when the keyboard appears', (
        t,
      ) async {
        await open(t, layout);
        await t.choose('area-work-edit');
        await t.choose('area-add-field');
        await t.typeWithKeyboard('area-field', 'Дзвінки', layout);
        await t.typeWithKeyboard('area-unit', 'разів', layout);
        await t.choose('field-save', aboveKeyboard: layout);
        expect(_key('area-unit'), findsNothing);
        await t.choose('area-save', aboveKeyboard: layout);
        expect(
          store
              .listAreas()
              .singleWhere((area) => area.id == 'work')
              .allFields
              .singleWhere((field) => field.name == 'Дзвінки')
              .unit,
          'разів',
        );
      });

      testWidgets('tracker duration and save', (t) async {
        await open(t, layout);
        await t.choose('tab-4');
        await t.choose('settings-trackers');
        await t.typeWithKeyboard('period-length', '5', layout);
        await t.choose('tracker-save', aboveKeyboard: layout);
        expect(store.trackerSettings.periodLength, 5);
      });

      testWidgets('private counter input and save', (t) async {
        await open(t, layout);
        await t.choose('counter-history');
        await t.choose('counter-edit');
        await t.typeWithKeyboard('private-counter-value', '3', layout);
        await t.choose('private-counter-save', aboveKeyboard: layout);
        final day = DateUtils.dateOnly(DateTime.now());
        expect(store.readTracking(day, day)[day]?.count, 3);
      });

      testWidgets('expanded area keeps multiline caret visible', (t) async {
        await open(t, layout);
        await t.choose('area-work-expand');
        const note = 'Один\nДва\nТри\nЧотири\nП’ять\nШість';
        await t.typeWithKeyboard('area-work-full-note', note, layout);
        await t.choose('area-work-apply', aboveKeyboard: layout);
        final day = DateUtils.dateOnly(DateTime.now());
        expect(store.readAreasBetween(day, day)[day]?['work']?.note, note);
        expect(store.readDraft(day), isNull);
      });
    });
  }
}
