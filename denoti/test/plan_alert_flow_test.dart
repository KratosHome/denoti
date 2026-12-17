import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

Finder _textIn(String id, String text) => find.descendant(
  of: _key(id),
  matching: find.textContaining(text),
  matchRoot: true,
);

void _expectTime(String id, DateTime date, String time) {
  expect(_textIn(id, DateFormat.MMMMd('uk').format(date)), findsWidgets);
  expect(_textIn(id, time), findsWidgets);
}

extension on WidgetTester {
  Future<void> follow(List<String> keys) async {
    for (final id in keys) {
      final control = _key(id);
      expect(control, findsOneWidget, reason: id);
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
      expect(control.hitTestable(), findsOneWidget, reason: id);
      await tap(control);
      await pumpAndSettle();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  late DateTime today;
  late List<Map> syncs;

  DateTime day(int delta) =>
      DateTime(today.year, today.month, today.day + delta);

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    syncs = [];
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(402, 874),
    String status = 'ok',
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method != 'sync') return null;
      syncs.add(call.arguments as Map);
      return status;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(alertsChannel, null));
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    await tester.follow(['tab-1']);
  }

  testWidgets(
    'Enable then disable an advance alert on a one-off task at 320 px',
    (tester) async {
      final nextWeek = day(7);
      await open(tester, size: const Size(320, 568));
      await tester.follow(['plan-next-week', 'plan-add']);
      await tester.enterText(_key('plan-title'), 'Забрати посилку');
      await tester.pumpAndSettle();
      await tester.follow(['plan-time']);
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

      await tester.follow(['plan-notification']);
      for (final lead in ['off', 0, 5, 10, 30, 60]) {
        expect(_key('plan-notify-$lead'), findsOneWidget);
      }
      await tester.follow(['plan-notify-30']);
      _expectTime('plan-notify-preview', nextWeek, '16:50');
      await tester.follow(['plan-notify-apply']);
      expect(syncs.every((m) => m['requestPermission'] == false), isTrue);
      expect(store.plansBetween(nextWeek, nextWeek), isEmpty);
      await tester.follow(['plan-save']);
      _expectTime('plan-save-result', nextWeek, '16:50');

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
      await tester.follow([
        'plan-open-${task.id}',
        'plan-action-edit',
        'plan-notification',
        'plan-notify-off',
        'plan-notify-apply',
      ]);
      expect(syncs, hasLength(beforeEdit));
      await tester.follow(['plan-save']);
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

  testWidgets(
    'Cancel discards the offset and denial never claims a scheduled alert',
    (tester) async {
      final date = day(7);
      final id = store.addPlan(
        PlanDraft(
          title: 'Зателефонувати мамі',
          start: date,
          minutes: 19 * 60,
          notifyBefore: 30,
        ),
      );
      await open(tester, status: 'denied');
      await tester.follow([
        'plan-next-week',
        'plan-open-$id',
        'plan-action-edit',
        'plan-notification',
        'plan-notify-10',
      ]);
      _expectTime('plan-notify-preview', date, '18:50');
      await tester.follow(['plan-notify-cancel', 'plan-notification']);
      _expectTime('plan-notify-preview', date, '18:30');
      await tester.follow(['plan-notify-10', 'plan-notify-apply', 'plan-save']);
      expect(store.plansBetween(date, date).single.plan.notifyBefore, 10);
      expect(_key('plans-notifications-warning'), findsOneWidget);
      expect(_key('plan-save-result'), findsOneWidget);
      expect(
        _textIn('plan-save-result', 'Сповіщення заплановано'),
        findsNothing,
      );
    },
  );

  testWidgets('A 00:05 task previews and schedules 23:55 on the previous day', (
    tester,
  ) async {
    final id = store.addPlan(
      PlanDraft(title: 'Потяг', start: day(7), minutes: 5),
    );
    await open(tester);
    await tester.follow([
      'plan-next-week',
      'plan-open-$id',
      'plan-action-edit',
      'plan-notification',
      'plan-notify-10',
    ]);
    final date = day(6);
    _expectTime('plan-notify-preview', date, '23:55');
    await tester.follow(['plan-notify-apply', 'plan-save']);
    _expectTime('plan-save-result', date, '23:55');
    final alert = (syncs.last['alerts'] as List).single as Map;
    expect(alert['date'], [date.year, date.month, date.day, 23, 55]);
  });

  testWidgets('An accepted queue cannot confirm a task outside the limit', (
    tester,
  ) async {
    store.addPlan(
      PlanDraft(
        title: 'Пробіжка',
        start: day(1),
        minutes: 480,
        notifyBefore: 0,
      ),
    );
    final id = store.addPlan(
      PlanDraft(title: 'Зателефонувати мамі', start: day(7), minutes: 19 * 60),
    );
    await open(tester);
    alertsFor(store).limit = 1;
    await tester.follow([
      'plan-next-week',
      'plan-open-$id',
      'plan-action-edit',
      'plan-notification',
      'plan-notify-10',
      'plan-notify-apply',
      'plan-save',
    ]);
    expect((syncs.last['alerts'] as List).single['body'], 'Пробіжка');
    expect(
      _textIn('plan-save-result', 'Черга сповіщень заповнена'),
      findsOneWidget,
    );
    expect(_textIn('plan-save-result', '18:50'), findsNothing);
    expect(store.plansBetween(day(7), day(7)).single.plan.notifyBefore, 10);
  });

  testWidgets('A past one-off needs confirmation and saves without an alert', (
    tester,
  ) async {
    final id = store.addPlan(
      PlanDraft(title: 'Потяг', start: today, minutes: 5),
    );
    await open(tester);
    await tester.follow(['plan-open-$id', 'plan-action-edit']);
    await tester.enterText(_key('plan-title'), 'Експрес');
    await tester.pumpAndSettle();
    await tester.follow([
      'plan-notification',
      'plan-notify-10',
      'plan-notify-apply',
    ]);
    final before = syncs.length;
    await tester.follow(['plan-save', 'plan-notify-past-cancel']);
    expect(store.plansBetween(today, today).single.plan.title, 'Потяг');
    expect(syncs, hasLength(before));
    await tester.follow(['plan-save', 'plan-notify-past-save']);
    final task = store.plansBetween(today, today).single;
    expect(task.plan.title, 'Експрес');
    expect(task.plan.notifyBefore, isNull);
    expect(syncs.last['requestPermission'], isFalse);
    expect(syncs.last['alerts'], isEmpty);
  });

  testWidgets('A missed weekly alert previews the next eligible repeat', (
    tester,
  ) async {
    final id = store.addPlan(
      PlanDraft(
        title: 'Тижневий звіт',
        start: today,
        minutes: 5,
        weekdays: {today.weekday},
      ),
    );
    store.removePlan(store.plansBetween(day(7), day(7)).single, onlyThis: true);
    await open(tester);
    await tester.follow([
      'plan-open-$id',
      'plan-action-edit',
      'plan-scope-future',
      'plan-notification',
      'plan-notify-10',
    ]);
    final date = day(13);
    _expectTime('plan-notify-preview', date, '23:55');
    await tester.follow([
      'plan-notify-apply',
      'plan-save',
      'plan-notify-past-save',
    ]);
    _expectTime('plan-save-result', date, '23:55');
    expect(store.plansBetween(day(7), day(7)), isEmpty);
    final first = (syncs.last['alerts'] as List).first as Map;
    expect(first['date'], [date.year, date.month, date.day, 23, 55]);
  });
}
