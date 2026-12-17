part of 'ink_note.dart';

const _paper = Size(350, 377);
const _palette = [Color(0xffc2b0ff), Color(0xff76ddc1), Color(0xfff8cd86)];
const _eraser = 255;
const _maxPoints = 100000;
const _maxLines = 4096;

// Coordinates are in logical page units. Four bytes per point keep a long
// note small, without changing the proportions on a different size screen.
class _Stroke {
  _Stroke(this.color, this.width);

  final int color;
  final int width;
  final points = <Offset>[];
  final path = Path();

  void add(Offset p) {
    if (points.isEmpty) {
      path.moveTo(p.dx, p.dy);
    } else {
      final last = points.last;
      final mid = (p + last) / 2;
      path.quadraticBezierTo(last.dx, last.dy, mid.dx, mid.dy);
    }
    points.add(p);
  }

  void finish() => path.lineTo(points.last.dx, points.last.dy);

  void draw(Canvas canvas) {
    final brush = Paint()
      ..color = color == _eraser ? const Color(0xffffffff) : _palette[color]
      ..blendMode = color == _eraser ? BlendMode.clear : BlendMode.srcOver;
    if (points.length == 1) {
      canvas.drawCircle(points.first, width / 2, brush);
    } else {
      canvas.drawPath(
        path,
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = width.toDouble()
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }
}

class _InkCodec {
  // "DNI" and one version byte followed by tuples of brush, width, length, XY.
  static const _magic = 0x444e4901;
  static const _scale = 128;

  static Uint8List encode(List<_Stroke> strokes) {
    final size = strokes.fold(4, (n, s) => n + 6 + s.points.length * 4);
    final bytes = ByteData(size)..setUint32(0, _magic);
    var i = 4;
    for (final s in strokes) {
      bytes.setUint8(i++, s.color);
      bytes.setUint8(i++, s.width);
      bytes.setUint32(i, s.points.length);
      i += 4;
      for (final p in s.points) {
        bytes.setUint16(i, (p.dx * _scale).round());
        bytes.setUint16(i + 2, (p.dy * _scale).round());
        i += 4;
      }
    }
    return bytes.buffer.asUint8List();
  }

  static List<_Stroke> decode(Uint8List source) {
    final data = ByteData.sublistView(source);
    void require(bool valid) {
      if (!valid) throw const FormatException('Invalid Denoti ink data');
    }

    require(source.length > 4 && data.getUint32(0) == _magic);
    final strokes = <_Stroke>[];
    var i = 4, total = 0;
    while (i < source.length) {
      require(i + 6 <= source.length && strokes.length < _maxLines);
      final color = data.getUint8(i++), width = data.getUint8(i++);
      final length = data.getUint32(i);
      i += 4;
      total += length;
      require(
        (color < _palette.length || (color == _eraser && strokes.isNotEmpty)) &&
            width > 0 &&
            width <= 64 &&
            length > 0 &&
            total <= _maxPoints &&
            i + length * 4 <= source.length,
      );
      final s = _Stroke(color, width);
      for (var n = 0; n < length; n++) {
        final x = data.getUint16(i) / _scale;
        final y = data.getUint16(i + 2) / _scale;
        i += 4;
        require(x <= _paper.width && y <= _paper.height);
        s.add(Offset(x, y));
      }
      s.finish();
      strokes.add(s);
    }
    return strokes;
  }
}

class _InkPage extends ChangeNotifier {
  _InkPage(Uint8List? initial) {
    if (initial != null) {
      try {
        _history.addAll(_InkCodec.decode(initial));
      } on FormatException {
        invalid = true;
      }
    }
    _start = _cursor = _history.length;
    _rebuild();
  }

  // Null is an undoable clear. Only the visible strokes are serialized.
  final _history = <_Stroke?>[];
  late final int _start;
  late int _cursor;
  late List<_Stroke> lines;
  late int pointCount;
  bool invalid = false;
  _Stroke? active;

  bool get dirty => _cursor != _start || active != null;
  bool get canUndo => _cursor > _start;
  bool get canRedo => _cursor < _history.length;
  bool get full => lines.length >= _maxLines || pointCount >= _maxPoints;
  bool get canAttach => dirty && lines.isNotEmpty && active == null;

  void _rebuild() {
    final first = _cursor == 0
        ? 0
        : _history.lastIndexOf(null, _cursor - 1) + 1;
    lines = _history.getRange(first, _cursor).cast<_Stroke>().toList();
    pointCount = lines.fold(0, (n, line) => n + line.points.length);
    notifyListeners();
  }

  void commit(_Stroke? line) {
    _history.removeRange(_cursor, _history.length);
    _history.add(line);
    _cursor++;
    _rebuild();
  }

  void undo() {
    if (!canUndo) return;
    _cursor--;
    _rebuild();
  }

  void redo() {
    if (!canRedo) return;
    _cursor++;
    _rebuild();
  }

  void move(Offset point) {
    final s = active;
    if (s == null || pointCount + s.points.length >= _maxPoints) return;
    if (s.points.isNotEmpty && (s.points.last - point).distanceSquared < .16) {
      return;
    }
    s.add(point);
    notifyListeners();
  }

  void end({bool cancel = false}) {
    final stroke = active;
    active = null;
    if (stroke != null && !cancel && stroke.points.isNotEmpty) {
      stroke.finish();
      commit(stroke);
    } else {
      notifyListeners();
    }
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.page) : super(repaint: page);
  final _InkPage page;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _paper.width);
    final bounds = Offset.zero & _paper;
    canvas.clipRect(bounds);
    final rule = Paint()
      ..color = const Color(0xff2a344f)
      ..strokeWidth = 1;
    for (double y = 58; y < _paper.height; y += 47) {
      canvas.drawLine(Offset(16, y), Offset(_paper.width - 16, y), rule);
    }
    // Isolate the ink so the eraser reveals the original ruled paper.
    final isolate =
        page.active?.color == _eraser ||
        page.lines.any((line) => line.color == _eraser);
    if (isolate) canvas.saveLayer(bounds, Paint());
    for (final line in page.lines) {
      line.draw(canvas);
    }
    page.active?.draw(canvas);
    if (isolate) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PaperPainter old) => page != old.page;
}
