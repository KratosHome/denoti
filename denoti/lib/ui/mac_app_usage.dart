import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'work_timer.dart' show formatElapsed;

part 'app_usage_charts.dart';

typedef _Usage = ({
  String bundleID,
  String name,
  int ms,
  Map<String, int> days,
});

String _elapsed(int ms) => formatElapsed(Duration(milliseconds: ms));
String _dayKey(DateTime day) =>
    (day.year * 10000 + day.month * 100 + day.day).toString().padLeft(8, '0');

class MacAppUsage extends StatefulWidget {
  const MacAppUsage({
    super.key,
    required this.from,
    required this.to,
    required this.builder,
    this.current = true,
  });

  final DateTime from;
  final DateTime to;
  final bool current;
  final Widget Function(Widget summary, Widget? ranking) builder;

  @override
  State<MacAppUsage> createState() => _MacAppUsageState();
}

class _MacAppUsageState extends State<MacAppUsage> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  int _revision = 0;
  bool? _enabled;
  bool _failed = false;
  bool _changing = false;
  List<_Usage> _apps = const [];
  DateTime? _day;
  String? _expanded;
  final _icons = <String, Future<Uint8List?>>{};

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _load,
      onInactive: () => _timer?.cancel(),
    );
    _load();
  }

  @override
  void didUpdateWidget(MacAppUsage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.from != oldWidget.from || widget.to != oldWidget.to) {
      _apps = const [];
      _day = null;
      _expanded = null;
      _load();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load({bool? enabled}) async {
    _timer?.cancel();
    final revision = ++_revision;
    if (enabled != null) setState(() => _changing = true);
    try {
      final report = await AppTimeAccess.channel
          .invokeMapMethod<String, dynamic>('macUsage', {
            'from': widget.from.millisecondsSinceEpoch,
            'to': widget.to.millisecondsSinceEpoch,
            'enabled': ?enabled,
          })
          .timeout(const Duration(seconds: 3));
      if (!mounted || revision != _revision) return;
      if (report case {'enabled': bool tracking, 'apps': List rows}) {
        _enabled = tracking;
        _failed = report['failed'] == true;
        _apps = [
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
    if (widget.current &&
        _enabled == true &&
        !_failed &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _timer = Timer(const Duration(seconds: 5), _load);
    }
  }

  Widget _appIcon(String id, AppTheme theme) {
    final fallback = Icon(Icons.apps_rounded, color: theme.muted);
    return SizedBox.square(
      dimension: 30,
      child: id.isEmpty
          ? fallback
          : FutureBuilder<Uint8List?>(
              key: ValueKey(id),
              future: _icons.putIfAbsent(
                id,
                () => AppTimeAccess.channel.invokeMethod<Uint8List>(
                  'macAppIcon',
                  id,
                ),
              ),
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
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (enabled == null && !_failed)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (enabled != null) ...[
          SwitchListTile.adaptive(
            key: const ValueKey('app-time-tracking'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.appTimeTracking, style: title),
            subtitle: Text(
              enabled ? s.settingsOn : s.settingsOff,
              style: body.copyWith(color: enabled ? p.mint : p.muted),
            ),
            value: enabled,
            onChanged: _changing ? null : (value) => _load(enabled: value),
          ),
          if (!enabled) Text(s.appTimeTrackingHint, style: body),
        ],
        if (_failed) ...[
          Text(s.appTimeError, style: body.copyWith(color: p.danger)),
          TextButton(onPressed: _load, child: Text(s.retry)),
        ] else if (_apps.isEmpty && enabled != null) ...[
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
            _DailyBars(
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
                  painter: _ShareRing([
                    for (final app in _apps) app.ms / total,
                  ], colors),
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
    if (rows.isEmpty || _failed) return widget.builder(summary, null);
    final percent = NumberFormat.percentPattern(s.localeName)
      ..maximumFractionDigits = 1;
    final ranking = LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(320);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${s.apps} · ${NumberFormat.decimalPattern(s.localeName).format(rows.length)}',
              style: title,
            ),
            const SizedBox(height: 6),
            for (final (i, app) in rows.indexed)
              _row(
                context,
                app,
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
    return widget.builder(summary, ranking);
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
          (bundleID: app.bundleID, name: app.name, ms: ms, days: app.days),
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

  Widget _row(
    BuildContext context,
    _Usage app,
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
    final name = Text(
      app.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: time.copyWith(fontSize: 15),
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
            child: _DailyBars(
              key: ValueKey('app-time-details-${app.bundleID}'),
              days: _daily([app]),
              color: color,
            ),
          ),
      ],
    );
  }
}
