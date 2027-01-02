import 'dart:async';

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../app_time/usage_summary.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard;
import 'device_app_usage.dart' show UsageDailyBars;
import 'work_timer.dart' show formatElapsed;

class UsageDevices extends StatefulWidget {
  const UsageDevices({
    super.key,
    required this.source,
    required this.sync,
    required this.desktop,
    required this.navigation,
    required this.openDay,
    required this.from,
    required this.to,
    required this.today,
    required this.nativeReport,
  });

  final UsageSource source;
  final JournalSync? sync;
  final DesktopUsage? desktop;
  final Widget navigation;
  final ValueChanged<DateTime> openDay;
  final DateTime from, to, today;
  final Widget? nativeReport;

  @override
  State<UsageDevices> createState() => _UsageDevicesState();
}

class _UsageDevicesState extends State<UsageDevices> {
  late final AppLifecycleListener _lifecycle;
  int _generation = 0;
  UsageSummary? _local;
  bool _loading = false;
  bool _failed = false;
  bool _enabled = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _refresh,
      onInactive: () {
        _refreshTimer?.cancel();
        _generation++;
      },
    );
    _refresh();
  }

  @override
  void didUpdateWidget(UsageDevices oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.from != oldWidget.from ||
        widget.to != oldWidget.to ||
        widget.today != oldWidget.today ||
        widget.sync != oldWidget.sync ||
        widget.source != oldWidget.source ||
        widget.desktop != oldWidget.desktop) {
      _local = null;
      _refresh();
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _refreshTimer?.cancel();
    if (widget.source.manual) return;
    final generation = ++_generation;
    final sync = widget.sync;
    final consent = sync?.screenConsent;
    final android = widget.source == UsageSource.android;
    setState(() {
      if (android) _local = null;
      _loading = true;
      _failed = false;
    });
    try {
      final report = await readUsageDays(
        widget.source,
        widget.from,
        widget.to,
        desktop: widget.desktop,
      );
      if (!mounted || generation != _generation) return;
      _enabled = report.enabled;
      _local = UsageSummary(
        widget.source,
        DateTime.now(),
        report.days,
        local: true,
      );
      if (sync != null && consent != null) {
        if (_enabled) {
          sync.updateTrackedTime(widget.source, report.days, consent: consent);
        } else if (android) {
          sync.clearTrackedTime(consent);
        }
      }
      if (_enabled &&
          widget.to.isAfter(widget.today) &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refreshTimer = Timer(const Duration(minutes: 1), _refresh);
      }
    } on Object {
      if (!mounted || generation != _generation) return;
      _failed = true;
    }
    if (mounted && generation == _generation) setState(() => _loading = false);
  }

  void _save(void Function() change) {
    try {
      change();
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).saveError)));
    }
  }

  Future<void> _enter(JournalSync sync) async {
    final token = sync.screenConsent;
    if (token == null) return;
    bool active() =>
        mounted && widget.sync == sync && sync.screenConsent == token;
    final first = widget.from;
    final end = DateUtils.addDaysToDate(widget.to, -1);
    final last = end.isAfter(widget.today) ? widget.today : end;
    final day = DateUtils.isSameDay(first, last)
        ? first
        : await showDatePicker(
            context: context,
            firstDate: first,
            lastDate: last,
            initialDate: last,
            currentDate: widget.today,
          );
    if (day == null || !mounted || !active()) return;
    final ms = sync.localScreenSummary?.days[usageDayNumber(day)];
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _PhoneTimeDialog(
        day: day,
        initial: ms == null ? null : Duration(milliseconds: ms).inMinutes,
      ),
    );
    if (value == null || !active()) return;
    _save(
      () =>
          sync.setPhoneTime(day, value < 0 ? null : value, today: widget.today),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sync = widget.sync;
    if (sync == null || !sync.enabled) return _content(null);
    return ValueListenableBuilder(
      valueListenable: sync.revision,
      builder: (_, _, _) => _content(sync.enabled ? sync : null),
    );
  }

  Widget _content(JournalSync? sync) {
    final p = context.palette;
    final s = Strings.of(context);
    final enabled = sync?.sharingScreenTime == true;
    final saved = sync?.screenSummaries ?? const <UsageSummary>[];
    final local = widget.source.manual
        ? saved.where((item) => item.local).firstOrNull
        : _local;
    final others = saved.where((row) => !row.local).toList();
    final sources = [?local, ...others];
    final body = TextStyle(color: p.muted, fontSize: 14, height: 1.45);
    final title = TextStyle(
      color: p.text,
      fontSize: 16,
      fontWeight: FontWeight.w800,
      height: 1.35,
    );
    int? used(UsageSummary row) => row.total(widget.from, widget.to);
    final totals = [for (final row in sources) ?used(row)];
    final sum = totals.fold<int>(0, (a, b) => a + b);
    final phone = sources
        .where((r) => r.source.phone)
        .fold<int>(0, (ms, r) => ms + (used(r) ?? 0));
    final date = DateFormat.yMMMd(s.localeName).add_Hm();
    final waiting = enabled && sync?.hasScreenTimePeers == false
        ? s.usageUpgrade
        : s.usageWaiting;
    String elapsed(int ms) => formatElapsed(Duration(milliseconds: ms));
    String missing(bool here) {
      if (!here) return s.usageNoSource;
      if (widget.source.manual) return s.appTimeEmpty;
      if (_failed) return s.appTimeError;
      if (!_enabled) return s.usageOff;
      return s.appTimeEmpty;
    }

    Widget group(bool mobile) {
      final side = sources
          .where((item) => item.source.phone == mobile)
          .toList();
      final here = widget.source.phone == mobile;
      final color = mobile ? p.mint : p.accent;
      final label = mobile ? s.usagePhone : s.usageComputer;
      final all = side.map(used).whereType<int>().toList();
      final ms = all.fold<int>(0, (a, b) => a + b);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                mobile ? Icons.phone_iphone_rounded : Icons.computer_rounded,
                color: color,
                size: 21,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(label, style: title)),
              if (all.isNotEmpty)
                Expanded(
                  child: FittedBox(
                    alignment: AlignmentDirectional.centerEnd,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      elapsed(ms),
                      key: ValueKey(
                        mobile ? 'usage-phone-total' : 'usage-computer-total',
                      ),
                      textDirection: TextDirection.ltr,
                      style: title.copyWith(fontSize: 20),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 7),
          if (side.isEmpty && !(here && _loading))
            Text(missing(here), style: body),
          for (final (index, row) in side.indexed)
            Builder(
              builder: (_) {
                final source = row.source;
                final n =
                    side
                        .take(index)
                        .where((other) => other.source == source)
                        .length +
                    1;
                final name = '${source.label}${n > 1 ? ' · $n' : ''}';
                final value = used(row);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          name,
                          if (row.local) s.usageDeviceLocal,
                          if (value != null)
                            source.manual
                                ? s.usageManualSource
                                : s.usageAutomatic,
                          if (side.length > 1 && value != null) elapsed(value),
                        ].join(' · '),
                        style: body.copyWith(
                          color: p.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        value == null
                            ? missing(row.local)
                            : '${s.usageUpdated} · ${date.format(row.updated)}',
                        style: body,
                      ),
                    ],
                  ),
                );
              },
            ),
          if (here && _loading && _local == null)
            const LinearProgressIndicator(),
          if (here && !_loading && _failed && all.isNotEmpty)
            Text(s.appTimeError, style: body),
          if (here && !_loading && _failed)
            TextButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(s.retry),
            ),
          if (here && widget.source.manual && enabled)
            TextButton.icon(
              key: const ValueKey('usage-enter'),
              onPressed: () => _enter(sync!),
              icon: const Icon(Icons.edit_outlined, size: 19),
              label: Text(s.usageManual),
            ),
        ],
      );
    }

    final multi = DateUtils.addDaysToDate(widget.from, 1).isBefore(widget.to);
    Widget daily() {
      final days = <DateTime, int>{}, phones = <DateTime, int>{};
      for (
        var day = widget.from;
        day.isBefore(widget.to);
        day = DateUtils.addDaysToDate(day, 1)
      ) {
        final key = usageDayNumber(day);
        days[day] = 0;
        phones[day] = 0;
        for (final row in sources) {
          final ms = row.days[key] ?? 0;
          days[day] = days[day]! + ms;
          if (row.source.phone) phones[day] = phones[day]! + ms;
        }
      }
      return UsageDailyBars(
        days: days,
        phoneDays: phones,
        color: p.accent,
        onSelect: widget.openDay,
      );
    }

    final report = JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.navigation,
          const SizedBox(height: 14),
          if (totals.isNotEmpty) ...[
            Text(s.usageSum, style: body, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  elapsed(sum),
                  key: const ValueKey('usage-sum'),
                  textDirection: TextDirection.ltr,
                  style: title.copyWith(fontSize: 34, height: 1.15),
                ),
              ),
            ),
            if (sum > 0) ...[
              const SizedBox(height: 16),
              if (multi)
                daily()
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      if (phone > 0)
                        Expanded(
                          flex: phone,
                          child: ColoredBox(
                            color: p.mint,
                            child: const SizedBox(height: 9),
                          ),
                        ),
                      if (phone > 0 && sum > phone) const SizedBox(width: 3),
                      if (sum > phone)
                        Expanded(
                          flex: sum - phone,
                          child: ColoredBox(
                            color: p.accent,
                            child: const SizedBox(height: 9),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 22),
          ],
          group(true),
          Divider(color: p.border, height: 28),
          group(false),
          if (totals.isNotEmpty) ...[
            const SizedBox(height: 16),
            if (multi) Text(s.usagePartial, style: body),
            Text(s.usageSumHint, style: body),
          ],
        ],
      ),
    );
    final sharing = JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sync != null) ...[
            SwitchListTile.adaptive(
              key: const ValueKey('usage-share'),
              value: enabled,
              contentPadding: EdgeInsets.zero,
              title: Text(s.usageShare, style: title),
              onChanged: (value) {
                _save(
                  () =>
                      sync.setScreenSharing(value, widget.source, widget.today),
                );
                if (value) _refresh();
              },
            ),
            Text(s.usageShareHint, style: body),
            if (others.isEmpty) ...[
              const SizedBox(height: 8),
              Text(waiting, style: body.copyWith(color: p.text)),
            ],
          ] else ...[
            Text(s.usageShare, style: title),
            const SizedBox(height: 8),
            Text(s.usageNotConnected, style: body),
          ],
          if (widget.source.manual) ...[
            const SizedBox(height: 12),
            Text(s.usageAppleHint, style: body),
          ],
        ],
      ),
    );
    final apple = widget.nativeReport;
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        sharing,
        if (apple != null) ...[
          const SizedBox(height: 14),
          JournalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Apple Screen Time', style: title),
                const SizedBox(height: 8),
                apple,
              ],
            ),
          ),
        ],
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 750
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [report, const SizedBox(height: 14), controls],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: report),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: controls),
              ],
            ),
    );
  }
}

