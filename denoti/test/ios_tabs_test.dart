import 'dart:async';

import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_ar.dart';
import 'package:denoti/l10n/generated/strings_en.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/tabs.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const views = SystemChannels.platform_views;
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  late Completer<void> created;
  late MethodChannel tabs;
  late Map creation;
  final updates = <Map>[];
  final selections = <int>[];

  MethodChannel listen(int id) {
    final channel = MethodChannel('app.denoti.journal/tabs/$id');
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'update');
      updates.add(call.arguments as Map);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    return channel;
  }

  setUp(() {
    updates.clear();
    selections.clear();
    messenger.setMockMethodCallHandler(views, (call) async {
      if (call.method != 'create') return null;
      created = Completer<void>();
      final args = call.arguments as Map;
      expect(args['viewType'], 'app.denoti.journal/tabs');
      tabs = listen(args['id'] as int);
      final bytes = args['params'] as Uint8List;
      creation = const StandardMessageCodec().decodeMessage(
        ByteData.sublistView(bytes),
      ) as Map;
      await created.future;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(views, null));
  });

  Widget bar({
    int index = 0,
    Strings? strings,
    AppTheme theme = AppTheme.orbit,
  }) {
    final s = strings ?? StringsUk();
    return MaterialApp(
      home: IosJournalTabs(
        labels: [s.day, s.plans, s.notes, s.stats, s.apps, s.settings],
        selected: index,
        rtl: s is StringsAr,
        theme: theme,
        onSelect: selections.add,
      ),
    );
  }

  Future<void> select(MethodChannel channel, int index) async {
    await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall('select', index)),
      null,
    );
  }

  testWidgets('The iOS bar receives its initial configuration only once', (
    t,
  ) async {
    await t.pumpWidget(bar());
    expect(creation['index'], 0);
    expect(creation['labels'], hasLength(6));
    expect(creation['rtl'], isFalse);
    expect(creation['light'], isFalse);
    created.complete();
    await t.pump();
    expect(updates, isEmpty);
    await select(tabs, 3);
    expect(selections, [3]);
    await t.pumpWidget(bar(index: 3));
    await t.pumpWidget(bar(index: 3));
    expect(updates.single, {...creation, 'index': 3});
    await t.pumpWidget(const SizedBox.shrink());
    await select(tabs, 1);
    expect(selections, [3]);
  }, variant: ios);

  for (final (name, index, strings, theme) in [
    ('selection', 2, StringsUk(), AppTheme.orbit),
    ('labels', 0, StringsEn(), AppTheme.orbit),
    ('theme', 0, StringsUk(), AppTheme.porcelain),
    ('multiple settings', 2, StringsAr(), AppTheme.porcelain),
  ]) {
    testWidgets(
      'Changing $name while creating iOS tabs sends one current update',
      (t) async {
        await t.pumpWidget(bar());
        await t.pumpWidget(bar(index: 1));
        await t.pumpWidget(bar(index: index, strings: strings, theme: theme));
        expect(updates, isEmpty);
        created.complete();
        await t.pump();
        final current = updates.single;
        expect(current['index'], index);
        expect((current['labels'] as List).first, strings.day);
        expect(current['rtl'], strings is StringsAr);
        expect(current['light'], theme.light);
        expect(current['tint'], theme.accent.toARGB32());
        expect(current['muted'], theme.muted.toARGB32());
      },
      variant: ios,
    );
  }

  testWidgets(
    'Reverting before iOS creation needs no update and reconnection detaches the old channel',
    (t) async {
      await t.pumpWidget(bar());
      await t.pumpWidget(bar(index: 1, strings: StringsAr()));
      await t.pumpWidget(bar());
      created.complete();
      await t.pump();
      expect(updates, isEmpty);
      const id = 9000;
      final next = listen(id);
      t.widget<UiKitView>(find.byType(UiKitView)).onPlatformViewCreated!(id);
      await t.pump();
      expect(updates.single, creation);
      await select(tabs, 2);
      await select(next, 4);
      expect(selections, [4]);
    },
    variant: ios,
  );
}
