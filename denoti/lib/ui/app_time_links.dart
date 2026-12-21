import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'note_links.dart' show pickJournalTask;

class UsageLink {
  const UsageLink({this.area, this.planId, this.plan});

  final Area? area;
  final int? planId;
  final PlanDraft? plan;

  String? get key => planId != null
      ? 'plan:$planId'
      : area != null
      ? 'area:${area!.id}'
      : null;

  String label(Strings s) => [
    if (area case final a?) areaTitle(s, a),
    if (plan case final task?) task.title,
    if (key == null) s.appTimeUnlinked,
  ].join(' · ');
}

// Resolve local IDs against the current journal. Hidden areas and deleted
// tasks must never turn a timer-only link into automatic attribution.
class UsageTargets {
  UsageTargets(this.store);

  final JournalStore store;
  late final areas = {
    for (final a in store.listAreas())
      if (a.visible && a.id != 'cycle') a.id: a,
  };
  final _plans = <int, UsageLink>{};

  UsageLink resolve({String? areaId, int? planId}) {
    if (planId == null && areaId == null) return const UsageLink();
    if (planId == null) return UsageLink(area: areas[areaId]);
    return _plans.putIfAbsent(planId, () {
      final plan = store.latestPlan(planId);
      if (plan == null || !visible(plan)) return const UsageLink();
      return UsageLink(area: areas[plan.areaId], planId: planId, plan: plan);
    });
  }

  bool visible(PlanDraft plan) =>
      plan.areaId == null || areas.containsKey(plan.areaId);

  UsageLink forGroup(String key) {
    if (key.startsWith('area:')) return resolve(areaId: key.substring(5));
    if (key.startsWith('plan:')) {
      return resolve(planId: int.tryParse(key.substring(5)));
    }
    return const UsageLink();
  }

  // A Screen Time area report includes apps assigned to its tasks. Only
  // opaque group keys cross the native boundary, never journal titles.
  Map<String, List<String>> taskGroups(Iterable<String> keys) {
    final result = <String, List<String>>{};
    for (final key in keys) {
      final target = forGroup(key);
      if (target.planId != null && target.area != null) {
        (result['area:${target.area!.id}'] ??= []).add(key);
      }
      result[key] ??= [];
    }
    return result;
  }
}

void showLinkError(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(Strings.of(context).appTimeLinkError)),
    );
}

Future<UsageLink?> chooseUsageLink(
  BuildContext context,
  JournalStore store, {
  String? appName,
  UsageLink initial = const UsageLink(),
  bool canUnlink = false,
}) {
  final targets = UsageTargets(store);
  var link = initial;
  final pickingApps = appName == null;
  return showDialog<UsageLink>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, update) {
        final s = Strings.of(context);
        final p = context.palette;
        final area = link.area;
        final task = link.plan;
        Future<void> chooseTask() async {
          final item = await pickJournalTask(
            context,
            store,
            include: (item) =>
                targets.visible(item.series) &&
                targets.visible(item.plan) &&
                (area == null || item.series.areaId == area.id),
          );
          if (item == null || !context.mounted) return;
          update(() => link = targets.resolve(planId: item.id));
        }

        return AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          backgroundColor: p.surface,
          title: Text(
            s.appTimeLink,
            style: TextStyle(
              fontSize: 20,
              color: p.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SizedBox(
            width: 370,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (appName != null) ...[
                  Text(
                    appName,
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: s.noteLinkArea,
                    border: const OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      key: const ValueKey('app-link-area'),
                      isExpanded: true,
                      isDense: true,
                      value: area?.id ?? '',
                      items: [
                        DropdownMenuItem(value: '', child: Text(s.planNoArea)),
                        for (final a in targets.areas.values)
                          DropdownMenuItem(
                            value: a.id,
                            child: Row(
                              key: ValueKey('app-link-area-${a.id}'),
                              children: [
                                Icon(
                                  areaIcon(a.id, icon: a.icon),
                                  size: 18,
                                  color: areaColor(a.id, p),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    areaTitle(s, a),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (id) =>
                          update(() => link = targets.resolve(areaId: id)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const ValueKey('app-link-task'),
                        onPressed: chooseTask,
                        icon: Icon(
                          task == null
                              ? Icons.add_task_rounded
                              : Icons.timer_outlined,
                          size: 19,
                        ),
                        label: Text(
                          task?.title ?? s.noteLinkTask,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ),
                    if (task != null)
                      IconButton(
                        key: const ValueKey('app-link-no-task'),
                        tooltip: s.appTimeNoTask,
                        onPressed: () =>
                            update(() => link = UsageLink(area: area)),
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
                if (task?.repeating == true)
                  Text(s.noteLinkSeries, style: TextStyle(color: p.accent)),
                const SizedBox(height: 12),
                Text(
                  pickingApps
                      ? s.appTimeFilterHint
                      : task != null
                      ? defaultTargetPlatform == TargetPlatform.android
                            ? s.appTimeAndroidTask
                            : s.appTimeDuringTask
                      : area != null
                      ? s.appTimeAutomatic
                      : s.appTimeUnlinked,
                  style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
          actions: [
            if (canUnlink)
              TextButton(
                key: const ValueKey('app-link-unlink'),
                onPressed: () => Navigator.pop(context, const UsageLink()),
                child: Text(s.noteUnlink, style: TextStyle(color: p.danger)),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(s.cancel),
            ),
            FilledButton(
              key: const ValueKey('app-link-save'),
              onPressed: link.key == null
                  ? null
                  : () => Navigator.pop(context, link),
              child: Text(pickingApps ? s.appTimeSelectApps : s.save),
            ),
          ],
        );
      },
    ),
  );
}
