import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

enum _Edit { differentFields, sameText, differentTexts }

void main() {
  for (final edit in _Edit.values) {
    testWidgets(
      'Two open note editors preserve concurrent changes: ${edit.name}',
      (t) async {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        final size = defaultTargetPlatform == TargetPlatform.iOS
            ? const Size(390, 844)
            : const Size(940, 650);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(size.width * 2, size.height);
        addTearDown(t.view.reset);
        final a = SyncChange.uuid(), b = SyncChange.uuid();
        final local = JournalTestClient(a, b), peer = JournalTestClient(b, a);
        final clients = [local, peer];
        final accounts = {for (final c in clients) c: AccountSession(null)};
        final links = NoteLinks(days: [DateTime(2027, 1, 2)]);
        for (final client in clients) {
          client.store.markStarted();
          await client.sync.enable();
        }
        local.store.saveNote(title: 'A', body: 'Original', links: links);
        await local.send(peer);

        Widget journal(JournalTestClient client) {
          final protection =
              ProtectionController(client.store, protectionChannel)
                ..hasOpened = true
                ..loading = false
                ..locked = false;
          addTearDown(protection.dispose);
          return Expanded(
            child: ProtectionScope(
              key: ObjectKey(client),
              notifier: protection,
              child: MaterialApp(
                localizationsDelegates: Strings.localizationsDelegates,
                supportedLocales: Strings.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(size: size),
                  child: child!,
                ),
                home: JournalShell(
                  store: client.store,
                  createAccount: () => accounts[client]!,
                ),
              ),
            ),
          );
        }

        Finder key(JournalTestClient client, String name) => find.descendant(
          of: find.byKey(ObjectKey(client)),
          matching: find.byKey(ValueKey(name)),
        );
        Future<void> tap(JournalTestClient client, String name) async {
          await t.tap(key(client, name));
          await t.pumpAndSettle();
        }

        await t.pumpWidget(
          Row(
            textDirection: TextDirection.ltr,
            children: clients.map(journal).toList(),
          ),
        );
        await t.pumpAndSettle();
        for (final client in clients) {
          await tap(client, 'tab-2');
          await tap(client, 'notes-tab-all');
          await tap(client, 'note-open-${client.store.notes().single.id}');
          expect(accounts[client]!.deliveryPaused, isFalse);
          await tap(client, 'note-edit');
          expect(accounts[client]!.deliveryPaused, isTrue);
        }

        final titleEdit = edit == _Edit.differentFields;
        final field = key(local, titleEdit ? 'note-title' : 'note-body');
        final text = titleEdit ? 'New title' : 'Local text';
        final remote = edit == _Edit.sameText ? text : 'Peer text';
        await t.enterText(key(peer, 'note-body'), remote);
        await t.enterText(field, text);
        await t.tap(key(peer, 'note-done'));
        await t.pump();
        expect(accounts[peer]!.deliveryPaused, isFalse);
        await peer.sync.prepare();
        expect(peer.records.single.values()['body'], remote);

        // The incoming packet is ready before the local 400 ms autosave.
        // JournalShell keeps delivery paused until the editor flushes.
        expect(accounts[local]!.deliveryPaused, isTrue);
        expect(local.store.notes().single.body, 'Original');
        expect(local.store.notes().single.title, 'A');
        expect(t.widget<TextField>(field).controller!.text, text);
        await tap(local, 'note-done');
        expect(accounts[local]!.deliveryPaused, isFalse);
        await peer.send(local);
        await local.send(peer);
        for (final account in accounts.values) {
          account.onIncoming!();
        }
        await t.pump(const Duration(milliseconds: 150));
        await t.pumpAndSettle();

        for (final client in clients) {
          expect(key(client, 'note-edit'), findsOneWidget);
          final note = client.store.notes().single;
          expect(note.links, links);
          expect(note.title, titleEdit ? text : 'A');
          if (edit == _Edit.differentTexts) {
            final conflict = client.sync.conflicts.single;
            expect((conflict.kind, conflict.field), ('note', 'body'));
            expect(
              conflict.variants.map((v) => v.value),
              unorderedEquals([text, remote]),
            );
          } else {
            expect(client.sync.conflicts, isEmpty);
            expect(note.body, remote);
            expect(
              find.descendant(
                of: find.byKey(ObjectKey(client)),
                matching: find.text(remote),
              ),
              findsOneWidget,
            );
          }
        }
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }
}
