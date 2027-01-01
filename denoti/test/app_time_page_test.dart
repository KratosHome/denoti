import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester t, String key) async {
  final target = _key(key);
  await Scrollable.ensureVisible(t.element(target), alignment: .5);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  const channel = MethodChannel('app.denoti.journal/app-time');
  final s = StringsUk();

  Future<void> openDiary(WidgetTester t) async {
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets(
    'Screen Time requires an explicit tap and refreshes after revocation',
    (t) async {
      var access = 'notDetermined';
      final calls = <String>[];
      final views = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('app.denoti.journal/app-time-limits'),
        (call) async {
          expect(access, 'approved');
          expect(call.method, 'usageLimits');
          return [];
        },
      );
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (call) async {
          if (call.method == 'create') {
            views.add(call.arguments['viewType'] as String);
          }
          return null;
        },
      );
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        if (call.method == 'requestScreenTime') access = 'approved';
        return access;
      });
      await openDiary(t);
      expect(calls, isEmpty);
      await _tap(t, 'tab-apps');
      expect(calls, ['screenTimeStatus']);
      expect(find.text(s.appTimeAllow), findsOneWidget);
      expect(views, isEmpty);
      await _tap(t, 'app-time-access');
      final report = find.byType(UiKitView);
      expect(_key('app-limit-add'), findsOneWidget);
      expect(report, findsOneWidget);
      expect(views, ['app.denoti.journal/app-usage-report']);
      expect(_key('app-time-access'), findsNothing);

      void verifyPeriod(DateTime from, DateTime to) {
        final view = t.widget<UiKitView>(report);
        expect(view.creationParams, {
          'from': from.millisecondsSinceEpoch,
          'to': to.millisecondsSinceEpoch,
          'locale': 'uk',
          'dark': !t.element(report).palette.light,
        });
      }

      final today = DateUtils.dateOnly(
        t.widget<AppTimePage>(find.byType(AppTimePage)).today,
      );
      verifyPeriod(today, DateTime(today.year, today.month, today.day + 1));
      await _tap(t, 'app-time-week');
      final monday = DayGoal.monday(today);
      verifyPeriod(monday, DateTime(monday.year, monday.month, monday.day + 7));
      await _tap(t, 'app-time-month');
      verifyPeriod(
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1),
      );
      await _tap(t, 'app-time-previous');
      verifyPeriod(
        DateTime(today.year, today.month - 1),
        DateTime(today.year, today.month),
      );
      await _tap(t, 'app-time-current');
      verifyPeriod(
        DateTime(today.year, today.month),
        DateTime(today.year, today.month + 1),
      );
      expect(views.length, 5);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(views.length, 6);
      access = 'denied';
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(s.appTimeDenied), findsOneWidget);
      expect(find.text(s.appTimeCheck), findsOneWidget);
      expect(find.text(s.appTimeEmpty), findsNothing);
      expect(_key('app-limit-add'), findsNothing);
      expect(report, findsNothing);
      access = 'approved';
      await _tap(t, 'app-time-access');
      expect(find.text(s.appTimeDenied), findsNothing);
      expect(report, findsOneWidget);
      expect(calls, [
        'screenTimeStatus',
        'requestScreenTime',
        'screenTimeStatus',
        'screenTimeStatus',
        'screenTimeStatus',
      ]);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Revocation during a pending Screen Time refresh wins over stale groups',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      final groups = Completer<Map<String, int>>();
      var approved = true;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'screenTimeStatus');
        return approved ? 'approved' : 'denied';
      });
      messenger.setMockMethodCallHandler(
        const MethodChannel('app.denoti.journal/app-time-links'),
        (_) => groups.future,
      );
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await openDiary(t);
      await t.tap(_key('tab-apps'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 250));
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      approved = false;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      groups.complete({'area:work': 1});
      await t.pumpAndSettle();
      expect(find.text(s.appTimeDenied), findsOneWidget);
      expect(_key('app-time-filter'), findsNothing);
      expect(_key('app-limit-add'), findsNothing);
      expect(find.byType(UiKitView), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'A build without Screen Time offers manual use without claiming an empty period',
    (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) async => throw MissingPluginException(),
      );
      await openDiary(t);
      await _tap(t, 'tab-apps');
      expect(find.text(s.appTimeUnavailable), findsOneWidget);
      expect(find.text(s.appTimeAppleGuide), findsOneWidget);
      expect(find.text(s.appTimeEmpty), findsNothing);
      expect(_key('app-time-access'), findsNothing);
      expect(_key('app-time-refresh'), findsNothing);
      await _tap(t, 'app-time-tasks');
      expect(find.text(s.planEmpty), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'An unresponsive Screen Time channel can be checked again without an OS prompt',
    (t) async {
      final pending = Completer<String>();
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        if (calls.length == 1) return pending.future;
        return 'notDetermined';
      });
      await openDiary(t);
      await _tap(t, 'tab-apps');
      expect(find.text(s.appTimeError), findsOneWidget);
      expect(find.text(s.appTimeEmpty), findsNothing);
      expect(find.text(s.appTimeUnavailable), findsNothing);
      await _tap(t, 'app-time-access');
      pending.complete('approved');
      await t.pumpAndSettle();
      expect(find.text(s.appTimeAllow), findsOneWidget);
      expect(calls, ['screenTimeStatus', 'screenTimeStatus']);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'A stalled permission request times out and retry only checks status',
    (t) async {
      final pending = Completer<String>();
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call.method);
        if (call.method == 'requestScreenTime') return pending.future;
        return 'notDetermined';
      });
      await openDiary(t);
      await _tap(t, 'tab-apps');
      await t.tap(_key('app-time-access'));
      await t.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await t.pump(const Duration(minutes: 1));
      await t.pumpAndSettle();
      expect(find.text(s.appTimeError), findsOneWidget);
      await _tap(t, 'app-time-access');
      expect(calls, [
        'screenTimeStatus',
        'requestScreenTime',
        'screenTimeStatus',
      ]);
      expect(find.text(s.appTimeAllow), findsOneWidget);
      pending.complete('denied');
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'A native report stays mounted while resuming and refresh reuses the selected period',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      final pending = Completer<String>();
      var checks = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'screenTimeStatus');
        if (++checks == 2) return pending.future;
        return 'approved';
      });
      messenger.setMockMethodCallHandler(
        const MethodChannel('app.denoti.journal/app-time-limits'),
        (_) async => [],
      );
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await openDiary(t);
      await _tap(t, 'tab-apps');
      await _tap(t, 'app-time-week');
      await _tap(t, 'app-time-previous');
      final report = find.byType(UiKitView);
      final original = t.element(report);
      final params = t.widget<UiKitView>(report).creationParams;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      expect(t.element(report), same(original));
      expect(t.widget<IconButton>(_key('app-time-refresh')).onPressed, isNull);
      pending.complete('approved');
      await t.pumpAndSettle();
      final resumed = t.element(report);
      expect(resumed, isNot(same(original)));
      await _tap(t, 'app-time-refresh');
      expect(t.element(report), isNot(same(resumed)));
      expect(t.widget<UiKitView>(report).creationParams, params);
      expect(checks, 3);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Mac starts off and links back to tasks even from reminders', (
    t,
  ) async {
    final calls = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      expect(call.arguments, isNot(contains('enabled')));
      return {'enabled': false, 'apps': []};
    });
    await openDiary(t);
    await _tap(t, 'tab-1');
    await _tap(t, 'plans-reminders');
    await _tap(t, 'tab-apps');
    expect(find.text(s.appTimeTrackingHint), findsOneWidget);
    expect(_key('app-time-access'), findsNothing);
    await _tap(t, 'app-time-tasks');
    expect(find.text(s.planEmpty), findsOneWidget);
    expect(calls, ['macUsage']);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('Mac refreshes on return, stops on demand and preserves totals', (
    t,
  ) async {
    var enabled = false;
    var rows = <Map<String, Object>>[];
    final changes = <bool>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      expect(call.method, 'macUsage');
      if (call.arguments case {'enabled': bool value}) {
        changes.add(value);
        enabled = value;
      }
      return {'enabled': enabled, 'apps': rows};
    });
    await openDiary(t);
    await _tap(t, 'tab-apps');
    expect(changes, isEmpty);
    await _tap(t, 'app-time-tracking');
    expect(find.text(s.appTimeWaiting), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    rows = [
      {'name': 'Editor', 'milliseconds': 3602000},
      {'name': 'Browser', 'milliseconds': 3000},
    ];
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text('Editor'), findsOneWidget);
    expect(find.text('00:00:03'), findsOneWidget);
    expect(find.text('01:00:05'), findsOneWidget);
    await _tap(t, 'app-time-tracking');
    expect(changes, [true, false]);
    expect(find.text('Browser'), findsOneWidget);
    expect(find.text(s.appTimeTrackingHint), findsOneWidget);
    await _tap(t, 'tab-3');
    await _tap(t, 'tab-apps');
    expect(find.text('01:00:05'), findsOneWidget);
    expect(changes, [true, false]);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'Mac stops report polling while inactive, browsing history or tracking off',
    (t) async {
      final inFlight = Completer<Map<String, Object>>();
      var reads = 0;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        expect(call.method, 'macUsage');
        if (++reads == 2) return inFlight.future;
        return {'enabled': call.arguments['enabled'] ?? true, 'apps': []};
      });
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await openDiary(t);
      await _tap(t, 'tab-apps');
      expect(reads, 1);
      await t.pump(const Duration(seconds: 5));
      expect(reads, 2);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      inFlight.complete({'enabled': true, 'apps': []});
      await t.pumpAndSettle();
      await t.pump(const Duration(minutes: 1));
      expect(reads, 2);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(reads, 3);
      await _tap(t, 'app-time-previous');
      await t.pump(const Duration(minutes: 1));
      expect(reads, 4);
      await _tap(t, 'app-time-current');
      await _tap(t, 'app-time-tracking');
      await t.pump(const Duration(minutes: 1));
      expect(reads, 6);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Moving back a local date turns yesterday into the live report again',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      var reads = 0;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        expect(call.method, 'macUsage');
        reads++;
        return {'enabled': true, 'apps': []};
      });
      Future<void> show(DateTime today) async {
        await t.pumpWidget(
          MaterialApp(
            locale: const Locale('uk'),
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: Scaffold(
              body: AppTimePage(store: store, today: today, onTasks: () {}),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      await show(DateTime(2027, 1, 1));
      await _tap(t, 'app-time-previous');
      expect(_key('app-time-current'), findsOneWidget);
      await show(DateTime(2026, 12, 31));
      expect(_key('app-time-current'), findsNothing);
      expect(t.widget<IconButton>(_key('app-time-next')).onPressed, isNull);
      final before = reads;
      await t.pump(const Duration(seconds: 5));
      expect(reads, before + 1);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'A failed Mac storage request still lets the user stop tracking',
    (t) async {
      var failed = true;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.arguments['enabled'] == false) failed = false;
        if (failed) throw PlatformException(code: 'storage', details: true);
        return {'enabled': false, 'apps': []};
      });
      await openDiary(t);
      await _tap(t, 'tab-apps');
      expect(find.text(s.appTimeError), findsOneWidget);
      await _tap(t, 'app-time-tracking');
      expect(find.text(s.appTimeError), findsNothing);
      expect(find.text(s.settingsOff), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Date ranges across New Year and responsive layout in every theme',
    (t) async {
      late DateTime from, to;
      final store = JournalStore.memory();
      addTearDown(store.close);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        from = DateTime.fromMillisecondsSinceEpoch(
          call.arguments['from'] as int,
        );
        to = DateTime.fromMillisecondsSinceEpoch(call.arguments['to'] as int);
        return {'enabled': false, 'apps': []};
      });
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final (i, theme) in AppTheme.values.indexed) {
        final wide = i.isOdd;
        t.view.physicalSize = wide
            ? const Size(1000, 660)
            : const Size(320, 568);
        await t.pumpWidget(
          ThemeScope(
            selected: theme,
            onChange: (_) {},
            child: MaterialApp(
              locale: const Locale('uk'),
              localizationsDelegates: Strings.localizationsDelegates,
              supportedLocales: Strings.supportedLocales,
              theme: theme.material,
              home: Scaffold(
                body: AppTimePage(
                  store: store,
                  today: DateTime(2027, 1, 3),
                  onTasks: () {},
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.element(_key('app-time-day')).palette, theme);
        final empty = t.getRect(find.text(s.appTimeEmpty));
        final timer = t.getRect(find.text(s.workTimer));
        expect(
          wide ? empty.right < timer.left : empty.bottom < timer.top,
          isTrue,
        );
      }
      expect(find.text('${s.today} · 3 січня'), findsOneWidget);
      expect((from, to), (DateTime(2027, 1, 3), DateTime(2027, 1, 4)));
      await _tap(t, 'app-time-week');
      expect((from, to), (DateTime(2026, 12, 28), DateTime(2027, 1, 4)));
      expect(find.text('28 грудня – 3 січня'), findsOneWidget);
      await _tap(t, 'app-time-month');
      expect((from, to), (DateTime(2027, 1), DateTime(2027, 2)));
      expect(find.textContaining('січень 2027'), findsOneWidget);
      expect(t.widget<IconButton>(_key('app-time-next')).onPressed, isNull);
      await _tap(t, 'app-time-previous');
      expect((from, to), (DateTime(2026, 12), DateTime(2027)));
      await _tap(t, 'app-time-next');
      expect((from, to), (DateTime(2027), DateTime(2027, 2)));
      expect(_key('app-time-current'), findsNothing);
      await _tap(t, 'app-time-week');
      await _tap(t, 'app-time-previous');
      expect((from, to), (DateTime(2026, 12, 21), DateTime(2026, 12, 28)));
      await _tap(t, 'app-time-current');
      expect((from, to), (DateTime(2026, 12, 28), DateTime(2027, 1, 4)));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('Mac filters the ranking by day and expands daily app totals', (
    t,
  ) async {
    var reads = 0;
    final store = JournalStore.memory();
    addTearDown(store.close);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'macAppIcon') return null;
      reads++;
      final from = DateTime.fromMillisecondsSinceEpoch(call.arguments['from']);
      final to = DateTime.fromMillisecondsSinceEpoch(call.arguments['to']);
      final rows = [
        for (final (name, records) in [
          ('Editor', {'20240228': 90000, '20240229': 30000}),
          ('Reader', {'20240229': 60000}),
        ])
          if (from.isBefore(DateTime(2024, 3)) &&
              to.isAfter(DateTime(2024, 2, 29)))
            {
              'bundleID': name,
              'name': name,
              'days': records,
              'milliseconds': from.day == 29
                  ? records['20240229']
                  : records.values.reduce((a, b) => a + b),
            },
      ];
      return {'enabled': true, 'apps': rows};
    });
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AppTimePage(
            store: store,
            today: DateTime(2024, 2, 29),
            onTasks: () {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    String? total() => t.widget<Text>(_key('app-time-total')).data;
    expect(total(), '00:01:30');
    expect(_key('app-time-share'), findsOneWidget);
    expect(find.textContaining('66,7'), findsOneWidget);
    await _tap(t, 'app-time-month');
    expect(total(), '00:03:00');
    expect(_key('app-time-share'), findsNothing);
    expect(_key('app-time-bar-20240229'), findsOneWidget);
    expect(_key('app-time-bar-20240301'), findsNothing);
    expect(t.widget<InkWell>(_key('app-time-bar-20240227')).onTap, isNull);
    await _tap(t, 'app-time-app-Editor');
    expect(_key('app-time-details-Editor'), findsOneWidget);
    await _tap(t, 'app-time-app-Reader');
    expect(_key('app-time-details-Editor'), findsNothing);
    expect(_key('app-time-details-Reader'), findsOneWidget);
    await _tap(t, 'app-time-app-Reader');
    await _tap(t, 'app-time-bar-20240229');
    expect(total(), '00:01:30');
    expect(
      t.getTopLeft(find.text('Reader')).dy,
      lessThan(t.getTopLeft(find.text('Editor')).dy),
    );
    await _tap(t, 'app-time-bar-20240228');
    expect(find.text('Reader'), findsNothing);
    expect(find.textContaining('100'), findsOneWidget);
    await _tap(t, 'app-time-clear-day');
    expect(total(), '00:03:00');
    expect(find.text('Reader'), findsOneWidget);
    expect(reads, 2);
    await _tap(t, 'app-time-bar-20240229');
    await _tap(t, 'app-time-previous');
    expect(find.text(s.appTimeEmpty), findsOneWidget);
    expect(find.text(s.appTimeWaiting), findsNothing);
    expect(_key('app-time-days'), findsNothing);
    await _tap(t, 'app-time-current');
    expect(total(), '00:03:00');
    expect(_key('app-time-clear-day'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
