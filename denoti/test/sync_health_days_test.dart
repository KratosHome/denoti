import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

final _profile = JournalTestClient.profile;
final _day = DateTime(2026, 12, 31), _next = DateTime(2027);
const _sleep = HealthDaySummary(
  night: Duration(hours: 7, minutes: 21),
  nap: Duration(minutes: 19),
);
const _workouts = {
  WorkoutKind.walking: Duration(minutes: 20),
  WorkoutKind.running: Duration(minutes: 40, seconds: 30),
};
final _both = _sleep.copyWith(workouts: _workouts);

void _write(
  JournalStore store,
  HealthDaySummary? value, {
  String? profile,
  bool sleep = true,
  bool workouts = true,
}) => store.updateHealthDays(
  profile ?? _profile,
  _day,
  _day,
  {_day: ?value},
  sleep: sleep,
  workouts: workouts,
);

HealthDaySummary? _read(JournalStore store, [String? profile]) =>
    store.healthDays(profile ?? _profile, _day, _day)[_day];

void main() {
  test(
    'History is scoped, durable, date-bounded and independent of manual data',
    () {
      final directory = Directory.systemTemp.createTempSync('health-days-');
      addTearDown(() => directory.deleteSync(recursive: true));
      final store = JournalStore.open(directory);
      try {
        expect(store.healthImportSettings(), isNull);
        store.setHealthImportSettings('local', sleep: true, workouts: true);
        store.setHealthImportSettings(_profile, sleep: false, workouts: true);
        store.saveDay(
          _day,
          (mood: null, note: ''),
          const {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              duration: 15,
              note: 'manual',
            ),
          },
        );
        store.updateHealthDays(
          _profile,
          _day,
          _next,
          {_day: _both, _next: _sleep},
          sleep: true,
          workouts: true,
        );
        expect(store.healthChanges.value, 1);
        _write(store, _both);
        expect(store.healthChanges.value, 1);
        _write(store, null, sleep: false);
        expect(store.healthChanges.value, 2);
        expect(_read(store), _sleep);
        expect(_read(store, 'local'), isNull);
        expect(store.healthDays(_profile, _next, _next), {_next: _sleep});
      } finally {
        store.close();
      }
      final restored = JournalStore.open(directory);
      addTearDown(restored.close);
      expect(restored.healthImportSettings(), (
        profile: _profile,
        sleep: false,
        workouts: true,
      ));
      expect(_read(restored), _sleep);
      expect(
        restored.readAreasBetween(_day, _day)[_day]!['sport']!.duration,
        15,
      );
      expect(
        restored.readAreasBetween(_day, _day)[_day]!['sport']!.note,
        'manual',
      );
      expect(restored.readAreasBetween(_day, _next), isNot(contains(_next)));
    },
  );

  late JournalTestClient phone, mac;
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    phone = JournalTestClient(a, b)..healthDays = true;
    mac = JournalTestClient(b, a)..healthDays = true;
  });

  Future<void> enable() async {
    await phone.sync.enable();
    await mac.sync.enable();
  }

  test('upgrade repairs missing sleep once from the importing phone, preserving revisions', () async {
    final dir = Directory.systemTemp.createTempSync('health-upgrade-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final id = phone.id;
    JournalTestClient open() =>
        JournalTestClient(id, mac.id, directory: dir)..healthDays = true;
    phone.close();
    phone = open();
    phone.store.setHealthImportSettings(_profile, sleep: true, workouts: false);
    final dates = List.generate(9, (i) => DateTime(2026, 12, 31 - i * 2));
    phone.store.updateHealthDays(
      _profile,
      dates.last,
      dates.first,
      {for (final day in dates) day: _both},
      sleep: true,
      workouts: true,
    );
    await enable();
    final originals = {
      for (final record in phone.records)
        if (record.values()['area'] == 'sleep')
          record.values()['day']: record.encode(),
    };
    expect(originals, hasLength(dates.length));
    phone.close();
    // Model the earlier schema and an incomplete transfer with no pending job.
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    try {
      db.execute(
        'PRAGMA foreign_keys=ON; DELETE FROM sync_pending; DROP TABLE sync_workout_targets;',
      );
    } finally {
      db.close();
    }
    phone = open()..healthDays = false;
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.healthDays = true;
    await phone.sync.prepare();
    final recent = dates.take(7);
    expect(
      phone.records.map((r) => r.encode()),
      unorderedEquals(
        recent.map((day) => originals[day.toIso8601String().substring(0, 10)]),
      ),
    );
    await phone.send(mac);
    expect(mac.store.healthDays(_profile, dates.last, dates.first), {
      for (final day in recent) day: _sleep,
    });
    phone.close();
    phone = open();
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
  });

  test('Only current profile totals reach a compatible peer, with no duplicate delivery', () async {
    _write(phone.store, _sleep, profile: 'local');
    _write(phone.store, _sleep, profile: SyncChange.uuid());
    await enable();
    expect(phone.packets, isEmpty);
    _write(phone.store, _both);
    await phone.sync.prepare();
    expect(phone.records.map((r) => r.kind), ['healthDay', 'healthDay']);
    final originals = phone.records.toList();
    for (final r in originals) {
      expect(r.values().keys, unorderedEquals(['day', 'area', 'summary']));
      final values = r.values();
      expect(values['day'], '2026-12-31');
      expect(
        values['summary'],
        values['area'] == 'sleep'
            ? '{"night":26460000,"nap":1140000}'
            : '{"workouts":{"walking":1200000,"running":2430000}}',
      );
    }
    await phone.send(mac);
    expect(_read(mac.store), _both);
    expect(_read(mac.store, 'local'), isNull);
    expect(mac.store.healthImportSettings(), isNull);
    expect(mac.store.healthChanges.value, 2);
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    _write(phone.store, _both);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);

    const change = HealthDaySummary(
      workouts: {WorkoutKind.yoga: Duration(minutes: 30)},
    );
    _write(phone.store, change, sleep: false);
    await phone.sync.prepare();
    expect(phone.records.single.values()['area'], 'sport');
    await phone.send(mac);
    expect(_read(mac.store), _sleep.copyWith(workouts: change.workouts));
    _write(phone.store, null, workouts: false);
    await phone.sync.prepare();
    final removed = phone.records.single;
    expect(removed.deleted, isTrue);
    expect(removed.values()['summary'], isNull);
    await phone.send(mac);
    expect(_read(mac.store), change);
    for (final r in originals) {
      expect(
        await mac.sync.receive(phone.id, SyncChange.uuid(), r.bytes()),
        isTrue,
      );
    }
    expect(_read(mac.store), change);
    _write(phone.store, _both);
    await phone.send(mac);
    expect(_read(mac.store), _both);
  });

  test('A missing feature or disabled area entries blocks sending and backfills on upgrade', () async {
    phone.healthDays = false;
    _write(phone.store, _both);
    await enable();
    expect(phone.records, isEmpty);
    phone.sync.setCategories({SyncCategory.areas});
    phone.healthDays = true;
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.sync.setCategories({SyncCategory.areas, SyncCategory.entries});
    await phone.send(mac);
    expect(_read(mac.store), _both);
    phone.healthDays = false;
    _write(phone.store, null);
    await phone.sync.prepare();
    expect(phone.records, isEmpty);
    phone.healthDays = true;
    await phone.send(mac);
    expect(_read(mac.store), isNull);
  });

  test('Receivers reject unsupported records, forged dates, raw samples and mixed summaries', () async {
    _write(phone.store, _sleep);
    await enable();
    final record = phone.records.single;
    Future<bool> accept(JournalRecord r) =>
        mac.sync.receive(phone.id, SyncChange.uuid(), r.bytes());
    mac.healthDays = false;
    expect(await accept(record), isFalse);
    mac.healthDays = true;
    mac.sync.setCategories({SyncCategory.areas});
    expect(await accept(record), isFalse);
    mac.sync.setCategories({SyncCategory.areas, SyncCategory.entries});
    for (final patch in [
      {'day': '2026-12-32'},
      {'day': '2026-12-30'},
      {'area': 'work'},
      {'summary': '{"night":60,"source":"private"}'},
      {'summary': '{"workouts":{"running":6000}}'},
      {'summary': '{"night":-1}'},
      {'summary': '{}'},
      {'summary': null},
    ]) {
      expect(await accept(record.edit(phone.id, patch)), isFalse);
    }
    expect(_read(mac.store), isNull);
    expect(await accept(record), isTrue);
    expect(_read(mac.store), _sleep);
  });

  final activities = HealthDaySummary.fromWorkouts(const [
    (kind: WorkoutKind.running, duration: Duration(minutes: 20)),
    (kind: WorkoutKind.walking, duration: Duration(minutes: 15)),
    (kind: WorkoutKind.running, duration: Duration(minutes: 25)),
  ]);

  test('workout detail is backfilled only for upgraded peers and never doubles a total', () async {
    await enable();
    _write(phone.store, activities);
    await phone.sync.prepare();
    expect(phone.records.single.kind, 'healthDay');
    await phone.send(mac);
    expect(_read(mac.store)!.workoutSessions, hasLength(2));
    expect(_read(mac.store)!.sport, const Duration(hours: 1));
    phone.workoutSessions = true;
    mac.workoutSessions = true;
    await mac.sync.prepare();
    await phone.sync.prepare();
    final record = phone.records.single;
    expect(record.kind, 'workoutDay');
    expect(
      record.values()['summary'],
      '[["running",1200000],["walking",900000],["running",1500000]]',
    );
    await phone.send(mac);
    expect(_read(mac.store), activities);
    expect(_read(mac.store)!.sport, const Duration(hours: 1));
    expect(_read(mac.store)!.walk, const Duration(minutes: 15));
    await mac.sync.prepare();
    expect(mac.records, isEmpty);
    final changed = HealthDaySummary.fromWorkouts(
      activities.workoutSessions.reversed,
    );
    _write(phone.store, changed);
    await phone.sync.prepare();
    expect(phone.records.single.kind, 'workoutDay');
    await phone.send(mac);
    expect(_read(mac.store)!.workoutSessions, changed.workoutSessions);
    _write(phone.store, null);
    await phone.sync.prepare();
    expect(phone.records, hasLength(2));
    for (final item in phone.records) {
      expect(item.deleted, isTrue);
      expect(item.values()['summary'], isNull);
    }
    await phone.send(mac);
    expect(_read(mac.store), isNull);
    expect(
      await mac.sync.receive(phone.id, SyncChange.uuid(), record.bytes()),
      isTrue,
    );
    expect(_read(mac.store), isNull);
  });

  test('out-of-order sessions require matching totals and reject raw data and missing consent', () async {
    phone.workoutSessions = true;
    mac.workoutSessions = true;
    await enable();
    _write(phone.store, activities);
    await phone.sync.prepare();
    final details = phone.records.singleWhere((r) => r.kind == 'workoutDay');
    final total = phone.records.singleWhere((r) => r.kind == 'healthDay');
    Future<bool> accept(JournalRecord record) =>
        mac.sync.receive(phone.id, SyncChange.uuid(), record.bytes());
    mac.healthDays = false;
    expect(await accept(details), isFalse);
    mac.healthDays = true;
    mac.workoutSessions = false;
    expect(await accept(details), isFalse);
    mac.workoutSessions = true;
    mac.sync.setCategories({SyncCategory.areas});
    expect(await accept(details), isFalse);
    mac.sync.setCategories({SyncCategory.areas, SyncCategory.entries});
    for (final patch in [
      {'day': '2027-01-02'},
      {'summary': '[["walking",300, "private"],["walking",600]]'},
      {'summary': '[["running",300],["running",0]]'},
      {'summary': '[]'},
      {'summary': null},
    ]) {
      expect(await accept(details.edit(phone.id, patch)), isFalse);
    }
    expect(await accept(details), isTrue);
    expect(_read(mac.store), isNull);
    expect(await accept(total), isTrue);
    expect(_read(mac.store)!.workoutSessions, activities.workoutSessions);
  });

  test(
    'Concurrent imports converge without summing two device estimates',
    () async {
      _write(phone.store, _sleep);
      _write(mac.store, const HealthDaySummary(night: Duration(hours: 8)));
      await enable();
      await phone.send(mac);
      await mac.send(phone);
      await phone.send(mac);
      expect(_read(mac.store), _read(phone.store));
      expect(
        _read(mac.store)!.sleep,
        anyOf(_sleep.sleep, const Duration(hours: 8)),
      );
      expect(phone.sync.conflicts, isEmpty);
      expect(mac.sync.conflicts, isEmpty);
    },
  );
}
