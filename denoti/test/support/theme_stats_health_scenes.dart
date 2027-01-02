import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_navigation.dart';

const healthSceneIds = {
  'health-preview',
  'health-date',
  'health-options',
  'health-auto-remove',
  'health-clear',
};

Future<void> captureStatsHealthScenes(
  WidgetTester t,
  JournalStore store,
  CaptureScene capture,
) async {
  await t.openScene('tab-3');
  await t.openScene('stats-overview');
  await t.openScene('stats-period');
  await t.openScene('stats-period-day');
  await capture('stats-single-day', 'choose');
  await t.closeScene();
  await t.openScene('stats-period-custom');
  await capture('stats-range', 'choose');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('stats-ai');
  await t.openScene('ai-templates');
  await capture('stats-ai-question', 'templates');
  await t.closeScene();

  if (defaultTargetPlatform != TargetPlatform.iOS) return;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
    if (call.method == 'requestedTypes') return <String>[];
    expect(call.method, 'isAvailable');
    return true;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
  );
  await t.openScene('tab-4');
  await t.openScene('settings-health');
  await t.openScene('health-manual');
  await t.openScene('health-date');
  await capture('health-date', 'choose');
  await t.closeScene();
  await t.tap(find.byType(PopupMenuButton<HealthType>));
  await t.pumpAndSettle();
  await capture('health-options', 'categories');
  final s = Strings.of(t.element(sceneKey('health-date')));
  await t.tap(find.text(s.healthClearSleep));
  await t.pumpAndSettle();
  expect(sceneKey('health-clear-confirm'), findsOneWidget);
  await capture('health-clear', 'sleep');
  await t.closeScene();
  await t.openScene('health-workouts');
  await capture('health-preview', 'workouts');
  await t.closeScene();

  // Seed a connected category without requesting access or starting an import.
  store.setHealthImportSettings('local', sleep: false, workouts: true);
  await t.openScene('settings-health');
  await t.openScene('health-workouts');
  await t.openScene('health-connect');
  expect(sceneKey('health-auto-confirm'), findsOneWidget);
  await capture('health-auto-remove', 'workouts');
  await t.closeScene();
}
