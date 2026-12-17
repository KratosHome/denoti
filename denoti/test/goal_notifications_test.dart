import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final body = StringsUk().goalAlertBody;
  const empty = (mood: null, note: '');
  const work = {
    'work': AreaEntry(scale: AreaScale.points, note: 'Private note'),
  };
  DateTime dec(int day, [int hour = 0]) => DateTime(2026, 12, day, hour);
  GoalRule rule({int mask = 127, int time = 1260, String? sound}) => GoalRule(
    name: 'Private goal',
    areaId: 'work',
    target: 2,
    minimum: 0,
    weekdays: mask,
    reminderMinutes: time,
    sound: sound,
  );

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  List<PlannedAlert> queue(DateTime now, {int limit = 4}) =>
      plannedAlerts(store, now, goalBody: body, limit: limit);

  test('Only selected weekdays, with a stable ID and no private content', () {
    final id = store.saveWeeklyGoal(dec(14), rule(mask: 1 | 4 | 64));
    expect(plannedAlerts(store, dec(14)), isEmpty);
    final alerts = queue(dec(14).toUtc());
    expect(alerts.map((a) => a.date), [
      dec(14, 21),
      dec(16, 21),
      dec(20, 21),
      dec(21, 21),
    ]);
    expect(alerts.first.toMap(), {
      'id': 'denoti.goal.$id.20261214',
      'date': [2026, 12, 14, 21, 0],
      'body': body,
      'sound': 'system',
    });
    expect(queue(dec(14, 21)).first.date, dec(16, 21));
    store.saveWeeklyGoal(dec(14), rule(time: 480), id: id);
    expect(queue(dec(14)).first.id, alerts.first.id);
    expect(queue(dec(14)).first.date, dec(14, 8));
    store.saveWeeklyGoal(dec(14), rule(mask: 0), id: id);
    expect(queue(dec(14)), isEmpty);
  });

  test(
    'Only saved progress skips today or the remainder of a complete week',
    () {
      store
        ..saveWeeklyGoal(dec(14), rule())
        ..writeDraft(dec(16), const DaySnapshot(areas: work));
      expect(queue(dec(16)).first.date, dec(16, 21));
      store.saveDay(dec(16), empty, work);
      expect(queue(dec(16)).first.date, dec(17, 21));
      store.saveDay(dec(14), empty, work);
      expect(queue(dec(16)).first.date, dec(21, 21));
      store.deleteDay(dec(16));
      expect(queue(dec(16)).first.date, dec(16, 21));
    },
  );

  test(
    'Future rule changes, end dates and area visibility bound the queue',
    () {
      final id = store.saveWeeklyGoal(dec(14), rule(mask: 64));
      store
        ..saveWeeklyGoal(dec(21), rule(mask: 1, time: 540), id: id)
        ..endWeeklyGoal(dec(28), id);
      expect(queue(dec(7)).map((a) => a.date), [dec(20, 21), dec(21, 9)]);
      expect(queue(dec(28)), isEmpty);
      final area = store.listAreas().singleWhere((a) => a.id == 'work');
      store.putArea(area.copyWith(visible: false));
      expect(queue(dec(14)), isEmpty);
      store
        ..putArea(area)
        ..removeArea('work');
      expect(queue(dec(14)), isEmpty);
    },
  );

  test('Goal sounds inherit from the group only, including after deletion', () {
    const clip = 'custom_bc70cff1-c228-46dc-8991-1caa248b4602.wav';
    store
      ..addSound(clip, 'Birdsong')
      ..setSound('area:work', 'chime')
      ..setSound('goal', 'dew');
    final id = store.saveWeeklyGoal(dec(14), rule());
    String sound() => queue(dec(14)).first.sound;
    expect(sound(), 'dew');
    store.saveWeeklyGoal(dec(14), rule(sound: 'silent'), id: id);
    expect(sound(), 'silent');
    store.saveWeeklyGoal(dec(14), rule(sound: clip), id: id);
    expect(sound(), clip);
    store.removeSound(clip);
    expect(sound(), 'dew');
    store.setSound('goal', null);
    expect(sound(), 'system');
  });

  test('All planner sources compete for the same chronological budget', () {
    final daily = Recurrence(unit: RepeatUnit.day);
    store
      ..saveWeeklyGoal(dec(14), rule(time: 480))
      ..setJournalReminder(
        const JournalReminder(morning: true),
        sound: 'silent',
      )
      ..addPlan(
        PlanDraft(
          title: 'Run',
          start: dec(14),
          minutes: 480,
          notifyBefore: 0,
          rule: daily,
        ),
      )
      ..addReminder(
        ReminderDraft(title: 'Read', start: dec(14), times: [480], rule: daily),
      );
    final alerts = plannedAlerts(
      store,
      dec(14),
      goalBody: body,
      journalBody: 'Journal',
    );
    expect(alerts, hasLength(60));
    expect(alerts.map((a) => a.id).toSet(), hasLength(60));
    expect(alerts.take(4).map((a) => a.id.split('.')[1]), [
      'goal',
      'journal',
      'plan',
      'reminder',
    ]);
    expect(alerts.last.date, dec(28, 8));
  });

  test('A day edit refreshes goals even with journal prompts off', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      calls.add(call);
      return 'ok';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(alertsChannel, null));
    final now = DateTime.now();
    store.setLanguage('uk');
    final id = store.saveWeeklyGoal(now, rule());
    final session = alertsFor(store)..limit = 1;
    await session.refresh(ask: true);
    List<Map> latest() => (calls.last.arguments['alerts'] as List).cast<Map>();
    expect(latest().single['body'], body);
    expect(calls.last.arguments['requestPermission'], isTrue);
    expect(session.journalCutoff.value, isNotNull);
    await session.refresh(goalBody: 'Updated');
    store.saveDay(now, empty, work);
    await session.refresh(dayChanged: true);
    expect(calls, hasLength(3));
    expect(calls.last.arguments['requestPermission'], isFalse);
    expect(latest().single['body'], 'Updated');
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    expect(latest().single['date'], [
      tomorrow.year,
      tomorrow.month,
      tomorrow.day,
      21,
      0,
    ]);
    store.endWeeklyGoal(now, id);
    await session.refresh();
    expect(latest(), isEmpty);
    expect(session.journalCutoff.value, isNull);
  });
}
