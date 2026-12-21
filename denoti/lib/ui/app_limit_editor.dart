import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart' show requestAlertPermission, openAlertSettings;
import 'app_theme.dart';

Future<String> requestUsageAlertPermission() async {
  if (!DesktopUsage.supported) return requestAlertPermission();
  return await DesktopUsage.alertsAvailable() ? 'ok' : 'failed';
}

String limitPeriodLabel(Strings s, UsagePeriod? period) => switch (period) {
  UsagePeriod.day => s.appLimitDaily,
  UsagePeriod.week => s.appLimitWeekly,
  UsagePeriod.month => s.appLimitMonthly,
  null => s.appLimitCustom,
};

String limitRangeLabel(Strings s, DateTimeRange range) {
  final date = DateFormat.yMMMd(s.localeName);
  if (range.start == range.end) return date.format(range.start);
  final first = range.start.year == range.end.year
      ? DateFormat.MMMd(s.localeName)
      : date;
  return '${first.format(range.start)} – ${date.format(range.end)}';
}

String accessRestoredLabel(Strings s, DateTime end) => s.appLimitRestore(
  DateFormat.yMMMd(s.localeName).format(DateUtils.addDaysToDate(end, 1)),
);

Future<Map<String, Object>?> editUsageLimit(
  BuildContext context, {
  required String id,
  required DateTime today,
  required Widget label,
  UsageLimit? initial,
  bool screenTime = false,
}) => showDialog<Map<String, Object>>(
  context: context,
  builder: (_) => _LimitEditor(
    id: id,
    today: today,
    label: label,
    initial: initial,
    screenTime: screenTime,
  ),
);

class _LimitEditor extends StatefulWidget {
  const _LimitEditor({
    required this.id,
    required this.today,
    required this.label,
    required this.initial,
    required this.screenTime,
  });

  final String id;
  final DateTime today;
  final Widget label;
  final UsageLimit? initial;
  final bool screenTime;

  @override
  State<_LimitEditor> createState() => _LimitEditorState();
}

