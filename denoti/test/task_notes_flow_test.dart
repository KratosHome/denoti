import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key<T extends Object>(T id) => find.byKey(ValueKey(id));
NoteTaskLink _task(int id, [DateTime? day]) => (planId: id, day: day);

extension on WidgetTester {
  Future<void> openNotes(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    await choose('notes-tab-all');
  }

  Future<void> choose<T extends Object>(T id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: '$id');
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: '$id');
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> unlink(int id) async {
    await choose('note-menu-$id');
    await choose('note-unlink');
    await choose('task-notes-unlink-confirm');
  }

  void checkCounts(int occurrence, int series) {
    expect(widget<Text>(_key('task-occurrence-count')).data, '$occurrence');
    expect(widget<Text>(_key('task-series-count')).data, '$series');
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final yesterday = DateUtils.addDaysToDate(today, -1);
  final tomorrow = DateUtils.addDaysToDate(today, 1);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
  });

  int daily({int? count, String title = 'Ранкова пробіжка'}) => store.addPlan(
    PlanDraft(
      title: title,
      start: today,
      minutes: 450,
      rule: Recurrence(unit: RepeatUnit.day, count: count),
    ),
  );

  int once() =>
      store.addPlan(PlanDraft(title: 'Тренер', start: today, minutes: 510));

  testWidgets('Search for a task and create a note without a day or area', (
    t,
  ) async {
    final id = once();
    final other = daily();
    await t.openNotes(store);
    await t.choose('notes-tasks');
    expect(_key('note-link-save'), findsNothing);
    await t.enterText(_key('note-link-search'), 'ТРЕН');
    await t.pumpAndSettle();
    expect(_key('note-link-task-$other'), findsNothing);
    await t.choose('note-link-task-$id');
    expect(_key('task-notes-filter'), findsNothing);
    expect(_key('task-notes-date'), findsNothing);
    await t.choose('note-create');
    expect(_key(('note-task', _task(id))), findsOneWidget);
    await t.enterText(_key('note-body'), 'Підготувати запитання');
    await t.choose('note-back');
    final note = store.notes().single;
    expect(note.links, NoteLinks(tasks: [_task(id)]));
    await t.choose('task-notes-change');
    await t.choose('note-link-task-$other');
    expect(_key('note-open-${note.id}'), findsNothing);
    await t.choose('task-notes-back');
    expect(_key('note-open-${note.id}'), findsOneWidget);
  });

  testWidgets(
    'Attach the same note to both scopes, cancel and unlink only one',
    (t) async {
      final id = daily();
      final links = NoteLinks(
        areas: ['sport'],
        days: [yesterday],
        tasks: [_task(id, today)],
      );
      final note = store.saveNote(title: 'Маршрут', body: 'Парк', links: links);
      await t.openNotes(store, size: const Size(960, 680));
      await t.choose('notes-tasks');
      await t.choose('note-link-task-$id');
      t.checkCounts(1, 0);
      await t.choose('task-notes-existing');
      expect(_key('note-open-${note.id}'), findsNothing);
      await t.choose('task-notes-back');
      await t.choose('task-notes-all');
      expect(_key('note-open-${note.id}'), findsNothing);
      await t.choose('task-notes-existing');
      await t.enterText(_key('note-search'), 'ПАРК');
      await t.pumpAndSettle();
      await t.choose('note-open-${note.id}');
      t.checkCounts(1, 1);
      expect(store.notes(), hasLength(1));
      expect(store.noteCountsForTasks(today), {id: 1});
      await t.choose('note-menu-${note.id}');
      await t.choose('note-unlink');
      expect(find.textContaining('Окремі прив’язки'), findsOneWidget);
      await t.tap(find.text('Скасувати'));
      await t.pumpAndSettle();
      expect(store.notes().single.links.tasks, hasLength(2));
      await t.unlink(note.id);
      t.checkCounts(1, 0);
      final saved = store.notes().single;
      expect(saved.links, links);
      expect(saved.updatedAt, note.updatedAt);
      expect(saved.body, note.body);
      await t.choose('task-notes-filter');
      expect(_key('note-open-${note.id}'), findsOneWidget);
    },
  );

  testWidgets('Series creation and editor changes use distinct exact links', (
    t,
  ) async {
    final id = daily();
    await t.openNotes(store);
    await t.choose('notes-tasks');
    await t.choose('note-link-task-$id');
    await t.choose('task-notes-all');
    await t.choose('note-create');
    await t.enterText(_key('note-body'), 'Вода');
    await t.choose('note-done');
    expect(store.notes().single.links, NoteLinks(tasks: [_task(id)]));
    await t.choose('note-edit');
    await t.choose(('note-task', _task(id)));
    await t.choose('note-link-once');
    await t.choose('note-link-save');
    await t.choose('note-done');
    expect(store.notes().single.links, NoteLinks(tasks: [_task(id, today)]));
    await t.choose(('note-task', _task(id, today)));
    t.checkCounts(1, 0);
    await t.choose('task-notes-back');
    expect(_key('notes-tasks'), findsOneWidget);
  });

  testWidgets('Returning to a reader reloads links and handles note deletion', (
    t,
  ) async {
    final id = daily();
    final note = store.saveNote(
      title: 'Парк',
      body: '',
      links: NoteLinks(
        areas: ['sport'],
        days: [yesterday],
        tasks: [_task(id), _task(id, today)],
      ),
    );
    await t.openNotes(store);
    await t.choose('note-open-${note.id}');
    await t.choose(('note-task', _task(id, today)));
    await t.unlink(note.id);
    t.checkCounts(0, 1);
    await t.choose('task-notes-back');
    expect(_key(('note-task', _task(id, today))), findsNothing);
    await t.choose('note-edit');
    await t.enterText(_key('note-body'), 'Ще коло');
    await t.choose('note-back');
    expect(
      store.notes().single.links,
      NoteLinks(areas: ['sport'], days: [yesterday], tasks: [_task(id)]),
    );
    await t.choose('note-open-${note.id}');
    await t.choose(('note-task', _task(id)));
    expect(_key('note-open-${note.id}'), findsOneWidget);
    await t.choose('note-menu-${note.id}');
    await t.choose('note-delete');
    await t.choose('note-delete-confirm');
    await t.choose('task-notes-back');
    expect(_key('notes-tasks'), findsOneWidget);
    expect(store.notes(), isEmpty);
  });

  testWidgets('Calendar skips deleted repeats and opens the override title', (
    t,
  ) async {
    final id = daily(count: 3);
    final last = DateUtils.addDaysToDate(today, 2);
    store.removePlan(store.plansBetween(last, last).single, onlyThis: true);
    store.updatePlan(
      store.plansBetween(tomorrow, tomorrow).single,
      PlanDraft(title: 'Вечірня пробіжка', start: tomorrow, minutes: 1200),
      onlyThis: true,
    );
    final note = store.saveNote(
      title: 'Завтра',
      body: '',
      links: NoteLinks(tasks: [_task(id, tomorrow)]),
    );
    await t.openNotes(store);
    await t.choose('notes-tasks');
    await t.choose('note-link-task-$id');
    await t.choose('task-notes-date');
    final picker = t.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    final valid = picker.selectableDayPredicate!;
    expect(valid(yesterday), isFalse);
    expect(valid(today), isTrue);
    expect(valid(tomorrow), isTrue);
    expect(valid(last), isFalse);
    picker.onDateChanged(tomorrow);
    await t.pumpAndSettle();
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    expect(find.text('Вечірня пробіжка'), findsOneWidget);
    expect(_key('note-open-${note.id}'), findsOneWidget);
    await t.choose('task-notes-all');
    expect(find.text('Ранкова пробіжка'), findsOneWidget);
    expect(_key('note-open-${note.id}'), findsNothing);
  });

  testWidgets('An entirely skipped series stays readable and detachable', (
    t,
  ) async {
    final id = daily(count: 2);
    final note = store.saveNote(
      title: 'Архів',
      body: '',
      links: NoteLinks(tasks: [_task(id)]),
    );
    for (final item in store.plansBetween(today, tomorrow)) {
      store.removePlan(item, onlyThis: true);
    }
    await t.openNotes(store);
    await t.choose('note-open-${note.id}');
    await t.choose(('note-task', _task(id)));
    expect(_key('note-create'), findsNothing);
    expect(_key('task-notes-existing'), findsNothing);
    expect(_key('task-notes-date'), findsNothing);
    await t.unlink(note.id);
    await t.choose('task-notes-back');
    expect(store.noteById(note.id)!.links.isEmpty, isTrue);
  });

  testWidgets('A narrow RTL reader switches from task to calendar in place', (
    t,
  ) async {
    store.setLanguage('ar');
    final id = daily(title: 'المشي في الصباح الباكر مع الأصدقاء قبل العمل');
    final note = store.saveNote(
      title: 'فكرة',
      body: '',
      links: NoteLinks(days: [today], tasks: [_task(id, today)]),
    );
    await t.openNotes(store, size: const Size(320, 568));
    await t.choose('notes-tasks');
    await t.choose('note-link-task-$id');
    await t.drag(
      find.descendant(
        of: _key('task-notes-page'),
        matching: find.byType(CustomScrollView),
      ),
      const Offset(0, -260),
    );
    await t.pumpAndSettle();
    await t.choose('note-open-${note.id}');
    await t.choose(('note-day', today));
    expect(_key('day-notes-page'), findsOneWidget);
    await t.choose('day-notes-back');
    expect(_key('notes-tasks'), findsOneWidget);
  });
}
