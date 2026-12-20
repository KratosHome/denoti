import 'dart:typed_data';

import 'package:flutter/gestures.dart' show PointerDeviceKind, kPrimaryButton;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

part 'ink_document.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(fontSize: 14, height: 1.4, color: context.palette.muted);

Future<Uint8List?> showInkNote(
  BuildContext context,
  DateTime day, {
  Uint8List? initial,
  bool readOnly = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _InkNote(day, initial, readOnly),
    ),
  );
}

class InkPreview extends StatefulWidget {
  const InkPreview(this.bytes, {super.key});
  final Uint8List bytes;

  @override
  State<InkPreview> createState() => _InkPreviewState();
}

class _InkPreviewState extends State<InkPreview> {
  late _InkPage _page = _InkPage(widget.bytes);

  @override
  void didUpdateWidget(InkPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bytes != widget.bytes) {
      _page.dispose();
      _page = _InkPage(widget.bytes);
    }
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: _paper.aspectRatio,
      child: _Surface(_page, radius: 8),
    ),
  );
}

class _Surface extends StatelessWidget {
  const _Surface(this.page, {this.radius = 20});
  final _InkPage page;
  final double radius;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: context.palette.border),
          borderRadius: BorderRadius.circular(radius),
          // Match the fixed ink colors used by saved strokes.
          color: page.invalid ? context.palette.field : const Color(0xff171e34),
        ),
        child: page.invalid
            ? Icon(
                Icons.broken_image_outlined,
                color: context.palette.muted,
                semanticLabel: Strings.of(context).inkError,
              )
            : CustomPaint(painter: _PaperPainter(page)),
      ),
    ),
  );
}

class _InkNote extends StatefulWidget {
  const _InkNote(this.day, this.initial, this.readOnly);
  final DateTime day;
  final Uint8List? initial;
  final bool readOnly;

  @override
  State<_InkNote> createState() => _InkNoteState();
}

class _InkNoteState extends State<_InkNote> {
  late final _page = _InkPage(widget.initial);
  bool _preview = false, _erase = false;
  int _color = 0;
  int _size = 1;
  int? _pointer;
  Size? _drawSize;

