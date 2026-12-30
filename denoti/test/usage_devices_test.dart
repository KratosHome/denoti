import 'dart:async';
import 'dart:convert';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/app_time/usage_limit.dart';
import 'package:denoti/app_time/usage_summary.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

Finder _key(String key) => find.byKey(ValueKey(key));
final _day = DateTime(2026, 12, 30);

Future<void> _tap(WidgetTester t, String key) async {
  final f = _key(key);
  await Scrollable.ensureVisible(t.element(f), alignment: .5);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);
  late JournalStore store;
  late JournalSync sync;
  final peer = SyncChange.uuid();
  final s = StringsUk();
  setUp(() async {
    store = JournalStore.memory();
    sync = store.openSync(
      profileId: SyncChange.uuid(),
      deviceId: SyncChange.uuid(),
      peers: () => [peer],
      supportsScreenTime: (_) => true,
      seal: (_, _, _) async => Uint8List(40),
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
    await sync.enable();
  });
  Future<void> remote(UsageSource source, Map<String, int> days) async {
    final data = [
      DateTime.now().microsecondsSinceEpoch,
      SyncChange.uuid(),
      sync.screenConsent,
      source.name,
      days,
    ];
    expect(
      await sync.receive(
        peer,
        SyncChange.uuid(),
        utf8.encode('S1/${jsonEncode(data)}'),
      ),
      isTrue,
    );
  }

  Future<void> open(
    WidgetTester t, {
    Size size = const Size(390, 844),
    double scale = 1,
    AppTheme theme = AppTheme.orbit,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ThemeScope(
        selected: theme,
        onChange: (_) {},
        child: MaterialApp(
          locale: const Locale('uk'),
          localizationsDelegates: Strings.localizationsDelegates,
          supportedLocales: Strings.supportedLocales,
          theme: theme.material,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: AppTimePage(
                  store: store,
                  sync: sync,
                  today: _day,
                  onTasks: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await _tap(t, 'app-time-devices');
  }

  testWidgets(
    'Mac shows phone and computer once, no task time, shares only opted-in days',
    (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async => call.method != 'macUsage'
            ? null
            : {
                'enabled': true,
                'apps': [
                  {
                    'name': 'Local editor',
                    'milliseconds': 1200000,
                    'days': {'20261230': 900000, '20261229': 300000},
                    'taskDays': {'20261230': 900000},
                  },
                  {
                    'name': 'Local browser',
                    'milliseconds': 300000,
                    'days': {'20261230': 300000},
                  },
                ],
              },
      );
      await open(t, size: const Size(1060, 770));
      expect(sync.sharingScreenTime, isFalse);
      expect(_key('usage-phone-total'), findsNothing);
      expect(find.text('00:00:00'), findsNothing);
      await _tap(t, 'usage-share');
      expect(sync.localScreenSummary!.days, {20261230: 1200000});
      await remote(UsageSource.iPhone, {'20261230': 600000, '20261228': 60000});
      await t.pumpAndSettle();
      String total(String id) => t.widget<Text>(_key(id)).data!;
      expect(total('usage-sum'), '00:30:00');
      expect(total('usage-phone-total'), '00:10:00');
      expect(total('usage-computer-total'), '00:20:00');
      expect(find.textContaining('Local editor'), findsNothing);
      expect(find.textContaining(s.usageManualSource), findsOneWidget);
      await _tap(t, 'app-time-week');
      expect(total('usage-sum'), '00:36:00');
      expect(sync.localScreenSummary!.days, {20261230: 1200000});
      await _tap(t, 'app-time-bar-20261228');
      expect(total('usage-sum'), '00:01:00');
      expect(_key('usage-computer-total'), findsNothing);
      await _tap(t, 'app-time-current');
      await _tap(t, 'app-time-month');
      expect(total('usage-sum'), '00:36:00');
      await _tap(t, 'app-time-previous');
      expect(_key('usage-sum'), findsNothing);
      await _tap(t, 'app-time-current');
      await _tap(t, 'usage-share');
      expect(sync.screenSummaries, isEmpty);
      expect(_key('usage-phone-total'), findsNothing);
      expect(total('usage-sum'), '00:25:00');
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'iPhone manual daily time validates, replaces and clears without any Screen Time access',
    (t) async {
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          calls.add(call.method);
          return 'unavailable';
        },
      );
      await open(t);
      expect(_key('usage-sum'), findsNothing);
      await _tap(t, 'usage-share');
      await remote(UsageSource.mac, {'20261230': 1200000});
      await t.pumpAndSettle();
      await _tap(t, 'usage-enter');
      await t.enterText(_key('usage-hours'), '24');
      await t.enterText(_key('usage-minutes'), '01');
      await _tap(t, 'usage-save');
      expect(find.text(s.usageInvalid), findsOneWidget);
      await t.enterText(_key('usage-hours'), '0');
      await t.enterText(_key('usage-minutes'), '10');
      await _tap(t, 'usage-save');
      expect(find.text('00:30:00'), findsOneWidget);
      await _tap(t, 'usage-enter');
      await t.enterText(_key('usage-minutes'), '25');
      await _tap(t, 'usage-save');
      expect(find.text('00:45:00'), findsOneWidget);
      await _tap(t, 'usage-enter');
      await _tap(t, 'usage-clear');
      expect(_key('usage-phone-total'), findsNothing);
      expect(sync.localScreenSummary!.days, isEmpty);
      expect(calls, ['screenTimeStatus']);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Apple report receives period only and is discarded on access revocation',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      var access = 'approved';
      messenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (_) async => access,
      );
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('app.denoti.journal/app-time-limits'),
        (_) async => [],
      );
      await open(t);
      await _tap(t, 'app-time-week');
      final params =
          t.widget<UiKitView>(find.byType(UiKitView)).creationParams as Map;
      expect(params['devices'], isTrue);
      expect(params['from'], DateTime(2026, 12, 28).millisecondsSinceEpoch);
      expect(params['to'], DateTime(2027, 1, 4).millisecondsSinceEpoch);
      expect(
        params.keys,
        unorderedEquals(['from', 'to', 'locale', 'dark', 'devices']),
      );
      expect(sync.screenSummaries, isEmpty);
      access = 'denied';
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.byType(UiKitView), findsNothing);
      expect(find.text(s.appTimeDenied), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Narrow phone, large text, and resizable computer use the same device report',
    (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async => call.method == 'screenTimeStatus'
            ? 'denied'
            : {'enabled': false, 'apps': []},
      );
      final source = currentUsageSource!;
      sync.setScreenSharing(true, source, _day);
      if (source.manual) sync.setPhoneTime(_day, 1439, today: _day);
      await remote(source.manual ? UsageSource.mac : UsageSource.iPhone, {
        '20261230': 83400000,
      });
      await open(
        t,
        size: const Size(320, 640),
        scale: 1.6,
        theme: AppTheme.values.firstWhere((t) => t.light),
      );
      expect(t.takeException(), isNull);
      await _tap(t, 'app-time-week');
      t.view.physicalSize = const Size(990, 700);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(_key('usage-sum'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'The unlocked publisher samples without opening Apps and discards a late read after revocation',
    (t) async {
      final now = DateTime.now();
      final key = usageDayNumber(now);
      final publisher = ScreenTimePublisher();
      addTearDown(publisher.dispose);
      var calls = 0;
      final pending = Completer<Object?>();
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          if (call.method != 'macUsage') return null;
          if (++calls == 2) return pending.future;
          return {
            'enabled': true,
            'apps': [
              {
                'name': 'Private',
                'days': {'$key': 123400},
                'taskDays': {'$key': 123400},
              },
            ],
          };
        },
      );
      expect(currentUsageSource, UsageSource.mac);
      publisher.attach(sync, null);
      await t.pump();
      expect(calls, 0);
      sync.setScreenSharing(true, UsageSource.mac, now);
      await t.pump(const Duration(milliseconds: 10));
      expect(calls, 1);
      expect(sync.localScreenSummary!.days, {key: 123400});
      await t.pump(const Duration(minutes: 5));
      expect(calls, 2);
      sync.setScreenSharing(false, UsageSource.mac, now);
      pending.complete({
        'enabled': true,
        'apps': [
          {
            'days': {'$key': 987600},
          },
        ],
      });
      await t.pump(const Duration(minutes: 10));
      expect(sync.screenSummaries, isEmpty);
      expect(calls, 2);
      publisher.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
