import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

final _day = DateTime(2026, 12, 27);
const _entry = (mood: 4, note: 'Saved yesterday');
final _all = SyncCategory.values.toSet();

typedef _Packet = (String, Uint8List);

class _Client {
  _Client({Directory? dir}) {
    _open(dir);
    addTearDown(_close);
  }

  void _close() {
    sync.close();
    store.close();
  }

  void restart() {
    final dir = store.supportDirectory!;
    _close();
    packets.clear();
    _open(dir);
  }

  void _open(Directory? dir) {
    store = dir == null ? JournalStore.memory() : JournalStore.open(dir);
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
      supportsPreferences: (_) => supportsPreferences,
      supportsHolidayPreferences: (_) => true,
      supportsNoteFolders: (_) => supportsNoteFolders,
      supportsNoteSort: (_) => true,
      supportsNoteFolderColors: (_) => true,
      supportsAttachments: (_) => true,
      peerCategories: (_) => remote,
      seal: (_, op, bytes) async {
        packets.add((op, Uint8List.fromList(bytes)));
        onSeal?.call();
        return Uint8List(40);
      },
    );
  }

  static final _profile = SyncChange.uuid();
  final id = SyncChange.uuid();
  late JournalStore store;
  late JournalSync sync;
  late _Client peer;
  bool supportsPreferences = true;
  bool supportsNoteFolders = true;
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

  Database persistMac() {
    final dir = Directory.systemTemp.createTempSync('denoti-category-route-');
    addTearDown(() => dir.deleteSync(recursive: true));
    mac = _Client(dir: dir)..peer = phone;
    phone.peer = mac;
    final db = sqlite3.open('${dir.path}/denoti.sqlite');
    addTearDown(db.close);
    db.execute('PRAGMA foreign_keys=ON');
    return db;
  }

  List<String> dataKinds() => [
    for (final (_, bytes) in mac.packets)
      JournalRecord.decode(utf8.decode(bytes)).kind,
  ];

  Iterable<String> pendingIds(Database db) => db
      .select('SELECT operation_id FROM sync_pending')
      .map((row) => row['operation_id'] as String);

  void confirmDelivery(Database db) {
    // The fake transport applies changes but has no receipt handler.
    db.execute('DELETE FROM sync_pending');
    expect(mac.sync.pendingCount, 0);
  }

  for (final shareNotes in [true, false]) {
    test(
      'A stale note before C1 queues a deletion and ${shareNotes ? 'releases it on consent' : 'drops it on opt-out'}',
      () async {
        final db = persistMac();
        final tablet = _Client()..peer = mac;
        mac.peer = tablet;
        phone.peer = tablet;
        tablet.store.saveNote(
          title: 'Shared',
          body: 'Before deletion',
          links: const NoteLinks(),
        );
        await enable();
        await tablet.sync.enable();
        await tablet.send();
        tablet.peer = phone;
        await tablet.send();
        phone.store.deleteNote(phone.store.notes().single.id);
        await phone.send();
        expect(tablet.store.notes(), isEmpty);
        expect(mac.store.notes().single.title, 'Shared');

        // On their first direct route the Mac already submitted a stale note.
        // Disabling notes can withdraw the upload, not a copy already in flight.
        mac.peer = phone;
        mac.remote = 'v1';
        await mac.sync.prepare();
        expect(dataKinds(), ['note']);
        final (op, live) = mac.packets.removeAt(0);
        final disabled = shareNotes ? SyncCategory.alarms : SyncCategory.notes;
        mac.sync.setCategories(_all.difference({disabled}));
        await mac.sync.prepare();
        final choice = mac.packets.single;
        final mask = shareNotes ? '1eff' : '1fef';
        expect(utf8.decode(choice.$2), 'C1/${mac.sync.categoryToken}/$mask/0');
        expect(
          db
              .select('SELECT operation_id FROM sync_pending ORDER BY sequence')
              .map((row) => row['operation_id']),
          [if (shareNotes) op, choice.$1],
        );

        phone.peer = mac;
        phone.remote = mac.sync.categoryToken;
        await phone.sync.prepare();
        final request = phone.packets.single;
        expect(utf8.decode(request.$2), 'C1/v1/1fff/1');
        expect(phone.sync.pendingFor(mac.id), 1);
        for (var i = 0; i < 2; i++) {
          expect(await phone.sync.receive(mac.id, op, live), isTrue);
          await phone.sync.prepare();
          expect(phone.sync.pendingFor(mac.id), 2);
          expect(phone.packets, [request]);
        }
        expect(phone.store.notes(), isEmpty);

        await mac.send();
        await phone.sync.prepare();
        if (shareNotes) {
          expect(phone.packets, hasLength(2));
          final reply = JournalRecord.decode(
            utf8.decode(phone.packets.last.$2),
          );
          expect(reply.id, JournalRecord.decode(utf8.decode(live)).id);
          expect(reply.deleted, isTrue);
        } else {
          expect(phone.sync.pendingFor(mac.id), 1);
          expect(phone.packets, [request]);
        }
        await phone.send();
        await mac.send();
        await phone.sync.prepare();
        expect(phone.packets, isEmpty);
        expect(mac.store.notes(), shareNotes ? isEmpty : hasLength(1));
        expect(phone.sync.conflicts, isEmpty);
        expect(mac.sync.conflicts, isEmpty);
      },
    );
  }

  test(
    'A revised remote choice seeds only the newly shared category',
    () async {
      final db = persistMac();
      final before = 'v1.${'a' * 32}', after = 'v1.${'b' * 32}';
      mac.remote = before;
      mac.store
        ..save(_day, _entry)
        ..setLanguage('uk');
      await enable();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      expect(
        await mac.control('C1/$before/1ffe/0'),
        isTrue,
      ); // All except days.
      await mac.send();
      expect(phone.store.language, 'uk');
      expect(phone.store.readBetween(_day, _day), isEmpty);
      confirmDelivery(db);

      mac.remote = after;
      await mac.sync.prepare();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      expect(await mac.control('C1/$after/1fff/0'), isTrue);
      await mac.sync.prepare();
      expect(dataKinds(), ['day']);
      await mac.send();
      expect(phone.store.readBetween(_day, _day), {_day: _entry});
    },
  );

  test(
    'A new remote token holds edits without replaying unchanged history',
    () async {
      final db = persistMac();
      final previous = _day.subtract(const Duration(days: 1));
      mac.remote = 'v1';
      mac.store
        ..save(previous, _entry)
        ..save(_day, _entry)
        ..setLanguage('uk');
      await enable();
      await mac.send();
      expect(phone.store.language, 'uk');
      expect(phone.store.readBetween(previous, _day), {
        previous: _entry,
        _day: _entry,
      });
      confirmDelivery(db);

      final token = 'v1.${'a' * 32}';
      mac.remote = token;
      await mac.sync.prepare();
      expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
      mac.packets.clear();
      const edited = (mood: 5, note: 'While waiting');
      mac.store.save(_day, edited);
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      expect(
        await mac.control('C1/$token/1eff/0'),
        isTrue,
      ); // All except alarms.
      await mac.sync.prepare();
      expect(dataKinds(), ['day']);
      await mac.send();
      expect(phone.store.readBetween(previous, _day), {
        previous: _entry,
        _day: edited,
      });
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test('Losing the advertised token on a server restart does not lift a verified restriction', () async {
    phone.sync.setCategories(_all.difference({SyncCategory.alarms}));
    mac.remote = phone.sync.categoryToken;
    phone.remote = mac.sync.categoryToken;
    AlarmDraft alarm(int minutes) => AlarmDraft(
      title: 'Wake',
      start: _day,
      minutes: minutes,
      rule: Recurrence(unit: RepeatUnit.day),
    );
    final id = mac.store.addAlarm(alarm(420));
    await enable();
    await mac.send();
    await phone.send();
    await mac.send();
    expect(mac.sync.canSendAlarmTo(phone.id), isFalse);
    expect(phone.store.alarms(), isEmpty);

    // The roster loses its in-memory advertisements before the phone returns.
    mac.remote = null;
    mac.store
      ..updateAlarm(id, alarm(480))
      ..save(_day, _entry);
    await mac.sync.prepare();
    expect(dataKinds(), ['day']);
    await mac.send();
    expect(phone.store.readBetween(_day, _day)[_day], _entry);
    expect(mac.sync.canSendAlarmTo(phone.id), isFalse);
    expect(phone.store.alarms(), isEmpty);

    phone.sync.setCategories(_all);
    mac.remote = phone.sync.categoryToken;
    await mac.send();
    await phone.send();
    await mac.send();
    expect(phone.store.alarms().single.draft.minutes, 480);
    expect(phone.store.alarmRevision, 1);
    expect(mac.sync.canSendAlarmTo(phone.id), isTrue);
  });

  test(
    'Rejoining reminders restores all four schedules independently of alarms',
    () async {
      const journal = JournalReminder(evening: true);
      final daily = Recurrence(unit: RepeatUnit.day);
      mac.store
        ..setJournalReminder(journal, sound: 'silent')
        ..addReminder(
          ReminderDraft(title: 'Read', start: _day, times: [720], rule: daily),
        )
        ..addPlan(
          PlanDraft(title: 'Walk', start: _day, minutes: 960, notifyBefore: 10),
        )
        ..saveWeeklyGoal(
          _day,
          const GoalRule(
            name: 'Focus',
            areaId: 'work',
            target: 2,
            weekdays: 5,
            reminderMinutes: 690,
          ),
        )
        ..addAlarm(
          AlarmDraft(title: 'Wake', start: _day, minutes: 420, rule: daily),
        );
      final noAlarms = _all.difference({SyncCategory.alarms});
      phone.sync.setCategories(noAlarms.difference({SyncCategory.reminders}));
      phone.remote = mac.sync.categoryToken;
      mac.remote = phone.sync.categoryToken;
      await enable();

      Future<void> negotiate() async {
        mac.remote = phone.sync.categoryToken;
        await mac.send();
        await phone.send();
        await mac.send();
      }

      await negotiate();
      final plan = phone.store.plansBetween(_day, _day).single;
      final goal = phone.store.weeklyGoals(_day).single;
      expect(plan.plan.notifyBefore, isNull);
      expect(goal.rule.weekdays, 0);
      expect(phone.store.journalReminder.enabled, isFalse);
      expect(phone.store.reminders(), isEmpty);
      expect(phone.store.alarms(), isEmpty);

      phone.sync.setCategories(noAlarms);
      await negotiate();
      final updated = phone.store.plansBetween(_day, _day).single;
      final rule = phone.store.weeklyGoals(_day).single;
      expect(updated.id, plan.id);
      expect(updated.plan.notifyBefore, 10);
      expect(rule.id, goal.id);
      expect(rule.rule.weekdays, 5);
      expect(rule.rule.reminderMinutes, 690);
      expect(phone.store.journalReminder, journal);
      expect(phone.store.reminders().single.draft.times, [720]);
      expect(phone.store.alarms(), isEmpty);

      phone.sync.setCategories(_all);
      await negotiate();
      expect(phone.store.shouldRingAlarm(phone.store.alarms().single), isFalse);
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isTrue);
      for (final client in [phone, mac]) {
        expect(client.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'Pending choices hold day text but respect separate attachment consent',
    () async {
      phone.sync.setCategories(_all.difference({SyncCategory.day}));
      mac.remote = phone.sync.categoryToken;
      phone.remote = mac.sync.categoryToken;
      final voice = Uint8List.fromList([1, 2, 3]);
      final ink = Uint8List.fromList([4, 5]);
      mac.store.saveDay(
        _day,
        _entry,
        {},
        attachments: [
          DayAttachment.create(AttachmentKind.voice, voice, durationMs: 1000),
          DayAttachment.create(AttachmentKind.ink, ink),
        ],
      );
      await enable();
      await mac.send();
      expect(phone.store.readAttachments(_day, _day), isEmpty);
      expect(phone.store.readBetween(_day, _day), isEmpty);

      // Delay the phone's C1 reply until after both file opt-ins.
      for (final client in [phone, mac]) {
        client.sync.setAttachmentsEnabled(true);
      }
      await mac.send();
      final files = phone.store.readAttachments(_day, _day)[_day]!;
      expect(files, hasLength(2));
      for (final file in files) {
        expect(
          phone.store.attachmentBytes(file),
          file.kind == AttachmentKind.voice ? voice : ink,
        );
      }
      await phone.send();
      await mac.send();
      expect(phone.store.readBetween(_day, _day)[_day], (mood: null, note: ''));
      expect(phone.store.readAttachments(_day, _day)[_day], hasLength(2));
      expect(phone.sync.conflicts, isEmpty);
    },
  );

  test(
    'Disabling empty alarms preserves pre-78 day and plan operations',
    () async {
      final db = persistMac();
      mac.store
        ..save(_day, _entry)
        ..addPlan(PlanDraft(title: 'Walk', start: _day, minutes: 960));
      await enable();
      expect(dataKinds(), unorderedEquals(['day', 'plan']));
      final ids = mac.packets.map((packet) => packet.$1).toSet();
      db.execute('DELETE FROM sync_category_packets');
      mac.packets.clear();

      mac.sync.setCategories(_all.difference({SyncCategory.alarms}));
      await mac.sync.prepare();
      expect(pendingIds(db), unorderedEquals(ids));
      expect(mac.packets, isEmpty);
      expect(mac.sync.pendingCount, 2);
    },
  );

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

  test('A category re-enabled before its format returns keeps only allowed changes', () async {
    final db = persistMac();
    mac.store.setLanguage('uk');
    await enable();
    await mac.send();
    confirmDelivery(db);

    mac.supportsPreferences = false;
    await mac.sync.prepare();
    mac.sync.setCategories({});
    mac.store
      ..setLanguage('pl')
      ..save(_day, _entry);
    await mac.sync.prepare();
    mac.sync.setCategories({SyncCategory.preferences});
    await mac.sync.prepare();
    expect(mac.packets, isEmpty);
    expect(mac.sync.pendingCount, 0);
    expect(phone.store.language, 'uk');

    mac.supportsPreferences = true;
    await mac.sync.prepare();
    expect(dataKinds(), ['preference']);
    await mac.send();
    expect(phone.store.language, 'pl');
    expect(phone.store.readBetween(_day, _day), isEmpty);
  });

  test(
    'A stale folder received while paused gets only its deletion on resume',
    () async {
      final db = persistMac();
      final tablet = _Client()..peer = mac;
      mac.peer = tablet;
      phone.peer = tablet;
      final deleted = tablet.store.createNoteFolder('Deleted');
      tablet.store.createNoteFolder('Kept');
      await enable();
      await tablet.sync.enable();
      await tablet.send();
      tablet.peer = phone;
      await tablet.send();
      tablet.peer = mac;
      mac.store.deleteNoteFolder(deleted);
      await mac.send();

      // The first direct baseline omits deletions unknown to this peer.
      mac.peer = phone;
      phone.peer = mac;
      await mac.send();
      confirmDelivery(db);
      expect(phone.store.noteFolders(), hasLength(2));
      mac.supportsNoteFolders = false;
      await mac.sync.prepare();
      await phone.send();
      await mac.sync.prepare();
      expect(mac.packets, isEmpty);
      expect(mac.sync.pendingCount, 0);
      expect(mac.store.noteFolders().single.name, 'Kept');

      mac.supportsNoteFolders = true;
      await mac.sync.prepare();
      expect(dataKinds(), ['noteFolder']);
      expect(
        JournalRecord.decode(utf8.decode(mac.packets.single.$2)).deleted,
        isTrue,
      );
      await mac.send();
      expect(phone.store.noteFolders().single.name, 'Kept');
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
    'Folder colors and sorting stay separate from theme and calendar consent',
    () async {
      mac.store.setSyncCategories({SyncCategory.preferences});
      mac.store.createNoteFolder('Work', color: 1);
      mac.store
        ..setNoteSort('all', NoteSort.name)
        ..setThemeKey('matcha')
        ..setHolidayCalendarRegion('GB-WLS')
        ..setHolidayThemesEnabled(true);
      await enable();
      expect(
        dataKinds(),
        unorderedEquals([
          'preference',
          'holidayPreference',
          'holidayPreference',
        ]),
      );
      await mac.send();
      expect(phone.store.themeKey, 'matcha');
      expect(phone.store.holidayPreferences, mac.store.holidayPreferences);
      expect(phone.store.noteFolders(), isEmpty);
      expect(phone.store.noteSortPreferences(), isEmpty);

      mac.sync.setCategories(_all.difference({SyncCategory.preferences}));
      mac.store
        ..setThemeKey('orbit')
        ..setHolidayCalendarRegion(null)
        ..setHolidayThemesEnabled(false);
      await mac.sync.prepare();
      expect(
        dataKinds(),
        unorderedEquals(['noteFolder', 'noteSort', 'noteFolderColor']),
      );
      await mac.send();
      expect(phone.store.noteFolders().single.color, 1);
      expect(phone.store.noteSortPreferences()['all']?.sort, NoteSort.name);
      expect(phone.store.themeKey, 'matcha');
      expect(phone.store.holidayCalendarRegion, 'GB-WLS');
      expect(phone.store.holidayThemesEnabled, isTrue);

      mac.sync.setCategories(_all);
      await mac.sync.prepare();
      expect(
        dataKinds(),
        unorderedEquals([
          'preference',
          'holidayPreference',
          'holidayPreference',
        ]),
      );
      await mac.send();
      expect(phone.store.themeKey, 'orbit');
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

  test('Format loss during sealing defers just the edit and lets other kinds drain', () async {
    final db = persistMac();
    mac.store
      ..setLanguage('uk')
      ..setThemeKey('matcha');
    await enable();
    await mac.send();
    confirmDelivery(db);

    mac.store.setLanguage('pl');
    mac.onSeal = () => mac.supportsPreferences = false;
    await mac.sync.prepare();
    expect(dataKinds(), ['preference']);
    expect(pendingIds(db), isEmpty);
    mac.packets.clear();
    mac.onSeal = null;
    mac.store.save(_day, _entry);
    await mac.send();
    confirmDelivery(db);
    expect(phone.store.readBetween(_day, _day), {_day: _entry});
    expect(phone.store.language, 'uk');

    mac.supportsPreferences = true;
    await mac.sync.prepare();
    expect(dataKinds(), ['preference']);
    await mac.send();
    expect(phone.store.language, 'pl');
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

  test('Pre-upgrade packets retain permitted preferences and withdraw disabled days', () async {
    final db = persistMac();
    mac.store
      ..setLanguage('uk')
      ..save(_day, _entry);
    await enable();
    expect(mac.sync.pendingCount, 2);
    final preference = mac.packets.singleWhere(
      (packet) =>
          JournalRecord.decode(utf8.decode(packet.$2)).kind == 'preference',
    );
    db.execute('DELETE FROM sync_category_packets');
    mac.sync.setCategories({SyncCategory.preferences});
    await mac.sync.prepare();
    expect(pendingIds(db), [preference.$1]);
    mac.packets.retainWhere((packet) => packet.$1 == preference.$1);
    await mac.send();
    expect(mac.sync.pendingCount, 1);
    expect(phone.store.language, 'uk');
    expect(phone.store.readBetween(_day, _day), isEmpty);
    mac.sync.setCategories(_all);
    await mac.send();
    expect(phone.store.readBetween(_day, _day), {_day: _entry});
  });

  for (final deleted in [false, true]) {
    test(
      'After a lost receipt C1 restores only the pending day ${deleted ? 'deletion' : 'edit'}',
      () async {
        final db = persistMac();
        mac.remote = phone.sync.categoryToken;
        phone.remote = mac.sync.categoryToken;
        final yesterday = _day.subtract(const Duration(days: 1));
        mac.store
          ..save(yesterday, _entry)
          ..save(_day, _entry);
        final note = mac.store.saveNote(
          title: 'Queued',
          body: 'Before',
          links: const NoteLinks(),
        );
        await enable();
        await mac.send();
        confirmDelivery(db);
        final localId = phone.store.notes().single.id;

        const edited = (mood: 5, note: 'Queued day');
        if (deleted) {
          mac.store.deleteDay(_day);
        } else {
          mac.store.save(_day, edited);
        }
        mac.store.saveNote(
          id: note.id,
          title: note.title,
          body: 'After',
          links: note.links,
        );
        await mac.sync.prepare();
        expect(dataKinds(), unorderedEquals(['day', 'note']));
        final outbox = SyncOutbox.attached(
          db,
          profileId: _Client._profile,
          localDeviceId: mac.id,
        );
        addTearDown(outbox.close);
        final submitted = <String>{};
        final delivery = QueuedDelivery(outbox, phone.id, null);
        await delivery.flush(
          connected: () => true,
          settle: () async => true,
          submit: (id, _) async {
            submitted.add(id);
            if (submitted.length == 2) return null;
            return SubmissionResult.queued(
              DateTime.now().add(const Duration(days: 1)),
            );
          },
          schedule: () {},
        );
        expect(outbox.queuedCount, 1);
        expect(delivery.stalled, isTrue);

        phone.sync.setCategories(_all.difference({SyncCategory.notes}));
        mac.remote = phone.sync.categoryToken;
        mac.restart();
        await mac.sync.prepare();
        expect(utf8.decode(mac.packets.single.$2), 'C1/v1/1fff/1');
        expect(pendingIds(db), [mac.packets.single.$1]);
        expect(submitted, hasLength(2));
        for (final id in submitted) {
          expect(outbox.clearReplacement(phone.id, id), isTrue);
        }
        await mac.send();
        // Restart again before the remote selection reaches the sender.
        mac.restart();
        await phone.send();
        await mac.sync.prepare();
        expect(dataKinds(), ['day']);
        expect(
          JournalRecord.decode(utf8.decode(mac.packets.single.$2)).deleted,
          deleted,
        );
        await mac.send();
        expect(phone.store.readBetween(yesterday, _day), {
          yesterday: _entry,
          if (!deleted) _day: edited,
        });
        expect(phone.store.notes().single.body, 'Before');
        confirmDelivery(db);

        phone.sync.setCategories(_all);
        mac.remote = phone.sync.categoryToken;
        await mac.send();
        await phone.send();
        await mac.sync.prepare();
        expect(dataKinds(), ['note']);
        await mac.send();
        expect(phone.store.notes().single.id, localId);
        expect(phone.store.notes().single.body, 'After');
        expect(phone.sync.conflicts, isEmpty);
        expect(mac.sync.conflicts, isEmpty);
      },
    );
  }

  for (final legacy in [true, false]) {
    test(
      'C1 limits fallback to the category with an ${legacy ? 'unindexed' : 'expired'} packet',
      () async {
        final db = persistMac();
        mac.remote = phone.sync.categoryToken;
        phone.remote = mac.sync.categoryToken;
        final previous = _day.subtract(const Duration(days: 1));
        mac.store
          ..save(previous, _entry)
          ..save(_day, _entry)
          ..saveNote(title: 'Unchanged', body: 'One', links: const NoteLinks());
        final note = mac.store.saveNote(
          title: 'Edited',
          body: 'Two',
          links: const NoteLinks(),
        );
        await enable();
        await mac.send();
        confirmDelivery(db);
        const edit = (mood: 5, note: 'Revised');
        mac.store.save(_day, edit);
        await mac.sync.prepare();
        final dayOp = mac.packets.single.$1;
        if (legacy) {
          // Reopen a database with category flags but no per-record index.
          db.execute('DROP TABLE sync_category_records');
        }
        mac.restart();
        mac.store.saveNote(
          id: note.id,
          title: note.title,
          body: 'Three',
          links: note.links,
        );
        await mac.sync.prepare();
        expect(dataKinds(), ['note']);
        if (!legacy) {
          db.execute(
            'UPDATE sync_pending SET queued_until=1 WHERE operation_id=?',
            [dayOp],
          );
        }
        phone.sync.setCategories(_all.difference({SyncCategory.alarms}));
        mac.remote = phone.sync.categoryToken;
        mac.packets.clear();
        await mac.send();
        await phone.send();
        await mac.sync.prepare();
        expect(dataKinds(), unorderedEquals(['day', 'day', 'note']));
        await mac.send();
        expect(phone.store.readBetween(previous, _day), {
          previous: _entry,
          _day: edit,
        });
        expect(
          phone.store.notes().map((n) => n.body),
          unorderedEquals(['One', 'Three']),
        );
        confirmDelivery(db);
        expect(db.select('SELECT 1 FROM sync_category_records'), isEmpty);
        expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      },
    );
  }

  test(
    'C1 coalesces pending fragments and revisions of a single note',
    () async {
      final db = persistMac();
      mac.remote = phone.sync.categoryToken;
      phone.remote = mac.sync.categoryToken;
      mac.store.saveNote(
        title: 'Unchanged',
        body: 'Keep',
        links: const NoteLinks(),
      );
      final note = mac.store.saveNote(
        title: 'Long',
        body: 'Original',
        links: const NoteLinks(),
      );
      await enable();
      await mac.send();
      confirmDelivery(db);
      final localId = phone.store
          .notes()
          .singleWhere((n) => n.title == note.title)
          .id;
      Future<void> revise(String body) async {
        mac.store.saveNote(
          id: note.id,
          title: note.title,
          body: body,
          links: note.links,
        );
        await mac.sync.prepare();
      }

      await revise('a' * 160000);
      final fragments = mac.packets.length;
      expect(fragments, greaterThan(1));
      final (op, bytes) = mac.packets.removeAt(0);
      expect(await phone.sync.receive(mac.id, op, bytes), isTrue);
      db.execute('DELETE FROM sync_pending WHERE operation_id=?', [op]);
      final latest = 'b' * 160000;
      await revise(latest);
      expect(pendingIds(db), hasLength(2 * fragments - 1));
      phone.sync.setCategories(_all.difference({SyncCategory.alarms}));
      mac.remote = phone.sync.categoryToken;
      mac.restart();
      await mac.send();
      await phone.send();
      await mac.sync.prepare();
      expect(mac.packets, hasLength(fragments));
      await mac.send();
      expect(
        phone.store.notes().singleWhere((n) => n.id == localId).body,
        latest,
      );
      expect(phone.store.notes(), hasLength(2));
      expect(phone.sync.conflicts, isEmpty);
      confirmDelivery(db);
    },
  );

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
