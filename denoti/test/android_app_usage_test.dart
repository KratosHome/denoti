import 'dart:async';
import 'dart:convert';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart' show alertsChannel;
import 'package:denoti/ui/app_time_page.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

const _reader = {
  'bundleID': 'app.reader',
  'name': 'Reader',
  'milliseconds': 90000,
  'days': {'20261229': 90000},
};

extension on WidgetTester {
  Future<void> open(Future<Object?> Function(MethodCall) handle) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(360, 780);
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AppTimeAccess.channel,
      handle,
    );
    final store = JournalStore.memory();
    addTearDown(store.close);
    await pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: AppTimePage(
            store: store,
            today: DateTime(2026, 12, 29),
            onTasks: () {},
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> choose(Finder target) async {
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> resume() async {
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await pump();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpAndSettle();
  }
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);
  final s = StringsUk();
  setUp(() => debugAppleServicesOverride = false);

  testWidgets('Android limit taps open Apps on launch and on resume', (
    t,
  ) async {
    const navigation = MethodChannel('app.denoti.journal/navigation');
    final messenger = t.binding.defaultBinaryMessenger;
    String? pending = 'apps';
    messenger.setMockMethodCallHandler(navigation, (call) async {
      expect(call.method, 'takePending');
      final tap = pending;
      pending = null;
      return tap;
    });
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
      expect(call.method, 'androidUsage');
      return {'enabled': true, 'apps': []};
    });
    final store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti.launch(store: store));
    await t.pumpAndSettle();
    expect(pending, isNull);
    expect(find.byType(AppTimePage), findsOneWidget);
    await t.choose(_key('tab-0'));
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    pending = 'apps';
    await messenger.handlePlatformMessage(
      navigation.name,
      navigation.codec.encodeMethodCall(const MethodCall('pending')),
      null,
    );
    await t.pump();
    expect(pending, 'apps');
    expect(find.byType(AppTimePage), findsNothing);
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(pending, isNull);
    expect(find.byType(AppTimePage), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Only Android settings change usage access', (t) async {
    var enabled = false;
    final calls = <String>[];
    await t.open((call) async {
      calls.add(call.method);
      if (call.method == 'androidUsageSettings') return true;
      if (call.method == 'androidAppIcon') return null;
      expect(call.method, 'androidUsage');
      expect(call.arguments, isNot(contains('enabled')));
      return {
        'enabled': enabled,
        'apps': [if (enabled) _reader],
      };
    });
    expect(calls, ['androidUsage']);
    expect(find.text(s.appTimeAndroidConsent), findsOneWidget);
    expect(find.text(s.appTimeAndroidSettings), findsOneWidget);
    expect(_key('app-time-tasks'), findsOneWidget);
    await t.choose(_key('app-time-access'));
    expect(calls.last, 'androidUsageSettings');
    await t.resume();
    expect(find.text('Reader'), findsNothing);
    expect(_key('app-time-access'), findsOneWidget);
    enabled = true;
    await t.resume();
    expect(find.text('Reader'), findsOneWidget);
    expect(_key('app-time-access'), findsNothing);
    calls.clear();
    await t.pump(const Duration(minutes: 1));
    expect(calls, isEmpty);
    await t.choose(_key('app-time-tracking'));
    expect(calls, ['androidUsageSettings']);
    enabled = false;
    await t.resume();
    expect(find.text('Reader'), findsNothing);
    expect(_key('app-time-total'), findsNothing);
    expect(_key('app-time-access'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Android hides the previous report while rechecking access', (
    t,
  ) async {
    final pending = Completer<Map<String, Object>>();
    final data = {
      'enabled': true,
      'apps': [_reader],
      'limits': [
        {
          'id': 'app.reader',
          'name': 'Reader',
          'period': 'day',
          'enabled': true,
          'minutes': 30,
          'usedMs': 90000,
        },
      ],
    };
    await t.open((call) async {
      if (call.method == 'androidAppIcon') return null;
      expect(call.method, 'androidUsage');
      if (call.arguments['refresh'] == true) return pending.future;
      return data;
    });
    expect(_key('app-limit-item-app.reader'), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(find.text('Reader'), findsNothing);
    expect(_key('app-time-total'), findsNothing);
    expect(_key('app-limit-item-app.reader'), findsNothing);
    pending.complete({...data, 'enabled': false});
    await t.pumpAndSettle();
    expect(find.text('Reader'), findsNothing);
    expect(_key('app-limit-item-app.reader'), findsNothing);
    expect(_key('app-time-access'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Android reports follow local dates and package icons', (
    t,
  ) async {
    final periods = <Map>[];
    await t.open((call) async {
      if (call.method == 'androidAppIcon') {
        expect(call.arguments, 'app.reader');
        return base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR42mNg'
          'AAIAAAUAAen63NgAAAAASUVORK5CYII=',
        );
      }
      expect(call.method, 'androidUsage');
      final args = call.arguments as Map;
      periods.add(args);
      final empty = args['to'] == DateTime(2026, 12, 29).millisecondsSinceEpoch;
      return {
        'enabled': true,
        'apps': [if (!empty) _reader],
      };
    });
    void period(DateTime first, DateTime end) {
      expect(periods.last, {
        'from': first.millisecondsSinceEpoch,
        'to': end.millisecondsSinceEpoch,
      });
    }

    period(DateTime(2026, 12, 29), DateTime(2026, 12, 30));
    expect(
      find.descendant(
        of: _key('app-time-app-app.reader'),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    await t.choose(_key('app-time-previous'));
    period(DateTime(2026, 12, 28), DateTime(2026, 12, 29));
    expect(find.text(s.appTimeEmpty), findsOneWidget);
    expect(find.text('Reader'), findsNothing);
    await t.choose(_key('app-time-week'));
    period(DateTime(2026, 12, 28), DateTime(2027, 1, 4));
    await t.choose(_key('app-time-month'));
    period(DateTime(2026, 12), DateTime(2027));
    await t.choose(_key('app-time-bar-20261229'));
    expect(t.widget<Text>(_key('app-time-total')).data, '00:01:30');
    expect(periods, hasLength(4));
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Android usage errors can be retried without opening settings', (
    t,
  ) async {
    var fail = true;
    await t.open((call) async {
      expect(call.method, 'androidUsage');
      if (fail) throw PlatformException(code: 'unavailable');
      return {'enabled': true, 'apps': []};
    });
    expect(find.text(s.appTimeError), findsOneWidget);
    fail = false;
    await t.choose(find.text(s.retry));
    expect(find.text(s.appTimeError), findsNothing);
    expect(find.text(s.appTimeEmpty), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Android task links group all usage independently of timers', (
    t,
  ) async {
    Map? link;
    await t.open((call) async {
      if (call.method == 'androidAppIcon') return null;
      if (call.method == 'androidSetUsageLink') {
        link = call.arguments as Map;
        return true;
      }
      expect(call.method, 'androidUsage');
      return {
        'enabled': true,
        'apps': [
          {..._reader, ...?link},
        ],
      };
    });
    final store = t.widget<AppTimePage>(find.byType(AppTimePage)).store;
    final today = DateUtils.dateOnly(DateTime.now());
    final id = store.addPlan(
      PlanDraft(title: 'Реліз', areaId: 'work', start: today, minutes: 540),
    );
    await t.choose(_key('app-time-link-app.reader'));
    await t.choose(_key('app-link-task'));
    await t.choose(_key('note-link-task-$id'));
    expect(find.text(s.appTimeAndroidTask), findsOneWidget);
    await t.choose(_key('app-link-save'));
    expect(link, {'bundleID': 'app.reader', 'planID': id});
    await t.choose(_key('app-time-group-areas'));
    expect(
      t.widget<Text>(_key('app-time-group-total-area:work')).data,
      '00:01:30',
    );
    expect(store.workTimer(WorkTarget.plan(id, today)), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);

  testWidgets('Android saves monthly reminders without blocking access', (
    t,
  ) async {
    final writes = <Map>[];
    final permissions = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(alertsChannel, (
      call,
    ) async {
      permissions.add(call.method);
      return 'ok';
    });
    await t.open((call) async {
      if (call.method == 'androidAppIcon') return null;
      if (call.method == 'androidSetUsageLimit') {
        writes.add(call.arguments as Map);
        return true;
      }
      expect(call.method, 'androidUsage');
      return {
        'enabled': true,
        'apps': [_reader],
        'limits': [
          if (writes.isNotEmpty)
            {...writes.last, 'name': 'Reader', 'usedMs': 90000},
        ],
      };
    });
    await t.choose(_key('app-time-limit-app.reader'));
    expect(_key('app-limit-restrict'), findsNothing);
    await t.choose(_key('app-limit-period-month'));
    await t.choose(_key('app-limit-alerts'));
    await t.choose(_key('app-limit-before-10'));
    expect(find.text(s.appTimeAndroidAlerts), findsOneWidget);
    expect(permissions, isEmpty);
    await t.choose(_key('app-limit-save'));
    expect(permissions, ['requestPermission']);
    expect(writes.single, {
      'id': 'app.reader',
      'period': 'month',
      'minutes': 60,
      'enabled': true,
      'notifyBefore': 10,
      'alertTitle': s.appLimit,
      'warningText': s.appLimitWarning(10),
      'reachedText': s.appLimitReached,
    });
    expect(find.text('${s.appLimitLeft} 00:58:30'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: android);
}
