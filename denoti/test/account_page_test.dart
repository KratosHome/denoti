import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Client extends AuthClient {
  _Client() : super(origin: Uri.https('example.invalid'));
  final methods = <String>{};
  var browserCount = 0, confirms = 0, signOuts = 0;
  bool android = false, cancel = false, conflict = false, offline = false;
  static const browserCode = 'ABC123456789';

  @override
  Future<Set<String>> providers() async {
    if (offline) throw AuthFailure.unavailable;
    return {'google', 'apple', 'microsoft'};
  }

  @override
  Future<Set<String>> linkedProviders(String token) async => {...methods};

  @override
  Future<AuthFlow> start(String provider, {String? token}) async {
    expect(token, methods.isEmpty ? null : 'session');
    return AuthFlow(
      provider: provider,
      flowId: 'flow',
      verifier: 'verifier',
      token: token,
      url: android && provider == 'google'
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
    if (flow.url == null ? idToken != 'credential' : code != browserCode) {
      throw AuthFailure.invalid;
    }
    if (token != null) return AuthResult(confirmation: flow.provider);
    methods.add(flow.provider);
    return AuthResult(
      token: 'session',
      deviceId: _local,
      profileId: _profile,
      expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 5)),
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
    if (offline) throw SyncFailure.unavailable;
    methods.clear();
  }
}

const _local = '01111111-1111-4111-8111-111111111111';
const _profile = '02222222-2222-4222-8222-222222222222';
const _remote = '03333333-3333-4333-8333-333333333333';

class _Vault extends DeviceVault {
  String? data;
  bool locked = false;
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String value) async {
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
  TrustDevice? here;
  bool approved = false, revoked = false, deleted = false;
  @override
  Future<List<TrustDevice>> devices(String token) async => [
    ?here,
    if (here != null && !revoked)
      TrustDevice(
        id: _remote,
        platform: 'macos',
        trusted: approved,
        publicKey: 'CQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
      ),
  ];
  @override
  Future<void> enroll(String token, String publicKey) async {
    here = TrustDevice(
      id: _local,
      platform: 'ios',
      publicKey: publicKey,
      trusted: true,
    );
  }

  @override
  Future<String> issueRefresh(String token) async => 'refresh';
  @override
  Future<void> approve(String token, TrustDevice peer) async {
    approved = true;
  }

  @override
  Future<void> revoke(String token, String deviceId) async {
    revoked = true;
  }

  @override
  Future<void> deleteProfile(String token) async {
    deleted = true;
  }
}

class _OfflineSession extends TrustedSession {
  _OfflineSession(_Client client, _Vault vault)
    : super(api: _Trust(), origin: client.origin, vault: vault);
  int attempts = 0;

  @override
  Future<AuthResult?> renewForDelivery() async {
    attempts++;
    throw AuthFailure.unavailable;
  }
}

Finder _trust(String name) => find.byKey(ValueKey('trust-$name'));

Finder _key(String name) => find.byKey(ValueKey('auth-$name'));

