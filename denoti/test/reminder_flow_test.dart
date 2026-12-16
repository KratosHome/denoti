import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> tapKey(String id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: id);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: id);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> follow(List<String> keys) async {
    for (final key in keys) {
      await tapKey(key);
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
  late DateTime tomorrow;
  final syncs = <Map<Object?, Object?>>[];
  String auth = 'ok';
  setUp(() {
    syncs.clear();
    auth = 'ok';
    final now = DateTime.now();
    tomorrow = DateTime(now.year, now.month, now.day + 1);
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method != 'sync') return true;
      syncs.add(call.arguments as Map<Object?, Object?>);
      return auth;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  Future<void> open(
    WidgetTester tester, {
    String language = 'uk',
    Size size = const Size(390, 844),
  }) async {
    store.setLanguage(language);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    await tester.follow(['tab-1', 'plans-reminders']);
  }

  List<dynamic> pending() => syncs.last['alerts']! as List<dynamic>;

  testWidgets(
    'Create, change sound, pause, edit, resume and remove a reminder',
    (tester) async {
      await open(tester);
      expect(syncs.any((call) => call['requestPermission'] == true), isFalse);
      await tester.tapKey('reminder-add');
      await tester.enterText(_key('reminder-title'), 'Випити води');
      await tester.follow([
        'reminder-times',
        'reminder-time-add',
        'reminder-time-add',
      ]);
      expect(_key('reminder-time-add'), findsNothing);
      await tester.follow([
        'reminder-minute-up',
        'reminder-times-done',
        'reminder-area',
        'reminder-area-sport',
        'reminder-sound',
        'sound-item-dew',
        'reminder-repeat',
        'repeat-preset-daily',
        'repeat-apply',
        'reminder-save',
      ]);
      final first = store.reminders().single;
      expect(first.draft.areaId, 'sport');
      expect(first.draft.rule.unit, RepeatUnit.day);
      expect(first.draft.times.length, 3);
      expect(first.draft.times.any((m) => m % 60 == 1), isTrue);
      expect(first.draft.sound, 'dew');
      expect(syncs.last['requestPermission'], isTrue);
      expect(pending(), isNotEmpty);
      expect(pending().every((item) => item['sound'] == 'dew'), isTrue);
      await tester.tapKey('reminder-toggle-${first.id}');
      expect(store.reminders().single.paused, isTrue);
      expect(syncs.last['requestPermission'], isFalse);
      expect(pending(), isEmpty);
      await tester.follow(['reminder-open-${first.id}', 'reminder-edit']);
      await tester.enterText(_key('reminder-title'), 'Полити квіти');
      await tester.follow([
        'reminder-times',
        'reminder-time-remove-1',
        'reminder-times-done',
        'reminder-save',
      ]);
      final edited = store.reminders().single;
      expect(edited.draft.title, 'Полити квіти');
      expect(edited.paused, isTrue);
      expect(edited.draft.times.length, 2);
      expect(pending(), isEmpty);
      await tester.tapKey('reminder-details-toggle');
      expect(store.reminders().single.paused, isFalse);
      expect(pending().first['body'], 'Полити квіти');
      await tester.follow(['reminder-delete', 'reminder-confirm-delete']);
      expect(store.reminders(), isEmpty);
      expect(pending(), isEmpty);
      expect(syncs.last['requestPermission'], isFalse);
      expect(_key('reminder-add-inline'), findsOneWidget);
    },
  );

  testWidgets(
    'A reminder can mute, restore a custom area sound, or inherit the group',
    (tester) async {
      const custom = 'custom_a0000000-0000-4000-8000-0123456789ab.wav';
      store
        ..addSound(custom, 'Ліс')
        ..setSound('area:sport', custom)
        ..setSound('reminder', 'orbit');
      await open(tester);
      await tester.tapKey('reminder-add');
      await tester.enterText(_key('reminder-title'), 'Розминка');
      expect(find.text('За замовчуванням · Орбіта'), findsOneWidget);
      await tester.follow(['reminder-area', 'reminder-area-sport']);
      expect(find.text('За замовчуванням · Ліс'), findsOneWidget);
      await tester.follow([
        'reminder-sound',
        'sound-item-silent',
        'reminder-save',
      ]);
      final item = store.reminders().single;
      expect(item.draft.sound, 'silent');
      expect(pending().first['sound'], 'silent');
      await tester.follow([
        'reminder-open-${item.id}',
        'reminder-edit',
        'reminder-sound',
        'sound-item-inherit',
        'reminder-save',
      ]);
      expect(store.reminders().single.draft.sound, isNull);
      expect(pending().first['sound'], custom);
      await tester.follow([
        'reminder-edit',
        'reminder-area',
        'reminder-area-none',
        'reminder-save',
      ]);
      expect(store.reminders().single.draft.areaId, isNull);
      expect(pending().first['sound'], 'orbit');
    },
  );

  testWidgets(
    'Duplicate times block applying; two slots and six firings end on day 3',
    (tester) async {
      final id = store.addReminder(
        ReminderDraft(
          title: 'Зарядка',
          start: tomorrow,
          times: [9 * 60, 10 * 60],
          rule: Recurrence(unit: RepeatUnit.day, count: 6),
        ),
      );
      await open(tester, size: const Size(320, 568));
      await tester.follow([
        'reminder-open-$id',
        'reminder-edit',
        'reminder-times',
        'reminder-hour-up',
      ]);
      expect(
        tester.widget<FilledButton>(_key('reminder-times-done')).enabled,
        isFalse,
      );
      expect(find.text('Цей час уже вибрано'), findsOneWidget);
      await tester.follow([
        'reminder-hour-down',
        'reminder-time-1',
        'reminder-hour-up',
        'reminder-times-done',
        'reminder-save',
      ]);
      expect(store.reminders().single.draft.times, [540, 660]);
      expect(pending(), hasLength(6));
      final last = DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 2);
      expect(pending().last['date'], [last.year, last.month, last.day, 11, 0]);
    },
  );

  testWidgets(
    'Empty or cancelled drafts never prompt; refusal still saves the reminder',
    (tester) async {
      auth = 'denied';
      await open(tester, size: const Size(360, 712));
      await tester.follow(['reminder-add-inline', 'reminder-save']);
      expect(find.text('Введи назву'), findsOneWidget);
      await tester.enterText(_key('reminder-title'), 'Сон');
      await tester.follow([
        'reminder-times',
        'reminder-time-add',
        'repeat-back',
        'repeat-back',
      ]);
      expect(store.reminders(), isEmpty);
      expect(syncs.any((call) => call['requestPermission'] == true), isFalse);
      await tester.tapKey('reminder-add');
      await tester.enterText(_key('reminder-title'), 'Перерва');
      await tester.tapKey('reminder-save');
      expect(store.reminders().single.draft.title, 'Перерва');
      expect(_key('plans-notifications-warning'), findsOneWidget);
    },
  );

  testWidgets(
    'Expired reminders cannot be resumed, tasks point to their own editor',
    (tester) async {
      final old = store.addReminder(
        ReminderDraft(
          title: 'Готово',
          start: DateTime(2020),
          times: [500],
          rule: Recurrence(unit: RepeatUnit.once),
        ),
      );
      final task = store.addPlan(
        PlanDraft(
          title: 'Дзвінок',
          start: tomorrow,
          minutes: 600,
          notifyBefore: 30,
        ),
      );
      await open(tester, language: 'ar', size: const Size(320, 568));
      expect(_key('reminder-toggle-$old'), findsNothing);
      await tester.follow(['reminder-open-$old', 'reminder-edit']);
      expect(
        tester.widget<FilledButton>(_key('reminder-save')).enabled,
        isFalse,
      );
      await tester.follow([
        'repeat-back',
        'repeat-back',
        'reminder-task-$task',
        'plan-action-edit',
      ]);
      expect(_key('plan-title'), findsOneWidget);
    },
  );
}
