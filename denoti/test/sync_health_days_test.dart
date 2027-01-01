import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/health/workout_import.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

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
