import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final _day = DateTime(2026, 12, 27);
const _entry = (mood: 4, note: 'Saved yesterday');
final _all = SyncCategory.values.toSet();

typedef _Packet = (String, Uint8List);

class _Client {
  _Client({Directory? dir})
    : store = dir == null ? JournalStore.memory() : JournalStore.open(dir) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [peer.id],
      supportsAppRules: (_) => true,
      supportsAreaEntries: (_) => true,
      supportsGoals: (_) => true,
      supportsReminders: (_) => true,
      supportsAlarms: (_) => true,
      supportsCounter: (_) => true,
      supportsRelationships: (_) => true,
      supportsPreferences: (_) => true,
      supportsHolidayPreferences: (_) => true,
      supportsAttachments: (_) => true,
      peerCategories: (_) => remote,
      seal: (_, op, bytes) async {
        packets.add((op, Uint8List.fromList(bytes)));
        onSeal?.call();
        return Uint8List(40);
      },
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
  }
  static final _profile = SyncChange.uuid();
  final id = SyncChange.uuid();
  final JournalStore store;
  late final JournalSync sync;
  late _Client peer;
  String? remote;
  void Function()? onSeal;
  final packets = <_Packet>[];

  Future<void> send() async {
    await sync.prepare();
    for (final (op, bytes) in packets) {
      for (var i = 0; i < 2; i++) {
        expect(await peer.sync.receive(id, op, bytes), isTrue);
      }
    }
    packets.clear();
  }

  Future<bool> control(String value) =>
      sync.receive(peer.id, SyncChange.uuid(), utf8.encode(value));
}

