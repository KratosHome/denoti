part of 'plans_page.dart';

Color _taskAccent(PlanDraft plan, AppPalette palette) {
  if (plan.color case final color?) return taskTint(color, palette);
  if (plan.areaId case final id?) return areaColor(id, palette);
  return palette.accent;
}

Duration _taskFeedbackDuration(BuildContext context, bool pressed) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: pressed ? 85 : 145);

class _TaskLink extends StatefulWidget {
  const _TaskLink({
    super.key,
    required this.onTap,
    required this.accent,
    required this.child,
    this.done = false,
  });

  final VoidCallback? onTap;
  final Color accent;
  final Widget child;
  final bool done;

  @override
  State<_TaskLink> createState() => _TaskLinkState();
}

class _TaskLinkState extends State<_TaskLink> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final duration = _taskFeedbackDuration(context, _pressed);
    final idle = widget.done ? p.muted : p.text;
    final active = widget.onTap != null && (_pressed || _hovered);
    return InkWell(
      onTap: widget.onTap,
      onHighlightChanged: (value) => setState(() => _pressed = value),
      onHover: (value) => setState(() => _hovered = value),
      splashFactory: NoSplash.splashFactory,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: widget.accent.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedScale(
        alignment: AlignmentDirectional.centerStart.resolve(
          Directionality.of(context),
        ),
        scale: _pressed && duration != Duration.zero ? .98 : 1,
        curve: Curves.easeOutCubic,
        duration: duration,
        child: AnimatedDefaultTextStyle(
          duration: duration,
          curve: Curves.easeOutCubic,
          style: DefaultTextStyle.of(context).style
              .copyWith(color: active ? widget.accent : idle),
          child: widget.child,
        ),
      ),
    );
  }
}

ButtonStyle _completionStyle(Color tint) => ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size(52, 56)),
  overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  splashFactory: NoSplash.splashFactory,
  foregroundBuilder: (context, states, child) {
    final pressed = states.contains(WidgetState.pressed);
    final hover = states.contains(WidgetState.hovered);
    final focus = states.contains(WidgetState.focused);
    final duration = _taskFeedbackDuration(context, pressed);
    return AnimatedScale(
      duration: duration,
      curve: Curves.easeOutCubic,
      scale: pressed && duration != Duration.zero ? .9 : 1,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tint.withValues(
            alpha: pressed
                ? .27
                : hover
                ? .12
                : 0,
          ),
          boxShadow: [
            if (pressed || hover || focus)
              BoxShadow(
                color: tint.withValues(alpha: focus ? .24 : .1),
                spreadRadius: pressed ? 6 : 4,
              ),
          ],
        ),
        child: child,
      ),
    );
  },
);

WidgetStateColor _checkFeedback(Color accent) => WidgetStateColor.resolveWith(
  (states) => accent.withValues(
    alpha: states.contains(WidgetState.focused)
        ? .24
        : states.contains(WidgetState.pressed)
        ? .18
        : .1,
  ),
);
