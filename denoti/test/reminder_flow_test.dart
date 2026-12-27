import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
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

  testWidgets('Open reminder follows incoming edits, pause and deletion', (
    tester,
  ) async {
    ReminderDraft draft(int minutes) => ReminderDraft(
      title: 'Вода',
      start: tomorrow,
      times: [minutes],
      rule: Recurrence(unit: RepeatUnit.day),
    );
    final id = store.addReminder(draft(480));
    await open(tester);
    await tester.tapKey('tab-4');
    final incoming = tester
        .widget<SettingsPage>(find.byType(SettingsPage))
        .account
        .onIncoming!;
    await tester.follow(['settings-reminders', 'reminder-open-$id']);
    store
      ..updateReminder(id, draft(630))
      ..pauseReminder(id, true);
    incoming();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(find.text('10:30'), findsOneWidget);
    expect(pending(), isEmpty);

    // An edit may arrive after the last redraw and before the user taps.
    store.updateReminder(id, draft(735));
    incoming();
    await tester.tapKey('reminder-edit');
    await tester.enterText(_key('reminder-title'), 'Перерва');
    await tester.tapKey('reminder-save');
    final item = store.reminders().single;
    expect(item.draft.title, 'Перерва');
    expect(item.draft.times, [735]);
    expect(item.paused, isTrue);
    expect(pending(), isEmpty);
    expect(syncs.last['requestPermission'], isFalse);
    store.removeReminder(id);
    incoming();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    expect(_key('reminder-edit'), findsNothing);
    expect(_key('reminder-add-inline'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Task editor reloads the advance warning after an open menu', (
    tester,
  ) async {
    PlanDraft draft(int offset) => PlanDraft(
      title: 'Нарада',
      start: tomorrow,
      minutes: 600,
      notifyBefore: offset,
    );
    final id = store.addPlan(draft(10));
    await open(tester);
    await tester.tapKey('reminder-task-$id');
    PlanOccurrence current() => store.plansBetween(tomorrow, tomorrow).single;
    store.updatePlan(current(), draft(30), onlyThis: false);
    await tester.tapKey('plan-action-edit');
    await tester.enterText(_key('plan-title'), 'Зустріч');
    await tester.tapKey('plan-save');
    expect(current().plan.notifyBefore, 30);
    expect(current().plan.title, 'Зустріч');
    expect(pending().single['date'], [
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      9,
      30,
    ]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Task alerts distinguish the previous evening from task day', (
    tester,
  ) async {
    final day = DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 1);
    final early = store.addPlan(
      PlanDraft(
        title: 'Розминка',
        start: day,
        minutes: 5,
        notifyBefore: 10,
        areaId: 'sport',
      ),
    );
    final onTime = store.addPlan(
      PlanDraft(
        title: 'Зустріч',
        start: day,
        minutes: 600,
        notifyBefore: 0,
        areaId: 'work',
      ),
    );
    await open(tester);
    final earlyRow = _key('reminder-task-$early');
    expect(
      find.descendant(
        of: earlyRow,
        matching: find.byIcon(Icons.fitness_center_rounded),
      ),
      findsOneWidget,
    );
    for (final text in ['23:55', 'За 10 хвилин', 'Спорт', '00:05']) {
      expect(
        find.descendant(of: earlyRow, matching: find.textContaining(text)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: _key('reminder-task-$onTime'),
        matching: find.textContaining('На початку'),
      ),
      findsOneWidget,
    );
    await tester.follow(['reminder-task-$early', 'plan-action-edit']);
    expect(
      tester.widget<TextField>(_key('plan-title')).controller!.text,
      'Розминка',
    );
  });

  testWidgets(
    'The date picker counts every daily slot when displaying both boundaries',
    (tester) async {
      final id = store.addReminder(
        ReminderDraft(
          title: 'Вода',
          start: tomorrow,
          times: [540, 1080],
          rule: Recurrence(unit: RepeatUnit.day, count: 6),
        ),
      );
      await open(tester);
      await tester.follow([
        'reminder-open-$id',
        'reminder-edit',
        'reminder-date',
      ]);
      final last = DateTime(tomorrow.year, tomorrow.month, tomorrow.day + 2);
      final date = DateFormat.yMMMMd('uk');
      for (final day in [tomorrow, last]) {
        expect(
          find.descendant(
            of: _key('repeat-date-bounds'),
            matching: find.text(date.format(day)),
          ),
          findsOneWidget,
        );
      }
      await tester.tapKey('repeat-back');
      expect(store.reminders().single.draft.start, tomorrow);
    },
  );

  testWidgets(
    'Create, change sound, pause, edit, resume and remove a reminder',
    (tester) async {
      await open(tester);
      expect(syncs.any((call) => call['requestPermission'] == true), isFalse);
      await tester.tapKey('reminder-add');
      expect(syncEditors(store).value, 1);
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
      expect(syncEditors(store).value, 0);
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
      expect(find.text('Звук групи · М’які ноти'), findsOneWidget);
      await tester.follow(['reminder-area', 'reminder-area-sport']);
      expect(find.text('Звук сфери · Ліс'), findsOneWidget);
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
