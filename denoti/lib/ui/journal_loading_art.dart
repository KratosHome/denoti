import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// One pass of the pen, without any navigation or timing of its own.
class JournalLoadingArt extends CustomPainter {
  JournalLoadingArt({required this.theme, required this.progress})
    : super(repaint: progress);

  final AppPalette theme;
  final Animation<double> progress;
  static const size = Size(256, 224);

  static final _pages = _Stroke(
    Path()
      ..moveTo(0, 84)
      ..cubicTo(-30, 66, -60, 62, -91, 65)
      ..cubicTo(-94, 49, -95, 19, -93, -4)
      ..cubicTo(-60, -10, -25, 2, 0, 19)
      ..cubicTo(27, -2, 59, -9, 93, -5)
      ..cubicTo(95, 16, 95, 49, 92, 66)
      ..cubicTo(62, 61, 31, 66, 0, 84)
      ..close(),
  );
  static final _cover = _Stroke(
    Path()
      ..moveTo(-105, 8)
      ..cubicTo(-109, 41, -107, 61, -103, 77)
      ..cubicTo(-57, 76, -24, 81, -9, 93)
      ..cubicTo(-3, 97, 4, 96, 10, 93)
      ..cubicTo(43, 78, 62, 77, 103, 77)
      ..cubicTo(107, 49, 109, 39, 106, 6),
  );
  static final _fold = _Stroke(
    Path()
      ..moveTo(0, 84)
      ..lineTo(0, 19),
  );
  static final _ribbon = Path()
    ..moveTo(0, 2)
    ..lineTo(0, 51)
    ..lineTo(8, 43)
    ..lineTo(16, 49)
    ..lineTo(16, -1)
    ..quadraticBezierTo(7, 0, 0, 2)
    ..close();
  static final _spark = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.1, -.1, 1, 0)
    ..quadraticBezierTo(.1, .1, 0, 1)
    ..quadraticBezierTo(-.1, .1, -1, 0)
    ..quadraticBezierTo(-.1, -.1, 0, -1)
    ..close();

  late final _ink = Color.lerp(theme.accent, theme.text, .54)!;
  late final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  late final _paper = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(-94, 0),
      const Offset(94, 0),
      [
        theme.accent.withValues(alpha: .24),
        theme.accent.withValues(alpha: .05),
        theme.accent.withValues(alpha: .30),
      ],
      const [0, .5, 1],
    );
  late final _light = Paint()
    ..shader = ui.Gradient.radial(Offset.zero, 110, [
      theme.accent.withValues(alpha: theme.light ? .08 : .14),
      theme.accent.withValues(alpha: 0),
    ]);
  late final _gold = Paint()
    ..shader = ui.Gradient.linear(Offset.zero, const Offset(8, 51), [
      Color.lerp(theme.gold, const Color(0xffffe3ad), .62)!,
      Color.lerp(theme.gold, const Color(0xffffa631), .62)!,
    ]);
  final _fill = Paint();

  static double _ease(double time, double start, double end) {
    final t = ((time - start) / (end - start)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = progress.value.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(
      math.min(
        size.width / JournalLoadingArt.size.width,
        size.height / JournalLoadingArt.size.height,
      ),
    );
    canvas.drawCircle(Offset.zero, 110, _light);
    for (final (x, y, r) in const [
      (-96.0, -61.0, 3.8),
      (-62.0, -92.0, 2.4),
      (86.0, -72.0, 4.4),
      (110.0, -22.0, 2.7),
      (-103.0, 89.0, 1.9),
      (98.0, 86.0, 2.2),
    ]) {
      final twinkle = .69 + .27 * math.sin(t * 9 + x);
      _star(canvas, x, y, r * twinkle, y < -70 ? theme.accent : theme.gold);
    }
    canvas.translate(0, -5);
    canvas.scale(.87);
    canvas.drawPath(_pages.path, _paper);

    // Keep a faint outline even when the app is ready after a single frame.
    _stroke
      ..color = _ink.withValues(alpha: .52)
      ..strokeWidth = 2;
    canvas.drawPath(_pages.path, _stroke);
    canvas.drawPath(_cover.path, _stroke);
    canvas.drawPath(_fold.path, _stroke);
    _stroke
      ..color = _ink
      ..strokeWidth = 2.6;
    final tip = _trace(canvas, t);
    _details(canvas, t);

    final writing = _ease(t, 0, .13) - _ease(t, .84, 1);
    if (writing > 0) {
      canvas.drawCircle(
        tip,
        8 * writing,
        _fill..color = theme.gold.withValues(alpha: .24),
      );
      canvas.drawCircle(tip, 2.75 * writing, _fill..color = theme.gold);
    }
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(.34 * writing);
    canvas.scale((78 - 23 * writing) / 722);
    canvas.translate(-512, -873);
    _pen(canvas);
    canvas.restore();
  }

  Offset _trace(Canvas canvas, double t) {
    const rest = Offset(0, -7);
    const bottom = Offset(0, 84);
    if (t < .13) return Offset.lerp(rest, bottom, _ease(t, 0, .13))!;
    if (t < .45) return _pages.draw(canvas, _stroke, (t - .13) / .32);
    canvas.drawPath(_pages.path, _stroke);
    if (t < .53) {
      return _lift(bottom, const Offset(-105, 8), _ease(t, .45, .53));
    }
    _stroke.strokeWidth = 1.95;
    if (t < .75) return _cover.draw(canvas, _stroke, (t - .53) / .22);
    canvas.drawPath(_cover.path, _stroke);
    if (t < .82) return _lift(const Offset(106, 6), bottom, _ease(t, .75, .82));
    if (t < .88) return _fold.draw(canvas, _stroke, (t - .82) / .06);
    canvas.drawPath(_fold.path, _stroke);
    return Offset.lerp(const Offset(0, 19), rest, _ease(t, .88, 1))!;
  }

  static Offset _lift(Offset a, Offset b, double t) =>
      Offset.lerp(a, b, t)! - Offset(0, 22 * math.sin(math.pi * t));

  void _details(Canvas canvas, double t) {
    if (t < .57) return;
    _stroke.strokeWidth = 2.35;
    for (var side = -1; side <= 1; side += 2) {
      for (var i = 0; i < 3; i++) {
        final start = .57 + i * .052 + (side == 1 ? .09 : 0);
        if (t <= start) continue;
        final u = _ease(t, start, start + .18) * (i == 2 ? .63 : 1);
        final y = 28.0 + i * 14;
        final line = Path()
          ..moveTo(side * 17.0, y)
          ..quadraticBezierTo(
            side * (17 + 27.5 * u),
            y - 7 * u,
            side * (17 + 55 * u),
            y - 14 * u + 5 * u * u,
          );
        canvas.drawPath(
          line,
          _stroke..color = i == 0 ? theme.text : theme.accent,
        );
      }
    }
    final ribbon = _ease(t, .74, .96);
    if (ribbon > 0) {
      canvas.save();
      canvas.translate(52, -5);
      canvas.scale(1, ribbon);
      canvas.drawPath(_ribbon, _gold);
      canvas.restore();
      _star(canvas, 75, -20, 7 * math.sin(ribbon * 2.9), theme.gold);
    }
  }

  void _star(Canvas canvas, double x, double y, double r, Color color) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(r * .8, r);
    canvas.drawPath(_spark, _fill..color = color);
    canvas.restore();
  }

  // The nib follows the original 1024px logo, pivoting at its writing tip.
  static final _back = Path()
    ..moveTo(287, 190)
    ..cubicTo(351, 167, 477, 183, 509, 276)
    ..cubicTo(546, 189, 649, 134, 737, 154)
    ..cubicTo(672, 278, 748, 358, 774, 469)
    ..lineTo(772, 502)
    ..lineTo(302, 290)
    ..quadraticBezierTo(329, 267, 287, 190);
  static final _left = Path()
    ..moveTo(287, 190)
    ..cubicTo(352, 167, 477, 183, 509, 276)
    ..lineTo(509, 360)
    ..lineTo(310, 284)
    ..quadraticBezierTo(309, 225, 287, 190);
  static final _right = Path()
    ..moveTo(509, 322)
    ..cubicTo(563, 237, 692, 256, 717, 201)
    ..cubicTo(687, 309, 759, 385, 775, 481)
    ..lineTo(756, 514)
    ..lineTo(509, 355);
  static final _face = Path()
    ..moveTo(303, 225)
    ..cubicTo(318, 280, 431, 283, 509, 322)
    ..cubicTo(603, 367, 765, 415, 775, 481)
    ..cubicTo(780, 521, 756, 541, 726, 578)
    ..cubicTo(654, 666, 580, 764, 519, 873)
    ..lineTo(505, 873)
    ..cubicTo(438, 758, 362, 653, 271, 543)
    ..cubicTo(193, 453, 354, 355, 303, 225)
    ..close();
  static final _moon = Path()
    ..moveTo(519, 873)
    ..lineTo(519, 646)
    ..quadraticBezierTo(519, 626, 543, 620)
    ..cubicTo(591, 606, 624, 564, 631, 519)
    ..cubicTo(585, 601, 454, 570, 448, 478)
    ..cubicTo(444, 438, 466, 401, 497, 383)
    ..cubicTo(368, 400, 347, 582, 482, 620)
    ..quadraticBezierTo(505, 625, 505, 646)
    ..lineTo(505, 873)
    ..close();

  static final _blue = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(552, 160),
      const Offset(695, 448),
      const [Color(0xffeef5ff), Color(0xffaac9ff), Color(0xff6c70f9)],
      const [0, .5, 1],
    );
  static final _lavender = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(399, 182),
      const Offset(386, 317),
      const [Color(0xffe2d3ff), Color(0xffb09aff), Color(0xff6950e8)],
      const [0, .5, 1],
    );
  static final _indigo = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(530, 350),
      const Offset(727, 270),
      const [Color(0xff3f4ddd), Color(0xff687cf8), Color(0xff8696ff)],
      const [0, .5, 1],
    );
  late final _pearl = Paint()
    ..shader = ui.Gradient.radial(
      const Offset(425, 474),
      397,
      [
        const Color(0xfffffcfa),
        const Color(0xfff8f5ff),
        Color.lerp(const Color(0xffd7d6ff), theme.accent, .16)!,
        Color.lerp(const Color(0xff858cff), theme.accent, .34)!,
      ],
      const [0, .46, .74, 1],
    );

  void _pen(Canvas canvas) {
    canvas.drawPath(_back, _blue);
    canvas.drawPath(_left, _lavender);
    canvas.drawPath(_right, _indigo);
    if (theme.light) {
      canvas.drawPath(
        _face,
        _stroke
          ..color = theme.accent
          ..strokeWidth = 13,
      );
    }
    canvas.drawPath(_face, _pearl);
    canvas.drawPath(_moon, _fill..color = const Color(0xff060735));
    canvas.drawCircle(
      const Offset(562, 462),
      34,
      _fill..color = const Color(0xffffb33e),
    );
  }

  @override
  bool shouldRepaint(JournalLoadingArt oldDelegate) =>
      oldDelegate.theme != theme || oldDelegate.progress != progress;
}

class _Stroke {
  _Stroke(this.path);
  final Path path;
  late final _metric = path.computeMetrics().first;

  Offset draw(Canvas canvas, Paint paint, double fraction) {
    final distance = _metric.length * fraction;
    canvas.drawPath(_metric.extractPath(0, distance), paint);
    return _metric.getTangentForOffset(distance)!.position;
  }
}
