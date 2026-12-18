part of 'plans_page.dart';

void _workMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> _confirmCompletion(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item,
  VoidCallback complete,
) async {
  final s = Strings.of(context);
  try {
    if (!item.done && store.subtasks(item.id, item.date).isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          backgroundColor: _card,
          title: Text(s.subtaskClearConfirm, style: _title),
          content: Text(item.plan.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              key: const ValueKey('subtask-clear-confirm'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(s.planCheck),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    complete();
  } on Object {
    if (context.mounted) _workMessage(context, s.planError);
  }
}

class AreaTasks extends StatelessWidget {
  const AreaTasks({
    super.key,
    required this.store,
    required this.items,
    this.onOpen,
  });

  final JournalStore store;
  final List<PlanOccurrence> items;
  final ValueChanged<PlanOccurrence>? onOpen;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          const Divider(height: 24, color: _line),
          Row(
            children: [
              Tooltip(
                message: '${s.planCheck} · ${item.plan.title}',
                child: Checkbox(
                  key: ValueKey('area-task-close-${item.id}'),
                  value: false,
                  shape: const CircleBorder(),
                  onChanged: (_) =>
                      _confirmCompletion(context, store, item, () {
                        store.setPlanDone(item, true);
                        unawaited(syncAlerts(context, store));
                      }),
                ),
              ),
              Expanded(
                child: InkWell(
                  key: ValueKey('area-task-${item.id}'),
                  onTap: onOpen == null ? null : () => onOpen!(item),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.plan.title,
                              style: _title.copyWith(fontSize: 16),
                            ),
                            Text(
                              _time(context, item.plan.minutes),
                              style: _meta,
                            ),
                          ],
                        ),
                      ),
                      if (onOpen != null)
                        const Icon(Icons.chevron_right_rounded, color: _soft),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _TaskWork(store: store, item: item),
        ],
      ],
    );
  }
}

class _TaskWork extends StatelessWidget {
  const _TaskWork({required this.store, required this.item});
  final JournalStore store;
  final PlanOccurrence item;

  void _edit(BuildContext context, [PlanSubtask? task]) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _SubtaskEditor(store: store, item: item, task: task),
      ),
    );
  }

  void _remove(BuildContext context, PlanSubtask task) {
    final s = Strings.of(context);
    try {
      store.removeSubtask(task.id);
      _workMessage(context, s.subtaskRemoved);
      unawaited(syncAlerts(context, store));
    } on Object {
      _workMessage(context, s.planError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final target = WorkTarget.plan(item.id, item.date);
    return ValueListenableBuilder(
      valueListenable: store.workRevision,
      builder: (context, _, _) {
        final tasks = store.subtasks(item.id, item.date);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                WorkTimerButton(
                  store: store,
                  target: target,
                  title: item.plan.title,
                  areaId: item.plan.areaId,
                ),
                Flexible(
                  child: WorkTimerStatus(store: store, target: target),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      key: ValueKey('subtask-add-${item.id}'),
                      style: TextButton.styleFrom(
                        foregroundColor: _lavender,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      onPressed: () => _edit(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(
                        s.subtaskAdd,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (tasks.isNotEmpty)
              Semantics(
                container: true,
                label: s.subtaskList,
                child: Material(
                  color: const Color(0xff11162b),
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [for (final task in tasks) _row(context, task)],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, PlanSubtask task) {
    final target = WorkTarget.subtask(task.id);
    return Row(
      key: ValueKey(task.id),
      children: [
        Tooltip(
          message: '${Strings.of(context).subtaskClose} · ${task.title}',
          child: Checkbox(
            key: ValueKey('subtask-close-${task.id}'),
            value: false,
            onChanged: (_) => _remove(context, task),
          ),
        ),
        Expanded(
          child: InkWell(
            key: ValueKey('subtask-open-${task.id}'),
            onTap: () => _edit(context, task),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: _title.copyWith(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (task.details.isNotEmpty)
                    Text(
                      task.details,
                      style: _meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  WorkTimerStatus(store: store, target: target),
                ],
              ),
            ),
          ),
        ),
        WorkTimerButton(
          store: store,
          target: target,
          title: task.title,
          areaId: item.plan.areaId,
        ),
      ],
    );
  }
}

class _SubtaskEditor extends StatefulWidget {
  const _SubtaskEditor({
    required this.store,
    required this.item,
    required this.task,
  });
  final JournalStore store;
  final PlanOccurrence item;
  final PlanSubtask? task;

  @override
  State<_SubtaskEditor> createState() => _SubtaskEditorState();
}

class _SubtaskEditorState extends State<_SubtaskEditor> {
  late final _name = TextEditingController(text: widget.task?.title);
  late final _details = TextEditingController(text: widget.task?.details);
  bool _empty = false;

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    super.dispose();
  }

  void _save() {
    final title = _name.text.trim();
    if (title.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    final item = widget.item;
    try {
      if (widget.task case final task?) {
        widget.store.editSubtask(task.id, title: title, details: _details.text);
      } else {
        widget.store.addSubtask(
          item.id,
          item.date,
          title: title,
          details: _details.text,
        );
      }
      Navigator.pop(context);
    } on Object {
      _workMessage(context, Strings.of(context).planError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final isNew = widget.task == null;
    return _PlanForm(
      keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
      action: FilledButton(
        key: const ValueKey('subtask-save'),
        style: _planActionStyle,
        onPressed: _save,
        child: Text(s.save),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                BackButton(
                  color: _lavender,
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    isNew ? s.subtaskAdd : s.subtaskEdit,
                    style: _title.copyWith(fontSize: 21),
                  ),
                ),
              ],
            ),
            Text(widget.item.plan.title, style: _meta),
            const SizedBox(height: 20),
            TextField(
              key: const ValueKey('subtask-title'),
              controller: _name,
              autofocus: isNew,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: PlanSubtask.maxTitleLength,
              onChanged: (value) {
                if (_empty && value.trim().isNotEmpty) {
                  setState(() => _empty = false);
                }
              },
              decoration: InputDecoration(
                labelText: s.areaName,
                errorText: _empty ? s.emptyName : null,
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: _card,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('subtask-details'),
              controller: _details,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: null,
              maxLength: PlanSubtask.maxDetailsLength,
              decoration: InputDecoration(
                labelText: s.subtaskDetails,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: _card,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
