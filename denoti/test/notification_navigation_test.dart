import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _navigation = MethodChannel('app.denoti.journal/navigation');
const _protection = MethodChannel('test.denoti.tap.protection');
const _password = 'Зимовий день';
Finder _key(String name) => find.byKey(ValueKey(name));
String _taskTap(DateTime day, int id) =>
    'task:${day.year * 10000 + day.month * 100 + day.day}:$id';

extension on WidgetTester {
  Future<void> open(JournalStore store, {bool launch = false}) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpWidget(
      launch
          ? Denoti.launch(store: store, protectionChannel: _protection)
          : Denoti(store: store, protectionChannel: _protection),
    );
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

  int addReminder(String title) => store.addReminder(
    ReminderDraft(
      title: title,
      start: DateTime.now(),
      times: [9 * 60, 18 * 60],
      rule: Recurrence(unit: RepeatUnit.day),
    ),
  );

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

  testWidgets('An app limit notification opens Apps only after unlock', (
    t,
  ) async {
    pending = 'apps';
    await t.open(store);
    expect(pending, 'apps');
    expect(_key('app-time-day'), findsNothing);
    await t.unlock();
    expect(pending, isNull);
    expect(_key('app-time-day'), findsOneWidget);
  });

  testWidgets(
    'An earlier journal notification opens its own day after unlock',
    (t) async {
      final now = DateTime.now();
      final recent = DateTime(now.year, now.month, now.day - 1);
      final older = DateTime(now.year, now.month, now.day - 7);
      String journalTap(DateTime day) =>
          'journal:${day.year * 10000 + day.month * 100 + day.day}';
      store.save(recent, (mood: 4, note: 'Запис учора'));
      store.save(older, (mood: 3, note: 'Запис в архіві'));
      pending = journalTap(recent);
      await t.open(store);
      expect(find.text('Запис учора'), findsNothing);
      await t.unlock();
      expect(find.text('Запис учора'), findsOneWidget);
      pending = journalTap(older);
      await t.notifyTap();
      expect(_key('archive-day'), findsOneWidget);
      expect(_key('archive-edit'), findsNothing);
      expect(find.text('Запис в архіві'), findsOneWidget);
      await t.choose('archive-close');
      pending = 'journal';
      await t.notifyTap();
      expect(find.text('Запис учора'), findsNothing);
      expect(_key('day-note'), findsOneWidget);
    },
  );

  testWidgets(
    'A cold timer tap passes through the lock and opens the task, not the intro',
    (t) async {
      final day = DateUtils.dateOnly(DateTime.now());
      final id = store.addPlan(
        PlanDraft(title: 'Перевірка', start: day, minutes: 540),
      );
      pending = _taskTap(day, id);
      await t.open(store, launch: true);
      expect(_key('welcome-build'), findsNothing);
      expect(_key('plan-action-edit'), findsNothing);
      await t.unlock();
      expect(_key('welcome-build'), findsNothing);
      expect(_key('plan-action-edit'), findsOneWidget);
      expect(pending, isNull);
    },
  );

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

