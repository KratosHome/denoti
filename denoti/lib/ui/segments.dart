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
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.palette.border),
      ),
      color: context.palette.surface,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final mode in options.keys)
              Expanded(
                child: Semantics(
                  key: ValueKey('$prefix-${mode.name}'),
                  selected: mode == selected,
                  child: TextButton(
                    onPressed: () => onChanged(mode),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      backgroundColor: mode == selected
                          ? context.palette.softAccent
                          : null,
                      foregroundColor: mode == selected
                          ? context.palette.text
                          : context.palette.muted,
                    ),
                    child: Text(
                      options[mode]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
