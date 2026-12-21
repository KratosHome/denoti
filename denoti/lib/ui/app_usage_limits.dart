import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_time/app_rule_delivery.dart';
import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart' show openAlertSettings;
import 'app_limit_editor.dart';
import 'app_theme.dart';
import 'app_time_links.dart';
import 'sync_editor.dart';
import 'work_timer.dart' show formatElapsed;

void _error(BuildContext context, {String? message, bool settings = false}) {
  final s = Strings.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message ?? s.appLimitError),
        action: settings
            ? SnackBarAction(label: s.settings, onPressed: openAlertSettings)
            : null,
      ),
    );
}

Future<bool> saveUsageLimit(
  BuildContext context,
  Map<String, Object> settings, {
  bool ios = false,
  DesktopUsage? desktop,
  JournalSync? sync,
  String? areaId,
  int? planId,
  UsageLimit? previous,
  required bool fromEditor,
}) async {
  try {
    final appId = settings['id'] as String;
    final remove = settings['remove'] == true;
    final bound = sync?.boundAppRule(appId);
    final selection = settings['appRuleId'] as String? ?? bound?.id ?? '';
    final creating = selection == 'new';
    final shared = !remove && selection.isNotEmpty;
    final selected = shared && !creating ? sync?.appRule(selection) : null;
    final s = Strings.of(context);
    final lead = settings['notifyBefore'];
    if (!fromEditor && lead is int && settings['enabled'] == true) {
      final status = await requestUsageAlertPermission();
      if (!context.mounted) return false;
      if (status != 'ok') {
        final denied = status == 'denied';
        _error(
          context,
          message: denied ? s.alertDenied : s.alertFailed,
          settings: denied,
        );
        return false;
      }
    }
    if (shared &&
        (sync?.enabled != true ||
            !creating &&
                (selected == null ||
                    selected.conflicted ||
                    selected.unavailableLink ||
                    (fromEditor &&
                        settings['appRuleVersion'] != selected.version) ||
                    (!fromEditor && sync!.appRulePending(appId))))) {
      _error(context, message: s.syncStale);
      return false;
    }
    if (shared && (areaId == 'love' || areaId == 'cycle')) {
      _error(context, message: s.appRulePrivate);
      return false;
    }
    final local = <String, Object>{
      'id': appId,
      if (remove) 'remove': true else ...portableSettings(settings),
      if (settings['restrictAccess'] == true) 'restrictAccess': true,
    };
    if (!await writeUsageLimit(s, local, desktop: desktop, ios: ios)) {
      if (context.mounted) _error(context);
      return false;
    }
    if (!shared) {
      sync?.unbindAppRule(appId);
      return true;
    }
    if (!sync!.enabled || !context.mounted) return false;
    if (selected != null &&
        !ios &&
        fromEditor &&
        !await writeUsageLink(
          appId,
          desktop: desktop,
          areaId: selected.areaId,
          planId: selected.planId,
        )) {
      await writeUsageLimit(
        s,
        previous?.settings() ?? {'id': appId, 'remove': true},
        desktop: desktop,
      );
      if (context.mounted) _error(context, message: s.appTimeLinkError);
      return false;
    }
    if (!sync.enabled ||
        !context.mounted ||
        selected != null &&
            sync.appRule(selection)?.version != selected.version) {
      if (context.mounted) _error(context, message: s.syncStale);
      return false;
    }
    final portable = portableSettings(local);
    // An iOS goal can use the same duration, but cannot schedule the alert.
    final existingLead = selected?.settings['notifyBefore'];
    if (ios &&
        isLongGoal(local) &&
        existingLead is int &&
        existingLead < (local['minutes'] as int)) {
      portable['notifyBefore'] = existingLead;
    }
    final rule = sync.saveAppRule(
      id: selected?.id,
      name: selected?.name ?? settings['appRuleName'] as String,
      settings: portable,
      areaId: creating ? (planId == null ? areaId : null) : selected?.areaId,
      planId: creating ? planId : selected?.planId,
    );
    sync.bindAppRule(
      appId,
      rule,
      alertsAllowed: lead != null && local['enabled'] == true,
    );
    return true;
  } on PlatformException catch (e) {
    if (!context.mounted) return false;
    final s = Strings.of(context);
    _error(
      context,
      message: switch (e.code) {
        'monitorUnavailable' => s.appLimitMonitorError,
        'restrictionUnavailable' => s.appLimitRestrictError,
        _ => s.appLimitError,
      },
    );
    return false;
  } on Object {
    if (context.mounted) _error(context);
    return false;
  }
}

