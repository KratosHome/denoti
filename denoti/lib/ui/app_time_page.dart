import 'package:flutter/foundation.dart' show Factory, defaultTargetPlatform;
import 'package:flutter/gestures.dart' show VerticalDragGestureRecognizer;
import 'package:flutter/services.dart'
    show PlatformException, StandardMessageCodec;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../app_time/usage_summary.dart';
import '../data/journal_store.dart' show JournalStore, JournalSync;
import '../day_page.dart' show JournalLandscape;
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'tabs.dart';
import 'app_time_links.dart';
import 'app_usage_limits.dart';
import 'area_card.dart' show JournalCard;
import 'device_app_usage.dart';
import 'segments.dart';
import 'storage_page.dart' show JournalButton, StorageDevice;
import 'usage_devices.dart';

enum _ReportScope { local, devices }

class AppTimePage extends StatefulWidget {
  const AppTimePage({
    super.key,
    required this.store,
    required this.today,
    required this.onTasks,
    this.desktopUsage,
    this.sync,
    this.syncConfigured,
    this.ruleRevision = 0,
  });

  final JournalStore store;
  final DesktopUsage? desktopUsage;
  final JournalSync? sync;
  final bool? syncConfigured;
  final int ruleRevision;
  final DateTime today;
  final VoidCallback onTasks;

  @override
  State<AppTimePage> createState() => _AppTimePageState();
}

