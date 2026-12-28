import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

const _strict = bool.fromEnvironment('DENOTI_STRICT_TARGETS');
Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> open(String id) async {
    final target = _key(id);
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(target), alignment: .5);
      await pumpAndSettle();
    }
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> back() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }

  Future<void> backGesture({required bool cancel}) async {
    const channel = SystemChannels.backGesture;
    Future<void> send(String event, [double? progress]) async {
      final args = progress == null
          ? null
          : {
              'touchOffset': [2 + 160 * progress, 330.0],
              'progress': progress,
              'swipeEdge': SwipeEdge.left.index,
            };
      final response = await binding.defaultBinaryMessenger
          .handlePlatformMessage(
            channel.name,
            channel.codec.encodeMethodCall(MethodCall(event, args)),
            null,
          );
      channel.codec.decodeEnvelope(response!);
      await pump(const Duration(milliseconds: 16));
    }

    await send('startBackGesture', 0);
    await send('updateBackGestureProgress', .55);
    await send(cancel ? 'cancelBackGesture' : 'commitBackGesture');
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);
  void audit(
    String name,
    Future<void> Function(WidgetTester, AuditFixture) run,
  ) {
    testWidgets('A6 $name', (t) async {
      debugAppleServicesOverride = false;
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 800);
      t.view.padding = t.view.viewPadding = const FakeViewPadding(
        top: 24,
        bottom: 24,
      );
      t.view.systemGestureInsets = const FakeViewPadding(
        left: 24,
        right: 24,
        bottom: 24,
      );
      addTearDown(t.view.reset);
      final profile = AuditFixture();
      await t.pumpWidget(Denoti(store: profile.store));
      await t.pumpAndSettle();
      await run(t, profile);
      await t.pumpWidget(const SizedBox.shrink());
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  audit('cancel and commit back on a pending note', (t, profile) async {
    await t.open('tab-2');
    await t.open('note-create');
    const text = 'Дорога до озера';
    final field = _key('note-body');
    await t.enterText(field, text);
    await t.pump();
    await t.backGesture(cancel: true);
    expect(field, findsOneWidget);
    expect(find.text(text), findsOneWidget);
    await t.enterText(field, '$text!');
    await t.pump();
    await t.backGesture(cancel: false);
    expect(_key('note-create'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    profile.reopen();
    expect(
      profile.store.notes().where((note) => note.body == '$text!'),
      hasLength(1),
    );
    expect(profile.store.notes(), hasLength(2));
  });

  audit('back closes only the area sheet before cancelling a plan', (
    t,
    profile,
  ) async {
    await t.open('tab-1');
    await t.open('plan-add');
    const title = 'Вечірня прогулянка';
    await t.enterText(_key('plan-title'), title);
    await t.open('plan-area');
    await t.back();
    expect(_key('plan-area-work'), findsNothing);
    expect(find.text(title), findsOneWidget);
    await t.backGesture(cancel: true);
    expect(find.text(title), findsOneWidget);
    await t.backGesture(cancel: false);
    expect(_key('plan-add'), findsOneWidget);
    final day = DateUtils.dateOnly(DateTime.now());
    expect(
      profile.store.plansBetween(day, day).where((p) => p.plan.title == title),
      isEmpty,
    );
  });

  audit('completion action belongs to the task checkbox', (t, profile) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final store = profile.store;
    final id = store.addPlan(
      PlanDraft(title: 'Перевірити маршрут', start: today, minutes: 480),
    );
    await t.open('tab-1');
    final toggle = t.getSemantics(_key('plan-toggle-$id'));
    final details = t.getSemantics(_key('plan-open-$id'));
    expect(toggle.id, isNot(details.id));
    expect(toggle, isSemantics(hasTapAction: true));
    if (_strict) {
      final label = StringsUk().planCheck;
      expect(toggle.label, contains(label));
      expect(details.label, isNot(contains(label)));
      expect(toggle, isSemantics(hasCheckedState: true, isChecked: false));
    }
    toggle.owner!.performAction(toggle.id, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(
      store.plansBetween(today, today).singleWhere((p) => p.id == id).done,
      isTrue,
    );
  });

  audit('linked note has a named action for adding another link', (
    t,
    profile,
  ) async {
    await t.open('tab-2');
    await t.open('notes-tab-all');
    await t.open('note-open-${profile.store.notes().single.id}');
    final icon = find.descendant(
      of: _key('note-link'),
      matching: find.byIcon(Icons.add_rounded),
    );
    final action = t.getSemantics(icon);
    expect(action, isSemantics(hasTapAction: true));
    if (_strict) {
      final data = action.getSemanticsData();
      expect([data.label, data.tooltip], contains(StringsUk().noteLinkTitle));
    }
    action.owner!.performAction(action.id, SemanticsAction.tap);
    await t.pumpAndSettle();
    expect(_key('note-link-area'), findsOneWidget);
    await t.back();
  });

  audit('accessibility action moves an area without dragging', (
    t,
    profile,
  ) async {
    await t.open('tab-4');
    await t.open('settings-areas');
    final handle = _key('area-drag-sport');
    final up = WidgetsLocalizations.of(t.element(handle)).reorderItemUp;
    var node = t.getSemantics(handle);
    while (node.getSemanticsData().customSemanticsActionIds?.isNotEmpty !=
        true) {
      expect(node.parent, isNotNull, reason: 'Missing reorder action');
      node = node.parent!;
    }
    final actions = node.getSemanticsData().customSemanticsActionIds!;
    final action = actions.singleWhere(
      (id) => CustomSemanticsAction.getAction(id)?.label == up,
    );
    node.owner!.performAction(node.id, SemanticsAction.customAction, action);
    await t.pumpAndSettle();
    await t.open('area-done');
    await t.pumpWidget(const SizedBox.shrink());
    profile.reopen();
    expect(profile.store.listAreas().first.id, 'sport');
    final day = AuditFixture.day;
    expect(profile.store.readAreasBetween(day, day)[day]!['work']!.rating, 4);
  });

  audit('week swipe and edge input leave the right date selected', (
    t,
    _,
  ) async {
    await t.open('tab-1');
    final today = DateUtils.dateOnly(DateTime.now());
    Finder date(int delta) {
      final day = DateUtils.addDaysToDate(today, delta);
      return _key('plan-day-${day.toIso8601String().substring(0, 10)}');
    }

    final y = t.getCenter(date(0)).dy;
    Future<void> swipe(double x, double dx, int expected) async {
      await t.flingFrom(Offset(x, y), Offset(dx, 0), 900);
      await t.pumpAndSettle();
      expect(t.getSemantics(date(expected)), isSemantics(isSelected: true));
    }

    await swipe(285, -190, 7);
    await swipe(45, 212, 0);
    await swipe(2, 210, 0);
    await swipe(358, -210, 0);
    final days = [
      for (var i = -6; i <= 6; i++)
        if (date(i).evaluate().isNotEmpty) date(i),
    ];
    expect(days, hasLength(7));
    final controls = [...days, _key('plan-select-date')];
    final sizes = [
      for (final control in controls) t.getSize(control).shortestSide,
    ];
    final adjacent = date(1).evaluate().isEmpty ? date(-1) : date(1);
    await t.tap(adjacent);
    await t.pumpAndSettle();
    expect(t.getSemantics(adjacent), isSemantics(isSelected: true));
    if (_strict) expect(sizes, everyElement(greaterThanOrEqualTo(48)));
  });

  audit('new note opens from the left edge of its button', (t, _) async {
    await t.open('tab-2');
    final rect = t.getRect(_key('note-create'));
    final left = _strict ? rect.center.dx - 23 : rect.left + 1;
    await t.tapAt(Offset(left, rect.center.dy));
    await t.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(_key('note-body'), findsOneWidget);
  });

  for (final id in ['day-note', 'plan-title', 'note-body']) {
    audit('keyboard dismissal keeps $id after rotation', (t, _) async {
      if (id == 'plan-title') {
        await t.open('tab-1');
        await t.open('plan-add');
      } else if (id == 'note-body') {
        await t.open('tab-2');
        await t.open('note-create');
      }
      const text = 'Дорога до озера';
      await t.enterText(_key(id), text);
      t.view.padding = const FakeViewPadding(top: 24);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      final hide = _key('hide-keyboard');
      final portrait = t.getSize(hide);
      t.view.physicalSize = const Size(800, 360);
      t.view.viewInsets = const FakeViewPadding(bottom: 180);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isTrue);
      final landscape = t.getSize(hide);
      await t.tap(hide);
      await t.pumpAndSettle();
      expect(t.testTextInput.isVisible, isFalse);
      t.view.resetViewInsets();
      t.view.padding = t.view.viewPadding;
      await t.pumpAndSettle();
      final editor = find.descendant(
        of: _key(id),
        matching: find.byType(EditableText),
      );
      expect(t.widget<EditableText>(editor).controller.text, text);
      if (_strict) {
        expect([
          portrait.shortestSide,
          landscape.shortestSide,
        ], everyElement(greaterThanOrEqualTo(48)));
      }
    });
  }
}
