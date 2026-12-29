import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

final _s = StringsUk();
Finder _key<T extends Object>(T name) => find.byKey(ValueKey(name));
String _date(DateTime day) => day.toIso8601String().substring(0, 10);

void _expectNoSaveControls() {
  expect(_key('save-day'), findsNothing);
  expect(_key('edit-day'), findsNothing);
  expect(find.byType(SnackBar), findsNothing);
}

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
  }

  Future<void> fill(String key, String value) async {
    await enterText(await reveal(key), value);
    await pumpAndSettle();
  }

  String input(String key) => widget<EditableText>(
    find.descendant(of: _key(key), matching: find.byType(EditableText)),
  ).controller.text;

  Future<void> calendar() async {
    await choose('tab-3');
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

  testWidgets('Changes autosave on their own dates and survive restart', (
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
    _expectNoSaveControls();
    await t.choose('mood-4');
    expect(store.readBetween(today, today)[today], (mood: 4, note: ''));
    await t.fill('day-note', first.note);
    expect(store.readBetween(today, today)[today], first);
    await t.fill('area-sport-duration', '45');
    await t.choose('area-sport-walk');
    await t.fill('area-sport-note', sport.note);
    await t.choose('counter-plus');
    expect(store.readAreasBetween(today, today)[today]!['sport'], sport);
    expect(store.readTracking(today, today)[today], const TrackDay(count: 1));
    expect(store.readDraft(today), isNull);
    _expectNoSaveControls();
    await t.choose('day-1');
    await t.choose('mood-2');
    await t.fill('day-note', second.note);
    expect(store.readBetween(yesterday, today), {
      today: first,
      yesterday: second,
    });
    await restart(t);

    expect(store.readDrafts(yesterday, today), isEmpty);
    expect(store.readBetween(yesterday, today), {
      today: first,
      yesterday: second,
    });
    expect(store.readAreasBetween(yesterday, today), {
      today: {'sport': sport},
    });
    expect(store.readTracking(yesterday, today), {
      today: const TrackDay(count: 1),
    });
    _expectNoSaveControls();
    expect(t.input('day-note'), first.note);
    expect(t.input('area-sport-duration'), '45');
    expect(t.input('area-sport-note'), sport.note);
    expect(t.widget<Text>(_key('counter-value')).data, '1');
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsOneWidget);
    expect(find.text(first.note), findsOneWidget);
    await t.choose('tab-0');
    await t.choose('day-1');
    expect(t.input('day-note'), second.note);
    expect(t.input('area-sport-duration'), isEmpty);
    expect(t.widget<Text>(_key('counter-value')).data, '0');
    await t.fill('day-note', 'Дощ закінчився');
    expect(store.readBetween(yesterday, today), {
      today: first,
      yesterday: (mood: 2, note: 'Дощ закінчився'),
    });
    expect(store.readDrafts(yesterday, today), isEmpty);
  });

  for (final invalid in [false, true]) {
    testWidgets(
      'A Sport ${invalid ? 'draft' : 'edit'} before the next frame preserves a received Work note',
      (t) async {
        final device = SyncChange.uuid();
        final phone = JournalTestClient(SyncChange.uuid(), device);
        final sync = store.openSync(
          profileId: JournalTestClient.profile,
          deviceId: device,
          peers: () => [phone.id],
          supportsAreaEntries: (_) => true,
          seal: (_, _, _) async => Uint8List(40),
        );
        addTearDown(sync.close);
        const work = AreaEntry(
          scale: AreaScale.points,
          note: 'Зустріч із командою',
        );
        phone.store.saveDay(today, (mood: null, note: ''), {'work': work});
        await phone.sync.enable();
        await sync.enable();
        await open(t);
        await t.fill('area-sport-duration', invalid ? '1441' : '35');
        await t.fill('area-sport-note', 'Біг');
        final (op, record) = phone.packets.singleWhere(
          (p) => p.$2.kind == 'areaEntry',
        );
        expect(await sync.receive(phone.id, op, record.bytes()), isTrue);
        AreaEntry? currentWork() => invalid
            ? store.readDraft(today)?.areas['work']
            : store.readAreasBetween(today, today)[today]?['work'];
        expect(currentWork(), work);
        // No frame or batched shell refresh between delivery and the next edit.
        t.testTextInput.enterText('Біг біля озера');
        expect(currentWork(), work);
        await t.pumpAndSettle();
        if (invalid) await t.fill('area-sport-duration', '35');
        expect(sync.conflicts, isEmpty);
        sync.close();
        await restart(t);
        expect(store.readDraft(today), isNull);
        expect(t.input('area-work-note'), work.note);
        expect(t.input('area-sport-note'), 'Біг біля озера');
        expect(t.input('area-sport-duration'), '35');
        expect(store.noteSources(day: today).map((s) => (s.areaId, s.body)), [
          ('sport', 'Біг біля озера'),
          ('work', work.note),
        ]);
      },
    );
  }

  testWidgets(
    'An invalid duration keeps the last edits private until correction after restart',
    (t) async {
      const saved = (mood: 3, note: 'Початок дня');
      const sport = AreaEntry(
        scale: AreaScale.faces,
        duration: 30,
        note: 'Розминка',
      );
      store
        ..save(today, (mood: 5, note: 'Сьогодні'))
        ..saveDay(yesterday, saved, {'sport': sport});
      final desktop = defaultTargetPlatform == TargetPlatform.macOS;
      await open(
        t,
        size: desktop ? const Size(1080, 740) : const Size(390, 844),
      );
      await t.choose('day-1');
      await t.fill('area-sport-duration', '1441');
      await t.fill('day-note', 'Підсумок дня');
      await t.fill('area-sport-note', 'Прогулянка');
      final walk = await t.reveal('area-sport-walk');
      // The keyboard can commit the final word and a chip can be tapped
      // before the next frame rebuilds the card.
      t.testTextInput.enterText('Прогулянка парком');
      expect(
        store.readDraft(yesterday)?.areas['sport']?.note,
        'Прогулянка парком',
      );
      await t.tap(walk);
      expect(
        store.readDraft(yesterday)?.areas['sport']?.note,
        'Прогулянка парком',
      );
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      await t.pump();
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();

      final pending = sport.copyWith(
        duration: 1441,
        note: 'Прогулянка парком',
        walk: true,
      );
      expect(store.readDraft(yesterday)?.areas['sport'], pending);
      await restart(t);
      expect(t.input('day-note'), 'Сьогодні');
      expect(store.noteSources(day: yesterday).map((s) => s.body), [
        saved.note,
        sport.note,
      ]);
      await t.choose('day-1');
      expect(t.input('day-note'), 'Підсумок дня');
      expect(t.input('area-sport-duration'), '1441');
      expect(t.input('area-sport-note'), pending.note);
      await t.fill('area-sport-duration', '45');
      await restart(t);
      expect(store.readDrafts(yesterday, today), isEmpty);
      expect(store.readAreasBetween(yesterday, today), {
        yesterday: {'sport': pending.copyWith(duration: 45)},
      });
      expect(store.noteSources(day: today).single.body, 'Сьогодні');
      expect(store.noteSources(day: yesterday).map((s) => (s.areaId, s.body)), [
        (null, 'Підсумок дня'),
        ('sport', pending.note),
      ]);
      expect(store.notes(), isEmpty);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  testWidgets('Failed autosave keeps a recovery draft until retry succeeds', (
    t,
  ) async {
    await open(t, size: const Size(940, 650));
    await t.fill('day-note', 'Перший запис');
    final db = sqlite3.open('${directory.path}/denoti.sqlite');
    addTearDown(db.close);
    db.execute('''
      CREATE TRIGGER fail_autosave BEFORE INSERT ON entries
      BEGIN SELECT RAISE(ABORT, 'test'); END
    ''');
    await t.fill('day-note', 'Продовження');
    expect(store.readBetween(today, today)[today]?.note, 'Перший запис');
    expect(store.readDraft(today)?.entry.note, 'Продовження');
    expect(find.text(_s.saveError), findsOneWidget);
    await t.choose('day-1');
    await t.choose('day-0');
    expect(t.input('day-note'), 'Продовження');
    db.execute('DROP TRIGGER fail_autosave');
    await t.tap(find.byTooltip(_s.retry));
    await t.pumpAndSettle();
    expect(find.text(_s.saveError), findsNothing);
    expect(store.readDraft(today), isNull);
    expect(store.readBetween(today, today)[today]?.note, 'Продовження');
    await restart(t);
    expect(t.input('day-note'), 'Продовження');
  });

  testWidgets('A legacy draft stays private until its first edit', (t) async {
    const draft = DaySnapshot(
      entry: (mood: 4, note: 'Сонячно'),
      areas: {'sport': AreaEntry(scale: AreaScale.faces, duration: 45)},
    );
    store
      ..writeDraft(today, draft)
      ..writeDraft(yesterday, draft);
    await open(t);
    expect(t.input('day-note'), draft.entry.note);
    _expectNoSaveControls();
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsNothing);
    expect(find.text(draft.entry.note), findsNothing);
    await restart(t);
    expect(store.readBetween(yesterday, today), isEmpty);
    expect(store.readAreasBetween(yesterday, today), isEmpty);
    expect(store.readDrafts(yesterday, today), hasLength(2));

    await t.fill('day-note', 'Сонячно й тепло');
    expect(store.readBetween(yesterday, today), {
      today: (mood: 4, note: 'Сонячно й тепло'),
    });
    expect(store.readAreasBetween(yesterday, today), {today: draft.areas});
    expect(store.readDraft(today), isNull);
    expect(store.readDraft(yesterday)?.sameAs(draft), isTrue);
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsOneWidget);
    expect(find.text('Сонячно й тепло'), findsOneWidget);
  });

  Future<(JournalSync, String, JournalRecord)> sharedDay() async {
    final profile = SyncChange.uuid(), peer = SyncChange.uuid();
    final sync = store.openSync(
      profileId: profile,
      deviceId: SyncChange.uuid(),
      peers: () => [peer],
      seal: (_, _, _) async => Uint8List(40),
    );
    addTearDown(sync.close);
    final date = _date(today);
    final initial = JournalRecord(
      journalId(profile, 'day', date),
      'day',
      {},
    ).edit(peer, {'day': date, 'mood': '3', 'note': 'Спільний запис'});
    await sync.enable();
    expect(
      await sync.receive(peer, SyncChange.uuid(), initial.bytes()),
      isTrue,
    );
    return (sync, peer, initial);
  }

  testWidgets(
    'Sync preserves the focused local draft, selection and date while updating the saved day',
    (t) async {
      final (sync, peer, initial) = await sharedDay();
      await open(t);
      await t.fill('area-sport-duration', '1441');
      await t.fill('day-note', 'Локальна чернетка');
      final editor = t.widget<EditableText>(
        find.descendant(
          of: _key('day-note'),
          matching: find.byType(EditableText),
        ),
      );
      const selection = TextSelection(baseOffset: 1, extentOffset: 6);
      editor.controller.selection = selection;
      final incoming = initial.edit(peer, {'mood': '5', 'note': 'Із телефона'});
      expect(
        await sync.receive(peer, SyncChange.uuid(), incoming.bytes()),
        isTrue,
      );
      t.widget<DayPage>(find.byType(DayPage)).onAreasChanged();
      await t.pumpAndSettle();
      expect(editor.focusNode.hasFocus, isTrue);
      expect(editor.controller.selection, selection);
      expect(t.input('day-note'), 'Локальна чернетка');
      await t.choose('day-1');
      expect(t.input('day-note'), isEmpty);
      await t.choose('day-0');
      expect(t.input('day-note'), 'Локальна чернетка');
      expect(store.readBetween(today, today)[today], (
        mood: 5,
        note: 'Із телефона',
      ));
      await t.dayAction('discard-draft', confirm: true);
      expect(t.input('day-note'), 'Із телефона');
    },
  );

  testWidgets(
    'An open editor follows a remote note without publishing its draft',
    (t) async {
      final (sync, peer, initial) = await sharedDay();
      await open(t);
      await t.fill('area-sport-duration', '1441');
      await t.choose('mood-2');
      final incoming = initial.edit(peer, {'note': 'Із телефона'});
      expect(
        await sync.receive(peer, SyncChange.uuid(), incoming.bytes()),
        isTrue,
      );
      t.widget<DayPage>(find.byType(DayPage)).onAreasChanged();
      await t.pumpAndSettle();
      expect(t.input('day-note'), 'Із телефона');
      expect(store.readDraft(today)!.entry, (mood: 2, note: 'Із телефона'));
      expect(store.readBetween(today, today)[today], (
        mood: 3,
        note: 'Із телефона',
      ));
      await t.fill('area-sport-duration', '45');
      expect(store.readBetween(today, today)[today], (
        mood: 2,
        note: 'Із телефона',
      ));
    },
  );

  for (final reopen in [true, false]) {
    testWidgets(
      'Correcting a local draft ${reopen ? 'after restart' : 'before the sync refresh'} keeps a resolved mood and the unfinished text',
      (t) async {
        final (sync, peer, initial) = await sharedDay();
        await open(t);
        await t.choose('mood-2');
        await t.fill('area-sport-duration', '1441');
        await t.fill('day-note', 'Локальна чернетка');
        await t.reveal('area-sport-duration');
        expect(store.readDraft(today)!.entry.note, 'Локальна чернетка');
        final incoming = initial.edit(peer, {'mood': '5'});
        expect(
          await sync.receive(peer, SyncChange.uuid(), incoming.bytes()),
          isTrue,
        );
        final conflict = sync.conflicts.single;
        expect(conflict.field, 'mood');
        final selected = conflict.variants.singleWhere(
          (v) => v.deviceId == peer,
        );
        await sync.resolve(conflict, selected.operationId);
        expect(sync.conflicts, isEmpty);
        sync.close();
        if (reopen) await restart(t);
        expect(store.readBetween(today, today)[today], (
          mood: 5,
          note: 'Спільний запис',
        ));
        expect(t.input('day-note'), 'Локальна чернетка');
        expect(t.input('area-sport-duration'), '1441');
        await t.fill('area-sport-duration', '45');
        await restart(t);
        expect(store.readDraft(today), isNull);
        expect(store.readBetween(today, today)[today], (
          mood: 5,
          note: 'Локальна чернетка',
        ));
      },
    );
  }

  testWidgets('Discard restores saved fields immediately and on reopening', (
    t,
  ) async {
    const saved = (mood: 5, note: 'Перший запис');
    const sport = AreaEntry(scale: AreaScale.faces, duration: 20, note: 'Біг');
    store
      ..saveDay(today, saved, {'sport': sport})
      ..writeDraft(
        today,
        const DaySnapshot(
          entry: (mood: 2, note: 'Нова версія'),
          areas: {
            'sport': AreaEntry(
              scale: AreaScale.faces,
              note: 'Йога',
              duration: 30,
            ),
          },
        ),
      );
    await open(t, size: const Size(320, 568));
    expect(t.input('area-sport-note'), 'Йога');
    expect(t.input('area-sport-duration'), '30');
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
    expect(store.readBetween(today, today)[today], (mood: null, note: '🌙'));
    _expectNoSaveControls();
    t.view.physicalSize = const Size(568, 320);
    await t.pumpAndSettle();
    await t.choose('day-5');
    await t.choose('mood-4');
    _expectNoSaveControls();
    final earliest = DateUtils.addDaysToDate(today, -5);
    expect(store.readBetween(earliest, today), {
      earliest: (mood: 4, note: ''),
      today: (mood: null, note: '🌙'),
    });
    expect(store.readDrafts(earliest, today), isEmpty);
  });

  testWidgets('Clearing the last area keeps private tracking after restart', (
    t,
  ) async {
    const tracking = TrackDay(count: 2);
    store
      ..setTrackerSettings(const TrackerSettings(counter: true))
      ..saveDay(
        today,
        (mood: null, note: ''),
        const {'sport': AreaEntry(scale: AreaScale.faces, note: 'Біг')},
        tracking: tracking,
      );
    await open(t);
    expect(t.input('area-sport-note'), 'Біг');
    await t.fill('area-sport-note', '');
    expect(_key('confirm-delete-day'), findsNothing);
    _expectNoSaveControls();
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readAreasBetween(today, today), isEmpty);
    expect(store.readTracking(today, today)[today], tracking);
    await restart(t);
    expect(store.readDraft(today), isNull);
    expect(t.input('area-sport-note'), isEmpty);
    expect(t.widget<Text>(_key('counter-value')).data, '2');
    await t.calendar();
    expect(_key('calendar-mark-${_date(today)}'), findsNothing);
  });

  for (final language in ['uk', 'de', 'ar']) {
    testWidgets(
      'Compact iPhone autosaves and clears with keyboard open in $language',
      (t) async {
        store.setLanguage(language);
        t.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await open(t, size: const Size(320, 568));
        await t.fill('day-note', '🌙');
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        expect(t.testTextInput.isVisible, isTrue);
        _expectNoSaveControls();
        expect(store.readBetween(today, today)[today]!.note, '🌙');
        t.testTextInput.enterText('🌙✨');
        expect(store.readBetween(today, today)[today]!.note, '🌙✨');
        await t.pump();
        expect(t.testTextInput.isVisible, isTrue);
        t.testTextInput.enterText('');
        expect(store.readBetween(today, today), isEmpty);
        await t.pump();
        expect(t.testTextInput.isVisible, isTrue);
        expect(_key('confirm-delete-day'), findsNothing);
        expect(store.readDraft(today), isNull);
        _expectNoSaveControls();
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        await restart(t);
        expect(t.input('day-note'), isEmpty);
        expect(store.readBetween(today, today), isEmpty);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets(
    'Deleting via the menu requires confirmation and keeps private data',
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
