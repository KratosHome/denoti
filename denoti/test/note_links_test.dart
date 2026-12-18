import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/note_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> tapKey(String name) async {
    final control = key(name);
    if (control.evaluate().isEmpty) {
      await scrollUntilVisible(
        control,
        120,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await ensureVisible(control);
    await pumpAndSettle();
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> pick(String kind) async {
    await tapKey('note-link');
    await tapKey('note-link-$kind');
  }
}

void main() {
  late JournalStore store;
  late NoteLinks links;
  late DateTime today;

  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
    today = DateUtils.dateOnly(DateTime.now());
    links = const NoteLinks();
  });

  Future<void> open(
    WidgetTester tester, {
    String language = 'uk',
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 680);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => NoteLinksBar(
              store: store,
              links: links,
              onChanged: (next) => update(() => links = next),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Link a specific task occurrence, area and independent date; unlink only the area',
    (tester) async {
      final plan = store.addPlan(
        PlanDraft(
          title: 'Тренування',
          start: today,
          minutes: 800,
          weekdays: {1, 2, 3, 4, 5, 6, 7},
        ),
      );
      await open(tester);
      await tester.pick('task');
      await tester.tapKey('note-link-step-1');
      await tester.tapKey('note-link-task-$plan');
      await tester.tapKey('note-link-once');
      await tester.tapKey('note-link-save');
      final occurrence = (planId: plan, day: DateUtils.addDaysToDate(today, 1));
      expect(links.tasks, [occurrence]);
      expect(links.days, isEmpty);
      await tester.pick('area');
      expect(key('note-link-area-sleep'), findsNothing);
      expect(key('note-link-area-cycle'), findsNothing);
      await tester.enterText(key('note-link-search'), 'чужа');
      await tester.pumpAndSettle();
      expect(find.text('Нічого не знайдено'), findsOneWidget);
      await tester.enterText(key('note-link-search'), 'СПОРТ');
      await tester.pumpAndSettle();
      await tester.tapKey('note-link-area-sport');
      await tester.tapKey('note-link-save');
      await tester.pick('day');
      await tester.tapKey('note-link-save');
      expect(links.tasks, [occurrence]);
      expect(links.areas, ['sport']);
      expect(links.days, [today]);
      expect(store.readBetween(today, today), isEmpty);
      await tester.tapKey('note-area-sport');
      await tester.tapKey('note-unlink');
      await tester.tapKey('note-unlink-confirm');
      expect(links.areas, isEmpty);
      expect(links.tasks, [occurrence]);
      expect(links.days, [today]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Search remains usable with a landscape keyboard', (
    tester,
  ) async {
    await open(tester);
    await tester.pick('area');
    tester.view.physicalSize = const Size(640, 320);
    tester.view.viewInsets = const FakeViewPadding(bottom: 200);
    await tester.enterText(key('note-link-search'), 'спорт');
    await tester.pumpAndSettle();
    expect(key('note-link-save'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await tester.tapKey('note-link-area-sport');
    await tester.tapKey('note-link-save');
    expect(links.areas, ['sport']);
  });

  testWidgets('Series links survive cancellation and prevent duplicates', (
    tester,
  ) async {
    final task = store.addPlan(
      PlanDraft(
        title: 'Read a very long book title and look up unfamiliar words',
        start: today,
        minutes: 123,
        weekdays: {1, 2, 3, 4, 5, 6, 7},
      ),
    );
    await open(tester, language: 'ar', scale: 1.35);
    await tester.pick('task');
    await tester.tapKey('note-link-task-$task');
    await tester.tapKey('note-link-series');
    await tester.tapKey('note-link-save');
    expect(links.tasks, [(planId: task, day: null)]);
    await tester.pick('task');
    await tester.tapKey('note-link-task-$task');
    await tester.tapKey('note-link-series');
    expect(
      tester.widget<FilledButton>(key('note-link-save')).onPressed,
      isNull,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(links.tasks, [(planId: task, day: null)]);
    expect(tester.takeException(), isNull);
  });
}
