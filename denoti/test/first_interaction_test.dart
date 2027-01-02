import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/sync_api.dart' show SyncHandshake;
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/alarm_screen.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

final _origin = Uri.https('example.invalid');

class _Session extends TrustedSession {
  _Session(this.offline)
    : super(
        api: TrustClient(origin: _origin),
        origin: _origin,
      );
  bool offline;
  final renewal = Completer<void>();
  final relay = Completer<RelayConnection>();
  int attempts = 0;

  @override
  String get profileId => '02222222-2222-4222-8222-222222222222';

  @override
  String get deviceId => '01111111-1111-4111-8111-111111111111';

  @override
  List<String> get verifiedPeerIds => const [
    '03333333-3333-4333-8333-333333333333',
  ];

  @override
  bool get trusted => !offline && renewal.isCompleted;

  @override
  Future<bool> restoreForQueue() async => true;

  Future<void> Function(String, Uint8List)? beforeSeal;

  @override
  Future<Uint8List> sealChange(String peer, String op, Uint8List bytes) async {
    if (beforeSeal != null) await beforeSeal!(op, bytes);
    return Uint8List(40);
  }

  @override
  Future<AuthResult?> renewForDelivery() async {
    attempts++;
    await renewal.future;
    if (offline) throw AuthFailure.unavailable;
    return AuthResult(
      token: 'A' * 43,
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      deviceId: deviceId,
      profileId: profileId,
    );
  }

  @override
  Future<void> refreshDevices() async {}

  // Keep the transport pending after the grant so no socket is needed.
  @override
  Future<RelayConnection> connectApproved(
    AuthClient auth, {
    required bool queuedDelivery,
    required Future<bool> Function(String, String, Uint8List) saveIncoming,
    required bool Function() active,
    required void Function() onPresence,
    required void Function() onRoster,
    SyncHandshake? handshake,
  }) => relay.future;
}

Future<void> _fill(JournalStore store, _Session session) async {
  final now = DateTime.now();
  final today = DateUtils.dateOnly(now);
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  for (var i = 0; i < 180; i++) {
    final day = DateTime(now.year, now.month, now.day - i);
    store.saveDay(
      day,
      (mood: 4, note: 'Entry $i'),
      {'work': const AreaEntry(scale: AreaScale.points, rating: 4)},
    );
    if (i % 7 == 0) {
      store.saveNote(
        title: 'Note $i',
        body: 'Weekly review',
        links: NoteLinks(days: [day]),
      );
    }
  }
  final daily = Recurrence(unit: RepeatUnit.day);
  store
    ..addAlarm(
      AlarmDraft(title: 'Wake', start: tomorrow, minutes: 450, rule: daily),
    )
    ..addPlan(
      PlanDraft(
        title: 'Workout',
        start: tomorrow,
        minutes: 540,
        notifyBefore: 10,
        rule: daily,
      ),
    )
    ..addReminder(
      ReminderDraft(title: 'Water', start: tomorrow, times: [555], rule: daily),
    )
    ..startWorkTimer(
      WorkTarget.area('work', today),
      now: now,
      endsAt: now.add(const Duration(minutes: 5)),
      notify: true,
    );

  final sync = store.openSync(
    profileId: session.profileId,
    deviceId: session.deviceId,
    peers: () => session.verifiedPeerIds,
    seal: session.sealChange,
  );
  await sync.enable();
  sync.close();
}

Future<AccountSession> _launch(
  WidgetTester t,
  JournalStore store,
  _Session session, {
  Stream<bool>? network,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(402, 874);
  addTearDown(t.view.reset);
  t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  final account = AccountSession(
    AuthClient(origin: _origin),
    trust: session,
    network: network,
  );
  final protection = ProtectionController(store, protectionChannel)
    ..loading = false
    ..locked = false
    ..hasOpened = true;
  addTearDown(protection.dispose);
  await t.pumpWidget(
    ProtectionScope(
      notifier: protection,
      child: MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: AlarmHost(
          store: store,
          child: JournalShell(
            store: store,
            repeatWelcome: true,
            createAccount: () => account,
          ),
        ),
      ),
    ),
  );
  return account;
}

Future<void> _close(WidgetTester t, _Session session) async {
  await t.pumpWidget(const SizedBox.shrink());
  session.relay.complete(
    RelayConnection(localDeviceId: session.deviceId, routes: const []),
  );
  await t.pump();
}

// pendingCount includes unsealed jobs. Check the actual packet separately.
ResultSet _packets(Database db, _Session session, String op) => db.select(
  'SELECT 1 FROM sync_pending WHERE device_id=? AND operation_id=?',
  [session.verifiedPeerIds.single, op],
);

