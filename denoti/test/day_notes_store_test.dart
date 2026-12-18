import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final leapDay = DateTime(2028, 2, 29);
  final march = DateTime(2028, 3);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  test('Date filters return whole notes and only count explicit links', () {
    expect(store.lastNoteDay, isNull);
    final plan = store.addPlan(
      PlanDraft(
        title: 'Розминка',
        start: leapDay,
        minutes: 480,
        weekdays: {leapDay.weekday, march.weekday},
      ),
    );
    final occurrence = (planId: plan, day: leapDay);
    final linked = store.saveNote(
      title: 'Пробіжка',
      body: 'Довгий маршрут',
      links: NoteLinks(
        days: [leapDay, DateTime.utc(2028, 2, 29, 23), march],
        areas: ['sport'],
        tasks: [occurrence],
      ),
    );
    store.setNotePinned(linked.id, true);
    final other = store.saveNote(
      title: 'План',
      body: '',
      links: NoteLinks(days: [leapDay]),
    );
    store.saveNote(
      title: 'Інший маршрут',
      body: '',
      links: NoteLinks(tasks: [occurrence]),
    );
    final results = store.notes(day: DateTime(2028, 2, 29, 21, 15));
    expect(results.map((note) => note.id), [linked.id, other.id]);
    expect(results.first.links, linked.links);
    expect(store.notes(day: leapDay, query: 'МАРШРУТ').single.id, linked.id);
    expect(store.notes(day: march, query: 'план'), isEmpty);
    expect(store.notes(day: DateTime(2028, 2, 28)), isEmpty);
    expect(store.noteCountsBetween(leapDay, march), {leapDay: 2, march: 1});
    expect(store.noteCountsBetween(march, march), {march: 1});
    expect(store.noteCountsBetween(march, leapDay), isEmpty);
    expect(store.lastNoteDay, march);
    expect(store.hasEntriesThrough(march), isFalse);
    store.deleteNote(linked.id);
    expect(store.noteCountsBetween(leapDay, march), {leapDay: 1});
    expect(store.lastNoteDay, leapDay);
    store.deleteNote(other.id);
    expect(store.lastNoteDay, isNull);
  });

  test('Changing a day preserves other links, content, drafts and ratings', () {
    const entry = (mood: 4, note: 'Щоденник');
    const draft = DaySnapshot(entry: (mood: 3, note: 'Чернетка'));
    store
      ..save(leapDay, entry)
      ..writeDraft(march, draft);
    final plan = store.addPlan(
      PlanDraft(title: 'Читання', start: leapDay, minutes: 510),
    );
    final note = store.saveNote(
      title: 'Книжка',
      body: 'Розділ 1',
      links: NoteLinks(
        days: [march],
        areas: ['work'],
        tasks: [(planId: plan, day: null)],
      ),
    );
    store
      ..setNotePinned(note.id, true)
      ..setNoteDay(note.id, DateTime.utc(2028, 2, 29, 23, 59), linked: true);
    expect(store.notes(day: leapDay).single.links.days, [march, leapDay]);
    store.setNoteDay(note.id, leapDay, linked: false);
    expect(store.notes(day: leapDay), isEmpty);
    final result = store.notes(day: march).single;
    expect(result.links, note.links);
    expect(result.title, note.title);
    expect(result.body, note.body);
    expect(result.updatedAt, note.updatedAt);
    expect(result.pinned, isTrue);
    expect(store.readBetween(leapDay, march), {leapDay: entry});
    expect(store.readDraft(march)!.sameAs(draft), isTrue);
  });

  test('Only committed changes notify day and calendar listeners', () {
    final counts = <int>[];
    store.noteDaysRevision.addListener(
      () => counts.add(store.noteCountsBetween(march, march)[march] ?? 0),
    );
    final note = store.saveNote(title: 'А', body: '', links: const NoteLinks());
    store
      ..setNoteDay(note.id, march, linked: true)
      ..setNoteDay(note.id, march, linked: true)
      ..setNotePinned(note.id, true)
      ..setNotePinned(note.id, true);
    store.saveNote(
      id: note.id,
      title: 'А',
      body: 'Оновлено',
      links: NoteLinks(days: [march]),
    );
    expect(counts, [1]);
    expect(
      () => store.saveNote(
        id: note.id,
        title: 'Б',
        body: '',
        links: NoteLinks(days: [leapDay], areas: ['cycle']),
      ),
      throwsArgumentError,
    );
    expect(store.notes(day: march).single.title, 'А');
    expect(counts, [1]);
    store
      ..setNoteDay(note.id, march, linked: false)
      ..setNoteDay(note.id, march, linked: false)
      ..saveNote(
        id: note.id,
        title: 'В',
        body: '',
        links: NoteLinks(days: [march]),
      )
      ..deleteNote(note.id)
      ..deleteNote(note.id);
    expect(
      () => store.setNoteDay(note.id, march, linked: true),
      throwsStateError,
    );
    expect(counts, [1, 0, 1, 0]);
    expect(store.noteDaysRevision.value, counts.length);
  });
}
