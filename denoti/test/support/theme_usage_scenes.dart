import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'theme_navigation.dart';

/// Exercise Flutter controls with synthetic usage records. iOS platform views
/// themselves require a device review and are not included in Flutter captures.
Future<void> captureUsageScenes(
  WidgetTester t,
  JournalStore store,
  CaptureScene capture,
) async {
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  if (!ios && defaultTargetPlatform != TargetPlatform.macOS) return;
  final messenger = t.binding.defaultBinaryMessenger;
  const limits = MethodChannel('app.denoti.journal/app-time-limits');
  const daily = {
    'id': 'browser',
    'period': 'day',
    'minutes': 60,
    'enabled': true,
  };
  final plan = store.plansBetween(AuditFixture.day, AuditFixture.day).first.id;

  Future<void> open(String key) async {
    final target = find.byKey(ValueKey(key)).last;
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await t.pumpAndSettle();
    expect(target.hitTestable(), findsOneWidget, reason: key);
    await t.tap(target);
    await t.pumpAndSettle();
  }

  if (ios) {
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
      (_) async => {'plan:$plan': 2, 'area:work': 1},
    );
    messenger.setMockMethodCallHandler(limits, (_) async => [daily]);
  } else {
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
      if (call.method == 'macAppIcon') return null;
      expect(call.method, 'macUsage');
      return {
        'enabled': true,
        'apps': [
          {
            'bundleID': 'browser',
            'name': 'Браузер',
            'milliseconds': 1500000,
            'days': {'20261225': 1500000},
          },
          {
            'bundleID': 'editor',
            'name': 'Редактор',
            'milliseconds': 900000,
            'days': {'20261225': 900000},
            'areaID': 'work',
          },
        ],
        'limits': [
          {...daily, 'name': 'Браузер', 'usedMs': 1500000},
        ],
      };
    });
  }

  try {
    await open('tab-apps');
    if (ios) {
      await open('app-time-filter');
      await capture('app-filter', 'groups');
      await t.closeScene();
      await open('app-time-select-apps');
    } else {
      await capture('apps', 'usage');
      await open('app-time-group-areas');
      await capture('app-devices', 'areas');
      await open('app-time-group-apps');
      await open('app-time-link-browser');
    }
    await capture('app-link', 'area');
    await open('app-link-area');
    await capture('app-link-target', 'choices');
    await open('app-link-area-work');
    await t.closeScene();

    await open('app-limit-edit-browser');
    await capture('app-limit', 'edit');
    await open('app-limit-period-custom');
    await open('app-limit-range');
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    await capture('app-limit-range', 'custom');
    await t.closeScene();
    await t.closeScene();
    await open('tab-0');

    // Provide a separate synced profile directly to the real page. No account
    // or transport is connected and no data is copied from the user's journal.
    final profile = JournalStore.memory();
    final sync = profile.openSync(
      profileId: '00000000-0000-4000-8000-000000000001',
      deviceId: '00000000-0000-4000-8000-000000000002',
      peers: () => ['00000000-0000-4000-8000-000000000003'],
      supportsAppRules: (_) => true,
      supportsScreenTime: (_) => true,
      seal: (_, _, _) async => Uint8List(40),
    );
    try {
      await sync.enable();
      final rule = sync.saveAppRule(
        name: 'Читання',
        settings: const {'period': 'day', 'minutes': 60, 'enabled': true},
      );
      final navigator = t.state<NavigatorState>(find.byType(Navigator).first);
      final popped = navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            body: AppTimePage(
              store: profile,
              sync: sync,
              today: AuditFixture.day,
              onTasks: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await open('app-limit-edit-browser');
      await open('app-rule-picker');
      await capture('app-limit-rule', 'choices');
      await t.closeScene();
      await t.closeScene();
      await open('shared-app-rules');
      final delete = 'delete-app-rule-${rule.id}';
      await Scrollable.ensureVisible(
        t.element(find.byKey(ValueKey(delete))),
        alignment: .5,
      );
      await t.pumpAndSettle();
      await capture('app-rules', 'expanded');
      await open(delete);
      expect(
        find.byKey(const ValueKey('confirm-delete-app-rule')),
        findsOneWidget,
      );
      await capture('app-rule-delete', 'confirm');
      await t.closeScene();
      if (ios) {
        await open('app-time-devices');
        await open('usage-share');
        await open('usage-enter');
        expect(sceneKey('usage-hours'), findsOneWidget);
        await capture('phone-usage-time', 'enter');
        await t.closeScene();
        await open('app-time-week');
        await open('usage-enter');
        expect(find.byType(DatePickerDialog), findsOneWidget);
        await capture('phone-usage-date', 'week');
        await t.closeScene();
      }
      await t.closeScene();
      await popped;
    } finally {
      sync.close();
      profile.close();
    }
  } finally {
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, null);
    if (ios) {
      messenger.setMockMethodCallHandler(limits, null);
      messenger.setMockMethodCallHandler(AppTimeAccess.links, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, null);
    }
  }
}
