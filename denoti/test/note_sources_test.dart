import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';
import 'v6_fixture.dart';

void main() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  const area = AreaEntry(scale: AreaScale.points, note: 'Проєкт');
  const love = AreaEntry(scale: AreaScale.hearts, note: 'Подорож');
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  test('Old journal rows become searchable once without creating copies', () {
    final dir = Directory.systemTemp.createTempSync('denoti_sources_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final leap = DateTime(2020, 2, 29);
    JournalStore.open(dir)
      ..saveDay(leap, (mood: 4, note: 'Проєкт'), {'work': area})
      ..close();
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    restoreV14Fixture(db);
    db.close();
    final archive = JournalStore.open(dir);
    addTearDown(archive.close);
    final matches = archive.noteSources(
      day: DateTime.utc(2020, 2, 29, 23, 59),
      query: ' ПРОЄКТ ',
    );
    expect(matches.map((s) => s.key).toSet(), {
      'day:2020-02-29',
      'area:2020-02-29:work',
    });
    expect(matches.every((s) => s.day == leap && !s.editable), isTrue);
    expect(archive.noteCountsBetween(leap, leap), {leap: 2});
    expect(archive.updateNoteSource(matches.first, 'Нове'), isFalse);
    expect(archive.noteSources().map((s) => s.body), ['Проєкт', 'Проєкт']);
    expect(archive.notes(), isEmpty);
  });

  test('Counts include linked notes and original fields but no private or draft data', () {
    store
      ..putArea(const Area(id: 'books', name: 'Книги', scale: AreaScale.points))
      ..saveDay(
        today,
        (mood: 3, note: 'Проєкт'),
        {
          'books': area,
          'work': area,
          'love': love,
          'sport': const AreaEntry(
            scale: AreaScale.faces,
            rating: 3,
            note: ' \t\n\u3000',
          ),
        },
        tracking: const TrackDay(count: 727),
      )
      ..saveDay(yesterday, (mood: null, note: '\u00a0'), {'work': area})
      ..writeDraft(
        yesterday,
        const DaySnapshot(entry: (mood: null, note: 'Чернетка')),
      )
      ..save(tomorrow, (mood: 2, note: 'Майбутній запис'))
      ..saveNote(
        title: 'Проєкт',
        body: '',
        links: NoteLinks(days: [today, tomorrow], areas: ['work']),
      );
    expect(store.noteSources(day: today), hasLength(4));
    expect(store.noteSources(query: 'проєкт'), hasLength(4));
    expect(store.noteSources(areaId: 'books').single.area!.name, 'Книги');
    expect(store.noteSources(areaId: 'love').single.body, 'Подорож');
    expect(
      store.noteSources(areaId: 'work', day: yesterday).single.body,
      'Проєкт',
    );
    expect(store.noteSources(areaId: 'cycle'), isEmpty);
    expect(store.noteSources(query: '727'), isEmpty);
    expect(store.noteSources(query: 'Чернетка'), isEmpty);
    expect(store.noteSources(day: tomorrow), isEmpty);
    expect(store.noteCountsBetween(yesterday, tomorrow), {
      yesterday: 1,
      today: 5,
      tomorrow: 1,
    });
    expect(store.noteCountsByArea(), {'love': 1, 'work': 3, 'books': 1});
    expect(store.noteAreaSummary('work', today), (
      active: true,
      forDay: 2,
      total: 3,
    ));
    expect(store.lastNoteDay, tomorrow);
    store.deleteNote(store.notes().single.id);
    expect(store.lastNoteDay, isNull);
    store.removeArea('books');
    expect(store.noteSources(areaId: 'books').single.body, 'Проєкт');
    expect(store.noteAreaSummary('books', today), (
      active: false,
      forDay: 1,
      total: 1,
    ));
  });

  test('Editing a source patches only its inherited draft field and rejects stale text', () {
    const entry = (mood: 4, note: 'День');
    final media = DayAttachment.create(
      AttachmentKind.ink,
      Uint8List.fromList([1, 2, 3]),
    );
    const invalid = AreaEntry(
      scale: AreaScale.faces,
      duration: 1540,
      note: 'Чернетка',
    );
    const tracking = TrackDay(count: 4);
    store
      ..saveDay(
        today,
        entry,
        {'work': area, 'love': love},
        attachments: [media],
        tracking: tracking,
      )
      ..writeDraft(
        today,
        DaySnapshot(
          entry: entry,
          areas: const {'work': area, 'love': love, 'sport': invalid},
          attachments: [media],
          tracking: tracking,
        ),
      );
    final source = store.noteSources(areaId: 'work').single;
    final day = store.noteSources().singleWhere((s) => s.areaId == null);
    expect(store.updateNoteSource(source, 'Правка'), isTrue);
    expect(store.updateNoteSource(source, 'Запізніла правка'), isFalse);
    expect(store.updateNoteSource(day, 'Новий текст'), isTrue);
    expect(store.readBetween(today, today)[today], (
      mood: 4,
      note: 'Новий текст',
    ));
    expect(store.readAreasBetween(today, today)[today], {
      'work': area.copyWith(note: 'Правка'),
      'love': love,
    });
    final draft = store.readDraft(today)!;
    expect(draft.entry.note, 'Новий текст');
    expect(draft.areas['work']!.note, 'Правка');
    expect(draft.areas['sport'], invalid);
    expect(draft.tracking, tracking);
    expect(draft.attachments.single.id, media.id);
    expect(store.readAttachments(today, today)[today]!.single.id, media.id);
    expect(store.notes(), isEmpty);
    expect(store.noteSourcesRevision.value, 2);
    store.writeDraft(
      today,
      draft.copyWith(entry: (mood: 4, note: 'Незавершена думка')),
    );
    final changed = store.noteSources().singleWhere((s) => s.areaId == null);
    expect(store.updateNoteSource(changed, 'Інше'), isFalse);
    expect(store.readDraft(today)!.entry.note, 'Незавершена думка');
    expect(store.readBetween(today, today)[today]!.note, 'Новий текст');
  });

  test('Clearing removes only empty parents and leaves ratings, files and tracking intact', () {
    final media = DayAttachment.create(
      AttachmentKind.ink,
      Uint8List.fromList([1, 2, 3]),
    );
    store
      ..saveDay(
        today,
        (mood: null, note: 'Головне'),
        {'love': love},
        tracking: const TrackDay(count: 3),
      )
      ..saveDay(
        yesterday,
        (mood: null, note: 'Вкладення'),
        {'work': area.copyWith(rating: 3)},
        attachments: [media],
      );
    for (final source in store.noteSources()) {
      expect(store.updateNoteSource(source, '  '), isTrue);
    }
    expect(store.noteSources(), isEmpty);
    expect(store.noteCountsBetween(yesterday, today), isEmpty);
    expect(store.noteCountsByArea(), isEmpty);
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readTracking(today, today)[today]!.count, 3);
    expect(
      store.readAttachments(yesterday, yesterday)[yesterday]!.single.id,
      media.id,
    );
    expect(
      store.readAreasBetween(yesterday, today)[yesterday]!['work']!.rating,
      3,
    );
    expect(store.lastNoteDay, isNull);
  });

  test(
    'Source edits sync under their original categories and replay once',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final left = JournalTestClient(a, b);
      final right = JournalTestClient(b, a);
      left.store.saveDay(
        today,
        (mood: 4, note: 'Вдома'),
        {'work': area, 'love': love},
      );
      await left.sync.enable();
      await right.sync.enable();
      await left.send(right);
      expect(right.store.noteSources(day: today), hasLength(2));
      expect(right.store.noteSources(areaId: 'love'), isEmpty);
      final original = right.store.noteSources().singleWhere(
        (s) => s.areaId == null,
      );
      final work = right.store.noteSources(areaId: 'work').single;
      expect(right.store.updateNoteSource(original, 'Після обміну'), isTrue);
      expect(right.store.updateNoteSource(work, ''), isTrue);
      await right.send(left);
      expect(left.store.readBetween(today, today)[today], (
        mood: 4,
        note: 'Після обміну',
      ));
      expect(left.store.noteSources(areaId: 'work'), isEmpty);
      expect(left.store.noteSources(areaId: 'love').single.body, love.note);
      expect(left.store.noteCountsBetween(today, today), {today: 2});
      expect(right.store.noteCountsBetween(today, today), {today: 1});
      expect(left.store.notes(), isEmpty);
      expect(right.store.notes(), isEmpty);
    },
  );
}
