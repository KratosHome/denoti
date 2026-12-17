import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> follow(List<String> keys) async {
    for (final id in keys) {
      final control = _key(id);
      expect(control, findsOneWidget, reason: id);
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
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
  final start = DateTime(DateTime.now().year + 1, 1, 31);
  final second = DateTime(start.year, 3, 0);
  final third = DateTime(start.year, 3, 31);

  setUp(() {
    store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
  });

  Future<Strings> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: PlansPage(
            store: store,
            today: start,
            active: true,
            areaRevision: 0,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return Strings.of(tester.element(find.byType(PlansPage)));
  }

  String ending(DateTime date, String time) =>
      '${DateFormat.yMMMMd('uk').format(date)} · $time';

  testWidgets('Two daily notification slots end on day three, not day six', (
    tester,
  ) async {
    final id = store.addReminder(
      ReminderDraft(
        title: 'Випити води',
        start: start,
        times: [9 * 60, 18 * 60],
        rule: Recurrence(unit: RepeatUnit.day, count: 6),
      ),
    );
    final s = await open(tester);
    await tester.follow([
      'plans-reminders',
      'reminder-open-$id',
      'reminder-edit',
      'reminder-repeat',
      'repeat-end',
    ]);
    final lastDay = DateTime(start.year, 2, 2);
    expect(find.text(s.repeatReminderCount), findsOneWidget);
    expect(find.text(s.repeatSlotsPerDay('2', '3')), findsOneWidget);
    expect(find.text(ending(lastDay, '18:00')), findsOneWidget);
    await tester.follow(['repeat-count-minus']);
    expect(find.text(ending(lastDay, '09:00')), findsOneWidget);
    await tester.follow(['repeat-count-minus']);
    expect(find.text(s.repeatSlotsPerDay('2', '2')), findsOneWidget);
    expect(find.text(ending(DateTime(start.year, 2), '18:00')), findsOneWidget);
    await tester.follow(['repeat-back', 'repeat-end']);
    expect(find.text(ending(lastDay, '18:00')), findsOneWidget);
  });

  testWidgets(
    'Reminder clamp and ordinal previews respect the count and the subject',
    (tester) async {
      final id = store.addReminder(
        ReminderDraft(
          title: 'Рахунки',
          start: start,
          times: [540, 1080],
          rule: Recurrence(unit: RepeatUnit.month, count: 5),
        ),
      );
      final s = await open(tester);
      await tester.follow([
        'plans-reminders',
        'reminder-open-$id',
        'reminder-edit',
        'reminder-repeat',
      ]);
      for (final key in [null, 'repeat-custom']) {
        if (key != null) await tester.follow([key]);
        expect(find.text(s.repeatReminderMonth), findsOneWidget);
        expect(find.text(s.repeatShortMonth), findsNothing);
        expect(
          find.textContaining(DateFormat.MMMd('uk').format(second)),
          findsOneWidget,
        );
      }
      await tester.follow(['repeat-end']);
      expect(find.text(ending(third, '09:00')), findsOneWidget);
      await tester.follow([
        'repeat-end-done',
        'repeat-by-weekday',
        'repeat-ordinal--1',
        'repeat-ordinal-done',
      ]);
      expect(find.text(s.repeatReminderMonth), findsNothing);
    },
  );

  testWidgets('Alarm and task schedules do not show each other’s hints', (
    tester,
  ) async {
    final rule = Recurrence(unit: RepeatUnit.month, count: 3);
    final id = store.addAlarm(
      AlarmDraft(title: 'Підйом', start: start, minutes: 420, rule: rule),
    );
    final s = await open(tester);
    await tester.follow([
      'plan-add',
      'plan-repeat-row',
      'repeat-preset-monthly',
    ]);
    expect(find.text(s.repeatShortMonth), findsOneWidget);
    await tester.follow(['repeat-end', 'repeat-end-count']);
    expect(find.text(s.repeatTaskCount), findsOneWidget);
    await tester.follow([
      'repeat-back',
      'repeat-back',
      'plan-back',
      'plans-alarms',
      'alarm-open-$id',
      'alarm-repeat',
    ]);
    expect(find.text(s.repeatAlarmMonth), findsOneWidget);
    expect(find.text(s.repeatShortMonth), findsNothing);
    await tester.follow(['repeat-end']);
    expect(find.text(s.repeatAlarmCount), findsOneWidget);
    expect(find.text(s.repeatLastAlarm), findsOneWidget);
    expect(find.text(ending(third, '07:00')), findsOneWidget);
  });
}
