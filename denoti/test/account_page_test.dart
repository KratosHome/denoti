import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:denoti/ui/sync_status.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

class _Client extends AuthClient {
  _Client({super.platform = 'linux'})
    : super(origin: Uri.https('example.invalid'));
  final methods = <String>{};
  var browserCount = 0, confirms = 0, signOuts = 0;
  bool cancel = false, conflict = false, offline = false;
  static const browserCode = 'ABC123456789';
  AuthFailure? finishFailure;
  SyncFailure? profileFailure;
  Completer<void>? signOutResponse;
  Completer<void>? profileResponse;
  Duration lifetime = const Duration(minutes: 5);
  String? lastProfileToken;
  static final appCode = "aB_-${'k' * 39}";
  static final state = 's' * 43;

  @override
  Future<Set<String>> providers() async {
    if (offline) throw AuthFailure.unavailable;
    return {'google', 'apple', 'microsoft'};
  }

  @override
  Future<Set<String>> linkedProviders(String token) async {
    lastProfileToken = token;
    if (profileResponse case final gate?) await gate.future;
    if (profileFailure case final failure?) throw failure;
    return {...methods};
  }

  @override
  Future<AuthFlow> start(String provider, {String? token}) async {
    expect(token, methods.isEmpty ? null : _access);
    return AuthFlow(
      provider: provider,
      flowId: 'flow',
      verifier: 'verifier',
      token: token,
      appState:
          provider == 'google' && const {'ios', 'macos'}.contains(platform)
          ? state
          : null,
      url: platform == 'android' && provider == 'google'
          ? null
          : Uri.https('example.invalid', provider),
    );
  }

  @override
  Future<String> googleCredential(AuthFlow flow) async {
    if (cancel) throw AuthFailure.cancelled;
    return 'credential';
  }

  @override
  Future<AuthResult> finish(
    AuthFlow flow, {
    String? token,
    String? idToken,
    String? code,
  }) async {
    if (finishFailure case final failure?) throw failure;
    if (flow.url == null
        ? idToken != 'credential'
        : code != (flow.returnsToApp ? appCode : browserCode)) {
      throw AuthFailure.invalid;
    }
    if (token != null) return AuthResult(confirmation: flow.provider);
    methods.add(flow.provider);
    return AuthResult(
      token: _access,
      sessionId: _session,
      deviceId: _local,
      profileId: _profile,
      expiresAt: DateTime.now().toUtc().add(lifetime),
    );
  }

  @override
  Future<void> confirmLink(String confirmation, {required String token}) async {
    confirms++;
    if (conflict) throw AuthFailure.conflict;
    methods.add(confirmation);
  }

  @override
  Future<void> signOut(String token) async {
    signOuts++;
    if (signOutResponse case final gate?) await gate.future;
    if (offline) throw SyncFailure.unavailable;
    methods.clear();
  }
}

const _local = '01111111-1111-4111-8111-111111111111';
const _profile = '02222222-2222-4222-8222-222222222222';
const _remote = '03333333-3333-4333-8333-333333333333';
const _session = '04444444-4444-4444-8444-444444444444';
final _access = 'A' * 43;

class _Vault extends DeviceVault {
  String? data;
  bool locked = false;
  bool needsAccess = false;
  bool denyRotationWrite = false;
  int prompts = 0;
  Completer<String?>? pendingRead;
  Completer<void>? rotationWrite;
  @override
  Future<String?> read() async {
    if (needsAccess) throw VaultFailure.interactionRequired;
    if (pendingRead case final pending?) return pending.future;
    if (locked) throw AuthFailure.unavailable;
    return data;
  }

  @override
  Future<String?> readInteractive() {
    prompts++;
    return read();
  }

  @override
  Future<void> write(String value) async {
    if (jsonDecode(value)['refreshToken'] == 'next') {
      if (denyRotationWrite) throw VaultFailure.interactionRequired;
      if (rotationWrite case final gate?) await gate.future;
    }
    if (locked) throw AuthFailure.unavailable;
    data = value;
  }

  @override
  Future<void> clear() async {
    data = null;
  }
}

class _Trust extends TrustClient {
  _Trust() : super(origin: Uri.https('example.invalid'));
  final categoryVersions = <String>[];
  TrustDevice? here;
  String deviceId = _local;
  Completer<void>? deletionResponse;
  Completer<void>? deviceResponse;
  bool peerPresent = true, peerUpdated = true, revoked = false, deleted = false;
  int registrations = 0;
  @override
  Future<List<TrustDevice>> devices(
    String token, {
    bool attachments = false,
    String categories = 'v1',
  }) async {
    categoryVersions.add(categories);
    if (deviceResponse case final gate?) await gate.future;
    return [
      ?here,
      if (peerPresent && !revoked)
        TrustDevice(
          id: _remote,
          platform: 'macos',
          trusted: true,
          accountSync: peerUpdated,
          publicKey: 'CQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
        ),
    ];
  }

  @override
  Future<void> enrollAccount(String token, String publicKey) async {
    registrations++;
    here = TrustDevice(
      id: deviceId,
      platform: 'ios',
      publicKey: publicKey,
      trusted: true,
      accountSync: true,
    );
  }

  @override
  Future<String> issueRefresh(String token) async => 'refresh';

  @override
  Future<void> approve(String token, TrustDevice peer) =>
      throw StateError('Manual approval is not part of account sign-in');

  @override
  Future<void> revoke(String token, String deviceId) async {
    revoked = true;
  }

  @override
  Future<void> deleteProfile(String token) async {
    if (deletionResponse case final gate?) await gate.future;
    deleted = true;
  }
}

class _RestartApi extends _Trust {
  final rotations = <String>[];
  _RestartApi() {
    peerPresent = false;
  }

  bool unavailable = false;
  AuthFailure? rotationFailure;
  Completer<void>? registrationGate;
  Completer<void>? rotationGate;
  @override
  Future<void> enrollAccount(String token, String publicKey) async {
    if (unavailable) throw AuthFailure.unavailable;
    if (registrationGate case final gate?) await gate.future;
    await super.enrollAccount(token, publicKey);
  }

  @override
  Future<({AuthResult grant, String refreshToken})> rotate(
    String refreshToken,
  ) async {
    rotations.add(refreshToken);
    if (rotationGate case final gate?) await gate.future;
    if (rotationFailure case final error?) throw error;
    return (
      grant: AuthResult(
        token: 'B' * 43,
        sessionId: '05555555-5555-4555-8555-555555555555',
        deviceId: _local,
        profileId: _profile,
        expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
      ),
      refreshToken: 'next',
    );
  }
}

class _OfflineSession extends TrustedSession {
  _OfflineSession(_Client client, _Vault vault)
    : super(api: _Trust(), origin: client.origin, vault: vault);
  int attempts = 0, restores = 0;
  Completer<void>? retryGate;
  AuthFailure failure = AuthFailure.unavailable;

  @override
  Future<bool> restoreForQueue() {
    restores++;
    return super.restoreForQueue();
  }

  @override
  Future<AuthResult?> renewForDelivery() async {
    attempts++;
    if (retryGate != null) await retryGate!.future;
    throw failure;
  }
}

Finder _trust(String name) => find.byKey(ValueKey('trust-$name'));

Finder _key(String name) => find.byKey(ValueKey('auth-$name'));

Finder _status(String name) => find.byKey(ValueKey('sync-status-$name'));

extension on WidgetTester {
  Future<Strings> open(
    _Client client, {
    TrustedSession? trust,
    JournalStore? store,
  }) async {
    final session = AccountSession(client, trust: trust);
    addTearDown(session.dispose);
    return showAccount(client, session, store);
  }

  Future<Strings> showAccount(
    _Client client,
    AccountSession session,
    JournalStore? store,
  ) async {
    await pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData.dark(),
        home: AccountPage(
          session: session,
          store: store,
          openBrowser: (url) async {
            client.browserCount++;
            return true;
          },
        ),
      ),
    );
    await pumpAndSettle();
    return Strings.of(element(find.byType(Scaffold)));
  }

  Future<void> choose(Finder item) async {
    await ensureVisible(item);
    await pumpAndSettle();
    await tap(item);
    await pumpAndSettle();
  }

  Future<void> trustDialog(String key) => openDialog(_trust(key));

  Future<void> openDialog(Finder target) async {
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pump();
    await pump(const Duration(milliseconds: 450));
  }

  Future<void> answerTrust(bool yes) async {
    final confirm = _trust('confirm');
    final target = yes
        ? confirm
        : find.text(Strings.of(element(confirm)).cancel);
    await ensureVisible(target);
    await pump();
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> verify(String provider) async {
    await choose(_key(provider));
    await enterText(_key('code'), _Client.browserCode);
    await pumpAndSettle();
    await choose(_key('finish'));
  }

  Future<({AccountSession account, _OfflineSession trust, Strings s})>
  openOfflineStatus(JournalStore store) async {
    debugAppleServicesOverride = false;
    addTearDown(() => debugAppleServicesOverride = null);
    final client = _Client(platform: 'android');
    final trust = _OfflineSession(client, _Vault());
    final s = await open(client, trust: trust, store: store);
    await choose(_key('google'));
    expect(trust.verifiedPeerIds, [_remote]);
    final account = widget<AccountPage>(find.byType(AccountPage)).session;
    unawaited(
      Navigator.of(element(find.byType(AccountPage))).push<void>(
        MaterialPageRoute(
          builder: (_) => SyncStatusPage(
            session: account,
            store: store,
            onAreasChanged: () {},
          ),
        ),
      ),
    );
    await pumpAndSettle();
    return (account: account, trust: trust, s: s);
  }
}

