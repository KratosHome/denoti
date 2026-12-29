import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

const _choices = [0xffc2b0ff, 0xff93bfff, 0xff76ddc1, 0xfff8cd86, 0xffff93b2];

String taskColorLabel(Strings s, int? value) => switch (value) {
  null => s.colorAuto,
  0xffc2b0ff => s.colorLavender,
  0xff93bfff => s.colorBlue,
  0xff76ddc1 => s.colorMint,
  0xfff8cd86 => s.colorGold,
  0xffff93b2 => s.colorPink,
  _ => '#${value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
};

/// Keep the stored, user-selected swatch intact when adjusting foreground contrast.
Color taskTint(int value, AppPalette palette) {
  final swatch = Color(value);
  final luminance = swatch.computeLuminance();
  if (palette.light && luminance > .14) {
    return Color.lerp(swatch, Colors.black, .6)!;
  }
  if (!palette.light && luminance < .28) {
    return Color.lerp(swatch, Colors.white, .6)!;
  }
  return swatch;
}

class TaskColorPicker extends StatelessWidget {
  const TaskColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return ColorChoicePicker(
      title: s.planColor,
      keyPrefix: 'plan-color',
      value: value,
      onChanged: onChanged,
      choices: {
        for (final argb in _choices)
          argb: (taskColorLabel(s, argb), Color(argb)),
        if (value != null && !_choices.contains(value))
          value!: (taskColorLabel(s, value), Color(value!)),
      },
    );
  }
}

class ColorChoicePicker extends StatelessWidget {
  const ColorChoicePicker({
    super.key,
    required this.title,
    required this.keyPrefix,
    required this.choices,
    required this.value,
    required this.onChanged,
  });

  final String title, keyPrefix;
  final Map<int, (String, Color)> choices;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final automatic = Strings.of(context).colorAuto;
    final palette = context.palette;
    final options = <int?, (String, Color)>{
      null: (automatic, palette.softAccent),
      ...choices,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title · ${choices[value]?.$1 ?? automatic}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Wrap(
          children: [
            for (final MapEntry(key: choice, value: (label, tint))
                in options.entries)
              Semantics(
                selected: value == choice,
                button: true,
                label: label,
                child: Tooltip(
                  message: label,
                  excludeFromSemantics: true,
                  child: InkResponse(
                    key: ValueKey('$keyPrefix-${choice ?? 'auto'}'),
                    onTap: () => onChanged(choice),
                    radius: 24,
                    child: SizedBox.square(
                      dimension: 48,
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 36,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: value == choice
                                  ? palette.text
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tint,
                            ),
                            child: Icon(
                              choice == null
                                  ? Icons.auto_awesome_outlined
                                  : value == choice
                                  ? Icons.check_rounded
                                  : null,
                              size: 18,
                              color: choice == null
                                  ? palette.accent
                                  : tint.computeLuminance() < .18
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
