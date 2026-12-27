import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

typedef CaptureScene = Future<void> Function(String id, String state);

Finder sceneKey<T>(T id) => find.byKey(ValueKey<T>(id));

extension ThemeNavigation on WidgetTester {
  Future<void> openScene<T>(T id) async {
    final target = sceneKey(id);
    expect(target, findsOneWidget, reason: '$id');
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(target), alignment: .5);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget, reason: '$id');
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> closeScene() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }
}
