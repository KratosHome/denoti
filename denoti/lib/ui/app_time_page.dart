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

enum _Period {
  day,
  week,
  month;

  DateTime start(DateTime date) => switch (this) {
    day => DateUtils.dateOnly(date),
    week => DayGoal.monday(date),
    month => DateTime(date.year, date.month),
  };

  DateTime shift(DateTime first, int step) => switch (this) {
    day => DateTime(first.year, first.month, first.day + step),
    week => DateTime(first.year, first.month, first.day + 7 * step),
    month => DateTime(first.year, first.month + step),
  };
}

class AppTimePage extends StatefulWidget {
  const AppTimePage({super.key, required this.today, required this.onTasks});

  final DateTime today;
  final VoidCallback onTasks;

  @override
  State<AppTimePage> createState() => _AppTimePageState();
}

class _AppTimePageState extends State<AppTimePage> {
  _Period _period = _Period.day;
  DateTime? _anchor;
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

  void _goTo(_Period period, DateTime? date) {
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
      _Period.day when _anchor == null => '${s.today} · ${day.format(first)}',
      _Period.day => dated.format(first),
      _Period.week when _anchor != null && first.year != last.year =>
        '${dated.format(first)} – ${dated.format(last)}',
      _Period.week =>
        '${day.format(first)} – ${(_anchor == null ? day : dated).format(last)}',
      _Period.month => DateFormat.yMMMM(s.localeName).format(first),
    };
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

    final from = _period.start(_anchor ?? widget.today);
    final to = _period.shift(from, 1);
    final previous = _period.shift(from, -1);
    final canBrowse =
        defaultTargetPlatform == TargetPlatform.macOS ||
        access == AppTimeAccess.approved;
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
    Widget screenTime() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (access == AppTimeAccess.approved) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * .56).clamp(
              260.0,
              540.0,
            ),
            child: UiKitView(
              key: ValueKey((from, to, s.localeName, p.light, _reportRevision)),
              viewType: 'app.denoti.journal/app-usage-report',
              creationParamsCodec: const StandardMessageCodec(),
              creationParams: {
                'from': from.millisecondsSinceEpoch,
                'to': to.millisecondsSinceEpoch,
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

    Widget layout(Widget summary, Widget? ranking) {
      final overview = panel([canBrowse ? navigation : heading, summary]);
      final list = ranking == null ? null : JournalCard(child: ranking);
      if (!wide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            overview,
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
                    children: [overview, const SizedBox(height: 14), manual],
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: list == null ? 2 : 1, child: list ?? manual),
        ],
      );
    }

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
            onChanged: (value) => _goTo(value, _anchor),
          ),
          const SizedBox(height: 14),
          if (defaultTargetPlatform == TargetPlatform.macOS)
            MacAppUsage(
              from: from,
              to: to,
              current: _anchor == null,
              builder: layout,
            )
          else
            layout(screenTime(), null),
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
