part of 'plans_page.dart';

void _workMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> togglePlanCompletion(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item, {
  bool warnAboutTimers = false,
}) => _confirmCompletion(context, store, item, () {
  store.setPlanDone(item, !item.done, now: JournalClock.now());
  unawaited(syncAlerts(context, store));
}, warnAboutTimers: warnAboutTimers);

Future<void> _confirmCompletion(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item,
  VoidCallback complete, {
  bool warnAboutTimers = false,
}) async {
  final s = Strings.of(context);
  try {
    final hasSubtasks =
        !item.done && store.subtasks(item.id, item.date).isNotEmpty;
    if (hasSubtasks ||
        (!item.done &&
            warnAboutTimers &&
            store.workTimer(WorkTarget.plan(item.id, item.date)) != null)) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          backgroundColor: context.palette.surface,
          title: Text(
            hasSubtasks ? s.subtaskClearConfirm : s.planCheck,
            style: context._title,
          ),
          content: Text(
            warnAboutTimers
                ? '${item.plan.title}\n\n${s.statsTimerHint}'
                : item.plan.title,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              key: const ValueKey('subtask-clear-confirm'),
              onPressed: () => Navigator.pop(context, true),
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
    this.initialWork,
  });

  final JournalStore store;
  final DayWorkSnapshot? initialWork;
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
          Divider(height: 24, color: context.palette.border),
          Row(
            children: [
              Tooltip(
                message: '${s.planCheck} · ${item.plan.title}',
                child: Checkbox(
                  key: ValueKey('area-task-close-${item.id}'),
                  value: false,
                  shape: const CircleBorder(),
                  splashRadius: 15,
                  overlayColor: _checkFeedback(
                    _taskAccent(item.plan, context.palette),
                  ),
                  side: BorderSide(
                    color: _taskAccent(item.plan, context.palette),
                    width: 1.9,
                  ),
                  onChanged: (_) => togglePlanCompletion(context, store, item),
                ),
              ),
              Expanded(
                child: _TaskLink(
                  key: ValueKey('area-task-${item.id}'),
                  accent: _taskAccent(item.plan, context.palette),
                  onTap: onOpen == null ? null : () => onOpen!(item),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.plan.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _time(context, item.plan.minutes),
                              style: context._meta,
                            ),
                          ],
                        ),
                      ),
                      if (onOpen != null)
                        Icon(
                          Icons.chevron_right_rounded,
                          color: context.palette.muted,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _TaskWork(store: store, item: item, initialWork: initialWork),
        ],
      ],
    );
  }
}

class _TaskWork extends StatefulWidget {
  const _TaskWork({required this.store, required this.item, this.initialWork});
  final JournalStore store;
  final PlanOccurrence item;
  final DayWorkSnapshot? initialWork;

  @override
  State<_TaskWork> createState() => _TaskWorkState();
}

class _TaskWorkState extends State<_TaskWork> {
  JournalStore get store => widget.store;
  PlanOccurrence get item => widget.item;
  (JournalStore, int, DateTime, int)? _loaded;
  List<PlanSubtask> _tasks = const [];

  void _edit(BuildContext context, [PlanSubtask? task]) {
    FocusScope.of(context).unfocus();
    unawaited(
      withSyncEditor(
        store,
        () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) =>
                _SubtaskEditor(store: store, item: item, task: task),
          ),
        ),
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
      builder: (context, revision, _) {
        final snapshot = widget.initialWork;
        final initial = snapshot != null && snapshot.matches(store, item.date)
            ? snapshot
            : null;
        final key = (store, item.id, item.date, revision);
        if (_loaded != key) {
          _tasks = _loaded == null && initial != null
              ? initial.subtasks(item.id)
              : store.subtasks(item.id, item.date);
          _loaded = key;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                WorkTimerButton(
                  store: store,
                  initialWork: initial,
                  target: target,
                  title: item.plan.title,
                  areaId: item.plan.areaId,
                ),
                TextButton.icon(
                  key: ValueKey('subtask-add-${item.id}'),
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: () => _edit(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    s.subtaskAdd,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            if (_tasks.isNotEmpty)
              Semantics(
                container: true,
                label: s.subtaskList,
                child: Material(
                  color: context.palette.field,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final task in _tasks) _row(context, task, initial),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _row(
    BuildContext context,
    PlanSubtask task,
    DayWorkSnapshot? initial,
  ) {
    final target = WorkTarget.subtask(task.id);
    final accent = _taskAccent(item.plan, context.palette);
    return Padding(
      key: ValueKey(task.id),
      padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 8, 4),
      child: Row(
        children: [
          Tooltip(
            message: '${Strings.of(context).subtaskClose} · ${task.title}',
            child: Checkbox(
              key: ValueKey('subtask-close-${task.id}'),
              value: false,
              splashRadius: 15,
              overlayColor: _checkFeedback(accent),
              onChanged: (_) => _remove(context, task),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (_, box) {
                final inline = box.maxWidth >= 290;
                final text = _TaskLink(
                  key: ValueKey('subtask-open-${task.id}'),
                  accent: accent,
                  onTap: () => _edit(context, task),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (task.details.isNotEmpty)
                          Text(
                            task.details,
                            style: context._meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                );
                final controls = WorkTimerButton(
                  store: store,
                  initialWork: initial,
                  target: target,
                  title: task.title,
                  areaId: item.plan.areaId,
                );
                if (inline) {
                  return Row(
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 8),
                      controls,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: double.infinity, child: text),
                    controls,
                  ],
                );
              },
            ),
          ),
        ],
      ),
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
    final border = OutlineInputBorder(
      borderSide: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(16),
    );
    final decoration = InputDecoration(
      border: border,
      enabledBorder: border,
      filled: true,
      fillColor: context.palette.surface,
      contentPadding: const EdgeInsets.all(16),
      counterText: '',
    );
    return _PlanForm(
      keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
      action: FilledButton(
        key: const ValueKey('subtask-save'),
        style: context._planActionStyle,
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
                IconButton(
                  tooltip: s.back,
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: context.palette.accent,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Text(
                    isNew ? s.subtaskAdd : s.subtaskEdit,
                    style: context._title.copyWith(fontSize: 21),
                  ),
                ),
              ],
            ),
            Text(widget.item.plan.title, style: context._meta),
            const SizedBox(height: 20),
            Text(s.areaName, style: context._title),
            const SizedBox(height: 10),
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
              decoration: decoration.copyWith(
                errorText: _empty ? s.emptyName : null,
                suffixIcon: Icon(
                  Icons.edit_outlined,
                  size: 21,
                  color: context.palette.accent,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(s.subtaskDetails, style: context._title),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('subtask-details'),
              controller: _details,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: null,
              maxLength: PlanSubtask.maxDetailsLength,
              decoration: decoration,
            ),
          ],
        ),
      ),
    );
  }
}
