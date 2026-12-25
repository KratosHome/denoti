import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

class _Targets {
  _Targets(this.t, this.minimum);
  final WidgetTester t;
  final double minimum;
  final undersized = <String>[];

  Future<void> open(String id) async {
    await t.tap(_key(id));
    await t.pumpAndSettle();
  }

  void measure(String id) {
    final target = _key(id);
    final rect = t.getRect(target);
    if (rect.shortestSide < minimum) {
      undersized.add('$id ${rect.size}');
    }
    for (final side in [-1, 1]) {
      final at = Alignment(0, side * (1 - 2 / rect.height));
      expect(target.hitTestable(at: at), findsOneWidget, reason: id);
    }
  }

  Future<void> tapEdge(String id) async {
    measure(id);
    await t.tapAt(t.getRect(_key(id)).topCenter + const Offset(0, 1));
    await t.pumpAndSettle();
  }

  Future<void> select(String id, String label) async {
    void verify(bool selected) {
      final text = find.descendant(of: _key(id), matching: find.text(label));
      final node = t.getSemantics(text);
      expect(
        node,
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
      // A segment may expose selection on the wrapper around its button.
      final state =
          node.flagsCollection.isSelected.toBoolOrNull() ??
          node.parent?.flagsCollection.isSelected.toBoolOrNull();
      expect(state, selected, reason: id);
    }

    verify(false);
    await tapEdge(id);
    verify(true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);
  final s = StringsUk();
  void audit(String name, Future<void> Function(_Targets) check) {
    testWidgets(
      'A3 targets — $name',
      (t) async {
        final ios = defaultTargetPlatform == TargetPlatform.iOS;
        debugAppleServicesOverride = ios;
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = ios ? const Size(390, 844) : const Size(360, 800);
        t.view.padding = t.view.viewPadding = FakeViewPadding(
          top: ios ? 47 : 24,
          bottom: ios ? 34 : 24,
        );
        addTearDown(t.view.reset);
        addTearDown(
          () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            AppTimeAccess.channel,
            null,
          ),
        );
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          AppTimeAccess.channel,
          (call) async =>
              ios ? 'notDetermined' : {'enabled': false, 'apps': []},
        );
        await t.pumpWidget(Denoti(store: AuditFixture().store));
        await t.pumpAndSettle();
        final targets = _Targets(t, ios ? 44 : 48);
        await check(targets);
        expect(t.takeException(), isNull);
        // The strict audit reports every undersized control after testing its behavior.
        if (const bool.fromEnvironment('DENOTI_STRICT_TARGETS')) {
          expect(
            targets.undersized,
            isEmpty,
            reason: 'Minimum ${targets.minimum} per side',
          );
        }
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }

  audit('title focus and editor modes', (a) async {
    await a.open('tab-2');
    await a.open('note-create');
    final t = a.t;
    final title = _key('note-title');
    final editor = find.descendant(
      of: title,
      matching: find.byType(EditableText),
    );
    final read = _key('note-mode-read');
    expect(
      t.getSemantics(editor),
      isSemantics(label: s.notesTitle, isTextField: true, hasTapAction: true),
    );
    expect(
      t.getSemantics(read),
      isSemantics(
        label: s.notesReadMode,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    await a.tapEdge('note-title');
    expect(t.getSemantics(editor), isSemantics(isFocused: true));
    await t.enterText(title, 'День');
    await t.pumpAndSettle();
    await a.select('note-mode-markdown', 'Markdown');
    a.measure('note-title');
    await a.select('note-mode-text', s.notesTextMode);
    expect(t.getSemantics(editor), isSemantics(value: 'День'));
    expect(
      t.getSemantics(read),
      isSemantics(label: s.notesReadMode, isEnabled: true, hasTapAction: true),
    );
    await a.tapEdge('note-mode-read');
    expect(_key('note-edit'), findsOneWidget);
    expect(find.text('День'), findsOneWidget);
  });

  audit('plan tabs and repeat rules', (a) async {
    await a.open('tab-1');
    if (hasAppleServices) {
      await a.select('plans-reminders', s.reminders);
      await a.select('plans-alarms', s.alarms);
      await a.select('plans-tasks', s.tasks);
    }
    await a.open('plan-add');
    await a.select('plan-daily', s.planDaily);
    await a.select('plan-weekly', s.planWeekly);
    await a.select('plan-once', s.planOnce);
  });

  audit('statistics views', (a) async {
    await a.open('tab-3');
    await a.select('stats-calendar', s.calendar);
    await a.select('stats-overview', s.statsOverview);
  });

  audit('app usage periods', (a) async {
    await a.open('tab-apps');
    await a.select('app-time-week', s.week);
    await a.select('app-time-month', s.month);
    await a.select('app-time-day', s.day);
  });
}
