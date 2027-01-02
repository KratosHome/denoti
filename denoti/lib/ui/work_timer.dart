import 'dart:async';
import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../data/notification_schedule.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'alerts.dart';
import 'editor_frame.dart';
import 'native_services.dart';
import 'plans_page.dart' show showTaskTimeDialog;
import 'sound_settings.dart';
import 'timer_activity.dart';

extension _TimerStyles on BuildContext {
  TextStyle get _label =>
      TextStyle(color: palette.text, fontWeight: FontWeight.w700, fontSize: 16);
}

const _digits = TextStyle(
  fontFeatures: [FontFeature.tabularFigures()],
  fontWeight: FontWeight.w700,
);

String formatElapsed(Duration duration) {
  String pair(int part) => part.toString().padLeft(2, '0');
  return '${pair(duration.inHours)}:${pair(duration.inMinutes % 60)}:${pair(duration.inSeconds % 60)}';
}

({Color color, String label}) _status(
  AppPalette palette,
  Strings s,
  WorkTimer? timer,
  DateTime now,
) {
  if (timer == null) return (color: palette.accent, label: s.workTimer);
  if (timer.expiredAt(now)) {
    return (color: palette.gold, label: s.workTimerExpired);
  }
  if (!timer.runningAt(now)) {
    return (color: palette.muted, label: s.paused);
  }
  return (color: palette.mint, label: s.workTimerRunning);
}

typedef DailyTimerSummary = ({Duration total, String label, Widget? details});

class WorkTimerButton extends StatelessWidget {
  const WorkTimerButton({
    super.key,
    required this.store,
    required this.target,
    required this.title,
    this.areaId,
    this.initialWork,
    this.readOnly = false,
    this.summary,
  });

  final bool readOnly;
  final DailyTimerSummary? summary;
  final JournalStore store;
  final DayWorkSnapshot? initialWork;
  final WorkTarget target;
  final String title;
  final String? areaId;