extension on WidgetTester {
  Future<Strings> open(
    _Client client, {
    TrustedSession? trust,
    JournalStore? store,
  }) async {
    final session = AccountSession(client, trust: trust);
    addTearDown(session.dispose);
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
}

void main() {
  testWidgets(
    'Sync requires a verified peer and consent, resumes and turns off without losing entries',
    (t) async {
      debugAppleServicesOverride = false;
      addTearDown(() => debugAppleServicesOverride = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 650);
      addTearDown(t.view.reset);
      final client = _Client();
      final vault = _Vault();
      final trust = _OfflineSession(client, vault);
      final store = JournalStore.memory();
      addTearDown(store.close);
      final day = DateTime(2026, 12, 20);
      store.save(day, (mood: 4, note: 'Прогулянка'));
      final s = await t.open(client, trust: trust, store: store);
      final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
      final toggle = find.byKey(const ValueKey('sync-enabled'));
      await t.verify('google');
      await t.trustDialog('start');
      await t.answerTrust(true);
      expect(t.widget<SwitchListTile>(toggle).onChanged, isNull);
      await t.trustDialog('check-$_remote');
      await t.answerTrust(true);
      expect(t.widget<SwitchListTile>(toggle).value, isFalse);
      await t.openDialog(toggle);
      expect(find.textContaining(s.syncScope), findsOneWidget);
      expect(find.textContaining(s.syncExcluded), findsOneWidget);
      expect(find.textContaining(s.syncNewDevices), findsOneWidget);
      expect(find.textContaining(s.syncOnlineOnly), findsOneWidget);
      await t.answerTrust(false);
      expect(store.hasSyncEnabled, isFalse);
      expect(trust.attempts, 0);

      await t.openDialog(toggle);
      await t.answerTrust(true);
      expect(t.widget<SwitchListTile>(toggle).value, isTrue);
      expect(store.hasSyncEnabled, isTrue);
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
      await t.answerTrust(true);
      await t.openDialog(find.text(s.authSignOut));
      await t.answerTrust(true);
      expect(store.hasSyncEnabled, isFalse);
      expect(store.readBetween(day, day)[day]?.note, 'Прогулянка');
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
    await t.trustDialog('start');
    await t.answerTrust(true);
    await t.trustDialog('check-$_remote');
    await t.answerTrust(true);
    await t.openDialog(find.byKey(const ValueKey('sync-enabled')));
    await t.answerTrust(true);
    final account = t.widget<AccountPage>(find.byType(AccountPage)).session;
    await t.pumpWidget(const SizedBox.shrink());
    account.pause();
    await t.pump(const Duration(minutes: 6));
    expect(account.connected, isFalse);
    expect(store.hasSyncEnabled, isTrue);
    final restored = _OfflineSession(client, vault);
    final fresh = AccountSession(client, trust: restored);
    try {
      fresh.resume(store);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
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
      await t.choose(toggle);
      expect(store.hasSyncEnabled, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    } finally {
      fresh.dispose();
    }
  });

  testWidgets(
    'A trusted account resolves a real field and retains unsent changes after expiry',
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
      await t.trustDialog('start');
      await t.answerTrust(true);
      await t.trustDialog('check-$_remote');
      await t.answerTrust(true);
      final sync = t
          .widget<SyncConflictSection>(find.byType(SyncConflictSection))
          .sync;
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
    'Enrollment needs backup consent, key storage, comparison and explicit device actions',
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
      await t.verify('google');
      expect(section, findsNothing);
      await t.trustDialog('start');
      expect(find.text(s.trustBackup), findsOneWidget);
      await t.answerTrust(false);
      expect(api.here, isNull);
      expect(vault.data, isNull);
      vault.locked = true;
      await t.trustDialog('start');
      await t.answerTrust(true);
      expect(find.text(s.trustVaultError), findsOneWidget);
      expect(api.here, isNull);
      vault.locked = false;
      await t.trustDialog('start');
      await t.answerTrust(true);
      expect(trust.trusted, isTrue);
      final sync = t.widget<SyncConflictSection>(section).sync;
      expect(sync.profileId, _profile);
      expect(sync.deviceId, _local);
      await t.choose(find.byKey(const ValueKey('sync-conflicts')));
      expect(find.text(s.syncNoConflicts), findsOneWidget);
      await t.choose(find.byTooltip(s.back));
      await t.trustDialog('check-$_remote');
      expect(
        t.widget<Text>(_trust('code')).data,
        matches(RegExp(r'^\d{4}  \d{4}  \d{4}$')),
      );
      await t.answerTrust(false);
      expect(api.approved, isFalse);
      await t.trustDialog('check-$_remote');
      await t.answerTrust(true);
      expect(api.approved, isTrue);
      expect(t.widget<SyncConflictSection>(section).sync, same(sync));
      expect(find.text(s.trustLinked), findsOneWidget);
      await t.trustDialog('revoke-$_remote');
      await t.answerTrust(false);
      expect(api.revoked, isFalse);
      await t.trustDialog('revoke-$_remote');
      await t.answerTrust(true);
      expect(api.revoked, isTrue);
      expect(_trust('check-$_remote'), findsNothing);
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
    'Android opens the native picker, cancel leaves local mode intact',
    (t) async {
      final client = _Client()
        ..android = true
        ..cancel = true;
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
      expect(find.text(s.authError), findsOneWidget);
      expect(client.methods, isEmpty);
      await t.choose(_key('apple'));
      await t.choose(find.text(s.cancel));
      expect(find.text(s.authLocal), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
