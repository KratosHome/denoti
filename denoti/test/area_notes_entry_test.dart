import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _control(String id, {bool inSheet = false}) {
  final target = find.byKey(ValueKey(id));
  if (!inSheet) return target;
  return find.descendant(of: find.byType(BottomSheet), matching: target);
}

extension on WidgetTester {
  Future<void> launch(
    JournalStore store, {
    Size size = const Size(390, 844),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }

  Future<void> choose(String id, {bool inSheet = false}) async {
    final target = _control(id, inSheet: inSheet);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: id);
    await tap(target);
    await pumpAndSettle();
  }

  void expectCount(String id, int count, {bool inSheet = false}) {
    expect(
      find.descendant(
        of: _control('area-notes-count-$id', inSheet: inSheet),
        matching: find.text('$count'),
      ),
      findsOneWidget,
    );
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  final yesterday = DateUtils.addDaysToDate(today, -1);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
  });

  JournalNote add(String area, DateTime day) => store.saveNote(
    title: 'Ідея',
    body: '',
    links: NoteLinks(areas: [area], days: [day]),
  );

  testWidgets('Day card counts all area notes but opens the selected day', (
    t,
  ) async {
    final other = add('sport', today);
    final selected = add('sport', yesterday);
    final work = add('work', yesterday);
    await t.launch(store, size: const Size(940, 680));
    await t.choose('day-1');
    t.expectCount('sport', 2);
    t.expectCount('work', 1);
    await t.choose('area-notes-sport');
    expect(_control('area-notes-page'), findsOneWidget);
    expect(_control('note-open-${selected.id}'), findsOneWidget);
    expect(_control('note-open-${other.id}'), findsNothing);
    expect(_control('note-open-${work.id}'), findsNothing);
    await t.choose('area-notes-all');
    expect(_control('note-open-${other.id}'), findsOneWidget);
    expect(_control('note-open-${work.id}'), findsNothing);
    await t.choose('area-notes-back');
    store.setNoteArea(selected.id, 'sport', linked: false);
    await t.pumpAndSettle();
    t.expectCount('sport', 1);
    t.expectCount('work', 1);
    expect(store.readDraft(yesterday), isNull);
    expect(store.hasEntriesThrough(today), isFalse);
  });

  testWidgets(
    'Expanded editor retains unapplied text while creating an area note',
    (t) async {
      await t.launch(store, size: const Size(320, 568));
      await t.choose('area-work-expand');
      const draft = 'Розклад на тиждень';
      await t.enterText(_control('area-work-full-note'), draft);
      await t.pumpAndSettle();
      await t.choose('area-notes-work', inSheet: true);
      await t.choose('note-create');
      await t.enterText(_control('note-body'), 'Нова ідея');
      await t.choose('note-back');
      await t.choose('area-notes-back');
      expect(find.text(draft), findsOneWidget);
      t.expectCount('work', 1, inSheet: true);
      expect(store.readDraft(today), isNull);
      expect(store.hasEntriesThrough(today), isFalse);
      expect(store.notes(areaId: 'work', day: today).single.body, 'Нова ідея');
      await t.choose('area-work-apply');
      expect(store.readAreasBetween(today, today)[today]?['work']?.note, draft);
      expect(store.readDraft(today), isNull);
      t.expectCount('work', 1);
    },
  );

  testWidgets(
    'Archived day opens the correct custom area and refreshes its count',
    (t) async {
      final day = DateTime(today.year, today.month, 0);
      store
        ..putArea(
          const Area(id: 'books', scale: AreaScale.points, name: 'Читання'),
        )
        ..saveDay(
          day,
          (mood: 3, note: ''),
          const {
            'books': AreaEntry(scale: AreaScale.points, note: 'Перший розділ'),
          },
        );
      final linked = add('books', day);
      await t.launch(store);
      await t.choose('tab-3');
      await t.choose('stats-calendar');
      await t.choose('calendar-previous');
      await t.choose('calendar-details');
      t.expectCount('books', 1);
      await t.choose('area-notes-books');
      expect(_control('note-open-${linked.id}'), findsOneWidget);
      await t.choose('area-notes-back');
      expect(_control('archive-day'), findsOneWidget);
      add('books', today);
      await t.pumpAndSettle();
      t.expectCount('books', 2);
      expect(
        store.readAreasBetween(day, day)[day]!['books']!.note,
        'Перший розділ',
      );
      await t.choose('archive-close');
      await t.choose('tab-0');
      t.expectCount('books', 2);
    },
  );

  testWidgets('Removed areas keep their history without offering new links', (
    t,
  ) async {
    store.saveDay(
      today,
      (mood: null, note: ''),
      const {'sport': AreaEntry(scale: AreaScale.faces, note: 'Прогулянка')},
    );
    final note = add('sport', today);
    store.removeArea('sport');
    await t.launch(store);
    expect(_control('area-notes-sport'), findsNothing);
    await t.choose('tab-3');
    await t.choose('stats-calendar');
    await t.choose('calendar-details');
    await t.choose('area-notes-sport');
    expect(_control('note-open-${note.id}'), findsOneWidget);
    expect(_control('note-create'), findsNothing);
    expect(_control('area-notes-existing'), findsNothing);
  });

  testWidgets('Only visible public areas offer note navigation on My Day', (
    t,
  ) async {
    store.setTrackerSettings(const TrackerSettings(counter: true, cycle: true));
    await t.launch(store);
    expect(_control('cycle-card'), findsOneWidget);
    expect(_control('area-notes-cycle'), findsNothing);
    expect(_control('area-notes-sleep'), findsNothing);
    expect(_control('area-notes-love'), findsOneWidget);
    expect(
      t.getBottomLeft(_control('area-notes-love')).dy,
      lessThan(t.getTopLeft(_control('counter-history')).dy),
    );
    expect(_control('area-notes-sport'), findsOneWidget);
    expect(_control('area-notes-work'), findsOneWidget);
  });
}
