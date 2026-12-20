import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/ui/account_page.dart';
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

Finder _key(String name) => find.byKey(ValueKey('auth-$name'));

extension on WidgetTester {
  Future<Strings> open(_Client client) async {
    final session = AccountSession(client);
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
