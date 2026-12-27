import 'dart:async';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/alarm_schedule.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alarm_session.dart';
import 'app_theme.dart';
import 'protection.dart';

class AlarmWarning extends StatelessWidget {
  const AlarmWarning({super.key, required this.store});
  final JournalStore store;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AlarmState>(
    valueListenable: alarmsFor(store).state,
    builder: (context, state, _) {
      final s = Strings.of(context);
      final action = state.blocked && (state.needed || state.status == 'error');
      if (!state.fallback && !action) return const SizedBox.shrink();
      final text = action
          ? state.message(s)
          : Theme.of(context).platform == TargetPlatform.macOS
          ? s.alarmMacNotice
          : s.alarmFallback;
      final color = action ? context.palette.gold : context.palette.muted;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
        child: Material(
          color: action
              ? context.palette.gold.withValues(alpha: .12)
              : context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('alarm-permission'),
            onTap: action ? () => enableAlarms(context, store) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    action
                        ? Icons.notifications_off_outlined
                        : Icons.info_outline_rounded,
                    size: 20,
                    color: color,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(color: color, fontSize: 13, height: 1.4),
                    ),
                  ),
                  if (action) Icon(Icons.chevron_right_rounded, color: color),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Future<void> showAlarmPreview(
  BuildContext context,
  JournalStore store,
  AlarmItem item,
) async {
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _Signal(
        store: store,
        item: item,
        preview: true,
        fallback: alarmsFor(store).state.value.fallback,
        canSnooze: item.draft.snooze,
      ),
    ),
  );
}

/// Keep the navigator and any unsaved edits alive behind a live signal.
class AlarmHost extends StatefulWidget {
  const AlarmHost({super.key, required this.child, required this.store});
  final Widget child;
  final JournalStore? store;
  @override
  State<AlarmHost> createState() => _AlarmHostState();
}

class _AlarmHostState extends State<AlarmHost> with WidgetsBindingObserver {
  Timer? _recheck;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    alarmsChannel.setMethodCallHandler((call) async {
      final store = widget.store;
      if (!mounted || store == null) return;
      if (call.method == 'timeZoneChanged') {
        await alarmsFor(store).refresh(Strings.of(context));
      } else if (call.method == 'changed') {
        await alarmsFor(store).snapshot();
      }
    });
    _attach(widget.store);
  }

  void _attach(JournalStore? store) {
    if (store != null) {
      final session = alarmsFor(store);
      session.state.addListener(_watch);
      // A locked launch may not mount JournalShell to refresh alarms.
      unawaited(session.snapshot());
    }
    _watch();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final store = widget.store;
    if (state == AppLifecycleState.resumed && store != null) {
      unawaited(alarmsFor(store).snapshot());
    }
  }

  @override
  void didUpdateWidget(AlarmHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.store != oldWidget.store) {
      if (oldWidget.store != null) {
        alarmsFor(oldWidget.store!).state.removeListener(_watch);
      }
      _attach(widget.store);
    }
  }

  void _watch() {
    _recheck?.cancel();
    final store = widget.store;
    if (store == null) return;
    final session = alarmsFor(store);
    final previous = session.state.value;
    if (previous.ringing.isEmpty) return;
    _recheck = Timer(const Duration(seconds: 4), () async {
      await session.snapshot();
      // A failed read keeps the previous state and skips the listener.
      if (mounted && widget.store == store && session.state.value == previous) {
        _watch();
      }
    });
  }

  @override
  void dispose() {
    _recheck?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (widget.store != null) {
      alarmsFor(widget.store!).state.removeListener(_watch);
    }
    alarmsChannel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    if (store == null) return widget.child;
    return ValueListenableBuilder<AlarmState>(
      valueListenable: alarmsFor(store).state,
      child: widget.child,
      builder: (context, state, child) {
        final item = state.ringing.isEmpty
            ? null
            : store
                  .alarms()
                  .where(
                    (a) =>
                        store.shouldRingAlarm(a) &&
                        state.ringing.contains(a.id),
                  )
                  .firstOrNull;
        return Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              excluding: item != null,
              child: ExcludeFocus(excluding: item != null, child: child!),
            ),
            if (item != null)
              _Signal(
                key: ValueKey(item.id),
                store: store,
                item: item,
                preview: false,
                fallback: state.fallback,
                canSnooze:
                    item.draft.snooze &&
                    !state.snoozedRinging.contains(item.id),
              ),
          ],
        );
      },
    );
  }
}

