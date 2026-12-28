import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final item = _key(id);
    expect(item, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    await tap(item);
    await pumpAndSettle();
  }

  Future<void> openCalendar(JournalStore store) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(320, 568);
    addTearDown(view.reset);
    await pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: Scaffold(
          body: StatsPage(
            active: true,
            store: store,
            today: DateTime(2026, 12, 17),
            revision: 0,
            showCalendar: true,
            onEdit: (_) => fail('Notes must not start a journal edit'),
            onViewChanged: (_) => fail('Unexpected switch to overview'),
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }
}

void main() {
  final today = DateTime(2026, 12, 17);
  final archived = DateTime(2026, 11, 30);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
  });

  JournalNote create(DateTime day) => store.saveNote(
    title: 'Плани',
    body: 'Пробіжка',
    links: NoteLinks(days: [day]),
  );

  testWidgets('First calendar note does not publish a draft or rate the day', (
    t,
  ) async {
    const draft = DaySnapshot(entry: (mood: 4, note: 'Чернетка'));
    store.writeDraft(today, draft);
    await t.openCalendar(store);
    expect(_key('calendar-first'), findsOneWidget);
    await t.choose('calendar-pick-date');
    await t.tap(find.text('Готово'));
    await t.pumpAndSettle();
    await t.choose('day-notes-2026-12-17');
    await t.choose('note-create');
    await t.enterText(_key('note-body'), 'Мій маршрут');
    await t.choose('note-back');
    await t.choose('day-notes-back');
    expect(store.notes(day: today).single.body, 'Мій маршрут');
    expect(_key('calendar-note-2026-12-17'), findsOneWidget);
    expect(_key('calendar-mark-2026-12-17'), findsNothing);
    expect(_key('calendar-empty-action'), findsOneWidget);
    expect(store.hasEntriesThrough(today), isFalse);
    expect(store.readDraft(today)!.sameAs(draft), isTrue);
  });

  testWidgets(
    'An explicit note alone opens the calendar, even in another month',
    (t) async {
      final note = create(archived);
      await t.openCalendar(store);
      await t.choose('calendar-previous');
      expect(_key('calendar-note-2026-11-30'), findsOneWidget);
      expect(_key('calendar-mark-2026-11-30'), findsNothing);
      expect(_key('calendar-empty-action'), findsOneWidget);
      await t.choose('day-notes-2026-11-30');
      expect(_key('note-open-${note.id}'), findsOneWidget);
      await t.choose('day-notes-back');
      store.setNoteDay(note.id, archived, linked: false);
      await t.pumpAndSettle();
      expect(_key('calendar-note-2026-11-30'), findsNothing);
      expect(_key('calendar-month-empty'), findsOneWidget);
      expect(_key('day-notes-2026-11-30'), findsOneWidget);
      expect(store.noteById(note.id)!.body, 'Пробіжка');
    },
  );

  testWidgets('Archive notes survive filters without replacing journal marks', (
    t,
  ) async {
    store.save(archived, (mood: 3, note: 'Запис'));
    final note = create(archived);
    create(archived);
    await t.openCalendar(store);
    await t.choose('calendar-previous');
    await t.choose('calendar-mode-scores');
    expect(_key('calendar-mark-2026-11-30'), findsOneWidget);
    expect(_key('calendar-note-2026-11-30'), findsOneWidget);
    expect(
      find.descendant(
        of: _key('day-notes-count-2026-11-30'),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    await t.choose('calendar-filter');
    await t.choose('calendar-filter-work');
    expect(_key('calendar-no-matches'), findsOneWidget);
    expect(_key('calendar-mark-2026-11-30'), findsNothing);
    expect(_key('calendar-note-2026-11-30'), findsOneWidget);
    await t.choose('calendar-empty-action');
    await t.choose('calendar-details');
    expect(_key('archive-edit'), findsNothing);
    await t.choose('day-notes-2026-11-30');
    await t.choose('note-open-${note.id}');
    await t.choose('note-back');
    await t.choose('day-notes-back');
    expect(_key('archive-day'), findsOneWidget);
    await t.choose('archive-close');
    expect(_key('calendar-note-2026-11-30'), findsOneWidget);
    expect(_key('calendar-mark-2026-11-30'), findsOneWidget);
  });

  testWidgets(
    'Future notes work across years without revealing future entries',
    (t) async {
      final nextYear = DateTime(2027, 1, 2);
      store.save(nextYear, (mood: 3, note: 'Майбутній запис'));
      final note = create(nextYear);
      await t.openCalendar(store);
      await t.choose('calendar-next');
      await t.choose('calendar-day-2027-01-02');
      expect(_key('calendar-note-2027-01-02'), findsOneWidget);
      expect(_key('calendar-mark-2027-01-02'), findsNothing);
      expect(_key('calendar-edit'), findsNothing);
      expect(find.text('Майбутній запис'), findsNothing);
      await t.choose('day-notes-2027-01-02');
      expect(find.text('Майбутній запис'), findsNothing);
      expect(_key('note-open-${note.id}'), findsOneWidget);
      await t.choose('day-notes-back');
      await t.choose('calendar-today');
      expect(_key('day-notes-2026-12-17'), findsOneWidget);
    },
  );

  testWidgets(
    'Calendar uses its own date cutoff for both markers and the opened list',
    (t) async {
      final tomorrow = DateTime(2026, 12, 18);
      store.save(tomorrow, (mood: 3, note: 'Прихований запис'));
      final linked = create(tomorrow);
      await t.openCalendar(store);
      await t.choose('calendar-day-2026-12-18');
      expect(
        find.descendant(
          of: _key('day-notes-count-2026-12-18'),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      await t.choose('day-notes-2026-12-18');
      expect(_key('note-open-${linked.id}'), findsOneWidget);
      expect(find.text('Прихований запис'), findsNothing);
    },
  );
}