void main() {
  const web = MethodChannel('app.denoti.journal/web_auth');
  testWidgets('Google returns through the system sheet without a manual code', (
    t,
  ) async {
    final client = _Client(platform: 'macos');
    final s = await t.open(client);
    final messenger = t.binding.defaultBinaryMessenger;
    final calls = <String>[];
    var reply = Completer<String>();
    messenger.setMockMethodCallHandler(web, (call) async {
      calls.add(call.method);
      expect(call.arguments, {
        'url': 'https://example.invalid/google',
        'state': _Client.state,
      });
      return reply.future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(web, null));
    Future<void> start() async {
      await t.tap(_key('google'));
      await t.pump();
      expect(_key('code'), findsNothing);
      expect(client.browserCount, 0);
      expect(client.methods, isEmpty);
    }

    await start();
    reply.completeError(PlatformException(code: 'cancelled'));
    await t.pumpAndSettle();
    expect(find.text(s.authError), findsNothing);
    expect(find.textContaining('[Google/'), findsNothing);
    expect(_key('google'), findsOneWidget);
    reply = Completer<String>();
    await start();
    reply.complete(_Client.browserCode);
    await t.pumpAndSettle();
    expect(
      find.text('${s.authError} [Google/browser/invalid]'),
      findsOneWidget,
    );
    expect(_key('code'), findsNothing);
    reply = Completer<String>();
    await start();
    reply.complete(_Client.appCode);
    await t.pumpAndSettle();
    expect(calls, ['authenticate', 'authenticate', 'authenticate']);
    expect(client.methods, {'google'});
    expect(find.text(s.authConnected), findsOneWidget);
    expect(find.textContaining('[Google/'), findsNothing);
    expect(_key('code'), findsNothing);
    expect(_key('confirm-link'), findsNothing);
  });

  testWidgets('A stuck vault read ends loading and ignores the late reply', (
    t,
  ) async {
    final client = _Client();
    final vault = _Vault()..pendingRead = Completer<String?>();
    final account = AccountSession(
      client,
      trust: _OfflineSession(client, vault),
    );
    addTearDown(account.dispose);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: AccountPage(session: account),
      ),
    );
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await t.pump(const Duration(seconds: 9));
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsNothing);
    final s = Strings.of(t.element(find.byType(Scaffold)));
    expect(find.text(s.trustVaultError), findsOneWidget);
    final pending = vault.pendingRead!;
    vault.pendingRead = null;
    await t.choose(find.text(s.retry));
    expect(_key('google'), findsOneWidget);
    pending.complete('invalid');
    await t.pumpAndSettle();
    expect(find.text(s.trustVaultError), findsNothing);
    expect(account.connected, isFalse);
  });

  testWidgets(
    'Keychain access waits for a tap and does not prompt on resume or cancel',
    (t) async {
      final client = _Client();
      final store = JournalStore.memory();
      addTearDown(store.close);
      final calls = <String>[];
      bool allow = false;
      const vault = MethodChannel('app.denoti.journal/device_vault');
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(vault, (call) async {
        calls.add(call.method);
        if (call.method == 'readInteractive' && allow) return null;
        throw PlatformException(code: 'interaction_required');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(vault, null));
      final trust = TrustedSession(api: _Trust(), origin: client.origin);
      final account = AccountSession(client, trust: trust);
      addTearDown(account.dispose);
      account.resume(store);
      await t.pump();
      await t.showAccount(client, account, store);
      await t.pump(const Duration(seconds: 10));
      final unlock = _key('unlock-vault');
      expect(calls, ['read']);
      expect(unlock, findsOneWidget);
      expect(_key('google'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await t.choose(unlock);
      account.pause();
      account.resume(store);
      await t.pump(const Duration(seconds: 10));
      expect(calls, ['read', 'readInteractive']);
      expect(unlock, findsOneWidget);
      allow = true;
      await t.choose(unlock);
      expect(calls, ['read', 'readInteractive', 'readInteractive']);
      expect(_key('google'), findsOneWidget);
      expect(unlock, findsNothing);
      expect(store.hasSyncEnabled, isFalse);
    },
  );

  group('Account enrollment and cold start', () {
    late _Client client;
    late _RestartApi api;
    late _Vault vault;
    late JournalStore store;
    late AccountSession account;

    AccountSession createAccount({Stream<bool>? network}) => AccountSession(
      client,
      network: network,
      trust: TrustedSession(api: api, origin: client.origin, vault: vault),
    );

    Future<Strings> start(
      WidgetTester t, {
      String platform = 'linux',
      Directory? directory,
    }) {
      client = _Client(platform: platform);
      api = _RestartApi();
      vault = _Vault();
      store = directory == null
          ? JournalStore.memory()
          : JournalStore.open(directory);
      account = createAccount();
      addTearDown(() {
        account.dispose();
        store.close();
      });
      return t.showAccount(client, account, store);
    }

    Future<void> restart(WidgetTester t, {Stream<bool>? network}) async {
      await t.pumpWidget(const SizedBox.shrink());
      account.dispose();
      account = createAccount(network: network)..resume(store);
      await t.pumpAndSettle();
    }

    testWidgets(
      'Registration uses the saved category token before the first roster',
      (t) async {
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(web, (_) async => _Client.appCode);
        addTearDown(() => messenger.setMockMethodCallHandler(web, null));
        await start(t, platform: 'ios');
        store.setSyncCategories(
          SyncCategory.values.toSet()..remove(SyncCategory.day),
        );
        final token = store.syncCategoryToken;
        expect(token, matches(RegExp(r'^v1\.[0-9a-f]{32}$')));
        await t.choose(_key('google'));
        expect(api.categoryVersions, isNotEmpty);
        expect(api.categoryVersions, everyElement(token));
        await account.syncChannel!.disable();
        api.categoryVersions.clear();
        await restart(t);
        expect(api.categoryVersions, isNotEmpty);
        expect(api.categoryVersions, everyElement(token));
        expect(account.syncChannel!.sync.enabled, isFalse);
      },
    );

    testWidgets('Google starts sync without a backup and sign-out stops it', (
      t,
    ) async {
      final messenger = t.binding.defaultBinaryMessenger;
      var signIns = 0;
      messenger.setMockMethodCallHandler(web, (_) async {
        signIns++;
        return _Client.appCode;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(web, null));
      final s = await start(t, platform: 'ios');
      await t.choose(_key('google'));
      expect(find.text(s.authConnected), findsOneWidget);

      expect(find.text(s.backupTitle), findsNothing);
      expect(_trust('start'), findsNothing);
      expect(api.here, isNotNull);
      expect(store.hasSyncEnabled, isTrue);
      expect(account.trust!.verifiedPeerIds, isEmpty);
      expect(account.syncChannel!.sync.pendingCount, 0);
      expect(find.byKey(const ValueKey('sync-awaiting-pair')), findsOneWidget);
      expect(jsonDecode(vault.data!), isNot(contains('backup')));

      await restart(t);
      expect(account.connected, isTrue);
      expect(account.trust!.trusted, isTrue);
      expect(account.syncChannel!.sync.enabled, isTrue);
      await t.showAccount(client, account, store);
      expect(find.text(s.authConnected), findsOneWidget);
      expect(find.text('Google'), findsOneWidget);
      expect(_key('google'), findsNothing);
      expect(api.rotations, ['refresh']);
      await t.openDialog(find.text(s.authSignOut));
      await t.answerTrust(true);
      expect(store.hasSyncEnabled, isFalse);
      expect(client.signOuts, 1);
      expect(vault.data, isNull);
      await restart(t);
      expect(account.connected, isFalse);
      await t.showAccount(client, account, store);
      expect(find.text(s.authLocal), findsOneWidget);
      expect(_key('google'), findsOneWidget);
      expect(signIns, 1);
    });

    Future<void> expireAndResume(WidgetTester t) async {
      account.pause();
      await t.pump(const Duration(minutes: 6));
      expect(account.connected, isFalse);
      account.resume(store);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(account.connected, isTrue);
      expect(api.rotations, ['refresh']);
    }

    testWidgets('A late profile failure cannot sign out a restored session', (
      t,
    ) async {
      await start(t);
      await t.verify('google');
      final app = t.widget<MaterialApp>(find.byType(MaterialApp));
      await t.pumpWidget(const SizedBox.shrink());
      final gate = client.profileResponse = Completer<void>();
      client.lastProfileToken = null;
      await t.pumpWidget(app);
      await t.pump();
      expect(client.lastProfileToken, _access);
      await expireAndResume(t);
      client.profileResponse = null;
      gate.completeError(SyncFailure.unauthorized);
      await t.pumpAndSettle();
      expect(account.connected, isTrue);
      expect(account.trust!.trusted, isTrue);
      expect(client.lastProfileToken, isNot(_access));
      expect(_key('google'), findsNothing);
      expect(jsonDecode(vault.data!)['refreshToken'], 'next');
    });

    for (final paused in [false, true]) {
      testWidgets(
        'A stale profile 401 preserves rotation pending roster (paused: $paused)',
        (t) async {
          await start(t);
          client.lifetime = const Duration(seconds: 45);
          account.pause();
          await t.verify('google');
          expect(api.rotations, isEmpty);
          final channel = account.syncChannel!;
          final app = t.widget<MaterialApp>(find.byType(MaterialApp));
          await t.pumpWidget(const SizedBox.shrink());
          final profile = client.profileResponse = Completer<void>();
          client.lastProfileToken = null;
          await t.pumpWidget(app);
          await t.pump();
          expect(client.lastProfileToken, _access);
          final roster = api.deviceResponse = Completer<void>();
          account.resume(store);
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
          expect(api.rotations, ['refresh']);
          expect(account.trust!.trusted, isFalse);
          expect(jsonDecode(vault.data!)['refreshToken'], 'next');
          if (paused) account.pause();
          client.profileResponse = null;
          profile.completeError(SyncFailure.unauthorized);
          await t.pump();
          expect(account.connected, isTrue);
          expect(account.syncChannel, same(channel));
          expect(account.trust!.trusted, isFalse);
          expect(jsonDecode(vault.data!)['refreshToken'], 'next');
          roster.complete();
          await t.pump();
          if (paused) account.resume(store);
          await t.pumpAndSettle();
          expect(account.connected, isTrue);
          expect(account.trust!.trusted, isTrue);
          expect(account.syncChannel, same(channel));
          expect(client.lastProfileToken, 'B' * 43);
          expect(api.rotations, ['refresh']);
        },
      );
    }

    testWidgets('An expired confirmation cannot delete a restored profile', (
      t,
    ) async {
      await start(t);
      await t.verify('google');
      expect(account.trust!.trusted, isTrue);
      await t.trustDialog('delete');
      await expireAndResume(t);
      await t.answerTrust(true);
      expect(api.deleted, isFalse);
      expect(account.connected, isTrue);
      expect(account.trust!.trusted, isTrue);
      expect(store.hasSyncEnabled, isTrue);
    });

    Future<Completer<void>> pendingSignOut(WidgetTester t) async {
      final s = await start(t);
      await t.verify('google');
      final gate = client.signOutResponse = Completer<void>();
      await t.openDialog(find.text(s.authSignOut));
      await t.tap(_trust('confirm'));
      await t.pump();
      expect(client.signOuts, 1);
      return gate;
    }

    Future<void> expectSignedOut(WidgetTester t) async {
      expect(account.connected, isFalse);
      expect(account.trust!.hasProfile, isFalse);
      expect(account.syncChannel, isNull);
      expect(store.hasSyncEnabled, isFalse);
      expect(vault.data == null, isTrue);
      await restart(t);
      expect(account.connected, isFalse);
      expect(account.syncChannel, isNull);
      expect(api.rotations, ['refresh']);
    }

    testWidgets('Successful sign-out also closes a rotated device session', (
      t,
    ) async {
      final gate = await pendingSignOut(t);
      await expireAndResume(t);
      gate.complete();
      await t.pumpAndSettle();
      await expectSignedOut(t);
    });

    testWidgets('An old sign-out 401 leaves a rotated device session active', (
      t,
    ) async {
      final gate = await pendingSignOut(t);
      await expireAndResume(t);
      gate.completeError(SyncFailure.unauthorized);
      await t.pumpAndSettle();
      expect(account.connected, isTrue);
      expect(account.trust!.trusted, isTrue);
      expect(jsonDecode(vault.data!)['refreshToken'], 'next');
      expect(account.syncChannel?.sync.enabled, isTrue);
    });

    for (final step in ['response', 'vault write']) {
      testWidgets('Successful sign-out wins against a delayed rotation $step', (
        t,
      ) async {
        final logout = await pendingSignOut(t);
        final rotation = Completer<void>();
        if (step == 'response') {
          api.rotationGate = rotation;
        } else {
          vault.rotationWrite = rotation;
        }
        account.pause();
        await t.pump(const Duration(minutes: 6));
        account.resume(store);
        await t.pump();
        expect(api.rotations, ['refresh']);
        expect(account.syncChannel, isNull);
        logout.complete();
        await t.pump();
        rotation.complete();
        await t.pumpAndSettle();
        await expectSignedOut(t);
      });
    }

    testWidgets('Successful sign-out cannot clear a new device login', (
      t,
    ) async {
      final gate = await pendingSignOut(t);
      account.pause();
      await t.pump(const Duration(minutes: 6));
      await account.trust!.forget();
      api.deviceId = _remote;
      await account.trust!.rememberLogin(
        AuthResult(
          token: 'C' * 43,
          sessionId: '06666666-6666-4666-8666-666666666666',
          deviceId: _remote,
          profileId: _profile,
          expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
        ),
      );
      account.resume(store);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(account.trust!.deviceId, _remote);
      expect(account.connected, isTrue);
      gate.complete();
      await t.pumpAndSettle();
      expect(account.connected, isTrue);
      expect(account.trust!.trusted, isTrue);
      expect(account.syncChannel?.sync.deviceId, _remote);
      expect(jsonDecode(vault.data!)['deviceId'], _remote);
    });

    testWidgets('A confirmed profile deletion also closes a renewed session', (
      t,
    ) async {
      await start(t);
      await t.verify('google');
      final gate = api.deletionResponse = Completer<void>();
      await t.trustDialog('delete');
      await t.tap(_trust('confirm'));
      await t.pump();
      await expireAndResume(t);
      gate.complete();
      await t.pumpAndSettle();
      expect(api.deleted, isTrue);
      expect(account.connected, isFalse);
      expect(account.syncChannel, isNull);
      expect(vault.data, isNull);
      expect(store.hasSyncEnabled, isFalse);
    });

    testWidgets(
      'Revocation during pause stops delivery on resume and retains journal data',
      (t) async {
        await start(t);
        api.peerPresent = true;
        await t.verify('google');
        expect(account.trust!.verifiedPeerIds, [_remote]);
        account.pause();
        final requests = api.categoryVersions.length;
        api.here = null;
        final day = DateTime(2026, 12, 28);
        store.save(day, (mood: 3, note: 'During pause'));
        await t.pump(const Duration(minutes: 3));
        expect(api.categoryVersions, hasLength(requests));
        expect(account.connected, isTrue);
        account.resume(store);
        await t.pumpAndSettle();
        expect(account.connected, isFalse);
        expect(account.restoreIssue, DeliveryIssue.session);
        expect(account.syncChannel, isNull);
        expect(account.trust!.verifiedPeerIds, isEmpty);
        final restored = createAccount();
        addTearDown(restored.dispose);
        expect(await restored.trust!.restoreForQueue(), isFalse);
        expect(store.readBetween(day, day)[day]?.note, 'During pause');
        final after = api.categoryVersions.length;
        await t.pump(const Duration(minutes: 1));
        expect(api.categoryVersions, hasLength(after));
      },
    );

    testWidgets('Enrollment failure keeps login until its original expiry', (
      t,
    ) async {
      await start(t);
      api.unavailable = true;
      await t.verify('google');
      client.offline = true;
      await restart(t);
      await t.pump(const Duration(minutes: 4));
      expect(account.connected, isTrue);
      await t.pump(const Duration(minutes: 2));
      expect(account.connected, isFalse);
      expect(api.rotations, isEmpty);
      expect(api.here, isNull);
      expect(store.hasSyncEnabled, isFalse);
    });

    testWidgets(
      'Google joins an existing account without a code or a second action',
      (t) async {
        final s = await start(t, platform: 'ios');
        api.peerPresent = true;
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(web, (_) async => _Client.appCode);
        addTearDown(() => messenger.setMockMethodCallHandler(web, null));
        await t.choose(_key('google'));
        expect(find.text(s.authConnected), findsOneWidget);
        expect(_trust('check-$_remote'), findsNothing);
        expect(_trust('code'), findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
        expect(account.trust!.trusted, isTrue);
        expect(account.trust!.verifiedPeerIds, [_remote]);
        expect(api.registrations, 1);
        expect(account.syncChannel!.sync.queuedDelivery, isTrue);
        expect(store.hasSyncEnabled, isTrue);
      },
    );

    testWidgets(
      'A restored journal stays local after enrollment until sync is confirmed',
      (t) async {
        final dir = Directory.systemTemp.createTempSync('denoti-restored-');
        addTearDown(() => dir.deleteSync(recursive: true));
        final day = DateTime(2026, 12, 28);
        final original = JournalStore.open(dir);
        original.save(day, (mood: 4, note: 'Restored entry'));
        original.close();

        final restored = Directory('${dir.path}/restored')..createSync();
        final copy = File('${dir.path}/denoti.sqlite')
            .copySync('${restored.path}/denoti.sqlite');
        final db = sqlite3.open(copy.path);
        try {
          db.execute('''
            CREATE TABLE journal_restore_policy(id INTEGER PRIMARY KEY CHECK(id=1));
            INSERT INTO journal_restore_policy(id) VALUES(1);
          ''');
        } finally {
          db.close();
        }

        final s = await start(t, directory: restored);
        api.peerPresent = true;
        await t.verify('google');
        expect(account.trust!.trusted, isTrue);
        expect(account.trust!.verifiedPeerIds, [_remote]);
        expect(store.hasSyncEnabled, isFalse);
        expect(account.syncChannel!.sync.pendingCount, 0);

        await restart(t);
        await t.showAccount(client, account, store);
        final toggle = find.byKey(const ValueKey('sync-enabled'));
        expect(t.widget<SwitchListTile>(toggle).value, isFalse);
        await t.openDialog(toggle);
        expect(find.textContaining(s.syncScope), findsOneWidget);
        await t.answerTrust(false);
        expect(store.hasSyncEnabled, isFalse);
        expect(account.syncChannel!.sync.pendingCount, 0);
        expect(store.readBetween(day, day)[day]?.note, 'Restored entry');

        await t.openDialog(toggle);
        await t.answerTrust(true);
        expect(t.widget<SwitchListTile>(toggle).value, isTrue);
        expect(store.hasSyncEnabled, isTrue);
        expect(account.syncChannel!.sync.pendingCount, greaterThan(0));
      },
    );

    testWidgets(
      'Opening a second device starts sync without revisiting settings',
      (t) async {
        final s = await start(t);
        await t.verify('google');
        expect(find.text(s.syncAwaitingPair), findsOneWidget);
        expect(account.trust!.verifiedPeerIds, isEmpty);
        api.peerPresent = true;
        account.pause();
        account.resume(store);
        await t.pumpAndSettle();
        expect(account.trust!.verifiedPeerIds, [_remote]);
        expect(find.text(s.syncAwaitingPair), findsNothing);
        expect(_trust('revoke-$_remote'), findsOneWidget);
        expect(_trust('check-$_remote'), findsNothing);
        expect(api.registrations, 1);
      },
    );

    testWidgets('Offline sign-in finishes enrollment on the open page', (
      t,
    ) async {
      final s = await start(t);
      api.unavailable = true;
      await t.verify('google');
      expect(account.restoreIssue, DeliveryIssue.connection);
      expect(store.hasSyncEnabled, isFalse);
      api.unavailable = false;
      await t.pump(const Duration(seconds: 2));
      await t.pumpAndSettle();
      expect(account.restoreIssue, isNull);
      expect(account.syncChannel!.sync.queuedDelivery, isTrue);
      expect(api.registrations, 1);
      expect(find.text(s.trustError), findsNothing);
      expect(find.text(s.authError), findsNothing);
      expect(find.text('Google'), findsOneWidget);
      expect(client.browserCount, 1);
    });

    testWidgets(
      'A profile outage before registration does not strand sign-in',
      (t) async {
        await start(t);
        client.profileFailure = SyncFailure.unavailable;
        await t.verify('google');
        expect(account.restoreIssue, DeliveryIssue.connection);
        client.profileFailure = null;
        await t.pump(const Duration(seconds: 2));
        await t.pumpAndSettle();
        expect(account.restoreIssue, isNull);
        expect(store.hasSyncEnabled, isTrue);
        expect(api.registrations, 1);
        expect(find.text('Google'), findsOneWidget);
      },
    );

    testWidgets(
      'Network recovery retries an offline sign-in once, respecting pause and manual stop',
      (t) async {
        final network = StreamController<bool>.broadcast();
        addTearDown(network.close);
        await start(t);
        await t.verify('google');
        await account.syncChannel!.disable();
        api.rotationFailure = AuthFailure.unavailable;
        await restart(t, network: network.stream);
        expect(account.syncChannel, isNull);
        expect(account.restoreIssue, DeliveryIssue.connection);
        expect(api.rotations, hasLength(1));
        network.add(false);
        network.add(true);
        network.add(true);
        await t.pump(Duration.zero);
        expect(api.rotations, hasLength(2));
        expect(account.restoreIssue, DeliveryIssue.connection);
        // The route was ready before the API. Restart the delay at one second.
        await t.pump(const Duration(seconds: 1));
        expect(api.rotations, hasLength(3));
        account.pause();
        api.rotationFailure = null;
        network.add(false);
        network.add(true);
        await t.pump(const Duration(seconds: 4));
        expect(api.rotations, hasLength(3));
        account.resume(store);
        await t.pumpAndSettle();
        expect(api.rotations, hasLength(4));
        expect(account.connected, isTrue);
        network.add(false);
        network.add(true);
        await t.pump(const Duration(seconds: 4));
        expect(api.rotations, hasLength(4));
        expect(account.syncChannel!.sync.enabled, isFalse);
      },
    );

    testWidgets(
      'Reconnection during account restoration waits for the failed request',
      (t) async {
        final network = StreamController<bool>.broadcast();
        addTearDown(network.close);
        await start(t);
        await t.verify('google');
        await account.syncChannel!.disable();
        api.rotationFailure = AuthFailure.unavailable;
        api.rotationGate = Completer<void>();
        await restart(t, network: network.stream);
        expect(account.restoring, isTrue);
        network.add(false);
        network.add(true);
        await t.pump(Duration.zero);
        expect(api.rotations, hasLength(1));
        api.rotationGate!.complete();
        await t.pump(Duration.zero);
        expect(api.rotations, hasLength(2));
        expect(account.restoreIssue, DeliveryIssue.connection);
        await t.pump(const Duration(milliseconds: 500));
        expect(api.rotations, hasLength(2));
      },
    );

    testWidgets(
      'Offline rotation backs off and resumes without a lifecycle event',
      (t) async {
        await start(t);
        await t.verify('google');
        api.rotationFailure = AuthFailure.unavailable;
        await restart(t);
        expect(account.restoreIssue, DeliveryIssue.connection);
        expect(api.rotations, ['refresh']);
        await t.pump(const Duration(seconds: 1));
        expect(api.rotations, hasLength(2));
        await t.pump(const Duration(seconds: 1));
        expect(api.rotations, hasLength(2));
        api.rotationFailure = null;
        await t.pump(const Duration(seconds: 1));
        await t.pumpAndSettle();
        expect(api.rotations, hasLength(3));
        expect(account.connected, isTrue);
        expect(account.restoreIssue, isNull);
        expect(account.syncChannel!.sync.enabled, isTrue);
        await t.pump(const Duration(minutes: 1));
        expect(api.rotations, hasLength(3));
      },
    );

    testWidgets(
      'Declining Keychain preserves pending edits through an offline unlock',
      (t) async {
        await start(t);
        api.peerPresent = true;
        final day = DateTime(2026, 12, 26);
        store.save(day, (mood: 3, note: 'offline'));
        await t.verify('google');
        final pending = account.syncChannel!.sync.pendingCount;
        expect(pending, greaterThan(0));
        vault.needsAccess = true;
        await restart(t);
        await t.showAccount(client, account, store);
        final unlock = _key('unlock-vault');
        await t.choose(unlock);
        await t.pump(const Duration(minutes: 1));
        expect(vault.prompts, 1);
        expect(api.rotations, isEmpty);
        expect(unlock, findsOneWidget);
        expect(account.syncChannel, isNull);
        vault.needsAccess = false;
        api.rotationFailure = AuthFailure.unavailable;
        await t.choose(unlock);
        expect(unlock, findsNothing);
        expect(vault.prompts, 2);
        expect(account.syncChannel?.sync.pendingCount, pending);
        expect(account.connected, isFalse);
        api.rotationFailure = null;
        account.retrySync(store);
        await t.pumpAndSettle();
        expect(account.connected, isTrue);
        expect(account.syncChannel!.sync.pendingCount, pending);
        expect(vault.prompts, 2);
        expect(find.text('Google'), findsOneWidget);
      },
    );

    testWidgets(
      'Keychain unlock retries opening a busy journal without another prompt',
      (t) async {
        final dir = Directory.systemTemp.createTempSync('denoti-retry-');
        addTearDown(() => dir.deleteSync(recursive: true));
        final s = await start(t, directory: dir);
        api.peerPresent = true;
        store.save(DateTime(2026, 12, 26), (mood: 4, note: 'waiting'));
        await t.verify('google');
        final pending = account.syncChannel!.sync.pendingCount;
        expect(pending, greaterThan(0));
        vault.needsAccess = true;
        await restart(t);
        await t.showAccount(client, account, store);
        final reader = sqlite3.open('${dir.path}/denoti.sqlite');
        try {
          reader.execute('BEGIN');
          reader.select('SELECT 1 FROM sync_consent');
          vault.needsAccess = false;
          await t.choose(_key('unlock-vault'));
          expect(account.connected, isTrue);
          expect(account.syncChannel, isNull);
          expect(account.restoreIssue, DeliveryIssue.local);
          expect(find.text(s.saveError), findsNothing);
        } finally {
          reader.close();
        }
        await t.pump(const Duration(seconds: 2));
        await t.pumpAndSettle();
        expect(account.syncChannel?.sync.pendingCount, pending);
        expect(account.restoreIssue, isNull);
        expect(vault.prompts, 1);
        expect(api.rotations, ['refresh']);
      },
    );

    testWidgets(
      'Blocked background renewal offers unlock and adopts the new grant once',
      (t) async {
        final s = await start(t);
        client.lifetime = const Duration(seconds: 45);
        vault.denyRotationWrite = true;
        await t.verify('google');
        final unlock = _key('unlock-vault');
        expect(unlock, findsOneWidget);
        expect(vault.prompts, 0);
        expect(client.lastProfileToken, _access);
        expect(api.rotations, ['refresh']);
        vault.needsAccess = true;
        await t.choose(unlock);
        await t.pump(const Duration(seconds: 10));
        expect(unlock, findsOneWidget);
        expect(vault.prompts, 1);
        expect(jsonDecode(vault.data!)['refreshToken'], 'refresh');
        vault.needsAccess = false;
        vault.denyRotationWrite = false;
        client.offline = true;
        await t.choose(unlock);
        expect(vault.prompts, 2);
        expect(unlock, findsNothing);
        expect(find.text(s.authConnected), findsOneWidget);
        expect(jsonDecode(vault.data!)['refreshToken'], 'next');
        client.offline = false;
        await t.pump(const Duration(seconds: 2));
        await t.pumpAndSettle();
        expect(client.lastProfileToken, 'B' * 43);
        expect(account.syncChannel!.sync.enabled, isTrue);
        expect(api.rotations, ['refresh']);
      },
    );

    testWidgets('Offline registration retry stops on pause and sign-out', (
      t,
    ) async {
      final s = await start(t);
      api.unavailable = true;
      await t.verify('google');
      account.pause();
      api.unavailable = false;
      await t.pump(const Duration(minutes: 1));
      expect(api.registrations, 0);
      api.unavailable = true;
      account.resume(store);
      await t.pumpAndSettle();
      expect(account.restoreIssue, DeliveryIssue.connection);
      await t.openDialog(find.text(s.authSignOut));
      await t.answerTrust(true);
      api.unavailable = false;
      await t.pump(const Duration(minutes: 1));
      expect(api.registrations, 0);
      expect(account.connected, isFalse);
      expect(store.hasSyncEnabled, isFalse);
      expect(vault.data, isNull);
    });

    testWidgets(
      'Unavailable account registration retries automatically on resume',
      (t) async {
        await start(t);
        api.unavailable = true;
        await t.verify('google');
        expect(account.connected, isTrue);
        expect(store.hasSyncEnabled, isFalse);
        await t.pumpWidget(const SizedBox.shrink());
        account.pause();
        api.unavailable = false;
        api.peerPresent = true;
        account.resume(store);
        await t.pumpAndSettle();
        expect(account.restoreIssue, isNull);
        expect(account.trust!.verifiedPeerIds, [_remote]);
        expect(account.syncChannel!.sync.queuedDelivery, isTrue);
        expect(api.registrations, 1);
      },
    );

    testWidgets(
      'Leaving settings during registration still starts account sync',
      (t) async {
        await start(t, platform: 'ios');
        api.peerPresent = true;
        final gate = api.registrationGate = Completer<void>();
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(web, (_) async => _Client.appCode);
        addTearDown(() => messenger.setMockMethodCallHandler(web, null));
        await t.tap(_key('google'));
        await t.pump();
        expect(account.connected, isTrue);
        expect(store.hasSyncEnabled, isFalse);
        await t.pumpWidget(const SizedBox.shrink());
        gate.complete();
        await t.pumpAndSettle();
        expect(api.registrations, 1);
        expect(account.trust!.verifiedPeerIds, [_remote]);
        expect(store.hasSyncEnabled, isTrue);
      },
    );

    testWidgets('A failed enrollment can resume without a new Google login', (
      t,
    ) async {
      await start(t);
      api.unavailable = true;
      await t.verify('google');
      await restart(t);
      expect(account.connected, isTrue);
      expect(account.restoreIssue, DeliveryIssue.connection);
      api.unavailable = false;
      account.retrySync(store);
      await t.pumpAndSettle();
      expect(account.restoreIssue, isNull);
      expect(account.syncChannel!.sync.queuedDelivery, isTrue);
    });

    testWidgets(
      'A manually disabled device stays off after restart without a peer',
      (t) async {
        debugAppleServicesOverride = false;
        addTearDown(() => debugAppleServicesOverride = null);
        final s = await start(t);
        api.revoked = true;
        await t.verify('google');
        expect(account.trust!.trusted, isTrue);
        expect(store.hasSyncEnabled, isTrue);
        await t.choose(find.byKey(const ValueKey('sync-enabled')));
        expect(store.hasSyncEnabled, isFalse);

        await restart(t);
        expect(account.restoring, isFalse);
        expect(account.restoreIssue, isNull);
        expect(api.rotations, ['refresh']);
        expect(account.connected, isTrue);
        await t.showAccount(client, account, store);
        expect(find.text(s.authConnected), findsOneWidget);
        expect(find.text(s.trustReady), findsOneWidget);
        expect(account.trust!.verifiedPeerIds, isEmpty);
        expect(api.rotations, ['refresh']);
        expect(store.hasSyncEnabled, isFalse);
      },
    );
  });

  testWidgets('Google only shows safe categories for the failing step', (
    t,
  ) async {
    final client = _Client(platform: 'macos');
    final s = await t.open(client);
    final messenger = t.binding.defaultBinaryMessenger;
    String? failure;
    messenger.setMockMethodCallHandler(web, (_) async {
      if (failure case final code?) {
        throw PlatformException(
          code: code,
          message: 'private-info',
          details: _Client.appCode,
        );
      }
      return _Client.appCode;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(web, null));
    Future<void> verify(String label) async {
      await t.choose(_key('google'));
      expect(find.text('${s.authError} [Google/$label]'), findsOneWidget);
      expect(find.textContaining('private-info'), findsNothing);
      expect(find.textContaining(_Client.appCode), findsNothing);
      expect(_key('code'), findsNothing);
    }

    for (final issue in WebAuthIssue.values) {
      failure = issue.name;
      await verify('browser/${issue.name}');
    }
    failure = 'private-info';
    await verify('browser/unavailable');
    failure = null;
    client.finishFailure = AuthFailure.invalid;
    await verify('finish/invalid');
    expect(client.methods, isEmpty);
    client.finishFailure = null;
    client.profileFailure = SyncFailure.unavailable;
    await verify('profile/unavailable');
    expect(client.methods, {'google'});
  });

  testWidgets('Automatic Google linking still needs explicit confirmation', (
    t,
  ) async {
    final client = _Client(platform: 'macos');
    final s = await t.open(client);
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(web, (_) async => _Client.appCode);
    addTearDown(() => messenger.setMockMethodCallHandler(web, null));
    await t.verify('apple');
    await t.choose(_key('google'));
    expect(client.methods, {'apple'});
    expect(find.text(s.authConfirmLink), findsOneWidget);
    expect(_key('code'), findsNothing);
    await t.choose(_key('confirm-link'));
    expect(client.methods, {'apple', 'google'});
  });

  testWidgets('Leaving the account screen cancels only the pending sheet', (
    t,
  ) async {
    final client = _Client(platform: 'macos');
    await t.open(client);
    final messenger = t.binding.defaultBinaryMessenger;
    final reply = Completer<String>();
    final calls = <String>[];
    messenger.setMockMethodCallHandler(web, (call) async {
      calls.add(call.method);
      if (call.method == 'authenticate') return reply.future;
      expect(call.arguments, {'state': _Client.state});
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(web, null));
    await t.tap(_key('google'));
    await t.pump();
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump();
    expect(calls, ['authenticate', 'cancel']);
    reply.complete(_Client.appCode);
    await t.pumpAndSettle();
    expect(client.methods, isEmpty);
    expect(t.takeException(), isNull);
  });
  testWidgets('Retry bypasses backoff once and respects a paused account', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final (:account, :trust, :s) = await t.openOfflineStatus(store);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    t.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    final retry = _status('retry');
    expect(find.text(s.syncFailed), findsOneWidget);
    expect(find.text(s.syncConnectionError), findsOneWidget);
    expect(
      find.descendant(of: retry, matching: find.text(s.retry)),
      findsOneWidget,
    );
    await t.ensureVisible(retry);
    await t.pumpAndSettle();
    final before = trust.attempts;
    expect(before, greaterThan(0));
    final gate = trust.retryGate = Completer<void>();
    await t.tap(retry);
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(trust.attempts, before + 1);
    expect(find.text(s.syncSending), findsOneWidget);
    expect(t.widget<FilledButton>(retry).onPressed, isNull);
    gate.complete();
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(retry).onPressed, isNotNull);
    account.pause();
    await t.pump();
    expect(find.text(s.paused), findsOneWidget);
    expect(t.widget<FilledButton>(retry).onPressed, isNull);
    await t.pump(const Duration(seconds: 10));
    expect(trust.attempts, before + 1);
    account.resume(store);
    await t.pumpAndSettle();
    expect(trust.attempts, before + 2);
    expect(t.widget<FilledButton>(retry).onPressed, isNotNull);
  });

  testWidgets('Rejected renewal hides the previous account’s delivery status', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final (:account, :trust, :s) = await t.openOfflineStatus(store);
    expect(_status('pending'), findsOneWidget);
    trust.failure = AuthFailure.unauthorized;
    await t.choose(_status('retry'));
    expect(account.connected, isFalse);
    expect(find.text(s.authSessionEnded), findsOneWidget);
    expect(_status('account'), findsOneWidget);
    expect(_status('retry'), findsNothing);
    expect(_status('pending'), findsNothing);
    expect(_status('last'), findsNothing);
    expect(store.hasSyncEnabled, isTrue);
    final before = trust.attempts;
    await t.pump(const Duration(minutes: 1));
    expect(trust.attempts, before);
  });

  testWidgets(
    'Sync status updates counts, confirmed expiry and last exchange without journal text',
    (t) async {
      final directory = Directory.systemTemp.createTempSync('denoti-status-');
      addTearDown(() => directory.deleteSync(recursive: true));
      final store = JournalStore.open(directory);
      addTearDown(store.close);
      store.save(DateTime(2026, 12, 19), (mood: 4, note: 'Локальний запис'));
      final (:account, :s, trust: _) = await t.openOfflineStatus(store);
      final sync = account.syncChannel!.sync;
      String value(String name) => t.widget<Text>(_status(name)).data!;
      final initial = sync.pendingCount;
      expect(initial, greaterThan(0));
      expect(value('pending'), '$initial');
      expect(value('queued'), '0');
      expect(value('last'), s.syncNever);
      expect(_status('expires'), findsNothing);
      final expiry = DateTime.now().add(const Duration(days: 7));
      final db = sqlite3.open('${directory.path}/denoti.sqlite');
      try {
        db.execute(
          '''
            UPDATE sync_pending SET queued_until = ?
            WHERE sequence = (SELECT min(sequence) FROM sync_pending)
          ''',
          [expiry.millisecondsSinceEpoch],
        );
        expect(db.updatedRows, 1);
      } finally {
        db.close();
      }
      store.save(DateTime(2026, 12, 20), (mood: 3, note: 'Локальна зміна'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 250));
      await t.pumpAndSettle();
      expect(value('pending'), '$initial');
      expect(value('decisions'), '0');
      expect(value('queued'), '1');
      final date = DateFormat.yMMMd(s.localeName);
      expect(value('expires'), contains(date.format(expiry)));
      expect(value('last'), s.syncNever);
      const day = '2026-12-18';
      final incoming = JournalRecord(
        journalId(_profile, 'day', day),
        'day',
        {},
      ).edit(_remote, {'day': day, 'mood': '2', 'note': 'Приватний запис'});
      expect(
        await sync.receive(
          _remote,
          SyncChange.uuid(),
          utf8.encode(incoming.encode()),
        ),
        isTrue,
      );
      await t.pumpAndSettle();
      final last = sync.deliveryStats.lastExchangeAt!.toLocal();
      expect(value('last'), contains(date.format(last)));
      expect(value('queued'), '1');
      expect(find.textContaining('Приватний запис'), findsNothing);
      expect(find.textContaining('Локальна зміна'), findsNothing);
      expect(_status('compare'), findsNothing);
      const otherDay = '2026-12-20';
      final conflicting =
          JournalRecord(journalId(_profile, 'day', otherDay), 'day', {}).edit(
            _remote,
            {'day': otherDay, 'mood': '3', 'note': 'Правка з телефона'},
          );
      expect(
        await sync.receive(_remote, SyncChange.uuid(), conflicting.bytes()),
        isTrue,
      );
      await t.pumpAndSettle();
      expect(value('decisions'), '1');
      expect(find.textContaining('Правка з телефона'), findsNothing);
      await t.choose(_status('compare'));
      expect(find.text('Правка з телефона'), findsOneWidget);
      expect(find.text('Локальна зміна'), findsOneWidget);
      await t.choose(find.byKey(const ValueKey('sync-later')));
      expect(value('decisions'), '1');
    },
  );

  for (final failure in [AuthFailure.unavailable, AuthFailure.conflict]) {
    testWidgets(
      'Reconnection during delivery retries only connection errors ($failure)',
      (t) async {
        final store = JournalStore.memory();
        addTearDown(store.close);
        final (:account, :trust, s: _) = await t.openOfflineStatus(store);
        final channel = account.syncChannel!;
        trust.failure = failure;
        trust.retryGate = Completer<void>();
        account.pause();
        account.resume(store);
        await t.pump(Duration.zero);
        expect(channel.status.value.busy, isTrue);
        final started = trust.attempts;
        channel.networkRestored();
        channel.networkRestored();
        await t.pump(Duration.zero);
        expect(trust.attempts, started);
        trust.retryGate!.complete();
        await t.pump(Duration.zero);
        final retry = failure == AuthFailure.unavailable;
        expect(
          channel.status.value.issue,
          retry ? DeliveryIssue.connection : DeliveryIssue.trust,
        );
        expect(trust.attempts, started + (retry ? 1 : 0));
        account.pause();
        channel.networkRestored();
        await t.pump(const Duration(seconds: 3));
        expect(trust.attempts, started + (retry ? 1 : 0));
      },
    );
  }

  testWidgets(
    'Outdated devices receive no data until updated, and manual disable still works',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 650);
      addTearDown(t.view.reset);
      final client = _Client();
      final vault = _Vault();
      final trust = _OfflineSession(client, vault);
      final roster = trust.api as _Trust;
      roster.peerUpdated = false;
      final store = JournalStore.memory();
      addTearDown(store.close);
      final day = DateTime(2026, 12, 20);
      store.save(day, (mood: 4, note: 'Прогулянка'));
      final s = await t.open(client, trust: trust, store: store);
      final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
      final toggle = find.byKey(const ValueKey('sync-enabled'));
      await t.verify('google');
      expect(t.widget<SwitchListTile>(toggle).value, isTrue);
      expect(trust.verifiedPeerIds, isEmpty);
      expect(account.syncChannel!.sync.pendingCount, 0);
      expect(find.text(s.syncUpdateDevice), findsWidgets);
      expect(_trust('check-$_remote'), findsNothing);
      roster.peerUpdated = true;
      await t.choose(_trust('refresh'));
      expect(find.text(s.syncUpdateDevice), findsNothing);
      expect(trust.verifiedPeerIds, [_remote]);
      expect(find.text(s.syncAwaitingPair), findsNothing);
      expect(t.widget<SwitchListTile>(toggle).value, isTrue);
      expect(store.hasSyncEnabled, isTrue);
      expect(find.text(s.syncQueueTerms), findsOneWidget);
      expect(find.text(s.syncConsentRequired), findsNothing);
      expect(trust.attempts, greaterThan(0));
      expect(find.text(s.syncRetrying), findsOneWidget);
      account.pause();
      final before = trust.attempts;
      await t.pump(const Duration(seconds: 10));
      expect(trust.attempts, before);
      account.resume(store);
      await t.pumpAndSettle();
      expect(trust.attempts, greaterThan(before));
      await t.choose(toggle);
      expect(store.hasSyncEnabled, isFalse);
      expect(t.widget<SwitchListTile>(toggle).value, isFalse);
      expect(store.readBetween(day, day)[day]?.note, 'Прогулянка');

      await t.openDialog(toggle);
      expect(find.textContaining(s.syncScope), findsOneWidget);
      expect(find.textContaining(s.syncExcluded), findsOneWidget);
      expect(find.textContaining(s.authLocalInfo), findsOneWidget);
      await t.answerTrust(true);
      await t.openDialog(find.text(s.authSignOut));
      await t.answerTrust(true);
      expect(store.hasSyncEnabled, isFalse);
      expect(store.readBetween(day, day)[day]?.note, 'Прогулянка');
    },
  );

  testWidgets(
    'Category choices are staged before sign-in and honored on first sync',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      final store = JournalStore.memory();
      addTearDown(store.close);
      final client = _Client();
      final trust = _OfflineSession(client, _Vault());
      final s = await t.open(client, trust: trust, store: store);
      final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
      final row = find.byKey(const ValueKey('sync-categories'));
      final save = find.byKey(const ValueKey('sync-categories-apply'));
      final cancel = find.byKey(const ValueKey('sync-categories-cancel'));
      Finder tile(SyncCategory category) =>
          find.byKey(ValueKey('sync-category-${category.name}'));
      SwitchListTile toggle(SyncCategory category) =>
          t.widget<SwitchListTile>(tile(category));
      final original = Set.of(store.syncCategories);
      const child = SyncCategory.entries;
      const parent = SyncCategory.areas;
      final chosen = SyncCategory.allowed(original.where((c) => c != parent));
      expect(row, findsOneWidget);
      expect(account.connected, isFalse);
      await t.choose(row);
      expect(find.text(s.syncCategoriesHint), findsOneWidget);
      expect(find.byKey(const ValueKey('sync-attachments')), findsNothing);
      await t.choose(tile(parent));
      expect(toggle(child).value, isFalse);
      expect(toggle(child).onChanged, isNull);
      expect(
        find.descendant(
          of: tile(child),
          matching: find.text(s.syncRequires(s.syncCatAreas)),
        ),
        findsOneWidget,
      );
      expect(toggle(SyncCategory.relationships).onChanged, isNull);
      expect(find.textContaining(s.settingsOff), findsWidgets);
      expect(store.syncCategories, original);
      await t.choose(cancel);
      expect(store.syncCategories, original);
      await t.choose(row);
      expect(toggle(child).value, isTrue);
      await t.choose(tile(parent));
      await t.choose(save);
      expect(store.syncCategories, chosen);
      expect(
        find.text('${chosen.length}/${SyncCategory.values.length}'),
        findsOneWidget,
      );
      await t.verify('google');
      final sync = account.syncChannel!.sync;
      expect(sync.enabled, isTrue);
      expect(sync.categories, chosen);
      expect(sync.attachmentsEnabled, isFalse);
      expect(row, findsOneWidget);

      await t.choose(row);
      await t.choose(tile(parent));
      expect(toggle(child).onChanged, isNotNull);
      expect(toggle(child).value, isFalse);
      await t.choose(save);
      expect(sync.categories, {...chosen, parent});
      await t.choose(find.byKey(const ValueKey('sync-enabled')));
      expect(sync.enabled, isFalse);
      await t.choose(row);
      await t.choose(tile(parent));
      await t.choose(save);
      expect(sync.enabled, isFalse);
      expect(store.syncCategories, chosen);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'All categories can be cleared and restored without a configured account',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.view.reset);
      final store = JournalStore.memory();
      addTearDown(store.close);
      final session = AccountSession(null);
      addTearDown(session.dispose);
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: AccountPage(session: session, store: store),
        ),
      );
      await t.pumpAndSettle();
      final row = find.byKey(const ValueKey('sync-categories'));
      final apply = find.byKey(const ValueKey('sync-categories-apply'));
      await t.choose(row);
      for (final category in SyncCategory.values) {
        final control = find.byKey(ValueKey('sync-category-${category.name}'));
        if (t.widget<SwitchListTile>(control).value) await t.choose(control);
      }
      expect(store.syncCategories, isNotEmpty);
      await t.choose(apply);
      expect(store.syncCategories, isEmpty);
      await t.choose(row);
      final first = SyncCategory.values.firstWhere((c) => c.requires.isEmpty);
      await t.choose(find.byKey(ValueKey('sync-category-${first.name}')));
      await t.choose(apply);
      expect(store.syncCategories, {first});
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('An expired session cannot apply a stale category selection', (
    t,
  ) async {
    debugAppleServicesOverride = false;
    addTearDown(() => debugAppleServicesOverride = null);
    final client = _Client();
    final store = JournalStore.memory();
    addTearDown(store.close);
    final initial = Set.of(store.syncCategories);
    final trust = _OfflineSession(client, _Vault());
    await t.open(client, trust: trust, store: store);
    await t.verify('google');
    final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
    account.pause();
    await t.choose(find.byKey(const ValueKey('sync-categories')));
    await t.choose(find.byKey(const ValueKey('sync-category-day')));
    await t.pump(const Duration(minutes: 6));
    await t.pumpAndSettle();
    expect(account.connected, isFalse);
    await t.choose(find.byKey(const ValueKey('sync-categories-apply')));
    expect(store.syncCategories, initial);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Attachment consent is separate, revocable and reset by disabling sync',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      final client = _Client();
      final trust = _OfflineSession(client, _Vault());
      final store = JournalStore.memory();
      addTearDown(store.close);
      final day = DateTime(2026, 12, 20);
      const entry = (mood: 4, note: 'Ескіз');
      final bytes = utf8.encode('stroke');
      store.saveDay(
        day,
        entry,
        {},
        attachments: [DayAttachment.create(AttachmentKind.ink, bytes)],
      );
      final s = await t.open(client, trust: trust, store: store);
      await t.verify('google');
      final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
      final channel = account.syncChannel!;
      final sync = find.byKey(const ValueKey('sync-enabled'));
      final files = find.byKey(const ValueKey('sync-attachments'));
      final details = find.textContaining(s.syncAttachmentsConsent);
      void expectConsent(bool enabled) {
        expect(t.widget<SwitchListTile>(sync).value, isTrue);
        expect(t.widget<SwitchListTile>(files).value, enabled);
        expect(channel.sync.attachmentsEnabled, enabled);
      }

      void expectLocalCopy() {
        expect(store.readBetween(day, day)[day], entry);
        final saved = store.readAttachments(day, day)[day]!.single;
        expect(saved.kind, AttachmentKind.ink);
        expect(store.attachmentBytes(saved), bytes);
      }

      expectConsent(false);
      final pending = channel.sync.pendingCount;
      expect(pending, greaterThan(0));
      await t.openDialog(files);
      expect(details, findsOneWidget);
      expect(find.text(s.cancel), findsOneWidget);
      expect(channel.sync.attachmentsEnabled, isFalse);
      await t.answerTrust(false);
      expectConsent(false);

      await t.openDialog(files);
      expect(details, findsOneWidget);
      await t.answerTrust(true);
      expectConsent(true);
      await t.choose(files);
      expect(_trust('confirm'), findsNothing);
      expectConsent(false);
      expect(channel.sync.pendingCount, pending);
      expectLocalCopy();

      await t.openDialog(files);
      await t.answerTrust(true);
      expectConsent(true);
      await t.choose(sync);
      expect(t.widget<SwitchListTile>(sync).value, isFalse);
      expect(channel.sync.attachmentsEnabled, isFalse);
      expectLocalCopy();
      await t.openDialog(sync);
      await t.answerTrust(true);
      expectConsent(false);
      expectLocalCopy();
    },
  );

  testWidgets(
    'Existing live sync needs a separate confirmation for queued delivery',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      final directory = Directory.systemTemp.createTempSync('denoti-upgrade-');
      addTearDown(() => directory.deleteSync(recursive: true));
      final store = JournalStore.open(directory);
      addTearDown(store.close);
      final db = sqlite3.open('${directory.path}/denoti.sqlite');
      try {
        db.execute('''
          CREATE TABLE sync_consent(
            scope TEXT PRIMARY KEY, dirty INTEGER NOT NULL DEFAULT 0
          )
        ''');
        db.execute('INSERT INTO sync_consent(scope) VALUES(?)', [
          '$_profile/$_local',
        ]);
      } finally {
        db.close();
      }

      final client = _Client();
      final trust = _OfflineSession(client, _Vault());
      final s = await t.open(client, trust: trust, store: store);
      await t.verify('google');
      expect(find.textContaining(s.syncQueueTerms), findsNothing);
      expect(trust.verifiedPeerIds, [_remote]);
      final sync = t
          .widget<SyncConflictSection>(find.byType(SyncConflictSection))
          .sync;
      final upgrade = find.byKey(const ValueKey('sync-queue-consent'));
      expect(sync.enabled, isTrue);
      expect(sync.queuedDelivery, isFalse);
      expect(find.text(s.syncOnlineOnly), findsOneWidget);
      expect(find.text(s.syncConsentRequired), findsOneWidget);
      await t.openDialog(upgrade);
      expect(find.textContaining(s.syncQueueTerms), findsOneWidget);
      await t.answerTrust(false);
      expect(sync.enabled, isTrue);
      expect(sync.queuedDelivery, isFalse);
      await t.openDialog(upgrade);
      await t.answerTrust(true);
      expect(sync.queuedDelivery, isTrue);
      expect(upgrade, findsNothing);
      expect(find.text(s.syncOnlineOnly), findsNothing);
      expect(find.text(s.syncQueueTerms), findsOneWidget);
    },
  );

  testWidgets('An opted-in journal resumes delivery after a cold start', (
    t,
  ) async {
    debugAppleServicesOverride = false;
    addTearDown(() => debugAppleServicesOverride = null);
    final client = _Client();
    final vault = _Vault();
    final store = JournalStore.memory();
    addTearDown(store.close);
    final trust = _OfflineSession(client, vault);
    await t.open(client, trust: trust, store: store);
    await t.verify('google');
    expect(trust.verifiedPeerIds, [_remote]);
    final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
    await t.pumpWidget(const SizedBox.shrink());
    account.pause();
    await t.pump(const Duration(minutes: 6));
    expect(account.connected, isFalse);
    expect(store.hasSyncEnabled, isTrue);
    final restored = _OfflineSession(client, vault);
    final fresh = AccountSession(client, trust: restored);
    try {
      vault.locked = true;
      fresh.resume(store);
      await t.pump();
      expect(restored.restores, 1);
      expect(restored.attempts, 0);
      vault.locked = false;
      await t.pump(const Duration(seconds: 2));
      expect(restored.restores, 2);
      expect(restored.attempts, greaterThan(0));
      expect(fresh.connected, isFalse);
      client.offline = true;
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('uk'),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: AccountPage(session: fresh, store: store),
        ),
      );
      await t.pumpAndSettle();
      final toggle = find.byKey(const ValueKey('sync-enabled'));
      expect(t.widget<SwitchListTile>(toggle).value, isTrue);
      final s = Strings.of(t.element(toggle));
      expect(find.text(s.syncQueueTerms), findsOneWidget);
      expect(find.text(s.syncConsentRequired), findsNothing);
      await t.choose(toggle);
      expect(store.hasSyncEnabled, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    } finally {
      fresh.dispose();
    }
  });

  testWidgets('Vault retries are bounded and stop when no longer active', (
    t,
  ) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final client = _Client();
    final vault = _Vault();
    final trust = _OfflineSession(client, vault);
    final account = AccountSession(client, trust: trust);
    account.resume(store);
    await t.pump();
    expect(trust.restores, 0);
    final sync = store.openSync(
      profileId: _profile,
      deviceId: _local,
      peers: () => const [_remote],
      seal: trust.sealChange,
    );
    addTearDown(sync.close);
    await sync.enable();
    account.resume(store);
    await t.pump();
    await t.pump(const Duration(seconds: 30));
    expect(trust.restores, 1, reason: 'An empty vault needs no retries');

    vault.locked = true;
    account.resume(store);
    await t.pump();
    account.pause();
    await t.pump(const Duration(seconds: 30));
    expect(trust.restores, 2);
    account.resume(store);
    await t.pump();
    await t.pump(const Duration(seconds: 30));
    expect(trust.restores, 6, reason: 'Only three retries per resume');
    account.resume(store);
    await t.pump();
    await sync.disable();
    await t.pump(const Duration(seconds: 30));
    expect(trust.restores, 7);
    await sync.enable();
    account.resume(store);
    await t.pump();
    account.dispose();
    await t.pump(const Duration(seconds: 30));
    expect(trust.restores, 8);
    expect(trust.attempts, 0);
  });

  testWidgets('Signing out cancels a pending vault retry', (t) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final client = _Client(platform: 'android');
    final vault = _Vault();
    final trust = _OfflineSession(client, vault);
    final sync = store.openSync(
      profileId: _profile,
      deviceId: _local,
      peers: () => const [_remote],
      seal: trust.sealChange,
    );
    await sync.enable();
    sync.close();
    final s = await t.open(client, trust: trust, store: store);
    final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
    vault.locked = true;
    account.resume(store);
    await t.pump();
    expect(trust.restores, 1);
    await t.choose(_key('google'));
    await t.choose(find.text(s.authSignOut));
    await t.pump(const Duration(seconds: 10));
    expect(account.connected, isFalse);
    expect(trust.restores, 1);
    expect(trust.attempts, 0);
  });

  testWidgets(
    'A paused account resolves a legacy field and retains unsent changes after expiry',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      final client = _Client();
      final store = JournalStore.memory();
      addTearDown(store.close);
      final trust = TrustedSession(
        api: _Trust(),
        origin: client.origin,
        vault: _Vault(),
      );
      final s = await t.open(client, store: store, trust: trust);
      await t.verify('google');
      // This scenario uses the original single-record wire format.
      await t.choose(find.byKey(const ValueKey('sync-enabled')));
      expect(trust.verifiedPeerIds, [_remote]);
      final sync = t
          .widget<SyncConflictSection>(find.byType(SyncConflictSection))
          .sync;
      expect(sync.enabled, isFalse);
      final record = await sync.saveArea(
        const Area(
          id: 'books',
          name: 'Книги',
          scale: AreaScale.points,
          question: 'Скільки сторінок?',
        ),
      );
      final remote = SyncChange(
        id: SyncChange.uuid(),
        recordId: record,
        deviceId: _remote,
        version: const {_remote: 1},
        fields: const {'name': 'Читання'},
      );
      expect(await sync.receive(_remote, remote.id, remote.encode()), isTrue);
      await t.pumpAndSettle();
      await t.choose(find.byKey(const ValueKey('sync-conflicts')));
      await t.choose(find.byKey(ValueKey('sync-choose-name-${remote.id}')));
      await t.choose(find.byKey(const ValueKey('sync-confirm')));
      expect(sync.conflicts, isEmpty);
      final area = store.listAreas().singleWhere((area) => area.id == 'books');
      expect(area.name, 'Читання');
      expect(area.question, 'Скільки сторінок?');
      expect(sync.pendingCount, 2);
      await t.pump(const Duration(minutes: 6));
      await t.pumpAndSettle();
      expect(find.text(s.authSessionEnded), findsOneWidget);
      expect(() => sync.conflicts, throwsStateError);
      final reopened = store.openSync(
        profileId: _profile,
        deviceId: _local,
        peers: () => const [_remote],
        seal: trust.sealChange,
      );
      addTearDown(reopened.close);
      expect(reopened.pendingCount, 2);
    },
  );

  testWidgets(
    'Retry after unlock joins automatically and revoking another device requires confirmation',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(368, 680);
      addTearDown(t.view.reset);
      final client = _Client();
      final api = _Trust();
      final vault = _Vault();
      final trust = TrustedSession(
        api: api,
        origin: client.origin,
        vault: vault,
      );
      final store = JournalStore.memory();
      addTearDown(store.close);
      final s = await t.open(client, trust: trust, store: store);
      final section = find.byType(SyncConflictSection);
      expect(section, findsNothing);
      vault.locked = true;
      await t.verify('google');
      expect(section, findsNothing);
      expect(_trust('start'), findsOneWidget);
      expect(find.text(s.trustVaultError), findsOneWidget);
      expect(find.text(s.backupTitle), findsNothing);
      expect(api.here, isNull);
      expect(trust.enrolled, isFalse);
      vault.locked = false;
      await t.choose(_trust('start'));
      expect(trust.trusted, isTrue);
      final sync = t.widget<SyncConflictSection>(section).sync;
      expect(sync.profileId, _profile);
      expect(sync.deviceId, _local);
      await t.choose(find.byKey(const ValueKey('sync-conflicts')));
      expect(find.text(s.syncNoConflicts), findsOneWidget);
      await t.choose(find.byTooltip(s.back));
      expect(_trust('code'), findsNothing);
      expect(trust.verifiedPeerIds, [_remote]);
      expect(t.widget<SyncConflictSection>(section).sync, same(sync));
      expect(find.text(s.trustReady), findsNWidgets(2));
      await t.trustDialog('revoke-$_remote');
      await t.answerTrust(false);
      expect(api.revoked, isFalse);
      await t.trustDialog('revoke-$_remote');
      await t.answerTrust(true);
      expect(api.revoked, isTrue);
      expect(trust.verifiedPeerIds, isEmpty);
      expect(_trust('revoke-$_remote'), findsNothing);
      await t.trustDialog('reset');
      expect(find.text(s.trustResetHint), findsOneWidget);
      await t.answerTrust(false);
      expect(client.signOuts, 0);
      await t.trustDialog('delete');
      await t.answerTrust(false);
      expect(api.deleted, isFalse);
      await t.trustDialog('delete');
      await t.answerTrust(true);
      expect(api.deleted, isTrue);
      expect(section, findsNothing);
      expect(vault.data, isNull);
      expect(find.text(s.authLocal), findsOneWidget);
    },
  );
  testWidgets('Login, cancel, explicit confirmation and sign-out retry', (
    t,
  ) async {
    final client = _Client();
    final s = await t.open(client);
    await t.verify('google');
    expect(find.text(s.authConnected), findsOneWidget);
    expect(_key('google'), findsNothing);
    await t.verify('apple');
    expect(find.text(s.authConfirmLink), findsOneWidget);
    expect(client.confirms, 0);
    await t.choose(find.text(s.cancel));
    expect(client.methods, {'google'});
    await t.verify('apple');
    await t.choose(_key('confirm-link'));
    expect(client.confirms, 1);
    expect(client.methods, {'google', 'apple'});
    expect(_key('apple'), findsNothing);
    client.conflict = true;
    await t.verify('microsoft');
    await t.choose(_key('confirm-link'));
    expect(find.text(s.authConflict), findsOneWidget);
    expect(client.methods, {'google', 'apple'});
    client.offline = true;
    await t.choose(find.text(s.authSignOut));
    expect(find.text(s.authSignOutError), findsOneWidget);
    client.offline = false;
    await t.choose(find.text(s.authSignOut));
    expect(client.signOuts, 2);
    expect(find.text(s.authLocal), findsOneWidget);
    expect(_key('google'), findsOneWidget);
  });

  testWidgets(
    'Web sign-in shows a focused field and requires explicit confirmation',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final client = _Client();
      final s = await t.open(client);
      final messenger = t.binding.defaultBinaryMessenger;
      var pasted = '1234567890123';
      var reads = 0;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          reads++;
          return {'text': pasted};
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      expect(find.text(s.authContinueWith('Google')), findsOneWidget);
      expect(_key('code'), findsNothing);
      await t.choose(_key('google'));
      expect(client.browserCount, 1);
      expect(_key('code').hitTestable(), findsOneWidget);
      expect(find.text(s.authCodeHint), findsOneWidget);
      final field = t.widget<TextField>(_key('code'));
      expect(field.obscureText, isTrue);
      expect(t.testTextInput.isVisible, isTrue);
      expect(reads, 0);
      await t.choose(_key('paste'));
      expect(field.controller!.text, isEmpty);
      expect(t.widget<FilledButton>(_key('finish')).onPressed, isNull);
      pasted = ' abc1-2345-6789\n';
      await t.choose(_key('paste'));
      expect(reads, 2);
      expect(field.controller!.text, _Client.browserCode);
      expect(client.methods, isEmpty);
      pasted = 'unrelated clipboard text';
      await t.choose(_key('paste'));
      expect(field.controller!.text, isEmpty);
      expect(t.widget<FilledButton>(_key('finish')).onPressed, isNull);
      pasted = _Client.browserCode;
      await t.choose(_key('paste'));
      await t.choose(_key('finish'));
      expect(client.methods, {'google'});
      expect(find.text(s.authConnected), findsOneWidget);
      expect(_key('code'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Android opens the native picker, cancel leaves local mode intact',
    (t) async {
      final client = _Client(platform: 'android')..cancel = true;
      final s = await t.open(client);
      await t.choose(_key('google'));
      expect(find.text(s.authLocal), findsOneWidget);
      expect(find.text(s.authError), findsNothing);
      client.cancel = false;
      await t.choose(_key('google'));
      expect(client.browserCount, 0);
      expect(find.text(s.authConnected), findsOneWidget);
      await t.verify('apple');
      expect(client.browserCount, 1);
      await t.pump(const Duration(minutes: 6));
      expect(find.text(s.authSessionEnded), findsOneWidget);
      expect(_key('confirm-link'), findsNothing);
      expect(client.confirms, 0);
    },
  );

  testWidgets(
    'Offline retry, bad code and cancel in a small landscape window',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(640, 320);
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final client = _Client()..offline = true;
      final s = await t.open(client);
      expect(find.text(s.authError), findsOneWidget);
      client.offline = false;
      await t.choose(find.text(s.retry));
      await t.choose(_key('microsoft'));
      await t.enterText(_key('code'), '123456789012');
      await t.pumpAndSettle();
      await t.choose(_key('finish'));
      expect(find.text(s.authCodeInvalid), findsOneWidget);
      expect(_key('code'), findsNothing);
      expect(client.methods, isEmpty);
      await t.choose(_key('apple'));
      expect(t.widget<TextField>(_key('code')).controller!.text, isEmpty);
      await t.choose(find.text(s.cancel));
      expect(find.text(s.authLocal), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
