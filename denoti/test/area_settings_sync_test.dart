import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final item = _key(id);
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    await tap(item);
    await pumpAndSettle();
  }
}

void main() {
  const custom = Area(id: 'extra42', name: 'тест', scale: AreaScale.faces);
  late JournalTestClient local, remote;

  Future<String> open(WidgetTester t, Size size) async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    local = JournalTestClient(a, b);
    remote = JournalTestClient(b, a);
    local.store
      ..markStarted()
      ..setLanguage('uk');
    remote.store.putArea(custom);
    await remote.sync.enable();
    await local.sync.enable();
    await remote.send(local);
    final id = local.store
        .listAreas()
        .singleWhere((a) => a.name == custom.name)
        .id;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti(store: local.store));
    await t.pumpAndSettle();
    await t.choose('tab-4');
    final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
    final incoming = account.onIncoming!;
    local.sync.incomingRevision.addListener(incoming);
    addTearDown(() => local.sync.incomingRevision.removeListener(incoming));
    await t.choose('tab-0');
    expect(_key('card-$id'), findsOneWidget);
    return id;
  }

  Future<void> receive(WidgetTester t) async {
    expect(syncEditors(local.store).value, 0);
    await remote.send(local);
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
  }

  testWidgets(
    'The open manager follows a custom area removal and restoration',
    (t) async {
      final id = await open(t, const Size(980, 780));
      await t.choose('manage-areas');
      expect(_key('manage-$id'), findsOneWidget);
      remote.store.removeArea(custom.id);
      await receive(t);
      expect(local.store.listAreas().any((a) => a.id == id), isFalse);
      expect(_key('card-$id'), findsNothing);
      expect(_key('manage-$id'), findsNothing);
      remote.store.restoreArea(custom.id);
      await receive(t);
      expect(_key('manage-$id'), findsOneWidget);
      await t.choose('area-done');
      expect(_key('card-$id'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('An open picker follows both custom and built-in area changes', (
    t,
  ) async {
    final id = await open(t, const Size(390, 844));
    await t.choose('add-area');
    bool sleepAvailable() => t.widget<ListTile>(_key('template-sleep')).enabled;
    expect(sleepAvailable(), isTrue);
    expect(_key('template-$id'), findsNothing);
    remote.store
      ..removeArea(custom.id)
      ..restoreArea('sleep');
    await receive(t);
    expect(_key('template-$id'), findsOneWidget);
    expect(sleepAvailable(), isFalse);
    remote.store
      ..restoreArea(custom.id)
      ..removeArea('sleep');
    await receive(t);
    expect(_key('template-$id'), findsNothing);
    expect(sleepAvailable(), isTrue);
    await t.choose('template-sleep');
    expect(_key('card-sleep'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('A stale confirmation cannot remove a renamed area', (t) async {
    final id = await open(t, const Size(980, 780));
    await t.choose('manage-areas');
    await t.choose('area-remove-$id');
    remote.store.putArea(custom.copyWith(name: 'Читання'));
    await remote.send(local);
    // Confirm before the batched notification refreshes the sheet.
    await t.tap(_key('remove-confirm'));
    await t.pumpAndSettle();
    expect(
      local.store.listAreas().singleWhere((a) => a.id == id).name,
      'Читання',
    );
    expect(_key('manage-$id'), findsOneWidget);
  });

  testWidgets('Only a change to the target invalidates removal', (t) async {
    final id = await open(t, const Size(390, 844));
    await t.choose('manage-areas');
    await t.choose('area-remove-$id');
    remote.store.restoreArea('sleep');
    await receive(t);
    expect(_key('remove-confirm'), findsOneWidget);
    remote.store.removeArea(custom.id);
    await receive(t);
    expect(_key('remove-confirm'), findsNothing);
    await t.choose('remove-cancel');
    expect(_key('manage-$id'), findsNothing);
    expect(_key('area-done'), findsOneWidget);
  });
}
