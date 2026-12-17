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
    file = () async => {'id': _custom, 'label': 'Моя мелодія'};
    messenger.setMockMethodCallHandler(alertsChannel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'sync':
          return 'unset';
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
    await t.choose('tab-3');
    await t.choose('settings-sounds');
  }

  testWidgets(
    'Preview ends after native duration and groups stay independent',
    (t) async {
      await open(t);
      await t.choose('sound-group-task');
      await t.choose('sound-preview-dew');
      expect(calls.last.method, 'preview');
      expect(calls.last.arguments['sound'], 'dew');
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
      expect(calls.last.arguments['sound'], _custom);
      await t.choose('sound-delete-$_custom');
      expect(store.soundFor('reminder'), _custom);
      await t.choose('sound-delete-confirm');
      expect(store.customSounds, isEmpty);
      expect(store.soundFor('task'), isNull);
      expect(store.soundFor('reminder'), isNull);
      expect(calls.last.method, 'deleteSound');
      expect(calls.last.arguments['sound'], _custom);
    },
  );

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
