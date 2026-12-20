import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Strings get strings => Strings.of(element(find.byType(Scaffold).first));

  void expectSyncCard(Strings s) {
    final card = _key('storage-sync-card');
    final price = find.text(s.settingsPrice);
    final privacy = find.text(s.syncPrivacy);
    final link = _key('storage-source-code');
    for (final item in [price, privacy, link]) {
      expect(find.descendant(of: card, matching: item), findsOneWidget);
    }
    expect(find.text(s.sourceCode), findsOneWidget);
    expect(getRect(privacy).top, greaterThanOrEqualTo(getRect(price).bottom));
    expect(getRect(link).top, greaterThanOrEqualTo(getRect(privacy).bottom));
  }

  Future<void> open(JournalStore store, Size size, {double scale = 1}) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }

  Future<void> choose(Finder target) async {
    if (target.evaluate().isEmpty) {
      await scrollUntilVisible(
        target,
        180,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 10,
      );
    }
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(target), alignment: .5);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget);
    await tap(target);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      alertsChannel,
      (call) async => call.method == 'sync' ? 'ok' : true,
    );
    addTearDown(() => messenger.setMockMethodCallHandler(alertsChannel, null));
  });

  testWidgets('Storage opens the journal without discarding the draft', (
    t,
  ) async {
    await t.open(store, const Size(402, 874));
    final s = t.strings;
    await t.choose(find.text(s.sync));
    expect(store.started, isFalse);
    await t.choose(find.byTooltip(s.close));
    expect(store.started, isFalse);
    await t.choose(find.text(s.start));
    expect(store.started, isTrue);
    expect(find.text(s.myDay), findsOneWidget);
    const draft = 'Прогулянка перед сном';
    await t.enterText(_key('day-note'), draft);
    await t.pumpAndSettle();
    await t.choose(_key('tab-4'));
    expect(find.text(s.settingsJournal), findsOneWidget);
    expect(find.text(s.settingsData), findsOneWidget);
    for (final name in ['areas', 'trackers', 'sounds', 'language', 'storage']) {
      expect(_key('settings-$name'), findsOneWidget);
    }
    await t.choose(_key('settings-account'));
    expect(find.text(s.authLocalInfo), findsOneWidget);
    expect(find.text(s.authUnavailable), findsOneWidget);
    await t.choose(find.byTooltip(s.close));
    await t.choose(_key('settings-storage'));
    await t.choose(find.text(s.goJournal));
    expect(find.text(s.myDay), findsOneWidget);
    expect(find.text(draft), findsOneWidget);
    final today = DateTime.now();
    expect(store.readBetween(today, today), isEmpty);
  });

  testWidgets('Language and completed onboarding survive a new app state', (
    t,
  ) async {
    await t.open(store, const Size(402, 874));
    await t.choose(_key('welcome-language'));
    await t.choose(_key('language-en'));
    expect(store.language, 'en');
    await t.choose(find.text(t.strings.sync));
    await t.choose(find.text(t.strings.goJournal));
    await t.choose(_key('tab-4'));
    await t.choose(_key('settings-language'));
    await t.choose(_key('language-ar'));
    expect(store.language, 'ar');
    expect(t.strings.localeName, 'ar');
    expect(
      Directionality.of(t.element(_key('settings-language'))),
      TextDirection.rtl,
    );

    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    expect(_key('welcome-language'), findsNothing);
    expect(t.strings.localeName, 'ar');
    expect(find.text(t.strings.myDay), findsOneWidget);
    expect(Directionality.of(t.element(_key('day-note'))), TextDirection.rtl);
  });

  testWidgets('Settings opens reminders even when Plans was left on alarms', (
    t,
  ) async {
    store.markStarted();
    await t.open(store, const Size(402, 874));
    await t.choose(_key('tab-1'));
    await t.choose(_key('plans-alarms'));
    expect(_key('alarm-add'), findsOneWidget);
    await t.choose(_key('tab-4'));
    await t.choose(_key('settings-reminders'));
    expect(_key('reminder-add'), findsOneWidget);
    expect(_key('alarm-add'), findsNothing);
    await t.choose(_key('plans-tasks'));
    expect(_key('plan-add'), findsOneWidget);
    await t.choose(_key('tab-4'));
    await t.choose(_key('settings-reminders'));
    expect(_key('reminder-add'), findsOneWidget);
  });

  testWidgets('Active count excludes expired and paused reminders', (t) async {
    store.markStarted();
    final now = DateTime.now();
    final id = store.addReminder(
      ReminderDraft(
        title: 'Перерва',
        start: DateTime(now.year, now.month, now.day + 1),
        times: [540, 780],
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    store.addReminder(
      ReminderDraft(
        title: 'Готово',
        start: DateTime(now.year, now.month, now.day - 1),
        times: [540],
        rule: Recurrence(unit: RepeatUnit.once),
      ),
    );
    await t.open(store, const Size(402, 874));
    await t.choose(_key('tab-4'));
    final s = t.strings;
    expect(find.text('${s.activeReminders} · 1'), findsOneWidget);
    for (final count in [0, 1]) {
      await t.choose(_key('settings-reminders'));
      await t.choose(_key('reminder-toggle-$id'));
      await t.choose(_key('tab-4'));
      expect(find.text('${s.activeReminders} · $count'), findsOneWidget);
    }
  });

  for (final available in [true, false]) {
    testWidgets(
      'iOS timer switches are independent and inline (supported: $available)',
      (t) async {
        const channel = MethodChannel('app.denoti.journal/timer-activity');
        final messenger = t.binding.defaultBinaryMessenger;
        var settings = {'notifications': true, 'lockScreen': false};
        final updates = <Map<String, bool>>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          if (!available) throw MissingPluginException();
          if (call.method == 'sync') return 'ok';
          if (call.method == 'configure') {
            settings = Map<String, bool>.from(call.arguments as Map);
            updates.add(settings);
          } else if (call.method != 'settings') {
            throw MissingPluginException();
          }
          return {...settings, 'allowed': true};
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        store.markStarted();
        await t.open(store, const Size(320, 568), scale: 1.5);
        await t.choose(_key('tab-4'));
        final s = t.strings;
        final notifications = _key('settings-timer-notifications');
        final lockScreen = _key('settings-timer-lock-screen');
        if (!available) {
          expect(notifications, findsNothing);
          expect(lockScreen, findsNothing);
          return;
        }

        bool enabled(Finder row) => t.widget<SwitchListTile>(row).value;
        expect(enabled(notifications), isTrue);
        expect(enabled(lockScreen), isFalse);
        expect(
          t.getRect(notifications).bottom,
          lessThanOrEqualTo(t.getRect(lockScreen).top),
        );
        expect(find.text(s.timerNotifications), findsOneWidget);
        expect(find.text(s.timerLockScreen), findsOneWidget);

        await t.choose(find.text(s.timerNotifications));
        expect(enabled(notifications), isFalse);
        expect(enabled(lockScreen), isFalse);
        await t.choose(
          find.descendant(of: lockScreen, matching: find.byType(Switch)),
        );
        expect(enabled(notifications), isFalse);
        expect(enabled(lockScreen), isTrue);
        await t.choose(find.text(s.timerNotifications));
        expect(enabled(notifications), isTrue);
        expect(enabled(lockScreen), isTrue);
        expect(updates, [
          {'notifications': false, 'lockScreen': false},
          {'notifications': false, 'lockScreen': true},
          {'notifications': true, 'lockScreen': true},
        ]);
        expect(find.byType(Dialog), findsNothing);
        expect(find.byType(BottomSheet), findsNothing);
        expect(t.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('Sound summary refreshes after changing and restoring a group', (
    t,
  ) async {
    store.markStarted();
    await t.open(store, const Size(402, 874));
    await t.choose(_key('tab-4'));
    final s = t.strings;
    expect(find.text(s.settingsSystemSounds), findsOneWidget);
    for (final (sound, summary) in [
      ('dew', '${s.settingsCustomSounds} · 1'),
      ('system', s.settingsSystemSounds),
    ]) {
      await t.choose(_key('settings-sounds'));
      await t.choose(_key('sound-group-task'));
      await t.choose(_key('sound-item-$sound'));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text(summary), findsOneWidget);
    }
  });

  for (final browserAvailable in [true, false]) {
    testWidgets(
      'Source link opens GitHub or shows its URL (browser: $browserAvailable)',
      (t) async {
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        const channel = MethodChannel('plugins.flutter.io/url_launcher');
        final requests = <MethodCall>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          requests.add(call);
          return browserAvailable;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
        await t.open(store, const Size(360, 510));
        final s = t.strings;
        await t.choose(find.text(s.sync));
        expect(find.text(s.storagePrivacy), findsOneWidget);
        expect(find.text(s.settingsSoon), findsOneWidget);
        t.expectSyncCard(s);
        expect(requests, isEmpty);
        await t.choose(_key('storage-source-code'));
        const url = 'https://github.com/KratosHome/denoti';
        expect(requests.single.method, 'launch');
        expect(requests.single.arguments['url'], url);
        expect(requests.single.arguments['useWebView'], isFalse);
        expect(requests.single.arguments['useSafariVC'], isFalse);
        expect(
          find.text(url),
          browserAvailable ? findsNothing : findsOneWidget,
        );
        expect(store.started, isFalse);
      },
    );
  }

  for (final (platform, size, scale) in [
    (TargetPlatform.iOS, const Size(320, 568), 1.5),
    (TargetPlatform.macOS, const Size(940, 650), 1.0),
    (TargetPlatform.android, const Size(360, 740), 1.2),
    (TargetPlatform.windows, const Size(940, 650), 1.0),
    (TargetPlatform.linux, const Size(360, 510), 1.3),
  ]) {
    testWidgets(
      'Storage is reachable on ${platform.name} at $size and scale $scale',
      (t) async {
        await t.open(store, size, scale: scale);
        final s = t.strings;
        final (title, location) = switch (platform) {
          TargetPlatform.macOS => (s.localMac, s.settingsMac),
          TargetPlatform.linux ||
          TargetPlatform.windows => (s.localDevice, s.settingsDevice),
          _ => (s.localPhone, s.settingsPhone),
        };
        expect(find.text(title), findsOneWidget);
        await t.choose(find.text(s.start));
        await t.choose(_key('tab-4'));
        await t.choose(_key('settings-storage'));
        expect(find.text(location), findsOneWidget);
        t.expectSyncCard(s);
        expect(find.text(s.settingsFree), findsOneWidget);
        await t.choose(find.text(s.goJournal));
        expect(find.text(s.myDay), findsOneWidget);
        expect(t.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }
}
