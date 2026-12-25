import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'ink_note.dart';
import 'native_services.dart';
import 'voice_note.dart';

extension on AttachmentKind {
  bool get available => this == AttachmentKind.ink || hasAppleServices;
  Color color(BuildContext context) => this == AttachmentKind.voice
      ? context.palette.pink
      : context.palette.accent;
  IconData get icon => this == AttachmentKind.voice
      ? Icons.mic_none_rounded
      : Icons.draw_outlined;
  String title(Strings s) =>
      this == AttachmentKind.voice ? s.voiceTitle : s.inkTitle;
  String shortTitle(Strings s) =>
      this == AttachmentKind.voice ? s.mediaVoice : s.mediaInk;
}

String _duration(int ms) {
  final seconds = (ms / 1000).ceil();
  String digits(int v) => v.toString().padLeft(2, '0');
  return '${digits(seconds ~/ 60)}:${digits(seconds % 60)}';
}

/// The calendar lists metadata only. Audio is read on tap, ink when previewed.
class DayMedia extends StatelessWidget {
  const DayMedia({
    super.key,
    required this.store,
    required this.day,
    required this.attachments,
    this.onChanged,
    this.textField,
    this.voiceDraftSaved = false,
    this.compact = false,
  }) : assert((textField == null) == (onChanged == null));

  final JournalStore store;
  final DateTime day;
  final List<DayAttachment> attachments;
  final Widget? textField;
  final bool voiceDraftSaved;
  final bool compact;
  final void Function(AttachmentKind kind, DayAttachment? value)? onChanged;

  Future<void> _open(BuildContext context, AttachmentKind kind) async {
    final s = Strings.of(context);
    FocusManager.instance.primaryFocus?.unfocus();
    final file = attachments.where((a) => a.kind == kind).firstOrNull;
    final readOnly = onChanged == null;
    if (readOnly && file == null) return;
    try {
      final initial = file == null ? null : store.attachmentBytes(file);
      final DayAttachment? value;
      if (kind == AttachmentKind.voice) {
        final result = await showVoiceNote(
          context,
          day,
          initial: initial,
          durationMs: file?.durationMs ?? 0,
          readOnly: readOnly,
        );
        value = result == null
            ? null
            : DayAttachment.create(
                kind,
                result.bytes,
                durationMs: result.durationMs,
              );
      } else {
        final result = await showInkNote(
          context,
          day,
          initial: initial,
          readOnly: readOnly,
        );
        value = result == null ? null : DayAttachment.create(kind, result);
      }
      // Rotation can replace the card while the editor and its owner survive.
      if (value != null) onChanged?.call(kind, value);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(s.mediaOpenError)));
      }
    }
  }

  Future<void> _remove(BuildContext context, DayAttachment file) async {
    final s = Strings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        backgroundColor: dialog.palette.surface,
        title: Text(s.mediaRemove),
        content: Text('${file.kind.title(s)}\n\n${s.mediaRemoveHint}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('media-remove-confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(foregroundColor: dialog.palette.pink),
            child: Text(s.mediaRemove),
          ),
        ],
      ),
    );
    if (ok == true) onChanged?.call(file.kind, null);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final readOnly = onChanged == null;
    final files = [
      for (final kind in AttachmentKind.values)
        ...attachments.where((a) => a.kind == kind),
    ];
    if (compact) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final file in files)
              _Tag(
                kind: file.kind,
                label: file.kind == AttachmentKind.voice
                    ? _duration(file.durationMs)
                    : file.kind.shortTitle(s),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!readOnly) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  s.note,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: palette.text,
                  ),
                ),
              ),
              for (final kind in AttachmentKind.values.where(
                (k) => k.available,
              ))
                IconButton(
                  key: ValueKey('day-${kind.name}'),
                  tooltip: kind.title(s),
                  onPressed: () => _open(context, kind),
                  icon: Icon(kind.icon, size: 22),
                  color: palette.accent,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                  ),
                ),
            ],
          ),
          if (voiceDraftSaved)
            Semantics(
              liveRegion: true,
              child: Text(
                s.voiceDraftSaved,
                style: TextStyle(fontSize: 13, color: context.palette.mint),
              ),
            ),
          const SizedBox(height: 4),
          CustomPaint(
            painter: palette.outlined
                ? _NoteRuling(
                    palette.border.withValues(alpha: .47),
                    MediaQuery.textScalerOf(context).scale(16) * 27 / 16,
                  )
                : null,
            child: textField!,
          ),
        ],
        for (final file in files)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Material(
              color: context.palette.field,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: context.palette.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      key: ValueKey(
                        '${readOnly ? "archive" : "day"}-attachment-${file.kind.name}',
                      ),
                      onTap: file.kind.available
                          ? () => _open(context, file.kind)
                          : null,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          10,
                          10,
                          4,
                          10,
                        ),
                        child: Row(
                          children: [
                            if (file.kind == AttachmentKind.ink)
                              _InkThumbnail(
                                key: ValueKey(file.id),
                                store: store,
                                file: file,
                              )
                            else
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: context.palette.pink
                                    .withValues(alpha: .12),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: context.palette.pink,
                                ),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.kind.title(s),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (file.kind == AttachmentKind.voice)
                                    Text(
                                      _duration(file.durationMs),
                                      style: TextStyle(
                                        color: context.palette.muted,
                                        fontSize: 13,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (readOnly && file.kind.available)
                              Icon(
                                Icons.chevron_right_rounded,
                                color: context.palette.muted,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (!readOnly)
                    IconButton(
                      key: ValueKey('remove-${file.kind.name}'),
                      tooltip: '${s.mediaRemove} · ${file.kind.title(s)}',
                      onPressed: () => _remove(context, file),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: context.palette.muted,
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteRuling extends CustomPainter {
  const _NoteRuling(this.color, this.lineHeight);

  final Color color;
  final double lineHeight;

  @override
  void paint(Canvas canvas, Size size) {
    if (lineHeight <= 0) return;
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = lineHeight; y <= size.height; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
  }

  @override
  bool shouldRepaint(_NoteRuling oldDelegate) =>
      oldDelegate.color != color || oldDelegate.lineHeight != lineHeight;
}

class _Tag extends StatelessWidget {
  const _Tag({required this.kind, required this.label});
  final AttachmentKind kind;
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: kind.color(context).withValues(alpha: .09),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kind.icon, size: 17, color: kind.color(context)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: kind.color(context),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _InkThumbnail extends StatefulWidget {
  const _InkThumbnail({
    required super.key,
    required this.store,
    required this.file,
  });
  final JournalStore store;
  final DayAttachment file;
  @override
  State<_InkThumbnail> createState() => _InkThumbnailState();
}

class _InkThumbnailState extends State<_InkThumbnail> {
  late final Uint8List? _data = _load();

  Uint8List? _load() {
    try {
      return widget.store.attachmentBytes(widget.file);
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 44,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: _data == null
          ? Icon(Icons.broken_image_outlined, color: context.palette.muted)
          : InkPreview(_data),
    ),
  );
}
