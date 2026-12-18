import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  const all = JournalReminder(
    morning: true,
    noon: true,
    evening: true,
    custom: true,
  );
  const message = 'Як минув день? Час для нотатки.';
  const empty = (mood: null, note: '');
  DateTime dec(int day, [int hour = 0, int minute = 0]) =>
      DateTime(2026, 12, day, hour, minute);
  final today = dec(17);

  JournalStore open([Directory? dir]) {
    final db = dir == null ? JournalStore.memory() : JournalStore.open(dir);
    addTearDown(db.close);
    return db;
  }

  test('v12 upgrades opt out, preserve earlier media and keep a single rule after reopening', () {
    final dir = Directory.systemTemp.createTempSync('denoti_journal_reminder_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}/denoti.sqlite';
    final bytes = Uint8List.fromList([1, 2, 3]);
    final ink = DayAttachment.create(AttachmentKind.ink, bytes);
    JournalStore.open(dir)
      ..saveDay(today, empty, {}, attachments: [ink])
      ..writeDraft(today, DaySnapshot(attachments: [ink]))
      ..setSound('reminder', 'tide')
      ..close();
    final legacy = sqlite3.open(path);
    restoreV12Fixture(legacy);
    legacy.close();

    final db = JournalStore.open(dir);
    expect(db.journalReminder, const JournalReminder());
    expect(db.journalReminder.enabled, isFalse);
    expect(effectiveSound(db, 'journal'), 'system');
    expect(plannedAlerts(db, today, journalBody: message), isEmpty);
    expect(db.attachmentBytes(db.readDraft(today)!.attachments.single), bytes);
    expect(db.readAttachments(today, today)[today], [ink]);

    final updated = all.copyWith(
      noon: false,
      customMinutes: 905,
      weekdays: 33,
      skipSaved: true,
    );
    db
      ..setJournalReminder(all, sound: 'dew')
      ..setJournalReminder(updated, sound: 'silent')
      ..close();
    final reopened = open(dir);
    expect(reopened.journalReminder, updated);
    expect(reopened.soundFor('journal'), 'silent');
    expect(reopened.soundFor('reminder'), 'tide');
    expect(reopened.reminders(), isEmpty);
    final check = sqlite3.open(path);
    addTearDown(check.close);
    expect(check.userVersion, 15);
    expect(check.select('SELECT * FROM journal_reminder'), hasLength(1));
    expect(check.select('PRAGMA foreign_key_check'), isEmpty);
  });

  test('Invalid edits cannot replace the previous schedule or sound', () {
    final db = open()..setJournalReminder(all, sound: 'orbit');
    for (final rule in [
      all.copyWith(weekdays: 0),
      all.copyWith(weekdays: 128),
      all.copyWith(customMinutes: -1),
      all.copyWith(customMinutes: 1440),
    ]) {
      expect(
        () => db.setJournalReminder(rule, sound: 'system'),
        throwsRangeError,
      );
    }
    expect(
      () => db.setJournalReminder(const JournalReminder(), sound: 'missing'),
      throwsArgumentError,
    );
    expect(db.journalReminder, all);
    expect(db.soundFor('journal'), 'orbit');
  });

  test('Preview and localized queue use the same four sorted local times', () {
    final db = open()..setJournalReminder(all, sound: 'silent');
    final preview = upcomingJournalTimes(all, today.toUtc());
    expect(preview, [dec(17, 8), dec(17, 13), dec(17, 18, 30), dec(17, 21)]);
    final slots = plannedAlerts(db, today, journalBody: message, limit: 4);
    expect(slots.map((a) => a.date), preview);
    expect(slots[2].toMap(), {
      'id': 'denoti.journal.20261217.1110',
      'date': [2026, 12, 17, 18, 30],
      'body': message,
      'sound': 'silent',
    });
    expect(upcomingJournalTimes(all, dec(17, 18, 30)).first, dec(17, 21));
    expect(upcomingJournalTimes(all, today, limit: 0), isEmpty);
    expect(upcomingJournalTimes(all.copyWith(weekdays: 0), today), isEmpty);
    expect(plannedAlerts(db, today), isEmpty);
    expect(
      () => ReminderDraft(
        title: 'Read',
        start: today,
        times: all.times,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
      throwsRangeError,
    );
  });

  test('Custom and evening coincide once, preserving both switches and the stable ID', () {
    const overlap = JournalReminder(
      evening: true,
      custom: true,
      customMinutes: 1260,
    );
    final db = open()..setJournalReminder(overlap, sound: 'system');
    List<PlannedAlert> queue() =>
        plannedAlerts(db, today, journalBody: message);
    expect(db.journalReminder, overlap);
    expect(queue().take(2).map((a) => a.date), [dec(17, 21), dec(18, 21)]);
    for (final rule in [
      overlap.copyWith(evening: false),
      overlap.copyWith(custom: false),
    ]) {
      db.setJournalReminder(rule, sound: 'system');
      expect(queue().first.id, 'denoti.journal.20261217.1260');
    }
    db.setJournalReminder(const JournalReminder(), sound: 'system');
    expect(queue(), isEmpty);
  });

  test(
    'Sunday and Monday slots roll over weeks and years without backfill',
    () {
      const atMidnight = JournalReminder(
        custom: true,
        customMinutes: 0,
        weekdays: 65,
      );
      expect(upcomingJournalTimes(atMidnight, dec(27)), [
        dec(28),
        DateTime(2027, 1, 3),
        DateTime(2027, 1, 4),
        DateTime(2027, 1, 10),
      ]);
      expect(upcomingJournalTimes(atMidnight, dec(27, 23, 59)).first, dec(28));
    },
  );

  test(
    'Skip only affects saved days, with no private or draft content in alerts',
    () {
      final db = open()
        ..setJournalReminder(all.copyWith(skipSaved: true), sound: 'system')
        ..setTrackerSettings(const TrackerSettings(counter: true))
        ..saveDay(today, empty, {}, tracking: const TrackDay(count: 1))
        ..save(dec(16), (mood: 3, note: 'Yesterday'))
        ..writeDraft(today, const DaySnapshot(entry: (mood: 4, note: 'Draft')));
      PlannedAlert next() =>
          plannedAlerts(db, dec(17, 9).toUtc(), journalBody: message).first;
      expect(db.hasJournalEntry(today), isFalse);
      expect(next().date, dec(17, 13));
      expect(next().body, message);
      db.saveDay(
        today,
        empty,
        {},
        attachments: [
          DayAttachment.create(AttachmentKind.ink, Uint8List.fromList([2])),
        ],
      );
      expect(db.hasJournalEntry(today), isTrue);
      expect(next().date, dec(18, 8));
      db.saveDay(today, empty, {}, attachments: []);
      expect(next().date, dec(17, 13));
      db.save(today, (mood: 5, note: 'Saved'));
      expect(next().date, dec(18, 8));
      db.setJournalReminder(all, sound: 'system');
      expect(next().date, dec(17, 13));
      expect(next().body, message);
    },
  );

  test('Shared budget keeps simultaneous task, journal and regular reminders distinct', () {
    const clip = 'custom_bc70cff1-c228-46dc-8991-1caa248b4602.wav';
    final daily = Recurrence(unit: RepeatUnit.day);
    final db = open()
      ..addSound(clip, 'Birdsong')
      ..setJournalReminder(all, sound: clip)
      ..addReminder(
        ReminderDraft(title: 'Read', start: today, times: [480], rule: daily),
      )
      ..addPlan(
        PlanDraft(
          title: 'Run',
          start: today,
          minutes: 480,
          notifyBefore: 0,
          rule: daily,
        ),
      );
    final queue = plannedAlerts(db, today, journalBody: message);
    expect(queue, hasLength(60));
    expect(queue.map((a) => a.id).toSet(), hasLength(60));
    expect(queue.where((a) => a.date == dec(17, 8)), hasLength(3));
    expect(queue.last.date, dec(26, 21));
    expect(queue.first.sound, clip);
    db.removeSound(clip);
    final edited = plannedAlerts(db, today, journalBody: 'Updated', limit: 3);
    expect(edited.first.sound, 'system');
    expect(edited.first.body, 'Updated');
    expect(edited.map((a) => a.id), queue.take(3).map((a) => a.id));
    db.setJournalReminder(const JournalReminder(), sound: 'system');
    expect(
      plannedAlerts(db, today, journalBody: message, limit: 2).map((a) => a.id),
      edited.skip(1).map((a) => a.id),
    );
  });
}
