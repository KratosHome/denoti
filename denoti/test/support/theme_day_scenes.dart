import 'package:denoti/data/journal_store.dart';
import 'package:denoti/ui/voice_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'theme_navigation.dart';

/// Mutates only the disposable day profile. Recording is completely mocked.
Future<void> captureDayScenes(
  WidgetTester t,
  JournalStore store,
  CaptureScene capture,
) async {
  final older = DateUtils.addDaysToDate(AuditFixture.day, -7);
  store.writeDraft(
    older,
    const DaySnapshot(
      entry: (mood: 4, note: 'Після прогулянки зайшли в книгарню.'),
      areas: {'sport': AreaEntry(scale: AreaScale.faces, duration: 35)},
    ),
  );

  // Saving the tracker settings reloads the dated entries and older drafts.
  await t.openScene('tab-4');
  await t.openScene('settings-trackers');
  await t.openScene('tracker-cycle');
  await t.openScene('tracker-save');
  await t.closeScene();
  await t.openScene('tab-0');
  await t.openScene('day-actions');
  await t.openScene('older-drafts');
  await capture('drafts', 'older');
  await t.openScene(('older-draft', older));
  await capture('draft', 'read-only');
  await t.closeScene();
  await t.closeScene();

  await t.openScene('cycle-start');
  expect(sceneKey('cycle-confirm'), findsOneWidget);
  await capture('cycle-change', 'start');
  await t.closeScene();

  await t.openScene('area-work-edit');
  await t.openScene('remove-field-focus');
  expect(sceneKey('confirm-remove-field'), findsOneWidget);
  await capture('area-field-delete', 'confirm');
  await t.closeScene();
  await t.closeScene();

  final messenger = t.binding.defaultBinaryMessenger;
  var status = 'idle';
  messenger.setMockMethodCallHandler(voiceChannel, (call) async {
    switch (call.method) {
      case 'start':
        status = 'recording';
      case 'pause':
        status = 'paused';
      case 'cancel':
        status = 'idle';
      case 'status':
        return {
          'state': status,
          'durationMs': 3800,
          'positionMs': 3800,
          'level': .5,
        };
      default:
        throw UnsupportedError(call.method);
    }
    return null;
  });
  try {
    await t.openScene('day-voice');
    await t.tap(sceneKey('voice-start'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    await t.openScene('voice-pause');
    await t.openScene('voice-close');
    expect(sceneKey('voice-discard'), findsOneWidget);
    await capture('voice-discard', 'unsaved');
    await t.openScene('voice-discard');
  } finally {
    messenger.setMockMethodCallHandler(voiceChannel, null);
  }

  await t.openScene('day-ink');
  await t.drag(sceneKey('ink-canvas'), const Offset(74, -35));
  await t.pumpAndSettle();
  await t.openScene('ink-close');
  expect(sceneKey('ink-discard'), findsOneWidget);
  await capture('ink-discard', 'unsaved');
  await t.closeScene();
  await t.openScene('ink-attach');
  final attached = sceneKey('day-attachment-ink');
  expect(attached, findsOneWidget);
  await Scrollable.ensureVisible(t.element(attached), alignment: .5);
  await t.pumpAndSettle();
  await capture('day-media', 'drawing');
  await t.openScene('remove-ink');
  expect(sceneKey('media-remove-confirm'), findsOneWidget);
  await capture('media-remove', 'drawing');
  await t.closeScene();
}
