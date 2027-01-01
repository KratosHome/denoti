import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final monday = DateTime(2026, 3, 23);
  DateTime day(int i) => DateTime(2026, 3, 23 + i);
  const empty = (mood: null, note: '');
  const focus = AreaField(id: 'focus', name: '', kind: AreaFieldKind.number);
  const meetings = AreaField(
    id: 'meetings',
    name: '',
    kind: AreaFieldKind.number,
  );
  const distance = AreaField(
    id: 'distance',
    name: '',
    kind: AreaFieldKind.number,
  );
  const together = AreaField(
    id: 'together',
    name: '',
    kind: AreaFieldKind.number,
  );
  const work = AreaEntry(
    scale: AreaScale.points,
    rating: 5,
    answers: [
      AreaAnswer(field: focus, value: '2,25'),
      AreaAnswer(field: meetings, value: '0'),
    ],
  );
  const sport = AreaEntry(
    scale: AreaScale.faces,
    walk: true,
    duration: 30,
    rating: 3,
    answers: [AreaAnswer(field: distance, value: '2.4')],
  );
  const love = AreaEntry(
    scale: AreaScale.hearts,
    rating: 2,
    note: 'private note',
    answers: [AreaAnswer(field: together, value: '350')],
  );
  PlanDraft task(DateTime date, String? area, {bool daily = false}) =>
      PlanDraft(
        title: 'Private task name',
        start: date,
        minutes: 600,
        areaId: area,
        rule: daily ? Recurrence(unit: RepeatUnit.day) : null,
      );

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  test('Only explicitly selected counter data extends totals, never cycle or exports', () {
    final journal = JournalStore.memory()
      ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
      ..saveCycleDay(day(-9), const TrackDay(flow: 2))
      ..saveCounter(day(-7), 1)
      ..saveCounter(monday, 4)
      ..saveCounter(day(1), 2)
      ..writeDraft(day(2), const DaySnapshot(tracking: TrackDay(count: 50)));
    addTearDown(journal.close);
    expect(journal.firstStatsDay(day(6)), day(6));
    expect(journal.firstStatsDay(day(6), includeCounter: true), day(-7));
    final counts = journal.statsSnapshot(
      monday,
      day(6),
      includeCounter: true,
      compare: true,
    );
    expect(counts.totals.counter, 6);
    expect(counts.totals.entries, 0);
    expect(counts.totals.activeDays, 2);
    expect(counts.byArea['love']?.counter, 6);
    expect(counts.previous?.totals.counter, 1);
    expect(counts.days.keys, [monday, day(1)]);
    expect(counts.dailyAreas[monday]?['love']?.counter, 4);
    for (final snapshot in [
      journal.statsSnapshot(monday, day(6)),
      journal.statsSnapshot(
        monday,
        day(6),
        areaIds: {'sport'},
        includeCounter: true,
      ),
      journal.statsSnapshot(
        monday,
        day(6),
        forExport: true,
        includeCounter: true,
      ),
    ]) {
      expect(snapshot.totals.counter, isNull);
      expect(snapshot.days, isEmpty);
    }
    journal.setTrackerSettings(const TrackerSettings());
    expect(
      journal.statsSnapshot(monday, day(6), includeCounter: true).days,
      isEmpty,
    );
  });

  test(
    'Local durations respect civil dates, visibility and export boundaries',
    () {
      store
        ..restoreArea('sleep')
        ..saveDay(monday, empty, {
          'sleep': const AreaEntry(scale: AreaScale.faces, duration: 6),
          'sport': sport,
        });
      StatsSnapshot snapshot({
        bool export = false,
        Set<String> ids = const {},
      }) => store.statsSnapshot(
        monday,
        day(6),
        areaIds: ids,
        compare: true,
        forExport: export,
        healthSleep: {
          day(-1): const Duration(hours: 7),
          monday: const Duration(hours: 7, minutes: 40),
        },
        healthSport: {
          monday: const Duration(minutes: 60),
          day(6): const Duration(minutes: 15),
          day(7): const Duration(minutes: 1),
        },
        healthWalks: {monday: const Duration(minutes: 20)},
      );
      final local = snapshot();
      expect(local.totals.activity, 105);
      expect(local.totals.walks, 1);
      expect(local.totals.sleep, closeTo(7 + 40 / 60, 0.00001));
      expect(local.totals.sleepDays, 1);
      expect(local.totals.activeDays, 2);
      expect(local.days[day(6)]!.entries, 0);
      expect(local.days[day(6)]!.rating, isNull);
      expect(local.byArea['sport']!.activity, 105);
      expect(local.previous!.totals.sleep, 7);
      expect(snapshot(ids: {'sport'}).totals.sleep, isNull);
      expect(snapshot(ids: {'sleep'}).totals.activity, isNull);
      final external = snapshot(export: true);
      expect(external.totals.sleep, 6);
      expect(external.totals.activity, 30);
      expect(external.totals.activeDays, 1);
      expect(external.previous!.totals.sleep, isNull);
      expect(external.days.containsKey(day(6)), isFalse);
      expect(store.readBetween(day(6), day(6)), isEmpty);
    },
  );

  test('Civil day boundaries, sparse history, zeroes and area filters', () {
    store
      ..saveDay(day(-1), (mood: 2, note: ''), {'work': work})
      ..saveDay(
        monday,
        (mood: 4, note: ''),
        {
          'work': work,
          'sport': sport,
          'love': love,
          'sleep': const AreaEntry(scale: AreaScale.faces, duration: 6),
        },
      )
      ..saveDay(day(1), empty, {
        'sleep': const AreaEntry(scale: AreaScale.faces, duration: 9),
        'love': const AreaEntry(scale: AreaScale.hearts, rating: 1),
      })
      ..saveDay(day(6), empty, {
        'work': const AreaEntry(
          scale: AreaScale.points,
          answers: [AreaAnswer(field: focus, value: '0')],
        ),
      })
      ..save(day(7), (mood: 1, note: 'outside'));
    final snapshot = store.statsSnapshot(
      monday.add(const Duration(hours: 13)),
      day(6),
      compare: true,
    );
    expect(snapshot.dayCount, 7);
    expect(snapshot.previous!.first, day(-7));
    expect(snapshot.previous!.last, day(-1));
    expect(snapshot.previous!.totals.rating, 2);
    expect(snapshot.days.keys, [monday, day(1), day(6)]);
    expect(snapshot.totals.rating, 4);
    expect(snapshot.totals.ratedDays, 1);
    expect(snapshot.totals.entries, 3);
    expect(snapshot.totals.sleep, 7.5);
    expect(snapshot.totals.sleepDays, 2);
    expect(snapshot.totals.minSleep, 6);
    expect(snapshot.totals.maxSleep, 9);
    expect(snapshot.totals.togetherDays, 1);
    expect(snapshot.totals.difficultDays, 1);
    expect(snapshot.totals.together, 350);
    expect(snapshot.byArea['love']!.rating, isNull);
    expect(snapshot.days[day(1)]!.focus, isNull);
    expect(snapshot.days[day(6)]!.focus, 0);
    expect(snapshot.dailyAreas[monday]!['work']!.meetings, 0);
    expect(snapshot.totals.meetingDays, 1);
    expect(snapshot.totals.focusDays, 2);
    expect(snapshot.totals.focus, 2.25);
    expect(snapshot.totals.walks, 1);
    expect(snapshot.totals.distance, 2.4);
    expect(snapshot.totals.activity, 30);
    final selected = store.statsSnapshot(
      monday,
      day(6),
      areaIds: {'work', 'sport'},
    );
    expect(selected.totals.rating, isNull);
    expect(selected.totals.activeDays, 2);
    expect(selected.totals.entries, 2);
    expect(selected.byArea.keys, ['work', 'sport']);
    expect(selected.totals.sleep, isNull);
    expect(selected.totals.togetherDays, 0);
    expect(selected.days[day(1)], isNull);
    final single = store.statsSnapshot(monday, day(6), areaIds: {'work'});
    expect(single.totals.rating, 5);
    expect(single.totals.ratedDays, 1);
    expect(single.totals.walks, 0);
    expect(single.totals.distance, isNull);
    expect(
      store.statsSnapshot(monday, day(6), areaIds: {'missing'}).days,
      isEmpty,
    );
  });

  test('Effective occurrence areas, skipped days and real timer deadlines', () {
    final id = store.addPlan(task(monday, 'work', daily: true));
    final plans = store.plansBetween(monday, day(3));
    store
      ..setPlanDone(plans.first, true)
      ..updatePlan(plans[1], task(day(1), 'sport'), onlyThis: true)
      ..removePlan(plans[2], onlyThis: true)
      ..addPlan(task(day(3), null));
    final subtask = store.addSubtask(id, day(1), title: 'Private step');
    final now = DateTime(2026, 3, 24, 23, 59);
    DateTime later(int minutes) => now.add(Duration(minutes: minutes));
    final area = WorkTarget.area('work', day(1));
    store
      ..startWorkTimer(area, now: now)
      ..pauseWorkTimer(area, now: later(12))
      ..startWorkTimer(WorkTarget.plan(id, day(1)), now: now, endsAt: later(7))
      ..startWorkTimer(WorkTarget.subtask(subtask), now: now)
      ..saveDay(day(1), empty, {'work': work});
    final snapshot = store.statsSnapshot(monday, day(3), now: later(18));
    expect(snapshot.totals.tasks, 4);
    expect(snapshot.totals.done, 1);
    expect(snapshot.totals.focus, 2.25);
    expect(snapshot.totals.timerSessions, 3);
    expect(snapshot.totals.timer, const Duration(minutes: 37));
    expect(snapshot.byArea['work']!.tasks, 2);
    expect(snapshot.byArea['work']!.timer, const Duration(minutes: 12));
    expect(snapshot.byArea['sport']!.tasks, 1);
    expect(snapshot.byArea['sport']!.timer, const Duration(minutes: 25));
    expect(snapshot.days[day(2)], isNull);
    final sportOnly = store.statsSnapshot(
      monday,
      day(3),
      areaIds: {'sport'},
      now: later(18),
    );
    expect(sportOnly.totals.tasks, 1);
    expect(sportOnly.totals.done, 0);
    expect(sportOnly.totals.timer, const Duration(minutes: 25));
    expect(sportOnly.totals.focus, isNull);
    expect(sportOnly.days.keys, [day(1)]);
  });

  test('One goal per applicable week, versioned thresholds and stop date', () {
    store
      ..saveDayGoal(monday, DayGoalKind.walk, 1, minutes: 20)
      ..saveDayGoal(day(7), DayGoalKind.walk, 1, minutes: 45)
      ..removeDayGoal(day(14), DayGoalKind.walk)
      ..saveDay(day(1), empty, {'sport': sport})
      ..saveDay(day(7), empty, {'sport': sport})
      ..saveDay(day(14), empty, {'sport': sport});
    final snapshot = store.statsSnapshot(monday, day(20));
    expect(snapshot.totals.goals, 2);
    expect(snapshot.totals.achieved, 1);
    expect(snapshot.goalProgress.map((e) => e.progress), [1, 0]);
    expect(snapshot.goalProgress.map((e) => e.minimum), [20, 45]);
    expect(snapshot.days[monday]!.achieved, 0);
    expect(snapshot.days[day(1)]!.achieved, 1);
    expect(snapshot.days[day(2)]!.achieved, 1);
    expect(snapshot.days[day(14)]!.goals, 0);
    expect(snapshot.totals.activeDays, 3);
    final partial = store.statsSnapshot(day(2), day(7));
    expect(partial.totals.achieved, 0);
    expect(
      store.statsSnapshot(monday, day(6), areaIds: {'work'}).totals.goals,
      0,
    );
  });

  test('Custom fields preserve old units and distinct linked notes', () {
    const pages = AreaField(
      id: 'n',
      name: 'Read',
      unit: 'pages',
      kind: AreaFieldKind.number,
    );
    const chapters = AreaField(
      id: 'n',
      name: 'Read',
      unit: 'chapters',
      kind: AreaFieldKind.number,
    );
    const yesNo = AreaField(
      id: 'ok',
      name: 'Evening?',
      kind: AreaFieldKind.yesNo,
    );
    const text = AreaField(
      id: 'quote',
      name: 'Quote',
      kind: AreaFieldKind.text,
    );
    const custom = Area(
      id: 'books',
      name: 'Private hobby',
      scale: AreaScale.points,
      fields: [pages, yesNo, text],
    );
    store
      ..putArea(custom)
      ..saveDay(monday, empty, {
        'books': const AreaEntry(
          scale: AreaScale.points,
          answers: [
            AreaAnswer(field: pages, value: '4'),
            AreaAnswer(field: yesNo, value: 'yes'),
            AreaAnswer(field: text, value: 'Secret quote'),
          ],
        ),
      })
      ..saveDay(day(1), empty, {
        'books': const AreaEntry(
          scale: AreaScale.points,
          answers: [
            AreaAnswer(field: chapters, value: '1'),
            AreaAnswer(field: yesNo, value: 'no'),
          ],
        ),
      })
      ..saveNote(
        title: 'Secret',
        body: '',
        links: NoteLinks(days: [monday, day(1)], areas: ['books', 'work']),
      );
    final snapshot = store.statsSnapshot(
      monday,
      day(1),
      areaIds: {'books', 'work'},
    );
    final values = snapshot.byArea['books']!.fields;
    expect(values.keys, unorderedEquals([pages, chapters, yesNo]));
    expect(values[pages]!.total, 4);
    expect(values[chapters]!.total, 1);
    expect(values[yesNo]!.total, 1);
    expect(values[yesNo]!.count, 2);
    expect(snapshot.totals.notes, 1);
    expect(snapshot.days[monday]!.notes, 1);
    expect(snapshot.byArea['work']!.notes, 1);
    expect(snapshot.byArea['books']!.notes, 1);
    final report = store.statsSnapshot(monday, day(1), forExport: true);
    expect(report.days, isEmpty);
    expect(report.totals.notes, 0);
    expect(report.areas.every((a) => a.name.isEmpty), isTrue);
  });

  test(
    'Renamed built-in metrics stay local even with the original ID and unit',
    () {
      const renamed = AreaField(
        id: 'meetings',
        name: 'Personal',
        kind: AreaFieldKind.number,
      );
      store.saveDay(monday, empty, {
        'work': const AreaEntry(
          scale: AreaScale.points,
          answers: [AreaAnswer(field: renamed, value: '42')],
        ),
      });
      final local = store.statsSnapshot(monday, monday);
      expect(local.totals.fields[renamed]?.total, 42);
      expect(local.totals.meetings, isNull);
      final report = store.statsSnapshot(monday, monday, forExport: true);
      expect(report.totals.meetings, isNull);
      expect(report.days, isEmpty);
    },
  );

  test('Tracker-only dates are local. Export allows ordinary hearts only', () {
    store.saveDay(
      day(-60),
      empty,
      {},
      tracking: const TrackDay(count: 999, flow: 1),
    );
    expect(store.firstStatsDay(monday), monday);
    expect(store.statsSnapshot(day(-60), monday).days, isEmpty);
    store
      ..saveDay(monday, empty, {
        'love': love,
      }, tracking: const TrackDay(count: 847))
      ..saveDay(day(2), empty, {'love': love.copyWith(rating: null)})
      ..save(day(3), (mood: null, note: 'text only'))
      ..addPlan(task(day(4), 'love'))
      ..saveWeeklyGoal(
        monday,
        const GoalRule(name: 'Private goal', areaId: 'love', target: 1),
      )
      ..startWorkTimer(WorkTarget.area('love', monday), now: monday);
    expect(store.firstStatsDay(day(6)), monday);
    final snapshot = store.statsSnapshot(
      monday,
      day(6),
      forExport: true,
      compare: true,
    );
    expect(snapshot.forExport, isTrue);
    expect(snapshot.previous!.forExport, isTrue);
    expect(snapshot.days.keys, [monday]);
    expect(snapshot.totals.togetherDays, 1);
    expect(snapshot.totals.together, isNull);
    expect(snapshot.totals.notes, 0);
    expect(snapshot.totals.tasks, 0);
    expect(snapshot.totals.goals, 0);
    expect(snapshot.totals.timerSessions, 0);
    expect(snapshot.goalProgress, isEmpty);
    expect(snapshot.totals.fields, isEmpty);
  });

  test(
    'A second device derives the same stats after repeated sync packets',
    () async {
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final phone = JournalTestClient(left, right);
      final desktop = JournalTestClient(right, left);
      await phone.sync.enable();
      await desktop.sync.enable();
      phone.store
        ..saveDay(monday, (mood: 4, note: ''), {'work': work, 'sport': sport})
        ..saveDayGoal(monday, DayGoalKind.walk, 1)
        ..addPlan(task(monday, 'work'))
        ..startWorkTimer(WorkTarget.area('work', monday), now: monday)
        ..pauseWorkTimer(
          WorkTarget.area('work', monday),
          now: DateTime(2026, 3, 23, 1),
        );
      await phone.send(desktop);
      for (final client in [phone, desktop]) {
        final data = client.store.statsSnapshot(
          monday,
          day(6),
          forExport: true,
        );
        expect(data.totals.tasks, 1);
        expect(data.totals.timer, const Duration(hours: 1));
        expect(data.totals.focus, 2.25);
        expect(data.totals.distance, 2.4);
        expect(data.totals.achieved, 1);
      }
      desktop.store.setPlanDone(
        desktop.store.plansBetween(monday, monday).single,
        true,
      );
      await desktop.send(phone);
      expect(phone.store.statsSnapshot(monday, monday).totals.done, 1);
      await phone.sync.prepare();
      expect(phone.packets, isEmpty);
    },
  );
}
