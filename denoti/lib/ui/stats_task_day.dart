part of 'insights.dart';

class _TaskDay extends StatelessWidget {
  const _TaskDay({
    required this.store,
    required this.day,
    required this.areaIds,
  });

  final JournalStore store;
  final DateTime day;
  final Set<String> areaIds;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: store.workRevision,
    builder: (context, _, _) {
      final s = Strings.of(context);
      final p = context.palette;
      final done = <PlanOccurrence>[], pending = <PlanOccurrence>[];
      final Map<String, Area> areas;
      try {
        areas = {
          for (final a in store.listAreas(includeRemoved: true)) a.id: a,
        };
        for (final item in store.statsTasksOn(day, areaIds: areaIds)) {
          (item.done ? done : pending).add(item);
        }
      } on Object {
        return Padding(
          padding: const EdgeInsets.all(18),
          child: Text(s.readError, style: p.sub),
        );
      }
      final total = done.length + pending.length;
      final date = _dateLabel(
        DateFormat.yMMMMEEEEd(s.localeName).format(day),
        s,
      );
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: CustomScrollView(
          key: const ValueKey('stats-task-day'),
          shrinkWrap: true,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          total == 0
                              ? s.tasks
                              : '${s.tasks} · ${_ratio(s, done.length, total)}',
                          style: p.pageTitle(22),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('stats-tasks-calendar'),
                        tooltip: s.calendar,
                        icon: Icon(
                          Icons.calendar_today_outlined,
                          color: p.accent,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                      ),
                      IconButton(
                        key: const ValueKey('stats-tasks-close'),
                        tooltip: s.close,
                        icon: Icon(Icons.close_rounded, color: p.muted),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Text(date, style: p.sub),
                  if (areaIds.isNotEmpty)
                    Text(
                      [
                        for (final id in areaIds)
                          if (areas[id] case final a?) areaTitle(s, a),
                      ].join(', '),
                      style: p.sub.copyWith(color: p.accent),
                    ),
                  const SizedBox(height: 14),
                  if (total == 0)
                    Text(s.planEmpty, style: p.sub)
                  else
                    LinearProgressIndicator(
                      value: done.length / total,
                      color: p.mint,
                      backgroundColor: p.border,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(4),
                    ),
                ],
              ),
            ),
            for (final items in [done, pending])
              if (items.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 4),
                    child: Semantics(
                      header: true,
                      child: Text(
                        '${items.first.done ? s.planCompleted : s.statsRemaining} · ${_amount(s, items.length)}',
                        style: p.heading.copyWith(fontSize: 16),
                      ),
                    ),
                  ),
                ),
                SliverList.builder(
                  key: ValueKey(
                    items.first.done
                        ? 'stats-tasks-done'
                        : 'stats-tasks-pending',
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return _TaskDayRow(
                      key: ValueKey('stats-task-toggle-${item.id}'),
                      store: store,
                      item: item,
                      area: areas[item.plan.areaId],
                    );
                  },
                ),
              ],
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      );
    },
  );
}

class _TaskDayRow extends StatelessWidget {
  const _TaskDayRow({
    super.key,
    required this.store,
    required this.item,
    required this.area,
  });

  final JournalStore store;
  final PlanOccurrence item;
  final Area? area;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final minutes = item.plan.minutes;
    final time = TimeOfDay(
      hour: minutes ~/ 60,
      minute: minutes % 60,
    ).format(context);
    final label = area == null ? s.planNoArea : areaTitle(s, area!);
    return Semantics(
      checked: item.done,
      label: item.done ? s.planUndo : s.planCheck,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () =>
            togglePlanCompletion(context, store, item, warnAboutTimers: true),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                item.done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: item.done ? p.mint : p.muted,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.plan.title,
                      style: p.heading.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text('$time · $label', style: p.sub),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
