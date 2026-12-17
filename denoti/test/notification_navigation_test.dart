import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _navigation = MethodChannel('app.denoti.journal/navigation');
const _protection = MethodChannel('test.denoti.tap.protection');
const _password = 'Зимовий день';
Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> open(JournalStore store) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpWidget(Denoti(store: store, protectionChannel: _protection));
    await pumpAndSettle();
  }

  Future<void> choose(String name) async {
    await tap(_key(name));
    await pumpAndSettle();
  }

  Future<void> unlock([String password = _password]) async {
    await enterText(_key('protection-password'), password);
    await pumpAndSettle();
    await choose('protection-open');
  }

  Future<void> notifyTap() async {
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _navigation.name,
          _navigation.codec.encodeMethodCall(const MethodCall('pending')),
          null,
        );
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  String? pending;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    pending = null;
    messenger.setMockMethodCallHandler(_protection, (call) async {
      final valid =
          call.method != 'unlock' ||
          (call.arguments as Map)['password'] == _password;
      return {
        'enabled': true,
        'accepted': valid,
        if (!valid) 'error': 'invalid',
        'kind': 'none',
        'biometric': false,
        'delay': 0,
        'retryAfter': 0,
      };
    });
    messenger.setMockMethodCallHandler(_navigation, (call) async {
      expect(call.method, 'takePending');
      final tap = pending;
      pending = null;
      return tap;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_navigation, null);
      messenger.setMockMethodCallHandler(_protection, null);
      store.close();
    });
  });

  testWidgets('A cold tap opens its task date once, only after valid unlock', (
    t,
  ) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + 8);
    final id = store.addPlan(
      PlanDraft(title: 'Зустріч', start: day, minutes: 15, notifyBefore: 30),
    );
    pending = 'task:${day.year * 10000 + day.month * 100 + day.day}';
    await t.open(store);
    await t.unlock('Неправильний пароль');
    expect(pending, isNotNull);
    expect(_key('plan-open-$id'), findsNothing);
    await t.unlock();
    expect(pending, isNull);
    expect(_key('plan-open-$id'), findsOneWidget);
    await t.choose('tab-0');
    await t.notifyTap();
    expect(_key('day-note'), findsOneWidget);
  });

  testWidgets('A background tap waits for unlock and preserves the draft', (
    t,
  ) async {
    await t.open(store);
    await t.unlock();
    const draft = 'Незбережений запис';
    await t.enterText(_key('day-note'), draft);
    await t.pumpAndSettle();
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    await t.pump();
    pending = 'reminders';
    await t.notifyTap();
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(pending, 'reminders');
    expect(_key('protection-password'), findsOneWidget);
    await t.unlock();
    expect(_key('reminder-add'), findsOneWidget);
    pending = 'day';
    await t.notifyTap();
    expect(find.text(draft), findsOneWidget);
    expect(store.readBetween(DateTime.now(), DateTime.now()), isEmpty);
  });

  testWidgets('A notification leaves an open task editor in control', (
    t,
  ) async {
    await t.open(store);
    await t.unlock();
    await t.choose('tab-1');
    await t.choose('plan-add');
    await t.enterText(_key('plan-title'), 'Чернетка задачі');
    pending = 'reminders';
    await t.notifyTap();
    expect(pending, 'reminders');
    expect(find.text('Чернетка задачі'), findsOneWidget);
    await t.choose('plan-back');
    expect(_key('reminder-add'), findsOneWidget);
  });

  testWidgets(
    'Unknown destinations and invalid dates leave the journal alone',
    (t) async {
      await t.open(store);
      await t.unlock();
      for (final tap in ['unknown', 'task:20260229', 'task:bad-date']) {
        pending = tap;
        await t.notifyTap();
        expect(pending, isNull);
        expect(_key('day-note'), findsOneWidget);
      }
    },
  );
}
