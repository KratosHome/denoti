import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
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

  testWidgets(
    'Enable then disable an advance alert on a one-off task at 320 px',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.reset);
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk');
      addTearDown(store.close);
      final syncs = <Map>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(alertsChannel, (call) async {
        if (call.method != 'sync') return null;
        syncs.add(call.arguments as Map);
        return 'ok';
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(alertsChannel, null),
      );

      Finder key(String id) => find.byKey(ValueKey(id));
      Future<void> tap(String id) async {
        final control = key(id);
        expect(control, findsOneWidget, reason: id);
        await Scrollable.ensureVisible(tester.element(control), alignment: .5);
        await tester.pumpAndSettle();
        expect(control.hitTestable(), findsOneWidget, reason: id);
        await tester.tap(control);
        await tester.pumpAndSettle();
      }

      final now = DateTime.now();
      final nextWeek = DateTime(now.year, now.month, now.day + 7);
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      await tap('tab-1');
      await tap('plan-next-week');
      await tap('plan-add');
      await tester.enterText(key('plan-title'), 'Забрати посилку');
      await tester.pumpAndSettle();
      await tap('plan-time');
      final picker = find.byType(TimePickerDialog);
      final keyboard = find.byIcon(Icons.keyboard_outlined);
      if (keyboard.evaluate().isNotEmpty) {
        await tester.tap(keyboard);
        await tester.pumpAndSettle();
      }
      final fields = find.descendant(
        of: picker,
        matching: find.byType(EditableText),
      );
      await tester.enterText(fields.first, '17');
      await tester.enterText(fields.last, '20');
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: picker, matching: find.text('Готово')),
      );
      await tester.pumpAndSettle();

      await tap('plan-notification');
      for (final lead in ['off', 0, 5, 10, 30, 60]) {
        expect(key('plan-notify-$lead'), findsOneWidget);
      }
      await tap('plan-notify-30');
      expect(syncs.every((m) => m['requestPermission'] == false), isTrue);
      expect(store.plansBetween(nextWeek, nextWeek), isEmpty);
      await tap('plan-save');

      final task = store.plansBetween(nextWeek, nextWeek).single;
      expect(task.plan.repeating, isFalse);
      expect(task.plan.minutes, 17 * 60 + 20);
      expect(task.plan.notifyBefore, 30);
      expect(syncs.last['requestPermission'], isTrue);
      final alert = (syncs.last['alerts'] as List).single as Map;
      expect(alert['body'], 'Забрати посилку');
      expect(alert['date'], [
        nextWeek.year,
        nextWeek.month,
        nextWeek.day,
        16,
        50,
      ]);
      expect(alert['id'], startsWith('denoti.plan.${task.id}.'));
      final beforeEdit = syncs.length;
      await tap('plan-open-${task.id}');
      await tap('plan-action-edit');
      await tap('plan-notification');
      await tap('plan-notify-off');
      expect(syncs, hasLength(beforeEdit));
      await tap('plan-save');
      final edited = store.plansBetween(nextWeek, nextWeek).single;
      expect(edited.id, task.id);
      expect(edited.plan.notifyBefore, isNull);
      expect(edited.plan.minutes, task.plan.minutes);
      expect(syncs, hasLength(beforeEdit + 1));
      expect(syncs.last['requestPermission'], isFalse);
      expect(syncs.last['alerts'], isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
