import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> openEditor(JournalStore store) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('area-work-expand');
  }

  Future<void> choose(String id) async {
    await Scrollable.ensureVisible(element(_key(id)), alignment: .5);
    await pumpAndSettle();
    await tap(_key(id));
    await pumpAndSettle();
  }

  Future<void> background() async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await pumpAndSettle();
  }
}

void main() {
  final today = DateUtils.dateOnly(DateTime.now());
  const first = AreaEntry(scale: AreaScale.points, note: 'До відкриття');
  const changed = 'Після редагування';
  late Directory dir;
  late JournalStore store;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_sheet_');
    addTearDown(() => dir.deleteSync(recursive: true));
    store = JournalStore.open(dir)
      ..markStarted()
      ..setLanguage('uk')
      ..saveDay(today, (mood: 2, note: 'День'), {'work': first});
    addTearDown(() => store.close());
  });
  testWidgets(
    'Backgrounding a sheet keeps a recovery draft across process death',
    (t) async {
      await t.openEditor(store);
      await t.enterText(_key('area-work-full-note'), changed);
      expect(store.readDraft(today), isNull);
      await t.background();
      expect(store.readDraft(today)?.areas['work']?.note, changed);
      expect(store.readAreasBetween(today, today)[today]?['work'], first);
      await t.pumpWidget(const SizedBox.shrink());
      store.close();
      store = JournalStore.open(dir);
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      expect(find.text(changed), findsOneWidget);
      await t.enterText(_key('area-work-note'), '$changed!');
      expect(store.readDraft(today), isNull);
      expect(store.noteSources(areaId: 'work').single.body, '$changed!');
    },
  );

  testWidgets('Cancel after background restores an existing invalid draft', (
    t,
  ) async {
    const draft = DaySnapshot(
      entry: (mood: 2, note: 'Залишити'),
      areas: {
        'work': first,
        'sport': AreaEntry(scale: AreaScale.faces, duration: 1441),
      },
    );
    store.writeDraft(today, draft);
    await t.openEditor(store);
    await t.enterText(_key('area-work-full-note'), changed);
    await t.background();
    expect(store.readDraft(today)?.areas['work']?.note, changed);
    await t.choose('area-work-cancel');
    expect(store.readDraft(today)?.sameAs(draft), isTrue);
    expect(store.readAreasBetween(today, today)[today]?['work'], first);
    expect(find.text(changed), findsNothing);
    expect(syncEditors(store).value, 0);
  });

  testWidgets(
    'Apply after background commits once and ends the editing session',
    (t) async {
      await t.openEditor(store);
      expect(syncEditors(store).value, 1);
      await t.enterText(_key('area-work-full-note'), changed);
      await t.background();
      await t.choose('area-work-apply');
      expect(store.readDraft(today), isNull);
      expect(store.noteSources(areaId: 'work').single.body, changed);
      expect(syncEditors(store).value, 0);
      expect(store.notes(), isEmpty);
    },
  );
}
