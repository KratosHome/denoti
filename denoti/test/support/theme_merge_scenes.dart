import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_navigation.dart';

Future<void> captureNoteResolution(
  WidgetTester t,
  Future<void> Function(Widget) show,
  CaptureScene capture,
) async {
  const first = '11111111-1111-4111-8111-111111111111';
  const second = '22222222-2222-4222-8222-222222222222';
  const note = '33333333-3333-4333-8333-333333333333';
  final store = JournalStore.memory();
  final sync = store.openSync(
    profileId: '44444444-4444-4444-8444-444444444444',
    deviceId: '55555555-5555-4555-8555-555555555555',
    peers: () => [first, second],
    seal: (_, _, _) async => Uint8List(40),
  );
  addTearDown(() {
    sync.close();
    store.close();
  });
  await sync.enable();
  final record = JournalRecord(note, 'note', {}).edit(first, {
    'title': 'Плани на вихідні',
    'pinned': '1',
    'days': '["2026-12-26"]',
    'areas': '[]',
    'tasks': '[]',
  });
  // Fixed revision IDs keep the two versions in the same order in every shot.
  record.heads['body'] = [
    FieldRevision('aaaaaaaa-1111-4111-8111-111111111111', first, {
      first: 1,
    }, 'Ранкова прогулянка біля озера'),
    FieldRevision('bbbbbbbb-2222-4222-8222-222222222222', second, {
      second: 1,
    }, 'Зустріч із друзями в парку'),
  ];
  expect(await sync.receive(first, SyncChange.uuid(), record.bytes()), isTrue);
  await show(
    Scaffold(
      body: SafeArea(
        child: SyncConflictSection(
          sync: sync,
          deviceNames: const {first: 'iPhone', second: 'MacBook'},
          onChanged: () {},
        ),
      ),
    ),
  );
  await t.openScene('sync-conflicts');
  await t.openScene('sync-merge-$note-body');
  expect(sceneKey('sync-merge-text'), findsOneWidget);
  await capture('sync-note-resolution', 'merge');
  await t.closeScene();
  await t.openScene('sync-both-$note-body');
  expect(sceneKey('sync-confirm'), findsOneWidget);
  await capture('sync-note-resolution', 'keep-both');
  await t.closeScene();
}