  testWidgets('A cold advance alert opens the exact task on its own date', (
    t,
  ) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + 8);
    store.addPlan(PlanDraft(title: 'Інша задача', start: day, minutes: 5));
    final id = store.addPlan(
      PlanDraft(title: 'Потяг', start: day, minutes: 5, notifyBefore: 10),
    );
    pending = _taskTap(day, id);
    await t.open(store);
    await t.unlock('Хибний пароль');
    expect(pending, _taskTap(day, id));
    expect(_key('plan-action-edit'), findsNothing);
    await t.unlock();
    expect(pending, isNull);
    await t.choose('plan-action-edit');
    expect(t.widget<TextField>(_key('plan-title')).controller!.text, 'Потяг');
    await t.choose('plan-back');
    expect(_key('plan-open-$id'), findsOneWidget);
    expect(_key('plan-action-edit'), findsNothing);
  });

  testWidgets('A cold reminder tap selects its own details after unlock', (
    t,
  ) async {
    addReminder('Розминка');
    final id = addReminder('Випити води');
    pending = 'reminder:$id';
    await t.open(store);
    expect(pending, 'reminder:$id');
    expect(_key('reminder-edit'), findsNothing);
    await t.unlock();
    expect(pending, isNull);
    expect(_key('reminder-edit'), findsOneWidget);
    expect(find.text('Випити води'), findsOneWidget);
    expect(find.text('Розминка'), findsNothing);
    await t.choose('repeat-back');
    expect(_key('reminder-open-$id'), findsOneWidget);
    expect(_key('reminder-edit'), findsNothing);
  });

  testWidgets('Stale taps open their lists without opening a different item', (
    t,
  ) async {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day + 8);
    final skipped = store.addPlan(
      PlanDraft(
        title: 'Прогулянка',
        start: day,
        minutes: 600,
        notifyBefore: 0,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    store.removePlan(store.plansBetween(day, day).single, onlyThis: true);
    final other = store.addPlan(
      PlanDraft(title: 'Зустріч', start: day, minutes: 600),
    );
    final deleted = addReminder('Розминка');
    store.removeReminder(deleted);
    final retained = addReminder('Випити води');
    await t.open(store);
    await t.unlock();
    pending = _taskTap(day, skipped);
    await t.notifyTap();
    expect(_key('plan-open-$other'), findsOneWidget);
    expect(_key('plan-action-edit'), findsNothing);
    pending = 'reminder:$deleted';
    await t.notifyTap();
    expect(_key('reminder-open-$retained'), findsOneWidget);
    expect(_key('reminder-edit'), findsNothing);
  });

  testWidgets(
    'A reminder opens from Notes and a journal tap returns to the saved entry',
    (t) async {
      final id = addReminder('Випити води');
      await t.open(store);
      await t.unlock();
      await t.enterText(_key('day-note'), 'План на вечір');
      await t.pumpAndSettle();
      await t.choose('tab-2');
      pending = 'reminder:$id';
      await t.notifyTap();
      expect(_key('reminder-edit'), findsOneWidget);
      await t.choose('repeat-back');
      await t.choose('tab-2');
      pending = 'journal';
      await t.notifyTap();
      expect(find.text('План на вечір'), findsOneWidget);
    },
  );

  testWidgets('A background tap waits for unlock and keeps the saved entry', (
    t,
  ) async {
    await t.open(store);
    await t.unlock();
    const note = 'Вечірній запис';
    await t.enterText(_key('day-note'), note);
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
    expect(find.text(note), findsOneWidget);
    final today = DateTime.now();
    expect(store.readBetween(today, today).values.single.note, note);
    expect(store.readDraft(today), isNull);
  });

  testWidgets('A notification leaves an open task editor in control', (
    t,
  ) async {
    final id = addReminder('Перерва');
    await t.open(store);
    await t.unlock();
    await t.choose('tab-1');
    await t.choose('plan-add');
    await t.enterText(_key('plan-title'), 'Чернетка задачі');
    pending = 'reminder:$id';
    await t.notifyTap();
    expect(pending, 'reminder:$id');
    expect(find.text('Чернетка задачі'), findsOneWidget);
    await t.choose('plan-back');
    expect(_key('reminder-edit'), findsOneWidget);
    expect(find.text('Перерва'), findsOneWidget);
  });

  testWidgets(
    'Unknown destinations and invalid dates leave the journal alone',
    (t) async {
      await t.open(store);
      await t.unlock();
      for (final tap in [
        'unknown',
        'journal:20260229',
        'journal:00010101',
        'task:20260229',
        'task:bad-date',
        'task:20260229:7',
        'task:20261217:0',
        'reminder:0',
        'reminder:not-an-id',
      ]) {
        pending = tap;
        await t.notifyTap();
        expect(pending, isNull);
        expect(_key('day-note'), findsOneWidget);
      }
    },
  );
}
