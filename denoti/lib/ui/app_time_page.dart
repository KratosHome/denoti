import 'package:flutter/foundation.dart' show Factory, defaultTargetPlatform;
import 'package:flutter/gestures.dart' show VerticalDragGestureRecognizer;
import 'package:flutter/services.dart' show StandardMessageCodec;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/app_time_access.dart';
import '../data/journal_store.dart' show DayGoal;
import '../day_page.dart' show JournalLandscape;
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard;
import 'mac_app_usage.dart';
import 'segments.dart';
import 'storage_page.dart' show JournalButton, StorageDevice;

enum _Period { day, week, month }

class AppTimePage extends StatefulWidget {
  const AppTimePage({super.key, required this.today, required this.onTasks});

  final DateTime today;
  final VoidCallback onTasks;

  @override
  State<AppTimePage> createState() => _AppTimePageState();
}

class _AppTimePageState extends State<AppTimePage> {
  _Period _period = _Period.day;
  AppTimeAccess? _access = AppTimeAccess.unavailable;
  AppLifecycleListener? _lifecycle;
  int _reportRevision = 0;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      _lifecycle = AppLifecycleListener(onResume: _refresh);
      _refresh();
    }
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool request = false}) async {
    if (_access == null) return;
    setState(() => _access = null);
    final access = await (request
        ? AppTimeAccess.request()
        : AppTimeAccess.status());
    if (!mounted) return;
    setState(() {
      _access = access;
      if (access == AppTimeAccess.approved) _reportRevision++;
    });
  }

  ({DateTime from, DateTime to, String label}) _range(Strings s) {
    final day = widget.today;
    final date = DateFormat.MMMMd(s.localeName);
    switch (_period) {
      case _Period.day:
        return (
          from: DateUtils.dateOnly(day),
          to: DateTime(day.year, day.month, day.day + 1),
          label: '${s.today} · ${date.format(day)}',
        );
      case _Period.week:
        final start = DayGoal.monday(day);
        final end = DateTime(start.year, start.month, start.day + 6);
        return (
          from: start,
          to: DateTime(start.year, start.month, start.day + 7),
          label: '${date.format(start)} – ${date.format(end)}',
        );
      case _Period.month:
        return (
          from: DateTime(day.year, day.month),
          to: DateTime(day.year, day.month + 1),
          label: DateFormat.yMMMM(s.localeName).format(day),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final device = Theme.of(context).platform;
    final ios = defaultTargetPlatform == TargetPlatform.iOS;
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final title = TextStyle(
      color: p.text,
      fontSize: 19,
      height: 1.3,
      fontWeight: FontWeight.w800,
    );
    final body = TextStyle(color: p.muted, fontSize: 15, height: 1.45);
    final access = _access;
    final offer = access == AppTimeAccess.notDetermined;
    final details = switch (access) {
      AppTimeAccess.unavailable || AppTimeAccess.failed => s.appTimeUnavailable,
      AppTimeAccess.denied => s.appTimeDenied,
      AppTimeAccess.notDetermined => s.appTimeConsent,
      _ => null,
    };

    Widget panel(List<Widget> children) => JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    final range = _range(s);
    final overview = panel([
      Text(range.label, style: body.copyWith(fontWeight: FontWeight.w700)),
      if (defaultTargetPlatform == TargetPlatform.macOS)
        MacAppUsage(from: range.from, to: range.to)
      else if (access == AppTimeAccess.approved) ...[
        const SizedBox(height: 12),
        SizedBox(
          height: (MediaQuery.sizeOf(context).height * .46).clamp(240.0, 440.0),
          child: UiKitView(
            key: ValueKey((
              range.from,
              range.to,
              s.localeName,
              p.light,
              _reportRevision,
            )),
            viewType: 'app.denoti.journal/app-usage-report',
            creationParamsCodec: const StandardMessageCodec(),
            creationParams: {
              'from': range.from.millisecondsSinceEpoch,
              'to': range.to.millisecondsSinceEpoch,
              'locale': s.localeName,
              'dark': !p.light,
            },
            gestureRecognizers: {
              Factory<VerticalDragGestureRecognizer>(
                VerticalDragGestureRecognizer.new,
              ),
            },
          ),
        ),
      ] else ...[
        const SizedBox(height: 22),
        if (access == null)
          const Center(child: CircularProgressIndicator())
        else ...[
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: p.softAccent,
              child: Icon(
                offer ? Icons.lock_clock_outlined : Icons.timer_outlined,
                size: 34,
                color: p.accent,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            offer ? s.appTimePermission : s.appTimeEmpty,
            textAlign: TextAlign.center,
            style: title,
          ),
          if (details != null) ...[
            const SizedBox(height: 8),
            Text(details, style: body, textAlign: TextAlign.center),
          ],
          if (offer ||
              access == AppTimeAccess.denied ||
              access == AppTimeAccess.failed) ...[
            const SizedBox(height: 18),
            JournalButton(
              key: const ValueKey('app-time-access'),
              text: offer ? s.appTimeAllow : s.retry,
              onTap: () => _refresh(request: offer),
            ),
          ],
        ],
        const SizedBox(height: 12),
      ],
    ]);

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

    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: wide ? 960 : 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              s.appTimeTitle,
              style: title.copyWith(fontSize: wide ? 32 : 26),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                ios ? Icons.devices_rounded : device.storageIcon,
                color: p.accent,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  ios ? s.settingsDevice : device.location(s),
                  style: body.copyWith(
                    color: p.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          JournalSegments(
            prefix: 'app-time',
            options: {
              _Period.day: s.day,
              _Period.week: s.week,
              _Period.month: s.month,
            },
            selected: _period,
            onChanged: (value) => setState(() => _period = value),
          ),
          const SizedBox(height: 14),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: overview),
                const SizedBox(width: 16),
                Expanded(flex: 2, child: manual),
              ],
            )
          else ...[
            overview,
            const SizedBox(height: 14),
            manual,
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
          child: const JournalLandscape(),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            child: Center(child: content),
          ),
        ),
      ],
    );
  }
}
