import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';

String areaTitle(Strings s, Area area) => area.name.isNotEmpty
    ? area.name
    : switch (area.id) {
        'work' => s.work,
        'sport' => s.sport,
        'love' => s.love,
        'sleep' => s.sleep,
        'cycle' => s.cycle,
        _ => area.name,
      };

String scaleTitle(Strings s, AreaScale scale) => switch (scale) {
  AreaScale.points => s.points,
  AreaScale.faces => s.faces,
  AreaScale.hearts => s.hearts,
};

String areaQuestion(Strings s, Area area) => area.question.isNotEmpty
    ? area.question
    : switch (area.id) {
        'work' => s.areaWorkPrompt,
        'sport' => s.areaSportPrompt,
        'love' => s.areaLovePrompt,
        'sleep' => s.areaSleepPrompt,
        _ => s.areaQuestionHint,
      };

String fieldTitle(Strings s, AreaField field) => field.name.isNotEmpty
    ? field.name
    : switch (field.id) {
        'focus' => s.areaFocus,
        'meetings' => s.areaMeetings,
        'distance' => s.areaDistance,
        'together' => s.areaTogether,
        _ => s.metricName,
      };

String fieldUnit(Strings s, AreaField field) => field.unit.isNotEmpty
    ? field.unit
    : switch (field.id) {
        'focus' => s.hours,
        'distance' => s.areaKm,
        'together' => s.minutes,
        _ => '',
      };

String fieldKindTitle(Strings s, AreaFieldKind kind) => switch (kind) {
  AreaFieldKind.number => s.areaFieldNumber,
  AreaFieldKind.text => s.areaFieldText,
  AreaFieldKind.yesNo => s.areaFieldYesNo,
};

Color ratingColor(AppPalette theme, AreaScale scale, int value) =>
    theme.mood(scale == AreaScale.hearts && value == 2 ? 5 : value);

String ratingLabel(Strings s, AreaScale scale, int rating, {String? areaId}) {
  switch (scale) {
    case AreaScale.points:
      final n = NumberFormat.decimalPattern(s.localeName);
      return '${n.format(rating)} / ${n.format(5)}';
    case AreaScale.faces:
      return [s.mood1, s.mood2, s.mood3, s.mood4, s.mood5][rating - 1];
    case AreaScale.hearts:
      if (rating == 1) return s.heartLow;
      return areaId == null || areaId == 'love' ? s.heartHigh : s.areaGood;
  }
}

Color areaColor(String id, [AppPalette palette = AppTheme.orbit]) =>
    switch (id) {
      'work' => palette.blue,
      'sport' => palette.mint,
      'love' || 'cycle' => palette.pink,
      // Keep sleep distinct from work, sport, relationships and custom areas.
      'sleep' =>
        palette.light ? const Color(0xff6441ad) : const Color(0xffc7b5ff),
      _ => palette.gold,
    };

// The stored keys are independent of font code points and the current locale.
// Screen readers pronounce the matching symbols in the user's system language.
const areaIcons = {
  'star': (Icons.star_outline_rounded, '⭐'),
  'book': (Icons.menu_book_rounded, '📖'),
  'work': (Icons.work_outline_rounded, '💼'),
  'sport': (Icons.fitness_center_rounded, '🏋️'),
  'love': (Icons.favorite_border_rounded, '❤️'),
  'sleep': (Icons.nightlight_outlined, '🌙'),
  'walk': (Icons.directions_walk_rounded, '🚶'),
  'home': (Icons.home_outlined, '🏠'),
  'food': (Icons.restaurant_rounded, '🍴'),
  'water': (Icons.water_drop_outlined, '💧'),
  'music': (Icons.music_note_outlined, '🎵'),
  'art': (Icons.palette_outlined, '🎨'),
  'learn': (Icons.school_outlined, '🎓'),
  'money': (Icons.savings_outlined, '🐷'),
  'bike': (Icons.directions_bike_rounded, '🚲'),
  'sun': (Icons.wb_sunny_outlined, '☀️'),
  'pets': (Icons.pets_rounded, '🐾'),
  'leaf': (Icons.eco_outlined, '🌿'),
};

String defaultAreaIcon(String id) => switch (id) {
  'work' || 'sport' || 'love' || 'sleep' => id,
  _ => 'star',
};

IconData areaIcon(String id, {String icon = ''}) => id == 'cycle'
    ? Icons.local_florist_rounded
    : (areaIcons[icon] ?? areaIcons[defaultAreaIcon(id)]!).$1;

class AreaBadge extends StatelessWidget {
  const AreaBadge(this.id, {super.key, this.icon = ''});

  final String id, icon;

  @override
  Widget build(BuildContext context) {
    final color = areaColor(id, context.palette);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SizedBox.square(
        dimension: 32,
        child: Icon(areaIcon(id, icon: icon), size: 19, color: color),
      ),
    );
  }
}

class FaceIcon extends StatelessWidget {
  const FaceIcon(this.value, {super.key, required this.color, this.size = 26})
    : assert(value >= 1 && value <= 5);

  final int value;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _FacePainter(value, color));
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.value, this.color);
  final int value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 28);
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.85
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(const Offset(14, 14), 12.3, pen);
    for (final x in [9.7, 18.3]) {
      canvas.drawLine(Offset(x, 10.8), Offset(x, 12.1), pen);
    }
    if (value == 1) {
      canvas.drawLine(const Offset(7.5, 9.4), const Offset(11.3, 10.6), pen);
      canvas.drawLine(const Offset(16.7, 10.6), const Offset(20.5, 9.4), pen);
    }
    final mouth = Path();
    switch (value) {
      case 1:
      case 2:
        mouth
          ..moveTo(9.9, 20)
          ..quadraticBezierTo(14, 15.6, 18.1, 20);
      case 3:
        mouth
          ..moveTo(10.2, 18.7)
          ..lineTo(17.8, 18.7);
      case 4:
        mouth
          ..moveTo(9.6, 17)
          ..quadraticBezierTo(14, 22.7, 18.4, 17);
      case 5:
        mouth
          ..moveTo(8.4, 16.2)
          ..lineTo(19.6, 16.2)
          ..cubicTo(18.8, 23.6, 9.2, 23.6, 8.4, 16.2)
          ..close();
    }
    canvas.drawPath(mouth, pen);
  }

  @override
  bool shouldRepaint(_FacePainter oldDelegate) =>
      value != oldDelegate.value || color != oldDelegate.color;
}
