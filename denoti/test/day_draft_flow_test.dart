import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _s = StringsUk();
Finder _key<T extends Object>(T name) => find.byKey(ValueKey(name));
String _date(DateTime day) => day.toIso8601String().substring(0, 10);

extension on WidgetTester {
  Future<Finder> reveal<T extends Object>(T key) async {
    final control = _key(key);
    expect(control, findsOneWidget, reason: '$key');
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: '$key');
    return control;
  }

  Future<void> choose<T extends Object>(T key) async {
    await tap(await reveal(key));
    await pumpAndSettle();
    if (key == 'save-day') {
      await pump(const Duration(seconds: 3));
      await pumpAndSettle();
    }
  }

  Future<void> fill(String key, String value) async {
    await enterText(await reveal(key), value);
    await pumpAndSettle();
  }

  String input(String key) => widget<EditableText>(
    find.descendant(of: _key(key), matching: find.byType(EditableText)),
  ).controller.text;

  Future<void> calendar() async {
    await choose('tab-2');
    await choose('stats-calendar');
  }

  Future<void> dayAction(String action, {required bool confirm}) async {
    await choose('day-actions');
    await choose(action);
    expect(_key('confirm-$action'), findsOneWidget);
    if (confirm) {
      await choose('confirm-$action');
    } else {
      await tap(find.text(_s.cancel).hitTestable());
      await pumpAndSettle();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late Directory directory;
  late JournalStore store;
  late DateTime today, yesterday;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('denoti_day_drafts_');
    addTearDown(() => directory.deleteSync(recursive: true));
    store = JournalStore.open(directory)
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(() => store.close());
    today = DateUtils.dateOnly(DateTime.now());
    yesterday = DateUtils.addDaysToDate(today, -1);
  });

  Future<void> open(WidgetTester t, {Size size = const Size(402, 874)}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  Future<void> restart(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    store.close();
    store = JournalStore.open(directory);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets('Two dates survive restart as independent unpublished drafts', (
    t,
  ) async {
    const first = (mood: 4, note: 'Сонячно');
    const second = (mood: 2, note: 'Дощ');
    const sport = AreaEntry(
      scale: AreaScale.faces,
      note: 'Парк',
      duration: 45,
      walk: true,
    );
    store.setTrackerSettings(const TrackerSettings(counter: true));
    await open(t);
    await t.choose('mood-4');
    await t.fill('day-note', first.note);
    await t.fill('area-sport-duration', '45');
    await t.choose('area-sport-walk');
    await t.fill('area-sport-note', sport.note);
    await t.choose('counter-plus');
    await t.choose('day-1');
    await t.choose('mood-2');
    await t.fill('day-note', second.note);
    await restart(t);

    final drafts = store.readDrafts(yesterday, today);
    expect(drafts[today]!.entry, first);
    expect(drafts[today]!.areas['sport'], sport);
    expect(drafts[today]!.tracking, const TrackDay(count: 1));
    expect(drafts[yesterday]!.entry, second);
    expect(store.readBetween(yesterday, today), isEmpty);
    expect(store.readAreasBetween(yesterday, today), isEmpty);
    expect(store.readTracking(yesterday, today), isEmpty);
    await t.choose('day-0');
    expect(find.text(_s.draft), findsWidgets);
    expect(t.input('day-note'), first.note);
    expect(t.input('area-sport-duration'), '45');
    expect(t.input('area-sport-note'), sport.note);
    expect(t.widget<Text>(_key('counter-value')).data, '1');
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsNothing);
    expect(find.text(first.note), findsNothing);
    await t.choose('tab-0');
    await t.choose('day-1');
    expect(t.input('day-note'), second.note);
    expect(t.input('area-sport-duration'), isEmpty);
    expect(t.widget<Text>(_key('counter-value')).data, '0');
    await t.choose('save-day');
    expect(store.readBetween(yesterday, today), {yesterday: second});
    expect(store.readDrafts(yesterday, today).keys, [today]);
    await t.choose('day-0');
    await t.choose('save-day');
    expect(store.readDrafts(yesterday, today), isEmpty);
    expect(store.readBetween(today, today)[today], first);
    expect(store.readAreasBetween(today, today)[today]!['sport'], sport);
    expect(store.readTracking(today, today)[today], const TrackDay(count: 1));
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsOneWidget);
    expect(find.text(first.note), findsOneWidget);
  });

  testWidgets('Discard restores saved fields immediately and on reopening', (
    t,
  ) async {
    const saved = (mood: 5, note: 'Перший запис');
    const sport = AreaEntry(scale: AreaScale.faces, duration: 20, note: 'Біг');
    store.saveDay(today, saved, {'sport': sport});
    await open(t, size: const Size(320, 568));
    await t.choose('edit-day');
    expect(t.testTextInput.isVisible, isTrue);
    expect(_key('day-note').hitTestable(), findsOneWidget);
    await t.choose('mood-2');
    await t.fill('day-note', 'Нова версія');
    await t.fill('area-sport-note', 'Йога');
    await t.fill('area-sport-duration', '30');
    await t.dayAction('discard-draft', confirm: false);
    expect(t.input('day-note'), 'Нова версія');
    await t.calendar();
    expect(find.text(saved.note), findsOneWidget);
    expect(find.text('Нова версія'), findsNothing);
    await t.choose('tab-0');
    await t.dayAction('discard-draft', confirm: true);

    void expectRestored() {
      expect(t.input('day-note'), saved.note);
      expect(t.input('area-sport-note'), sport.note);
      expect(t.input('area-sport-duration'), '20');
      expect(store.readDrafts(today, today), isEmpty);
      expect(store.readBetween(today, today)[today], saved);
      expect(store.readAreasBetween(today, today)[today]!['sport'], sport);
    }

    expectRestored();
    await restart(t);
    expectRestored();
  });

  testWidgets('A single emoji or a mood alone is enough to save', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await open(t, size: const Size(320, 568));
    await t.fill('day-note', '🌙');
    await t.choose('save-day');
    t.view.physicalSize = const Size(568, 320);
    await t.pumpAndSettle();
    await t.choose('day-5');
    await t.choose('mood-4');
    await t.choose('save-day');
    final earliest = DateUtils.addDaysToDate(today, -5);
    expect(store.readBetween(earliest, today), {
      earliest: (mood: 4, note: ''),
      today: (mood: null, note: '🌙'),
    });
    expect(store.readDrafts(earliest, today), isEmpty);
  });

  for (final language in ['uk', 'de', 'ar']) {
    testWidgets(
      'Compact iPhone with enlarged text keeps save above keyboard in $language',
      (t) async {
        store.setLanguage(language);
        t.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await open(t, size: const Size(320, 568));
        await t.fill('day-note', '🌙');
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        expect(t.testTextInput.isVisible, isTrue);
        expect(_key('save-day').hitTestable(), findsOneWidget);
        expect(t.getBottomLeft(_key('save-day')).dy, lessThanOrEqualTo(268));
        t.testTextInput.enterText('🌙✨');
        await t.pumpAndSettle();
        await t.choose('save-day');
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        expect(_key('edit-day').hitTestable(), findsOneWidget);
        final saved = store.readBetween(today, today)[today]!;
        expect(saved.note, '🌙✨');
        await t.choose('edit-day');
        await t.fill('day-note', '');
        await t.choose('save-day');
        final confirmation = _key('confirm-delete-day');
        expect(confirmation, findsOneWidget);
        final s = Strings.of(t.element(confirmation));
        await t.tap(find.text(s.cancel).hitTestable());
        await t.pumpAndSettle();
        expect(store.readBetween(today, today)[today], saved);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets(
    'Only confirmed deletion removes the day and keeps private data',
    (t) async {
      const entry = (mood: 4, note: 'Літній день');
      const private = TrackDay(count: 2, flow: 1);
      final period = Period(start: today);
      store
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..putPeriod(period)
        ..save(yesterday, (mood: 5, note: 'Вчора'))
        ..saveDay(today, entry, const {
          'work': AreaEntry(scale: AreaScale.points, rating: 3),
        }, tracking: private);
      await open(t);
      await t.dayAction('delete-day', confirm: false);
      expect(store.readBetween(today, today)[today], entry);
      expect(store.readAreasBetween(today, today)[today]!['work']!.rating, 3);
      await t.dayAction('delete-day', confirm: true);
      expect(t.input('day-note'), isEmpty);
      await restart(t);
      expect(store.readBetween(yesterday, today).keys, [yesterday]);
      expect(store.readAreasBetween(today, today), isEmpty);
      expect(store.readDrafts(today, today), isEmpty);
      expect(store.readTracking(today, today)[today], private);
      expect(store.periods(), [period]);
      expect(t.widget<Text>(_key('counter-value')).data, '2');
      await t.calendar();
      expect(_key('calendar-mark-${_date(today)}'), findsNothing);
    },
  );

  testWidgets('Six days ago stays read-only in the calendar and draft list', (
    t,
  ) async {
    final older = DateUtils.addDaysToDate(today, -6);
    const entry = (mood: 3, note: 'Запис у календарі');
    const draft = DaySnapshot(entry: (mood: 4, note: 'Чернетка з архіву'));
    store
      ..save(older, entry)
      ..writeDraft(older, draft);
    await open(t, size: const Size(320, 568));
    await t.calendar();
    if (older.month != today.month) await t.choose('calendar-previous');
    await t.choose('calendar-day-${_date(older)}');
    expect(find.text(entry.note), findsOneWidget);
    expect(find.text(draft.entry.note), findsNothing);
    expect(_key('calendar-edit'), findsNothing);
    await t.choose('calendar-details');
    expect(_key('archive-edit'), findsNothing);
    await t.choose('archive-close');
    await t.choose('tab-0');
    await t.choose('day-actions');
    await t.choose('older-drafts');
    await t.choose(('older-draft', older));
    expect(find.text(draft.entry.note), findsOneWidget);
    expect(find.text(_s.dayReadOnly), findsOneWidget);
    expect(_key('save-day').hitTestable(), findsNothing);
    expect(store.readBetween(older, older)[older], entry);
    expect(store.readDrafts(older, older)[older]!.entry, draft.entry);
  });
}
