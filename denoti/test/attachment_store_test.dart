import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final day = DateTime(2024, 2, 29);
  final next = DateTime(2024, 3);
  const text = (mood: null, note: 'Зберегти окремо');
  const empty = (mood: null, note: '');
  const settings = TrackerSettings(counter: true, cycle: true);
  const tracking = TrackDay(count: 2, pain: true);
  final clip = Uint8List.fromList([97, 0, 0, 255, 42]);
  final drawing = Uint8List.fromList([1, 2, 3, 4]);
  DayAttachment voice() =>
      DayAttachment.create(AttachmentKind.voice, clip, durationMs: 12013);
  DayAttachment ink() => DayAttachment.create(AttachmentKind.ink, drawing);

  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_attachments_');
    path = '${dir.path}/denoti.sqlite';
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  JournalStore open() {
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  void checkRows(int count) {
    final db = sqlite3.open(path);
    try {
      expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      expect(db.select('SELECT id FROM attachments'), hasLength(count));
      expect(db.select('SELECT id FROM attachment_bytes'), hasLength(count));
      expect(
        db.select(
          'SELECT id FROM attachments WHERE saved_day IS NULL AND draft_day IS NULL',
        ),
        isEmpty,
      );
    } finally {
      db.close();
    }
  }

  test('A failed migration leaves the v11 journal and drafts usable', () {
    JournalStore.open(dir)
      ..save(day, text)
      ..writeDraft(next, const DaySnapshot(entry: text))
      ..close();
    final legacy = sqlite3.open(path);
    restoreV11Fixture(legacy);
    legacy.execute('CREATE TABLE attachment_bytes(id TEXT)');
    legacy.close();
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    final check = sqlite3.open(path);
    expect(check.userVersion, 11);
    expect(
      check.select("SELECT name FROM sqlite_master WHERE name = 'attachments'"),
      isEmpty,
    );
    check.execute('DROP TABLE attachment_bytes');
    check.close();
    final store = open();
    expect(store.readBetween(day, next), {day: text});
    expect(store.readDraft(next)!.entry, text);
  });

  test('Failed blob writes preserve both text and the previous audio', () {
    final original = DaySnapshot(entry: text, attachments: [voice()]);
    final store = open()..writeDraft(day, original);
    final db = sqlite3.open(path);
    db.execute('''
      CREATE TRIGGER reject_blob BEFORE INSERT ON attachment_bytes
      BEGIN SELECT RAISE(ABORT, 'disk full'); END;
    ''');
    db.close();
    expect(
      () => store.writeDraft(day, DaySnapshot(attachments: [voice()])),
      throwsA(isA<SqliteException>()),
    );
    final recovered = store.readDraft(day)!;
    expect(recovered.sameAs(original), isTrue);
    expect(store.attachmentBytes(recovered.attachments.single), clip);
    store.writeDraft(day, recovered.copyWith(entry: empty));
    expect(store.readDraft(day)!.entry, empty);
    checkRows(1);
  });

  test('v11 migration preserves the previous draft, dates and trackers', () {
    const draft = DaySnapshot(entry: text, tracking: tracking);
    JournalStore.open(dir)
      ..setTrackerSettings(settings)
      ..saveDay(day, text, {}, tracking: tracking)
      ..writeDraft(next, draft)
      ..close();
    final legacy = sqlite3.open(path);
    restoreV11Fixture(legacy);
    legacy.close();
    final store = open();
    expect(store.readBetween(day, next), {day: text});
    expect(store.readTracking(day, next), {day: tracking});
    expect(store.readDraft(next)!.sameAs(draft), isTrue);
    expect(store.readAttachments(day, next), isEmpty);
    checkRows(0);
    final check = sqlite3.open(path);
    expect(check.userVersion, 13);
    check.close();
  });

  test('A draft reopens, promotes both immutable blobs, reopens offline', () {
    final draft = DaySnapshot(entry: text, attachments: [voice(), ink()]);
    JournalStore.open(dir)
      ..writeDraft(day, draft)
      ..close();
    final restored = JournalStore.open(dir);
    final fromDisk = restored.readDraft(day)!;
    expect(fromDisk.sameAs(draft), isTrue);
    expect(restored.readBetween(day, next), isEmpty);
    expect(restored.readAttachments(day, next), isEmpty);
    expect(restored.attachmentBytes(fromDisk.attachments.first), clip);
    restored.saveDay(
      day,
      fromDisk.entry,
      {},
      attachments: fromDisk.attachments,
    );
    restored.close();
    final store = open();
    final files = store.readAttachments(day, next)[day]!;
    expect(store.readBetween(day, next), {day: text});
    expect(store.readDraft(day), isNull);
    expect(files, draft.attachments);
    expect(files.first.durationMs, 12013);
    expect(store.attachmentBytes(files.first), clip);
    expect(store.attachmentBytes(files.last), drawing);
    expect(store.readAttachments(next, next), isEmpty);
    checkRows(2);
  });

  test(
    'Attached media alone marks a date and clearing it leaves private data',
    () {
      final saved = DaySnapshot(attachments: [ink()]);
      final store = open()
        ..saveDay(
          day,
          empty,
          {},
          tracking: tracking,
          attachments: saved.attachments,
        )
        ..saveDay(next, empty, {}, tracking: tracking);
      expect(saved.hasJournalEntry, isTrue);
      expect(store.readBetween(day, next), {day: empty});
      store.saveDay(day, empty, {}, tracking: const TrackDay(count: 3));
      expect(store.readAttachments(day, next)[day], saved.attachments);
      store.saveDay(day, empty, {}, attachments: []);
      expect(store.readBetween(day, next), isEmpty);
      expect(store.readTracking(day, next)[day]?.count, 3);
      expect(store.readTracking(day, next)[next], tracking);
      checkRows(0);
    },
  );

  test('Editing, replacing and discarding a draft keep only saved media', () {
    final saved = DaySnapshot(entry: text, attachments: [voice(), ink()]);
    final store = open()
      ..saveDay(day, text, {}, attachments: saved.attachments)
      ..writeDraft(day, saved);
    checkRows(2);
    final draft = store.readDraft(day)!;
    final replacement = draft.copyWith(
      attachments: [voice(), draft.attachments.last],
    );
    store.writeDraft(day, replacement);
    checkRows(3);
    final old = store.readDraft(day)!.attachments.first;
    store.writeDraft(day, replacement.copyWith(attachments: [ink()]));
    expect(() => store.attachmentBytes(old), throwsStateError);
    checkRows(3);
    store.discardDraft(day);
    expect(store.readAttachments(day, next)[day], saved.attachments);
    checkRows(2);
    store.deleteDay(day);
    checkRows(0);
  });

  test('Promoting a replacement drops old saved bytes without touching the next date', () {
    final original = voice(), replacement = voice(), other = ink();
    final store = open()
      ..saveDay(day, text, {}, attachments: [original])
      ..saveDay(next, empty, {}, attachments: [other])
      ..writeDraft(day, DaySnapshot(attachments: [replacement]));
    final loaded = store.readAttachments(day, day)[day]!.single;
    store.saveDay(
      day,
      empty,
      {},
      attachments: store.readDraft(day)!.attachments,
    );
    expect(() => store.attachmentBytes(loaded), throwsStateError);
    expect(store.readAttachments(day, next), {
      day: [replacement],
      next: [other],
    });
    store.writeDraft(day, DaySnapshot(entry: text, attachments: [ink()]));
    store.deleteDay(day);
    expect(store.readAttachments(day, next), {
      next: [other],
    });
    checkRows(1);
  });

  test(
    'Old drafts, area changes and private calendar edits keep media separate',
    () {
      final saved = DaySnapshot(entry: text, attachments: [ink(), voice()]);
      final store = open()
        ..setTrackerSettings(settings)
        ..saveDay(day, text, {}, attachments: saved.attachments)
        ..writeDraft(day, saved.copyWith(tracking: tracking));
      expect(store.olderJournalDraftDates(next), isEmpty);
      store.saveCycleDay(day, const TrackDay(pain: true));
      expect(store.readDraft(day)!.sameJournalAs(saved), isTrue);
      store.saveCounter(day, 2);
      expect(store.readDraft(day), isNull);
      final updated = saved.copyWith(
        attachments: [voice()],
        tracking: tracking,
      );
      store.writeDraft(day, updated);
      store.removeArea('work');
      store.setTrackerSettings(const TrackerSettings());
      expect(store.olderJournalDraftDates(next), [day]);
      expect(store.readDraft(day)!.sameJournalAs(updated), isTrue);
      expect(
        store.readAttachments(day, day)[day],
        unorderedEquals(saved.attachments),
      );
      checkRows(3);
    },
  );

  test('Failed save, wrong date, duplicate kind and stale refs roll back atomically', () {
    final saved = voice();
    final draft = DaySnapshot(entry: text, attachments: [ink()]);
    final store = open()
      ..saveDay(day, text, {}, attachments: [saved])
      ..writeDraft(day, draft);
    final old = store.readDraft(day)!.attachments.single;
    expect(
      () => store.saveDay(
        day,
        empty,
        {'work': const AreaEntry(scale: AreaScale.points, rating: 6)},
        attachments: [old],
      ),
      throwsRangeError,
    );
    expect(store.readAttachments(day, next)[day], [saved]);
    expect(store.readDraft(day)!.sameAs(draft), isTrue);
    expect(() => store.writeDraft(next, draft), throwsArgumentError);
    expect(store.readDraft(next), isNull);
    expect(
      () => store.writeDraft(day, DaySnapshot(attachments: [voice(), voice()])),
      throwsArgumentError,
    );
    expect(store.readDraft(day)!.sameAs(draft), isTrue);
    checkRows(2);
    store.discardDraft(day);
    expect(
      () => store.saveDay(day, empty, {}, attachments: [old]),
      throwsStateError,
    );
    expect(store.readBetween(day, next), {day: text});
    expect(store.readAttachments(day, next)[day], [saved]);
    checkRows(1);
  });

  test('Created and loaded content cannot be mutated by the caller', () {
    final bytes = Uint8List.fromList(drawing);
    final attachment = DayAttachment.create(AttachmentKind.ink, bytes);
    bytes[0] = 88;
    final store = open();
    expect(store.attachmentBytes(attachment), drawing);
    store.saveDay(day, text, {}, attachments: [attachment]);
    final loaded = store.readAttachments(day, next)[day]!.single;
    expect(() => store.attachmentBytes(loaded)[0] = 9, throwsUnsupportedError);
    expect(store.attachmentBytes(loaded), drawing);
    expect(
      () => DayAttachment.create(AttachmentKind.voice, Uint8List(0)),
      throwsArgumentError,
    );
    expect(
      () => DayAttachment.create(AttachmentKind.ink, drawing, durationMs: 1),
      throwsArgumentError,
    );
    expect(
      () => DayAttachment.create(AttachmentKind.voice, clip, durationMs: -2),
      throwsArgumentError,
    );
  });
}
