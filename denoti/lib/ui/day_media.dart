import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'ink_note.dart';
import 'native_services.dart';
import 'voice_note.dart';

const _lavender = Color(0xffc2b0ff);
const _pink = Color(0xffff9ebd);
const _muted = Color(0xffbdc4dd);

extension on AttachmentKind {
  bool get available => this == AttachmentKind.ink || hasAppleServices;
  Color get color => this == AttachmentKind.voice ? _pink : _lavender;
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
        backgroundColor: const Color(0xff181d32),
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
            style: TextButton.styleFrom(foregroundColor: _pink),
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
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xfff6f6ff),
                  ),
                ),
              ),
              for (final kind in AttachmentKind.values.where(
                (k) => k.available,
              ))
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: IconButton.filledTonal(
                    key: ValueKey('day-${kind.name}'),
                    tooltip: kind.title(s),
                    onPressed: () => _open(context, kind),
                    icon: Icon(kind.icon, size: 22),
                    style: IconButton.styleFrom(
                      foregroundColor: kind.color,
                      backgroundColor: kind.color.withValues(alpha: .11),
                      minimumSize: const Size.square(42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (voiceDraftSaved)
            Semantics(
              liveRegion: true,
              child: Text(
                s.voiceDraftSaved,
                style: const TextStyle(fontSize: 13, color: Color(0xff86e6c8)),
              ),
            ),
          const SizedBox(height: 10),
          textField!,
        ],
        for (final file in files)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Material(
              color: const Color(0xff11162b),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xff333b57)),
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
                              const CircleAvatar(
                                radius: 18,
                                backgroundColor: Color(0xff39283f),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  color: _pink,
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
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 13,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            if (readOnly && file.kind.available)
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: _muted,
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
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: _muted,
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

class _Tag extends StatelessWidget {
  const _Tag({required this.kind, required this.label});
  final AttachmentKind kind;
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: kind.color.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(kind.icon, size: 17, color: kind.color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: kind.color,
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
          ? const Icon(Icons.broken_image_outlined, color: _muted)
          : InkPreview(_data),
    ),
  );
}
