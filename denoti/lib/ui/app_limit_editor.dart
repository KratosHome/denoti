import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart'
    show FilteringTextInputFormatter, LengthLimitingTextInputFormatter;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../app_time/desktop_usage.dart';
import '../app_time/usage_limit.dart';
import '../data/journal_store.dart' show AppRule, AppRuleSync, JournalSync;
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
  JournalSync? sync,
  bool screenTime = false,
}) => showDialog<Map<String, Object>>(
  context: context,
  builder: (_) => _LimitEditor(
    id: id,
    today: today,
    label: label,
    initial: initial,
    sync: sync,
    screenTime: screenTime,
  ),
);

class _LimitEditor extends StatefulWidget {
  const _LimitEditor({
    required this.id,
    required this.today,
    required this.label,
    required this.initial,
    required this.sync,
    required this.screenTime,
  });

  final String id;
  final DateTime today;
  final Widget label;
  final UsageLimit? initial;
  final JournalSync? sync;
  final bool screenTime;

  @override
  State<_LimitEditor> createState() => _LimitEditorState();
}

class _LimitEditorState extends State<_LimitEditor> {
  int? _notifyBefore;
  late bool _restrictAccess = widget.initial?.restrictAccess ?? false;
  bool _asking = false;
  String? _permissionError;
  UsagePeriod? _period;
  late DateTimeRange _custom;
  final _hours = TextEditingController();
  final _minutes = TextEditingController();
  final _name = TextEditingController();
  final _rules = <String, AppRule>{};
  late final JournalSync? _sync = widget.sync?.enabled == true
      ? widget.sync
      : null;
  AppRule? _bound;
  String _ruleId = '';
  bool _pending = false;
  bool _stale = false;

  @override
  void initState() {
    super.initState();
    _fill(widget.initial);
    final sync = _sync;
    if (sync == null) return;
    // Keep the selected revision stable while the user edits the form.
    for (final rule in sync.appRules) {
      if (!rule.conflicted && !rule.unavailableLink) _rules[rule.id] = rule;
    }
    _bound = sync.boundAppRule(widget.id);
    if (_bound != null) {
      _ruleId = _bound!.id;
      _pending = sync.appRulePending(widget.id);
      if (_pending) _selectRule(_ruleId);
    }
  }

  void _fill(UsageLimit? limit) {
    _period = limit == null ? UsagePeriod.day : limit.period;
    _custom =
        limit?.custom ??
        DateTimeRange(
          start: widget.today,
          end: DateUtils.addDaysToDate(widget.today, 6),
        );
    _hours.text = ((limit?.minutes ?? 60) ~/ 60).toString();
    _minutes.text = ((limit?.minutes ?? 60) % 60).toString();
    _notifyBefore = limit?.notifyBefore;
    _permissionError = null;
  }

  void _selectRule(String id) {
    final rule = _rules[id];
    if (rule != null) {
      _fill(
        UsageLimit.decode([
          {...rule.settings, 'id': widget.id},
        ])[widget.id],
      );
    } else if (id.isEmpty && _ruleId.isNotEmpty) {
      _fill(widget.initial);
    }
    _ruleId = id;
  }

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    _name.dispose();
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
    final durationValid = m < 60 && total > 0 && total <= max;
    final sync = _sync;
    final stale = _stale || sync != null && !sync.enabled;
    final rule = _rules[_ruleId];
    final creating = _ruleId == 'new';
    final name = _name.text.trim();
    final validName =
        name.isNotEmpty &&
        name.length <= 512 &&
        name.characters.length <= 64 &&
        !name.contains(RegExp(r'[\x00-\x1f\x7f]'));
    final valid =
        !stale &&
        durationValid &&
        (_ruleId.isEmpty || (creating ? validName : rule != null));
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
      enabled:
          rule?.settings['enabled'] as bool? ?? widget.initial?.enabled ?? true,
      custom: _period == null ? _custom : null,
      notifyBefore: lead,
      restrictAccess: restrict,
    );

    bool currentRule() {
      if (sync == null) return true;
      if (sync.enabled &&
          sync.boundAppRule(widget.id)?.version == _bound?.version &&
          (rule == null || sync.appRule(rule.id)?.version == rule.version)) {
        return true;
      }
      setState(() {
        _asking = false;
        _stale = true;
      });
      return false;
    }

    Future<void> save() async {
      if (!valid || _asking || !currentRule()) return;
      if (limit.enabled && lead != null) {
        FocusScope.of(context).unfocus();
        setState(() => _asking = true);
        final status = await requestUsageAlertPermission();
        if (!mounted || !currentRule()) return;
        if (status != 'ok') {
          setState(() {
            _asking = false;
            _permissionError = status;
          });
          return;
        }
      }
      if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) return;
      Navigator.pop(context, <String, Object>{
        ...limit.settings(),
        if (sync != null) ...{
          'appRuleId': _ruleId,
          if (creating) 'appRuleName': name,
          if (rule != null) 'appRuleVersion': rule.version,
        },
      });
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

    DropdownMenuItem<String> ruleOption(
      String id,
      String key,
      String title, {
      bool enabled = true,
    }) => DropdownMenuItem(
      value: id,
      enabled: enabled,
      child: Text(
        title,
        key: ValueKey('app-rule-$key'),
        overflow: TextOverflow.ellipsis,
      ),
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
            if (stale) ...[
              Text(s.syncStale, style: TextStyle(color: p.danger)),
              const SizedBox(height: 12),
            ] else if (sync != null) ...[
              InputDecorator(
                decoration: InputDecoration(
                  labelText: s.appRules,
                  border: const OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const ValueKey('app-rule-picker'),
                    value: _ruleId,
                    isExpanded: true,
                    isDense: true,
                    items: [
                      ruleOption(
                        '',
                        'local',
                        _bound == null ? s.settingsOff : s.appRuleStop,
                      ),
                      if (_bound != null && !_rules.containsKey(_bound!.id))
                        ruleOption(
                          _bound!.id,
                          'unavailable',
                          _bound!.conflicted
                              ? s.syncConflicts
                              : s.appRulePrivate,
                          enabled: false,
                        ),
                      for (final item in _rules.values)
                        ruleOption(item.id, 'option-${item.id}', item.name),
                      ruleOption('new', 'new', s.appRuleCreate),
                    ],
                    onChanged: _asking
                        ? null
                        : (id) {
                            if (id != null) setState(() => _selectRule(id));
                          },
                  ),
                ),
              ),
              if (creating) ...[
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('app-rule-name'),
                  controller: _name,
                  maxLength: 64,
                  enabled: !_asking,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: s.appRuleName,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              if (_pending && _ruleId == _bound?.id)
                Text(s.appRulePending, style: TextStyle(color: p.accent)),
              Text(
                _bound != null && _ruleId.isEmpty
                    ? s.appRuleStopHint
                    : s.appRulesHint,
                style: TextStyle(color: p.muted, fontSize: 14, height: 1.4),
              ),
              if (!sync.hasAppRulePeers)
                Text(
                  s.appRulesUpdate,
                  style: TextStyle(color: p.gold, fontSize: 14),
                ),
              const SizedBox(height: 12),
            ],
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
            if (!durationValid)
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
          child: Text(
            rule != null && rule.id != _bound?.id ? s.appRuleUse : s.save,
          ),
        ),
      ],
    );
  }
}
