import 'dart:convert';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../audit_fixture.dart';
import 'theme_navigation.dart';

/// Start on My Day with a fresh AuditFixture. All file access is mocked.
Future<void> captureNoteScenes(
  WidgetTester t,
  JournalStore store,
  CaptureScene capture,
) async {
  final day = AuditFixture.day;
  final date = day.toIso8601String().split('T').first;

  await t.openScene('day-notes-$date');
  await capture('linked-notes', 'day');
  await t.openScene('note-source-day:$date');
  await capture('note-source', 'day');
  await t.closeScene();
  await t.openScene('day-notes-existing');
  await capture('note-existing', 'empty');
  await t.openScene('day-notes-back');
  await t.openScene('note-menu-1');
  await t.openScene('note-unlink');
  expect(sceneKey('day-notes-unlink-confirm'), findsOneWidget);
  await capture('note-detach', 'confirm');
  await t.closeScene();
  await t.openScene('day-notes-back');

  final folder = store.createNoteFolder('Прогулянки', color: 2);
  store.createNoteFolder('Ідеї на вихідні', color: 1);
  await t.openScene('tab-2');
  await t.openScene('notes-tab-folders');
  await capture('notes', 'folders');
  await t.openScene('folder-create');
  await capture('folder-editor', 'new');
  await t.closeScene();
  await t.openScene('folder-menu-$folder');
  await capture('folder-menu', 'actions');
  await t.openScene('folder-rename-action');
  await capture('folder-editor', 'edit');
  await t.closeScene();
  await t.openScene('folder-menu-$folder');
  await t.openScene('folder-delete-action');
  await capture('folder-delete', 'confirm');
  await t.closeScene();
  await t.openScene('notes-tab-day');
  expect(sceneKey('note-source-day:$date'), findsOneWidget);
  await capture('notes', 'day');
  await t.openScene('notes-area-filter');
  await capture('note-day-filter', 'areas');
  await t.closeScene();
  await t.openScene('notes-pick-date');
  await capture('note-calendar', 'month');
  await t.openScene('notes-calendar-year');
  await capture('note-calendar', 'year');
  await t.closeScene();
  final separateArchive = sceneKey('notes-by-date').evaluate().isNotEmpty;
  if (separateArchive) await t.openScene('notes-by-date');
  expect(sceneKey('notes-archive-calendar'), findsOneWidget);
  await capture('note-archive', 'dates');
  if (separateArchive) await t.openScene('folder-back');
  await t.openScene('notes-tab-all');
  await capture('notes', 'all');
  await t.openScene('notes-sort');
  await capture('notes-sort', 'modes');
  await t.closeScene();
  await t.openScene('note-menu-1');
  await t.openScene('note-move');
  await capture('folder-destination', 'move');
  await t.closeScene();
  await t.openScene('note-menu-1');
  await t.openScene('note-delete');
  expect(sceneKey('note-delete-confirm'), findsOneWidget);
  await capture('note-delete', 'confirm');
  await t.closeScene();
  await t.openScene('notes-calendar');
  await capture('note-date', 'calendar');
  await t.closeScene();
  await t.openScene('notes-areas');
  await capture('note-area', 'filter');
  await t.closeScene();
  await t.openScene('notes-tasks');
  await capture('note-task', 'choose');
  await t.openScene('note-link-task-date');
  await capture('note-link-date', 'calendar');
  await t.closeScene();
  await t.openScene('note-link-task-1');
  await t.openScene('task-notes-date');
  await capture('task-note-date', 'occurrence');
  await t.closeScene();
  await t.openScene('task-notes-back');

  await t.openScene('note-open-1');
  await t.openScene('note-edit');
  await t.tap(find.byKey(ValueKey(('note-day', day))));
  await t.pumpAndSettle();
  await t.openScene('note-unlink');
  expect(sceneKey('note-unlink-confirm'), findsOneWidget);
  await capture('note-unlink', 'confirm');
  await t.closeScene();
  await t.closeScene();
  await t.openScene('note-back');

  const markdown = MethodChannel('app.denoti.journal/markdown');
  final messenger = t.binding.defaultBinaryMessenger;
  var invalidFile = false;
  messenger.setMockMethodCallHandler(markdown, (call) async {
    if (call.method == 'save') return (call.arguments as Map)['name'];
    expect(call.method, 'pick');
    if (invalidFile) throw PlatformException(code: 'unsupported');
    return {
      'name': 'Прогулянка.md',
      'bytes': utf8.encode(
        '# Маршрут\n\nПройти вздовж **озера**.\n\n- [x] Карта\n- [ ] Вода',
      ),
    };
  });
  addTearDown(() => messenger.setMockMethodCallHandler(markdown, null));
  await t.openScene('notes-import');
  expect(sceneKey('note-import-confirm'), findsOneWidget);
  await capture('note-import', 'preview');
  await t.openScene('note-file-cancel');
  invalidFile = true;
  await t.openScene('notes-import');
  expect(sceneKey('note-file-repick'), findsOneWidget);
  await capture('note-file-error', 'invalid');
  await t.openScene('note-file-cancel');
  await t.openScene('note-menu-1');
  await t.openScene('note-export');
  expect(sceneKey('note-export-name'), findsOneWidget);
  await capture('note-export', 'filename');
  await t.openScene('note-export-save');
  expect(sceneKey('note-file-back'), findsOneWidget);
  await capture('note-export', 'success');
  await t.openScene('note-file-back');

  const distance = AreaField(
    id: 'distance',
    name: 'Відстань',
    kind: AreaFieldKind.number,
    unit: 'км',
  );
  const done = AreaField(
    id: 'done',
    name: 'Маршрут завершено',
    kind: AreaFieldKind.yesNo,
  );
  store
    ..putArea(
      const Area(
        id: 'work',
        name: AuditFixture.areaName,
        scale: AreaScale.points,
        fields: [distance, done],
      ),
    )
    ..saveDay(day, AuditFixture.entry, const {
      'work': AreaEntry(
        scale: AreaScale.points,
        rating: 4,
        answers: [
          AreaAnswer(field: distance, value: '3.5'),
          AreaAnswer(field: done, value: 'yes'),
        ],
      ),
    });
  await t.openScene('tab-3');
  await t.openScene('stats-overview');
  expect(sceneKey('stats-day-$date'), findsOneWidget);
  await capture('stats-week', 'overview');
  await t.openScene('weekly-area-work');
  await Scrollable.ensureVisible(
    t.element(sceneKey('stats-fields')),
    alignment: .5,
  );
  await t.pumpAndSettle();
  await capture('stats-fields', 'answers');
  await t.closeScene();
  await t.openScene('stats-calendar');
  await t.openScene('calendar-pick-date');
  await capture('stats-date', 'calendar');
  await t.closeScene();
}
