import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'work_timer.dart' show formatElapsed;

typedef _Usage = ({String bundleID, String name, int ms});

class MacAppUsage extends StatefulWidget {
  const MacAppUsage({super.key, required this.from, required this.to});

  final DateTime from;
  final DateTime to;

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
    if (_enabled == true &&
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
    const digits = [FontFeature.tabularFigures()];
    return Column(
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
          if (enabled) ...[
            const SizedBox(height: 6),
            Text(s.appTimeWaiting, style: body),
          ],
        ],
        if (_apps.isNotEmpty) ...[
          const Divider(height: 28),
          Text(s.totalCount, style: body),
          Text(
            formatElapsed(Duration(milliseconds: total)),
            key: const ValueKey('app-time-total'),
            textDirection: TextDirection.ltr,
            textAlign: Directionality.of(context) == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.left,
            style: title.copyWith(
              color: p.accent,
              fontSize: 30,
              fontFeatures: digits,
            ),
          ),
          for (final (i, app) in _apps.indexed) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                _appIcon(app.bundleID, p),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    app.name,
                    overflow: TextOverflow.ellipsis,
                    style: title.copyWith(fontSize: 15),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  formatElapsed(Duration(milliseconds: app.ms)),
                  textDirection: TextDirection.ltr,
                  style: body.copyWith(
                    fontFeatures: digits,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: app.ms / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              backgroundColor: p.raised,
              color: [p.accent, p.mint, p.gold, p.blue, p.pink][i % 5],
            ),
          ],
        ],
      ],
    );
  }
}