String _time(int ms) => formatElapsed(Duration(milliseconds: ms));

Widget _nativeView(BuildContext context, String id, {DateTimeRange? usage}) {
  final locale = Strings.of(context).localeName;
  final dark = !context.palette.light;
  return SizedBox(
    height: 36,
    child: UiKitView(
      key: ValueKey((id, usage, locale, dark)),
      viewType: usage == null
          ? 'app.denoti.journal/app-limit-label'
          : 'app.denoti.journal/app-usage-report',
      creationParamsCodec: const StandardMessageCodec(),
      creationParams: {
        'dark': dark,
        'locale': locale,
        if (usage == null)
          'id': id
        else ...{
          'limitID': id,
          'from': usage.start.millisecondsSinceEpoch,
          'to': DateUtils.addDaysToDate(usage.end, 1).millisecondsSinceEpoch,
        },
      },
    ),
  );
}

class UsageLimitsPanel extends StatelessWidget {
  const UsageLimitsPanel({
    super.key,
    required this.today,
    required this.limits,
    required this.busy,
    required this.onEdit,
    required this.onSave,
    this.onAdd,
    this.appIcon,
    this.sync,
  });

  final DateTime today;
  final Iterable<UsageLimit> limits;
  final bool busy;
  final ValueChanged<UsageLimit> onEdit;
  final ValueChanged<Map<String, Object>> onSave;
  final VoidCallback? onAdd;
  final Widget Function(String id)? appIcon;
  final JournalSync? sync;

  @override
  Widget build(BuildContext context) {
    final source = sync;
    if (source == null || !source.enabled) return _panel(context);
    return ValueListenableBuilder(
      valueListenable: source.revision,
      builder: (context, _, _) => _panel(context),
    );
  }