class _AppTimePageState extends State<AppTimePage> {
  UsagePeriod _period = UsagePeriod.day;
  _ReportScope _scope = _ReportScope.local;
  DateTime? _anchor;
  AppTimeAccess? _access = AppTimeAccess.unavailable;
  bool _recheckAccess = false;
  AppLifecycleListener? _lifecycle;
  int _reportRevision = 0;
  Map<String, int> _groups = const {};
  String? _group;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _lifecycle = AppLifecycleListener(onResume: _refresh);
      _refresh();
    }
  }

  @override
  void didUpdateWidget(AppTimePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final anchor = _anchor;
    if (anchor != null &&
        widget.today != oldWidget.today &&
        !_period.start(anchor).isBefore(_period.start(widget.today))) {
      _anchor = null;
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool request = false}) async {
    if (_access == null) {
      // A resume can invalidate a pending status or group lookup.
      _recheckAccess = true;
      return;
    }
    setState(() => _access = null);
    AppTimeAccess access;
    Map<String, int>? groups;
    do {
      _recheckAccess = false;
      access = await (request
          ? AppTimeAccess.request()
          : AppTimeAccess.status());
      if (!mounted) return;
      request = false;
      groups = access == AppTimeAccess.approved && !_recheckAccess
          ? await _readGroups()
          : null;
      if (!mounted) return;
    } while (_recheckAccess);
    setState(() {
      _access = access;
      _groups = groups ?? const {};
      if (_groups.isEmpty) _group = null;
      _reportRevision = access == AppTimeAccess.approved
          ? _reportRevision + 1
          : 0;
    });
  }

  Future<Map<String, int>?> _readGroups() async {
    try {
      return await AppTimeAccess.links
          .invokeMapMethod<String, int>('usageGroups')
          .timeout(const Duration(seconds: 3), onTimeout: () => null);
    } on PlatformException {
      if (mounted) showLinkError(context);
      return null;
    }
  }

  Future<void> _selectApps({String? group, bool clear = false}) async {
    if (_picking) return;
    final key = group ?? (await chooseUsageLink(context, widget.store))?.key;
    if (!mounted || key == null || _access != AppTimeAccess.approved) return;
    setState(() => _picking = true);
    try {
      final changed = await AppTimeAccess.links.invokeMethod<bool>(
        clear ? 'clearUsageGroup' : 'selectUsageApps',
        key,
      );
      if (!mounted || changed == false) return;
      if (changed == null) return showLinkError(context);
      final groups = await _readGroups();
      if (!mounted || groups == null || _access != AppTimeAccess.approved) {
        return;
      }
      setState(() {
        _groups = groups;
        _group = groups.containsKey(key) ? key : null;
        _reportRevision++;
      });
    } on PlatformException {
      if (mounted) showLinkError(context);
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Widget _filters(
    Strings s,
    UsageTargets targets,
    Map<String, List<String>> filters,
    String? group,
  ) {
    int count(String key) => filters[key]!.fold(
      _groups[key] ?? 0,
      (total, task) => total + _groups[task]!,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          key: const ValueKey('app-time-select-apps'),
          icon: const Icon(Icons.add_link_rounded),
          label: Text(s.appTimeLink),
          onPressed: _picking ? null : _selectApps,
        ),
        if (_groups.isNotEmpty) ...[
          DropdownButton<String>(
            key: const ValueKey('app-time-filter'),
            isExpanded: true,
            value: group ?? '',
            items: [
              DropdownMenuItem(value: '', child: Text(s.appTimeAllApps)),
              for (final key in filters.keys)
                DropdownMenuItem(
                  value: key,
                  child: Text(
                    '${targets.forGroup(key).label(s)} · ${count(key)}',
                    key: ValueKey('app-time-filter-$key'),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: _picking
                ? null
                : (key) => setState(() {
                    _group = key == '' ? null : key;
                    _reportRevision++;
                  }),
          ),
          if (group != null)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _picking ? null : () => _selectApps(group: group),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(s.appTimeSelectApps),
                ),
                if (filters[group]!.isEmpty)
                  IconButton(
                    key: const ValueKey('app-time-clear-group'),
                    tooltip: s.noteUnlink,
                    icon: const Icon(Icons.link_off_rounded),
                    onPressed: _picking
                        ? null
                        : () => _selectApps(group: group, clear: true),
                  ),
              ],
            ),
        ],
      ],
    );
  }

  void _goTo(UsagePeriod period, DateTime? date) {
    setState(() {
      _period = period;
      _anchor =
          date != null &&
              period.start(date).isBefore(period.start(widget.today))
          ? date
          : null;
    });
  }

  String _label(Strings s, DateTime first, DateTime to) {
    final day = DateFormat.MMMMd(s.localeName);
    final dated = DateFormat.yMMMMd(s.localeName);
    final last = DateTime(to.year, to.month, to.day - 1);
    return switch (_period) {
      UsagePeriod.day when _anchor == null =>
        '${s.today} · ${day.format(first)}',
      UsagePeriod.day => dated.format(first),
      UsagePeriod.week when _anchor != null && first.year != last.year =>
        '${dated.format(first)} – ${dated.format(last)}',
      UsagePeriod.week =>
        '${day.format(first)} – ${(_anchor == null ? day : dated).format(last)}',
      UsagePeriod.month => DateFormat.yMMMM(s.localeName).format(first),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final device = Theme.of(context).platform;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final localReport =
        widget.desktopUsage != null ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.android;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final headerStyle = p.pageTitle(wide ? 32 : 26, height: 1.3);
    final title = TextStyle(
      color: p.text,
      fontSize: 19,
      height: 1.3,
      fontWeight: FontWeight.w800,
    );
    final body = TextStyle(color: p.muted, fontSize: 15, height: 1.45);
    final access = _access;
    // Keep the authorized platform view in place until the recheck finishes.
    final showReport = _reportRevision > 0;
    final prompt = switch (access) {
      AppTimeAccess.notDetermined => (
        s.appTimePermission,
        s.appTimeConsent,
        s.appTimeAllow,
      ),
      AppTimeAccess.denied => (s.appTimeDenied, null, s.appTimeCheck),
      AppTimeAccess.failed => (s.appTimeError, null, s.retry),
      AppTimeAccess.unavailable => (
        s.appTimeUnavailable,
        ios ? s.appTimeAppleGuide : null,
        null,
      ),
      AppTimeAccess.approved || null => null,
    };

    Widget panel(List<Widget> children) => JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    final from = _period.start(_anchor ?? widget.today);
    final to = _period.shift(from, 1);
    final previous = _period.shift(from, -1);
    final canBrowse = localReport || showReport;
    final heading = Text(
      _label(s, from, to),
      textAlign: TextAlign.center,
      style: body.copyWith(color: p.text, fontWeight: FontWeight.w700),
    );
    final navigation = Row(
      children: [
        IconButton(
          key: const ValueKey('app-time-previous'),
          tooltip: s.statsPrevious,
          color: p.accent,
          onPressed: previous.year > 0 ? () => _goTo(_period, previous) : null,
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(child: heading),
        IconButton(
          key: const ValueKey('app-time-next'),
          tooltip: s.statsNext,
          color: p.accent,
          onPressed: _anchor == null ? null : () => _goTo(_period, to),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
        if (_anchor != null)
          IconButton(
            key: const ValueKey('app-time-current'),
            tooltip: s.statsCurrent,
            color: p.accent,
            onPressed: () => _goTo(_period, null),
            icon: const Icon(Icons.today_outlined, size: 20),
          ),
      ],
    );
    final targets = UsageTargets(widget.store);
    final filters = targets.taskGroups(_groups.keys);
    final group = filters.containsKey(_group) ? _group : null;
    final tasks = filters[group] ?? const <String>[];
    Widget nativeReport({bool devices = false}) => SizedBox(
      height: (MediaQuery.sizeOf(context).height * .56).clamp(260.0, 540.0),
      child: UiKitView(
        key: ValueKey((
          from,
          to,
          s.localeName,
          p.light,
          _reportRevision,
          devices,
          devices ? null : group,
          devices ? '' : tasks.join(','),
        )),
        viewType: 'app.denoti.journal/app-usage-report',
        creationParamsCodec: const StandardMessageCodec(),
        creationParams: {
          'from': from.millisecondsSinceEpoch,
          'to': to.millisecondsSinceEpoch,
          'locale': s.localeName,
          'dark': !p.light,
          if (devices) 'devices': true,
          if (!devices && group != null) 'group': group,
          if (!devices && tasks.isNotEmpty) 'taskGroups': tasks,
        },
        gestureRecognizers: {
          Factory<VerticalDragGestureRecognizer>(
            VerticalDragGestureRecognizer.new,
          ),
        },
      ),
    );
    Widget screenTime() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showReport) ...[
          _filters(s, targets, filters, group),
          const SizedBox(height: 12),
          nativeReport(),
          const SizedBox(height: 8),
          Text(s.appTimeAppleGuide, style: body),
        ] else if (prompt case (final message, final hint, final action)) ...[
          const SizedBox(height: 22),
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: p.softAccent,
              child: Icon(
                switch (access) {
                  AppTimeAccess.denied ||
                  AppTimeAccess.notDetermined => Icons.lock_clock_outlined,
                  AppTimeAccess.failed => Icons.error_outline_rounded,
                  _ => Icons.timer_outlined,
                },
                size: 34,
                color: p.accent,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center, style: title),
          if (hint != null) ...[
            const SizedBox(height: 8),
            Text(hint, style: body, textAlign: TextAlign.center),
          ],
          if (action != null) ...[
            const SizedBox(height: 18),
            JournalButton(
              key: const ValueKey('app-time-access'),
              text: action,
              onTap: () =>
                  _refresh(request: access == AppTimeAccess.notDetermined),
            ),
          ],
          const SizedBox(height: 12),
        ] else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );

    final manual = panel([
      Row(
        children: [
          Icon(Icons.play_circle_outline_rounded, color: p.gold, size: 26),
          const SizedBox(width: 10),
          Expanded(child: Text(s.workTimer, style: title)),
        ],
      ),
      const SizedBox(height: 10),
      Text(s.appTimeManual, style: body),
      const SizedBox(height: 16),
      TextButton.icon(
        key: const ValueKey('app-time-tasks'),
        onPressed: widget.onTasks,
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.arrow_forward_rounded, size: 20),
        label: Text(s.appTimeTasks, textAlign: TextAlign.center),
        style: TextButton.styleFrom(
          backgroundColor: p.softAccent,
          foregroundColor: p.text,
          minimumSize: const Size.fromHeight(48),
        ),
      ),
    ]);

    Widget layout(Widget summary, Widget? ranking, Widget? limits) {
      final overview = panel([canBrowse ? navigation : heading, summary]);
      final list = ranking == null ? null : JournalCard(child: ranking);
      Widget controls() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (limits != null) ...[
            JournalCard(child: limits),
            const SizedBox(height: 14),
          ],
          manual,
        ],
      );
      if (!wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            overview,
            if (limits != null) ...[
              const SizedBox(height: 14),
              JournalCard(child: limits),
            ],
            if (list != null) ...[const SizedBox(height: 14), list],
            const SizedBox(height: 14),
            manual,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: list == null ? 3 : 1,
            child: list == null
                ? overview
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      overview,
                      const SizedBox(height: 14),
                      controls(),
                    ],
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: list == null ? 2 : 1, child: list ?? controls()),
        ],
      );
    }

    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide ? 960 : 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(s.appTimeTitle, style: headerStyle),
                ),
              ),
              if (showReport)
                IconButton(
                  key: const ValueKey('app-time-refresh'),
                  tooltip: MaterialLocalizations.of(context)
                      .refreshIndicatorSemanticLabel,
                  onPressed: access == null ? null : _refresh,
                  color: p.accent,
                  icon: access == null
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (currentUsageSource != null) ...[
            JournalSegmentBar<_ReportScope>(
              selected: _scope,
              onSelect: (v) => setState(() => _scope = v),
              options: [
                (
                  id: 'app-time-local',
                  value: _ReportScope.local,
                  icon: ios ? Icons.phone_iphone_rounded : device.storageIcon,
                  label: switch (device) {
                    TargetPlatform.windows => '${device.location(s)} · Windows',
                    TargetPlatform.linux => '${device.location(s)} · Linux',
                    _ => ios ? s.settingsDevice : device.location(s),
                  },
                ),
                (
                  id: 'app-time-devices',
                  value: _ReportScope.devices,
                  icon: Icons.devices_rounded,
                  label: s.usageDevices,
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          JournalSegments(
            prefix: 'app-time',
            options: {
              UsagePeriod.day: s.day,
              UsagePeriod.week: s.week,
              UsagePeriod.month: s.month,
            },
            selected: _period,
            onChanged: (value) => _goTo(value, _anchor),
          ),
          const SizedBox(height: 14),
          if (_scope == _ReportScope.devices && currentUsageSource != null)
            UsageDevices(
              source: currentUsageSource!,
              sync: widget.sync,
              desktop: widget.desktopUsage,
              navigation: navigation,
              openDay: (date) => _goTo(UsagePeriod.day, date),
              from: from,
              to: to,
              today: widget.today,
              nativeReport: ios
                  ? (showReport ? nativeReport(devices: true) : screenTime())
                  : null,
            )
          else if (localReport)
            DeviceAppUsage(
              store: widget.store,
              sync: widget.sync,
              ruleRevision: widget.ruleRevision,
              desktopUsage: widget.desktopUsage,
              today: widget.today,
              from: from,
              to: to,
              current: _anchor == null,
              builder: layout,
            )
          else
            layout(
              screenTime(),
              null,
              // Rechecking Screen Time after a notification prompt must not
              // dispose the editor's owner while the save is pending.
              _reportRevision > 0
                  ? ScreenTimeLimits(
                      store: widget.store,
                      sync: widget.sync,
                      ruleRevision: widget.ruleRevision,
                      today: widget.today,
                      revision: access == null ? null : _reportRevision,
                    )
                  : null,
            ),
          if (_scope == _ReportScope.local) ...[
            if (widget.sync case final sync? when sync.enabled) ...[
              const SizedBox(height: 14),
              AppRulesPanel(sync: sync, store: widget.store),
            ] else if (widget.syncConfigured case final configured?) ...[
              const SizedBox(height: 14),
              panel([
                Row(
                  children: [
                    Icon(Icons.sync_disabled_rounded, size: 20, color: p.muted),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.appRules, style: title)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  configured ? s.appRulesOffline : s.authUnavailable,
                  style: body,
                ),
              ]),
            ],
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 18, color: p.mint),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.appTimePrivacy,
                  style: body.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 164 + MediaQuery.paddingOf(context).top,
          child: JournalLandscape(
            title: s.appTimeTitle,
            titleStyle: headerStyle,
          ),
        ),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              JournalTabs.contentInset(context),
            ),
            child: Center(child: content),
          ),
        ),
      ],
    );
  }
}
