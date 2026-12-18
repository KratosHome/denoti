import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final mon = DateTime(2026, 12, 14);
  final tue = DateTime(2026, 12, 15);
  final wed = DateTime(2026, 12, 16);
  final thu = DateTime(2026, 12, 17);
  final fri = DateTime(2026, 12, 18);
  final daily = Recurrence(unit: RepeatUnit.day);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  PlanDraft draft(DateTime day, {Recurrence? rule, String title = 'План'}) =>
      PlanDraft(title: title, start: day, minutes: 540, rule: rule);
  PlanOccurrence onDay(DateTime day) => store.plansBetween(day, day).single;
  NoteTaskLink task(int id, [DateTime? day]) => (planId: id, day: day);
  JournalNote add(List<NoteTaskLink> links) => store.saveNote(
    title: 'Назва',
    body: 'Текст',
    links: NoteLinks(tasks: links),
  );

  test('Old standalone links project one scope and normalize on mutation', () {
    final dir = Directory.systemTemp.createTempSync('denoti_task_notes_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final seed = JournalStore.open(dir);
    final id = seed.addPlan(draft(mon));
    final another = seed.addPlan(draft(thu));
    final first = seed.saveNote(
      title: 'Якір',
      body: '',
      links: NoteLinks(tasks: [task(id), task(another)]),
    );
    final second = seed.saveNote(
      title: 'Текст',
      body: '',
      links: const NoteLinks(),
    );
    seed.close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    for (final item in [first, second]) {
      db.execute("INSERT INTO note_tasks VALUES (?, ?, '2026-12-14')", [
        item.id,
        id,
      ]);
    }
    final reopened = JournalStore.open(dir);
    addTearDown(reopened.close);
    expect(reopened.notes(task: task(id)), hasLength(2));
    expect(reopened.notes(task: task(id, mon)), isEmpty);
    expect(reopened.noteById(first.id)!.links, first.links);
    expect(reopened.noteById(second.id)!.links.tasks, [task(id)]);
    expect(reopened.noteTaskSummary(id, mon), (occurrence: 0, series: 2));
    expect(reopened.noteCountsForTasks(mon), {id: 2});
    expect(
      db.select('SELECT * FROM note_tasks WHERE occurrence_day IS NOT NULL'),
      hasLength(2),
    );
    reopened.setNoteTask(first.id, task(id), linked: false);
    expect(reopened.noteById(first.id)!.links.tasks, [task(another)]);
    expect(reopened.noteById(first.id)!.updatedAt, first.updatedAt);
    expect(reopened.noteTaskSummary(id, mon), (occurrence: 0, series: 1));
    db.execute(
      "UPDATE note_tasks SET occurrence_day = '2026-12-14' WHERE plan_id = ?",
      [id],
    );
    reopened.updatePlan(
      reopened.plansBetween(mon, mon).single,
      draft(tue, rule: daily),
      onlyThis: false,
    );
    expect(reopened.noteById(second.id)!.links.tasks, [task(id)]);
    expect(reopened.notes(task: task(id)).single.id, second.id);
    expect(reopened.noteCountsForTasks(wed), {id: 1});
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
  });

  test(
    'Task scopes are exact, filters intersect and badges deduplicate notes',
    () {
      final id = store.addPlan(draft(mon, rule: daily));
      final once = store.addPlan(draft(tue));
      final series = task(id);
      final date = task(id, tue);
      final links = NoteLinks(
        tasks: [series, date, task(once)],
        areas: ['work', 'sport'],
        days: [mon],
      );
      final both = store.saveNote(title: 'Звіт', body: 'Вправа', links: links);
      store.setNotePinned(both.id, true);
      final repeatOnly = add([date]);
      final seriesOnly = add([series]);
      final another = add([task(id, wed)]);
      expect(store.notes(task: date).map((n) => n.id), [
        both.id,
        repeatOnly.id,
      ]);
      expect(store.notes(task: series).map((n) => n.id), [
        both.id,
        seriesOnly.id,
      ]);
      expect(store.notes(task: task(id, wed)).single.id, another.id);
      final filtered = store.notes(
        task: task(id, DateTime.utc(2026, 12, 15, 23, 59)),
        day: mon,
        areaId: 'sport',
        query: ' ВПРАВА ',
      );
      expect(filtered.single.links, links);
      expect(store.notes(task: date, day: tue), isEmpty);
      expect(store.notes(task: task(once, tue)), isEmpty);
      expect(store.noteCountsForTasks(tue), {id: 3, once: 1});
      expect(store.noteCountsForTasks(wed), {id: 3});
      expect(store.noteCountsForTasks(fri), {id: 2});
      expect(store.noteTaskSummary(id, tue), (occurrence: 2, series: 2));
      expect(store.noteTaskSummary(once, tue), (occurrence: 0, series: 1));
      expect(store.noteTaskSummary(999, tue), (occurrence: 0, series: 0));
      expect(store.hasEntriesThrough(fri), isFalse);
    },
  );

  test(
    'Task attachment is idempotent and independent of areas and calendar dates',
    () {
      final id = store.addPlan(draft(mon, rule: daily));
      final item = store.saveNote(
        title: 'Звіт',
        body: 'Текст',
        links: NoteLinks(areas: ['work'], days: [wed]),
      );
      final observed = <NoteTaskSummary>[];
      store.noteTasksRevision.addListener(
        () => observed.add(store.noteTaskSummary(id, mon)),
      );
      store
        ..setNotePinned(item.id, true)
        ..setNoteTask(item.id, task(id), linked: true)
        ..setNoteTask(item.id, task(id, mon), linked: true)
        ..setNoteTask(item.id, task(id, mon), linked: true)
        ..setNoteTask(item.id, task(id), linked: false)
        ..setNoteTask(item.id, task(id), linked: false);
      final saved = store.noteById(item.id)!;
      expect(saved.links.tasks, [task(id, mon)]);
      expect(saved.links.days, item.links.days);
      expect(saved.links.areas, item.links.areas);
      expect(saved.updatedAt, item.updatedAt);
      expect(saved.pinned, isTrue);
      expect(saved.body, item.body);
      store.saveNote(id: item.id, title: 'B', body: '', links: saved.links);
      expect(
        () => store.saveNote(
          id: item.id,
          title: 'C',
          body: '',
          links: NoteLinks(tasks: [task(id), task(999)]),
        ),
        throwsArgumentError,
      );
      expect(store.noteById(item.id)!.links, saved.links);
      store
        ..deleteNote(item.id)
        ..deleteNote(item.id);
      expect(
        () => store.setNoteTask(item.id, task(id), linked: true),
        throwsStateError,
      );
      expect(observed, [
        (occurrence: 0, series: 1),
        (occurrence: 1, series: 1),
        (occurrence: 1, series: 0),
        (occurrence: 0, series: 0),
      ]);
    },
  );

  test(
    'One-off links normalize, move and collapse after a whole-series edit',
    () {
      final id = store.addPlan(draft(mon));
      final item = add([task(id, mon), task(id)]);
      store.setNoteTask(item.id, task(id, mon), linked: true);
      expect(store.noteById(item.id)!.links.tasks, [task(id)]);
      expect(store.noteTaskOccurrence(task(id, tue)), isNull);
      expect(
        () => store.setNoteTask(item.id, task(id, tue), linked: true),
        throwsArgumentError,
      );
      store.updatePlan(onDay(mon), draft(tue, rule: daily), onlyThis: false);
      expect(store.noteTaskIsSeries(id), isTrue);
      expect(store.noteTaskOccurrence(task(id), preferredDay: mon)!.date, tue);
      store.setNoteTask(item.id, task(id, tue), linked: true);
      final exact = add([task(id, tue)]);
      final missed = add([task(id, wed)]);
      store.updatePlan(onDay(tue), draft(tue), onlyThis: false);
      expect(store.noteTaskIsSeries(id), isFalse);
      expect(onDay(tue).supportsNoteOccurrences, isFalse);
      expect(store.noteTaskSummary(id, tue), (occurrence: 0, series: 2));
      expect(store.noteById(item.id)!.links.tasks, [task(id)]);
      expect(store.noteById(exact.id)!.links.tasks, [task(id)]);
      expect(store.noteById(missed.id)!.links.tasks, isEmpty);
      store.updatePlan(onDay(tue), draft(fri), onlyThis: false);
      expect(store.noteCountsForTasks(tue), isEmpty);
      expect(store.noteCountsForTasks(fri), {id: 2});
      store.setNoteTask(item.id, task(id, fri), linked: false);
      expect(store.noteById(item.id)!.links.tasks, isEmpty);
    },
  );

  test(
    'A trailing one-off retains its own scope across moves and versions',
    () {
      final id = store.addPlan(draft(mon, rule: daily));
      final historic = add([task(id, mon)]);
      final current = add([task(id, tue)]);
      final series = add([task(id)]);
      store.updatePlan(onDay(tue), draft(tue), onlyThis: false);
      expect(onDay(tue).series.repeating, isFalse);
      expect(onDay(tue).supportsNoteOccurrences, isTrue);
      expect(store.noteTaskIsSeries(id), isTrue);
      final newer = add([task(id, tue)]);
      expect(store.notes(task: task(id)).single.id, series.id);
      expect(store.noteCountsForTasks(mon), {id: 2});
      expect(store.noteCountsForTasks(tue), {id: 3});
      store.updatePlan(onDay(tue), draft(thu), onlyThis: true);
      expect(store.noteById(current.id)!.links.tasks, [task(id, thu)]);
      expect(store.noteById(newer.id)!.links.tasks, [task(id, thu)]);
      expect(store.noteTaskDates(id, mon, fri), {mon, thu});
      expect(store.noteTaskOccurrence(task(id), preferredDay: tue)!.date, thu);
      store.updatePlan(onDay(thu), draft(wed, rule: daily), onlyThis: false);
      expect(store.noteById(current.id)!.links.tasks, [task(id, wed)]);
      expect(store.noteTaskDates(id, mon, fri), {mon, wed, thu, fri});
      store.removePlan(onDay(wed), onlyThis: false);
      expect(store.noteById(current.id)!.links.tasks, isEmpty);
      expect(store.noteById(historic.id)!.links.tasks, [task(id, mon)]);
      expect(store.noteTaskOccurrence(task(id), preferredDay: fri)!.date, mon);
      store.removePlan(onDay(mon), onlyThis: false);
      expect(store.noteById(series.id)!.links.tasks, isEmpty);
      expect(store.notes(), hasLength(4));
    },
  );

  test(
    'Skip, override, completion and deletion follow the real occurrences',
    () {
      final id = store.addPlan(
        draft(
          mon,
          rule: Recurrence(
            unit: RepeatUnit.week,
            weekdays: {1, 3, 5},
            count: 3,
          ),
        ),
      );
      final link = task(id);
      final item = add([link, task(id, wed)]);
      final revision = store.noteTasksRevision.value;
      store
        ..updatePlan(onDay(wed), draft(wed, title: 'Зміна'), onlyThis: true)
        ..setPlanDone(onDay(wed), true);
      expect(store.noteTasksRevision.value, revision + 1);
      final override = store.noteTaskOccurrence(link, preferredDay: tue)!;
      expect(override.plan.title, 'Зміна');
      expect(override.done, isTrue);
      expect(store.noteCountsForTasks(tue), isEmpty);
      expect(store.noteCountsForTasks(wed), {id: 1});
      store.removePlan(onDay(wed), onlyThis: true);
      expect(store.noteTaskOccurrence(task(id, wed)), isNull);
      expect(store.noteTaskOccurrence(link, preferredDay: tue)!.date, fri);
      expect(store.noteCountsForTasks(wed), isEmpty);
      expect(store.noteTaskDates(id, mon, fri), {mon, fri});
      expect(store.noteById(item.id)!.links.tasks, [link]);
      expect(
        () => store.setNoteTask(item.id, task(id, wed), linked: true),
        throwsArgumentError,
      );
      store.removePlan(onDay(fri), onlyThis: true);
      expect(store.noteTaskOccurrence(link, preferredDay: fri)!.date, mon);
      store.removePlan(onDay(mon), onlyThis: true);
      expect(store.noteTaskOccurrence(link, preferredDay: mon), isNull);
      expect(
        store.noteTaskOccurrence(link, preferredDay: DateTime(9999)),
        isNull,
      );
      expect(store.noteTask(link)!.title, 'План');
      expect(store.notes(task: link).single.id, item.id);
      expect(store.noteTasksRevision.value, revision + 4);
      store.setNoteTask(item.id, link, linked: false);
      expect(store.noteById(item.id)!.links.tasks, isEmpty);
    },
  );

  test('A long ended schedule resolves to its last visible date without expanding history', () {
    final last = DateTime(9998, 12, 31);
    final id = store.addPlan(
      draft(
        DateTime(1),
        rule: Recurrence(unit: RepeatUnit.day, until: last),
      ),
    );
    store.removePlan(onDay(last), onlyThis: true);
    final past = store.noteTaskOccurrence(
      task(id),
      preferredDay: DateTime(9999),
    );
    expect(past!.date, DateTime(9998, 12, 30));
    expect(store.noteTaskOccurrence(task(id), preferredDay: wed)!.date, wed);
  });
}
