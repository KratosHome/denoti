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
      expect(views.length, 3);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(views.length, 4);
      access = 'denied';
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(s.appTimeDenied), findsOneWidget);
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
    'An unresponsive Screen Time channel leaves manual tracking usable',
    (t) async {
      final pending = Completer<String>();
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) => pending.future,
      );
      await openDiary(t);
      await _tap(t, 'tab-apps');
      expect(find.text(s.appTimeUnavailable), findsOneWidget);
      expect(_key('app-time-access'), findsNothing);
      await _tap(t, 'app-time-tasks');
      pending.complete('notDetermined');
      await t.pumpAndSettle();
      expect(find.text(s.planEmpty), findsOneWidget);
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
                body: AppTimePage(today: DateTime(2027, 1, 3), onTasks: () {}),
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
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
