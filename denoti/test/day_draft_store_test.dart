import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final first = DateTime(2024, 2, 29);
  final next = DateTime(2024, 3);
  final later = DateTime(2024, 3, 2);
  const entry = (mood: 4, note: 'Збережено');
  const sport = AreaEntry(scale: AreaScale.faces, walk: true, duration: 30);
  const savedAreas = {'sport': sport};
  const tracking = TrackDay(count: 2, flow: 1, feeling: 1, tired: true);
  const settings = TrackerSettings(counter: true, cycle: true);
  const draft = DaySnapshot(
    entry: (mood: 1, note: '  Незавершена 🌙\n '),
    areas: {
      'work': AreaEntry(
        scale: AreaScale.points,
        note: '  Звіт\n',
        field: 'Сторінки',
        metric: 1000000,
        unit: 'стор.',
      ),
      'sport': AreaEntry(
        scale: AreaScale.faces,
        rating: 4,
        walk: true,
        duration: 1441,
      ),
      'love': AreaEntry(scale: AreaScale.hearts, rating: 1, note: ' ❤️ '),
    },
    tracking: TrackDay(
      count: 5,
      flow: 2,
      feeling: 3,
      pain: true,
      bloating: true,
    ),
  );
  const second = DaySnapshot(entry: (mood: 5, note: ''));
  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_drafts_');
    path = '${dir.path}/denoti.sqlite';
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  JournalStore reopen() {
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  test('v9 migration leaves saved journal, tracking and protection intact', () {
    JournalStore.open(dir)
      ..setProtectionRequired(true)
      ..saveDay(first, entry, savedAreas, tracking: tracking)
      ..close();
    final legacy = sqlite3.open(path);
    restoreV9Fixture(legacy);
    legacy.close();
    final store = reopen();
    expect(store.requiresProtection, isTrue);
    expect(store.readBetween(first, next), {first: entry});
    expect(store.readAreasBetween(first, next), {first: savedAreas});
    expect(store.readTracking(first, next), {first: tracking});
    expect(store.readDrafts(first, next), isEmpty);
    store.writeDraft(next, second);
    expect(store.readDraft(next)!.sameAs(second), isTrue);
  });

  test('v10 migration rolls back both draft and goal schema on conflict', () {
    JournalStore.open(dir)
      ..saveDay(first, entry, savedAreas)
      ..close();
    final legacy = sqlite3.open(path);
    addTearDown(legacy.close);
    restoreV9Fixture(legacy);
    legacy.execute('CREATE TABLE day_goals(dummy INTEGER)');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(legacy.userVersion, 9);
    expect(
      legacy.select("SELECT name FROM sqlite_master WHERE name='day_drafts'"),
      isEmpty,
    );
    expect(
      legacy.select('SELECT note FROM entries').single['note'],
      entry.note,
    );
  });

  test(
    'Draft snapshots round-trip by local date outside reports and history',
    () {
      JournalStore.open(dir)
        ..setTrackerSettings(settings)
        ..writeDraft(DateTime(2024, 2, 29, 23, 59), draft)
        ..writeDraft(next, second)
        ..writeDraft(later, const DaySnapshot(entry: (mood: null, note: '  ')))
        ..close();
      final store = reopen();
      final drafts = store.readDrafts(first, next);
      expect(drafts.keys, [first, next]);
      expect(drafts[first]!.sameAs(draft), isTrue);
      expect(drafts[first]!.valid, isFalse);
      expect(drafts[next]!.sameAs(second), isTrue);
      expect(store.olderDraftDates(later), [next, first]);
      expect(store.readDraft(later)!.entry.note, '  ');
      expect(store.readBetween(first, later), isEmpty);
      expect(store.readAreasBetween(first, later), isEmpty);
      expect(store.readTracking(first, later), isEmpty);
      store.discardDraft(first);
      expect(store.readDraft(first), isNull);
      expect(store.readDraft(next)!.sameAs(second), isTrue);
    },
  );

  test('A failed save preserves the draft and every prior saved value', () {
    final store = reopen()
      ..setTrackerSettings(settings)
      ..saveDay(first, entry, savedAreas, tracking: tracking)
      ..writeDraft(first, draft)
      ..writeDraft(next, second);
    expect(
      () => store.saveDay(
        first,
        draft.entry,
        draft.areas,
        tracking: draft.tracking,
      ),
      throwsRangeError,
    );
    expect(store.readDraft(first)!.sameAs(draft), isTrue);
    expect(store.readBetween(first, next), {first: entry});
    expect(store.readAreasBetween(first, next), {first: savedAreas});
    expect(store.readTracking(first, next), {first: tracking});
    store.saveDay(first, second.entry, {});
    expect(store.readDraft(first), isNull);
    expect(store.readDraft(next)!.sameAs(second), isTrue);
    expect(store.readBetween(first, next), {first: second.entry});
    expect(store.readAreasBetween(first, next), isEmpty);
    expect(store.readTracking(first, next), {first: tracking});
    store.saveDay(next, const DaySnapshot().entry, {}, tracking: tracking);
    expect(store.readDraft(next), isNull);
    expect(store.readBetween(first, next), {first: second.entry});
  });

  test(
    'Deleting a recorded day leaves private history and other dates intact',
    () {
      final period = Period(start: first, end: next);
      JournalStore.open(dir)
        ..setTrackerSettings(settings)
        ..putPeriod(period)
        ..saveDay(first, entry, savedAreas, tracking: tracking)
        ..saveDay(next, entry, savedAreas)
        ..writeDraft(first, draft)
        ..writeDraft(next, second)
        ..deleteDay(first)
        ..close();
      final store = reopen();
      expect(store.readDraft(first), isNull);
      expect(store.readDraft(next)!.sameAs(second), isTrue);
      expect(store.readBetween(first, next), {next: entry});
      expect(store.readAreasBetween(first, next), {next: savedAreas});
      expect(store.readTracking(first, next), {first: tracking});
      expect(store.periods(), [period]);
    },
  );

  test(
    'Removing and restoring fields cannot revive hidden edits after restart',
    () {
      JournalStore.open(dir)
        ..setTrackerSettings(settings)
        ..saveDay(first, entry, savedAreas, tracking: tracking)
        ..writeDraft(first, draft)
        ..writeDraft(next, const DaySnapshot(tracking: tracking))
        ..removeArea('sport')
        ..removeArea('love')
        ..removeArea('cycle')
        ..close();
      final store = reopen()
        ..restoreArea('sport')
        ..setTrackerSettings(settings);
      final restored = store.readDraft(first)!;
      expect(restored.tracking, tracking);
      expect(restored.areas, {'sport': sport, 'work': draft.areas['work']});
      expect(restored.entry, draft.entry);
      expect(store.readDraft(next), isNull);
      expect(store.readTracking(first, next), {first: tracking});
    },
  );

  test('Disabling one tracker resets only that portion of an open draft', () {
    final store = reopen()
      ..setTrackerSettings(settings)
      ..saveDay(first, entry, {}, tracking: tracking)
      ..writeDraft(first, draft)
      ..setTrackerSettings(settings.copyWith(cycle: false))
      ..setTrackerSettings(settings);
    expect(store.readDraft(first)!.tracking, tracking.copyWith(count: 5));
    final love = store.listAreas().firstWhere((a) => a.id == 'love');
    store
      ..putArea(love.copyWith(visible: false))
      ..putArea(love);
    expect(store.readDraft(first)!.tracking, tracking);
    expect(store.readDraft(first)!.entry, draft.entry);
    expect(store.readTracking(first, first), {first: tracking});
  });
}