  void _toggle(BuildContext context) {
    final now = JournalClock.now();
    try {
      // Read on tap as well, in case another tap arrived before the next frame.
      final timer = store.workTimer(target);
      if (timer != null && timer.runningAt(now)) {
        store.pauseWorkTimer(target, now: now);
        if (timer.notify && hasAppleServices) {
          unawaited(syncAlerts(context, store));
        }
      } else {
        store.startWorkTimer(
          target,
          now: now,
          sound:
              timer?.sound ??
              effectiveSound(store, 'task', areaId: areaId ?? target.areaId),
        );
      }
    } on Object catch (error) {
      final s = Strings.of(context);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              JournalStore.isStorageFull(error) ? s.mediaNoSpace : s.saveError,
            ),
          ),
        );
    }
  }

  void _settings(BuildContext context, WorkTimer? timer) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => _TimerSheet(
        store: store,
        target: target,
        title: title,
        areaId: areaId ?? target.areaId,
        initial: timer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _WorkClock(
    store: store,
    target: target,
    initialWork: initialWork,
    builder: (timer, now) {
      final s = Strings.of(context);
      final palette = context.palette;
      final status = _status(palette, s, timer, now);
      final running = timer?.runningAt(now) == true;
      final expired = timer?.expiredAt(now) == true;
      final tint = expired ? palette.gold : palette.accent;
      final action = running
          ? s.pauseReminder
          : timer == null
          ? s.start
          : s.resumeReminder;
      // A measured day and a stopwatch may describe the same activity.
      // Only the latter can be started, paused or reset.
      final daily = summary;
      final value = formatElapsed(timer?.elapsed(now) ?? Duration.zero);
      if (readOnly && daily == null) {
        if (timer == null) return const SizedBox.shrink();
        return Semantics(
          key: ValueKey('work-status-${target.key}'),
          label: '${s.workTimer} · $title · ${status.label}',
          value: value,
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(Icons.timer_outlined, color: status.color, size: 18),
                const SizedBox(width: 6),
                Text(
                  value,
                  textDirection: TextDirection.ltr,
                  style: _digits.copyWith(color: status.color, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      }
      final style = IconButton.styleFrom(
        minimumSize: Size.square(daily == null ? 44 : 48),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: tint,
      );
      final time = daily == null || running
          ? value
          : formatElapsed(daily.total);
      final label = daily == null
          ? null
          : running
          ? '${daily.label} · ${formatElapsed(daily.total)}'
          : daily.label;
      final digits = FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          time,
          textDirection: TextDirection.ltr,
          style: _digits.copyWith(
            color: running || expired
                ? tint
                : daily == null
                ? palette.muted
                : palette.text,
            fontSize: daily == null ? 14 : 20,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      final display = Semantics(
        key: ValueKey('work-status-${target.key}'),
        label: label == null
            ? status.label
            : '${running ? status.label : s.healthFrom} · $label',
        value: time,
        excludeSemantics: true,
        child: label == null
            ? SizedBox(width: 68, child: digits)
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 2,
                  children: [
                    digits,
                    Text(
                      label,
                      style: TextStyle(
                        color: palette.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
      );
      final controls = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (readOnly)
            SizedBox.square(
              dimension: 48,
              child: Icon(Icons.timer_outlined, size: 20, color: tint),
            )
          else
            IconButton(
              key: ValueKey('work-toggle-${target.key}'),
              tooltip: '$action · ${s.workTimer} · $title',
              style: style,
              onPressed: () => _toggle(context),
              icon: Icon(
                running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 22,
              ),
            ),
          Flexible(
            fit: daily == null ? FlexFit.loose : FlexFit.tight,
            child: display,
          ),
          if (readOnly)
            const SizedBox(width: 12)
          else
            IconButton(
              key: ValueKey('work-timer-${target.key}'),
              tooltip: '${s.workTimer} · ${s.workEndTime} · $title',
              style: style,
              onPressed: () => _settings(context, timer),
              icon: Icon(
                timer?.notify == true && running
                    ? Icons.notifications_active_outlined
                    : Icons.more_horiz_rounded,
                size: 20,
              ),
            ),
        ],
      );
      return Semantics(
        container: true,
        explicitChildNodes: true,
        child: Material(
          key: daily == null ? null : ValueKey('area-$areaId-health-summary'),
          color: running ? palette.softAccent : palette.raised,
          borderRadius: BorderRadius.circular(math.min(palette.radius, 16.0)),
          child: daily?.details == null
              ? controls
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    controls,
                    Divider(
                      height: 1,
                      indent: 14,
                      endIndent: 14,
                      color: palette.border,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                      child: daily!.details,
                    ),
                  ],
                ),
        ),
      );
    },
  );
}

// Only a store write changes the snapshot. Redraws use wall time, so a
// suspended app catches up without reading SQLite on every tick.
class _WorkClock extends StatefulWidget {
  const _WorkClock({
    required this.store,
    required this.target,
    required this.builder,
    this.initialWork,
  });
  final JournalStore store;
  final DayWorkSnapshot? initialWork;
  final WorkTarget target;
  final Widget Function(WorkTimer?, DateTime) builder;

  @override
  State<_WorkClock> createState() => _WorkClockState();
}

class _WorkClockState extends State<_WorkClock> {
  WorkTimer? _timer;
  Timer? _tick;
  AppLifecycleListener? _lifecycle;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    widget.store.workRevision.addListener(_reload);
    _read(widget.initialWork);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible != _visible) {
      _visible = visible;
      _schedule();
    }
  }

  @override
  void didUpdateWidget(_WorkClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.workRevision.removeListener(_reload);
      widget.store.workRevision.addListener(_reload);
    }
    if (oldWidget.store != widget.store || oldWidget.target != widget.target) {
      _read();
    }
  }

  void _reload() => setState(_read);

  void _read([DayWorkSnapshot? initial]) {
    _timer = initial != null && initial.matches(widget.store, widget.target.day)
        ? initial.timer(widget.target)
        : widget.store.workTimer(widget.target);
    _schedule();
  }

  void _refresh() => setState(_schedule);

  void _schedule() {
    _tick?.cancel();
    final now = JournalClock.now();
    final timer = _timer;
    if (!_visible || timer == null || !timer.runningAt(now)) {
      _lifecycle?.dispose();
      _lifecycle = null;
      return;
    }
    _lifecycle ??= AppLifecycleListener(
      onHide: () => _tick?.cancel(),
      onShow: _refresh,
      onResume: _refresh,
    );
    final left = timer.endsAt?.difference(now);
    const second = Duration(seconds: 1);
    if (left == null || left > second) {
      _tick = Timer(second, _refresh);
    } else {
      _tick = Timer(left, _refresh);
    }
  }

  @override
  void dispose() {
    widget.store.workRevision.removeListener(_reload);
    _tick?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(_timer, JournalClock.now());
}

enum _Action { start, pause, reset }

class _TimerSheet extends StatefulWidget {
  const _TimerSheet({
    required this.store,
    required this.target,
    required this.title,
    required this.areaId,
    required this.initial,
  });
  final JournalStore store;
  final WorkTarget target;
  final String title;
  final String? areaId;
  final WorkTimer? initial;

  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  late DateTime? _end = widget.initial?.endsAt;
  late bool _notify =
      hasAppleServices &&
      (widget.initial?.endsAt == null
          ? timerActivityFor(widget.store).available &&
                alertsFor(widget.store).timerNotifications
          : widget.initial!.notify);
  late String _sound =
      widget.initial?.sound ??
      effectiveSound(widget.store, 'task', areaId: widget.areaId);
  bool _busy = false;
  String? _error;

  // An elapsed timer can be resumed without reusing its old deadline.
  DateTime? _deadline(DateTime now) =>
      _end == widget.initial?.endsAt && _end?.isAfter(now) == false
      ? null
      : _end;

  Future<void> _chooseEnd() async {
    final s = Strings.of(context);
    final now = JournalClock.now();
    final initial = _deadline(now) ?? now.add(const Duration(minutes: 30));
    final choice = await showTaskTimeDialog(
      context,
      TimeOfDay.fromDateTime(initial),
      title: s.workEndTime,
    );
    if (!mounted || choice == null) return;
    final selected = JournalClock.now();
    final minutes = choice.hour * 60 + choice.minute;
    final today = DateUtils.dateOnly(selected);
    var end = localScheduleTime(today, minutes);
    if (minutes <= selected.hour * 60 + selected.minute ||
        (end != null && !end.isAfter(selected))) {
      end = localScheduleTime(DateUtils.addDaysToDate(today, 1), minutes);
    }
    setState(() {
      _error = end == null ? s.planAlertMissing : null;
      if (end != null) _end = end;
    });
  }

  Future<void> _chooseSound() async {
    final choice = await chooseSound(
      context,
      widget.store,
      group: 'task',
      groupDefault: true,
      areaId: widget.areaId,
      selected: _sound,
    );
    if (mounted && choice != null) setState(() => _sound = choice);
  }

  Future<void> _reset() async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(s.workTimerReset),
        content: Text(s.workTimerResetHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('work-reset-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.workTimerReset),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await _apply(_Action.reset);
  }

  Future<void> _apply(_Action action) async {
    if (_busy) return;
    final s = Strings.of(context);
    final store = widget.store;
    final target = widget.target;
    final now = JournalClock.now();
    final end = action == _Action.start ? _deadline(now) : null;
    if (end != null && !end.isAfter(now)) {
      setState(() => _error = s.planAlertPast);
      return;
    }
    final notify =
        end != null &&
        _notify &&
        hasAppleServices &&
        alertsFor(store).timerNotifications;
    try {
      switch (action) {
        case _Action.start:
          store.startWorkTimer(
            target,
            now: now,
            endsAt: end,
            notify: notify,
            sound: _sound,
          );
        case _Action.pause:
          store.pauseWorkTimer(target, now: now);
        case _Action.reset:
          store.resetWorkTimer(target);
      }
    } on Object catch (error) {
      setState(
        () => _error = JournalStore.isStorageFull(error)
            ? s.mediaNoSpace
            : s.saveError,
      );
      return;
    }
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    if (!hasAppleServices) return;
    final session = alertsFor(store);
    String? warning;
    if (notify) {
      final result = await session.syncWorkTimer(target, ask: true);
      warning = switch (result.status) {
        'ok' when result.scheduled != null => null,
        'ok' when end.isAfter(JournalClock.now()) => s.planAlertFull,
        'denied' => s.alertDenied,
        'error' => s.alertFailed,
        _ => s.planAlertNotSet,
      };
    } else if (widget.initial?.notify == true) {
      await session.refresh();
      if (session.state.value.status == 'error') warning = s.alertFailed;
    }
    if (warning != null && messenger.mounted) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(warning)));
    }
  }

  @override
  Widget build(BuildContext context) =>
      _WorkClock(store: widget.store, target: widget.target, builder: _content);

  Widget _content(WorkTimer? timer, DateTime now) {
    final s = Strings.of(context);
    final status = _status(context.palette, s, timer, now);
    final end = _deadline(now);
    final running = timer?.runningAt(now) == true;
    final changed =
        end != timer?.endsAt ||
        end != null && (_notify != timer?.notify || _sound != timer?.sound);
    final (key, label, icon, action) = switch ((running, changed)) {
      (true, true) => ('work-save', s.save, Icons.check_rounded, _Action.start),
      (true, false) => (
        'work-pause',
        s.pauseReminder,
        Icons.pause_rounded,
        _Action.pause,
      ),
      (false, _) => (
        'work-start',
        timer == null ? s.start : s.resumeReminder,
        Icons.play_arrow_rounded,
        _Action.start,
      ),
    };
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        child: EditorFrame(
          shrinkWrap: true,
          actionPadding: const EdgeInsets.only(top: 14),
          action: Row(
            children: [
              if (timer != null) ...[
                IconButton(
                  key: const ValueKey('work-reset'),
                  tooltip: s.workTimerReset,
                  onPressed: _busy ? null : _reset,
                  icon: Icon(
                    Icons.restart_alt_rounded,
                    color: context.palette.muted,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: FilledButton.icon(
                  key: ValueKey(key),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    backgroundColor: context.palette.accent,
                    foregroundColor: context.palette.onAccent,
                    textStyle: context._label.copyWith(fontFamily: 'Manrope'),
                  ),
                  onPressed: _busy ? null : () => _apply(action),
                  icon: Icon(icon),
                  label: Text(label, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.workTimer,
                      style: context._label.copyWith(fontSize: 22),
                    ),
                  ),
                  IconButton(
                    tooltip: s.close,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: context.palette.muted,
                    ),
                  ),
                ],
              ),
              Text(
                widget.title,
                style: context._label.copyWith(
                  color: context.palette.muted,
                  fontSize: 15,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 18),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatElapsed(timer?.elapsed(now) ?? Duration.zero),
                    textDirection: TextDirection.ltr,
                    style: _digits.copyWith(fontSize: 48, color: status.color),
                  ),
                ),
              ),
              if (timer != null)
                Text(
                  status.label,
                  textAlign: TextAlign.center,
                  style: context._label.copyWith(
                    fontSize: 14,
                    color: status.color,
                  ),
                ),
              const SizedBox(height: 20),
              Material(
                color: context.palette.surface,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: context.palette.border),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('work-end-toggle'),
                      value: end != null,
                      title: Text(s.workEndTime, style: context._label),
                      onChanged: (value) {
                        if (value) {
                          _chooseEnd();
                        } else {
                          setState(() {
                            _end = null;
                            _error = null;
                          });
                        }
                      },
                    ),
                    if (end != null) ...[
                      Divider(height: 1, color: context.palette.border),
                      ListTile(
                        key: const ValueKey('work-end'),
                        leading: Icon(
                          Icons.schedule_rounded,
                          color: context.palette.accent,
                        ),
                        title: Text(
                          '${DateFormat.MMMEd(s.localeName).format(end)} · ${TimeOfDay.fromDateTime(end).format(context)}',
                          style: context._label.copyWith(
                            color: context.palette.accent,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: context.palette.muted,
                        ),
                        onTap: _chooseEnd,
                      ),
                      if (hasAppleServices) ...[
                        Divider(height: 1, color: context.palette.border),
                        SwitchListTile(
                          key: const ValueKey('work-notify'),
                          title: Text(s.workTimerAlert, style: context._label),
                          value:
                              _notify &&
                              alertsFor(widget.store).timerNotifications,
                          onChanged: alertsFor(widget.store).timerNotifications
                              ? (value) => setState(() => _notify = value)
                              : null,
                        ),
                        if (_notify &&
                            alertsFor(widget.store).timerNotifications)
                          ListTile(
                            key: const ValueKey('work-sound'),
                            leading: Icon(
                              Icons.volume_up_outlined,
                              color: context.palette.accent,
                            ),
                            title: Text(s.alertSound, style: context._label),
                            subtitle: Text(
                              soundLabel(s, widget.store, _sound),
                              style: context._label.copyWith(
                                color: context.palette.accent,
                                fontSize: 14,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: context.palette.muted,
                            ),
                            onTap: _chooseSound,
                          ),
                      ],
                    ],
                  ],
                ),
              ),
              if (_error case final error?)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      error,
                      style: TextStyle(color: context.palette.gold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
