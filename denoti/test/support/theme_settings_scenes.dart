import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/goals.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_status.dart';
import 'package:denoti/ui/tracker_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'screenshot_fixture.dart';
import 'theme_navigation.dart';

/// Starts and ends on the settings tab. Dismiss every edit without saving.
Future<void> captureSettingsScenes(WidgetTester t, CaptureScene capture) async {
  await t.openScene('settings-support');
  await capture('support', 'form');
  const picker = MethodChannel('app.denoti.journal/support_screenshot');
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(picker, (call) async {
    expect(call.method, 'pick');
    return supportJpeg();
  });
  try {
    await t.openScene('support-screenshot-add');
    await t.openScene('support-screenshot-preview');
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await capture('support-screenshot', 'preview');
    await t.openScene('support-screenshot-close');
    await t.openScene('support-screenshot-remove');
  } finally {
    messenger.setMockMethodCallHandler(picker, null);
  }
  await t.openScene('support-back');

  await t.openScene('settings-account');
  await capture('account', 'local');
  await t.openScene('sync-categories');
  await capture('sync-categories', 'choices');
  await t.openScene('sync-categories-cancel');
  await t.closeScene();

  await t.openScene('settings-areas');
  await capture('areas', 'settings');
  await t.openScene('manage-work');
  await capture('area-editor', 'settings');
  await t.openScene('area-icon');
  await capture('area-icon', 'settings');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('area-remove-work');
  await capture('area-delete', 'settings');
  await t.openScene('remove-cancel');
  await t.openScene('area-new');
  await capture('area-picker', 'settings');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('settings-trackers');
  await capture('trackers', 'settings');
  await t.openScene('tracker-cycle');
  await t.openScene('tracker-reminders');
  await Scrollable.ensureVisible(t.element(sceneKey('tracker-time')));
  await t.pumpAndSettle();
  await capture('trackers', 'reminders');
  await t.openScene('tracker-time');
  expect(find.byType(TimePickerDialog), findsOneWidget);
  await capture('tracker-time', 'dial');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('tab-3');
  await t.openScene('stats-goals');
  await capture('goals', 'settings');
  await t.openScene('goals-add');
  await capture('goal-editor', 'create');
  await t.openScene('goal-reminders');
  await t.openScene('goal-time');
  await capture('goal-time', 'choose');
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();

  await t.openScene('tab-4');
  await t.openScene('settings-journal');
  await capture('journal-prompt', 'settings');
  await t.openScene('journal-custom');
  await capture('journal-time', 'custom');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('settings-sounds');
  await capture('sounds', 'settings');
  await t.openScene('sound-group-task');
  await capture('sound-picker', 'task');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('settings-protection');
  await capture('protection', 'overview');
  await t.openScene('protection-create');
  await capture('protection', 'create');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('settings-sync');
  expect(find.byType(SyncStatusPage), findsOneWidget);
  await capture('sync-status', 'local');
  await t.closeScene();
  await t.openScene('settings-analytics');
  expect(sceneKey('analytics-enabled'), findsOneWidget);
  await capture('analytics', 'local');
  await t.closeScene();

  await t.openScene('settings-reminders');
  expect(sceneKey('reminder-add'), findsOneWidget);
  await capture('reminders', 'settings');
  await t.openScene('tab-4');
  expect(sceneKey('settings-account'), findsOneWidget);

  // Isolate sample history from the journal used by the other gallery scenes.
  final day = AuditFixture.day;
  final clock = ValueNotifier(day);
  addTearDown(clock.dispose);
  final samples = JournalStore.memory();
  addTearDown(samples.close);
  final start = DateTime(day.year, day.month, day.day - 4);
  String iso(DateTime value) => value.toIso8601String().split('T').first;
  samples
    ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
    ..saveDay(day, AuditFixture.entry, const {
      'sport': AreaEntry(scale: AreaScale.faces, walk: true, duration: 30),
    }, tracking: const TrackDay(count: 2, feeling: 3))
    ..putPeriod(Period(start: start, end: day));

  BuildContext settings() => t.element(find.byType(SettingsPage));
  final trackers = showTrackerSettings(settings(), samples, () {});
  await t.pumpAndSettle();
  await t.openScene('tracker-counter-history');
  await capture('counter-history', 'month');
  await t.openScene('counter-edit');
  await capture('counter-editor', 'existing');
  await t.closeScene();
  await t.openScene('counter-close');

  await t.openScene('tracker-cycle-history');
  await capture('cycle-history', 'month');
  await t.openScene('cycle-date-${iso(day)}');
  await capture('cycle-day', 'edit');
  await t.closeScene();
  await t.openScene('cycle-checkins');
  await capture('cycle-details', 'month');
  await t.closeScene();
  await t.openScene('period-edit-${iso(start)}');
  await capture('cycle-editor', 'existing');
  await t.openScene('period-start-date');
  await capture('cycle-date', 'start');
  await t.closeScene();
  await t.openScene('period-remove');
  await capture('cycle-delete', 'confirm');
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await trackers;

  final goalId = samples.saveWeeklyGoal(
    day,
    const GoalRule(name: 'Прогулянка', areaId: 'sport', minimum: 20, target: 3),
  );
  final goals = showGoals(settings(), samples, clock);
  await t.pumpAndSettle();
  await t.openScene('goal-current-$goalId');
  await capture('goal-details', 'week');
  await t.openScene('goal-edit');
  await t.openScene('day-goal-remove');
  await capture('goal-end', 'confirm');
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await goals;
  expect(sceneKey('settings-account'), findsOneWidget);
}
