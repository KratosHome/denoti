import 'dart:async';

import 'package:denoti/data/alarm_schedule.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final control = _key(key);
    expect(control, findsOneWidget, reason: key);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: key);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> follow(List<String> keys) async {
    for (final key in keys) {
      await choose(key);
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late DateTime yesterday, tomorrow;
  final syncs = <Map>[];
  final controls = <Map>[];
  final previews = <Map>[];
  final audio = <String>[];
  Completer<int>? delayed;
  final snoozes = <String, int>{};
  late String status, mode;

  setUpAll(() async {
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    final now = DateTime.now();
    yesterday = DateTime(now.year, now.month, now.day - 1);
    tomorrow = DateTime(now.year, now.month, now.day + 1);
    mode = 'alarm';
    status = 'ok';
    syncs.clear();
    controls.clear();
    previews.clear();
    audio.clear();
    delayed = null;
    snoozes.clear();
    messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
      switch (call.method) {
        case 'sync':
          syncs.add(call.arguments as Map);
        case 'control':
          controls.add(call.arguments as Map);
          snoozes.remove(call.arguments['id'].toString());
          return true;
      }
      return {
        'mode': mode,
        'status': status,
        'snoozed': snoozes,
        'ringing': <int>[],
      };
    });
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      if (call.method == 'sync') return 'ok';
      audio.add(call.method);
      if (call.method == 'preview') {
        previews.add(call.arguments as Map);
        return delayed?.future ?? 5000;
      }
      return true;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alarmsChannel, null);
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  Future<Strings> open(
    WidgetTester t, {
    Size size = const Size(390, 844),
    String language = 'uk',
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    store.setLanguage(language);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.follow(['tab-1', 'plans-alarms']);
    return Strings.of(t.element(_key('plans-alarms')));
  }

  List pending() => syncs.last['alarms'] as List;

  const device = 'macOS · A12B34';
  Future<(JournalTestClient, JournalTestClient)> openSyncedPlans(
    WidgetTester t,
  ) async {
    final local = SyncChange.uuid(), peer = SyncChange.uuid();
    final phone = JournalTestClient(local, peer)
      ..reminders = true
      ..alarms = true;
    final mac = JournalTestClient(peer, local)
      ..reminders = true
      ..alarms = true;
    mac.store.setSound('alarm', 'dew');
    await phone.sync.enable();
    await mac.sync.enable();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: PlansPage(
            store: phone.store,
            today: DateUtils.dateOnly(DateTime.now()),
            active: true,
            areaRevision: 0,
            alarmSync: phone.sync,
            alarmPeers: {peer: device},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.follow(['plans-alarms', 'alarm-add']);
    return (phone, mac);
  }

  testWidgets(
    'A narrow iPhone creates and edits an alarm that rings only on the Mac',
    (t) async {
      final (phone, mac) = await openSyncedPlans(t);
      final peer = mac.id;
      expect(_key('alarm-sound'), findsOneWidget);
      await t.enterText(_key('alarm-title'), 'Підйом');
      await t.choose('alarm-device');
      expect(find.text(device), findsOneWidget);
      await t.choose('alarm-device-$peer');
      expect(_key('alarm-sound'), findsNothing);
      await t.choose('alarm-save');
      final alarm = phone.store.alarms().single;
      expect(alarm.ringOn, peer);
      expect(phone.store.shouldRingAlarm(alarm), isFalse);
      expect(find.textContaining(device), findsOneWidget);
      expect(_key('alarm-check'), findsNothing);
      await phone.send(mac);
      final owner = mac.store.alarms().single;
      expect(mac.store.shouldRingAlarm(owner), isTrue);
      expect(owner.draft.title, 'Підйом');
      expect(alarmSound(mac.store, owner.draft), 'dew');

      await t.choose('alarm-open-${alarm.id}');
      expect(_key('alarm-sound'), findsNothing);
      await t.enterText(_key('alarm-title'), 'Ранкова кава');
      await t.follow(['alarm-snooze', 'alarm-save']);
      expect(phone.store.alarms().single.ringOn, peer);
      await phone.send(mac);
      final edited = mac.store.alarms().single;
      expect(edited.id, owner.id);
      expect(edited.draft.title, 'Ранкова кава');
      expect(edited.draft.snooze, isFalse);
      expect(mac.store.shouldRingAlarm(edited), isTrue);
      expect(plannedAlarms(phone.store, DateTime.now()), isEmpty);
      await t.choose('alarm-toggle-${alarm.id}');
      await phone.send(mac);
      expect(mac.store.alarms().single.paused, isTrue);
      await t.choose('alarm-toggle-${alarm.id}');
      await phone.send(mac);
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isTrue);
      expect(phone.store.shouldRingAlarm(phone.store.alarms().single), isFalse);
      expect(syncs, isNotEmpty);
      for (final call in syncs) {
        expect(call['requestPermission'], isFalse);
        expect(call['alarms'], isEmpty);
        expect(call['activeIds'], isEmpty);
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'A failed local cancellation keeps the Mac silent until it is confirmed',
    (t) async {
      final (phone, mac) = await openSyncedPlans(t);
      await t.choose('alarm-save');
      final id = phone.store.alarms().single.id;
      expect(pending().single['id'], id);
      await phone.send(mac);
      expect(mac.store.shouldRingAlarm(mac.store.alarms().single), isFalse);
      await t.follow([
        'alarm-open-$id',
        'alarm-device',
        'alarm-device-${mac.id}',
      ]);
      status = 'error';
      await t.choose('alarm-save');
      expect(syncs.last['cancelIds'], [id]);
      expect(syncs.last['requestPermission'], isFalse);
      expect(pending(), isEmpty);
      expect(phone.store.alarms().single.transferPending, isTrue);
      await phone.send(mac);
      expect(plannedAlarms(mac.store, DateTime.now()), isEmpty);

      status = 'ok';
      final s = Strings.of(t.element(_key('plans-alarms')));
      await alarmsFor(phone.store).refresh(s);
      await t.pumpAndSettle();
      expect(syncs.last['cancelIds'], [id]);
      expect(phone.store.alarms().single.transferPending, isFalse);
      await phone.send(mac);
      expect(plannedAlarms(mac.store, DateTime.now()), hasLength(1));
      expect(plannedAlarms(phone.store, DateTime.now()), isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Create, change hour, choose sound, pause, edit, resume and delete',
    (t) async {
      final s = await open(t);
      expect(find.text(s.alarmEmpty), findsOneWidget);
      await t.choose('alarm-add');
      expect(find.text(s.alarmWake), findsOneWidget);
      await t.drag(_key('alarm-hour'), const Offset(0, -59));
      await t.pumpAndSettle();
      await t.enterText(_key('alarm-title'), 'Прокидатися раніше');
      await t.follow([
        'alarm-repeat',
        'repeat-preset-daily',
        'repeat-apply',
        'alarm-sound',
      ]);
      expect(_key('sound-item-silent'), findsNothing);
      await t.follow(['sound-item-dew', 'alarm-test', 'alarm-snooze']);
      expect(previews, [
        {'sound': 'dew', 'alarm': true},
      ]);
      expect(syncs.any((call) => call['requestPermission'] == true), isFalse);
      await t.choose('alarm-save');
      final item = store.alarms().single;
      expect(item.draft.title, 'Прокидатися раніше');
      expect(item.draft.minutes, isNot(420));
      expect(item.draft.snooze, isFalse);
      expect(item.draft.rule.unit, RepeatUnit.day);
      expect(item.draft.sound, 'dew');
      expect(pending().single['weekdays'], [1, 2, 3, 4, 5, 6, 7]);
      expect(pending().single['sound'], 'dew');
      expect(audio, isNot(contains('installSounds')));
      expect(syncs.last['requestPermission'], isTrue);
      await t.choose('alarm-toggle-${item.id}');
      expect(store.alarms().single.paused, isTrue);
      expect(pending(), isEmpty);
      expect(syncs.last['cancelIds'], [item.id]);
      expect(syncs.last['requestPermission'], isFalse);
      await t.choose('alarm-open-${item.id}');
      await t.enterText(_key('alarm-title'), 'Підйом');
      await t.follow([
        'alarm-snooze',
        'alarm-sound',
        'sound-item-inherit',
        'alarm-save',
      ]);
      final edited = store.alarms().single;
      expect(edited.paused, isTrue);
      expect(edited.draft.snooze, isTrue);
      expect(edited.draft.sound, isNull);
      expect(edited.draft.title, 'Підйом');
      expect(pending(), isEmpty);
      await t.choose('alarm-toggle-${item.id}');
      expect(pending().single['body'], 'Підйом');
      await t.follow(['alarm-open-${item.id}', 'alarm-delete']);
      expect(store.alarms(), isNotEmpty);
      await t.choose('alarm-confirm-delete');
      expect(store.alarms(), isEmpty);
      expect(syncs.last['cancelIds'], [item.id]);
      expect(pending(), isEmpty);
      expect(syncs.last['requestPermission'], isFalse);
    },
  );

  testWidgets(
    'Editor stops long previews on a second tap, navigation and disposal',
    (t) async {
      store.setSound('alarm', 'chime');
      final s = await open(t, size: const Size(320, 568));
      await t.follow(['alarm-add', 'alarm-test']);
      expect(previews.single, {'sound': 'chime', 'alarm': true});
      expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
      expect(find.byTooltip(s.alarmStop), findsOneWidget);
      await t.choose('alarm-test');
      expect(audio, ['preview', 'stopPreview']);
      expect(find.byTooltip(s.alarmTest), findsOneWidget);

      await t.choose('alarm-test');
      await t.pump(const Duration(seconds: 5));
      expect(find.byTooltip(s.alarmTest), findsOneWidget);
      await t.follow(['alarm-test', 'alarm-sound']);
      expect(audio.last, 'stopPreview');
      expect(_key('sound-preview-system'), findsNothing);
      expect(_key('sound-preview-inherit'), findsNothing);
      await t.choose('sound-preview-orbit');
      expect(previews.last, {'sound': 'orbit', 'alarm': true});
      await t.choose('sound-item-tide');
      expect(audio.last, 'stopPreview');
      expect(store.soundFor('alarm'), 'chime');
      await t.choose('alarm-test');
      expect(previews.last, {'sound': 'tide', 'alarm': true});
      await t.choose('repeat-back');
      expect(audio.last, 'stopPreview');
      expect(audio, isNot(contains('installSounds')));
      expect(store.alarms(), isEmpty);
    },
  );

  testWidgets('A late duration cannot end the next editor preview', (t) async {
    store.setSound('alarm', 'dew');
    final s = await open(t);
    final first = delayed = Completer<int>();
    await t.follow(['alarm-add', 'alarm-test', 'alarm-test']);
    delayed = null;
    await t.choose('alarm-test');
    first.complete(10);
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip(s.alarmStop), findsOneWidget);
    await t.choose('alarm-repeat');
    expect(audio, ['preview', 'stopPreview', 'preview', 'stopPreview']);
    await t.follow(['repeat-back', 'repeat-back']);
  });

  testWidgets(
    'Expired one-off can be rearmed, completed series requires editing',
    (t) async {
      final id = store.addAlarm(
        AlarmDraft(
          title: 'Разовий',
          minutes: 480,
          start: yesterday,
          rule: Recurrence(unit: RepeatUnit.once),
        ),
      );
      store.pauseAlarm(id, true);
      final series = store.addAlarm(
        AlarmDraft(
          title: 'Коротка серія',
          minutes: 570,
          start: yesterday,
          rule: Recurrence(unit: RepeatUnit.day, count: 1),
        ),
      );
      final s = await open(t, size: const Size(320, 568));
      expect(_key('alarm-toggle-$series'), findsNothing);
      await t.choose('alarm-open-$series');
      expect(find.text(s.alarmPast), findsOneWidget);
      expect(t.widget<FilledButton>(_key('alarm-save')).enabled, isFalse);
      await t.follow(['repeat-back', 'alarm-toggle-$id']);
      final item = store.alarms().firstWhere((item) => item.id == id);
      final next = nextAlarm(item.draft, DateTime.now());
      expect(item.paused, isFalse);
      expect(next, isNotNull);
      expect(next!.hour, 8);
      expect(pending().single['id'], id);
    },
  );

  testWidgets('Snoozing a finished one-off keeps the countdown cancellable', (
    t,
  ) async {
    final id = store.addAlarm(
      AlarmDraft(
        title: 'Читання',
        minutes: 720,
        start: yesterday,
        rule: Recurrence(unit: RepeatUnit.once),
      ),
    );
    snoozes['$id'] = DateTime.now()
        .add(const Duration(minutes: 10))
        .millisecondsSinceEpoch;
    final s = await open(t);
    expect(find.text(s.alarmSnoozed), findsOneWidget);
    expect(_key('alarm-cancel-snooze-$id'), findsOneWidget);
    await t.choose('alarm-cancel-snooze-$id');
    expect(controls.single, {'action': 'stop', 'id': id});
    expect(find.text(s.alarmSnoozed), findsNothing);
    expect(store.alarms().single.paused, isFalse);
    expect(nextAlarm(store.alarms().single.draft, DateTime.now()), isNull);
  });

  testWidgets('Denial keeps the alarm and cancellation never prompts', (
    t,
  ) async {
    status = 'denied';
    final s = await open(t);
    await t.choose('alarm-add-inline');
    await t.enterText(_key('alarm-title'), '  ');
    await t.choose('alarm-save');
    expect(find.text(s.emptyName), findsOneWidget);
    await t.choose('repeat-back');
    expect(store.alarms(), isEmpty);
    expect(syncs.any((c) => c['requestPermission'] == true), isFalse);
    await t.follow(['alarm-add', 'alarm-save']);
    expect(store.alarms().single.draft.rule.weekdays, {1, 2, 3, 4, 5});
    expect(find.text(s.alarmDenied), findsWidgets);
    expect(find.text(s.alertOff), findsOneWidget);
    expect(syncs.last['requestPermission'], isTrue);
  });

  testWidgets(
    'macOS fallback labels use reminder terminology and render in RTL',
    (t) async {
      mode = 'reminder';
      final id = store.addAlarm(
        AlarmDraft(
          title: 'مدرسة',
          minutes: 480,
          start: tomorrow,
          rule: Recurrence(unit: RepeatUnit.day),
        ),
      );
      final s = await open(t, language: 'ar', size: const Size(320, 568));
      expect(find.text(s.alarmFallback), findsOneWidget);
      expect(find.text(s.nextAlert), findsOneWidget);
      await t.choose('alarm-open-$id');
      expect(find.text(s.editReminder), findsOneWidget);
      await t.follow([
        'alarm-repeat',
        'repeat-preset-weekends',
        'repeat-apply',
        'alarm-save',
      ]);
      expect(store.alarms().single.draft.rule.weekdays, {6, 7});
      expect(pending().every((e) => (e['weekdays'] as List).isEmpty), isTrue);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Only saving a trial schedules one real alarm with its chosen sound',
    (t) async {
      final s = await open(t);
      await t.choose('alarm-trial');
      expect(find.text(s.alarmTrialHint), findsOneWidget);
      expect(find.text(s.alarmHapticsSystem), findsOneWidget);
      expect(_key('alarm-repeat'), findsNothing);
      expect(_key('alarm-title'), findsNothing);
      await t.choose('repeat-back');
      expect(store.alarms(), isEmpty);
      expect(syncs.any((call) => call['requestPermission'] == true), isFalse);
      await t.follow([
        'alarm-trial',
        'alarm-sound',
        'sound-item-orbit',
        'alarm-save',
      ]);
      final trial = store.alarms().single.draft;
      expect(trial.rule.unit, RepeatUnit.once);
      expect(trial.snooze, isFalse);
      expect(trial.title, s.alarmTrial);
      expect(syncs.last['requestPermission'], isTrue);
      expect(pending().single['sound'], 'orbit');
      expect(pending().single['weekdays'], isEmpty);
      final delta = nextAlarm(
        trial,
        DateTime.now(),
      )!.difference(DateTime.now());
      expect(delta.inSeconds, inInclusiveRange(1, 120));
    },
  );

  testWidgets(
    'Mac explains Focus and sleep and sends one standard test notification',
    (t) async {
      mode = 'reminder';
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        final s = await open(t);
        expect(find.text(s.alarmMacNotice), findsOneWidget);
        await t.choose('alarm-trial');
        expect(find.text(s.alarmTrialFallback), findsOneWidget);
        expect(find.text(s.alarmHapticsSystem), findsNothing);
        await t.follow(['alarm-snooze', 'alarm-save']);
        expect(pending().single['snooze'], isTrue);
        expect(pending().single['body'], s.alarmTrial);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets('Preview can snooze and close without changing alarms', (
    t,
  ) async {
    store.addAlarm(
      AlarmDraft(
        title: 'Прокинутися',
        minutes: 420,
        start: tomorrow,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    final s = await open(t);
    final before = syncs.length;
    await t.choose('alarm-check');
    expect(find.text('${s.alarmPreview} · ${s.alarm}'), findsOneWidget);
    expect(previews.single, {'sound': 'system', 'alarm': true});
    await t.choose('alarm-ring-snooze');
    expect(find.text('${s.alarmPreview} · ${s.alarmSnoozed}'), findsOneWidget);
    expect(_key('alarm-ring-snooze'), findsNothing);
    await t.choose('alarm-ring-stop');
    expect(controls, isEmpty);
    expect(snoozes, isEmpty);
    expect(syncs, hasLength(before));
  });

  testWidgets('Manual 24h input and a new one-off use the nearest future day', (
    t,
  ) async {
    final s = await open(t);
    await t.follow(['alarm-add', 'alarm-minute']);
    await t.enterText(find.byType(TextField).at(0), '00');
    await t.enterText(find.byType(TextField).at(1), '00');
    await t.tap(find.text(s.done));
    await t.pumpAndSettle();
    await t.follow([
      'alarm-repeat',
      'repeat-preset-none',
      'repeat-apply',
      'alarm-save',
    ]);
    final draft = store.alarms().single.draft;
    expect(draft.minutes, 0);
    expect(draft.rule.unit, RepeatUnit.once);
    expect(DateUtils.isSameDay(draft.start, tomorrow), isTrue);
    expect(pending().single['id'], store.alarms().single.id);
  });
}
