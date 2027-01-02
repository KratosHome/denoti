import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

void main() {
  testWidgets(
    'An offline day draft stays local across restart and syncs only after correction',
    (t) async {
      final root = Directory.systemTemp.createTempSync('denoti-offline-draft-');
      addTearDown(() => root.deleteSync(recursive: true));
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      JournalTestClient open(String id, String peer) =>
          JournalTestClient(id, peer, directory: Directory('${root.path}/$id'));
      var author = open(a, b);
      final peer = open(b, a);
      final day = DateUtils.dateOnly(DateTime.now());
      const original = 'До прогулянки';
      const updated = 'Після прогулянки';
      const sport = AreaEntry(scale: AreaScale.faces, duration: 30);
      author.store
        ..markStarted()
        ..setLanguage('uk')
        ..saveDay(day, (mood: 3, note: original), {'sport': sport});
      await author.sync.enable();
      await peer.sync.enable();

      void saved(JournalTestClient client, String text, int minutes) {
        expect(client.store.readBetween(day, day)[day], (mood: 3, note: text));
        expect(client.store.readAreasBetween(day, day)[day], {
          'sport': sport.copyWith(duration: minutes),
        });
        expect(client.store.noteSources(day: day).single.body, text);
        expect(client.sync.conflicts, isEmpty);
      }

      await author.send(peer, confirm: true);
      await peer.send(author, confirm: true);
      saved(peer, original, 30);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(1080, 740);
      addTearDown(t.view.reset);
      Future<void> showDay() async {
        await t.pumpWidget(Denoti(store: author.store));
        await t.pumpAndSettle();
      }

      final duration = find.byKey(const ValueKey('area-sport-duration'));
      final note = find.byKey(const ValueKey('day-note'));
      Future<void> edit(Finder field, String value) async {
        await Scrollable.ensureVisible(t.element(field), alignment: .5);
        await t.pumpAndSettle();
        await t.enterText(field, value);
        await t.pumpAndSettle();
      }

      String input(Finder field) => t
          .widget<EditableText>(
            find.descendant(of: field, matching: find.byType(EditableText)),
          )
          .controller
          .text;

      await showDay();
      expect(input(duration), '30');
      await edit(duration, '1441');
      await edit(note, updated);
      expect(author.store.readDraft(day)?.entry.note, updated);
      await t.pumpWidget(const SizedBox.shrink());
      author.close();
      author = open(a, b);
      await showDay();
      expect(input(duration), '1441');
      expect(input(note), updated);
      await author.sync.prepare();
      expect(
        author.records.where((r) => r.kind == 'day' || r.kind == 'areaEntry'),
        isEmpty,
      );
      await author.send(peer, confirm: true);
      await peer.send(author, confirm: true);
      saved(author, original, 30);
      saved(peer, original, 30);
      expect(peer.store.readDraft(day), isNull);

      await edit(duration, '35');
      await author.send(peer, confirm: true);
      await peer.send(author, confirm: true);
      for (final client in [author, peer]) {
        saved(client, updated, 35);
        expect(client.store.readDraft(day), isNull);
      }
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );
}
