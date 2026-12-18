import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _item(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> openPlans(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-1');
  }

  Future<void> choose(String id) async {
    final target = _item(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: id);
    await tap(target);
    await pumpAndSettle();
  }

  void expectCount(int id, int count) {
    final badge = _item('task-notes-count-$id');
    if (count == 0) {
      expect(badge, findsNothing);
    } else {
      expect(widget<Text>(badge).data, '$count');
    }
  }

  Future<void> createNote(String body) async {
    await choose('note-create');
    await enterText(_item('note-body'), body);
    await choose('note-back');
    await choose('task-notes-back');
  }
}

void main() {
  late JournalStore store;
  final today = DateUtils.dateOnly(DateTime.now());
  DateTime day(int offset) => DateUtils.addDaysToDate(today, offset);

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
  });

  int daily() => store.addPlan(
    PlanDraft(
      title: 'Читати',
      start: day(-1),
      minutes: 1200,
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
    ),
  );

  JournalNote add(int id, List<DateTime?> dates) => store.saveNote(
    title: 'Ідея',
    body: '',
    links: NoteLinks(tasks: [for (final d in dates) (planId: id, day: d)]),
  );

  testWidgets('A saved one-off task opens notes without repeat controls', (
    t,
  ) async {
    await t.openPlans(store, size: const Size(320, 568));
    await t.choose('plan-add');
    await t.enterText(_item('plan-title'), 'Забрати посилку');
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.note_alt_outlined).hitTestable(), findsNothing);
    await t.choose('plan-save');
    final id = store.plansBetween(today, today).single.id;
    t.expectCount(id, 0);
    await t.choose('task-notes-$id');
    expect(_item('task-notes-page'), findsOneWidget);
    expect(_item('task-notes-filter'), findsNothing);
    expect(_item('task-notes-all'), findsNothing);
    await t.createNote('Номер накладної');
    t.expectCount(id, 1);
    final note = store.notes().single;
    expect(note.links.tasks, [(planId: id, day: null)]);
    expect(note.links.days, isEmpty);
    expect(store.plansBetween(today, today).single.done, isFalse);
  });

  testWidgets('The row counts unique notes and opens just this occurrence', (
    t,
  ) async {
    final id = daily();
    final occurrence = add(id, [today]);
    final series = add(id, [null]);
    final shared = add(id, [null, today]);
    final other = add(id, [day(1)]);
    await t.openPlans(store, size: const Size(940, 820));
    t.expectCount(id, 3);
    final button = _item('task-notes-$id');
    expect(t.getSize(button).shortestSide, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Нотатки задачі · Читати · 3'), findsOneWidget);
    await t.choose('task-notes-$id');
    expect(_item('task-notes-page'), findsOneWidget);
    expect(_item('note-open-${occurrence.id}'), findsOneWidget);
    expect(_item('note-open-${shared.id}'), findsOneWidget);
    expect(_item('note-open-${series.id}'), findsNothing);
    expect(_item('note-open-${other.id}'), findsNothing);
    await t.choose('task-notes-all');
    expect(_item('note-open-${occurrence.id}'), findsNothing);
    expect(_item('note-open-${shared.id}'), findsOneWidget);
    expect(_item('note-open-${series.id}'), findsOneWidget);
    expect(_item('note-open-${other.id}'), findsNothing);
    await t.choose('task-notes-back');
    expect(store.plansBetween(today, today).single.done, isFalse);
  });

  testWidgets('Badges follow the selected week, date and task-link changes', (
    t,
  ) async {
    final id = daily();
    add(id, [today]);
    final series = add(id, [null]);
    await t.openPlans(store);
    t.expectCount(id, 2);
    final adjacent = day(today.weekday == DateTime.sunday ? -1 : 1);
    await t.choose('plan-day-${adjacent.toIso8601String().substring(0, 10)}');
    t.expectCount(id, 1);
    store.deleteNote(series.id);
    await t.pumpAndSettle();
    t.expectCount(id, 0);
    await t.choose('plans-reminders');
    add(id, [adjacent]);
    await t.choose('plans-tasks');
    t.expectCount(id, 1);
    await t.choose('plan-next-week');
    t.expectCount(id, 0);
    await t.choose('plan-today');
    t.expectCount(id, 1);
  });

  testWidgets('Completed task menu creates a note for the selected repeat', (
    t,
  ) async {
    final id = daily();
    await t.openPlans(store, size: const Size(320, 568));
    await t.choose('plan-next-week');
    await t.choose('plan-toggle-$id');
    await t.choose('plan-open-$id');
    await t.choose('plan-action-notes');
    expect(_item('task-notes-filter'), findsOneWidget);
    await t.createNote('Що вдалося');
    t.expectCount(id, 1);
    expect(store.notes().single.links.tasks, [(planId: id, day: day(7))]);
    expect(store.plansBetween(day(7), day(7)).single.done, isTrue);
    await t.choose('plan-today');
    t.expectCount(id, 0);
  });

  testWidgets('Narrow RTL rows keep a readable full count in the tooltip', (
    t,
  ) async {
    store.setLanguage('ar');
    final id = daily();
    for (var i = 0; i < 100; i++) {
      add(id, [null]);
    }
    t.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.openPlans(store, size: const Size(320, 568));
    final button = _item('task-notes-$id');
    final number = MaterialLocalizations.of(t.element(button)).formatDecimal;
    expect(t.widget<IconButton>(button).tooltip, contains(number(100)));
    final counter = _item('task-notes-count-$id');
    expect(t.widget<Text>(counter).data, '${number(99)}+');
    expect(t.getRect(button).contains(t.getCenter(counter)), isTrue);
    expect(
      t.getCenter(button).dx,
      lessThan(t.getCenter(_item('plan-open-$id')).dx),
    );
  });
}
