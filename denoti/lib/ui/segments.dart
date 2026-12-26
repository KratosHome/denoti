import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class JournalSegments<T extends Enum> extends StatelessWidget {
  const JournalSegments({
    super.key,
    this.fontSize = 14,
    required this.prefix,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final String prefix;
  final double fontSize;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => JournalSegmentBar<T>(
    fontSize: fontSize,
    selected: selected,
    onSelect: onChanged,
    options: [
      for (final option in options.entries)
        (
          id: '$prefix-${option.key.name}',
          label: option.value,
          value: option.key,
          icon: null,
        ),
    ],
  );
}

class JournalSegmentBar<T> extends StatelessWidget {
  const JournalSegmentBar({
    super.key,
    this.fontSize = 14,
    required this.selected,
    required this.options,
    required this.onSelect,
  });

  final double fontSize;
  final T? selected;
  final List<({String id, T value, String label, IconData? icon})> options;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final minHeight = Theme.of(context).platform == TargetPlatform.android
        ? 48.0
        : 44.0;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(p.radius - 3),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(p.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in options)
                Expanded(
                  child: Semantics(
                    key: ValueKey(option.id),
                    selected: option.value == selected,
                    child: TextButton(
                      onPressed: () => onSelect(option.value),
                      style: TextButton.styleFrom(
                        minimumSize: Size(0, minHeight),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 4,
                        ),
                        shape: shape,
                        elevation: option.value == selected ? 1 : 0,
                        shadowColor: Colors.black.withValues(alpha: .14),
                        backgroundColor: option.value == selected
                            ? p.surface
                            : Colors.transparent,
                        foregroundColor: option.value == selected
                            ? p.accent
                            : p.muted,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (option.icon != null &&
                              MediaQuery.textScalerOf(context)
                                      .scale(fontSize) <=
                                  16) ...[
                            Icon(option.icon, size: 17),
                            const SizedBox(width: 4),
                          ],
                          Flexible(
                            child: Text(
                              option.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight: option.value == selected
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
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
}
