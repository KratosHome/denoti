import 'dart:convert';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/device_app_usage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Mac icons follow bundle IDs across refreshes and rank changes', (
    t,
  ) async {
    const editor = {
      'bundleID': 'test.editor',
      'name': 'Editor',
      'milliseconds': 6000,
    };
    const reader = {
      'bundleID': 'test.reader',
      'name': 'Reader',
      'milliseconds': 2000,
    };
    final requests = <String>[];
    final store = JournalStore.memory();
    addTearDown(store.close);
    var rows = [editor, reader];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AppTimeAccess.channel,
      (call) async {
        if (call.method == 'macUsage') return {'enabled': true, 'apps': rows};
        expect(call.method, 'macAppIcon');
        requests.add(call.arguments as String);
        if (call.arguments == 'test.reader') {
          throw PlatformException(code: 'missing');
        }
        return base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR42mNg'
          'AAIAAAUAAen63NgAAAAASUVORK5CYII=',
        );
      },
    );
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        supportedLocales: Strings.supportedLocales,
        home: Scaffold(
          body: DeviceAppUsage(
            store: store,
            today: DateTime(2026),
            from: DateTime(2026),
            to: DateTime(2026, 1, 2),
            builder: (summary, ranking, limits) =>
                Column(children: [summary, ?ranking, ?limits]),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();

    void verifyIcons() {
      expect(requests, ['test.editor', 'test.reader']);
      expect(
        t.getCenter(find.byType(Image)).dy,
        t.getCenter(find.text('Editor')).dy,
      );
      expect(
        t.getCenter(find.byIcon(Icons.apps_rounded)).dy,
        t.getCenter(find.text('Reader')).dy,
      );
    }

    verifyIcons();
    final firstY = t.getCenter(find.byType(Image)).dy;
    rows = [
      {...reader, 'milliseconds': 8000},
      editor,
    ];
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    verifyIcons();
    expect(t.getCenter(find.byType(Image)).dy, greaterThan(firstY));
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
