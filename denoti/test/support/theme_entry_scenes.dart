import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_navigation.dart';

/// Isolate the OS-facing screens from the journal used for the main scenes.
Future<void> captureEntryScenes(
  WidgetTester t,
  AppTheme theme,
  Future<void> Function(JournalStore store) mount,
  CaptureScene capture,
) async {
  final messenger = t.binding.defaultBinaryMessenger;
  const backup = MethodChannel('app.denoti.journal/backup');
  final now = JournalClock.now();
  JournalStore profile() => JournalStore.memory()
    ..setLanguage('uk')
    ..setThemeKey(theme.name)
    ..markStarted();
  final journal = profile()
    ..addAlarm(
      AlarmDraft(
        title: 'Ранкова прогулянка',
        start: DateUtils.dateOnly(now),
        minutes: 600,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
  final locked = profile();
  var ringing = false;
  messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
    if (call.method == 'control') {
      ringing = false;
      return true;
    }
    return {
      'mode': 'alarm',
      'status': 'ok',
      'ringing': <int>[if (ringing) journal.alarms().single.id],
    };
  });
  messenger.setMockMethodCallHandler(
    alertsChannel,
    (call) async => switch (call.method) {
      'preview' => 5000,
      'sync' => 'ok',
      _ => true,
    },
  );
  messenger.setMockMethodCallHandler(
    backup,
    (call) async => switch (call.method) {
      'getAutomaticBackupRequested' => false,
      'lastModified' || 'lastAutomaticModified' => null,
      _ => throw UnsupportedError(call.method),
    },
  );

  void setLock(bool enabled) {
    messenger.setMockMethodCallHandler(protectionChannel, (call) async {
      if (call.method != 'status') throw UnsupportedError(call.method);
      return {
        'accepted': true,
        'enabled': enabled,
        'biometric': false,
        'kind': 'none',
        'delay': 0,
        'retryAfter': 0,
      };
    });
  }

  try {
    await mount(journal);
    await t.openScene('tab-1');
    await t.openScene('plans-alarms');
    await t.openScene('alarm-check');
    expect(sceneKey('alarm-ring-stop'), findsOneWidget);
    await capture('alarm-preview', 'upcoming');
    await t.openScene('alarm-ring-snooze');
    expect(sceneKey('alarm-ring-snooze'), findsNothing);
    await capture('alarm-preview', 'snoozed');
    await t.openScene('alarm-ring-stop');
    await t.openScene('plans-tasks');
    await t.openScene('plan-add');
    ringing = true;
    await alarmsFor(journal).snapshot();
    await t.pumpAndSettle();
    expect(sceneKey('alarm-ring-stop').hitTestable(), findsOneWidget);
    await capture('alarm', 'ringing');
    await t.openScene('alarm-ring-stop');
    await t.openScene('plan-back');

    await t.openScene('tab-4');
    await t.openScene('settings-storage');
    await t.openScene('storage-backup');
    expect(sceneKey('protection-backup-repeat'), findsOneWidget);
    await capture('backup', 'create');
    final automatic = sceneKey('backup-automatic');
    await Scrollable.ensureVisible(t.element(automatic), alignment: .5);
    await t.pumpAndSettle();
    expect(automatic.hitTestable(), findsOneWidget);
    await capture('backup', 'automatic');
    await t.pumpWidget(const SizedBox.shrink());

    setLock(true);
    await mount(locked);
    expect(sceneKey('protection-password'), findsOneWidget);
    expect(sceneKey('day-note'), findsNothing);
    await capture('lock', 'password');
  } finally {
    await t.pumpWidget(const SizedBox.shrink());
    messenger.setMockMethodCallHandler(alarmsChannel, null);
    messenger.setMockMethodCallHandler(alertsChannel, null);
    messenger.setMockMethodCallHandler(backup, null);
    // Restore the unlocked test plugin installed by flutter_test_config.dart.
    setLock(false);
    journal.close();
    locked.close();
  }
}
