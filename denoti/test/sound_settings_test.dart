import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _custom = 'custom_12345678-1234-1234-1234-123456789abc.wav';

extension on WidgetTester {
  Future<void> choose(String id) async {
    final item = find.byKey(ValueKey(id));
    if (item.evaluate().isEmpty) {
      await scrollUntilVisible(
        item,
        180,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 10,
      );
    }
    expect(item, findsOneWidget, reason: id);
    if (item.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(item), alignment: .5);
      await pumpAndSettle();
    }
    await tap(item);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late List<MethodCall> calls;
  late Future<Object?> Function() file;
  late String permission;
  late bool allowDeletion;

  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
    await installSoundsForTest(messenger);
  });

  setUp(() {
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    calls = [];
    permission = 'unset';
    allowDeletion = true;
    file = () async => {'id': _custom, 'label': 'Моя мелодія'};
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'sync':
          return permission;
        case 'deleteSound':
          if (!allowDeletion) throw PlatformException(code: 'invalid');
          return true;
        case 'preview':
          return 1500;
        case 'importSound':
          return file();
        default:
          return true;
      }
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(alertsChannel, null);
      store.close();
    });
  });

  Future<void> open(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.choose('tab-4');
    await t.choose('settings-sounds');
  }

  testWidgets(
    'Preview ends after native duration and groups stay independent',
    (t) async {
      await open(t);
      await t.choose('sound-group-task');
      await t.choose('sound-preview-dew');
      expect(calls.last.method, 'preview');
      expect(calls.last.arguments, {'sound': 'dew'});
      expect(find.byIcon(Icons.stop_circle_outlined), findsOneWidget);
      await t.pump(const Duration(milliseconds: 1600));
      expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
      expect(store.soundFor('task'), isNull);
      await t.choose('sound-item-dew');
      await t.choose('sound-group-reminder');
      await t.choose('sound-item-silent');
      await t.choose('sound-group-journal');
      await t.choose('sound-item-orbit');
      await t.choose('sound-group-goal');
      await t.choose('sound-item-dew');
      await t.choose('sound-group-cycle');
      await t.choose('sound-item-tide');
      await t.choose('sound-group-area:sport');
      await t.choose('sound-item-chime');
      expect(store.soundFor('task'), 'dew');
      expect(store.soundFor('reminder'), 'silent');
      expect(store.soundFor('cycle'), 'tide');
      expect(store.soundFor('journal'), 'orbit');
      expect(store.soundFor('goal'), 'dew');
      expect(store.soundFor('area:sport'), 'chime');
      await t.choose('sound-group-area:sport');
      await t.choose('sound-item-inherit');
      expect(store.soundFor('area:sport'), isNull);
      expect(
        calls
            .where((c) => c.method == 'sync')
            .every((c) => c.arguments['requestPermission'] == false),
        isTrue,
      );
    },
  );

  testWidgets(
    'Alarm audition is separate from selecting a sound or leaving the picker',
    (t) async {
      store
        ..setSound('alarm', 'dew')
        ..addSound(_custom, 'Ліс');
      await open(t);
      await t.choose('sound-group-alarm');
      expect(find.byKey(const ValueKey('sound-item-silent')), findsNothing);
      expect(find.byKey(const ValueKey('sound-preview-system')), findsNothing);
      final preview = find.byKey(const ValueKey('sound-preview-orbit'));
      final select = find.byKey(const ValueKey('sound-item-orbit'));
      expect(t.getRect(preview).overlaps(t.getRect(select)), isFalse);
      await t.choose('sound-preview-orbit');
      expect(calls.last.method, 'preview');
      expect(calls.last.arguments, {'sound': 'orbit', 'alarm': true});
      expect(store.soundFor('alarm'), 'dew');
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('sound-item-dew')),
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip(StringsUk().alarmStop), findsOneWidget);
      await t.choose('sound-preview-orbit');
      expect(calls.last.method, 'stopPreview');
      expect(find.byIcon(Icons.stop_circle_outlined), findsNothing);
      await t.choose('sound-preview-tide');
      await t.choose('sounds-back');
      expect(calls.last.method, 'stopPreview');
      expect(store.soundFor('alarm'), 'dew');

      await t.choose('sound-group-alarm');
      await t.choose('sound-preview-$_custom');
      expect(calls.last.arguments, {'sound': _custom, 'alarm': true});
      await t.choose('sound-item-chime');
      expect(store.soundFor('alarm'), 'chime');
      expect(store.soundFor('task'), isNull);
      expect(calls.where((c) => c.method == 'preview'), hasLength(3));
      expect(calls.where((c) => c.method == 'installSounds'), isEmpty);
    },
  );

  testWidgets(
    'Import assigns only the current group, reuse and delete reset both groups',
    (t) async {
      await open(t);
      await t.choose('sound-group-reminder');
      await t.choose('sound-import');
      expect(store.soundFor('reminder'), _custom);
      expect(store.customSounds, {_custom: 'Моя мелодія'});
      expect(store.soundFor('task'), isNull);
      await t.choose('sound-group-task');
      await t.choose('sound-item-$_custom');
      expect(store.soundFor('task'), _custom);
      await t.choose('sound-preview-$_custom');
      expect(calls.last.arguments, {'sound': _custom});
      await t.choose('sound-delete-$_custom');
      expect(store.soundFor('reminder'), _custom);
      await t.choose('sound-delete-confirm');
      expect(store.customSounds, isEmpty);
      expect(store.soundFor('task'), isNull);
      expect(store.soundFor('reminder'), isNull);
      final deletion = calls.singleWhere(
        (call) => call.method == 'deleteSound',
      );
      expect(deletion.arguments['sound'], _custom);
      expect(calls.last.method, 'sync');
    },
  );

  testWidgets(
    'A failed deletion can be retried and queued sounds inherit again',
    (t) async {
      final now = DateTime.now();
      store
        ..addSound(_custom, 'Ліс')
        ..setSound('area:sport', 'chime')
        ..setSound('reminder', 'dew')
        ..addReminder(
          ReminderDraft(
            title: 'Розминка',
            areaId: 'sport',
            sound: _custom,
            start: DateTime(now.year, now.month, now.day + 1),
            times: [540, 1080],
            rule: Recurrence(unit: RepeatUnit.once),
          ),
        );
      permission = 'ok';
      allowDeletion = false;
      await open(t);
      calls.clear();
      await t.choose('sound-delete-$_custom');
      await t.choose('sound-delete-confirm');
      expect(find.text(StringsUk().soundRemoveFailed), findsOneWidget);
      expect(store.customSounds, {_custom: 'Ліс'});
      expect(store.reminders().single.draft.sound, _custom);
      expect(calls.where((c) => c.method == 'sync'), isEmpty);

      allowDeletion = true;
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      await t.choose('sound-delete-$_custom');
      await t.choose('sound-delete-confirm');
      expect(store.customSounds, isEmpty);
      expect(store.reminders().single.draft.sound, isNull);
      final updated = calls.singleWhere((c) => c.method == 'sync').arguments;
      expect(updated['requestPermission'], isFalse);
      expect((updated['alerts'] as List).map((a) => a['sound']), [
        'chime',
        'chime',
      ]);
    },
  );

  testWidgets('Denied permission opens settings and refreshes on resume', (
    t,
  ) async {
    final now = DateTime.now();
    store.addReminder(
      ReminderDraft(
        title: 'Розминка',
        start: DateTime(now.year, now.month, now.day + 1),
        times: [540, 1080],
        rule: Recurrence(unit: RepeatUnit.day, count: 6),
      ),
    );
    permission = 'denied';
    await open(t);
    expect(find.text(StringsUk().alertDenied), findsWidgets);
    await t.choose('notifications-permission');
    expect(calls.last.method, 'settings');
    expect(store.reminders().single.paused, isFalse);

    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    permission = 'ok';
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text(StringsUk().alertEnabled), findsOneWidget);
    final updates = calls.where((c) => c.method == 'sync');
    expect(
      updates.every((c) => c.arguments['requestPermission'] == false),
      isTrue,
    );
    expect(updates.last.arguments['alerts'], hasLength(6));
  });

  testWidgets('Cancel and overlong audio preserve existing setting', (t) async {
    store.setSound('task', 'orbit');
    await open(t);
    await t.choose('sound-group-task');
    file = () async => null;
    await t.choose('sound-import');
    file = () async => throw PlatformException(code: 'tooLong');
    await t.choose('sound-import');
    expect(find.text(StringsUk().soundLimit), findsOneWidget);
    expect(store.customSounds, isEmpty);
    expect(store.soundFor('task'), 'orbit');
    expect(calls.where((c) => c.method == 'deleteSound'), isEmpty);
  });
}

Future<void> installSoundsForTest(TestDefaultBinaryMessenger messenger) async {
  messenger.setMockMethodCallHandler(alertsChannel, (_) async => true);
  await installSounds();
  messenger.setMockMethodCallHandler(alertsChannel, null);
}
