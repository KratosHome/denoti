import 'dart:convert';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/stats_ai.dart';
import 'package:denoti/ui/stats_ai_report.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final target = _key(id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final s = StringsUk();
  final first = DateTime(2026, 12, 21);
  final last = DateTime(2026, 12, 27);
  const work = AreaEntry(
    scale: AreaScale.points,
    note: 'private work note',
    rating: 4,
    answers: [
      AreaAnswer(
        field: AreaField(id: 'focus', name: '', kind: AreaFieldKind.number),
        value: '4.5',
      ),
      AreaAnswer(
        field: AreaField(id: 'meetings', name: '', kind: AreaFieldKind.number),
        value: '0',
      ),
    ],
  );
  late JournalStore store;
  late StatsSnapshot data;

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  setUp(() {
    store = JournalStore.memory()
      ..saveDay(
        DateTime(2026, 12, 14),
        (mood: 1, note: 'private previous'),
        {'work': work},
      )
      ..saveDay(
        first,
        (mood: 2, note: 'private journal'),
        {
          'work': work,
          'love': const AreaEntry(
            scale: AreaScale.hearts,
            rating: 2,
            note: 'private love',
          ),
        },
        tracking: const TrackDay(count: 879),
      )
      ..addPlan(
        PlanDraft(
          title: 'private task',
          start: first,
          minutes: 620,
          areaId: 'work',
        ),
      );
    addTearDown(store.close);
    data = store.statsSnapshot(
      first,
      last,
      areaIds: {'work'},
      compare: true,
      forExport: true,
    );
    debugAppleServicesOverride = true;
    addTearDown(() => debugAppleServicesOverride = null);
  });

  test('Only sanitized snapshots can be serialized', () {
    expect(
      () => StatsAiReport(store.statsSnapshot(first, last), s),
      throwsArgumentError,
    );
    final report = StatsAiReport(
      data,
      s,
      daily: true,
      question: '=1+2, "analyse"\nplease',
    );
    expect(report.dailyRow(0), containsAll(['4,5 год', '0']));
    expect(report.dailyRow(6).skip(1), everyElement('—'));
    expect(report.csv(), contains('''"'=1+2, ""analyse""\nplease"'''));
    for (final output in [
      report.csv(),
      report.text(),
      report.text(markdown: true),
    ]) {
      expect(output, contains('2026-12-14'));
      expect(output, contains('2026-12-21'));
      expect(output, contains('2026-12-27'));
      expect(output, isNot(contains('private')));
      expect(output, isNot(contains('879')));
    }
    final minimal = StatsAiReport(
      data,
      s,
      daily: true,
      compare: false,
      selection: {StatsAiMetric.focus},
    );
    for (final output in [
      minimal.csv(),
      minimal.text(),
      minimal.text(markdown: true),
    ]) {
      expect(output, contains('4,5 год'));
      expect(output, isNot(contains('2026-12-14')));
      expect(output, isNot(contains(s.tasks)));
      expect(output, isNot(contains(s.statsShortMeetings)));
      expect(output, isNot(contains('/ 5')));
    }
  });

  test('Daily area ratings never include an unselected mood', () {
    store.save(last, (mood: 5, note: ''));
    final report = StatsAiReport(
      store.statsSnapshot(first, last, forExport: true),
      s,
      daily: true,
      selection: {StatsAiMetric.areaRatings},
    );
    expect(report.dailyRow(0).last, contains('4,0 / 5'));
    expect(report.dailyRow(6), ['2026-12-27', '—']);
    expect(
      report.summary(report.snapshot).last.value,
      s.notesChecklistProgress(1, 7),
    );
    for (final output in [
      report.text(),
      report.text(markdown: true),
      report.csv(),
    ]) {
      expect(output, contains('4,0 / 5'));
      expect(output, isNot(contains('5,0 / 5')));
    }
  });

  test('Renamed numeric fields stay out of built-in export metrics', () {
    const renamed = AreaField(
      id: 'meetings',
      name: 'Private counter',
      kind: AreaFieldKind.number,
    );
    store.saveDay(
      last,
      (mood: null, note: ''),
      {
        'work': const AreaEntry(
          scale: AreaScale.points,
          answers: [AreaAnswer(field: renamed, value: '857')],
        ),
      },
    );
    final report = StatsAiReport(
      store.statsSnapshot(first, last, areaIds: {'work'}, forExport: true),
      s,
      daily: true,
      selection: {StatsAiMetric.meetings},
    );
    expect(report.dailyRow(0).last, '0');
    expect(report.dailyRow(6).last, '—');
    for (final output in [
      report.text(),
      report.text(markdown: true),
      report.csv(),
    ]) {
      expect(output, isNot(contains('857')));
      expect(output, isNot(contains(renamed.name)));
    }
  });

  test('Note counts are opt-in, distinct and exclude private links', () {
    final middle = DateTime(2026, 12, 23);
    final taskId = store.addPlan(
      PlanDraft(
        title: 'private plan',
        start: middle,
        minutes: 15,
        areaId: 'love',
      ),
    );
    store
      ..saveNote(
        title: 'private multi-day note',
        body: 'private body',
        links: NoteLinks(days: [first, middle], areas: ['work', 'sport']),
      )
      ..saveNote(
        title: 'private mixed areas',
        body: '',
        links: NoteLinks(days: [last], areas: ['work', 'love']),
      )
      ..saveNote(
        title: 'private task link',
        body: '',
        links: NoteLinks(days: [last], tasks: [(planId: taskId, day: null)]),
      )
      ..saveDay(
        last,
        (mood: 4, note: ''),
        const {
          'love': AreaEntry(scale: AreaScale.hearts, note: 'private love'),
        },
      );
    StatsSnapshot read([Set<String> ids = const {}]) => store.statsSnapshot(
      first,
      last,
      areaIds: ids,
      forExport: true,
      includeNoteCounts: true,
      compare: true,
    );
    final snapshot = read();
    expect(snapshot.totals.notes, 3);
    expect(snapshot.previous!.totals.notes, 2);
    expect(read({'work'}).totals.notes, 2);
    expect(read({'work', 'sport'}).totals.notes, 2);
    expect(read({'love'}).totals.notes, 0);
    final automatic = StatsAiReport(snapshot, s);
    expect(automatic.available, contains(StatsAiMetric.notes));
    expect(automatic.selected, isNot(contains(StatsAiMetric.notes)));
    expect(automatic.text(), isNot(contains(s.statsAiNoteCount)));
    final report = StatsAiReport(
      snapshot,
      s,
      selection: {StatsAiMetric.notes},
      daily: true,
      onlyDaysWithData: true,
    );
    expect(report.dailyRowCount, 2);
    expect(report.dailyRow(0), ['2026-12-21', '3']);
    expect(report.dailyRow(1), ['2026-12-23', '1']);
    expect(report.summary(snapshot).last.value, s.notesChecklistProgress(2, 7));
    for (final output in [
      report.csv(),
      report.text(),
      report.text(markdown: true),
    ]) {
      expect(output, contains(s.statsAiNoteCount));
      expect(output, contains('2026-12-23'));
      expect(output, isNot(contains('2026-12-22')));
      expect(output, isNot(contains('private')));
    }
    expect(report.csv(), isNot(contains(s.statsAiPrompt)));
    expect(report.text(markdown: true), contains(s.statsAiPrompt));
  });

  test(
    'Filtering empty days preserves zeroes and ignores unselected metrics',
    () {
      store.save(last, (mood: 5, note: 'private'));
      final snapshot = store.statsSnapshot(first, last, forExport: true);
      for (final key in [StatsAiMetric.meetings, StatsAiMetric.areaRatings]) {
        final report = StatsAiReport(
          snapshot,
          s,
          selection: {key},
          daily: true,
          onlyDaysWithData: true,
        );
        expect(report.dailyRowCount, 1);
        expect(report.dailyRow(0).first, '2026-12-21');
        if (key == StatsAiMetric.meetings) expect(report.dailyRow(0).last, '0');
        expect(report.text(), isNot(contains('2026-12-27 |')));
        expect(report.csv().split('\r\n'), hasLength(4));
      }
    },
  );

  test('Weekly progress and heart labels describe the selected area', () {
    const hobby = Area(
      id: 'hobby',
      name: 'private hobby',
      scale: AreaScale.hearts,
    );
    store
      ..putArea(hobby)
      ..saveDay(
        last,
        (mood: null, note: ''),
        {hobby.id: const AreaEntry(scale: AreaScale.hearts, rating: 2)},
      )
      ..saveDayGoal(first, DayGoalKind.walk, 1);
    final report = StatsAiReport(
      store.statsSnapshot(first, last, forExport: true),
      s,
    );
    expect(report.text(), contains(s.statsAiWeeklyGoals));
    expect(report.text(), contains('${s.love} · ${s.heartHigh}'));
    final custom = StatsAiReport(
      store.statsSnapshot(first, last, areaIds: {hobby.id}, forExport: true),
      s,
      daily: true,
    );
    expect(custom.dailyRow(6).last, s.areaGood);
    for (final output in [custom.text(), custom.csv()]) {
      expect(output, contains(s.hearts));
      expect(output, isNot(contains(s.love)));
      expect(output, isNot(contains(hobby.name)));
    }
    final mixed = StatsAiReport(
      store.statsSnapshot(
        first,
        last,
        areaIds: {hobby.id, 'love'},
        forExport: true,
      ),
      s,
      selection: {StatsAiMetric.hearts},
    );
    expect(
      mixed.csv().split('\r\n').where((row) => row.contains(s.heartHigh)),
      hasLength(1),
    );
  });

  test('A comparison requires previous data for a selected metric', () {
    final report = StatsAiReport(data, s, selection: {StatsAiMetric.tasks});
    expect(report.previous, isNull);
    expect(report.text(), isNot(contains('2026-12-14')));
    expect(report.csv(), isNot(contains('2026-12-14')));
    final focus = StatsAiReport(data, s, selection: {StatsAiMetric.focus});
    expect(focus.previous, isNotNull);
    expect(focus.text(), contains('2026-12-14'));
  });

  test('Multi-area selection keeps ratings apart and aliases custom names', () {
    const custom = Area(
      id: 'hidden_id_4001',
      name: 'private hobby',
      scale: AreaScale.faces,
    );
    store
      ..putArea(custom)
      ..saveDay(
        last,
        (mood: null, note: ''),
        {custom.id: const AreaEntry(scale: AreaScale.faces, rating: 1)},
      );
    final report = StatsAiReport(
      store.statsSnapshot(
        first,
        last,
        areaIds: {'work', custom.id},
        forExport: true,
      ),
      s,
      daily: true,
    );
    for (final output in [report.text(), report.csv()]) {
      expect(output, contains(s.customArea));
      expect(output, contains('4,0 / 5'));
      expect(output, contains('1,0 / 5'));
      expect(output, isNot(contains(custom.id)));
      expect(output, isNot(contains(custom.name)));
    }
    final hearts = StatsAiReport(
      store.statsSnapshot(first, last, areaIds: {'love'}, forExport: true),
      s,
    );
    expect(hearts.available, [StatsAiMetric.hearts]);
    expect(hearts.text(), contains(s.heartHigh));
    expect(hearts.text(), contains('6 ${s.daysUnit}'));
    expect(hearts.text(), isNot(contains('879')));
  });

  test('Reports retain saved timer totals through completion and undo', () {
    final task = store.plansBetween(first, first).single;
    final target = WorkTarget.plan(task.id, first);
    store
      ..startWorkTimer(target, now: first)
      ..pauseWorkTimer(target, now: first.add(const Duration(minutes: 23)));
    StatsAiReport report() =>
        StatsAiReport(store.statsSnapshot(first, last, forExport: true), s);
    expect(report().text(), contains('23 ${s.minutes}'));
    expect(report().text(), contains(s.statsTimerHint));
    for (final done in [true, false]) {
      store.setPlanDone(store.plansBetween(first, first).single, done);
      final updated = report();
      expect(updated.snapshot.totals.done, done ? 1 : 0);
      expect(updated.snapshot.totals.timer, const Duration(minutes: 23));
      expect(updated.text(), contains(s.statsSavedTimers));
      expect(updated.csv(), contains('23 ${s.minutes}'));
    }
  });

  test('Daily rows use calendar boundaries across a long interval', () {
    final history = store.statsSnapshot(DateTime(2019), last, forExport: true);
    final report = StatsAiReport(history, s, daily: true);
    expect(report.dailyRow(0).first, '2019-01-01');
    expect(report.dailyRow(history.dayCount - 1).first, '2026-12-27');
    expect(report.csv().split('\r\n').length, history.dayCount + 3);
    expect(report.text(), contains('2024-02-29'));
  });

  Future<void> mount(
    WidgetTester t, {
    double width = 390,
    Locale locale = const Locale('uk'),
    double scale = 1,
    StatsSnapshot? snapshot,
    ProtectionController? access,
  }) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.reset);
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: StatsAiView(snapshot: snapshot ?? data, onFilters: () {}),
    );
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: ThemeScope(
          selected: width >= 740 ? AppTheme.porcelain : AppTheme.orbit,
          onChange: (_) {},
          child: Scaffold(
            body: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: access == null
                    ? body
                    : ProtectionScope(notifier: access, child: body),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Comparison toggle follows the selected metrics', (t) async {
    await mount(t);
    await t.choose('ai-compare');
    expect(_key('ai-compare'), findsOneWidget);
    for (final metric in StatsAiReport(data, s).available) {
      if (metric != StatsAiMetric.tasks) {
        await t.choose('ai-metric-${metric.name}');
      }
    }
    expect(_key('ai-compare'), findsNothing);
    await t.choose('ai-metric-focus');
    expect(_key('ai-compare'), findsOneWidget);
    await t.choose('ai-preview');
    expect(find.textContaining('2026-12-14'), findsNothing);
  });

  const files = MethodChannel('app.denoti.journal/markdown');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  testWidgets('All locales preview and copy the prompt on a narrow screen', (
    t,
  ) async {
    final prompts = <String>{};
    String? copied;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = call.arguments['text'] as String;
      }
      return null;
    });
    for (final locale in Strings.supportedLocales) {
      await mount(t, width: 320, locale: locale);
      final strings = Strings.of(t.element(_key('ai-question')));
      expect(
        prompts.add(strings.statsAiPrompt),
        isTrue,
        reason: locale.toString(),
      );
      await t.choose('ai-mode-daily');
      await t.choose('ai-preview');
      expect(find.text(strings.statsAiPrompt), findsOneWidget);
      expect(_key('ai-copy'), findsOneWidget, reason: locale.toString());
      await t.choose('ai-copy');
      expect(copied, startsWith(strings.statsAiPrompt));
      expect(copied, contains('2026-12-21'));
      expect(t.takeException(), isNull, reason: locale.toString());
      await t.choose('ai-edit');
    }
  });

  testWidgets(
    'Preview is local. Share, Copy and files use only the chosen fields',
    (t) async {
      final calls = <MethodCall>[];
      final copies = <String>[];
      messenger.setMockMethodCallHandler(files, (call) async {
        calls.add(call);
        return null;
      });
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copies.add(call.arguments['text'] as String);
        }
        return null;
      });
      await mount(t);
      await t.choose('ai-mode-daily');
      await t.choose('ai-metric-rating');
      await t.choose('ai-compare');
      await t.choose('ai-templates');
      await t.tap(find.text('Знайди закономірності'));
      await t.pumpAndSettle();
      expect(find.text('Знайди закономірності'), findsOneWidget);
      await t.enterText(_key('ai-question'), 'Що змінилось?');
      await t.choose('ai-preview');
      expect(find.text('Що змінилось?'), findsOneWidget);
      expect(find.text(s.calendarAreaScore), findsNothing);
      expect(calls, isEmpty);
      expect(copies, isEmpty);
      await t.choose('ai-remove-meetings');
      expect(find.text(s.statsShortMeetings), findsNothing);
      await t.choose('ai-copy');
      await t.choose('ai-share');
      await t.choose('ai-csv');
      await t.choose('ai-markdown');
      expect(calls.map((e) => e.method), ['shareText', 'saveCsv', 'save']);
      expect(copies.single, calls.first.arguments);
      expect(copies.single, startsWith(s.statsAiPrompt));
      expect(copies.single, contains('Відповідай українською'));
      expect('Що змінилось?'.allMatches(copies.single), hasLength(1));
      for (final output in [
        copies.single,
        ...calls
            .skip(1)
            .map((call) => utf8.decode(call.arguments['bytes'] as Uint8List)),
      ]) {
        expect(output, contains('Що змінилось?'));
        expect(output, isNot(contains(s.calendarAreaScore)));
        expect(output, isNot(contains(s.statsShortMeetings)));
        expect(output, isNot(contains('2026-12-14')));
        expect(output, isNot(contains('private')));
      }
      await t.choose('ai-edit');
      expect(find.text('Що змінилось?'), findsOneWidget);
    },
  );

  testWidgets(
    'File cancellation and missing share target keep the preview usable',
    (t) async {
      messenger.setMockMethodCallHandler(files, (call) async {
        if (call.method == 'shareText') {
          throw PlatformException(code: 'unavailable');
        }
        return null;
      });
      await mount(t);
      await t.choose('ai-preview');
      await t.choose('ai-markdown');
      expect(find.text(s.notesFileSaved), findsNothing);
      await t.choose('ai-share');
      expect(find.text(s.statsAiFailed), findsOneWidget);
      expect(_key('ai-copy'), findsOneWidget);
      await t.choose('ai-edit');
      for (final item in StatsAiReport(data, s).available) {
        await t.choose('ai-metric-${item.name}');
      }
      expect(find.text(s.statsAiSelect), findsOneWidget);
      expect(t.widget<FilledButton>(_key('ai-preview')).onPressed, isNull);
    },
  );

  testWidgets('Wide preview responds to metric toggles and filter changes', (
    t,
  ) async {
    await mount(t, width: 1064);
    expect(_key('ai-copy'), findsOneWidget);
    await t.choose('ai-metric-focus');
    expect(find.text('4,5 год'), findsOneWidget);
    await t.choose('ai-mode-daily');
    await mount(
      t,
      width: 1064,
      snapshot: store.statsSnapshot(DateTime(2019), last, forExport: true),
    );
    expect(find.text('2019-01-01'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Narrow layout, large text, no data, and a locked session', (
    t,
  ) async {
    await mount(t, width: 320, scale: 2);
    await t.choose('ai-mode-daily');
    await t.choose('ai-preview');
    expect(t.takeException(), isNull);
    await mount(
      t,
      snapshot: store.statsSnapshot(
        DateTime(2025),
        DateTime(2025, 2),
        forExport: true,
      ),
    );
    expect(_key('ai-filters'), findsOneWidget);
    expect(_key('ai-copy'), findsNothing);
    final access = ProtectionController(store, protectionChannel)
      ..loading = false
      ..locked = false
      ..enabled = true;
    addTearDown(access.dispose);
    await mount(t, access: access);
    await t.enterText(_key('ai-question'), 'Sensitive question');
    await t.choose('ai-preview');
    expect(_key('ai-share'), findsOneWidget);
    access.lock();
    await t.pumpAndSettle();
    expect(_key('ai-share'), findsNothing);
    access.locked = false;
    await mount(t, access: access);
    expect(_key('ai-share'), findsNothing);
    expect(find.text('Sensitive question'), findsNothing);
  });
}
