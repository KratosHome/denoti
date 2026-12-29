part of 'plans_page.dart';

String _taskDateTime(BuildContext context, DateTime day, [int? minutes]) {
  final locale = Strings.of(context).localeName;
  final date = day.year == JournalClock.now().year
      ? DateFormat.MMMMd(locale)
      : DateFormat.yMMMMd(locale);
  return '${date.format(day)} · ${_time(context, minutes ?? day.hour * 60 + day.minute)}';
}

class _AlertPreview {
  const _AlertPreview({
    required this.first,
    required this.next,
    required this.missed,
  });
  final DateTime? first, next;
  final bool missed;

  String warning(Strings s) =>
      first == null ? s.planAlertMissing : s.planAlertPast;

  String description(BuildContext context) {
    final s = Strings.of(context);
    final upcoming = next;
    final detail = upcoming == null
        ? s.planAlertNone
        : '${s.nextAlert} · ${_taskDateTime(context, upcoming)}';
    return missed ? '${warning(s)} $detail' : detail;
  }

  Widget info(BuildContext context) {
    final s = Strings.of(context);
    return _TaskInfo(
      icon: missed
          ? Icons.history_rounded
          : Icons.notifications_active_outlined,
      color: missed ? context.palette.gold : context.palette.mint,
      title: missed ? warning(s) : s.nextAlert,
      detail: switch ((missed, next, first)) {
        (true, final next?, _) =>
          '${s.nextAlert} · ${_taskDateTime(context, next)}',
        (_, final next?, _) => _taskDateTime(context, next),
        (true, null, final time?) =>
          '${_taskDateTime(context, time)}\n${s.planAlertNone}',
        _ => s.planAlertNone,
      },
    );
  }
}

Future<bool?> _confirmMissedAlert(BuildContext context, _AlertPreview preview) {
  final s = Strings.of(context);
  final next = preview.next;
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      backgroundColor: context.palette.surface,
      shape: context._shape,
      icon: Icon(Icons.history_rounded, color: context.palette.gold, size: 30),
      title: Text(preview.warning(s), style: context._title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (preview.first case final time?) ...[
            Text(
              _taskDateTime(context, time),
              textAlign: TextAlign.center,
              style: context._title.copyWith(
                color: context.palette.gold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            next == null ? s.planAlertSkip : s.planAlertLater,
            textAlign: TextAlign.center,
            style: context._meta.copyWith(fontSize: 15),
          ),
          if (next != null) ...[
            const SizedBox(height: 14),
            Text(
              '${s.nextAlert}\n${_taskDateTime(context, next)}',
              textAlign: TextAlign.center,
              style: context._title.copyWith(
                color: context.palette.mint,
                fontSize: 15,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('plan-notify-past-cancel'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(s.cancel),
        ),
        FilledButton(
          key: const ValueKey('plan-notify-past-save'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.save),
        ),
      ],
    ),
  );
}

class _TaskInfo extends StatelessWidget {
  const _TaskInfo({
    required this.icon,
    required this.title,
    required this.detail,
    this.color,
    this.onDismiss,
  });

  final IconData icon;
  final String title, detail;
  final Color? color;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.palette.accent;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          color.withValues(alpha: .075),
          context.palette.field,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .22)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          15,
          13,
          onDismiss == null ? 15 : 4,
          13,
        ),
        child: Row(
          children: [
            Icon(icon, size: 23, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context._title.copyWith(fontSize: 16)),
                  const SizedBox(height: 3),
                  Text(
                    detail,
                    style: context._meta.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            if (onDismiss != null)
              IconButton(
                tooltip: Strings.of(context).close,
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  size: 19,
                  color: context.palette.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

typedef _SavedTask = ({
  TaskAlertReceipt receipt,
  bool enabled,
  DateTime? expected,
});

class _TaskConfirmation extends StatelessWidget {
  const _TaskConfirmation({required this.saved, required this.onDismiss});
  final _SavedTask saved;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final scheduled = saved.receipt.scheduled;
    final sent = scheduled != null && saved.enabled;
    // AlertsWarning above the list provides the permission/settings action.
    final detail = switch (saved.receipt.status) {
      'error' => s.alertFailed,
      _ when !saved.enabled => s.alertOff,
      _ when saved.expected == null => s.planAlertNone,
      'ok' when scheduled != null =>
        '${s.planAlertScheduled}\n${_taskDateTime(context, scheduled)}',
      'ok' when saved.expected!.isAfter(JournalClock.now()) => s.planAlertFull,
      _ => s.planAlertNotSet,
    };
    final warned = saved.receipt.status == 'error' || (saved.enabled && !sent);
    return Semantics(
      key: const ValueKey('plan-save-result'),
      liveRegion: true,
      child: _TaskInfo(
        icon: warned
            ? Icons.notifications_off_outlined
            : Icons.check_circle_outline_rounded,
        color: warned ? context.palette.gold : context.palette.mint,
        title: s.planSaved,
        detail: detail,
        onDismiss: onDismiss,
      ),
    );
  }
}
