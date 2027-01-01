part of 'support_page.dart';

class _ScreenshotPreview extends StatefulWidget {
  const _ScreenshotPreview({
    required this.screenshot,
    this.editable = false,
    this.onRemove,
  });

  final SupportScreenshot screenshot;
  final bool editable;
  final VoidCallback? onRemove;

  @override
  State<_ScreenshotPreview> createState() => _ScreenshotPreviewState();
}

class _ScreenshotPreviewState extends State<_ScreenshotPreview> {
  @override
  void dispose() {
    // A private attachment should not stay in the shared image cache.
    if (widget.screenshot.bytes case final data?) {
      unawaited(MemoryImage(data).evict());
    }
    super.dispose();
  }

  void _open(Uint8List bytes) {
    final s = Strings.of(context);
    final p = context.palette;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog.fullscreen(
        backgroundColor: p.surface,
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 18),
                  Expanded(child: Text(s.supportScreenshot, style: _label)),
                  const CloseButton(key: ValueKey('support-screenshot-close')),
                ],
              ),
              Expanded(
                child: InteractiveViewer(
                  maxScale: 6,
                  child: SizedBox.expand(
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      semanticLabel: s.supportScreenshot,
                      errorBuilder: (_, _, _) =>
                          Center(child: Text(s.supportScreenshotError)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final bytes = widget.screenshot.bytes;
    return JournalCard(
      padding: const EdgeInsetsDirectional.only(
        start: 6,
        end: 4,
        top: 4,
        bottom: 4,
      ),
      child: Row(
        children: [
          Expanded(
            child: bytes == null
                ? Text(
                    s.supportScreenshotError,
                    style: _small(p).copyWith(color: p.danger),
                  )
                : TextButton(
                    key: const ValueKey('support-screenshot-preview'),
                    onPressed: widget.editable && widget.onRemove == null
                        ? null
                        : () => _open(bytes),
                    style: TextButton.styleFrom(
                      foregroundColor: p.accent,
                      padding: const EdgeInsets.all(4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            bytes,
                            width: 54,
                            height: 58,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(s.supportScreenshotPreview)),
                        const SizedBox(width: 4),
                        const Icon(Icons.zoom_in_rounded, size: 21),
                      ],
                    ),
                  ),
          ),
          if (widget.editable)
            IconButton(
              key: const ValueKey('support-screenshot-remove'),
              tooltip: s.supportScreenshotRemove,
              onPressed: widget.onRemove,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
        ],
      ),
    );
  }
}
