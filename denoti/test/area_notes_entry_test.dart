import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/notes_page.dart' show AreaNotesButton, DayNotesButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _control(String id) => find.byKey(ValueKey(id));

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

  Future<void> choose(String id) async {
    final target = _control(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: id);
    await tap(target);
    await pumpAndSettle();
  }

  void expectCount(String id, int count) {
    expect(
      find.descendant(
        of: _control('area-notes-count-$id'),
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

  testWidgets(
    'My Day keeps the selected day notes and tasks without area links',
    (t) async {
      final other = add('sport', today);
      final selected = add('sport', yesterday);
      final work = add('work', yesterday);
      final task = store.addPlan(
        PlanDraft(
          title: 'Ранкова розминка на 10 хвилин',
          areaId: 'sport',
          start: yesterday,
          minutes: 450,
        ),
      );
      await t.launch(store, size: const Size(940, 680));
      await t.choose('day-1');
      expect(find.byType(AreaNotesButton), findsNothing);
      expect(_control('area-sport-note'), findsOneWidget);
      expect(_control('area-task-$task'), findsOneWidget);
      expect(t.widget<DayNotesButton>(find.byType(DayNotesButton)).count, 2);
      final iso = yesterday.toIso8601String().split('T').first;
      await t.choose('day-notes-$iso');
      expect(_control('note-open-${selected.id}'), findsOneWidget);
      expect(_control('note-open-${work.id}'), findsOneWidget);
      expect(_control('note-open-${other.id}'), findsNothing);
      await t.choose('day-notes-back');
      expect(store.readDraft(yesterday), isNull);
      expect(store.noteCountsByArea()['sport'], 2);
    },
  );

  testWidgets(
    'Cancelling an expanded edit preserves the original and linked notes',
    (t) async {
      store.saveDay(
        today,
        (mood: null, note: ''),
        const {
          'work': AreaEntry(scale: AreaScale.faces, note: 'Початковий текст'),
        },
      );
      final linked = add('work', today);
      await t.launch(store, size: const Size(320, 568));
      await t.choose('area-work-expand');
      await t.enterText(_control('area-work-full-note'), 'Розклад на тиждень');
      await t.pumpAndSettle();
      expect(find.byType(AreaNotesButton, skipOffstage: false), findsNothing);
      await t.choose('area-work-cancel');
      expect(find.text('Початковий текст'), findsOneWidget);
      expect(store.readDraft(today), isNull);
      expect(store.notes(areaId: 'work').single.id, linked.id);
      expect(store.noteCountsByArea()['work'], 2);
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
      t.expectCount('books', 2);
      await t.choose('area-notes-books');
      expect(_control('note-open-${linked.id}'), findsOneWidget);
      await t.choose('area-notes-back');
      expect(_control('archive-day'), findsOneWidget);
      add('books', today);
      await t.pumpAndSettle();
      t.expectCount('books', 3);
      expect(
        store.readAreasBetween(day, day)[day]!['books']!.note,
        'Перший розділ',
      );
      await t.choose('archive-close');
      await t.choose('tab-0');
      expect(_control('area-notes-books'), findsNothing);
      expect(store.noteCountsByArea()['books'], 3);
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

  testWidgets(
    'My Day keeps inline notes and trackers without area navigation',
    (t) async {
      store
        ..restoreArea('sleep')
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true));
      await t.launch(store);
      expect(_control('cycle-card'), findsOneWidget);
      expect(_control('counter-history'), findsOneWidget);
      expect(find.byType(AreaNotesButton), findsNothing);
      expect(find.byType(DayNotesButton), findsOneWidget);
      for (final id in ['sport', 'love', 'work', 'sleep']) {
        expect(_control('area-$id-note'), findsOneWidget);
      }
    },
    variant: TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );
}
