import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

final _s = StringsUk();
const _emoji = '🍒';
Finder _key<T extends Object>(T value) => find.byKey(ValueKey(value));
Finder _inside(String id, String text) =>
    find.descendant(of: _key(id), matching: find.text(text));

extension on WidgetTester {
  Future<Finder> reveal<T extends Object>(T id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: '$id');
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: '$id');
    return control;
  }

  Future<void> choose<T extends Object>(T id) async {
    await tap(await reveal(id));
    await pumpAndSettle();
  }

  Future<void> fillSportDuration(String minutes) async {
    final field = find.descendant(
      of: _key('area-sport-duration'),
      matching: find.byType(EditableText),
    );
    await Scrollable.ensureVisible(element(field), alignment: .5);
    await pumpAndSettle();
    expect(field.hitTestable(), findsOneWidget);
    await enterText(field, minutes);
    await pumpAndSettle();
  }

  Future<void> toggleTrackers() async {
    await choose('tab-4');
    await choose('settings-trackers');
    await choose('tracker-counter');
    await choose('tracker-cycle');
    await choose('tracker-save');
    await choose('tab-0');
  }

  void expectDayMark(String? state) {
    final date = _key('day-0');
    final dot = find.descendant(of: date, matching: find.byType(CircleAvatar));
    expect(
      widget<CircleAvatar>(dot).backgroundColor,
      state == null ? equals(Colors.transparent) : isNot(Colors.transparent),
    );
    final tile = find
        .ancestor(
          of: date,
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.selected == true,
          ),
        )
        .first;
    expect(widget<Semantics>(tile).properties.value, state);
  }
}

void _expectNoPrivateDetails({Finder? within}) {
  for (final detail in [
    find.textContaining(_emoji),
    find.textContaining(_s.pain),
    find.textContaining(_s.flow),
    find.text(_s.emojiCounter),
    _key('counter-history'),
    find.byTooltip(_s.periodHistory),
    _key('counter-value'),
    _key('cycle-card'),
  ]) {
    expect(
      within == null ? detail : find.descendant(of: within, matching: detail),
      findsNothing,
    );
  }
}