void main() {
  late _Client mac, phone;
  setUp(() {
    mac = _Client();
    phone = _Client();
    mac.peer = phone;
    phone.peer = mac;
  });
  Future<void> enable() async {
    await mac.sync.enable();
    await phone.sync.enable();
  }

  test(
    'All journal kinds have exactly one category or separate file consent',
    () {
      expect([
        for (final c in _all) ...c.kinds,
        'attachment',
      ], unorderedEquals(journalFields.keys));
      expect(SyncCategory.allowed(_all), _all);
      expect(SyncCategory.allowed(_all.difference({SyncCategory.areas})), {
        SyncCategory.day,
        SyncCategory.preferences,
        SyncCategory.counter,
        SyncCategory.alarms,
      });
      expect(
        SyncCategory.allowed({
          SyncCategory.areas,
          SyncCategory.goals,
          SyncCategory.reminders,
        }),
        {SyncCategory.areas, SyncCategory.goals},
      );
    },
  );

  test(
    'The pre-login choice survives restart and global sync opt-out',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-categories-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final first = JournalStore.open(dir);
      expect(first.syncCategories, _all);
      expect(first.syncCategoryToken, 'v1');
      first.save(_day, _entry);
      first.setSyncCategories({});
      final token = first.syncCategoryToken;
      expect(token, isNot('v1'));
      expect(first.hasSyncEnabled, isFalse);
      first.close();
      final app = _Client(dir: dir)..peer = phone;
      expect(app.sync.categories, isEmpty);
      expect(app.sync.categoryToken, token);
      await app.sync.enable();
      expect(app.packets, isEmpty);
      expect(app.sync.attachmentsEnabled, isFalse);
      app.sync.setAttachmentsEnabled(true);
      await app.sync.disable();
      await app.sync.enable();
      expect(app.sync.categories, isEmpty);
      expect(app.sync.attachmentsEnabled, isFalse);
      expect(app.store.readBetween(_day, _day), {_day: _entry});
      expect(app.packets, isEmpty);
      app.sync.setCategories({SyncCategory.day});
      await app.sync.prepare();
      expect(
        JournalRecord.decode(utf8.decode(app.packets.single.$2)).kind,
        'day',
      );
    },
  );

  test(
    'Disabling withdraws just matching sealed work even for legacy peers',
    () async {
      mac.store
        ..save(_day, _entry)
        ..setLanguage('uk');
      await enable();
      expect(mac.sync.pendingCount, 2);
      mac.packets.clear();
      mac.sync.setCategories({SyncCategory.preferences});
      expect(mac.sync.pendingCount, 1);
      expect(mac.sync.canSendAlarmTo(phone.id), isFalse);
      expect(mac.sync.hasAppRulePeers, isFalse);
      mac.store.save(_day, (mood: 2, note: 'New'));
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      mac.sync.setCategories(_all);
      expect(mac.sync.canSendAlarmTo(phone.id), isTrue);
      expect(mac.sync.hasAppRulePeers, isTrue);
      await mac.send();
      expect(phone.store.readBetween(_day, _day)[_day]?.note, 'New');
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
    },
  );

  test(
    'The preferences category controls holiday settings on both peers',
    () async {
      mac.store
        ..setHolidayCalendarRegion('UA')
        ..setHolidayThemesEnabled(true);
      phone.store.setSyncCategories(
        _all.difference({SyncCategory.preferences}),
      );
      await enable();
      expect(mac.packets, hasLength(2));
      for (final (op, data) in mac.packets) {
        expect(await phone.sync.receive(mac.id, op, data), isFalse);
      }
      expect(phone.store.holidayThemesEnabled, isNull);
      expect(phone.store.hasHolidayCalendarRegion, isFalse);
      phone.sync.setCategories(_all);
      await mac.send();
      expect(phone.store.holidayPreferences, mac.store.holidayPreferences);

      mac.sync.setCategories(_all.difference({SyncCategory.preferences}));
      mac.store
        ..setHolidayCalendarRegion(null)
        ..setHolidayThemesEnabled(false);
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      expect(mac.sync.pendingCount, 0);
      mac.sync.setCategories(_all);
      await mac.send();
      expect(phone.store.holidayPreferences, (
        enabled: false,
        region: null,
        hasRegion: true,
      ));
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'A peer has to opt in before it receives the current holiday settings',
    () async {
      final a = 'v1.${'a' * 32}', b = 'v1.${'b' * 32}';
      mac.remote = a;
      mac.store.setHolidayCalendarRegion('UA');
      await enable();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      expect(await mac.control('C1/$a/fff/0'), isTrue);
      mac.store
        ..setHolidayThemesEnabled(true)
        ..setHolidayCalendarRegion('CA-QC');
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      mac.remote = b;
      await mac.sync.prepare();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      expect(await mac.control('C1/$b/1000/0'), isTrue);
      await mac.sync.prepare();
      expect(
        mac.packets.map(
          (packet) => JournalRecord.decode(utf8.decode(packet.$2)).values(),
        ),
        unorderedEquals([
          {'key': 'holidayRegion', 'value': 'CA-QC'},
          {'key': 'holidayEnabled', 'value': '1'},
        ]),
      );
    },
  );

  test('Local edits and deletions resume with the original identity', () async {
    final note = mac.store.saveNote(
      title: 'One',
      body: 'Before',
      links: const NoteLinks(),
    );
    await enable();
    await mac.send();
    final firstId = phone.store.notes().single.id;
    final without = _all.difference({SyncCategory.notes});
    mac.sync.setCategories(without);
    mac.store.saveNote(
      id: note.id,
      title: 'One',
      body: 'After',
      links: note.links,
    );
    await mac.send();
    expect(phone.store.notes().single.body, 'Before');
    mac.sync.setCategories(_all);
    await mac.send();
    expect(phone.store.notes().single.id, firstId);
    expect(phone.store.notes().single.body, 'After');
    mac.sync.setCategories(without);
    mac.store.deleteNote(note.id);
    await mac.send();
    expect(phone.store.notes().single.body, 'After');
    mac.sync.setCategories(_all);
    await mac.send();
    expect(phone.store.notes(), isEmpty);
    expect(phone.sync.conflicts, isEmpty);
  });

  test(
    'A choice changed during encryption cancels the in-flight job',
    () async {
      await enable();
      mac.store.save(_day, _entry);
      mac.onSeal = () => mac.sync.setCategories({});
      await mac.sync.prepare();
      expect(mac.packets, hasLength(1));
      expect(mac.sync.pendingCount, 0);
      mac.packets.clear();
      mac.onSeal = null;
      mac.sync.setCategories(_all);
      await mac.send();
      expect(phone.store.readBetween(_day, _day), {_day: _entry});
    },
  );

  test(
    'A missing or stale selection cannot replace a known restriction',
    () async {
      final a = 'v1.${'a' * 32}', b = 'v1.${'b' * 32}';
      mac.remote = a;
      mac.store
        ..save(_day, _entry)
        ..setLanguage('uk');
      await enable();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      for (final invalid in [
        'C1/v1/0/0',
        'C1/$a/4/0',
        'C1/$a/2000/0',
        'C1/$a/01/1',
        'C1/$a/1/3',
      ]) {
        expect(await mac.control(invalid), isFalse);
      }
      expect(await mac.control('C1/$a/1000/0'), isTrue);
      expect(await mac.control('C1/$a/1fff/0'), isFalse);
      await mac.sync.prepare();
      expect(
        JournalRecord.decode(utf8.decode(mac.packets.single.$2)).kind,
        'preference',
      );
      mac.packets.clear();
      mac.remote = b;
      await mac.sync.prepare();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      expect(await mac.control('C1/$b/0/0'), isTrue);
      expect(await mac.control('C1/$a/1000/0'), isTrue);
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      mac.remote = null;
      mac.store.setLanguage('pl');
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
    },
  );

  test(
    'Disabled records receive no receipt and can be retried after opt-in',
    () async {
      mac.store.save(_day, _entry);
      phone.store.setSyncCategories({});
      await enable();
      final (op, data) = mac.packets.single;
      expect(await phone.sync.receive(mac.id, op, data), isFalse);
      expect(phone.store.readBetween(_day, _day), isEmpty);
      phone.sync.setCategories({SyncCategory.day});
      await mac.send();
      expect(phone.store.readBetween(_day, _day), {_day: _entry});
    },
  );

  test('Counter data and relationship links are separate even on the same wire feature', () async {
    mac.store
      ..setTrackerSettings(const TrackerSettings(counter: true))
      ..saveCounter(_day, 2)
      ..addPlan(
        PlanDraft(
          title: 'Walk',
          start: _day,
          minutes: 960,
          areaId: 'love',
          rule: Recurrence(unit: RepeatUnit.once),
        ),
      )
      ..setSyncCategories(_all.difference({SyncCategory.counter}));
    await enable();
    await mac.send();
    expect(phone.store.plansBetween(_day, _day).single.plan.areaId, 'love');
    expect(phone.store.trackerSettings.counter, isFalse);
    expect(phone.store.readTracking(_day, _day), isEmpty);
    mac.sync.setCategories(_all.difference({SyncCategory.relationships}));
    await mac.send();
    expect(phone.store.trackerSettings.counter, isTrue);
    expect(phone.store.readTracking(_day, _day)[_day]?.count, 2);
    mac.sync.setCategories({});
    mac.store.saveCounter(_day, 5);
    await mac.send();
    expect(phone.store.readTracking(_day, _day)[_day]?.count, 2);
    mac.sync.setCategories(_all);
    await mac.send();
    expect(phone.store.plansBetween(_day, _day).single.plan.areaId, 'love');
    expect(phone.store.readTracking(_day, _day)[_day]?.count, 5);
  });

  test('Pre-upgrade packets without indexes are rebuilt only for selected categories', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-upgrade-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final app = _Client(dir: dir)..peer = phone;
    phone.peer = app;
    app.store
      ..setLanguage('uk')
      ..save(_day, _entry);
    await phone.sync.enable();
    await app.sync.enable();
    expect(app.sync.pendingCount, 2);
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    db.execute('DELETE FROM sync_category_packets');
    db.close();
    app.packets.clear();
    app.sync.setCategories({SyncCategory.preferences});
    await app.send();
    expect(app.sync.pendingCount, 1);
    expect(phone.store.language, 'uk');
    expect(phone.store.readBetween(_day, _day), isEmpty);
    app.sync.setCategories(_all);
    await app.send();
    expect(phone.store.readBetween(_day, _day), {_day: _entry});
  });

  test('A disabled large note leaves no new fragments on disk', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-parts-');
    addTearDown(() => dir.deleteSync(recursive: true));
    final app = _Client(dir: dir)..peer = mac;
    mac.peer = app;
    final body = 'A' * 160000;
    mac.store.saveNote(title: 'Long', body: body, links: const NoteLinks());
    app.store.setSyncCategories({SyncCategory.day});
    await app.sync.enable();
    await mac.sync.enable();
    expect(mac.packets.length, greaterThan(2));
    final db = sqlite3.open(
      '${dir.path}/denoti.sqlite',
      mode: OpenMode.readOnly,
    );
    addTearDown(db.close);
    for (final (op, data) in mac.packets) {
      expect(await app.sync.receive(mac.id, op, data), isFalse);
    }
    expect(db.select('SELECT 1 FROM sync_parts'), isEmpty);
    app.sync.setCategories(_all.difference({SyncCategory.day}));
    await mac.send();
    expect(app.store.notes().single.body, body);
    expect(db.select('SELECT 1 FROM sync_parts'), isEmpty);
  });
}
