import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/alarm_screen.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _origin = Uri.https('example.invalid');

class _Session extends TrustedSession {
  _Session(this.offline)
    : super(
        api: TrustClient(origin: _origin),
        origin: _origin,
      );
  final bool offline;
  final renewal = Completer<void>();
  final relay = Completer<List<RelayClient>>();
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

  @override
  Future<Uint8List> sealChange(String peer, String op, Uint8List bytes) async =>
      Uint8List(40);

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
  Future<List<RelayClient>> connectApproved(
    AuthClient auth, {
    required bool queuedDelivery,
    required Future<bool> Function(String, String, Uint8List) saveIncoming,
    required bool Function() active,
    required void Function() onPresence,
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

void main() {
  for (final offline in [false, true]) {
    final result = offline ? 'offline' : 'successful';
    for (final delayed in [false, true]) {
      final timing = delayed ? 'after' : 'before';
      testWidgets(
        'First tap opens a populated day with $result renewal $timing its first frame',
        (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = const Size(402, 874);
          addTearDown(t.view.reset);
          t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
          final session = _Session(offline);
          final account = AccountSession(
            AuthClient(origin: _origin),
            trust: session,
          );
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
          if (!delayed) session.renewal.complete();
          await t.tap(find.text('Почати'));
          await t.pump(Duration.zero);
          expect(find.byKey(const ValueKey('day-build')), findsOneWidget);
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

          await t.pumpWidget(const SizedBox.shrink());
          session.relay.complete([]);
          await t.pump();
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }
  }
}
