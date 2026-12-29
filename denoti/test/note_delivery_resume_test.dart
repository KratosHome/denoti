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

// Only the shell's resume hook can deliver changes to the in-memory peer.
class _PairedAccount extends AccountSession {
  _PairedAccount(this.local, this.peer) : super(null);

  final JournalTestClient local, peer;
  late Future<void> delivery;

  @override
  void resume(JournalStore store) {
    super.resume(store);
    delivery = local.send(peer);
  }
}

void main() {
  testWidgets(
    'Done delivers both new and edited notes without leaving the reader',
    (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(940, 650);
      addTearDown(t.view.reset);
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final local = JournalTestClient(a, b), peer = JournalTestClient(b, a);
      local.store.markStarted();
      await local.sync.enable();
      await peer.sync.enable();
      final account = _PairedAccount(local, peer);
      final protection = ProtectionController(local.store, protectionChannel)
        ..hasOpened = true
        ..loading = false
        ..locked = false;
      addTearDown(protection.dispose);
      await t.pumpWidget(
        ProtectionScope(
          notifier: protection,
          child: MaterialApp(
            localizationsDelegates: Strings.localizationsDelegates,
            supportedLocales: Strings.supportedLocales,
            home: JournalShell(
              store: local.store,
              createAccount: () => account,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await account.delivery;

      Finder key(String name) => find.byKey(ValueKey(name));
      Future<void> tap(String name) async {
        await t.tap(key(name));
        await t.pumpAndSettle();
      }

      Future<void> done(String body) async {
        await tap('note-done');
        expect(key('note-edit'), findsOneWidget);
        expect(account.deliveryPaused, isFalse);
        await account.delivery;
        expect(peer.store.notes().single.body, body);
      }

      await tap('tab-2');
      await tap('note-create');
      await t.enterText(key('note-body'), 'First');
      await t.pump(const Duration(milliseconds: 420));
      expect(local.store.notes().single.body, 'First');
      expect(account.deliveryPaused, isTrue);
      expect(peer.store.notes(), isEmpty);
      await done('First');
      final id = peer.store.notes().single.id;

      peer.store.saveNote(
        id: id,
        title: 'Peer title',
        body: 'From peer',
        links: const NoteLinks(),
      );
      await peer.send(local);
      account.onIncoming!();
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      expect(find.text('From peer'), findsOneWidget);
      expect(account.deliveryPaused, isFalse);

      await tap('note-edit');
      expect(account.deliveryPaused, isTrue);
      expect(
        t.widget<TextField>(key('note-body')).controller!.text,
        'From peer',
      );
      await t.enterText(key('note-body'), 'Second');
      await done('Second');
      expect(peer.store.notes().single.id, id);
      expect(peer.store.notes().single.title, 'Peer title');
      expect(peer.sync.conflicts, isEmpty);
      expect(local.sync.conflicts, isEmpty);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );
}