class _PhoneTimeDialog extends StatefulWidget {
  const _PhoneTimeDialog({required this.day, required this.initial});
  final DateTime day;
  final int? initial;
  @override
  State<_PhoneTimeDialog> createState() => _PhoneTimeDialogState();
}

class _PhoneTimeDialogState extends State<_PhoneTimeDialog> {
  late final hours = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial! ~/ 60}',
  );
  late final minutes = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial! % 60}',
  );
  bool invalid = false;

  @override
  void dispose() {
    hours.dispose();
    minutes.dispose();
    super.dispose();
  }

  void save() {
    final h = int.tryParse(hours.text) ?? 0,
        m = int.tryParse(minutes.text) ?? 0;
    if ((hours.text.isEmpty && minutes.text.isEmpty) ||
        m >= 60 ||
        h * 60 + m > 1440) {
      setState(() => invalid = true);
      return;
    }
    Navigator.pop(context, h * 60 + m);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    Widget input(TextEditingController controller, String label, bool first) =>
        TextField(
          key: ValueKey(first ? 'usage-hours' : 'usage-minutes'),
          controller: controller,
          autofocus: first,
          textInputAction: first ? TextInputAction.next : TextInputAction.done,
          keyboardType: TextInputType.number,
          maxLength: 2,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: first ? null : (_) => save(),
          decoration: InputDecoration(
            labelText: label,
            hintText: '00',
            counterText: '',
          ),
        );
    return AlertDialog(
      scrollable: true,
      title: Text(s.usageManual),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat.yMMMMd(s.localeName).format(widget.day)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: input(hours, s.hours, true)),
              const SizedBox(width: 12),
              Expanded(child: input(minutes, s.minutes, false)),
            ],
          ),
          if (invalid)
            Text(
              s.usageInvalid,
              style: TextStyle(color: context.palette.danger),
            ),
        ],
      ),
      actions: [
        if (widget.initial != null)
          TextButton(
            key: const ValueKey('usage-clear'),
            onPressed: () => Navigator.pop(context, -1),
            child: Text(s.usageClear),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          key: const ValueKey('usage-save'),
          onPressed: save,
          child: Text(s.save),
        ),
      ],
    );
  }
}