void main() {
  late JournalStore store;
  late DateTime today;
  late String iso;

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    iso = today.toIso8601String().substring(0, 10);
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk')
      ..setTrackerSettings(
        const TrackerSettings(counter: true, cycle: true, emoji: _emoji),
      );
    addTearDown(store.close);
  });

  Future<void> open(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(402, 874);
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets(
    'Open statistics follow counter changes and resets on a second device',
    (t) async {
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final mac = JournalTestClient(left, right);
      final phone = JournalTestClient(right, left);
      for (final client in [mac, phone]) {
        client
          ..reminders = true
          ..counter = true
          ..relationships = true;
        client.store
          ..markStarted()
          ..setLanguage('uk');
        await client.sync.enable();
      }
      phone.store.setTrackerSettings(const TrackerSettings(counter: true));
      await phone.send(mac);
      mac.store.setStatsMetrics([StatsMetric.counter]);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1040, 780);
      addTearDown(t.view.reset);
      await t.pumpWidget(Denoti(store: mac.store));
      await t.pumpAndSettle();
      await t.choose('tab-4');
      final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
      mac.sync.incomingRevision.addListener(account.onIncoming!);
      await t.choose('tab-3');
      expect(_inside('stats-card-counter', '0'), findsOneWidget);
      for (final count in [5, 3, 0]) {
        phone.store.saveCounter(today, count);
        await phone.send(mac);
        await t.pump(const Duration(milliseconds: 150));
        await t.pumpAndSettle();
        expect(_inside('stats-card-counter', '$count'), findsOneWidget);
        if (count != 0) {
          expect(_inside('stats-trend-$iso', '$count'), findsOneWidget);
        }
      }
      expect(mac.store.readBetween(today, today), isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Daily counter syncs both ways while a different field is invalid',
    (t) async {
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final mac = JournalTestClient(left, right);
      final phone = JournalTestClient(right, left);
      for (final client in [mac, phone]) {
        client
          ..reminders = true
          ..counter = true
          ..relationships = true;
        client.store
          ..markStarted()
          ..setLanguage('uk');
        await client.sync.enable();
      }
      mac.store.setTrackerSettings(
        const TrackerSettings(counter: true, emoji: _emoji),
      );
      await mac.send(phone);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      await t.fillSportDuration('1500');
      await t.choose('counter-plus');
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 1);
      expect(mac.store.readDraft(today), isNull);
      expect(mac.store.readAreasBetween(today, today), isEmpty);
      expect(phone.store.readDraft(today)?.areas['sport']?.duration, 1500);
      mac.store.saveCounter(today, 3);
      await mac.send(phone);
      await t.choose('counter-minus');
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 2);
      expect(phone.store.readDraft(today)?.tracking.count, 2);
      expect(_inside('card-love', 'Приватна історія'), findsNothing);
      expect(_inside('card-love', 'Лічильник'), findsOneWidget);
      expect(find.textContaining('лише на цьому пристрої'), findsNothing);
      await t.fillSportDuration('35');
      expect(phone.store.readDraft(today), isNull);
      expect(phone.store.readTracking(today, today)[today]?.count, 2);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'A legacy iPhone keeps the counter and relationship task link local',
    (t) async {
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final mac = JournalTestClient(left, right);
      final phone = JournalTestClient(right, left);
      mac.store
        ..setTrackerSettings(
          const TrackerSettings(counter: true, emoji: _emoji),
        )
        ..saveCounter(today, 3);
      final id = mac.store.addPlan(
        PlanDraft(
          title: 'Замовити квитки',
          start: today,
          minutes: 600,
          areaId: 'love',
        ),
      );
      final now = DateTime.now();
      mac.store
        ..addSubtask(id, today, title: 'Вибрати місця')
        ..startWorkTimer(WorkTarget.area('love', today), now: now)
        ..startWorkTimer(WorkTarget.plan(id, today), now: now);
      phone.store
        ..markStarted()
        ..setLanguage('uk');
      await mac.sync.enable();
      await phone.sync.enable();
      await mac.send(phone);
      final task = phone.store.plansBetween(today, today).single;
      final target = WorkTarget.plan(task.id, today);
      expect(task.plan.areaId, isNull);
      expect(phone.store.workTimer(target)?.runningAt(now), isTrue);
      expect(phone.store.workTimer(WorkTarget.area('love', today)), isNull);
      expect(phone.store.trackerSettings.counter, isFalse);
      expect(phone.store.readTracking(today, today), isEmpty);

      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      expect(_key('card-love'), findsOneWidget);
      expect(find.text(_s.emojiCounter), findsNothing);
      expect(_key('area-task-${task.id}'), findsNothing);
      await t.choose('tab-1');
      expect(find.text('Замовити квитки'), findsOneWidget);
      expect(find.text('Вибрати місця'), findsOneWidget);
      await t.choose('plan-open-${task.id}');
      await t.choose('plan-action-edit');
      await t.choose('plan-area');
      await t.choose('plan-area-love');
      await t.choose('plan-save');
      await t.choose('tab-0');
      await t.reveal('area-task-${task.id}');
      expect(find.text(_s.emojiCounter), findsNothing);
      await t.choose('tab-4');
      await t.choose('settings-trackers');
      await t.choose('tracker-counter');
      await t.choose('tracker-save');
      await t.choose('tab-0');
      expect(find.text(_s.emojiCounter), findsOneWidget);
      expect(t.widget<Text>(_key('counter-value')).data, '0');
      await t.choose('counter-plus');
      await t.reveal('work-toggle-${target.key}');
      await t.reveal('subtask-add-${task.id}');
      expect(_inside('card-love', 'Вибрати місця'), findsOneWidget);
      await phone.send(mac);
      expect(phone.store.readTracking(today, today)[today]?.count, 1);
      expect(mac.store.readTracking(today, today)[today]?.count, 3);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'A narrow iPhone receives the Mac counter and emoji but keeps its own history',
    (t) async {
      final directory = Directory.systemTemp.createTempSync('denoti_counter_');
      addTearDown(() => directory.deleteSync(recursive: true));
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final mac = JournalTestClient(left, right)
        ..reminders = true
        ..counter = true;
      JournalTestClient openPhone() =>
          JournalTestClient(right, left, directory: directory)
            ..reminders = true
            ..counter = true;
      var phone = openPhone();
      for (final device in [mac, phone]) {
        device.store
          ..markStarted()
          ..setLanguage('uk');
        await device.sync.enable();
      }
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final platform = debugDefaultTargetPlatformOverride;
      try {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        t.view.physicalSize = const Size(1040, 780);
        await t.pumpWidget(Denoti(store: mac.store));
        await t.pumpAndSettle();
        await t.choose('tab-4');
        await t.choose('settings-trackers');
        expect(syncEditors(mac.store).value, 1);
        await t.choose('tracker-counter');
        await t.choose('emoji-$_emoji');
        await t.choose('tracker-save');
        expect(syncEditors(mac.store).value, 0);
        await t.choose('tab-0');
        await t.choose('counter-plus');
        await t.choose('counter-plus');
        expect(mac.store.readTracking(today, today)[today]?.count, 2);
        await t.pumpWidget(const SizedBox.shrink());
      } finally {
        debugDefaultTargetPlatformOverride = platform;
      }
      mac.store.setTrackerSettings(
        mac.store.trackerSettings.copyWith(cycle: true, cycleLength: 28),
      );
      t.view.physicalSize = const Size(320, 568);
      Future<void> showPhone() async {
        await t.pumpWidget(Denoti(store: phone.store));
        await t.pumpAndSettle();
        await t.choose('tab-4');
        final incoming = t
            .widget<SettingsPage>(find.byType(SettingsPage))
            .account
            .onIncoming!;
        phone.sync.incomingRevision.addListener(incoming);
        await t.choose('tab-0');
      }

      Future<void> receive() async {
        await mac.send(phone);
        await t.pump(const Duration(milliseconds: 150));
        await t.pumpAndSettle();
      }

      await showPhone();
      expect(_key('counter-plus'), findsNothing);
      await receive();
      expect(find.text(_s.emojiCounter), findsOneWidget);
      expect(_inside('card-love', _emoji), findsOneWidget);
      expect(_key('cycle-card'), findsNothing);
      expect(phone.store.trackerSettings.cycle, isFalse);
      expect(phone.store.trackerSettings.cycleLength, isNull);
      expect(t.widget<Text>(_key('counter-value')).data, '0');
      await t.choose('counter-plus');
      t.expectDayMark(null);
      expect(t.widget<Text>(_key('counter-value')).data, '1');
      expect(phone.store.readTracking(today, today)[today]?.count, 1);
      await phone.sync.prepare();
      expect(phone.records, isEmpty);
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 2);
      expect(mac.store.trackerSettings.cycle, isTrue);

      await t.pumpWidget(const SizedBox.shrink());
      phone.close();
      phone = openPhone();
      await showPhone();
      expect(t.widget<Text>(_key('counter-value')).data, '1');
      mac.store.setTrackerSettings(
        mac.store.trackerSettings.copyWith(counter: false),
      );
      await receive();
      expect(_key('counter-plus'), findsNothing);
      expect(find.text(_s.emojiCounter), findsNothing);
      expect(phone.store.readTracking(today, today)[today]?.count, 1);
      mac.store.setTrackerSettings(
        mac.store.trackerSettings.copyWith(counter: true, emoji: '✨'),
      );
      await receive();
      expect(_inside('card-love', '✨'), findsOneWidget);
      expect(t.widget<Text>(_key('counter-value')).data, '1');
      await t.choose('counter-history');
      expect(_inside('counter-day-${today.day}', '×1'), findsOneWidget);
      await t.choose('counter-close');
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'An upgraded iPhone shows the existing task and keeps open counter history current',
    (t) async {
      final left = SyncChange.uuid(), right = SyncChange.uuid();
      final mac = JournalTestClient(left, right);
      final phone = JournalTestClient(right, left);
      for (final device in [mac, phone]) {
        device
          ..reminders = true
          ..counter = true;
        device.store
          ..markStarted()
          ..setLanguage('uk');
        await device.sync.enable();
      }
      const title = 'Піти разом на прогулянку в парк';
      PlanDraft draft(bool linked) => PlanDraft(
        title: title,
        start: today,
        minutes: 960,
        areaId: linked ? 'love' : null,
        rule: Recurrence(unit: RepeatUnit.day),
      );
      mac.store
        ..setTrackerSettings(const TrackerSettings(counter: true))
        ..saveCounter(today, 3)
        ..addPlan(draft(true));
      await mac.send(phone);
      final task = phone.store.plansBetween(today, today).single;
      expect(task.plan.areaId, isNull);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.reset);
      await t.pumpWidget(Denoti(store: phone.store));
      await t.pumpAndSettle();
      await t.choose('tab-4');
      final incoming = t
          .widget<SettingsPage>(find.byType(SettingsPage))
          .account
          .onIncoming!;
      phone.sync.incomingRevision.addListener(incoming);
      await t.choose('tab-0');
      expect(t.widget<Text>(_key('counter-value')).data, '0');
      expect(_inside('card-love', title), findsNothing);
      Future<void> receive() async {
        await mac.send(phone);
        await t.pump(const Duration(milliseconds: 150));
        await t.pumpAndSettle();
      }

      mac.relationships = phone.relationships = true;
      await receive();
      expect(t.widget<Text>(_key('counter-value')).data, '3');
      expect(_inside('card-love', title), findsOneWidget);
      await t.reveal('work-toggle-${WorkTarget.plan(task.id, today).key}');
      await t.reveal('subtask-add-${task.id}');
      await t.choose('counter-plus');
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 4);
      await t.choose('counter-history');
      mac.store.saveCounter(today, 5);
      await receive();
      expect(_inside('counter-day-${today.day}', '×5'), findsOneWidget);
      await t.choose('counter-edit');
      expect(syncEditors(phone.store).value, 1);
      await t.choose('private-counter-minus');
      await t.choose('private-counter-save');
      expect(syncEditors(phone.store).value, 0);
      await t.choose('counter-close');
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 4);
      mac.store.updatePlan(
        mac.store.plansBetween(today, today).single,
        draft(false),
        onlyThis: false,
      );
      await receive();
      expect(_inside('card-love', title), findsNothing);
      expect(phone.store.plansBetween(today, today).single.id, task.id);

      // Tap after the remote write but before the batched UI refresh.
      final plus = await t.reveal('counter-plus');
      mac.store.saveCounter(today, 5);
      await mac.send(phone);
      expect(t.widget<Text>(_key('counter-value')).data, '4');
      await t.tap(plus);
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      expect(t.widget<Text>(_key('counter-value')).data, '6');
      await phone.send(mac);
      expect(mac.store.readTracking(today, today)[today]?.count, 6);
      await t.choose('counter-history');
      mac.store.setTrackerSettings(const TrackerSettings(counter: false));
      await receive();
      expect(_key('counter-close'), findsNothing);
      expect(_key('counter-value'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('The day strip marks journal autosaves but not private edits', (
    t,
  ) async {
    await open(t);
    t.expectDayMark(null);
    await t.choose('counter-plus');
    expect(store.readTracking(today, today)[today], const TrackDay(count: 1));
    expect(store.readDraft(today), isNull);
    t.expectDayMark(null);
    await t.choose('mood-4');
    expect(store.readBetween(today, today)[today]?.mood, 4);
    t.expectDayMark(_s.savedState);
    await t.choose('symptom-pain');
    t.expectDayMark(_s.savedState);
    await t.fillSportDuration('1500');
    t.expectDayMark(_s.draft);
    await t.fillSportDuration('45');
    t.expectDayMark(_s.savedState);
    expect(store.readDraft(today), isNull);
  });

  testWidgets(
    'Older drafts hide private-only changes and redact mixed drafts',
    (t) async {
      final mixed = DateUtils.addDaysToDate(today, -6);
      final privateOnly = DateUtils.addDaysToDate(today, -7);
      final privateEdit = DateUtils.addDaysToDate(today, -8);
      const saved = (mood: 3, note: 'Запис без змін');
      const note = (mood: null, note: 'Плани на вихідні');
      const tracking = TrackDay(count: 2, flow: 1, pain: true);
      store
        ..writeDraft(mixed, const DaySnapshot(entry: note, tracking: tracking))
        ..writeDraft(privateOnly, const DaySnapshot(tracking: tracking))
        ..save(privateEdit, saved)
        ..writeDraft(
          privateEdit,
          const DaySnapshot(entry: saved, tracking: tracking),
        );
      await open(t);
      await t.choose('day-actions');
      await t.choose('older-drafts');
      expect(_key(('older-draft', privateOnly)), findsNothing);
      expect(_key(('older-draft', privateEdit)), findsNothing);
      await t.choose(('older-draft', mixed));
      expect(find.text(note.note), findsOneWidget);
      _expectNoPrivateDetails(within: find.byType(BottomSheet));
      for (final date in [mixed, privateOnly, privateEdit]) {
        expect(store.readDraft(date)?.tracking, tracking);
      }
    },
  );

  testWidgets(
    'Two taps and a cycle check-in survive hiding without marking the journal',
    (t) async {
      store.putPeriod(Period(start: today));
      await open(t);
      await t.choose('counter-plus');
      await t.choose('counter-plus');
      await t.choose('symptom-pain');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 2, pain: true),
      );
      expect(store.readBetween(today, today), isEmpty);
      expect(store.readDraft(today), isNull);
      await t.toggleTrackers();
      expect(_key('counter-history'), findsNothing);
      expect(_key('cycle-history'), findsNothing);
      expect(find.text(_s.emojiCounter), findsNothing);
      await t.toggleTrackers();
      expect(find.text(_s.emojiCounter), findsOneWidget);
      await t.choose('counter-history');
      expect(find.text('$_emoji 2'), findsOneWidget);
      expect(_inside('counter-day-${today.day}', '×2'), findsOneWidget);
      await t.choose('counter-close');
      await t.choose('cycle-history');
      expect(_key('cycle-dot-$iso'), findsOneWidget);
      expect(_key('period-edit-$iso'), findsOneWidget);
      await t.choose('cycle-checkins');
      expect(_inside('cycle-checkin-$iso', _s.pain), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining(_emoji),
        ),
        findsNothing,
      );
      for (var i = 0; i < 2; i++) {
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
      await t.choose('tab-3');
      expect(find.text(_s.statsSample), findsOneWidget);
      expect(_key('stats-entries'), findsNothing);
      expect(_key('recent-$iso'), findsNothing);
      _expectNoPrivateDetails();
      await t.choose('stats-calendar');
      expect(_key('calendar-day-$iso'), findsNothing);
      expect(_key('calendar-mark-$iso'), findsNothing);
      expect(find.text(_s.calendarFirstTitle), findsOneWidget);
      expect(_key('calendar-filter'), findsNothing);
      _expectNoPrivateDetails();
    },
  );

  testWidgets('Counter changes commit independently of an invalid day draft', (
    t,
  ) async {
    const note = 'План на завтра';
    await open(t);
    await t.fillSportDuration('1500');
    await t.enterText(await t.reveal('day-note'), note);
    await t.pumpAndSettle();
    await t.choose('counter-plus');
    await t.choose('counter-plus');
    await t.choose('symptom-pain');
    await t.choose('counter-history');
    expect(_inside('counter-edit', '$_emoji ×2'), findsOneWidget);
    expect(store.readTracking(today, today)[today], const TrackDay(count: 2));
    await t.choose('counter-edit');
    expect(find.text(_s.privateDraft), findsNothing);
    expect(
      t.widget<TextField>(_key('private-counter-value')).controller!.text,
      '2',
    );
    await t.choose('private-counter-minus');
    await t.choose('private-counter-save');
    expect(_inside('counter-day-${today.day}', '×1'), findsOneWidget);
    await t.choose('counter-close');
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readTracking(today, today)[today], const TrackDay(count: 1));
    final draft = store.readDraft(today)!;
    expect(draft.entry.note, note);
    expect(draft.tracking, const TrackDay(count: 1, pain: true));
    expect(draft.areas['sport']?.duration, 1500);
    await t.fillSportDuration('35');
    expect(store.readAreasBetween(today, today)[today]?['sport']?.duration, 35);
    expect(store.readBetween(today, today)[today]?.note, note);
    expect(store.readTracking(today, today)[today], draft.tracking);
    expect(store.readDraft(today), isNull);
  });

  testWidgets(
    'Settings can add and clear a past count without publishing a day',
    (t) async {
      final older = DateTime(today.year, today.month - 1, 5);
      await open(t);
      await t.choose('tab-4');
      await t.choose('settings-trackers');
      await t.choose('tracker-counter-history');
      await t.choose('counter-prev');
      await t.choose('counter-day-5');
      await t.choose('counter-edit');
      await t.choose('private-counter-plus');
      await t.choose('private-counter-save');
      expect(_inside('counter-day-5', '×1'), findsOneWidget);
      expect(store.readTracking(older, older)[older], const TrackDay(count: 1));
      expect(store.readBetween(older, older), isEmpty);
      await t.choose('counter-edit');
      await t.enterText(await t.reveal('private-counter-value'), '0');
      await t.pumpAndSettle();
      await t.choose('private-counter-save');
      expect(_inside('counter-edit', _s.privateNoData), findsOneWidget);
      expect(store.readTracking(older, older), isEmpty);
      expect(store.readBetween(older, older), isEmpty);
      expect(store.readDraft(older), isNull);
    },
  );

  testWidgets('Clearing the last note preserves the autosaved counter', (
    t,
  ) async {
    store.save(today, (mood: null, note: 'Старий запис'));
    await open(t);
    expect(_key('edit-day'), findsNothing);
    await t.choose('counter-plus');
    await t.enterText(await t.reveal('day-note'), '');
    await t.pumpAndSettle();
    expect(_key('confirm-delete-day'), findsNothing);
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readTracking(today, today)[today], const TrackDay(count: 1));
    expect(store.readDraft(today), isNull);
    t.expectDayMark(null);
  });

  testWidgets(
    'An ordinary relationship note remains readable without private details',
    (t) async {
      const note = 'Домовилися про подорож.';
      await open(t);
      await t.choose('flow-2');
      await t.choose('symptom-pain');
      await t.choose('counter-plus');
      await t.enterText(await t.reveal('area-love-note'), note);
      await t.pumpAndSettle();
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 1, flow: 2, pain: true),
      );
      await t.choose('tab-3');
      _expectNoPrivateDetails();
      await t.choose('recent-$iso');
      expect(_inside('archive-area-love', note), findsOneWidget);
      _expectNoPrivateDetails();
      await t.choose('archive-close');
      await t.choose('stats-calendar');
      expect(_key('calendar-mark-$iso'), findsOneWidget);
      expect(_inside('calendar-area-love', note), findsOneWidget);
      _expectNoPrivateDetails();
    },
  );
}