class _Signal extends StatefulWidget {
  const _Signal({
    super.key,
    required this.store,
    required this.item,
    required this.preview,
    required this.fallback,
    required this.canSnooze,
  });
  final JournalStore store;
  final AlarmItem item;
  final bool preview, fallback, canSnooze;
  @override
  State<_Signal> createState() => _SignalState();
}

class _SignalState extends State<_Signal> {
  bool _busy = false, _failed = false, _deferred = false;
  late final DateTime _when;
  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _when = widget.preview ? nextAlarm(widget.item.draft, now) ?? now : now;
    if (widget.preview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(
            previewAlarmSound(
              context,
              alarmSound(widget.store, widget.item.draft),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    if (widget.preview) unawaited(stopAlarmPreview());
    super.dispose();
  }

  Future<void> _act(bool snooze) async {
    if (_busy) return;
    if (widget.preview) {
      if (!snooze) {
        Navigator.pop(context);
        return;
      }
      unawaited(stopAlarmPreview());
      setState(() => _deferred = true);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    final ok = await alarmsFor(widget.store)
        .control(snooze ? 'snooze' : 'stop', widget.item.id);
    if (mounted) {
      setState(() {
        _busy = false;
        _failed = !ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final protection = context
        .dependOnInheritedWidgetOfExactType<ProtectionScope>();
    final masked =
        protection?.notifier?.blocked ?? widget.store.requiresProtection;
    final moment = _deferred ? _when.add(const Duration(minutes: 10)) : _when;
    final time = TimeOfDay.fromDateTime(moment).format(context);
    final day = DateFormat.MMMMEEEEd(s.localeName).format(moment);
    final tag = _deferred
        ? s.alarmSnoozed
        : widget.fallback
        ? s.reminderLabel
        : s.alarm;
    final canDefer = widget.canSnooze && !_deferred;
    return Material(
      color: context.palette.background,
      child: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 720;
          final artHeight = (box.maxHeight * .535).clamp(160.0, 520.0);
          return Stack(
            fit: StackFit.expand,
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: wide ? 840 : double.infinity,
                  height: artHeight,
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          context.palette.background.withValues(alpha: .42),
                          context.palette.background.withValues(alpha: .72),
                          context.palette.background,
                        ],
                        stops: const [0, .52, 1],
                      ),
                    ),
                    child: Image.asset(
                      context.palette.cover,
                      fit: BoxFit.cover,
                      alignment: const Alignment(.73, -.17),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: CustomScrollView(
                      slivers: [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
                            child: Column(
                              children: [
                                const Spacer(flex: 5),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _deferred
                                          ? Icons.timer_outlined
                                          : Icons.notifications_none_rounded,
                                      color: context.palette.accent,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        widget.preview
                                            ? '${s.alarmPreview} · $tag'
                                            : tag,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: context.palette.accent,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    time,
                                    style: TextStyle(
                                      color: context.palette.text,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 76,
                                      height: 1.32,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (!masked) ...[
                                  Text(
                                    widget.item.draft.title,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: context.palette.text,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                ],
                                Text(
                                  day,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: context.palette.muted,
                                    fontSize: 16,
                                  ),
                                ),
                                const Spacer(flex: 3),
                                if (_failed)
                                  Text(
                                    s.alarmUnavailable,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: context.palette.danger,
                                    ),
                                  ),
                                const SizedBox(height: 16),
                                if (canDefer) ...[
                                  FilledButton.icon(
                                    key: const ValueKey('alarm-ring-snooze'),
                                    onPressed: _busy ? null : () => _act(true),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size.fromHeight(56),
                                      backgroundColor: context.palette.accent,
                                      foregroundColor: context.palette.onAccent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          context.palette.radius,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.timer_outlined),
                                    label: Text(
                                      s.alarmSnooze,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                FilledButton(
                                  key: const ValueKey('alarm-ring-stop'),
                                  onPressed: _busy ? null : () => _act(false),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(56),
                                    backgroundColor: context.palette.field,
                                    foregroundColor: context.palette.accent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        context.palette.radius,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    _deferred ? s.close : s.alarmStop,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
