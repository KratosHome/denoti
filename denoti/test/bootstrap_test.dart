import 'dart:async';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/l10n/generated/strings_en.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/journal_loading.dart';
import 'package:denoti/ui/journal_loading_art.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/protection.dart' show StartupStatus;
import 'package:denoti/ui/protection_page.dart';
import 'package:denoti/welcome_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/holiday_examples.dart';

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

  Future<void> launch(WidgetTester t, {bool inactive = false}) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    if (inactive) {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    }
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

  JournalLoadingArt artwork(WidgetTester t) {
    final paint = t.widget<CustomPaint>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is JournalLoadingArt,
      ),
    );
    return paint.painter! as JournalLoadingArt;
  }

  void backgroundAndResume(WidgetTester t) {
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
  }

  // Advance through rendered frames instead of simulating one long stall.
  Future<void> draw(WidgetTester t, int milliseconds) async {
    for (var elapsed = 0; elapsed < milliseconds; elapsed += 20) {
      await t.pump(const Duration(milliseconds: 20));
    }
  }

  final apple = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });

  for (final delay in ['first frame', 'second frame', 'resume']) {
    testWidgets('A delayed $delay cannot skip the journal stroke', (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(Denoti(store: store, protectionChannel: _channel));
      replies.single.complete(_status(false));
      if (delay == 'resume') {
        await t.pumpAndSettle();
        backgroundAndResume(t);
      }
      if (delay != 'first frame') await t.pump();
      await t.pump(const Duration(milliseconds: 800));
      expect(find.byType(JournalLoading), findsOneWidget);
      final progress = artwork(t).progress;
      expect(progress.value, lessThan(.3));
      final previous = progress.value;
      await t.pump(const Duration(milliseconds: 20));
      expect(progress.value, inExclusiveRange(previous, 1));
      final fade = find.ancestor(
        of: find.byType(JournalLoading),
        matching: find.byType(FadeTransition),
      );
      expect(t.widget<FadeTransition>(fade).opacity.value, 1);
      await t.tap(find.text(strings.start));
      await t.pump();
      expect(find.byType(JournalLoading), findsNothing);
      expect(find.byKey(const ValueKey('day-theme')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    }, variant: apple);
  }

  for (final theme in AppTheme.values) {
    ios('The journal keeps drawing when ${theme.name} is loaded', (t) async {
      JournalStore.open(root)
        ..setThemeKey(theme.name)
        ..close();
      await launch(t);
      await draw(t, 160);
      final animation = artwork(t).progress;
      expect(animation.value, inExclusiveRange(0, 1));
      paths.single.complete(root);
      await t.pump();
      _expectHidden();
      expect(artwork(t).theme, AppTheme.baseFromKey(theme.name));
      expect(artwork(t).progress, same(animation));
      await draw(t, 600);
      expect(animation.isCompleted, isTrue);
      _expectHidden();
      replies.single.complete(_status(true));
      await t.pump();
      await t.pump();
      expect(find.byType(JournalLoading), findsNothing);
      expect(find.byType(LockScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });
  }

  for (final reduce in [true, false]) {
    final feature = reduce ? 'reduceMotion' : 'disableAnimations';
    ios('Show a still journal with $feature enabled', (t) async {
      final platform = t.binding.platformDispatcher;
      platform.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        reduceMotion: reduce,
        disableAnimations: !reduce,
      );
      addTearDown(platform.clearAccessibilityFeaturesTestValue);
      await launch(t);
      expect(artwork(t).progress.isCompleted, isTrue);
      paths.single.complete(root);
      replies.single.complete(_status(false));
      await t.pump();
      expect(find.byType(JournalLoading), findsNothing);
      backgroundAndResume(t);
      await t.pump();
      expect(find.byType(JournalLoading), findsNothing);
      await t.pumpWidget(const SizedBox());
    });
  }

  ios('The journal stays centered through a resize', (t) async {
    addTearDown(() => t.binding.setSurfaceSize(null));
    await launch(t);
    final art = find.descendant(
      of: find.byType(JournalLoading),
      matching: find.byType(FittedBox),
    );
    final progress = artwork(t).progress;
    for (final size in const [Size(320, 568), Size(192, 128), Size(960, 640)]) {
      await t.binding.setSurfaceSize(size);
      await t.pump(const Duration(milliseconds: 80));
      final bounds = t.getRect(art);
      expect(bounds.center, size.center(Offset.zero));
      expect(bounds.width, lessThanOrEqualTo(size.width));
      expect(bounds.height, lessThanOrEqualTo(size.height));
      expect(artwork(t).progress, same(progress));
    }
    await t.pumpWidget(const SizedBox());
  });

  ios('The book starts drawing only when iOS becomes active', (t) async {
    await launch(t, inactive: true);
    paths.single.complete(root);
    replies.single.complete(_status(false));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(artwork(t).progress.value, 0);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await draw(t, 180);
    expect(artwork(t).progress.value, inExclusiveRange(0, 1));
    await t.pumpAndSettle();
    expect(find.byType(JournalLoading), findsNothing);
  });

  ios('A fast launch finishes drawing the book over the ready screen', (
    t,
  ) async {
    await launch(t);
    final animation = artwork(t).progress;
    paths.single.complete(root);
    replies.single.complete(_status(false));
    await t.pump();
    await draw(t, 240);
    expect(find.byType(WelcomePage), findsOneWidget);
    expect(artwork(t).progress, same(animation));
    expect(animation.value, inExclusiveRange(0, 1));
    await draw(t, 300);
    expect(find.byType(JournalLoading), findsOneWidget);
    await draw(t, 40);
    await t.pump();
    expect(find.byType(JournalLoading), findsNothing);
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  ios('A real background return plays a short book transition only once', (
    t,
  ) async {
    await launch(t);
    paths.single.complete(root);
    replies.single.complete(_status(false));
    await t.pumpAndSettle();
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    expect(find.byType(JournalLoading), findsNothing);
    expect(find.byType(WelcomePage), findsOneWidget);
    lifecycle(AppLifecycleState.resumed);
    await t.pump();
    expect(find.byType(JournalLoading), findsNothing);

    backgroundAndResume(t);
    await t.pump();
    await draw(t, 80);
    expect(artwork(t).progress.value, inExclusiveRange(0, 1));
    expect(find.text(strings.start).hitTestable(), findsOneWidget);
    await draw(t, 120);
    expect(find.byType(JournalLoading), findsOneWidget);
    await draw(t, 40);
    await t.pump();
    expect(find.byType(JournalLoading), findsNothing);
    expect(replies, hasLength(1));
  });

  ios('The animated journal never delays the first tap', (t) async {
    await launch(t);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(artwork(t).progress.isCompleted, isFalse);
    paths.single.complete(root);
    replies.single.complete(_status(false));
    await t.pump();
    expect(find.byType(WelcomePage), findsOneWidget);
    await t.tap(find.text(strings.start));
    await t.pump();
    expect(find.byKey(const ValueKey('day-theme')), findsOneWidget);
    expect(find.byType(JournalLoading), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  for (final (date, holiday, region) in [
    (DateTime(2027, 2, 1), null, 'UA'),
    for (final entry in holidayExamples.entries)
      (entry.value.date, entry.key, entry.value.region),
  ]) {
    ios('Only the active portrait is cached for $region on $date', (t) async {
      JournalClock.debugNow = date;
      addTearDown(() => JournalClock.debugNow = null);
      final active = holiday == null
          ? AppTheme.matcha
          : holidayPalettes[holiday]!;
      t.view.devicePixelRatio = 3;
      t.view.physicalSize = const Size(1170, 2532);
      addTearDown(t.view.reset);
      final store = JournalStore.open(root);
      if (holiday == Holiday.birthday) {
        store.setHolidayBirthday((month: date.month, day: date.day));
      }
      store
        ..setThemeKey(AppTheme.matcha.name)
        ..setHolidayCalendarRegion(region)
        ..setHolidayThemesEnabled(true)
        ..close();
      final keys = <AppPalette, Object>{};
      for (final theme in [AppTheme.matcha, ...holidayPalettes.values]) {
        final cover = ResizeImage(AssetImage(theme.welcomeAsset), width: 810);
        final key = (await t.runAsync(
          () => cover.obtainKey(ImageConfiguration.empty),
        ))!;
        keys[theme] = key;
        imageCache.evict(key);
      }
      await launch(t);
      paths.single.complete(root);
      await t.pump();
      _expectHidden();
      for (final entry in keys.entries) {
        expect(imageCache.containsKey(entry.value), entry.key == active);
      }
      replies.single.complete(_status(false));
      await t.pumpAndSettle();
      final rendered = find.byWidgetPredicate(
        (w) => w is Image && w.fit == BoxFit.cover,
      );
      final config = createLocalImageConfiguration(t.element(rendered));
      expect(
        await t.widget<Image>(rendered).image.obtainKey(config),
        keys[active],
      );
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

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
      if (call.method == 'setSwitcherPreview') return null;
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
    // A second tap can arrive while the old error screen is still mounted.
    await t.tap(find.text(strings.retry));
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
