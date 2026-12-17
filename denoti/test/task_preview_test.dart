import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime dec(int day, [int hour = 0, int minute = 0]) =>
      DateTime(2026, 12, day, hour, minute);
  PlanDraft task({
    int day = 14,
    int minutes = 19 * 60,
    int? lead = 10,
    Recurrence? rule,
  }) => PlanDraft(
    title: 'Call',
    start: dec(day),
    minutes: minutes,
    notifyBefore: lead,
    rule: rule,
  );

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  test('Preview uses the exact trigger, including the previous day', () {
    final draft = task(minutes: 5);
    expect(nextTaskAlert(store, task(), dec(14)), dec(14, 18, 50));
    expect(nextTaskAlert(store, draft, dec(13, 23).toUtc()), dec(13, 23, 55));
    expect(nextTaskAlert(store, draft, dec(13, 23, 55)), isNull);
    expect(nextTaskAlert(store, task(lead: null), dec(13)), isNull);
    expect(store.plansBetween(dec(13), dec(14)), isEmpty);
    store.addPlan(draft);
    expect(plannedAlerts(store, dec(13)).single.date, dec(13, 23, 55));
  });

  test('Elapsed triggers do not extend a finite series', () {
    final draft = task(
      rule: Recurrence(unit: RepeatUnit.week, weekdays: {1, 3}, count: 2),
    );
    final now = dec(14, 18, 55);
    final preview = nextTaskAlert(store, draft, now);
    expect(preview, dec(16, 18, 50));
    expect(nextTaskAlert(store, draft, dec(16, 19)), isNull);
    store.addPlan(draft);
    final mon = store.plansBetween(dec(14), dec(14)).single;
    expect(
      nextTaskAlert(store, task(), now, item: mon, onlyThis: true),
      isNull,
    );
    store.setPlanDone(mon, true);
    expect(plannedAlerts(store, now).single.date, preview);
    expect(store.readBetween(dec(14), dec(16)), isEmpty);
  });

  test('Series preview retains later skips, completions and edits', () {
    final rule = Recurrence(unit: RepeatUnit.day, until: dec(18));
    store.addPlan(task(rule: rule));
    final rows = store.plansBetween(dec(14), dec(18));
    store
      ..setPlanDone(rows[1], true)
      ..removePlan(rows[2], onlyThis: true)
      ..updatePlan(rows[3], task(lead: null), onlyThis: true)
      ..updatePlan(rows[4], task(minutes: 5), onlyThis: true);
    expect(store.nextPlanDate(rows.first, openOnly: true), dec(17));
    final draft = task(rule: rule, lead: 30);
    final now = dec(14, 18, 35);
    final preview = nextTaskAlert(store, draft, now, item: rows.first);
    expect(preview, dec(17, 23, 55));
    expect(plannedAlerts(store, now).first.date, dec(14, 18, 50));
    store.updatePlan(rows.first, draft, onlyThis: false);
    expect(plannedAlerts(store, now).single.date, preview);
  });

  test('A midnight edit can trigger before the previous evening task', () {
    final rule = Recurrence(unit: RepeatUnit.day);
    store.addPlan(task(rule: rule));
    final rows = store.plansBetween(dec(14), dec(15));
    store.updatePlan(rows.last, task(minutes: 5, lead: 60), onlyThis: true);
    final draft = task(rule: rule, minutes: 1439);
    final preview = nextTaskAlert(store, draft, dec(14), item: rows.first);
    expect(preview, dec(14, 23, 5));
    store.updatePlan(rows.first, draft, onlyThis: false);
    expect(plannedAlerts(store, dec(14), limit: 1).single.date, preview);
  });

  test('Moving a completed one-off keeps its first occurrence done', () {
    store.addPlan(task());
    PlanOccurrence first() => store.plansBetween(dec(14), dec(14)).single;
    store.setPlanDone(first(), true);
    final item = first();
    expect(nextTaskAlert(store, task(day: 16), dec(14), item: item), isNull);
    final draft = task(
      day: 16,
      rule: Recurrence(unit: RepeatUnit.day, count: 2),
    );
    final preview = nextTaskAlert(store, draft, dec(14), item: item);
    expect(preview, dec(17, 18, 50));
    store.updatePlan(item, draft, onlyThis: false);
    expect(plannedAlerts(store, dec(14)).single.date, preview);
  });

  test('Local DST gaps and repeated times match the device queue', () {
    for (final day in [DateTime(2026, 3, 29), DateTime(2026, 10, 25)]) {
      final draft = PlanDraft(
        title: 'Early',
        start: day,
        minutes: 210,
        notifyBefore: 10,
        rule: Recurrence(unit: RepeatUnit.day, count: 2),
      );
      final preview = nextTaskAlert(store, draft, day);
      store.addPlan(draft);
      expect(plannedAlerts(store, day).first.date, preview);
      store.removePlan(store.plansBetween(day, day).single, onlyThis: false);
    }
  });
}
