import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';

const _choices = [
  null,
  0xffc2b0ff,
  0xff93bfff,
  0xff76ddc1,
  0xfff8cd86,
  0xffff93b2,
];

String taskColorLabel(Strings s, int? value) => switch (value) {
  null => s.colorAuto,
  0xffc2b0ff => s.colorLavender,
  0xff93bfff => s.colorBlue,
  0xff76ddc1 => s.colorMint,
  0xfff8cd86 => s.colorGold,
  0xffff93b2 => s.colorPink,
  _ => '#${value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
};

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
    final choices = [..._choices, if (!_choices.contains(value)) value];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${s.planColor} · ${taskColorLabel(s, value)}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Wrap(
          children: [
            for (final choice in choices)
              Semantics(
                selected: value == choice,
                button: true,
                label: taskColorLabel(s, choice),
                child: Tooltip(
                  message: taskColorLabel(s, choice),
                  excludeFromSemantics: true,
                  child: InkResponse(
                    key: ValueKey('plan-color-${choice ?? 'auto'}'),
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
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: choice == null
                                  ? const Color(0xff373e58)
                                  : Color(choice),
                            ),
                            child: Icon(
                              choice == null
                                  ? Icons.auto_awesome_outlined
                                  : value == choice
                                  ? Icons.check_rounded
                                  : null,
                              size: 18,
                              color:
                                  choice == null ||
                                      Color(choice).computeLuminance() < .25
                                  ? Colors.white
                                  : const Color(0xff211a3f),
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