  Strings get s => Strings.of(context);
  bool get viewing => widget.readOnly || _preview || _page.invalid;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_page.dirty) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          title: Text(s.mediaDiscardTitle),
          content: Text(s.mediaDiscardHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            TextButton(
              key: const ValueKey('ink-discard'),
              style: TextButton.styleFrom(
                foregroundColor: dialog.palette.danger,
              ),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(s.mediaDiscard),
            ),
          ],
        ),
      );
      if (!mounted || discard != true) return;
    }
    Navigator.pop(context);
  }

  void _begin(PointerDownEvent event, Size size) {
    if (_pointer != null ||
        _page.full ||
        viewing ||
        (event.kind == PointerDeviceKind.mouse &&
            event.buttons & kPrimaryButton == 0)) {
      return;
    }
    final erase = _erase || event.kind == PointerDeviceKind.invertedStylus;
    if (erase && _page.lines.isEmpty) return;
    final width = (erase ? const [12, 22, 36] : const [2, 3, 6])[_size];
    _pointer = event.pointer;
    _drawSize = size;
    _page.active = _Stroke(erase ? _eraser : _color, width);
    _move(event, size);
    setState(() {});
  }

  void _move(PointerEvent event, Size size) {
    if (event.pointer != _pointer) return;
    if (_drawSize != size) {
      _end(event);
      return;
    }
    final point = event.localPosition * (_paper.width / size.width);
    if (!(Offset.zero & _paper).contains(point)) {
      _end(event);
      return;
    }
    _page.move(point);
  }

  void _end(PointerEvent event) {
    if (_pointer != event.pointer) return;
    setState(() {
      _pointer = null;
      _page.end(cancel: event is PointerCancelEvent);
    });
  }

  Widget _canvas() => Center(
    child: AspectRatio(
      aspectRatio: _paper.aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          return Semantics(
            label: s.inkTitle,
            image: viewing,
            child: MouseRegion(
              cursor: viewing ? MouseCursor.defer : SystemMouseCursors.precise,
              child: Listener(
                key: const ValueKey('ink-canvas'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: viewing ? null : (e) => _begin(e, size),
                onPointerMove: viewing ? null : (e) => _move(e, size),
                onPointerUp: viewing ? null : _end,
                onPointerCancel: viewing ? null : _end,
                child: _Surface(_page),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _tool(
    String key,
    String label,
    Widget icon,
    VoidCallback? act, {
    bool? selected,
    bool highlight = true,
  }) => IconButton(
    key: ValueKey('ink-$key'),
    tooltip: label,
    isSelected: selected,
    onPressed: _pointer == null ? act : null,
    style: IconButton.styleFrom(
      backgroundColor: selected == true && highlight
          ? context.palette.accent
          : null,
      foregroundColor: selected == true
          ? context.palette.onAccent
          : context.palette.muted,
      padding: EdgeInsets.zero,
      minimumSize: const Size(40, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
    icon: icon,
  );

  Widget _tools() => Container(
    decoration: BoxDecoration(
      color: context.palette.surface,
      border: Border.all(color: context.palette.border),
      borderRadius: BorderRadius.circular(context.palette.radius),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: _tool(
            'pen',
            s.inkPen,
            const Icon(Icons.draw_outlined, size: 22),
            () => setState(() => _erase = false),
            selected: !_erase,
          ),
        ),
        Expanded(
          child: _tool(
            'eraser',
            s.inkEraser,
            CustomPaint(
              size: const Size.square(22),
              painter: _EraserIcon(
                _erase ? context.palette.onAccent : context.palette.muted,
              ),
            ),
            () => setState(() => _erase = true),
            selected: _erase,
          ),
        ),
        SizedBox(
          height: 32,
          child: VerticalDivider(width: 8, color: context.palette.border),
        ),
        for (int i = 0; i < _palette.length; i++)
          Expanded(
            child: _tool(
              'color-$i',
              '${s.inkColor} ${i + 1}',
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: !_erase && i == _color
                      ? Border.all(
                          color: context.palette.light
                              ? context.palette.accent
                              : _palette[i],
                          width: 1.5,
                        )
                      : null,
                ),
                child: Center(
                  child: Icon(Icons.circle, size: 24, color: _palette[i]),
                ),
              ),
              () => setState(() {
                _color = i;
                _erase = false;
              }),
              selected: !_erase && i == _color,
              highlight: false,
            ),
          ),
        SizedBox(
          height: 32,
          child: VerticalDivider(width: 8, color: context.palette.border),
        ),
        Expanded(
          child: _tool(
            'undo',
            s.inkUndo,
            const Icon(Icons.undo_rounded, size: 22),
            _page.canUndo ? () => setState(_page.undo) : null,
          ),
        ),
        Expanded(
          child: _tool(
            'redo',
            s.inkRedo,
            const Icon(Icons.redo_rounded, size: 22),
            _page.canRedo ? () => setState(_page.redo) : null,
          ),
        ),
      ],
    ),
  );

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!viewing) ...[
        _tools(),
        const SizedBox(height: 8),
        Row(
          children: [
            _tool(
              'size',
              '${s.inkSize} · ${_size + 1}/3',
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int n = 0; n < 3; n++)
                    Container(
                      height: 2 + n * 1.5,
                      width: 20,
                      margin: const EdgeInsets.symmetric(vertical: 1.5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: n == _size
                            ? context.palette.accent
                            : context.palette.border,
                      ),
                    ),
                ],
              ),
              () => setState(() => _size = (_size + 1) % 3),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _page.full ? s.inkLimit : s.inkHint,
                style: _caption(context).copyWith(fontSize: 13),
              ),
            ),
            _tool(
              'clear',
              s.inkClear,
              const Icon(Icons.delete_outline_rounded, size: 22),
              _page.lines.isEmpty
                  ? null
                  : () => setState(() => _page.commit(null)),
            ),
          ],
        ),
        const SizedBox(height: 14),
      ],
      if (!widget.readOnly && !_page.invalid)
        FilledButton(
          key: const ValueKey('ink-attach'),
          style: FilledButton.styleFrom(
            foregroundColor: context.palette.onAccent,
            backgroundColor: context.palette.accent,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          onPressed: _page.canAttach
              ? () => Navigator.pop(context, _InkCodec.encode(_page.lines))
              : null,
          child: Text(s.mediaAttach, textAlign: TextAlign.center),
        ),
    ],
  );

  Widget _header() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          IconButton.filledTonal(
            key: const ValueKey('ink-close'),
            tooltip: s.close,
            onPressed: _close,
            style: IconButton.styleFrom(
              foregroundColor: context.palette.muted,
              backgroundColor: context.palette.raised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s.inkTitle,
              style: TextStyle(
                fontSize: 21,
                height: 1.25,
                fontWeight: FontWeight.w800,
                color: context.palette.text,
              ),
            ),
          ),
          if (!widget.readOnly && !_page.invalid)
            _tool(
              'preview',
              _preview ? s.inkEdit : s.inkPreview,
              Icon(
                _preview ? Icons.edit_outlined : Icons.visibility_outlined,
                size: 22,
              ),
              _page.lines.isEmpty
                  ? null
                  : () => setState(() => _preview = !_preview),
            ),
        ],
      ),
      const SizedBox(height: 10),
      Text(
        '${DateFormat.MMMMd(s.localeName).format(widget.day)}  ·  ${s.myDay}',
        style: _caption(context),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope<Uint8List>(
    canPop: !_page.dirty,
    onPopInvokedWithResult: (popped, result) {
      if (!popped) _close();
    },
    child: Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: LayoutBuilder(
                builder: (context, box) {
                  if (_page.invalid) {
                    return ListView(
                      children: [
                        _header(),
                        const SizedBox(height: 28),
                        Text(s.inkError, style: _caption(context)),
                      ],
                    );
                  }
                  final wide =
                      box.maxWidth >= 500 && box.maxWidth > box.maxHeight;
                  if (wide) {
                    return Row(
                      children: [
                        Expanded(child: _canvas()),
                        const SizedBox(width: 18),
                        SizedBox(
                          width: (box.maxWidth * .44).clamp(278, 390),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _header(),
                                const SizedBox(height: 20),
                                _controls(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 658),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: box.maxHeight * .30,
                            ),
                            child: SingleChildScrollView(child: _header()),
                          ),
                          const SizedBox(height: 10),
                          Expanded(child: _canvas()),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: box.maxHeight * .49,
                            ),
                            child: SingleChildScrollView(child: _controls()),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _EraserIcon extends CustomPainter {
  const _EraserIcon(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..moveTo(7, 19)
      ..lineTo(2.5, 14.5)
      ..quadraticBezierTo(1, 13, 2.5, 11.5)
      ..lineTo(11.5, 2.5)
      ..quadraticBezierTo(13, 1, 14.5, 2.5)
      ..lineTo(19.5, 7.5)
      ..quadraticBezierTo(21, 9, 19.5, 10.5)
      ..lineTo(11, 19)
      ..close()
      ..moveTo(7, 7)
      ..lineTo(15, 15)
      ..moveTo(11, 19)
      ..lineTo(20, 19);
    canvas.drawPath(
      outline,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_EraserIcon old) => color != old.color;
}