class _LimitEditorState extends State<_LimitEditor> {
  late int? _notifyBefore = widget.initial?.notifyBefore;
  late bool _restrictAccess = widget.initial?.restrictAccess ?? false;
  bool _asking = false;
  String? _permissionError;
  late UsagePeriod? _period = widget.initial == null
      ? UsagePeriod.day
      : widget.initial!.period;
  late DateTimeRange _custom =
      widget.initial?.custom ??
      DateTimeRange(
        start: widget.today,
        end: DateUtils.addDaysToDate(widget.today, 6),
      );
  late final _hours = TextEditingController(
    text: ((widget.initial?.minutes ?? 60) ~/ 60).toString(),
  );
  late final _minutes = TextEditingController(
    text: ((widget.initial?.minutes ?? 60) % 60).toString(),
  );

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _dates() async {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    final selected = await showDateRangePicker(
      context: context,
      initialDateRange: _custom,
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
      currentDate: widget.today,
      helpText: s.appLimitCustom,
      cancelText: s.cancel,
      saveText: s.done,
    );
    if (mounted && selected != null) setState(() => _custom = selected);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final h = int.tryParse(_hours.text) ?? 0;
    final m = int.tryParse(_minutes.text) ?? 0;
    final total = h * 60 + m;
    final max = maxLimitMinutes(_period, _custom);
    final valid = m < 60 && total > 0 && total <= max;
    final goal = widget.screenTime && max > 7 * Duration.minutesPerDay;
    final ended = _period == null && _custom.end.isBefore(widget.today);
    final canRestrict = widget.screenTime && !goal && !ended;
    final restrict = canRestrict && _restrictAccess;
    final lead = goal || ended || _notifyBefore == null
        ? null
        : _notifyBefore! < total
        ? _notifyBefore!
        : 0;

    final limit = UsageLimit(
      id: widget.id,
      period: _period,
      minutes: total,
      enabled: widget.initial?.enabled ?? true,
      custom: _period == null ? _custom : null,
      notifyBefore: lead,
      restrictAccess: restrict,
    );

    Future<void> save() async {
      if (!valid || _asking) return;
      if (limit.enabled && lead != null) {
        FocusScope.of(context).unfocus();
        setState(() => _asking = true);
        final status = await requestUsageAlertPermission();
        if (!mounted) return;
        if (status != 'ok') {
          setState(() {
            _asking = false;
            _permissionError = status;
          });
          return;
        }
      }
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.pop(context, limit.settings());
    }

    Widget option(
      String key,
      String text,
      bool selected,
      VoidCallback select,
    ) => ChoiceChip(
      key: ValueKey('app-limit-$key'),
      label: Text(text),
      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
      selected: selected,
      showCheckmark: false,
      selectedColor: p.softAccent,
      labelStyle: TextStyle(
        color: selected ? p.accent : p.text,
        fontWeight: FontWeight.w600,
      ),
      onSelected: _asking ? null : (_) => setState(select),
    );

    Widget field(bool hours) => Expanded(
      child: TextField(
        key: ValueKey(hours ? 'app-limit-hours' : 'app-limit-minutes'),
        controller: hours ? _hours : _minutes,
        keyboardType: TextInputType.number,
        textInputAction: hours ? TextInputAction.next : TextInputAction.done,
        onSubmitted: hours ? null : (_) => save(),
        onTap: () {
          final controller = hours ? _hours : _minutes;
          controller.selection = TextSelection(
            baseOffset: 0,
            extentOffset: controller.text.length,
          );
        },
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(hours ? 8 : 2),
        ],
        onChanged: (_) => setState(() {}),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: p.text,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          labelText: hours ? s.hours : s.minutes,
          hintText: '0',
          border: const OutlineInputBorder(),
        ),
      ),
    );
    return AlertDialog(
      scrollable: true,
      backgroundColor: p.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      title: Row(
        children: [
          Expanded(
            child: Text(
              goal ? s.appLimitGoal : s.appLimit,
              style: TextStyle(
                fontSize: 20,
                color: p.text,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (widget.initial != null)
            IconButton(
              key: const ValueKey('app-limit-remove'),
              tooltip: s.appLimitRemove,
              color: p.danger,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => Navigator.pop(context, <String, Object>{
                'id': widget.id,
                'remove': true,
              }),
            ),
        ],
      ),
      content: SizedBox(
        width: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.label,
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final period in [...UsagePeriod.values, null])
                  option(
                    'period-${period?.name ?? 'custom'}',
                    limitPeriodLabel(s, period),
                    period == _period,
                    () => _period = period,
                  ),
              ],
            ),
            if (_period == null)
              TextButton.icon(
                key: const ValueKey('app-limit-range'),
                icon: const Icon(Icons.date_range_rounded, size: 20),
                label: Text(limitRangeLabel(s, _custom)),
                onPressed: _dates,
              ),
            const SizedBox(height: 16),
            Row(
              children: [field(true), const SizedBox(width: 12), field(false)],
            ),
            if (!valid)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  m >= 60
                      ? '0–59 ${s.minutes}'
                      : total > max
                      ? '${s.appLimitMax} ${max ~/ 60} ${s.hours}'
                      : '1 ${s.minutes} – ${max ~/ 60} ${s.hours}',
                  style: TextStyle(color: p.danger),
                ),
              ),
            const SizedBox(height: 12),
            if (!goal && !ended) ...[
              SwitchListTile.adaptive(
                key: const ValueKey('app-limit-alerts'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  s.alerts,
                  style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
                ),
                value: lead != null,
                onChanged: _asking
                    ? null
                    : (value) => setState(() {
                        _notifyBefore = value ? 0 : null;
                        _permissionError = null;
                      }),
              ),
              if (lead != null) ...[
                Text(
                  total > UsageLimit.warningMinutes.first
                      ? s.appLimitNotifyHint
                      : s.appLimitAtEnd,
                  style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
                ),
                if (total > UsageLimit.warningMinutes.first) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: option(
                      'before-0',
                      s.appLimitAtEnd,
                      lead == 0,
                      () => _notifyBefore = 0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final before in UsageLimit.warningMinutes)
                        if (before < total)
                          option(
                            'before-$before',
                            '$before ${s.minutes}',
                            lead == before,
                            () => _notifyBefore = before,
                          ),
                    ],
                  ),
                ],
                if (_permissionError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _permissionError == 'denied'
                        ? s.alertDenied
                        : s.alertFailed,
                    style: TextStyle(color: p.danger),
                  ),
                  if (_permissionError == 'denied')
                    TextButton(
                      key: const ValueKey('app-limit-alert-settings'),
                      onPressed: openAlertSettings,
                      child: Text(s.settings),
                    ),
                ],
              ],
            ],
            if (canRestrict) ...[
              const Divider(height: 16),
              SwitchListTile.adaptive(
                key: const ValueKey('app-limit-restrict'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  s.appLimitRestrict,
                  style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
                ),
                value: restrict,
                onChanged: _asking
                    ? null
                    : (value) => setState(() => _restrictAccess = value),
              ),
              if (restrict) ...[
                Text(
                  s.appLimitRestrictHint,
                  style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
                ),
                const SizedBox(height: 4),
                Text(
                  accessRestoredLabel(s, limit.range(widget.today).end),
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (!canRestrict && lead != null) const SizedBox(height: 8),
            if (!restrict)
              Text(
                goal
                    ? s.appLimitGoalHint
                    : ended
                    ? s.appLimitEnded
                    : lead != null
                    ? defaultTargetPlatform == TargetPlatform.android
                          ? s.appTimeAndroidAlerts
                          : s.appLimitAlertsOnly
                    : s.appLimitHint,
                style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          key: const ValueKey('app-limit-save'),
          onPressed: valid && !_asking ? save : null,
          child: Text(s.save),
        ),
      ],
    );
  }
}
