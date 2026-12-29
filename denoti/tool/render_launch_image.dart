import 'dart:io';
import 'dart:ui' as ui;

import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/journal_loading_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Run explicitly with flutter test tool/render_launch_image.dart.
void main() {
  testWidgets('Render the native launch screens', (tester) async {
    await tester.runAsync(() async {
      const ios = 'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage';
      const mac =
          'macos/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage';
      for (final scale in [1, 2, 3]) {
        final suffix = scale == 1 ? '' : '@${scale}x';
        final file = '$ios$suffix.png';
        await _render(file, JournalLoadingArt.size, scale);
        if (scale <= 2) await File(file).copy('$mac$suffix.png');
      }
      // Android 12+ masks a 288 dp drawable to a 192 dp circle.
      await _render(
        'android/app/src/main/res/drawable-xxhdpi/journal_launch.png',
        const Size.square(288),
        3,
        artworkScale: .69,
      );
    });
  });
}

Future<void> _render(
  String path,
  Size size,
  int scale, {
  double artworkScale = 1,
}) async {
  const art = JournalLoadingArt.size;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(scale.toDouble())
    ..translate(size.width / 2, size.height / 2)
    ..scale(artworkScale)
    ..translate(-art.width / 2, -art.height / 2);
  JournalLoadingArt(
    theme: AppTheme.orbit,
    progress: const AlwaysStoppedAnimation(0),
  ).paint(canvas, art);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (size.width * scale).round(),
    (size.height * scale).round(),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(data!.buffer.asUint8List());
}
