import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/app_time/desktop_usage.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final target = _key(key);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  List<String> mockDesktop(String status, {bool Function()? canAlert}) {
    final calls = <String>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AppTimeAccess.channel,
      (call) async {
        calls.add(call.method);
        return switch (call.method) {
          'desktopUsageStatus' => status,
          'desktopUsageSample' => {
            'id': 'editor',
            'name': 'Editor',
            'idleMs': 0,
          },
          'desktopAppIcon' => null,
          'desktopClear' => true,
          'desktopAlertsAvailable' => canAlert?.call() ?? true,
          _ => throw UnsupportedError(call.method),
        };
      },
    );
    return calls;
  }

  Future<List<String>> openApps(String status) async {
    final calls = mockDesktop(status);
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(1200, 820);
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-apps');
    return calls;
  }
}

void main() {
  final s = StringsUk();
  setUp(() => debugAppleServicesOverride = false);

  testWidgets(
    'Desktop tracking requires opt-in, runs in the background and stops on demand',
    (t) async {
      const navigation = MethodChannel('app.denoti.journal/navigation');
      final messenger = t.binding.defaultBinaryMessenger;
      String? pending;
      messenger.setMockMethodCallHandler(navigation, (call) async {
        expect(call.method, 'takePending');
        final tap = pending;
        pending = null;
        return tap;
      });
      final calls = await t.openApps('available');
      bool enabled() =>
          t.widget<SwitchListTile>(_key('app-time-tracking')).value;
      expect(enabled(), isFalse);
      expect(find.text(s.appTimeDesktopHint), findsOneWidget);
      await t.pump(const Duration(seconds: 6));
      expect(calls, isNot(contains('desktopUsageSample')));

      await t.choose('app-time-tracking');
      expect(enabled(), isTrue);
      expect(find.text(s.appTimeIdle), findsOneWidget);
      await t.choose('tab-0');
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      calls.clear();
      await t.pump(const Duration(seconds: 3));
      expect(calls, contains('desktopUsageSample'));

      pending = 'apps';
      await messenger.handlePlatformMessage(
        navigation.name,
        navigation.codec.encodeMethodCall(const MethodCall('pending')),
        null,
      );
      await t.pump();
      expect(find.byType(AppTimePage), findsNothing);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(pending, isNull);
      expect(enabled(), isTrue);
      await t.choose('app-time-tracking');
      expect(enabled(), isFalse);
      expect(calls, contains('desktopClear'));
      calls.clear();
      await t.pump(const Duration(seconds: 9));
      expect(calls, isNot(contains('desktopUsageSample')));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    'Desktop rows support area links and retrying an unavailable alert service',
    (t) async {
      var canAlert = false;
      final calls = t.mockDesktop('available', canAlert: () => canAlert);
      final store = JournalStore.memory();
      addTearDown(store.close);
      final day = DateTime(2026, 12, 21);
      final next = DateTime(2026, 12, 22);
      var now = day;
      final desktop = DesktopUsage(store, now: () => now);
      await desktop.report(day, next, enabled: true);
      await t.pump();
      now = now.add(const Duration(seconds: 3));
      await t.pump(const Duration(seconds: 3));
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('uk'),
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          home: Scaffold(
            body: AppTimePage(
              store: store,
              today: day,
              onTasks: () {},
              desktopUsage: desktop,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(calls, contains('desktopAppIcon'));
      await t.choose('app-time-link-editor');
      await t.choose('app-link-area');
      await t.choose('app-link-area-work');
      await t.choose('app-link-save');
      final report = await desktop.report(day, next);
      expect((report['apps'] as List).single['areaID'], 'work');
      await t.choose('app-time-limit-editor');
      expect(_key('app-limit-restrict'), findsNothing);
      await t.choose('app-limit-alerts');
      await t.choose('app-limit-save');
      expect(find.text(s.alertFailed), findsOneWidget);
      expect((await desktop.report(day, next))['limits'], isEmpty);
      canAlert = true;
      await t.choose('app-limit-save');
      expect(_key('app-limit-item-editor'), findsOneWidget);
      await t.choose('app-limit-toggle-editor');
      final updated = await desktop.report(day, next);
      expect((updated['limits'] as List).single['enabled'], isFalse);
      final idle = await desktop.report(next, DateTime(2026, 12, 23));
      expect(idle['apps'], isEmpty);
      expect((idle['limits'] as List).single['areaID'], 'work');
      await t.pumpWidget(const SizedBox.shrink());
      desktop.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  for (final status in ['wayland', 'unavailable']) {
    testWidgets('Linux keeps manual timers usable when $status', (t) async {
      final calls = await t.openApps(status);
      final hint = status == 'wayland'
          ? s.appTimeWayland
          : s.appTimeUnavailable;
      expect(find.text(hint), findsOneWidget);
      expect(_key('app-time-tracking'), findsNothing);
      await t.choose('app-time-tasks');
      expect(find.text(s.planEmpty), findsOneWidget);
      await t.pump(const Duration(seconds: 6));
      expect(calls, isNot(contains('desktopUsageSample')));
      await t.pumpWidget(const SizedBox.shrink());
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  }
}
