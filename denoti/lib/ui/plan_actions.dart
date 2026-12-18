part of 'plans_page.dart';

enum _Action { edit, notes, remove }

const _danger = Color(0xffff93aa);

Future<T?> _actions<T>(
  BuildContext context, {
  required String title,
  required String details,
  Widget? footer,
  required List<
    ({T result, String key, String label, IconData icon, Color color})
  >
  options,
}) {
  final s = Strings.of(context);
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: const Color(0xff101528),
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheet) => SafeArea(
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
                  child: Text(title, style: _title.copyWith(fontSize: 21)),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(sheet),
                  icon: const Icon(Icons.close_rounded, color: _soft),
                ),
              ],
            ),
            Text(details, style: _meta.copyWith(fontSize: 14)),
            const SizedBox(height: 20),
            Material(
              color: _card,
              shape: _shape,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final option in options) ...[
                    if (option != options.first)
                      const Divider(height: 1, color: _line, indent: 54),
                    ListTile(
                      key: ValueKey(option.key),
                      leading: Icon(option.icon, color: option.color),
                      title: Text(
                        option.label,
                        style: _title.copyWith(
                          fontSize: 16,
                          color: option.color,
                        ),
                      ),
                      onTap: () => Navigator.pop(sheet, option.result),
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
        color: _lavender,
      ),
      (
        result: _Action.notes,
        key: 'plan-action-notes',
        label: s.notesForTask,
        icon: Icons.note_alt_outlined,
        color: _lavender,
      ),
      (
        result: _Action.remove,
        key: 'plan-action-remove',
        label: s.planRemove,
        icon: Icons.delete_outline_rounded,
        color: _danger,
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
        color: _lavender,
      ),
      (
        result: false,
        key: 'plan-scope-future',
        label: s.planFollowing,
        icon: Icons.repeat_rounded,
        color: _lavender,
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
    builder: (dialog) => AlertDialog(
      scrollable: true,
      backgroundColor: _card,
      title: Text(s.planRemoveConfirm, style: _title.copyWith(fontSize: 20)),
      content: Text(
        lines.join('\n'),
        style: _meta.copyWith(fontSize: 16, height: 1.55),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const ValueKey('plan-confirm-remove'),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(s.planRemove, style: const TextStyle(color: _danger)),
        ),
      ],
    ),
  );
  return confirmed == true;
}
