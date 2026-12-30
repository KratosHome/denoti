import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, listEquals;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../app_time/app_rule_delivery.dart';
import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_limit_editor.dart';
import 'app_theme.dart';
import 'app_time_links.dart';
import 'app_usage_limits.dart';
import 'area_style.dart';
import 'segments.dart';
import 'storage_page.dart' show JournalButton;
import 'sync_editor.dart';
import 'work_timer.dart' show formatElapsed;

part 'app_usage_charts.dart';

enum _Grouping { apps, areas }

typedef _Usage = ({
  String bundleID,
  String name,
  int ms,
  Map<String, int> days,
  String? areaId,
  int? planId,
  Map<String, int> taskDays,
});

extension on _Usage {
  int matched(DateTime? day) =>
      (day == null
              ? taskDays.values.fold<int>(0, (sum, value) => sum + value)
              : taskDays[_dayKey(day)] ?? 0)
          .clamp(0, ms);
}

class _Group {
  _Group(this.target);
  final UsageLink target;
  int ms = 0;
  final apps = <String>[];

  Color color(AppPalette p) => target.area != null
      ? areaColor(target.area!.id, p)
      : target.planId != null
      ? p.accent
      : p.muted;
}

List<_Group> _groupByArea(
  List<_Usage> rows,
  UsageTargets targets,
  DateTime? day,
) {
  final groups = <String?, _Group>{};
  for (final app in rows) {
    final link = targets.resolve(areaId: app.areaId, planId: app.planId);
    final group = link.area == null ? link : UsageLink(area: link.area);
    final credited = link.key == null
        ? 0
        : link.planId == null || defaultTargetPlatform == TargetPlatform.android
        ? app.ms
        : app.matched(day);
    void add(UsageLink target, int ms) {
      if (ms <= 0) return;
      final bucket = groups.putIfAbsent(target.key, () => _Group(target));
      bucket.ms += ms;
      bucket.apps.add(
        ms == app.ms ? app.name : '${app.name} (${_elapsed(ms)})',
      );
    }

    add(group, credited);
    add(const UsageLink(), app.ms - credited);
  }
  return groups.values.toList()..sort((a, b) => b.ms.compareTo(a.ms));
}

String _elapsed(int ms) => formatElapsed(Duration(milliseconds: ms));
String _dayKey(DateTime day) =>
    (day.year * 10000 + day.month * 100 + day.day).toString().padLeft(8, '0');

class DeviceAppUsage extends StatefulWidget {
  const DeviceAppUsage({
    super.key,
    required this.store,
    required this.today,
    required this.from,
    required this.to,
    required this.builder,
    this.desktopUsage,
    this.sync,
    this.ruleRevision = 0,
    this.current = true,
  });

  final JournalStore store;
  final DesktopUsage? desktopUsage;
  final JournalSync? sync;
  final int ruleRevision;
  final DateTime today;
  final DateTime from;
  final DateTime to;
  final bool current;
  final Widget Function(Widget summary, Widget? ranking, Widget? limits)
  builder;

  @override
  State<DeviceAppUsage> createState() => _DeviceAppUsageState();
}

