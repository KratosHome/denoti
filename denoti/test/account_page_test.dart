import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/native_services.dart';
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

Finder _trust(String name) => find.byKey(ValueKey('trust-$name'));

Finder _key(String name) => find.byKey(ValueKey('auth-$name'));

extension on WidgetTester {
  Future<Strings> open(_Client client, {TrustedSession? trust}) async {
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

  Future<void> verify(String provider) async {
    await choose(_key(provider));
    await enterText(_key('code'), _Client.browserCode);
    await pumpAndSettle();
    await choose(_key('finish'));
  }
}

void main() {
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
      final s = await t.open(client, trust: trust);
      await t.verify('google');
      Future<void> dialog(String key) async {
        final target = _trust(key);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pump();
        await t.pump(const Duration(milliseconds: 450));
      }

      Future<void> answer(bool yes) async {
        final target = yes ? _trust('confirm') : find.text(s.cancel);
        await t.ensureVisible(target);
        await t.pump();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await dialog('start');
      expect(find.text(s.trustBackup), findsOneWidget);
      await answer(false);
      expect(api.here, isNull);
      expect(vault.data, isNull);
      vault.locked = true;
      await dialog('start');
      await answer(true);
      expect(find.text(s.trustVaultError), findsOneWidget);
      expect(api.here, isNull);
      vault.locked = false;
      await dialog('start');
      await answer(true);
      expect(trust.trusted, isTrue);
      await dialog('check-$_remote');
      expect(
        t.widget<Text>(_trust('code')).data,
        matches(RegExp(r'^\d{4}  \d{4}  \d{4}$')),
      );
      await answer(false);
      expect(api.approved, isFalse);
      await dialog('check-$_remote');
      await answer(true);
      expect(api.approved, isTrue);
      expect(find.text(s.trustLinked), findsOneWidget);
      await dialog('revoke-$_remote');
      await answer(false);
      expect(api.revoked, isFalse);
      await dialog('revoke-$_remote');
      await answer(true);
      expect(api.revoked, isTrue);
      expect(_trust('check-$_remote'), findsNothing);
      await dialog('reset');
      expect(find.text(s.trustResetHint), findsOneWidget);
      await answer(false);
      expect(client.signOuts, 0);
      await dialog('delete');
      await answer(false);
      expect(api.deleted, isFalse);
      await dialog('delete');
      await answer(true);
      expect(api.deleted, isTrue);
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