  Widget _panel(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.hourglass_top_rounded, size: 21, color: p.gold),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                s.appLimits,
                style: TextStyle(
                  color: p.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        if (onAdd != null) ...[
          const SizedBox(height: 8),
          Text(
            s.appLimitSelect,
            style: TextStyle(color: p.muted, fontSize: 14),
          ),
          TextButton.icon(
            key: const ValueKey('app-limit-add'),
            onPressed: busy ? null : onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(s.appLimitAdd),
          ),
        ],
        for (final limit in limits) ...[
          const Divider(height: 22),
          _item(context, limit),
        ],
      ],
    );
  }

  Widget _item(BuildContext context, UsageLimit limit) {
    final s = Strings.of(context);
    final p = context.palette;
    final range = limit.range(today);
    final future = range.start.isAfter(today);
    final ended = range.end.isBefore(today);
    final goal = appIcon == null && limitDays(range) > 7;
    // Compare the same whole seconds shown in the elapsed time.
    final used = limit.usedMs == null ? null : limit.usedMs! ~/ 1000 * 1000;
    final cap = limit.minutes * Duration.millisecondsPerMinute;
    final muted = TextStyle(color: p.muted, fontSize: 13, height: 1.4);
    final strong = TextStyle(color: p.text, fontWeight: FontWeight.w700);
    final color = used != null && used >= cap ? p.danger : p.mint;
    final showUsage = limit.enabled && !future;
    final rule = sync?.boundAppRule(limit.id);
    final pending =
        rule != null &&
        (rule.conflicted ||
            rule.unavailableLink ||
            sync!.appRulePending(limit.id));
    return Column(
      key: ValueKey('app-limit-item-${limit.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (appIcon != null) ...[
              appIcon!(limit.id),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: appIcon == null
                  ? _nativeView(context, limit.id)
                  : Text(
                      limit.name ?? limit.id,
                      style: strong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            IconButton(
              key: ValueKey('app-limit-edit-${limit.id}'),
              icon: const Icon(Icons.edit_outlined, size: 19),
              tooltip: s.dayEdit,
              color: p.accent,
              onPressed: busy ? null : () => onEdit(limit),
            ),
            Switch.adaptive(
              key: ValueKey('app-limit-toggle-${limit.id}'),
              value: limit.enabled,
              onChanged: busy || pending
                  ? null
                  : (value) => onSave(limit.settings(active: value)),
            ),
          ],
        ),
        if (rule != null)
          TextButton.icon(
            onPressed: busy ? null : () => onEdit(limit),
            icon: Icon(
              pending ? Icons.sync_problem_rounded : Icons.sync_rounded,
              size: 17,
            ),
            label: Text(
              pending ? '${rule.name} · ${s.appRulePending}' : rule.name,
            ),
          ),
        Text(
          [
            if (goal) s.appLimitGoal,
            limitPeriodLabel(s, limit.period),
            _time(cap),
          ].join(' · '),
          style: strong,
        ),
        Text(limitRangeLabel(s, range), style: muted),
        if (limit.enabled &&
            limit.restrictAccess &&
            !ended &&
            !goal &&
            appIcon == null) ...[
          Row(
            children: [
              Icon(Icons.lock_clock_outlined, size: 16, color: p.gold),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  limit.restricted && !future
                      ? s.appLimitRestricted
                      : s.appLimitRestrictHint,
                  style: muted.copyWith(color: p.gold),
                ),
              ),
            ],
          ),
          if (limit.restricted && !future)
            Text(accessRestoredLabel(s, range.end), style: muted),
        ],
        if (limit.enabled && !ended && limit.notifyBefore != null)
          Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                size: 16,
                color: p.accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  limit.notifyBefore == 0
                      ? s.appLimitAtEnd
                      : s.planMinutesBefore('${limit.notifyBefore}'),
                  style: muted,
                ),
              ),
            ],
          ),
        if (!showUsage || ended)
          Text(
            !limit.enabled
                ? s.settingsOff
                : future
                ? s.appLimitUpcoming
                : s.appLimitEnded,
            style: muted.copyWith(color: p.gold),
          ),
        if (showUsage && used != null) ...[
          const SizedBox(height: 10),
          LinearProgressIndicator(
            key: ValueKey('app-limit-progress-${limit.id}'),
            value: (used / cap).clamp(0, 1),
            minHeight: 6,
            color: color,
            backgroundColor: p.raised,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text('${s.appLimitUsed} ${_time(used)}', style: muted),
              if (!ended || used >= cap)
                Text(
                  used == cap
                      ? s.appLimitReached
                      : '${used > cap ? s.appLimitOver : s.appLimitLeft} ${_time((used - cap).abs())}',
                  style: muted.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ] else if (showUsage)
          Row(
            children: [
              Flexible(child: Text(s.appLimitUsed, style: muted)),
              Expanded(
                child: _nativeView(
                  context,
                  limit.id,
                  usage: DateTimeRange(
                    start: range.start,
                    end: ended ? range.end : today,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class ScreenTimeLimits extends StatefulWidget {
  const ScreenTimeLimits({
    super.key,
    required this.store,
    required this.today,
    required this.revision,
    this.sync,
    this.ruleRevision = 0,
  });
  final JournalStore store;
  final DateTime today;
  final int? revision;
  final JournalSync? sync;
  final int ruleRevision;

  @override
  State<ScreenTimeLimits> createState() => _ScreenTimeLimitsState();
}

class _ScreenTimeLimitsState extends State<ScreenTimeLimits> {
  Map<String, UsageLimit> _limits = const {};
  bool _busy = false;
  bool _reloadPending = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ScreenTimeLimits oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ruleRevision != oldWidget.ruleRevision) {
      if (_busy) {
        _reloadPending = true;
      } else {
        _load();
      }
    } else if (!_busy &&
        widget.revision != null &&
        (oldWidget.revision != widget.revision ||
            oldWidget.today != widget.today) &&
        _limits.values.any((limit) => limit.enabled && limit.restrictAccess)) {
      _load();
    }
  }

  Future<void> _load() => _run(_readLimits);

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      while (mounted && _reloadPending) {
        await _readLimits();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _readLimits() async {
    _reloadPending = false;
    try {
      final rows = await screenTimeLimitsChannel
          .invokeListMethod<Object?>('usageLimits')
          .timeout(const Duration(seconds: 3));
      if (!mounted) return;
      _limits = UsageLimit.decode(rows);
      _failed = false;
    } on PlatformException {
      _failed = true;
    } on TimeoutException {
      _failed = true;
    }
  }

  Future<void> _edit([UsageLimit? initial]) =>
      _run(() => withSyncEditor(widget.store, () => _openEditor(initial)));

  Future<void> _openEditor(UsageLimit? initial) async {
    try {
      final id =
          initial?.id ??
          await screenTimeLimitsChannel.invokeMethod<String>('selectLimitApp');
      if (id == null || !mounted) return;
      final settings = await editUsageLimit(
        context,
        id: id,
        today: widget.today,
        initial: _limits[id],
        label: _nativeView(context, id),
        screenTime: true,
        sync: widget.sync,
      );
      if (settings != null && mounted) await _save(settings, fromEditor: true);
    } on PlatformException {
      if (mounted) _error(context);
    }
  }

  Future<void> _save(
    Map<String, Object> settings, {
    bool fromEditor = false,
  }) async {
    final saved = await saveUsageLimit(
      context,
      settings,
      ios: true,
      sync: widget.sync,
      previous: _limits[settings['id']],
      fromEditor: fromEditor,
    );
    if (mounted && saved) await _readLimits();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.revision == null) return const SizedBox.shrink();
    final s = Strings.of(context);
    if (_failed) {
      return Column(
        children: [
          Text(s.appLimitError),
          TextButton(onPressed: _load, child: Text(s.retry)),
        ],
      );
    }
    return UsageLimitsPanel(
      key: ValueKey(widget.revision),
      sync: widget.sync,
      today: widget.today,
      limits: _limits.values,
      busy: _busy,
      onAdd: _edit,
      onEdit: _edit,
      onSave: (settings) =>
          _run(() => withSyncEditor(widget.store, () => _save(settings))),
    );
  }
}

String ruleSummary(Strings s, Map<String, Object> settings) {
  final limit = UsageLimit.decode([
    {'id': 'rule', ...settings},
  ]).values.single;
  return [
    limit.custom == null
        ? limitPeriodLabel(s, limit.period)
        : limitRangeLabel(s, limit.custom!),
    _time(limit.minutes * Duration.millisecondsPerMinute),
    if (!limit.enabled) s.settingsOff,
    if (limit.notifyBefore case final lead?)
      lead == 0 ? s.appLimitAtEnd : s.appLimitWarning(lead),
  ].join(' · ');
}

class AppRulesPanel extends StatelessWidget {
  const AppRulesPanel({super.key, required this.sync, required this.store});
  final JournalSync sync;
  final JournalStore store;

  Future<void> _delete(BuildContext context, AppRule rule) async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.appRuleDelete),
        content: Text('${rule.name}\n\n${s.appRuleStopHint}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-app-rule'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true || !sync.enabled) return;
    if (sync.appRule(rule.id)?.version != rule.version) {
      _error(context, message: s.syncStale);
      return;
    }
    try {
      sync.deleteAppRule(rule.id);
    } on Object {
      _error(context);
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: sync.revision,
    builder: (context, _, _) {
      if (!sync.enabled) return const SizedBox.shrink();
      final rules = sync.appRules;
      final s = Strings.of(context);
      final p = context.palette;
      final targets = UsageTargets(store);
      return Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(p.radius),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          key: const ValueKey('shared-app-rules'),
          leading: Icon(Icons.sync_rounded, color: p.accent),
          title: Text(
            '${s.appRules} · ${rules.length}',
            style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.appRulesHint, style: TextStyle(color: p.muted)),
            if (!sync.hasAppRulePeers)
              Text(s.appRulesUpdate, style: TextStyle(color: p.gold)),
            for (final rule in rules)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(rule.name),
                subtitle: Text(
                  [
                    ruleSummary(s, rule.settings),
                    if (rule.conflicted)
                      s.syncConflicts
                    else if (rule.unavailableLink)
                      s.appRulePrivate
                    else if (rule.planId != null || rule.areaId != null)
                      targets
                          .resolve(areaId: rule.areaId, planId: rule.planId)
                          .label(s),
                  ].join('\n'),
                ),
                trailing: IconButton(
                  key: ValueKey('delete-app-rule-${rule.id}'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: s.appRuleDelete,
                  onPressed: rule.conflicted
                      ? null
                      : () => _delete(context, rule),
                ),
              ),
          ],
        ),
      );
    },
  );
}
