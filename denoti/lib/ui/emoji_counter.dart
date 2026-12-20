import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

class EmojiCounter extends StatelessWidget {
  const EmojiCounter({
    super.key,
    required this.emoji,
    required this.value,
    required this.onChanged,
    required this.onHistory,
  });

  final String emoji;
  final int value;
  final ValueChanged<int> onChanged;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName).format(value);
    final tint = context.palette.pink;
    final muted = context.palette.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 30, color: context.palette.border),
        Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 16, color: tint),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                s.privateHistory,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: tint,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          s.relationshipPrivacy,
          style: TextStyle(fontSize: 13, height: 1.4, color: muted),
        ),
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 4, 4),
          decoration: BoxDecoration(
            color: context.palette.field,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.palette.border),
          ),
          child: Row(
            children: [
              Text(
                emoji,
                semanticsLabel: s.emojiCounter,
                style: const TextStyle(fontSize: 23),
                textScaler: TextScaler.noScaling,
              ),
              IconButton(
                key: const ValueKey('counter-history'),
                tooltip: s.counterStats,
                icon: const Icon(Icons.insights_rounded, size: 21),
                color: muted,
                onPressed: onHistory,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      key: const ValueKey('counter-minus'),
                      tooltip: s.counterDown,
                      onPressed: value > 0 ? () => onChanged(value - 1) : null,
                      icon: const Icon(Icons.remove_rounded),
                      color: tint,
                    ),
                    Flexible(
                      child: SizedBox(
                        width: 54,
                        child: Semantics(
                          liveRegion: true,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              number,
                              key: const ValueKey('counter-value'),
                              style: TextStyle(
                                color: value == 0
                                    ? muted
                                    : context.palette.text,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      key: const ValueKey('counter-plus'),
                      tooltip: s.counterUp,
                      onPressed: value < 999
                          ? () => onChanged(value + 1)
                          : null,
                      style: IconButton.styleFrom(
                        foregroundColor: tint,
                        backgroundColor: context.palette.pink.withValues(
                          alpha: .12,
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
