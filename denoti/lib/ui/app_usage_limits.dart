import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart' show openAlertSettings;
import 'app_limit_editor.dart';
import 'app_theme.dart';
import 'work_timer.dart' show formatElapsed;

const _screenTime = OptionalMethodChannel('app.denoti.journal/app-time-limits');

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
  required bool fromEditor,
}) async {
  try {
    final channel = ios ? _screenTime : AppTimeAccess.channel;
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
    final method = ios
        ? 'setUsageLimit'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'androidSetUsageLimit'
        : 'macSetUsageLimit';
    final saved = desktop != null
        ? desktop.setLimit(settings)
        : await channel
              .invokeMethod<bool>(method, {
                ...settings,
                if (lead is int) ...{
                  'alertTitle': s.appLimit,
                  'reachedText': s.appLimitReached,
                  if (lead > 0) 'warningText': s.appLimitWarning(lead),
                },
              })
              .timeout(
                Duration(
                  seconds:
                      ios || defaultTargetPlatform == TargetPlatform.android
                      ? 15
                      : 3,
                ),
                onTimeout: () => false,
              );
    if (saved == true) return true;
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
  }
  if (context.mounted) _error(context);
  return false;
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
  });

  final DateTime today;
  final Iterable<UsageLimit> limits;
  final bool busy;
  final ValueChanged<UsageLimit> onEdit;
  final ValueChanged<Map<String, Object>> onSave;
  final VoidCallback? onAdd;
  final Widget Function(String id)? appIcon;

  @override
  Widget build(BuildContext context) {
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
              onChanged: busy
                  ? null
                  : (value) => onSave(limit.settings(active: value)),
            ),
          ],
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
    required this.today,
    required this.revision,
  });
  final DateTime today;
  final int? revision;

  @override
  State<ScreenTimeLimits> createState() => _ScreenTimeLimitsState();
}

class _ScreenTimeLimitsState extends State<ScreenTimeLimits> {
  Map<String, UsageLimit> _limits = const {};
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ScreenTimeLimits oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_busy &&
        widget.revision != null &&
        (oldWidget.revision != widget.revision ||
            oldWidget.today != widget.today) &&
        _limits.values.any((limit) => limit.enabled && limit.restrictAccess)) {
      _load();
    }
  }

  Future<void> _load() async {
    _busy = true;
    try {
      final rows = await _screenTime
          .invokeListMethod<Object?>('usageLimits')
          .timeout(const Duration(seconds: 3));
      if (!mounted) return;
      _limits = UsageLimit.decode(rows);
      _failed = false;
    } on PlatformException {
      _failed = true;
    } on TimeoutException {
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([UsageLimit? initial]) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final id =
          initial?.id ??
          await _screenTime.invokeMethod<String>('selectLimitApp');
      if (id == null || !mounted) return;
      final settings = await editUsageLimit(
        context,
        id: id,
        today: widget.today,
        initial: _limits[id],
        label: _nativeView(context, id),
        screenTime: true,
      );
      if (settings != null && mounted) await _save(settings, fromEditor: true);
    } on PlatformException {
      if (mounted) _error(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(
    Map<String, Object> settings, {
    bool fromEditor = false,
  }) async {
    setState(() => _busy = true);
    final saved = await saveUsageLimit(
      context,
      settings,
      ios: true,
      fromEditor: fromEditor,
    );
    if (!mounted) return;
    if (saved) {
      await _load();
    } else {
      setState(() => _busy = false);
    }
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
      today: widget.today,
      limits: _limits.values,
      busy: _busy,
      onAdd: _edit,
      onEdit: _edit,
      onSave: _save,
    );
  }
}
