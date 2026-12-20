import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

class KeyboardDismissButton extends StatelessWidget {
  const KeyboardDismissButton({super.key, this.showLabel = false});

  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    const buttonKey = ValueKey('hide-keyboard');
    const icon = Icon(Icons.keyboard_hide_rounded);
    final label = Strings.of(context).hideKeyboard;
    void dismiss() => FocusManager.instance.primaryFocus?.unfocus();
    return TextFieldTapRegion(
      child: showLabel
          ? TextButton.icon(
              key: buttonKey,
              style: TextButton.styleFrom(
                foregroundColor: context.palette.accent,
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: dismiss,
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              icon: icon,
            )
          : Semantics(
              label: label,
              child: IconButton(
                key: buttonKey,
                onPressed: dismiss,
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(44),
                  backgroundColor: context.palette.field,
                  foregroundColor: context.palette.accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: icon,
              ),
            ),
    );
  }
}
