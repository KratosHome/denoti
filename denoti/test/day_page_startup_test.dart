import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/notes_page.dart' show DayNotesButton;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show sqlite3;

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  Future<void> start(WidgetTester t, Size size) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti.launch(store: store));
    await t.pumpAndSettle();
    await t.tap(find.text('Почати'));
    await t.pump();
  }

  testWidgets(
    'The first day frame includes every visible card and retains the editor',
    (t) async {
      final wide = defaultTargetPlatform == TargetPlatform.macOS;
      final size = wide ? const Size(940, 650) : const Size(402, 874);
      await start(t, size);
      final note = find.descendant(
        of: _key('day-note'),
        matching: find.byType(EditableText),
      );
      final editor = t.state<EditableTextState>(note);
      final scroll = t.widget<DayPage>(find.byType(DayPage)).scrollController!;
      final first = t.getRect(_key('card-work'));
      expect(first.top, lessThan(size.height));
      final sport = _key('card-sport');
      expect(sport, wide ? findsOneWidget : findsNothing);
      expect(_key('card-love'), findsNothing);

      editor.widget.focusNode.requestFocus();
      await t.pump();
      expect(t.state(note), same(editor));
      expect(t.getRect(_key('card-work')), first);
      expect(scroll.offset, 0);
      expect(editor.widget.focusNode.hasFocus, isTrue);
      expect(t.getRect(sport).top < size.height, wide);
      final last = _key('card-love');
      expect(t.getRect(last).top, greaterThanOrEqualTo(size.height));
      await Scrollable.ensureVisible(t.element(last), alignment: .5);
      await t.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(t.state(note), same(editor));
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets('A collapsed first area leaves space for the next card', (
    t,
  ) async {
    final now = DateTime.now();
    store.setAreaClosed('work', now, true, now: now);
    const size = Size(402, 874);
    await start(t, size);
    expect(_key('area-work-reopen'), findsOneWidget);
    final card = t.getRect(_key('card-sport'));
    expect(card.top, lessThan(size.height));
    expect(card.bottom, greaterThan(size.height));
    await t.pump();
    expect(t.getRect(_key('card-sport')), card);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final persistent in [false, true]) {
    testWidgets(
      'First launch yields to a busy writer and recovers (persistent: $persistent)',
      (t) async {
        final dir = Directory.systemTemp.createTempSync('denoti-start-');
        addTearDown(() => dir.deleteSync(recursive: true));
        final fresh = JournalStore.open(dir)..setLanguage('uk');
        addTearDown(fresh.close);
        await t.pumpWidget(Denoti.launch(store: fresh));
        await t.pumpAndSettle();
        final start = find.text('Почати');
        final s = Strings.of(t.element(start));
        final writer = sqlite3.open('${dir.path}/denoti.sqlite');
        addTearDown(writer.close);
        writer.execute('BEGIN IMMEDIATE');
        try {
          final watch = Stopwatch()..start();
          await t.tap(start);
          await t.pump();
          expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
          expect(fresh.started, isFalse);
          expect(
            t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
            isNull,
          );
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          await t.pump(Duration(milliseconds: persistent ? 2000 : 60));
          expect(
            find.text(s.saveError),
            persistent ? findsOneWidget : findsNothing,
          );
        } finally {
          writer.execute('ROLLBACK');
        }
        if (persistent) await t.tap(start);
        await t.pump(const Duration(milliseconds: 160));
        await t.pumpAndSettle();
        expect(fresh.started, isTrue);
        expect(find.byType(DayPage), findsOneWidget);
        await t.pumpWidget(const SizedBox.shrink());
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  for (final lock in ['IMMEDIATE', 'EXCLUSIVE', 'persistent']) {
    testWidgets(
      'The first tap stays responsive with a $lock writer and restores note counts',
      (t) async {
        final dir = Directory.systemTemp.createTempSync('denoti-busy-');
        addTearDown(() => dir.deleteSync(recursive: true));
        store = JournalStore.open(dir)
          ..markStarted()
          ..setLanguage('uk')
          ..save(DateTime.now(), (mood: 4, note: 'Запис до блокування'))
          ..saveNote(
            title: 'Work',
            body: '',
            links: const NoteLinks(areas: ['work']),
          );
        addTearDown(store.close);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(402, 874);
        addTearDown(t.view.reset);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pumpWidget(Denoti.launch(store: store));
        await t.pumpAndSettle();
        final strings = Strings.of(t.element(find.text('Почати')));
        final writer = sqlite3.open('${dir.path}/denoti.sqlite');
        addTearDown(writer.close);
        final readable = lock == 'IMMEDIATE';
        if (readable) {
          store.writeDraft(
            DateTime.now(),
            const DaySnapshot(entry: (mood: 4, note: 'Запис до блокування')),
          );
        }
        writer.execute(readable ? 'BEGIN IMMEDIATE' : 'BEGIN EXCLUSIVE');
        final watch = Stopwatch()..start();
        try {
          await t.tap(find.text('Почати'));
          await t.pump();
          watch.stop();
          expect(watch.elapsed, lessThan(const Duration(seconds: 1)));
          expect(find.text(strings.readError), findsNothing);
          expect(_key('card-work'), readable ? findsOneWidget : findsNothing);
          if (lock == 'persistent') {
            await t.pump(const Duration(seconds: 2));
            expect(find.text(strings.readError), findsOneWidget);
            expect(find.text(strings.retry), findsOneWidget);
          }
        } finally {
          writer.execute('ROLLBACK');
        }
        if (lock == 'persistent') await t.tap(find.text(strings.retry));
        await t.pump(const Duration(milliseconds: 100));
        await t.pumpAndSettle();
        expect(_key('card-work'), findsOneWidget);
        final badge = t.widget<DayNotesButton>(find.byType(DayNotesButton));
        expect(badge.count, 1);
        expect(store.readDraft(DateTime.now()), isNull);
        final editor = t.widget<TextFormField>(_key('day-note'));
        expect(editor.controller!.text, 'Запис до блокування');
        expect(t.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  for (final closed in [false, true]) {
    testWidgets(
      'Deferred cards mount without waiting for SQLite (last card closed: $closed)',
      (t) async {
        final dir = Directory.systemTemp.createTempSync('denoti-day-');
        addTearDown(() => dir.deleteSync(recursive: true));
        store = JournalStore.open(dir)
          ..markStarted()
          ..localJournalGeneration(create: true)
          ..setLanguage('uk');
        addTearDown(store.close);
        final messenger = t.binding.defaultBinaryMessenger;
        var reads = 0;
        messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
          if (call.method == 'readWorkoutChoices') reads++;
          return <String, String>{};
        });
        addTearDown(
          () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
        );
        final now = DateTime.now();
        final plan = store.addPlan(
          PlanDraft(title: 'Рух', start: now, minutes: 540, areaId: 'sport'),
        );
        final task = store.addSubtask(plan, now, title: 'Розминка');
        final target = WorkTarget.subtask(task);
        store.startWorkTimer(target, now: now);
        store.pauseWorkTimer(target, now: now.add(const Duration(minutes: 3)));
        if (closed) {
          expect(store.setAreaClosed('love', now, true, now: now), isTrue);
        }
        await start(t, const Size(402, 874));
        expect(_key('card-work'), findsOneWidget);
        expect(_key('card-sport'), findsNothing);
        expect(_key('card-love'), findsNothing);

        // HealthKit can notify the shell between the first two day frames.
        // A rebuild must still use the work snapshot from the first frame.
        if (closed) {
          final day = DateUtils.dateOnly(now);
          store.updateHealthDays(
            'local',
            day,
            day,
            {day: const HealthDaySummary(night: Duration(hours: 7))},
            sleep: true,
            workouts: false,
          );
          await t.idle();
        }

        final writer = sqlite3.open('${dir.path}/denoti.sqlite');
        addTearDown(writer.close);
        writer.execute('BEGIN EXCLUSIVE');
        final frame = Stopwatch()..start();
        try {
          await t.pump(const Duration(milliseconds: 16));
        } finally {
          frame.stop();
          writer.execute('ROLLBACK');
        }
        expect(
          t.takeException(),
          isNull,
          reason: 'Frame took ${frame.elapsed}',
        );
        // A caught SQLITE_BUSY still blocks for the store's 1500 ms timeout.
        expect(frame.elapsed, lessThan(const Duration(seconds: 1)));
        expect(reads, 0);
        expect(_key('sport-health-retry'), findsNothing);
        expect(_key('area-sport-expand'), findsOneWidget);
        expect(_key('area-task-$plan'), findsOneWidget);
        expect(find.text('Розминка'), findsOneWidget);
        expect(find.text('00:03:00'), findsOneWidget);
        expect(
          _key(closed ? 'area-love-reopen' : 'area-love-expand'),
          findsOneWidget,
        );
        store.editSubtask(task, title: 'Планка');
        await t.pump();
        expect(find.text('Планка'), findsOneWidget);
        expect(find.text('Розминка'), findsNothing);
        if (closed) await t.pumpWidget(const SizedBox.shrink());
        await t.pump(const Duration(milliseconds: 100));
        expect(reads, closed ? 0 : 1);
        expect(_key('sport-health-retry'), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('Resizing during the transition keeps focus and undo history', (
    t,
  ) async {
    await start(t, const Size(940, 650));
    final note = find.descendant(
      of: _key('day-note'),
      matching: find.byType(EditableText),
    );
    final editor = t.state<EditableTextState>(note);
    editor.widget.focusNode.requestFocus();
    t.view.physicalSize = const Size(1040, 720);
    await t.pump();
    expect(t.state(note), same(editor));
    expect(editor.widget.focusNode.hasFocus, isTrue);
    expect(_key('card-love'), findsOneWidget);
    await t.enterText(note, 'First');
    await t.pump(const Duration(seconds: 1));
    await t.enterText(note, 'Second');
    t.view.physicalSize = const Size(940, 650);
    await t.pump(const Duration(seconds: 1));
    await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await t.pump();
    expect(editor.widget.controller.text, 'First');
    expect(editor.widget.focusNode.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('A restored offset keeps the full scroll range from frame one', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    final scroll = ScrollController(initialScrollOffset: 800);
    addTearDown(scroll.dispose);
    final day = DateUtils.dateOnly(DateTime.now());
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: DayPage(
            store: store,
            today: day,
            selected: day,
            scrollController: scroll,
            areaRevision: 0,
            onSelect: (_) {},
            onProgressChanged: () {},
            onAreasChanged: () {},
          ),
        ),
      ),
    );
    expect(scroll.offset, 800);
    final end = scroll.position.maxScrollExtent;
    expect(_key('card-love'), findsOneWidget);
    await t.pump();
    expect(scroll.offset, 800);
    expect(scroll.position.maxScrollExtent, end);
  });
}
