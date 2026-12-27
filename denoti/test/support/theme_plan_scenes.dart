import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'theme_navigation.dart';

/// Exercises confirmation dialogs on a disposable, isolated audit journal.
Future<void> capturePlanScenes(
  WidgetTester t,
  JournalStore store,
  CaptureScene capture,
) async {
  final day = AuditFixture.day;
  final timer = WorkTarget.plan(1, day);
  final subtask = store.addSubtask(
    1,
    day,
    title: 'Обрати маршрут',
    details: 'Пройти стежкою навколо озера',
  );
  store.addSubtask(
    1,
    day.add(const Duration(days: 1)),
    title: 'Перевірити прогноз погоди',
  );
  final reminder = store.addReminder(
    ReminderDraft(
      title: 'Випити води',
      start: day,
      times: [630, 870],
      rule: Recurrence(unit: RepeatUnit.day),
    ),
  );
  final alarm = store.addAlarm(
    AlarmDraft(
      title: 'Ранкова руханка',
      start: day,
      minutes: 420,
      rule: Recurrence(unit: RepeatUnit.day),
    ),
  );
  const sound = 'custom_12345678-1234-1234-1234-123456789abc.wav';
  store.addSound(sound, 'Звуки ранкового лісу');
  store.startWorkTimer(timer, now: day.add(const Duration(hours: 9)));
  store.pauseWorkTimer(
    timer,
    now: day.add(const Duration(hours: 9, minutes: 15)),
  );

  await t.openScene('tab-1');
  await t.openScene('subtask-open-$subtask');
  await capture('subtask', 'edit');
  await t.closeScene();
  await t.openScene('plan-toggle-1');
  await capture('subtask-confirm', 'complete');
  await t.closeScene();
  await t.openScene('work-timer-${timer.key}');
  await t.openScene('work-reset');
  await capture('timer-reset', 'paused');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('plan-open-1');
  await t.openScene('plan-action-remove');
  await t.openScene('plan-scope-one');
  await capture('plan-delete', 'one');
  await t.closeScene();
  await t.openScene('plan-open-1');
  await t.openScene('plan-action-edit');
  await t.openScene('plan-scope-future');
  await t.openScene('plan-date');
  await capture('schedule', 'recurring');
  await t.openScene('repeat-date-start');
  await capture('schedule-input', 'start');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('plan-once');
  await t.openScene('plan-save');
  await capture('plan-save', 'subtasks');
  await t.openScene('work-schedule-cancel');
  await t.openScene('plan-back');
  await t.openScene('plan-open-1');
  await t.openScene('plan-action-edit');
  await t.openScene('plan-scope-one');
  await t.openScene('plan-notification');
  await t.openScene('plan-notify-30');
  await capture('plan-alert', 'early');
  await t.openScene('plan-notify-apply');
  await t.openScene('plan-save');
  await capture('plan-alert-missed', 'past');
  await t.openScene('plan-notify-past-cancel');
  await t.openScene('plan-back');
  await t.openScene('plan-add');
  await t.openScene('plan-repeat-row');
  await t.openScene('repeat-custom');
  await t.openScene('repeat-unit-month');
  await t.openScene('repeat-by-weekday');
  await t.openScene('repeat-ordinal--1');
  await capture('repeat-ordinal', 'last');
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await t.openScene('plan-back');

  await t.openScene('plans-reminders');
  await t.openScene('reminder-open-$reminder');
  await capture('reminder-details', 'daily');
  await t.openScene('reminder-delete');
  await capture('reminder-delete', 'daily');
  await t.closeScene();
  await t.openScene('reminder-edit');
  await t.openScene('reminder-times');
  await t.openScene('reminder-hour-input');
  await capture('reminder-time', 'input');
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();
  await t.closeScene();

  await t.openScene('plans-alarms');
  await t.openScene('alarm-open-$alarm');
  await t.openScene('alarm-hour');
  await capture('repeat-time', 'input');
  await t.closeScene();
  await t.openScene('alarm-delete');
  await capture('alarm-delete', 'daily');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('tab-4');
  await t.openScene('settings-sounds');
  if (sceneKey('sound-delete-$sound').evaluate().isEmpty) {
    await t.scrollUntilVisible(
      sceneKey('sound-delete-$sound'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await t.pumpAndSettle();
  }
  await t.openScene('sound-delete-$sound');
  await capture('sound-delete', 'custom');
  await t.closeScene();
  await t.closeScene();

  // This fixture has no account. Open the same plans screen with an offline
  // peer to exercise device selection without pairing or scheduling alarms.
  const peer = '11111111-1111-4111-8111-111111111111';
  final sync = store.openSync(
    profileId: '22222222-2222-4222-8222-222222222222',
    deviceId: '33333333-3333-4333-8333-333333333333',
    peers: () => [peer],
    supportsAlarms: (_) => true,
    seal: (_, _, _) => throw StateError('Offline fixture'),
  );
  try {
    final navigator = Navigator.of(t.element(sceneKey('tab-4')));
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => Scaffold(
            body: PlansPage(
              store: store,
              today: day,
              active: true,
              areaRevision: 0,
              alarmSync: sync,
              alarmPeers: const {peer: 'MacBook Pro · 111111'},
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.openScene('plans-alarms');
    await t.openScene('alarm-add');
    await t.openScene('alarm-device');
    await capture('alarm-device', 'peer');
    await t.closeScene();
    await t.closeScene();
    await t.closeScene();
  } finally {
    sync.close();
  }
}
