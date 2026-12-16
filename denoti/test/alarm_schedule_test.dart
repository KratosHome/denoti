import 'package:denoti/data/alarm_schedule.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime dec(int day, [int hour = 0, int minute = 0]) =>
      DateTime(2026, 12, day, hour, minute);

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  AlarmDraft alarm({
    DateTime? start,
    int minutes = 435,
    Recurrence? rule,
    String? sound,
    bool snooze = true,
  }) => AlarmDraft(
    title: 'Wake up',
    start: start ?? dec(16),
    minutes: minutes,
    rule: rule ?? Recurrence(unit: RepeatUnit.once),
    sound: sound,
    snooze: snooze,
  );

  final daily = Recurrence(unit: RepeatUnit.day);
  const everyDay = [1, 2, 3, 4, 5, 6, 7];

  test('One local time fires once, strictly after the current instant', () {
    final once = alarm();
    final id = store.addAlarm(once);
    final due = dec(16, 7, 15);
    final before = due.toUtc().subtract(const Duration(seconds: 1));
    expect(nextAlarm(once, before), due);
    expect(plannedAlarms(store, before).single, {
      'id': id,
      'body': 'Wake up',
      'date': [2026, 12, 16, 7, 15],
      'weekdays': [],
      'sound': 'system',
      'snooze': true,
    });
    expect(nextAlarm(once, due), isNull);
    expect(plannedAlarms(store, due), isEmpty);
    expect(plannedAlarms(store, dec(17)), isEmpty);
  });

  test('Native weekly schedules use one request each and ISO weekdays', () {
    store
      ..addAlarm(alarm(rule: daily))
      ..addAlarm(alarm(rule: Recurrence(unit: RepeatUnit.day, interval: 7)))
      ..addAlarm(
        alarm(
          rule: Recurrence(unit: RepeatUnit.week, weekdays: {5, 1, 3}),
        ),
      );
    final queue = plannedAlarms(store, dec(16, 8));
    expect(queue.map((a) => a['weekdays']), [
      everyDay,
      [1, 3, 5],
      [3],
    ]);
    expect(queue.map((a) => a['date']), [
      [2026, 12, 17, 7, 15],
      [2026, 12, 18, 7, 15],
      [2026, 12, 23, 7, 15],
    ]);
  });

  test('Native repetition cannot ring before the chosen start date', () {
    store.addAlarm(alarm(start: dec(17), rule: daily));
    final early = plannedAlarms(store, dec(16), limit: 2);
    expect(early.map((a) => a['weekdays']), everyElement(isEmpty));
    expect(early.first['date'], [2026, 12, 17, 7, 15]);
    final later = plannedAlarms(store, dec(16, 9)).single;
    expect(later['weekdays'], everyDay);
    expect(later['date'], early.first['date']);
    expect(plannedAlarms(store, dec(15, 9)), hasLength(48));
    store.addAlarm(
      alarm(
        start: dec(17),
        rule: Recurrence(unit: RepeatUnit.week, weekdays: {4, 5}),
      ),
    );
    expect(plannedAlarms(store, dec(16), limit: 2).last['weekdays'], [4, 5]);
  });

  test(
    'Local notification fallback expands open schedules into dated slots',
    () {
      store.addAlarm(
        alarm(
          rule: Recurrence(unit: RepeatUnit.week, weekdays: {1, 2, 3, 4, 5}),
        ),
      );
      final queue = plannedAlarms(
        store,
        dec(18),
        nativeWeekly: false,
        limit: 3,
      );
      expect(queue.map((a) => a['weekdays']), everyElement(isEmpty));
      expect(queue.map((a) => a['date']), [
        [2026, 12, 18, 7, 15],
        [2026, 12, 21, 7, 15],
        [2026, 12, 22, 7, 15],
      ]);
    },
  );

  test('Pause and resume do not replay past dates or restart the count', () {
    final draft = alarm(rule: Recurrence(unit: RepeatUnit.day, count: 4));
    final id = store.addAlarm(draft);
    store.pauseAlarm(id, true);
    expect(plannedAlarms(store, dec(16)), isEmpty);
    expect(nextAlarm(draft, dec(17, 8)), dec(18, 7, 15));
    store.pauseAlarm(id, false);
    final queue = plannedAlarms(store, dec(17, 8));
    expect(queue.map((a) => a['weekdays']), everyElement(isEmpty));
    expect(queue.map((a) => a['date']), [
      [2026, 12, 18, 7, 15],
      [2026, 12, 19, 7, 15],
    ]);
    expect(nextAlarm(draft, dec(19, 8)), isNull);
    expect(plannedAlarms(store, dec(19, 8)), isEmpty);
  });

  test('Bounded and interval rules keep the last eligible day inclusive', () {
    store
      ..addAlarm(
        alarm(
          rule: Recurrence(unit: RepeatUnit.day, until: dec(17)),
        ),
      )
      ..addAlarm(
        alarm(
          minutes: 1439,
          rule: Recurrence(
            unit: RepeatUnit.week,
            interval: 2,
            weekdays: {1, 3, 4},
            until: dec(30),
          ),
        ),
      );
    final queue = plannedAlarms(store, dec(16, 15));
    expect(queue.map((a) => a['weekdays']), everyElement(isEmpty));
    expect(queue.map((a) => a['date']), [
      [2026, 12, 16, 23, 59],
      [2026, 12, 17, 7, 15],
      [2026, 12, 17, 23, 59],
      [2026, 12, 28, 23, 59],
      [2026, 12, 30, 23, 59],
    ]);
  });

  test('Short months preserve the anchor for the following month', () {
    store.addAlarm(
      alarm(
        start: dec(31),
        rule: Recurrence(unit: RepeatUnit.month),
      ),
    );
    final queue = plannedAlarms(store, dec(31, 8), limit: 3);
    expect(queue.map((a) => a['date']), [
      [2027, 1, 31, 7, 15],
      [2027, 2, 28, 7, 15],
      [2027, 3, 31, 7, 15],
    ]);
  });

  test('Edits, sound inheritance and removal affect only their own alarm', () {
    const file = 'custom_bc70cff1-c228-46dc-8991-1caa248b4602.wav';
    store
      ..addSound(file, 'Morning')
      ..setSound('reminder', 'silent')
      ..setSound('alarm', 'orbit')
      ..addAlarm(alarm(sound: file));
    final id = store.addAlarm(alarm(rule: daily));
    final before = plannedAlarms(store, dec(16));
    expect(before.map((a) => a['sound']), [file, 'orbit']);
    store.updateAlarm(
      id,
      alarm(minutes: 0, snooze: false, start: dec(17), sound: 'chime'),
    );
    final changed = plannedAlarms(store, dec(16));
    expect(changed.first, before.first);
    expect(changed.last, {
      'id': id,
      'body': 'Wake up',
      'date': [2026, 12, 17, 0, 0],
      'weekdays': [],
      'sound': 'chime',
      'snooze': false,
    });
    store
      ..removeAlarm(id)
      ..removeSound(file);
    expect(plannedAlarms(store, dec(16)).single['sound'], 'orbit');
  });

  test(
    'Each alarm gets its first slot before a dense series can fill the queue',
    () {
      final frequent = store.addAlarm(
        alarm(rule: Recurrence(unit: RepeatUnit.day, interval: 2)),
      );
      final rare = store.addAlarm(
        alarm(
          start: dec(17),
          rule: Recurrence(unit: RepeatUnit.year, interval: 99),
        ),
      );
      final now = dec(18);
      final queue = plannedAlarms(store, now, limit: 3);
      expect(queue.map((a) => a['id']), [frequent, frequent, rare]);
      expect(queue.map((a) => a['date']), [
        [2026, 12, 18, 7, 15],
        [2026, 12, 20, 7, 15],
        [2125, 12, 17, 7, 15],
      ]);
      store.addAlarm(alarm(start: dec(18), minutes: 390));
      expect(plannedAlarms(store, now, limit: 1).single['date'], [
        2026,
        12,
        18,
        6,
        30,
      ]);
      expect(plannedAlarms(store, now, limit: 0), isEmpty);
    },
  );

  test('DST gaps are skipped and repeated wall minutes fire only once', () {
    for (final day in [
      DateTime(2026, 3, 8),
      DateTime(2026, 3, 29),
      DateTime(2026, 4, 5),
      DateTime(2026, 10, 4),
      DateTime(2026, 10, 25),
      DateTime(2026, 11, 1),
    ]) {
      final tomorrow = DateTime(day.year, day.month, day.day + 1);
      final first = <int, DateTime>{};
      for (
        var t = day;
        t.isBefore(tomorrow);
        t = t.add(const Duration(minutes: 1))
      ) {
        first.putIfAbsent(t.hour * 60 + t.minute, () => t);
      }
      for (final minute in [105, 135, 150, 210]) {
        final draft = alarm(start: day, minutes: minute);
        final due = first[minute];
        expect(nextAlarm(draft, day.toUtc()), due);
        if (due != null) expect(nextAlarm(draft, due), isNull);
        final id = store.addAlarm(
          alarm(start: day, minutes: minute, rule: daily),
        );
        final slot = plannedAlarms(store, day, limit: 1).single;
        final expected = due ?? tomorrow;
        expect(slot['date'], [
          expected.year,
          expected.month,
          expected.day,
          minute ~/ 60,
          minute % 60,
        ]);
        if (due == null) expect(slot['weekdays'], isEmpty);
        store.removeAlarm(id);
      }
    }
  });
}
