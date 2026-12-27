import 'dart:async';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_en.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/protection.dart' show StartupStatus;
import 'package:denoti/ui/protection_page.dart';
import 'package:denoti/welcome_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _channel = MethodChannel('test.denoti.bootstrap');
const _privacy = MethodChannel('app.denoti.journal/privacy');

Map<String, Object> _status(bool enabled) => {
  'accepted': true,
  'enabled': enabled,
  'biometric': false,
  'kind': 'none',
  'delay': 0,
  'retryAfter': 0,
};

void _expectHidden() {
  expect(find.byType(JournalShell, skipOffstage: false), findsNothing);
  expect(find.byType(WelcomePage, skipOffstage: false), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final strings = StringsEn();
  late Directory root;
  late List<Completer<Directory>> paths;
  late List<Completer<Object?>> replies;

  setUp(() {
    root = Directory.systemTemp.createTempSync('denoti_bootstrap_');
    paths = [];
    replies = [];
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'lock') return null;
      expect(call.method, 'status');
      replies.add(Completer<Object?>());
      return replies.last.future;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(_channel, null);
      root.deleteSync(recursive: true);
    });
  });

  void ios(String name, WidgetTesterCallback test) => testWidgets(
    name,
    test,
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  Future<void> launch(WidgetTester t) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(
      Denoti.bootstrap(
        directory: () {
          paths.add(Completer<Directory>());
          return paths.last.future;
        },
        protectionChannel: _channel,
      ),
    );
    expect(paths, hasLength(1));
    expect(replies, hasLength(1));
    _expectHidden();
  }

  ios('The selected cover is cached before the journal can appear', (t) async {
    JournalStore.open(root)
      ..setThemeKey(AppTheme.matcha.name)
      ..close();
    final cover = AssetImage(AppTheme.matcha.cover);
    final key = (await t.runAsync(
      () => cover.obtainKey(ImageConfiguration.empty),
    ))!;
    imageCache.evict(key);
    await launch(t);
    paths.single.complete(root);
    await t.pump();
    _expectHidden();
    expect(imageCache.containsKey(key), isTrue);
    replies.single.complete(_status(false));
    await t.pumpAndSettle();
    final rendered = find.byWidgetPredicate(
      (w) => w is Image && w.fit == BoxFit.cover,
    );
    final config = createLocalImageConfiguration(t.element(rendered));
    expect(await t.widget<Image>(rendered).image.obtainKey(config), key);
  });

  ios('A background launch waits for resume before reading the vault', (
    t,
  ) async {
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.resumed);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    final status = StartupStatus(_channel);
    addTearDown(status.dispose);
    final result = status.take();
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    expect(replies, isEmpty);
    lifecycle(AppLifecycleState.resumed);
    await t.pump();
    replies.single.complete(_status(true));
    await t.pump();
    expect(await result, _status(true));
  });

  for (final statusFirst in [true, false]) {
    final first = statusFirst ? 'status' : 'directory';
    ios('One MaterialApp waits for both results when $first arrives first', (
      t,
    ) async {
      await launch(t);
      final app = t.state(find.byType(MaterialApp));
      if (statusFirst) replies.single.complete(_status(false));
      if (!statusFirst) paths.single.complete(root);
      await t.pump();
      await t.pump();
      _expectHidden();
      if (statusFirst) paths.single.complete(root);
      if (!statusFirst) replies.single.complete(_status(false));
      await t.pumpAndSettle();
      expect(t.state(find.byType(MaterialApp)), same(app));
      expect(find.byType(WelcomePage), findsOneWidget);
      expect(replies, hasLength(1));
    });
  }

  for (final enabled in [true, false]) {
    final source = enabled ? 'Keychain' : 'A restored marker';
    ios('$source alone keeps the journal locked', (t) async {
      JournalStore.open(root)
        ..markStarted()
        ..setProtectionRequired(!enabled)
        ..close();
      await launch(t);
      replies.single.complete(_status(enabled));
      await t.pump();
      _expectHidden();
      paths.single.complete(root);
      await t.pumpAndSettle();
      _expectHidden();
      expect(find.byType(LockScreen), findsOneWidget);
      if (!enabled) expect(find.text(strings.protectRecover), findsWidgets);
      await t.pumpWidget(const SizedBox());
      final reopened = JournalStore.open(root);
      addTearDown(reopened.close);
      expect(reopened.requiresProtection, isTrue);
    });
  }

  for (final (phase, statusReady, pathReady) in [
    ('after status', true, false),
    ('before either reply', false, false),
    ('after opening the database', false, true),
  ]) {
    ios('Resume requests fresh status if suspended $phase', (t) async {
      await launch(t);
      if (statusReady) replies.first.complete(_status(false));
      if (pathReady) paths.single.complete(root);
      await t.pump();
      _expectHidden();
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      expect(replies, hasLength(1));
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      if (!pathReady) paths.single.complete(root);
      await t.pump();
      await t.pump();
      _expectHidden();
      expect(replies, hasLength(2));
      replies.last.complete(_status(true));
      await t.pumpAndSettle();
      if (!statusReady) replies.first.complete(_status(false));
      await t.pump();
      _expectHidden();
      expect(find.byType(LockScreen), findsOneWidget);
      expect(replies, hasLength(2));
    });
  }

  ios('A rejected status never opens a journal without a marker', (t) async {
    await launch(t);
    replies.single.complete(_status(false)..['accepted'] = false);
    paths.single.complete(root);
    await t.pumpAndSettle();
    _expectHidden();
    expect(find.text(strings.protectError), findsOneWidget);
  });

  ios('An iOS resume reveals the retry screen only after its frame', (t) async {
    final ready = <AppLifecycleState?>[];
    messenger.setMockMethodCallHandler(_privacy, (call) async {
      expect(call.method, 'ready');
      ready.add(t.binding.lifecycleState);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_privacy, null));
    await launch(t);
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    paths.single.completeError(const FileSystemException('Unavailable'));
    await t.pump();
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    expect(ready, isEmpty);
    lifecycle(AppLifecycleState.resumed);
    expect(ready, isEmpty);
    await t.pumpAndSettle();
    _expectHidden();
    expect(find.text(strings.readError), findsOneWidget);
    expect(ready, [AppLifecycleState.resumed]);

    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(ready, [AppLifecycleState.resumed, AppLifecycleState.resumed]);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await t.tap(find.text(strings.retry));
    await t.pump();
    expect(ready, hasLength(2));
    expect(replies, hasLength(2));
    replies.first.complete(_status(false));
    paths.last.complete(root);
    await t.pump();
    await t.pump();
    _expectHidden();
    replies.last.complete(_status(false));
    await t.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text(strings.readError), findsNothing);
  });

  ios('A failed database open discards its protection result on retry', (
    t,
  ) async {
    await launch(t);
    final broken = Directory('${root.path}/broken')..createSync();
    Directory('${broken.path}/denoti.sqlite').createSync();
    replies.single.complete(_status(false));
    paths.single.complete(broken);
    await t.pumpAndSettle();
    _expectHidden();
    expect(find.text(strings.readError), findsOneWidget);
    await t.tap(find.text(strings.retry));
    await t.pump();
    expect(paths, hasLength(2));
    expect(replies, hasLength(2));
    paths.last.complete(root);
    await t.pump();
    await t.pump();
    _expectHidden();
    replies.last.complete(_status(true));
    await t.pumpAndSettle();
    _expectHidden();
    expect(find.byType(LockScreen), findsOneWidget);
  });

  ios('An early vault error stays locked and retry only rechecks the vault', (
    t,
  ) async {
    await launch(t);
    replies.single.completeError(
      PlatformException(code: 'protection_unavailable'),
    );
    await t.pump();
    _expectHidden();
    paths.single.complete(root);
    await t.pumpAndSettle();
    _expectHidden();
    expect(find.text(strings.protectError), findsOneWidget);
    await t.tap(find.text(strings.retry));
    await t.pump();
    expect(paths, hasLength(1));
    expect(replies, hasLength(2));
    replies.last.complete(_status(false));
    await t.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  ios('Disposal ignores late status errors and never opens the database', (
    t,
  ) async {
    await launch(t);
    await t.pumpWidget(const SizedBox());
    replies.single.completeError(MissingPluginException());
    paths.single.complete(root);
    await t.pump();
    expect(t.takeException(), isNull);
    expect(root.listSync(), isEmpty);
  });
}
