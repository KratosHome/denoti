part of 'plans_page.dart';

enum _Action { edit, notes, remove }

Future<T?> _actions<T>(
  BuildContext context, {
  required String title,
  required String details,
  Widget? footer,
  required List<
    ({
      T result,
      String key,
      String label,
      IconData icon,
      Color Function(AppPalette) color,
    })
  >
  options,
}) {
  final s = Strings.of(context);
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: context._title.copyWith(fontSize: 21),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close_rounded, color: context.palette.muted),
                ),
              ],
            ),
            Text(details, style: context._meta.copyWith(fontSize: 14)),
            const SizedBox(height: 20),
            Material(
              color: context.palette.surface,
              shape: context._shape,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final option in options) ...[
                    if (option != options.first)
                      Divider(
                        height: 1,
                        color: context.palette.border,
                        indent: 54,
                      ),
                    ListTile(
                      key: ValueKey(option.key),
                      leading: Icon(
                        option.icon,
                        color: option.color(context.palette),
                      ),
                      title: Text(
                        option.label,
                        style: context._title.copyWith(
                          fontSize: 16,
                          color: option.color(context.palette),
                        ),
                      ),
                      onTap: () => Navigator.pop(context, option.result),
                    ),
                  ],
                ],
              ),
            ),
            if (footer != null) ...[const SizedBox(height: 12), footer],
          ],
        ),
      ),
    ),
  );
}

Future<_Action?> _chooseAction(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item,
  Area? area,
) {
  final s = Strings.of(context);
  return _actions<_Action>(
    context,
    title: item.plan.title,
    footer: item.done ? null : _TaskWork(store: store, item: item),
    details: [
      DateFormat.MMMd(s.localeName).format(item.date),
      _time(context, item.plan.minutes),
      _repeat(context, item.plan),
      if (hasAppleServices && item.plan.notifyBefore != null)
        _leadLabel(s, item.plan.notifyBefore),
      if (area != null) areaTitle(s, area),
    ].join(' · '),
    options: [
      (
        result: _Action.edit,
        key: 'plan-action-edit',
        label: s.planEdit,
        icon: Icons.edit_outlined,
        color: (p) => p.accent,
      ),
      (
        result: _Action.notes,
        key: 'plan-action-notes',
        label: s.notesForTask,
        icon: Icons.note_alt_outlined,
        color: (p) => p.accent,
      ),
      (
        result: _Action.remove,
        key: 'plan-action-remove',
        label: s.planRemove,
        icon: Icons.delete_outline_rounded,
        color: (p) => p.danger,
      ),
    ],
  );
}

Future<bool?> _chooseScope(BuildContext context, bool remove) {
  final s = Strings.of(context);
  return _actions<bool>(
    context,
    title: remove ? s.planRemoveConfirm : s.planScope,
    details: s.planSeriesHint,
    options: [
      (
        result: true,
        key: 'plan-scope-one',
        label: s.planOnlyThis,
        icon: Icons.event_outlined,
        color: (p) => p.accent,
      ),
      (
        result: false,
        key: 'plan-scope-future',
        label: s.planFollowing,
        icon: Icons.repeat_rounded,
        color: (p) => p.accent,
      ),
    ],
  );
}

Future<bool> _confirmRemove(
  BuildContext context,
  PlanOccurrence item,
  bool onlyThis,
) async {
  final s = Strings.of(context);
  final lines = [
    item.plan.title,
    DateFormat.yMMMMd(s.localeName).format(item.date),
    if (item.plan.repeating) onlyThis ? s.planOnlyThis : s.planFollowing,
  ];
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: context.palette.surface,
      title: Text(
        s.planRemoveConfirm,
        style: context._title.copyWith(fontSize: 20),
      ),
      content: Text(
        lines.join('\n'),
        style: context._meta.copyWith(fontSize: 16, height: 1.55),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const ValueKey('plan-confirm-remove'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            s.planRemove,
            style: TextStyle(color: context.palette.danger),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}