void main() {
  testWidgets(
    'A restored network retries sync and seals the offline edit once',
    (t) async {
      const path = EventChannel('app.denoti.journal/network');
      final messenger = t.binding.defaultBinaryMessenger;
      late MockStreamHandlerEventSink events;
      var cancelled = false;
      messenger.setMockStreamHandler(
        path,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            events = sink;
          },
          onCancel: (_) {
            cancelled = true;
          },
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(path, null));
      final session = _Session(true)..renewal.complete();
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk');
      addTearDown(store.close);
      await _fill(store, session);
      final edits = <String>[];
      session.beforeSeal = (op, bytes) async {
        final item = JournalRecord.decode(utf8.decode(bytes));
        if (item.kind == 'day' && item.values()['mood'] == '5') edits.add(op);
      };
      final account = await _launch(
        t,
        store,
        session,
        network: networkAvailability,
      );
      await t.pump(Duration.zero);
      final channel = account.syncChannel!;
      expect(channel.status.value.issue, DeliveryIssue.connection);
      events.success(true);
      events.success(true);
      await t.tap(find.text('Почати'));
      await t.pump(Duration.zero);
      await t.tap(find.byKey(const ValueKey('mood-5')));
      await t.pump(Duration.zero);
      expect(session.attempts, 1);
      events.success(false);
      events.success(false);
      await t.pump(Duration.zero);
      expect(session.attempts, 1);
      session.offline = false;
      events.success(true);
      events.success(true);
      await t.pump(const Duration(milliseconds: 250));
      expect(account.connected, isTrue);
      expect(account.syncChannel, same(channel));
      expect(session.attempts, 2);
      expect(edits, hasLength(1));
      expect(channel.status.value.retrying, isFalse);
      await _close(t, session);
      expect(cancelled, isTrue);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'First tap opens a populated day while a restored channel seals an offline edit',
    (t) async {
      final session = _Session(false);
      final dir = Directory.systemTemp.createTempSync('denoti-first-tap-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final seed = JournalStore.open(dir)
        ..markStarted()
        ..setLanguage('uk');
      try {
        await _fill(seed, session);
        seed.saveNote(
          title: 'Offline edit',
          body: 'Pending',
          links: const NoteLinks(),
        );
      } finally {
        seed.close();
      }
      final store = JournalStore.open(dir);
      addTearDown(store.close);
      final db = sqlite3.open('${dir.path}/denoti.sqlite');
      addTearDown(db.close);
      final resume = Completer<void>();
      final operations = <String>[];
      session.beforeSeal = (op, bytes) async {
        final item = JournalRecord.decode(utf8.decode(bytes));
        if (item.kind == 'note' && item.values()['title'] == 'Offline edit') {
          operations.add(op);
          await resume.future;
        }
      };
      final account = await _launch(t, store, session);
      await t.pump(Duration.zero);
      expect(operations, hasLength(1));
      final sync = account.syncChannel!.sync;
      final pending = sync.pendingCount;
      expect(pending, greaterThan(1));
      ResultSet packet() => _packets(db, session, operations.single);
      expect(packet(), isEmpty);
      await t.tap(find.text('Почати'));
      await t.pump(Duration.zero);
      expect(find.byKey(const ValueKey('day-theme')), findsOneWidget);
      expect(find.text('Entry 0'), findsOneWidget);
      expect(packet(), isEmpty);
      session.renewal.complete();
      resume.complete();
      await t.pump(Duration.zero);
      expect(account.connected, isTrue);
      expect(account.syncChannel!.sync, same(sync));
      expect(sync.pendingCount, pending);
      expect(packet(), hasLength(1));
      await _close(t, session);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  for (final offline in [false, true]) {
    final network = offline ? 'an offline' : 'a slow';
    testWidgets(
      'First-frame edit queues once after $network launch and resume',
      (t) async {
        final session = _Session(offline);
        final dir = Directory.systemTemp.createTempSync('denoti-resume-');
        addTearDown(() => dir.deleteSync(recursive: true));
        var store = JournalStore.open(dir)
          ..markStarted()
          ..setLanguage('uk');
        addTearDown(() => store.close());
        await _fill(store, session);
        store.close();
        store = JournalStore.open(dir);
        final edits = <String>[];
        session.beforeSeal = (op, bytes) async {
          final item = JournalRecord.decode(utf8.decode(bytes));
          if (item.kind == 'day' && item.values()['mood'] == '5') edits.add(op);
        };
        if (offline) session.renewal.complete();
        final account = await _launch(t, store, session);
        await t.pump(Duration.zero);
        final channel = account.syncChannel!;
        expect(session.attempts, 1);
        expect(
          channel.status.value.issue,
          offline ? DeliveryIssue.connection : null,
        );
        expect(channel.status.value.busy, !offline);

        await t.tap(find.text('Почати'));
        await t.pump(Duration.zero);
        expect(find.text('Entry 0'), findsOneWidget);
        final today = DateTime.now();
        await t.tap(find.byKey(const ValueKey('mood-5')));
        await t.pump(Duration.zero);
        expect(store.readBetween(today, today).values.single.mood, 5);
        if (!offline) {
          await t.pump(const Duration(milliseconds: 7600));
          expect(channel.status.value.busy, isTrue);
        }
        final lifecycle = t.binding.handleAppLifecycleStateChanged;
        lifecycle(AppLifecycleState.inactive);
        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.paused);
        session.offline = false;
        if (!offline) session.renewal.complete();
        await t.pump(const Duration(seconds: 3));
        expect(channel.status.value.paused, isTrue);
        expect(account.connected, isFalse);
        expect(session.attempts, 1);

        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.inactive);
        lifecycle(AppLifecycleState.resumed);
        await t.pump(Duration.zero);
        expect(account.syncChannel, same(channel));
        expect(channel.status.value.paused, isFalse);
        expect(account.connected, isTrue);
        expect(session.attempts, 2);
        expect(edits, hasLength(1));
        expect(find.text('Почати'), findsNothing);
        expect(find.text('Entry 0'), findsOneWidget);
        await _close(t, session);
        store.close();
        store = JournalStore.open(dir);
        expect(store.readBetween(today, today).values.single, (
          mood: 5,
          note: 'Entry 0',
        ));
        final db = sqlite3.open('${dir.path}/denoti.sqlite');
        addTearDown(db.close);
        expect(_packets(db, session, edits.single), hasLength(1));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    final result = offline ? 'offline' : 'successful';
    for (final delayed in [false, true]) {
      final timing = delayed ? 'after' : 'before';
      testWidgets(
        'First tap opens a populated day with $result renewal $timing its first frame',
        (t) async {
          final session = _Session(offline);
          final store = JournalStore.memory()
            ..markStarted()
            ..setLanguage('uk');
          addTearDown(store.close);
          await _fill(store, session);

          final settings = Completer<void>();
          const activity = MethodChannel('app.denoti.journal/timer-activity');
          final messenger = t.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(activity, (call) async {
            if (call.method != 'settings') return 'ok';
            await settings.future;
            return {'notifications': true, 'notificationsAllowed': true};
          });
          final planner = <List<Map>>[];
          messenger.setMockMethodCallHandler(alertsChannel, (call) async {
            if (call.method != 'sync') return true;
            planner.add(
              ((call.arguments as Map)['alerts'] as List).cast<Map>(),
            );
            return 'ok';
          });
          final alarms = <Map>[];
          messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
            if (call.method == 'sync') alarms.add(call.arguments as Map);
            return {'mode': 'reminder', 'status': 'ok'};
          });
          for (final channel in [activity, alertsChannel, alarmsChannel]) {
            addTearDown(
              () => messenger.setMockMethodCallHandler(channel, null),
            );
          }
          final account = await _launch(t, store, session);
          if (!delayed) session.renewal.complete();
          await t.tap(find.text('Почати'));
          await t.pump(Duration.zero);
          expect(find.byKey(const ValueKey('day-theme')), findsOneWidget);
          expect(find.text('Entry 0'), findsOneWidget);
          expect(session.attempts, 1);
          expect(account.connected, !offline && !delayed);
          final channel = account.syncChannel!;
          expect(channel.sync.pendingCount, greaterThan(0));
          expect(
            channel.status.value.issue,
            offline && !delayed ? DeliveryIssue.connection : null,
          );
          expect(alertsFor(store).limit, 35);
          expect(planner, isEmpty);

          settings.complete();
          if (delayed) session.renewal.complete();
          await t.pump(Duration.zero);
          expect(account.connected, !offline);
          expect(
            channel.status.value.issue,
            offline ? DeliveryIssue.connection : null,
          );
          expect(alarms.single['alarms'], hasLength(24));
          expect(planner.length, 1);
          final ids = planner.single
              .map((item) => item['id'] as String)
              .toSet();
          expect(ids, hasLength(35));
          for (final kind in ['plan', 'reminder', 'timer']) {
            expect(ids, contains(startsWith('denoti.$kind.')));
          }

          await _close(t, session);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}
