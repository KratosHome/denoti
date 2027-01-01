import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> reveal(Finder item) async {
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    expect(item.hitTestable(), findsOneWidget);
  }

  Future<void> choose(String name) async {
    final item = _key(name);
    await reveal(item);
    await tap(item);
    await pumpAndSettle();
  }
}

void main() {
  final s = StringsUk();
  late JournalStore store;
  late DateTime today;
  late int syncs;

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    syncs = 0;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'sync') {
        syncs++;
        return 'ok';
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(alertsChannel, null));
  });

  Future<void> open(WidgetTester t, Size size, {double scale = 1}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    t.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets(
    'Close, undo and reopen preserve the draft, linked note and task',
    (t) async {
      final task = store.addPlan(
        PlanDraft(title: 'Запуск', areaId: 'work', start: today, minutes: 540),
      );
      store.saveNote(
        title: 'Ідея',
        body: '',
        links: NoteLinks(areas: ['work']),
      );
      await open(t, const Size(320, 568), scale: 1.5);
      final note = _key('area-work-note');
      await t.reveal(note);
      await t.enterText(note, 'Презентація на п’ятницю');
      await t.pumpAndSettle();
      final height = t.getSize(_key('card-work')).height;
      await t.choose('area-work-close');
      expect(store.isAreaClosed('work', today), isTrue);
      expect(note, findsNothing);
      expect(_key('area-task-$task'), findsNothing);
      expect(t.getSize(_key('card-work')).height, lessThan(height));
      expect(_key('area-sport-close'), findsOneWidget);
      expect(find.text(s.areaClosedToday), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(Dialog), findsNothing);
      await t.tap(find.text(s.areaUndo));
      await t.pumpAndSettle();
      expect(store.isAreaClosed('work', today), isFalse);
      expect(find.text('Презентація на п’ятницю'), findsOneWidget);
      await t.choose('area-work-close');
      await t.choose('area-work-reopen');
      expect(find.text('Презентація на п’ятницю'), findsOneWidget);
      expect(_key('area-task-$task'), findsOneWidget);
      expect(_key('area-notes-work'), findsNothing);
      expect(store.noteCountsByArea()['work'], 2);
      expect(store.notes(areaId: 'work').single.title, 'Ідея');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Checkbox and details are independent, including while editing',
    (t) async {
      await open(t, const Size(320, 568), scale: 1.5);
      final note = _key('area-work-note');
      final close = _key('area-work-close');
      final reopen = _key('area-work-reopen');
      expect(t.widget<Checkbox>(close).value, isFalse);
      expect(t.getSize(close).shortestSide, greaterThanOrEqualTo(48));
      await t.choose('area-work-close');
      expect(t.widget<Checkbox>(reopen).value, isTrue);
      expect(note, findsNothing);
      final revision = store.workRevision.value;
      await t.choose('area-work-details');
      expect(t.widget<Checkbox>(reopen).value, isTrue);
      await t.enterText(note, 'Підсумки зустрічі');
      await t.pumpAndSettle();
      await t.choose('area-work-details');
      expect(note, findsNothing);
      expect(store.isAreaClosed('work', today), isTrue);
      expect(store.workRevision.value, revision);
      await t.choose('area-work-details');
      expect(find.text('Підсумки зустрічі'), findsOneWidget);
      await t.choose('area-work-reopen');
      expect(store.isAreaClosed('work', today), isFalse);
      expect(t.widget<Checkbox>(close).value, isFalse);
      expect(find.text('Підсумки зустрічі'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'The selected day has its own checkbox and reacts to incoming changes',
    (t) async {
      await open(t, const Size(940, 650));
      expect(find.byTooltip(s.areaCloseToday), findsWidgets);
      store.setAreaClosed('sport', today, true, now: DateTime.now());
      await t.pumpAndSettle();
      expect(find.byTooltip(s.areaReopenToday), findsOneWidget);
      expect(_key('area-sport-reopen'), findsOneWidget);
      expect(_key('area-work-note'), findsOneWidget);
      await t.choose('area-sport-details');
      expect(_key('area-sport-note'), findsOneWidget);
      await t.choose('day-1');
      expect(_key('area-sport-close'), findsOneWidget);
      expect(_key('area-sport-note'), findsOneWidget);
      final yesterday = DateUtils.addDaysToDate(today, -1);
      await t.choose('area-sport-close');
      expect(store.isAreaClosed('sport', yesterday), isTrue);
      await t.choose('area-sport-details');
      await t.choose('day-0');
      expect(_key('area-sport-reopen'), findsOneWidget);
      expect(_key('area-sport-note'), findsNothing);
      store.setAreaClosed('sport', today, false, now: DateTime.now());
      await t.pumpAndSettle();
      expect(_key('area-sport-close'), findsOneWidget);
      expect(_key('area-sport-note'), findsOneWidget);
      await t.choose('day-1');
      expect(_key('area-sport-reopen'), findsOneWidget);
      await t.choose('area-sport-reopen');
      expect(store.isAreaClosed('sport', yesterday), isFalse);
      await t.choose('day-5');
      await t.choose('area-sport-close');
      expect(
        store.isAreaClosed('sport', DateUtils.addDaysToDate(today, -5)),
        isTrue,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('An old undo cannot reopen the wrong day after midnight', (
    t,
  ) async {
    JournalClock.debugNow = today;
    addTearDown(() => JournalClock.debugNow = null);
    await open(t, const Size(940, 650));
    await t.choose('area-work-close');
    JournalClock.debugNow = DateUtils.addDaysToDate(today, 1);
    await t.tap(find.text(s.areaUndo));
    await t.pumpAndSettle();
    expect(store.isAreaClosed('work', today), isTrue);
    expect(store.isAreaClosed('work', JournalClock.now()), isFalse);
  });

  testWidgets(
    'Closing pauses a timed area and syncs its cancelled notification',
    (t) async {
      final now = DateTime.now();
      final target = WorkTarget.area('work', today);
      store.startWorkTimer(
        target,
        now: now.subtract(const Duration(minutes: 1)),
        endsAt: now.add(const Duration(minutes: 10)),
        notify: true,
      );
      await open(t, const Size(390, 844));
      final initial = syncs;
      await t.choose('area-work-close');
      expect(syncs, greaterThan(initial));
      final timer = store.workTimer(target)!;
      expect(timer.notify, isFalse);
      expect(timer.runningAt(DateTime.now()), isFalse);
      expect(
        timer.elapsed(DateTime.now()),
        greaterThanOrEqualTo(const Duration(minutes: 1)),
      );
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.text(s.areaClosedToday), findsNothing);
      expect(_key('area-work-reopen'), findsOneWidget);
      await t.choose('area-work-details');
      expect(_key('work-toggle-${target.key}'), findsNothing);
      expect(_key('work-status-${target.key}'), findsOneWidget);
      expect(store.workTimer(target)!.runningAt(DateTime.now()), isFalse);
    },
  );
}
