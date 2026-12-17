import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2024, 2, 29);
  final next = DateTime(2024, 3);
  const enabled = TrackerSettings(counter: true, cycle: true, emoji: '🌙');
  const note = AreaEntry(scale: AreaScale.hearts, note: 'Вечір разом');
  const journal = DaySnapshot(areas: {'love': note});
  const checkIn = TrackDay(flow: 2, tired: true);
  late JournalStore store;

  setUp(() {
    store = JournalStore.memory()..setTrackerSettings(enabled);
    addTearDown(store.close);
  });

  test(
    'Journal markers ignore private edits, including on an existing day',
    () {
      const blank = DaySnapshot();
      for (final original in [blank, journal]) {
        final edit = original.copyWith(tracking: checkIn.copyWith(count: 2));
        expect(edit.sameJournalAs(original), isTrue);
        expect(edit.sameAs(original), isFalse);
      }
      expect(blank.sameJournalAs(journal), isFalse);
      expect(
        journal.copyWith(entry: (mood: 3, note: '')).sameJournalAs(journal),
        isFalse,
      );
    },
  );

  test('Private calendars never create a journal date or goal progress', () {
    store
      ..saveDayGoal(day, DayGoalKind.walk, 4)
      ..saveDayGoal(day, DayGoalKind.work, 3)
      ..saveCounter(DateTime(2024, 2, 29, 23, 59), 2)
      ..saveCycleDay(next, checkIn)
      ..putPeriod(Period(start: next));
    expect(store.readTracking(day, next), {
      day: const TrackDay(count: 2),
      next: checkIn,
    });
    expect(store.readBetween(day, next), isEmpty);
    expect(store.readAreasBetween(day, next), isEmpty);
    expect(store.readDrafts(day, next), isEmpty);
    expect(store.historyAreas().map((a) => a.id), isNot(contains('cycle')));
    expect(
      store.dayGoals(day).map((goal) => goal.dates),
      everyElement(isEmpty),
    );
  });

  test('Older journal drafts omit private edits even on a saved day', () {
    final earlier = DateTime(2024, 2, 28);
    final later = DateTime(2024, 3, 2);
    final boundary = DateTime(2024, 3, 3);
    const mood = (mood: 4, note: 'День разом');
    store
      ..writeDraft(earlier, const DaySnapshot(tracking: checkIn))
      ..saveDay(day, mood, journal.areas)
      ..writeDraft(day, journal.copyWith(entry: mood, tracking: checkIn))
      ..writeDraft(next, journal.copyWith(tracking: checkIn))
      ..saveDay(later, mood, journal.areas)
      ..writeDraft(later, const DaySnapshot(entry: mood, tracking: checkIn))
      ..writeDraft(boundary, journal);
    expect(store.olderJournalDraftDates(earlier), isEmpty);
    expect(store.olderJournalDraftDates(boundary), [later, next]);
    expect(store.olderDraftDates(boundary), [later, next, day, earlier]);
    expect(store.readDraft(earlier)!.tracking, checkIn);
    expect(store.readDraft(day)!.tracking, checkIn);
  });

  test('Changed journal fields count even if the same areas are present', () {
    store
      ..saveDay(day, journal.entry, journal.areas)
      ..writeDraft(
        day,
        DaySnapshot(
          areas: {'love': note.copyWith(note: 'Інший текст')},
          tracking: checkIn,
        ),
      )
      ..writeDraft(next, const DaySnapshot(entry: (mood: 5, note: '')));
    expect(store.olderJournalDraftDates(next), [day]);
    expect(store.olderJournalDraftDates(DateTime(2024, 3, 2)), [next, day]);
    store.writeDraft(day, journal.copyWith(tracking: checkIn));
    expect(store.olderJournalDraftDates(next), isEmpty);
  });

  test(
    'Counter and cycle can be edited, hidden and restored independently',
    () {
      store
        ..saveDay(day, journal.entry, journal.areas)
        ..saveCounter(day, 2)
        ..saveCycleDay(day, checkIn.copyWith(count: 99))
        ..setTrackerSettings(enabled.copyWith(counter: false));
      expect(() => store.saveCounter(day, 0), throwsStateError);
      store
        ..saveCycleDay(day, checkIn.copyWith(flow: 1))
        ..setTrackerSettings(enabled.copyWith(cycle: false));
      expect(() => store.saveCycleDay(day, const TrackDay()), throwsStateError);
      expect(
        store.readTracking(day, day)[day],
        checkIn.copyWith(count: 2, flow: 1),
      );
      store
        ..saveCounter(day, 0)
        ..setTrackerSettings(enabled);
      expect(store.readTracking(day, day)[day], checkIn.copyWith(flow: 1));
      store.saveCycleDay(day, const TrackDay());
      expect(store.readTracking(day, day), isEmpty);
      expect(store.readAreasBetween(day, day)[day], {'love': note});
      expect(store.readBetween(day, day)[day], journal.entry);
    },
  );

  test('History edits patch only their own part of a pending draft', () {
    const draft = DaySnapshot(
      entry: (mood: 4, note: 'Ще пишу'),
      areas: {'sport': AreaEntry(scale: AreaScale.faces, duration: 1441)},
      tracking: TrackDay(count: 3, flow: 1, pain: true),
    );
    store
      ..saveDay(day, journal.entry, journal.areas, tracking: checkIn)
      ..writeDraft(day, draft)
      ..writeDraft(next, draft)
      ..saveCycleDay(day, const TrackDay(feeling: 3));
    expect(store.readTracking(day, day)[day], const TrackDay(feeling: 3));
    expect(
      store.readDraft(day)!.tracking,
      const TrackDay(count: 3, feeling: 3),
    );
    store.saveCounter(day, 2);
    final edited = store.readDraft(day)!;
    expect(edited.sameJournalAs(draft), isTrue);
    expect(edited.tracking, const TrackDay(count: 2, feeling: 3));
    expect(store.readDraft(next)!.sameAs(draft), isTrue);
    expect(store.readAreasBetween(day, day)[day], journal.areas);
    expect(store.readBetween(day, day)[day], journal.entry);
  });

  test('Resolving a private-only edit removes the redundant draft', () {
    store
      ..saveDay(day, journal.entry, journal.areas)
      ..writeDraft(day, journal.copyWith(tracking: const TrackDay(count: 4)))
      ..saveCounter(day, 2);
    expect(store.readDraft(day), isNull);
    expect(store.readTracking(day, day)[day], const TrackDay(count: 2));
    expect(store.readAreasBetween(day, day)[day], journal.areas);
  });

  test('Invalid changes preserve the private history and the draft', () {
    final now = DateTime.now();
    final future = DateTime(now.year, now.month, now.day + 1);
    store
      ..saveCycleDay(day, checkIn)
      ..writeDraft(day, journal);
    expect(() => store.saveCounter(future, 1), throwsArgumentError);
    expect(() => store.saveCycleDay(future, checkIn), throwsArgumentError);
    expect(() => store.saveCounter(day, 1000), throwsRangeError);
    expect(
      () => store.saveCycleDay(day, const TrackDay(flow: 4)),
      throwsRangeError,
    );
    expect(
      () => store.writeDraft(day, const DaySnapshot(areas: {'cycle': note})),
      throwsArgumentError,
    );
    expect(store.readTracking(day, future), {day: checkIn});
    expect(store.readDraft(day)!.sameAs(journal), isTrue);
  });
}
