import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_loading.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:denoti/ui/sync_status.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'theme_merge_scenes.dart';
import 'theme_navigation.dart';

class _Providers extends Fake implements AuthClient {
  _Providers(this.platform);

  @override
  final String platform;
  @override
  Uri get origin => Uri.https('example.invalid');
  @override
  Future<Set<String>> providers() async => {'google', 'apple'};
  @override
  Future<Set<String>> linkedProviders(String token) async => {'google'};
}

class _Devices extends Fake implements TrustedSession {
  _Devices(bool phone)
    : current = _device('abc12300-1111-4111-8111-111111111111', phone),
      peers = [_device('fed456', !phone)];

  static TrustDevice _device(String id, bool phone) => TrustDevice(
    id: id,
    platform: phone ? 'ios' : 'macos',
    trusted: true,
    publicKey: '',
    accountSync: true,
  );
  @override
  final TrustDevice current;
  @override
  final List<TrustDevice> peers;
  @override
  Uri get origin => Uri.https('example.invalid');
  @override
  bool get hasProfile => true;
  @override
  String get profileId => '33333333-3333-4333-8333-333333333333';
  @override
  String get deviceId => current.id;
  @override
  bool get awaitingApproval => false;
  @override
  bool usesToken(String token) => token == 'gallery';
  @override
  Future<AuthResult> restore({bool interactive = false}) async => AuthResult(
    token: 'gallery',
    profileId: profileId,
    deviceId: deviceId,
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  );
  @override
  void setCategories(String token) {}
  @override
  void setAttachmentsEnabled(bool value) {}
  @override
  Future<void> registerForAccount() async {}
  @override
  bool get trusted => true;
  @override
  bool get needsUnlock => false;
  @override
  bool get canLink => true;
  @override
  bool verified(TrustDevice peer) => true;
  @override
  List<String> get verifiedPeerIds => [peers.single.id];
}

class _ThemeConflict extends Fake implements JournalSync {
  @override
  final ValueNotifier<int> revision = ValueNotifier(0);
  @override
  int get pendingCount => 0;
  @override
  SyncDeliveryStats get deliveryStats => (
    pending: pendingCount,
    queued: 0,
    expiresAt: null,
    lastExchangeAt: null,
    recovering: false,
  );
  @override
  String get deviceId => 'local';
  @override
  final conflicts = [
    SyncConflict(
      recordId: 'preference',
      field: 'value',
      kind: 'preference',
      title: 'theme',
      variants: [
        SyncVariant(deviceId: 'local', operationId: 'one', value: 'orbit'),
        SyncVariant(deviceId: 'other', operationId: 'two', value: 'matcha'),
      ],
    ),
  ];
}

Future<void> captureSystemScenes(
  WidgetTester t,
  AppTheme theme,
  Future<void> Function(JournalStore store) mount,
  CaptureScene capture, {
  required bool includeLoading,
}) async {
  final phone = t.view.physicalSize.width < 500;
  final store = AuditFixture().store..setThemeKey(theme.name);
  final messenger = t.binding.defaultBinaryMessenger;
  const navigation = MethodChannel('app.denoti.journal/navigation');
  String? pending = 'journal:20261224';
  store.save(AuditFixture.emptyDay, (mood: 3, note: 'Приготувати теплий чай'));
  messenger.setMockMethodCallHandler(navigation, (call) async {
    final value = pending;
    pending = null;
    return value;
  });
  try {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await mount(store);
    expect(find.text('Приготувати теплий чай'), findsWidgets);
    await capture('notification', 'journal');
  } finally {
    messenger.setMockMethodCallHandler(navigation, null);
  }
  Finder key(String id) => find.byKey(ValueKey(id));
  await t.ensureVisible(key('day-note'));
  await t.enterText(key('day-note'), 'Ще одна прогулянка ввечері');
  t.view.viewInsets = FakeViewPadding(bottom: phone ? 336 : 244);
  await t.pumpAndSettle();
  await capture('keyboard', 'editing');
  t.view.resetViewInsets();
  FocusManager.instance.primaryFocus?.unfocus();
  await t.pumpAndSettle();
  await t.drag(
    find
        .descendant(
          of: key('journal-scroll'),
          matching: find.byType(SingleChildScrollView),
        )
        .first,
    const Offset(0, -4000),
  );
  await t.pumpAndSettle();
  await capture('navigation', 'scroll');

  final nav = t.state<NavigatorState>(find.byType(Navigator).first);
  Future<void> show(Widget child) async {
    unawaited(nav.push<void>(MaterialPageRoute(builder: (_) => child)));
    await t.pumpAndSettle();
  }

  Future<void> open(String id) async {
    await Scrollable.ensureVisible(t.element(key(id)), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(key(id));
    await t.pumpAndSettle();
  }

  if (includeLoading) {
    await show(const JournalTransition());
    await capture('bootstrap', 'loading');
    nav.pop();
    await t.pumpAndSettle();
  }
  await show(JournalOpenError(retry: () {}));
  await capture('bootstrap', 'retry');
  final devices = _Devices(phone);
  final session = AccountSession(
    _Providers(devices.current.platform),
    trust: devices,
  );
  await show(
    SyncStatusPage(session: session, store: store, onAreasChanged: () {}),
  );
  await open('sync-status-account');
  expect(session.syncChannel, isNotNull);
  await capture('sync-account', 'connected');
  const revoke = 'trust-revoke-fed456';
  await Scrollable.ensureVisible(t.element(key(revoke)), alignment: .5);
  await t.pumpAndSettle();
  await capture('devices', 'trusted');
  // The account keeps an indeterminate spinner active behind this dialog.
  await t.tap(key(revoke));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  expect(key('trust-confirm'), findsOneWidget);
  await capture('device-confirm', 'revoke');
  nav.pop();
  await t.pumpAndSettle();

  final conflict = _ThemeConflict();
  addTearDown(conflict.revision.dispose);
  await show(
    Scaffold(
      body: SafeArea(
        child: SyncConflictSection(sync: conflict, onChanged: () {}),
      ),
    ),
  );
  await open('sync-conflicts');
  await capture('sync-conflicts', 'theme');
  await open('sync-choose-value-two');
  expect(key('sync-confirm'), findsOneWidget);
  await capture('sync-confirm', 'choose');
  await t.closeScene();
  await captureNoteResolution(t, show, capture);
  await t.pumpWidget(const SizedBox.shrink());
  session.dispose();
}
