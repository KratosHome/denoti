import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  final monday = DateTime(2026, 12, 14);
  final tuesday = DateTime(2026, 12, 15);

  JournalStore open([Directory? dir]) {
    final store = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  test('Only explicit links match an area, date and text intersection', () {
    final store = open();
    final task = store.addPlan(
      PlanDraft(
        title: 'Тренування',
        start: monday,
        minutes: 540,
        weekdays: {1, 2},
        areaId: 'sport',
      ),
    );
    final occurrence = (planId: task, day: monday);
    final linked = store.saveNote(
      title: 'Моя вправа',
      body: 'Пробіжка',
      links: NoteLinks(
        areas: ['sport', 'work', 'sport'],
        days: [monday, tuesday],
        tasks: [occurrence, (planId: task, day: null)],
      ),
    );
    store.setNotePinned(linked.id, true);
    final other = store.saveNote(
      title: 'Інша пробіжка',
      body: '',
      links: NoteLinks(areas: ['sport'], tasks: [occurrence]),
    );
    store.saveNote(
      title: 'Пробіжка',
      body: '',
      links: NoteLinks(days: [monday], tasks: [occurrence]),
    );
    expect(store.noteCountsByArea(), {'sport': 2, 'work': 1});
    expect(store.noteAreaSummary('sport', monday), (
      active: true,
      forDay: 1,
      total: 2,
    ));
    expect(store.noteAreaSummary('love', monday), (
      active: true,
      forDay: 0,
      total: 0,
    ));
    expect(store.notes(areaId: 'sport').map((n) => n.id), [
      linked.id,
      other.id,
    ]);
    final match = store
        .notes(
          areaId: 'sport',
          day: DateTime.utc(2026, 12, 14, 23),
          query: ' ПРОБІЖКА ',
        )
        .single;
    expect(match.id, linked.id);
    expect(match.links, linked.links);
    expect(store.notes(areaId: 'sport', day: monday, query: 'Інша'), isEmpty);
    expect(store.notes(areaId: 'cycle'), isEmpty);
    expect(store.notes(areaId: "sport' OR 1=1 --"), isEmpty);
    expect(store.readBetween(monday, tuesday), isEmpty);
    expect(store.readAreasBetween(monday, tuesday), isEmpty);
  });

  test('Dated attachment adds only missing links and unlink keeps dates', () {
    final store = open();
    const draft = DaySnapshot(entry: (mood: 3, note: 'Чернетка'));
    store.writeDraft(tuesday, draft);
    final task = store.addPlan(
      PlanDraft(title: 'Зустріч', start: monday, minutes: 600),
    );
    final note = store.saveNote(
      title: 'Заголовок',
      body: 'Текст',
      links: NoteLinks(tasks: [(planId: task, day: null)]),
    );
    store.setNotePinned(note.id, true);
    final observed = <NoteLinks>[];
    void readLinks() => observed.add(store.noteById(note.id)!.links);
    store.noteDaysRevision.addListener(readLinks);
    store.noteAreasRevision.addListener(readLinks);
    store.setNoteArea(note.id, 'sport', linked: true, day: monday);
    expect(observed, hasLength(2));
    expect(observed.first, observed.last);
    expect(observed.first.areas, ['sport']);
    expect(observed.first.days, [monday]);
    store
      ..setNoteArea(note.id, 'sport', linked: true, day: monday)
      ..setNoteArea(note.id, 'sport', linked: true, day: tuesday)
      ..setNoteArea(note.id, 'work', linked: true, day: tuesday)
      ..setNoteArea(note.id, 'work', linked: true)
      ..setNoteArea(note.id, 'sport', linked: false, day: tuesday)
      ..setNoteArea(note.id, 'sport', linked: false);
    expect(observed, hasLength(5));
    expect(store.noteAreasRevision.value, 3);
    expect(store.noteDaysRevision.value, 2);
    final result = store.notes(areaId: 'work', day: tuesday).single;
    expect(result.id, note.id);
    expect(result.title, note.title);
    expect(result.body, note.body);
    expect(result.pinned, isTrue);
    expect(result.updatedAt, note.updatedAt);
    expect(result.links.areas, ['work']);
    expect(result.links.days, [monday, tuesday]);
    expect(result.links.tasks, note.links.tasks);
    expect(store.readDraft(tuesday)!.sameAs(draft), isTrue);
  });

  test(
    'Archived and hidden links survive until detached, private IDs cannot link',
    () {
      final store = open()
        ..setTrackerSettings(const TrackerSettings(cycle: true, counter: true));
      final note = store.saveNote(
        title: 'План',
        body: '',
        links: const NoteLinks(areas: ['sport', 'work']),
      );
      final other = store.saveNote(
        title: 'Ідея',
        body: '',
        links: const NoteLinks(),
      );
      final work = store.listAreas().singleWhere((area) => area.id == 'work');
      store
        ..putArea(work.copyWith(visible: false))
        ..removeArea('sport')
        ..removeArea('sport');
      expect(store.noteAreasRevision.value, 2);
      expect(store.notes(areaId: 'sport').single.links, note.links);
      expect(store.noteCountsByArea(), {'sport': 1, 'work': 1});
      expect(store.noteAreaSummary('sport', monday), (
        active: false,
        forDay: 0,
        total: 1,
      ));
      expect(store.noteAreaSummary('work', monday).active, isFalse);
      expect(store.noteAreaSummary('cycle', monday).active, isFalse);
      for (final area in [
        'cycle',
        'counter',
        'unknown',
        'work',
        'sport',
        'sleep',
      ]) {
        expect(
          () => store.setNoteArea(other.id, area, linked: true, day: monday),
          throwsArgumentError,
        );
      }
      expect(store.noteById(other.id)!.links.isEmpty, isTrue);
      expect(store.noteDaysRevision.value, 0);
      store
        ..setNoteArea(note.id, 'sport', linked: true)
        ..restoreArea('sport')
        ..setNoteArea(note.id, 'work', linked: false)
        ..removeArea('sport')
        ..setNoteArea(note.id, 'sport', linked: false)
        ..restoreArea('sport');
      expect(store.noteById(note.id)!.links.isEmpty, isTrue);
      expect(store.noteCountsByArea(), isEmpty);
      expect(store.noteAreasRevision.value, 6);
    },
  );

  test('Text, order, pins and unrelated links do not affect area counts', () {
    final store = open();
    final snapshots = <Map<String, int>>[];
    store.noteAreasRevision.addListener(
      () => snapshots.add(store.noteCountsByArea()),
    );
    final item = store.saveNote(title: 'A', body: '', links: const NoteLinks());
    store
      ..setNoteDay(item.id, monday, linked: true)
      ..deleteNote(item.id)
      ..removeArea('work')
      ..restoreArea('work');
    expect(snapshots, isEmpty);
    final note = store.saveNote(
      title: 'B',
      body: '',
      links: const NoteLinks(areas: ['sport', 'work']),
    );
    store
      ..setNotePinned(note.id, true)
      ..saveNote(
        id: note.id,
        title: 'C',
        body: '',
        links: const NoteLinks(areas: ['work', 'sport']),
      )
      ..saveNote(
        id: note.id,
        title: 'D',
        body: '',
        links: const NoteLinks(areas: ['work', 'love']),
      )
      ..deleteNote(note.id)
      ..deleteNote(note.id);
    expect(
      () => store.setNoteArea(note.id, 'sport', linked: true, day: monday),
      throwsStateError,
    );
    expect(snapshots, [
      {'sport': 1, 'work': 1},
      {'work': 1, 'love': 1},
      <String, int>{},
    ]);
  });

  test(
    'A failed day insert rolls back the area link and both notifications',
    () {
      final dir = Directory.systemTemp.createTempSync('denoti_area_notes_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = open(dir);
      final note = store.saveNote(
        title: 'A',
        body: '',
        links: const NoteLinks(),
      );
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      db.execute(
        "CREATE TRIGGER reject_day BEFORE INSERT ON note_days BEGIN SELECT RAISE(ABORT, 'write failed'); END",
      );
      expect(
        () => store.setNoteArea(note.id, 'work', linked: true, day: monday),
        throwsA(isA<SqliteException>()),
      );
      expect(store.noteById(note.id)!.links.isEmpty, isTrue);
      expect(store.noteAreasRevision.value, 0);
      expect(store.noteDaysRevision.value, 0);
      db.execute('DROP TRIGGER reject_day');
      store.setNoteArea(note.id, 'work', linked: true, day: monday);
      expect(store.notes(areaId: 'work', day: monday).single.id, note.id);
    },
  );
}
