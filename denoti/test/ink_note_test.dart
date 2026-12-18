import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;

import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/ink_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder key(String name) => find.byKey(ValueKey('ink-$name'));

extension on WidgetTester {
  Future<void> hit(String name) async {
    await tap(key(name));
    await pumpAndSettle();
  }

  Future<void> line(
    PointerDeviceKind kind, {
    bool cancelled = false,
    bool vertical = false,
  }) async {
    final center = getCenter(key('canvas'));
    final delta = vertical ? const Offset(0, 34) : const Offset(34, 0);
    final pen = await startGesture(center - delta, kind: kind);
    await pen.moveTo(center);
    await pen.moveTo(center + delta);
    if (cancelled) {
      await pen.cancel();
    } else {
      await pen.up();
    }
    await pumpAndSettle();
  }

  bool get attachable => widget<FilledButton>(key('attach')).onPressed != null;
}

void main() {
  Uint8List? result;
  Future<void> open(
    WidgetTester t, {
    Uint8List? bytes,
    bool readOnly = false,
    Size size = const Size(390, 844),
    String locale = 'uk',
  }) async {
    result = null;
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('ink-open'),
              onPressed: () async {
                result = await showInkNote(
                  context,
                  DateTime(2026, 12, 15),
                  initial: bytes,
                  readOnly: readOnly,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await t.hit('open');
  }

  testWidgets('Touch, stylus, mouse, eraser and history survive reopening', (
    t,
  ) async {
    await open(t);
    expect(t.attachable, isFalse);
    await t.line(PointerDeviceKind.touch, cancelled: true);
    expect(t.attachable, isFalse);
    await t.line(PointerDeviceKind.stylus);
    expect(t.attachable, isTrue);
    await t.hit('eraser');
    await t.line(PointerDeviceKind.mouse, vertical: true);
    await t.hit('undo');
    await t.hit('redo');
    await t.hit('clear');
    expect(t.attachable, isFalse);
    await t.hit('undo');
    await t.hit('preview');
    expect(key('pen'), findsNothing);
    await t.line(PointerDeviceKind.touch);
    await t.hit('attach');
    final data = result!;
    expect(data.length, 4 + 2 * (6 + 3 * 4));
    expect(data[4], 0);
    expect(data[22], 255);
    await open(t, bytes: data, size: const Size(890, 475));
    expect(t.attachable, isFalse);
    await t.hit('color-1');
    await t.hit('size');
    await t.line(PointerDeviceKind.touch);
    await t.hit('attach');
    expect(result!.sublist(0, data.length), data);
    expect(result![data.length], 1);
    expect(result![data.length + 1], 6);
    await open(t, bytes: result, readOnly: true);
    expect(key('canvas'), findsOneWidget);
    expect(key('attach'), findsNothing);
    expect(key('eraser'), findsNothing);
    await t.line(PointerDeviceKind.mouse);
    await t.hit('close');
    expect(key('open'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets(
    'Cancel confirms edits and leaves the original attachment intact',
    (t) async {
      await open(t);
      await t.tap(key('canvas'));
      await t.pumpAndSettle();
      await t.hit('attach');
      final original = result!;
      final copy = Uint8List.fromList(original);
      await open(t, bytes: original);
      await t.hit('clear');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(key('discard'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.hit('close');
      await t.hit('discard');
      expect(result, isNull);
      expect(original, copy);
    },
  );

  testWidgets('Truncated ink fails safely without replacing the attachment', (
    t,
  ) async {
    await open(t);
    await t.line(PointerDeviceKind.mouse);
    await t.hit('attach');
    final damaged = Uint8List.sublistView(result!, 0, result!.length - 1);
    await open(t, bytes: damaged);
    expect(key('canvas'), findsNothing);
    expect(key('attach'), findsNothing);
    expect(t.takeException(), isNull);
    await t.hit('close');
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: Strings.localizationsDelegates,
        home: InkPreview(damaged),
      ),
    );
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
  });

  for (final (size, side) in [
    (const Size(568, 320), 0.0),
    (const Size(667, 375), 0.0),
    (const Size(844, 390), 47.0),
  ]) {
    testWidgets('Landscape paper stays usable inside safe bounds at $size', (
      t,
    ) async {
      final bottom = side == 0 ? 0.0 : 21.0;
      t.view.padding = FakeViewPadding(left: side, right: side, bottom: bottom);
      await open(t, size: size);
      final canvas = t.getRect(key('canvas'));
      expect(canvas.width, greaterThan(220));
      expect(canvas.left, greaterThanOrEqualTo(side));
      expect(canvas.bottom, lessThanOrEqualTo(size.height - bottom));
      expect(t.getRect(key('pen')).left, greaterThan(canvas.right));
      await t.line(PointerDeviceKind.touch);
      await t.ensureVisible(key('attach'));
      await t.pumpAndSettle();
      final attach = t.getRect(key('attach'));
      expect(attach.right, lessThanOrEqualTo(size.width - side));
      expect(attach.bottom, lessThanOrEqualTo(size.height - bottom));
      await t.hit('attach');
      expect(result, isNotEmpty);
      expect(t.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  for (final lang in ['uk', 'ar', 'de']) {
    testWidgets('Narrow layout and rotation in $lang', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, locale: lang, size: const Size(320, 568));
      await t.line(PointerDeviceKind.stylus);
      final ratio = t.getSize(key('canvas')).aspectRatio;
      t.view.physicalSize = const Size(844, 390);
      await t.pumpAndSettle();
      expect(t.getSize(key('canvas')).aspectRatio, closeTo(ratio, 0.0001));
      await t.line(PointerDeviceKind.invertedStylus, vertical: true);
      await t.ensureVisible(key('attach'));
      await t.pumpAndSettle();
      await t.hit('attach');
      expect(result![22], 255);
      expect(t.takeException(), isNull);
    });
  }
}
