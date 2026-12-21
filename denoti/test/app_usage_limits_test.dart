import 'dart:async';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/app_time/usage_limit.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/alerts.dart' show alertsChannel;
import 'package:denoti/ui/app_time_page.dart';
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

  Future<void> duration(int hours, int minutes) async {
    await enterText(_key('app-limit-hours'), '$hours');
    await enterText(_key('app-limit-minutes'), '$minutes');
    await pumpAndSettle();
  }

  bool get canSave => widget<ButtonStyleButton>(_key('app-limit-save')).enabled;
}

void main() {
  final today = DateTime(2026, 12, 29);
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);
  const limitChannel = MethodChannel('app.denoti.journal/app-time-limits');

  Future<void> open(WidgetTester t) async {
    final store = JournalStore.memory();
    addTearDown(store.close);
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

  const daily = {
    'id': 'browser',
    'period': 'day',
    'minutes': 60,
    'enabled': true,
  };

  test(
    'Recurring limits use the local calendar at year and month boundaries',
    () {
      DateTimeRange period(String period, DateTime date) => UsageLimit.decode([
        {...daily, 'period': period},
      ]).values.single.range(date);
      expect(
        period('week', DateTime(2027, 1, 3)),
        DateTimeRange(start: DateTime(2026, 12, 28), end: DateTime(2027, 1, 3)),
      );
      expect(period('month', DateTime(2024, 2, 29)).end, DateTime(2024, 2, 29));
      expect(period('month', DateTime(2024, 3)).start, DateTime(2024, 3));
      expect(
        limitDays(
          DateTimeRange(
            start: DateTime(2026, 3, 28),
            end: DateTime(2026, 3, 30),
          ),
        ),
        3,
      );
    },
  );

  void mockMac(
    WidgetTester t,
    List<Map> writes, {
    Map? saved,
    bool fail = false,
    int usedMs = 900000,
  }) {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AppTimeAccess.channel,
      (call) async {
        if (call.method == 'macAppIcon') return null;
        final args = call.arguments as Map;
        if (call.method == 'macSetUsageLimit') {
          if (fail) throw PlatformException(code: 'storage');
          writes.add(args);
          saved = args['remove'] == true ? null : args;
          return true;
        }
        expect(call.method, 'macUsage');
        expect(args, isNot(contains('enabled')));
        return {
          'enabled': true,
          'apps': [
            if (args['from'] == today.millisecondsSinceEpoch)
              {
                'bundleID': 'browser',
                'name': 'Browser',
                'milliseconds': 900000,
                'days': {'20261229': 900000},
              },
          ],
          'limits': [
            if (saved case final current?)
              {...current, 'name': 'Browser', 'usedMs': usedMs},
          ],
        };
      },
    );
  }

  List<String> mockPermissions(WidgetTester t, {String status = 'ok'}) {
    final calls = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(alertsChannel, (
      call,
    ) async {
      calls.add(call.method);
      if (call.method == 'settings') return true;
      expect(call.method, 'requestPermission');
      return status;
    });
    return calls;
  }

  List<Map> mockScreenTime(WidgetTester t, {bool unavailable = false}) {
    final messenger = t.binding.defaultBinaryMessenger;
    final writes = <Map>[];
    messenger.setMockMethodCallHandler(
      SystemChannels.platform_views,
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      AppTimeAccess.channel,
      (_) async => 'approved',
    );
    messenger.setMockMethodCallHandler(
      AppTimeAccess.links,
      (_) async => <String, int>{},
    );
    messenger.setMockMethodCallHandler(limitChannel, (call) async {
      if (call.method == 'usageLimits') {
        final saved = writes.isEmpty ? daily : writes.last;
        return [
          {
            ...saved,
            if (saved['restrictAccess'] == true && saved['enabled'] == true)
              'restricted': true,
          },
        ];
      }
      expect(call.method, 'setUsageLimit');
      final args = call.arguments as Map;
      if (unavailable) {
        throw PlatformException(
          code: args['restrictAccess'] == true
              ? 'restrictionUnavailable'
              : 'monitorUnavailable',
        );
      }
      writes.add(args);
      return true;
    });
    return writes;
  }

  testWidgets(
    'Mac warnings are opt-in and survive disabling and resuming a limit',
    (t) async {
      final writes = <Map>[];
      final permissions = mockPermissions(t);
      final s = StringsUk();
      mockMac(t, writes, saved: daily);
      await open(t);
      await t.choose('app-limit-edit-browser');
      expect(_key('app-limit-restrict'), findsNothing);
      expect(_key('app-limit-before-0'), findsNothing);
      await t.choose('app-limit-alerts');
      expect(_key('app-limit-restrict'), findsNothing);
      expect(t.widget<ChoiceChip>(_key('app-limit-before-0')).selected, isTrue);
      for (final minutes in [5, 10, 15, 30]) {
        expect(_key('app-limit-before-$minutes'), findsOneWidget);
      }
      await t.choose('app-limit-before-10');
      expect(permissions, isEmpty);
      await t.choose('app-limit-save');
      expect(permissions, ['requestPermission']);
      final warning = {
        ...daily,
        'notifyBefore': 10,
        'alertTitle': s.appLimit,
        'warningText': s.appLimitWarning(10),
        'reachedText': s.appLimitReached,
      };
      expect(writes.single, warning);
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, {...warning, 'enabled': false});
      expect(permissions, hasLength(1));
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, warning);
      await t.choose('app-limit-edit-browser');
      expect(
        t.widget<ChoiceChip>(_key('app-limit-before-10')).selected,
        isTrue,
      );
      await t.choose('app-limit-alerts');
      permissions.clear();
      await t.choose('app-limit-save');
      expect(writes.last, daily);
      expect(permissions, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: mac,
  );

  testWidgets('A shorter limit cannot keep a warning at or before its start', (
    t,
  ) async {
    final writes = <Map>[];
    mockPermissions(t);
    mockMac(t, writes);
    await open(t);
    await t.choose('app-time-limit-browser');
    await t.choose('app-limit-alerts');
    await t.choose('app-limit-before-30');
    await t.duration(0, 10);
    expect(_key('app-limit-before-5'), findsOneWidget);
    for (final minutes in [10, 15, 30]) {
      expect(_key('app-limit-before-$minutes'), findsNothing);
    }
    await t.choose('app-limit-save');
    final s = StringsUk();
    expect(writes.single, {
      ...daily,
      'minutes': 10,
      'notifyBefore': 0,
      'alertTitle': s.appLimit,
      'reachedText': s.appLimitReached,
    });
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets(
    'Denied notifications keep the draft and allow saving a silent limit',
    (t) async {
      final writes = <Map>[];
      final permissions = mockPermissions(t, status: 'denied');
      mockMac(t, writes);
      await open(t);
      await t.choose('app-time-limit-browser');
      await t.duration(0, 25);
      await t.choose('app-limit-alerts');
      await t.choose('app-limit-save');
      expect(writes, isEmpty);
      expect(find.text(StringsUk().alertDenied), findsOneWidget);
      await t.choose('app-limit-alert-settings');
      expect(permissions, ['requestPermission', 'settings']);
      await t.choose('app-limit-alerts');
      await t.choose('app-limit-save');
      expect(writes.single, {...daily, 'minutes': 25});
      expect(permissions, hasLength(2));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: mac,
  );

  testWidgets('Reactivating a paused alert requires permission', (t) async {
    final writes = <Map>[];
    final permissions = mockPermissions(t, status: 'denied');
    mockMac(t, writes, saved: {...daily, 'enabled': false, 'notifyBefore': 0});
    await open(t);
    expect(permissions, isEmpty);
    await t.choose('app-limit-toggle-browser');
    expect(permissions, ['requestPermission']);
    expect(writes, isEmpty);
    expect(t.widget<Switch>(_key('app-limit-toggle-browser')).value, isFalse);
    expect(find.text(StringsUk().alertDenied), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets('Remaining, reached and overrun use the displayed seconds', (
    t,
  ) async {
    final s = StringsUk();
    mockMac(t, [], saved: {...daily, 'minutes': 16}, usedMs: 900450);
    await open(t);
    expect(find.text('${s.appLimitLeft} 00:01:00'), findsOneWidget);
    await t.choose('app-limit-edit-browser');
    await t.duration(0, 15);
    await t.choose('app-limit-save');
    expect(find.text(s.appLimitReached), findsOneWidget);
    await t.choose('app-limit-edit-browser');
    await t.duration(0, 10);
    await t.choose('app-limit-save');
    expect(find.text('${s.appLimitOver} 00:05:00'), findsOneWidget);
    await t.choose('app-limit-toggle-browser');
    expect(_key('app-limit-progress-browser'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets('Mac validates duration, then accepts a full calendar day', (
    t,
  ) async {
    final writes = <Map>[];
    mockMac(t, writes);
    await open(t);
    await t.choose('app-time-limit-browser');
    await t.choose('app-limit-period-day');
    for (final (hours, minutes) in [(0, 0), (0, 60), (24, 1)]) {
      await t.duration(hours, minutes);
      expect(t.canSave, isFalse);
    }
    expect(writes, isEmpty);
    await t.duration(24, 0);
    expect(t.canSave, isTrue);
    await t.choose('app-limit-save');
    expect(writes.single, {...daily, 'minutes': 1440});
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets(
    'Limits stay editable when the selected chart period has no usage',
    (t) async {
      final writes = <Map>[];
      mockMac(t, writes);
      await open(t);
      await t.choose('app-time-limit-browser');
      await t.choose('app-limit-period-week');
      await t.duration(1, 0);
      await t.choose('app-limit-save');
      final weekly = {...daily, 'period': 'week'};
      expect(writes.single, weekly);
      await t.choose('app-time-previous');
      expect(_key('app-time-limit-browser'), findsNothing);
      expect(
        t
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .25,
      );
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, {...weekly, 'enabled': false});
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, weekly);
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-period-month');
      await t.duration(30, 45);
      await t.choose('app-limit-save');
      expect(writes.last, {...daily, 'period': 'month', 'minutes': 1845});
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-remove');
      expect(writes.last, {'id': 'browser', 'remove': true});
      expect(_key('app-limit-edit-browser'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: mac,
  );

  testWidgets('Custom periods cross the year and include both calendar dates', (
    t,
  ) async {
    final writes = <Map>[];
    mockMac(t, writes);
    await open(t);
    await t.choose('app-time-limit-browser');
    await t.choose('app-limit-period-custom');
    await t.choose('app-limit-range');
    final picker = find.byType(DateRangePickerDialog);
    expect(
      t.widget<DateRangePickerDialog>(picker).initialDateRange,
      DateTimeRange(start: today, end: DateTime(2027, 1, 4)),
    );
    Navigator.pop(
      t.element(picker),
      DateTimeRange(start: DateTime(2026, 12, 31), end: DateTime(2027, 1, 1)),
    );
    await t.pumpAndSettle();
    await t.duration(48, 1);
    expect(t.canSave, isFalse);
    await t.duration(48, 0);
    await t.choose('app-limit-save');
    expect(writes.single, {
      ...daily,
      'period': 'custom',
      'minutes': 2880,
      'start': 20261231,
      'end': 20270101,
    });
    expect(find.text(StringsUk().appLimitUpcoming), findsOneWidget);
    expect(_key('app-limit-progress-browser'), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets('A completed period shows actual time without time left', (
    t,
  ) async {
    mockMac(
      t,
      [],
      saved: {...daily, 'period': 'custom', 'start': 20261201, 'end': 20261228},
    );
    await open(t);
    final s = StringsUk();
    expect(find.text(s.appLimitEnded), findsOneWidget);
    expect(find.text('${s.appLimitUsed} 00:15:00'), findsOneWidget);
    expect(find.textContaining(s.appLimitLeft), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets('A failed disable keeps the saved limit active', (t) async {
    final writes = <Map>[];
    mockMac(t, writes, saved: daily, fail: true);
    await open(t);
    await t.choose('app-limit-toggle-browser');
    expect(writes, isEmpty);
    expect(t.widget<Switch>(_key('app-limit-toggle-browser')).value, isTrue);
    expect(find.byType(SnackBar), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: mac);

  testWidgets(
    'Screen Time can restrict access without asking for notifications',
    (t) async {
      final writes = mockScreenTime(t);
      final permissions = mockPermissions(t, status: 'denied');
      final restricted = {...daily, 'restrictAccess': true};
      final status = find.textContaining(StringsUk().appLimitRestricted);
      await open(t);
      await t.choose('app-limit-edit-browser');
      final toggle = _key('app-limit-restrict');
      expect(t.widget<SwitchListTile>(toggle).value, isFalse);
      await t.choose('app-limit-restrict');
      await t.choose('app-limit-save');
      expect(writes.single, restricted);
      expect(status, findsOneWidget);
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, {...restricted, 'enabled': false});
      expect(status, findsNothing);
      await t.choose('app-limit-toggle-browser');
      expect(writes.last, restricted);
      await t.choose('app-limit-edit-browser');
      expect(t.widget<SwitchListTile>(toggle).value, isTrue);
      await t.choose('app-limit-restrict');
      await t.choose('app-limit-save');
      expect(writes.last, daily);
      expect(status, findsNothing);
      expect(permissions, isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Screen Time keeps alerts and restrictions across authorization and drops both for long goals',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      final permission = Completer<String>();
      final writes = mockScreenTime(t);
      messenger.setMockMethodCallHandler(alertsChannel, (call) {
        expect(call.method, 'requestPermission');
        return permission.future;
      });
      await open(t);
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-period-week');
      await t.choose('app-limit-restrict');
      await t.choose('app-limit-alerts');
      await t.choose('app-limit-before-15');
      await t.tap(_key('app-limit-save'));
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      expect(writes, isEmpty);
      permission.complete('ok');
      await t.pumpAndSettle();
      expect(writes.single['period'], 'week');
      expect(writes.single['notifyBefore'], 15);
      expect(writes.single['restrictAccess'], isTrue);
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-period-month');
      expect(_key('app-limit-alerts'), findsNothing);
      expect(_key('app-limit-restrict'), findsNothing);
      expect(find.text(StringsUk().appLimitGoalHint), findsOneWidget);
      await t.choose('app-limit-save');
      expect(writes.last, {...daily, 'period': 'month'});
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Screen Time retains the previous limit when monitoring is unavailable',
    (t) async {
      mockScreenTime(t, unavailable: true);
      mockPermissions(t);
      await open(t);
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-alerts');
      await t.choose('app-limit-save');
      expect(find.text(StringsUk().appLimitMonitorError), findsOneWidget);
      await t.choose('app-limit-edit-browser');
      expect(_key('app-limit-before-0'), findsNothing);
      await t.choose('app-limit-restrict');
      await t.choose('app-limit-save');
      expect(find.text(StringsUk().appLimitRestrictError), findsOneWidget);
      await t.choose('app-limit-edit-browser');
      expect(
        t.widget<SwitchListTile>(_key('app-limit-restrict')).value,
        isFalse,
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Screen Time allows only unexpired custom restrictions up to seven days',
    (t) async {
      mockScreenTime(t);
      await open(t);
      await t.choose('app-limit-edit-browser');
      await t.choose('app-limit-period-custom');
      expect(_key('app-limit-restrict'), findsOneWidget);
      for (final range in [
        DateTimeRange(start: today, end: DateTime(2027, 1, 5)),
        DateTimeRange(
          start: DateTime(2026, 12, 27),
          end: DateTime(2026, 12, 28),
        ),
      ]) {
        await t.choose('app-limit-range');
        Navigator.pop(t.element(find.byType(DateRangePickerDialog)), range);
        await t.pumpAndSettle();
        expect(_key('app-limit-restrict'), findsNothing);
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Screen Time asks for approval first and keeps app identity and usage native',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      var access = 'notDetermined';
      String? selection;
      final saved = <Map>[];
      final calls = <String>[];
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
        if (call.method == 'requestScreenTime') access = 'approved';
        return access;
      });
      messenger.setMockMethodCallHandler(limitChannel, (call) async {
        calls.add(call.method);
        if (call.method == 'usageLimits') return saved;
        if (call.method == 'selectLimitApp') return selection;
        expect(call.method, 'setUsageLimit');
        saved.add(call.arguments as Map);
        return true;
      });
      await open(t);
      expect(calls, isEmpty);
      expect(_key('app-limit-add'), findsNothing);
      await t.choose('app-time-access');
      await t.choose('app-limit-add');
      expect(calls.last, 'selectLimitApp');
      expect(_key('app-limit-save'), findsNothing);
      expect(saved, isEmpty);
      selection = 'opaque-id';
      await t.choose('app-limit-add');
      await t.choose('app-limit-period-day');
      await t.duration(0, 30);
      await t.choose('app-limit-save');
      expect(saved.single, {...daily, 'id': selection, 'minutes': 30});
      final views = t.widgetList<UiKitView>(find.byType(UiKitView));
      final label = views.singleWhere(
        (v) => v.viewType == 'app.denoti.journal/app-limit-label',
      );
      expect((label.creationParams as Map)['id'], selection);
      final reports = views
          .where((v) => v.viewType == 'app.denoti.journal/app-usage-report')
          .map((v) => v.creationParams as Map);
      expect(reports.where((p) => !p.containsKey('limitID')), hasLength(1));
      final limit = reports.singleWhere((p) => p['limitID'] == selection);
      expect(limit['from'], today.millisecondsSinceEpoch);
      expect(limit['to'], DateTime(2026, 12, 30).millisecondsSinceEpoch);
      await t.choose('app-limit-add');
      expect(_key('app-limit-remove'), findsOneWidget);
      await t.choose('app-limit-period-week');
      expect(find.text(StringsUk().appLimitGoal), findsNothing);
      await t.choose('app-limit-period-month');
      expect(find.text(StringsUk().appLimitGoal), findsOneWidget);
      await t.tap(find.text(StringsUk().cancel));
      await t.pumpAndSettle();
      expect(saved, hasLength(1));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
