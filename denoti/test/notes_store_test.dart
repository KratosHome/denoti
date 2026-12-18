import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final monday = DateTime(2026, 12, 14);
  final tuesday = DateTime(2026, 12, 15);
  final wednesday = DateTime(2026, 12, 16);
  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_notes_');
    path = '${dir.path}/denoti.sqlite';
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  JournalStore open() {
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  PlanDraft task(
    DateTime date, {
    String name = 'Тренування',
    Set<int> days = const {},
  }) => PlanDraft(title: name, start: date, minutes: 540, weekdays: days);

  test(
    'v14 upgrade leaves days, attachments, private entries and drafts intact',
    () {
      const entry = (mood: 4, note: 'Щоденник');
      const draft = DaySnapshot(entry: (mood: null, note: 'Моя чернетка'));
      const sport = AreaEntry(scale: AreaScale.faces, note: 'Прогулянка');
      const tracking = TrackDay(count: 3);
      final buffer = Uint8List.fromList([1, 2, 3]);
      final media = DayAttachment.create(AttachmentKind.ink, buffer);
      JournalStore.open(dir)
        ..setProtectionRequired(true)
        ..addPlan(task(tuesday))
        ..saveDay(
          monday,
          entry,
          {'sport': sport},
          tracking: tracking,
          attachments: [media],
        )
        ..writeDraft(tuesday, draft)
        ..close();
      final db = sqlite3.open(path);
      restoreV14Fixture(db);
      db.close();

      final store = open();
      expect(store.notes(), isEmpty);
      store.saveNote(
        title: '',
        body: 'Окремий запис',
        links: NoteLinks(days: [tuesday], areas: ['sport']),
      );
      expect(store.readBetween(monday, wednesday), {monday: entry});
      expect(store.readAreasBetween(monday, wednesday), {
        monday: {'sport': sport},
      });
      expect(store.readTracking(monday, wednesday), {monday: tracking});
      expect(store.readDraft(tuesday)!.sameAs(draft), isTrue);
      expect(
        store.attachmentBytes(
          store.readAttachments(monday, monday)[monday]!.single,
        ),
        buffer,
      );
      expect(
        store.plansBetween(monday, wednesday).single.plan.title,
        'Тренування',
      );
      expect(store.requiresProtection, isTrue);
      final check = sqlite3.open(path);
      addTearDown(check.close);
      expect(check.userVersion, 16);
      expect(check.select('PRAGMA foreign_key_check'), isEmpty);
    },
  );

  test('A failed upgrade rolls back every notes table', () {
    JournalStore.open(dir)
      ..save(monday, (mood: null, note: 'Старий запис'))
      ..close();
    final db = sqlite3.open(path);
    addTearDown(db.close);
    restoreV14Fixture(db);
    db.execute('CREATE TABLE note_tasks(dummy INTEGER)');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(db.userVersion, 14);
    expect(
      db.select(
        "SELECT name FROM sqlite_master WHERE name IN ('notes','note_days','note_areas')",
      ),
      isEmpty,
    );
    expect(
      db.select('SELECT note FROM entries').single['note'],
      'Старий запис',
    );
  });

  test(
    'Markdown, links and case-insensitive literal search survive restart',
    () {
      final db = JournalStore.open(dir);
      final planId = db.addPlan(task(monday, days: {1, 3}));
      final link = (planId: planId, day: wednesday);
      final series = (planId: planId, day: null);
      const body = '\n\r\n   Мої ідеї  \r\n- [ ] Знижка 50%\n  _text_  \n';
      final note = db.saveNote(
        title: '  ',
        body: body,
        links: NoteLinks(
          days: [monday, DateTime(2026, 12, 14, 23, 59), wednesday],
          areas: ['sport', 'sport', 'work'],
          tasks: [
            series,
            series,
            link,
            (planId: planId, day: DateTime.utc(2026, 12, 16, 11)),
          ],
        ),
      );
      db.saveNote(title: 'ВИХІДНІ', body: '', links: const NoteLinks());
      db.close();

      final store = open();
      final saved = store.noteById(note.id)!;
      expect(saved.body, body);
      expect(saved.displayTitle, 'Мої ідеї');
      expect(saved.preview, '- [ ] Знижка 50%\n  _text_');
      expect(
        saved.links,
        NoteLinks(
          days: [monday, wednesday],
          areas: ['sport', 'work'],
          tasks: [series, link],
        ),
      );
      expect(() => saved.links.days.clear(), throwsUnsupportedError);
      for (final term in ['моЇ ІДЕЇ', '  знижКА ', '%', '_', '[ ]']) {
        expect(store.notes(query: term).single.id, note.id);
      }
      expect(store.notes(query: 'вихідні').single.preview, isEmpty);
      expect(store.notes(query: 'спорт'), isEmpty);
      expect(store.notes(), hasLength(2));
      expect(store.hasEntriesThrough(wednesday), isFalse);
    },
  );

  test('An edit retains pin and id, deletion never resurrects from stale autosaves', () {
    final store = open();
    JournalNote add(String text, {int? id}) =>
        store.saveNote(id: id, title: '', body: text, links: const NoteLinks());
    expect(() => add('   \r\n '), throwsArgumentError);
    expect(store.notes(), isEmpty);
    final first = add('Ранок');
    final second = add('Вечір');
    expect(store.notes().first.id, second.id);
    store.setNotePinned(first.id, true);
    expect(store.notes().first.id, first.id);
    expect(store.notes().first.updatedAt, first.updatedAt);
    final edited = add('Після пробіжки', id: first.id);
    expect(edited.pinned, isTrue);
    expect(edited.displayTitle, 'Після пробіжки');
    expect(edited.preview, isEmpty);
    expect(store.notes(), hasLength(2));
    store.setNotePinned(first.id, false);
    expect(store.notes().first.id, first.id);
    store.deleteNote(first.id);
    store.deleteNote(second.id);
    final replacement = add('Нова');
    expect(replacement.id, greaterThan(second.id));
    expect(() => add('Стара', id: first.id), throwsStateError);
    expect(store.notes().single.id, replacement.id);
  });

  test('Only visible public areas accept new links, existing links survive archive', () {
    final store = open()
      ..setTrackerSettings(const TrackerSettings(cycle: true));
    final note = store.saveNote(
      title: 'План',
      body: '',
      links: const NoteLinks(areas: ['work']),
    );
    store.removeArea('work');
    store.saveNote(
      id: note.id,
      title: 'Робочий план',
      body: '',
      links: NoteLinks(areas: ['work', 'sport'], days: [wednesday]),
    );
    for (final area in ['cycle', 'work', 'sleep', 'unknown']) {
      expect(
        () => store.saveNote(
          title: 'Нова',
          body: '',
          links: NoteLinks(areas: [area]),
        ),
        throwsArgumentError,
      );
    }
    store.restoreArea('work');
    final saved = store.notes().single;
    expect(saved.links.areas, ['work', 'sport']);
    expect(
      () => store.saveNote(
        id: saved.id,
        title: 'Пошкоджено',
        body: '',
        links: const NoteLinks(areas: ['cycle']),
      ),
      throwsArgumentError,
    );
    expect(store.notes().single.links, saved.links);
    expect(store.notes().single.title, 'Робочий план');
  });

  test('Links follow task edits and drop only repetitions removed by schedule changes', () {
    final store = open();
    final id = store.addPlan(task(monday, days: {1, 2, 3}));
    final series = (planId: id, day: null);
    final mon = (planId: id, day: monday);
    final tue = (planId: id, day: tuesday);
    final wed = (planId: id, day: wednesday);
    final note = store.saveNote(
      title: 'Питання',
      body: '',
      links: NoteLinks(tasks: [series, mon, tue, wed], days: [wednesday]),
    );
    PlanOccurrence item(DateTime day) => store.plansBetween(day, day).single;
    List<NoteTaskLink> tasks() => store.noteById(note.id)!.links.tasks;
    store.updatePlan(
      item(tuesday),
      task(tuesday, name: 'Тільки у вівторок'),
      onlyThis: true,
    );
    expect(store.noteTask(tue)!.title, 'Тільки у вівторок');
    expect(store.noteTask(series)!.title, 'Тренування');
    store.setPlanDone(item(tuesday), true);
    expect(tasks(), [series, mon, tue, wed]);
    store.removePlan(item(tuesday), onlyThis: true);
    expect(tasks(), [series, mon, wed]);
    expect(
      () => store.saveNote(
        id: note.id,
        title: 'Немає',
        body: '',
        links: NoteLinks(tasks: [tue]),
      ),
      throwsArgumentError,
    );
    store.updatePlan(item(monday), task(monday, days: {1, 5}), onlyThis: false);
    expect(tasks(), [series, mon]);
    store.removePlan(item(monday), onlyThis: false);
    expect(tasks(), isEmpty);
    expect(store.noteById(note.id)!.links.days, [wednesday]);
    expect(store.noteById(note.id)!.title, 'Питання');
  });

  test('Moving a single task leaves the separate day link intact, deletion cascades only links', () {
    final store = open();
    final planId = store.addPlan(task(tuesday));
    final link = (planId: planId, day: null);
    final note = store.saveNote(
      title: 'Одна',
      body: '',
      links: NoteLinks(days: [monday], areas: ['sport'], tasks: [link]),
    );
    store.updatePlan(
      store.plansBetween(tuesday, tuesday).single,
      task(wednesday),
      onlyThis: false,
    );
    expect(store.noteTask(link)!.firstDate, wednesday);
    expect(store.noteById(note.id)!.links, note.links);
    store.deleteNote(note.id);
    final db = sqlite3.open(path);
    addTearDown(db.close);
    for (final table in ['note_tasks', 'note_areas', 'note_days']) {
      expect(db.select('SELECT * FROM $table'), isEmpty);
    }
    expect(store.plansBetween(wednesday, wednesday), hasLength(1));
    expect(store.listAreas().any((area) => area.id == 'sport'), isTrue);
  });
}
