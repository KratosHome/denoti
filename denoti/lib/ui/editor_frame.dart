import 'package:material_ui/material_ui.dart';

import 'keyboard_dismiss.dart';

/// Keeps editor actions visible when there is room. In a short viewport the
/// header and actions scroll with the fields instead of squeezing them out.
class EditorFrame extends StatelessWidget {
  const EditorFrame({
    super.key,
    this.header,
    this.action,
    this.actionPadding = EdgeInsets.zero,
    this.shrinkWrap = false,
    this.keyboardVisible,
    required this.child,
  }) : assert(keyboardVisible == null || action != null);

  final Widget? header, action;
  final EdgeInsetsGeometry actionPadding;
  final bool shrinkWrap;
  final Widget child;

  /// Pass visibility from above the Scaffold to host the dismiss button
  /// in this editor. Other editors keep the app-wide keyboard controls.
  final bool? keyboardVisible;
  bool get handlesKeyboard => keyboardVisible != null;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxHeight < 220;
      final keyboard =
          keyboardVisible == true && ModalRoute.isCurrentOf(context) == true;
      final button = action;
      final footer = button == null
          ? null
          : Padding(
              padding: actionPadding,
              child: keyboard && !compact
                  ? Row(
                      children: [
                        Expanded(child: button),
                        const SizedBox(width: 8),
                        const KeyboardDismissButton(),
                      ],
                    )
                  : button,
            );
      // Keep the fields in the same element slots across keyboard changes.
      final body = Column(
        mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) SizedBox(child: compact ? null : header),
          Flexible(
            fit: shrinkWrap ? FlexFit.loose : FlexFit.tight,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null) SizedBox(child: compact ? header : null),
                  child,
                  if (compact && footer != null) footer,
                ],
              ),
            ),
          ),
          if (!compact && footer != null) footer,
        ],
      );
      if (!handlesKeyboard) return body;
      return Row(
        children: [
          Expanded(child: body),
          if (compact && keyboard)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: KeyboardDismissButton(),
            ),
        ],
      );
    },
  );
}
