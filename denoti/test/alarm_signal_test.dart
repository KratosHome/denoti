import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder key(String name) => find.byKey(ValueKey(name));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late List<Map> actions;
  late List<int> ringing;
  late bool snoozed;
  late String mode;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    store.addAlarm(
      AlarmDraft(
        title: 'Вийти на пробіжку',
        start: DateTime.now(),
        minutes: 390,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    actions = [];
    ringing = [];
    snoozed = false;
    mode = 'alarm';
    messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
      if (call.method == 'control') {
        actions.add(call.arguments as Map);
        ringing = [];
        return true;
      }
      return {
        'status': 'ok',
        'mode': mode,
        'ringing': ringing,
        'snoozedRinging': snoozed ? ringing : <int>[],
      };
    });
    messenger.setMockMethodCallHandler(
      alertsChannel,
      (c) async => c.method == 'sync' ? 'ok' : true,
    );
    addTearDown(() {
      store.close();
      messenger.setMockMethodCallHandler(alarmsChannel, null);
      messenger.setMockMethodCallHandler(alertsChannel, null);
    });
  });
  Future<void> open(WidgetTester t, Size size) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  Future<void> fire(WidgetTester t) async {
    ringing = [1];
    await alarmsFor(store).snapshot();
    await t.pumpAndSettle();
    expect(key('alarm-ring-stop').hitTestable(), findsOneWidget);
  }

  testWidgets('Live signal covers the editor and preserves the unsaved title', (
    t,
  ) async {
    await open(t, const Size(390, 844));
    for (final name in ['tab-1', 'plan-add']) {
      await t.tap(key(name));
      await t.pumpAndSettle();
    }
    await t.enterText(find.byType(EditableText).first, 'Чернетка плану');
    await fire(t);
    await t.tap(key('alarm-ring-snooze'));
    await t.pumpAndSettle();
    expect(actions.single, {'action': 'snooze', 'id': 1});
    expect(find.text('Чернетка плану'), findsOneWidget);
    snoozed = true;
    await fire(t);
    expect(key('alarm-ring-snooze'), findsNothing);
    await t.tap(key('alarm-ring-stop'));
    await t.pumpAndSettle();
    expect(actions.last, {'action': 'stop', 'id': 1});
    expect(store.alarms().single.paused, isFalse);
    expect(find.text('Чернетка плану'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Fallback calls a signal a reminder on a compact Mac window', (
    t,
  ) async {
    mode = 'reminder';
    await open(t, const Size(360, 510));
    await fire(t);
    expect(find.text('Нагадування'), findsOneWidget);
    await t.tap(key('alarm-ring-stop'));
    await t.pumpAndSettle();
    expect(actions.single, {'action': 'stop', 'id': 1});
    expect(t.takeException(), isNull);
  });
  testWidgets('Alarm group is independent and cannot be set to silent', (
    t,
  ) async {
    await open(t, const Size(390, 844));
    for (final name in ['tab-3', 'settings-sounds', 'sound-group-alarm']) {
      await t.tap(key(name));
      await t.pumpAndSettle();
    }
    expect(key('sound-item-silent'), findsNothing);
    expect(key('sound-item-orbit'), findsOneWidget);
    expect(key('sound-import'), findsOneWidget);
  });
}