class _DeviceAppUsageState extends State<DeviceAppUsage> {
  bool get _android => defaultTargetPlatform == TargetPlatform.android;
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  int _revision = 0;
  bool? _enabled;
  String? _unavailable;
  bool _failed = false;
  bool _changing = false;
  List<_Usage> _apps = const [];
  Map<String, UsageLimit> _limits = const {};
  bool _savingLimit = false;
  DateTime? _day;
  String? _expanded;
  _Grouping _grouping = _Grouping.apps;
  final _icons = <String, Future<Uint8List?>>{};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _load(resumed: true),
      onInactive: () => _timer?.cancel(),
    );
    _load();
  }

  @override
  void didUpdateWidget(DeviceAppUsage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.from != oldWidget.from || widget.to != oldWidget.to) {
      _apps = const [];
      _day = null;
      _expanded = null;
      _load();
    } else if (widget.current != oldWidget.current ||
        oldWidget.ruleRevision != widget.ruleRevision ||
        widget.today != oldWidget.today && _limits.isNotEmpty) {
      _load();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _openSettings() async {
    if (_changing) return;
    setState(() => _changing = true);
    var opened = false;
    try {
      opened =
          await AppTimeAccess.channel
              .invokeMethod<bool>('androidUsageSettings')
              .timeout(const Duration(seconds: 3), onTimeout: () => false) ==
          true;
    } on PlatformException {
      opened = false;
    } finally {
      if (mounted) {
        setState(() {
          _changing = false;
          if (!opened) _failed = true;
        });
      }
    }
  }

  Future<void> _load({bool? enabled, bool resumed = false}) async {
    _timer?.cancel();
    final revision = ++_revision;
    if (enabled != null) setState(() => _changing = true);
    if (_android && resumed && _enabled == true) {
      // Do not display the previous report until Usage Access is confirmed.
      setState(() {
        _enabled = null;
        _apps = const [];
        _limits = const {};
        _failed = false;
      });
    }
    try {
      final desktop = widget.desktopUsage;
      final report = desktop != null
          ? await desktop.report(widget.from, widget.to, enabled: enabled)
          : await AppTimeAccess.channel
                .invokeMapMethod<String, dynamic>(
                  _android ? 'androidUsage' : 'macUsage',
                  {
                    'from': widget.from.millisecondsSinceEpoch,
                    'to': widget.to.millisecondsSinceEpoch,
                    if (_android && resumed) 'refresh': true,
                    'enabled': ?enabled,
                  },
                )
                .timeout(Duration(seconds: _android ? 12 : 3));
      if (!mounted || revision != _revision) return;
      if (report case {'enabled': bool tracking, 'apps': List rows}) {
        _enabled = tracking;
        _unavailable = switch (report['status']) {
          'wayland' => 'wayland',
          'unavailable' => 'unavailable',
          _ => null,
        };
        if (desktop != null && !tracking && _changing) _icons.clear();
        _failed = report['failed'] == true;
        if (_android && !tracking) {
          _icons.clear();
          _day = null;
          _expanded = null;
        }
        _limits = UsageLimit.decode(
          _android && !tracking ? null : report['limits'],
        );
        _apps = [
          if (!_android || tracking)
            for (final row in rows)
              if (row case {'name': String name, 'milliseconds': int ms}
                  when ms > 0 && name.isNotEmpty)
                (
                  bundleID: switch (row['bundleID']) {
                    String id => id,
                    _ => '',
                  },
                  name: name,
                  ms: ms,
                  areaId: row['areaID'] as String?,
                  planId: row['planID'] as int?,
                  taskDays: switch (row['taskDays']) {
                    Map values => values.cast<String, int>(),
                    _ => const <String, int>{},
                  },
                  days: switch (row['days']) {
                    Map values => values.cast<String, int>(),
                    _ => const <String, int>{},
                  },
                ),
        ];
      } else {
        _failed = true;
      }
    } on PlatformException catch (error) {
      if (!mounted || revision != _revision) return;
      if (error.details case bool running) _enabled = running;
      _failed = true;
    } on TimeoutException {
      if (!mounted || revision != _revision) return;
      _failed = true;
    }
    setState(() => _changing = false);
    if (!_android &&
        (widget.current || _limits.values.any((limit) => limit.enabled)) &&
        _enabled == true &&
        !_failed &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _timer = Timer(const Duration(seconds: 5), _load);
    }
  }

  Future<void> _editLink(_Usage app, UsageLink initial) =>
      withSyncEditor(widget.store, () => _changeLink(app, initial));

  Future<void> _changeLink(_Usage app, UsageLink initial) async {
    final link = await chooseUsageLink(
      context,
      widget.store,
      appName: app.name,
      initial: initial,
      canUnlink: app.planId != null || app.areaId != null,
    );
    if (!mounted || link == null) return;
    try {
      final sync = widget.sync;
      final rule = sync?.boundAppRule(app.bundleID);
      final areaId = link.planId == null ? link.area?.id : null;
      if (rule != null &&
          (rule.conflicted ||
              sync!.appRulePending(app.bundleID) ||
              link.area?.id == 'love')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              link.area?.id == 'love'
                  ? Strings.of(context).appRulePrivate
                  : Strings.of(context).appRulePending,
            ),
          ),
        );
        return;
      }
      final saved = await writeUsageLink(
        app.bundleID,
        desktop: widget.desktopUsage,
        areaId: areaId,
        planId: link.planId,
      );
      if (!mounted) return;
      if (saved) {
        if (rule != null &&
            sync!.enabled &&
            sync.boundAppRule(app.bundleID)?.version == rule.version) {
          final updated = sync.saveAppRule(
            id: rule.id,
            name: rule.name,
            settings: rule.settings,
            areaId: areaId,
            planId: link.planId,
          );
          sync.bindAppRule(
            app.bundleID,
            updated,
            alertsAllowed: sync.appRuleAlertsAllowed(app.bundleID),
          );
        }
        await _load();
      } else {
        showLinkError(context);
      }
    } on Object {
      if (mounted) showLinkError(context);
    }
  }

  Future<void> _editLimit(String id, String name) async {
    final settings = await editUsageLimit(
      context,
      id: id,
      today: widget.today,
      initial: _limits[id],
      sync: widget.sync,
      label: Row(
        children: [
          _appIcon(id, context.palette),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (mounted && settings != null) {
      await _saveLimit(settings, fromEditor: true);
    }
  }

  Future<void> _saveLimit(
    Map<String, Object> settings, {
    bool fromEditor = false,
  }) async {
    if (_savingLimit) return;
    final app = _apps.where((a) => a.bundleID == settings['id']).firstOrNull;
    final previous = _limits[settings['id']];
    final plan = app?.planId ?? previous?.planId;
    final area = app?.areaId ?? previous?.areaId;
    final task = plan == null ? null : widget.store.latestPlan(plan);
    if (settings['appRuleId'] == 'new' &&
        (plan != null && task == null ||
            area != null &&
                !widget.store.listAreas().any(
                  (a) => a.id == area && a.visible,
                ))) {
      showLinkError(context);
      return;
    }
    setState(() => _savingLimit = true);
    final saved = await withSyncEditor(
      widget.store,
      () => saveUsageLimit(
        context,
        settings,
        desktop: widget.desktopUsage,
        sync: widget.sync,
        previous: previous,
        areaId: task?.areaId ?? area,
        planId: plan,
        fromEditor: fromEditor,
      ),
    );
    if (mounted && saved) await _load();
    if (mounted) setState(() => _savingLimit = false);
  }

  Future<Uint8List?> _loadIcon(String id) async {
    final method = widget.desktopUsage != null
        ? 'desktopAppIcon'
        : _android
        ? 'androidAppIcon'
        : 'macAppIcon';
    final bytes = await AppTimeAccess.channel.invokeMethod<Uint8List>(
      method,
      id,
    );
    // Windows learns icons when the app first becomes active after a restart.
    if (bytes == null && defaultTargetPlatform == TargetPlatform.windows) {
      _icons.remove(id);
    }
    return bytes;
  }

  Widget _appIcon(String id, AppPalette theme) {
    final fallback = Icon(Icons.apps_rounded, color: theme.muted);
    return SizedBox.square(
      dimension: 30,
      child: id.isEmpty
          ? fallback
          : FutureBuilder<Uint8List?>(
              key: ValueKey(id),
              future: _icons.putIfAbsent(id, () => _loadIcon(id)),
              builder: (context, snapshot) {
                final bytes = snapshot.data;
                if (bytes == null || bytes.isEmpty) return fallback;
                return Image.memory(
                  bytes,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => fallback,
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    final enabled = _enabled;
    final total = _apps.fold(0, (sum, app) => sum + app.ms);
    final body = TextStyle(color: p.muted, fontSize: 14, height: 1.45);
    final title = TextStyle(
      color: p.text,
      fontSize: 17,
      fontWeight: FontWeight.w800,
    );
    final colors = <Color>{p.accent, p.mint, p.gold, p.blue, p.pink}.toList();
    final days = _daily(_apps);
    final multi = days.length > 1;
    final selected = _day;
    final rows = selected == null ? _apps : _forDay(selected);
    final shown = selected == null ? total : days[selected] ?? 0;
    final targets = UsageTargets(widget.store);
    final groups = _grouping == _Grouping.areas
        ? _groupByArea(rows, targets, selected)
        : null;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (enabled == null && !_failed)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_unavailable != null) ...[
          const SizedBox(height: 12),
          Text(
            _unavailable == 'wayland' ? s.appTimeWayland : s.appTimeUnavailable,
            style: body,
          ),
        ] else if (_android && enabled == false) ...[
          const SizedBox(height: 18),
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: p.softAccent,
              child: Icon(Icons.lock_clock_outlined, size: 34, color: p.accent),
            ),
          ),
          const SizedBox(height: 16),
          Text(s.appTimePermission, style: title, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            s.appTimeAndroidConsent,
            style: body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          JournalButton(
            key: const ValueKey('app-time-access'),
            text: s.appTimeAndroidSettings,
            onTap: _openSettings,
          ),
        ] else if (enabled != null) ...[
          SwitchListTile.adaptive(
            key: const ValueKey('app-time-tracking'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.appTimeTracking, style: title),
            subtitle: Text(
              enabled ? s.settingsOn : s.settingsOff,
              style: body.copyWith(color: enabled ? p.mint : p.muted),
            ),
            value: enabled,
            onChanged: _changing
                ? null
                : (value) => _android ? _openSettings() : _load(enabled: value),
          ),
          if (widget.desktopUsage != null)
            Text(enabled ? s.appTimeIdle : s.appTimeDesktopHint, style: body)
          else if (!enabled)
            Text(s.appTimeTrackingHint, style: body),
        ],
        if (_failed) ...[
          Text(s.appTimeError, style: body.copyWith(color: p.danger)),
          TextButton(onPressed: _load, child: Text(s.retry)),
        ] else if (_apps.isEmpty &&
            _unavailable == null &&
            enabled != null &&
            (!_android || enabled)) ...[
          const Divider(height: 28),
          Text(s.appTimeEmpty, style: title),
          if (enabled && widget.current) ...[
            const SizedBox(height: 6),
            Text(s.appTimeWaiting, style: body),
          ],
        ],
        if (!_failed && _apps.isNotEmpty) ...[
          const Divider(height: 28),
          if (multi) ...[
            _total(context, shown),
            const SizedBox(height: 8),
            UsageDailyBars(
              key: const ValueKey('app-time-days'),
              days: days,
              color: p.accent,
              selected: selected,
              onSelect: (date) => setState(() {
                _day = _day == date ? null : date;
                _expanded = null;
              }),
            ),
          ] else
            Center(
              child: SizedBox.square(
                dimension: 184,
                child: CustomPaint(
                  key: const ValueKey('app-time-share'),
                  painter: groups == null
                      ? _ShareRing([
                          for (final app in _apps) app.ms / total,
                        ], colors)
                      : _ShareRing(
                          [for (final g in groups) g.ms / total],
                          [for (final g in groups) g.color(p)],
                        ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(23),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _total(context, total),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
    final limits = _limits.isEmpty || _failed
        ? null
        : UsageLimitsPanel(
            today: widget.today,
            limits: _limits.values,
            sync: widget.sync,
            busy: _savingLimit,
            appIcon: (id) => _appIcon(id, p),
            onEdit: (limit) => _editLimit(limit.id, limit.name ?? limit.id),
            onSave: _saveLimit,
          );
    if (rows.isEmpty || _failed) return widget.builder(summary, null, limits);
    final percent = NumberFormat.percentPattern(s.localeName)
      ..maximumFractionDigits = 1;
    final ranking = LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(365);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JournalSegments(
              prefix: 'app-time-group',
              options: {
                _Grouping.apps:
                    '${s.apps} · ${NumberFormat.decimalPattern(s.localeName).format(rows.length)}',
                _Grouping.areas: s.appTimeByArea,
              },
              selected: _grouping,
              onChanged: (value) => setState(() => _grouping = value),
            ),
            const SizedBox(height: 6),
            if (groups != null)
              for (final group in groups)
                _groupRow(context, group, group.ms / shown)
            else
              for (final (i, app) in rows.indexed)
                _row(
                  context,
                  app,
                  targets.resolve(areaId: app.areaId, planId: app.planId),
                  app.ms / shown,
                  colors[i % colors.length],
                  percent,
                  expandable: multi && selected == null,
                  compact: compact,
                ),
          ],
        );
      },
    );
    return widget.builder(summary, ranking, limits);
  }

  Map<DateTime, int> _daily(List<_Usage> apps) {
    final result = <DateTime, int>{};
    for (
      var date = widget.from;
      date.isBefore(widget.to);
      date = DateTime(date.year, date.month, date.day + 1)
    ) {
      final key = _dayKey(date);
      result[date] = apps.fold(0, (sum, app) => sum + (app.days[key] ?? 0));
    }
    return result;
  }

  List<_Usage> _forDay(DateTime date) {
    final key = _dayKey(date);
    return [
      for (final app in _apps)
        if (app.days[key] case final ms? when ms > 0)
          (
            bundleID: app.bundleID,
            name: app.name,
            ms: ms,
            days: app.days,
            planId: app.planId,
            areaId: app.areaId,
            taskDays: app.taskDays,
          ),
    ]..sort(
      (a, b) => a.ms == b.ms
          ? a.bundleID.compareTo(b.bundleID)
          : b.ms.compareTo(a.ms),
    );
  }

  Widget _total(BuildContext context, int milliseconds) {
    final s = Strings.of(context);
    final p = context.palette;
    final date = _day;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (date == null)
          Text(s.totalCount, style: TextStyle(fontSize: 14, color: p.muted))
        else
          ActionChip(
            key: const ValueKey('app-time-clear-day'),
            label: Text(DateFormat.MMMEd(s.localeName).format(date)),
            avatar: const Icon(Icons.close_rounded, size: 16),
            tooltip: s.close,
            onPressed: () => setState(() => _day = null),
          ),
        Text(
          _elapsed(milliseconds),
          key: const ValueKey('app-time-total'),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: p.accent,
            fontSize: 28,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _groupRow(BuildContext context, _Group group, double share) {
    final p = context.palette;
    final target = group.target;
    final area = target.area;
    final color = group.color(p);
    final style = TextStyle(
      color: p.text,
      fontWeight: FontWeight.w700,
      fontSize: 15,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (area != null)
                AreaBadge(area.id, icon: area.icon)
              else
                Icon(
                  target.planId == null
                      ? Icons.link_off_rounded
                      : Icons.timer_outlined,
                  color: color,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  target.label(Strings.of(context)),
                  style: style,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _elapsed(group.ms),
                key: ValueKey(
                  'app-time-group-total-${target.key ?? 'unlinked'}',
                ),
                textDirection: TextDirection.ltr,
                style: style,
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: share,
            minHeight: 5,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: p.raised,
            color: color,
          ),
          const SizedBox(height: 6),
          Text(
            group.apps.join(' · '),
            style: TextStyle(color: p.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    _Usage app,
    UsageLink link,
    double share,
    Color color,
    NumberFormat percent, {
    required bool expandable,
    required bool compact,
  }) {
    final p = context.palette;
    final expanded = expandable && _expanded == app.bundleID;
    final value = share < .001
        ? '<${percent.format(.001)}'
        : percent.format(share);
    const digits = [FontFeature.tabularFigures()];
    final time = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: p.text,
      fontFeatures: digits,
    );
    final s = Strings.of(context);
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          app.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: time.copyWith(fontSize: 15),
        ),
        if (link.key != null) ...[
          Text(
            link.label(s),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: p.muted),
          ),
          if (link.planId != null && !_android)
            Wrap(
              spacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.timer_outlined, size: 14, color: p.mint),
                Text(
                  _elapsed(app.matched(_day)),
                  textDirection: TextDirection.ltr,
                  style: time.copyWith(fontSize: 13, color: p.mint),
                ),
              ],
            ),
        ],
      ],
    );
    final figures = Wrap(
      spacing: 10,
      children: [
        Text(value, style: time.copyWith(color: color, fontSize: 13)),
        Text(_elapsed(app.ms), textDirection: TextDirection.ltr, style: time),
      ],
    );
    return Column(
      children: [
        InkWell(
          key: ValueKey('app-time-app-${app.bundleID}'),
          borderRadius: BorderRadius.circular(10),
          onTap: expandable
              ? () => setState(() => _expanded = expanded ? null : app.bundleID)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    _appIcon(app.bundleID, p),
                    const SizedBox(width: 8),
                    if (compact)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [name, figures],
                        ),
                      )
                    else ...[
                      Expanded(child: name),
                      const SizedBox(width: 8),
                      figures,
                    ],
                    if (expandable)
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        color: p.muted,
                        size: 20,
                      ),
                    if (app.bundleID.isNotEmpty)
                      IconButton(
                        key: ValueKey('app-time-limit-${app.bundleID}'),
                        tooltip: '${s.appLimit} · ${app.name}',
                        onPressed: _savingLimit
                            ? null
                            : () => _editLimit(app.bundleID, app.name),
                        color: _limits[app.bundleID]?.enabled == true
                            ? p.gold
                            : p.muted,
                        icon: Icon(
                          _limits[app.bundleID]?.enabled == true
                              ? Icons.hourglass_top_rounded
                              : Icons.hourglass_empty_rounded,
                          size: 20,
                        ),
                      ),
                    if (app.bundleID.isNotEmpty)
                      IconButton(
                        key: ValueKey('app-time-link-${app.bundleID}'),
                        tooltip: '${s.appTimeLink} · ${app.name}',
                        onPressed: () => _editLink(app, link),
                        color: link.key == null ? p.muted : p.accent,
                        icon: Icon(
                          link.key == null
                              ? Icons.add_link_rounded
                              : Icons.link_rounded,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: share,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: p.raised,
                  color: color,
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: UsageDailyBars(
              key: ValueKey('app-time-details-${app.bundleID}'),
              days: _daily([app]),
              color: color,
            ),
          ),
      ],
    );
  }
}
