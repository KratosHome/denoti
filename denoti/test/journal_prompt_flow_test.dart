import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_en.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _navigation = MethodChannel('app.denoti.journal/navigation');
const _protection = MethodChannel('test.denoti.journal.protection');
Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: id);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: id);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> follow(List<String> steps) async {
    for (final id in steps) {
      await choose(id);
    }
  }

  Future<void> open(
    JournalStore store, {
    Size size = const Size(402, 874),
    bool locked = false,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpWidget(
      locked
          ? Denoti(store: store, protectionChannel: _protection)
          : Denoti(store: store),
    );
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final s = StringsUk();
  final syncs = <Map<Object?, Object?>>[];
  late JournalStore store;
  late String permission;
  String? preview;
  bool requested() => syncs.any((call) => call['requestPermission'] == true);
  List<Map<Object?, Object?>> pending() =>
      (syncs.last['alerts'] as List).cast<Map<Object?, Object?>>();

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });
  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    syncs.clear();
    permission = 'unset';
    preview = null;
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      switch (call.method) {
        case 'sync':
          final args = call.arguments as Map<Object?, Object?>;
          syncs.add(args);
          if (args['requestPermission'] == true && permission == 'unset') {
            permission = 'ok';
          }
          return permission;
        case 'status':
          return permission;
        case 'preview':
          preview = call.arguments['sound'] as String;
          return 2500;
        case 'stopPreview':
          preview = null;
          return true;
        default:
          return true;
      }
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      messenger.setMockMethodCallHandler(_navigation, null);
      messenger.setMockMethodCallHandler(_protection, null);
      store.close();
    });
  });

  testWidgets('Settings and Plans edit one schedule with four weekday slots', (
    t,
  ) async {
    await t.open(store);
    await t.follow([
      'tab-4',
      'settings-journal',
      'journal-morning',
      'journal-noon',
      'journal-evening',
      'journal-custom',
    ]);
    expect(syncEditors(store).value, 1);
    expect(find.text(s.journalPromptBody), findsOneWidget);
    await t.follow([
      'journal-apply',
      'journal-weekday-6',
      'journal-weekday-7',
      'journal-sound',
      'sound-item-silent',
      'journal-skip-saved',
    ]);
    expect(find.text(s.journalPromptBody), findsOneWidget);
    expect(requested(), isFalse);
    expect(store.journalReminder.enabled, isFalse);
    await t.choose('journal-save');
    expect(syncEditors(store).value, 0);
    expect(requested(), isTrue);
    final saved = store.journalReminder;
    expect(saved.times, [480, 780, 1110, 1260]);
    expect(saved.weekdays, 31);
    expect(saved.skipSaved, isTrue);
    expect(store.soundFor('journal'), 'silent');
    expect(store.soundFor('reminder'), isNull);
    expect(store.reminders(), isEmpty);
    final alerts = pending();
    expect(alerts, isNotEmpty);
    expect(alerts.map((item) => item['id']).toSet(), hasLength(alerts.length));
    final slots = <int>{};
    for (final item in alerts) {
      final date = (item['date'] as List).cast<int>();
      expect(DateTime(date[0], date[1], date[2]).weekday, lessThan(6));
      slots.add(date[3] * 60 + date[4]);
      expect(item['id'], startsWith('denoti.journal.'));
      expect(item['body'], s.journalPromptBody);
      expect(item['sound'], 'silent');
    }
    expect(slots, unorderedEquals(saved.times));

    syncs.clear();
    await t.follow([
      'tab-1',
      'plans-reminders',
      'plans-journal',
      'journal-morning',
      'journal-noon',
      'journal-evening',
      'journal-custom-toggle',
      'journal-save',
    ]);
    expect(store.journalReminder.enabled, isFalse);
    expect(pending(), isEmpty);
    expect(requested(), isFalse);
  });

  testWidgets('Cancelling edits preserves the original schedule and sound', (
    t,
  ) async {
    const sound = 'custom_12345678-1234-1234-1234-123456789abc.wav';
    store.addSound(sound, 'Дощ');
    store.setJournalReminder(
      const JournalReminder(morning: true),
      sound: 'system',
    );
    await t.open(store, size: const Size(320, 568));
    await t.follow([
      'tab-1',
      'plans-reminders',
      'plans-journal',
      'journal-evening',
      'journal-sound',
      'sound-preview-$sound',
    ]);
    expect(preview, sound);
    await t.choose('sound-item-$sound');
    expect(preview, isNull);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(_key('plans-journal'), findsOneWidget);
    expect(store.journalReminder.times, [480]);
    expect(store.soundFor('journal'), 'system');
    expect(requested(), isFalse);
  });

  testWidgets(
    'A denied permission keeps overlapping times editable with one alert per day',
    (t) async {
      permission = 'denied';
      store.setJournalReminder(
        const JournalReminder(evening: true, custom: true, customMinutes: 1260),
        sound: 'silent',
      );
      await t.open(store);
      await t.follow(['tab-4', 'settings-journal']);
      expect(_key('journal-permission'), findsOneWidget);
      expect(find.text(s.alertDenied), findsWidgets);
      expect(find.text(s.journalSameTime), findsOneWidget);
      await t.follow(['journal-weekday-7', 'journal-save']);
      expect(store.journalReminder.weekdays, 63);
      expect(store.journalReminder.custom, isTrue);
      expect(store.journalReminder.evening, isTrue);
      final dates = pending().map((item) => (item['date'] as List).join('-'));
      expect(dates, isNotEmpty);
      expect(dates.toSet(), hasLength(dates.length));
    },
  );

  testWidgets(
    'The compact RTL time picker changes single minutes and requires a weekday',
    (t) async {
      store
        ..setLanguage('ar')
        ..setJournalReminder(
          const JournalReminder(weekdays: 1),
          sound: 'silent',
        );
      await t.open(store, size: const Size(320, 568));
      await t.follow(['tab-4', 'settings-journal', 'journal-custom']);
      final minute = _key('journal-minute');
      final wheel = t.widget<ListWheelScrollView>(minute);
      await t.tapAt(t.getCenter(minute) + Offset(0, wheel.itemExtent));
      await t.pumpAndSettle();
      await t.follow(['journal-apply', 'journal-weekday-1']);
      expect(t.widget<FilledButton>(_key('journal-save')).enabled, isFalse);
      expect(requested(), isFalse);
      await t.follow(['journal-weekday-3', 'journal-save']);
      expect(store.journalReminder.weekdays, 4);
      expect(store.journalReminder.times, [1111]);
      final date = (pending().first['date'] as List).cast<int>();
      expect(DateTime(date[0], date[1], date[2]).weekday, DateTime.wednesday);
      expect(date.skip(3), [18, 31]);
    },
  );

  testWidgets(
    'Autosaving and deleting today refill the queue, language changes update its text',
    (t) async {
      permission = 'ok';
      store.setJournalReminder(
        const JournalReminder(
          custom: true,
          customMinutes: 1439,
          skipSaved: true,
        ),
        sound: 'silent',
      );
      await t.open(store);
      final now = DateTime.now();
      final today = [now.year, now.month, now.day];
      final tomorrow = DateUtils.addDaysToDate(now, 1);
      List<int> firstDay() =>
          (pending().first['date'] as List).cast<int>().sublist(0, 3);
      if (now.hour != 23 || now.minute != 59) expect(firstDay(), today);
      syncs.clear();
      await t.enterText(_key('day-note'), 'Особистий текст');
      await t.pumpAndSettle();
      expect(firstDay(), [tomorrow.year, tomorrow.month, tomorrow.day]);
      expect(pending().first['body'], s.journalPromptBody);
      syncs.clear();
      await t.enterText(_key('day-note'), 'Особистий текст і продовження');
      await t.pumpAndSettle();
      expect(syncs, isEmpty);
      await t.pump(const Duration(seconds: 3));
      await t.pumpAndSettle();
      syncs.clear();
      await t.follow(['day-actions', 'delete-day', 'confirm-delete-day']);
      final after = DateTime.now();
      if (after.hour != 23 || after.minute != 59) expect(firstDay(), today);
      await t.follow(['tab-4', 'settings-language', 'language-en']);
      expect(pending().first['body'], StringsEn().journalPromptBody);
      expect(requested(), isFalse);
    },
  );

  testWidgets(
    'Journal taps wait for unlock, show today and preserve yesterday’s draft',
    (t) async {
      String? pendingTap;
      messenger.setMockMethodCallHandler(_navigation, (call) async {
        final result = pendingTap;
        pendingTap = null;
        return result;
      });
      messenger.setMockMethodCallHandler(
        _protection,
        (call) async => {
          'enabled': true,
          'accepted': true,
          'kind': 'none',
          'biometric': false,
          'delay': 0,
          'retryAfter': 0,
        },
      );
      Future<void> unlock() async {
        await t.enterText(_key('protection-password'), 'Зимовий день');
        await t.pumpAndSettle();
        await t.choose('protection-open');
      }

      await t.open(store, locked: true);
      await unlock();
      const today = 'Сьогоднішня нотатка';
      const yesterday = 'Вчорашня нотатка';
      await t.enterText(_key('day-note'), today);
      await t.pumpAndSettle();
      await t.choose('day-1');
      await t.enterText(_key('day-note'), yesterday);
      await t.pumpAndSettle();
      await t.choose('tab-1');
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      await t.pump();
      pendingTap = 'journal';
      await messenger.handlePlatformMessage(
        _navigation.name,
        _navigation.codec.encodeMethodCall(const MethodCall('pending')),
        null,
      );
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(pendingTap, 'journal');
      expect(_key('protection-password'), findsOneWidget);
      await unlock();
      expect(pendingTap, isNull);
      expect(find.text(today), findsOneWidget);
      await t.choose('day-1');
      expect(find.text(yesterday), findsOneWidget);
    },
  );
}
