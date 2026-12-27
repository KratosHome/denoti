part of 'plans_page.dart';

Future<PlanDraft?> _showPlanEditor(
  BuildContext context, {
  required JournalStore store,
  required DateTime date,
  required List<Area> areas,
  PlanOccurrence? item,
  bool onlyThis = false,
}) {
  FocusScope.of(context).unfocus();
  final single = onlyThis && item?.series.repeating == true;
  final initial = single ? item!.plan : item?.series;
  return withSyncEditor(
    store,
    () => Navigator.of(context).push<PlanDraft>(
      MaterialPageRoute(
        builder: (_) => _PlanEditor(
          date: item?.date ?? date,
          areas: [
            for (final area in areas)
              if (area.id != 'cycle' &&
                  (area.visible || area.id == initial?.areaId))
                area,
          ],
          store: store,
          item: item,
          initial: initial,
          single: single,
        ),
      ),
    ),
  );
}

enum _Repeat { once, daily, weekly }

class _PlanEditor extends StatefulWidget {
  const _PlanEditor({
    required this.date,
    required this.areas,
    required this.initial,
    required this.store,
    required this.item,
    required this.single,
  });

  final DateTime date;
  final List<Area> areas;
  final JournalStore store;
  final PlanOccurrence? item;
  final PlanDraft? initial;
  final bool single;

  @override
  State<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<_PlanEditor> {
  late final _nameController = TextEditingController(
    text: widget.initial?.title,
  );
  final _titleFocus = FocusNode();
  late DateTime _date = widget.date;
  late int? _notifyBefore = widget.initial?.notifyBefore;
  late String? _areaId = widget.initial?.areaId;
  late int? _color = widget.initial?.color;
  late Recurrence _rule = widget.single || widget.initial == null
      ? Recurrence(unit: RepeatUnit.once)
      : widget.initial!.rule.startingAt(widget.initial!.start, widget.date);
  Set<int>? _quickDays;
  late TimeOfDay _time = _initialTime();
  bool _blank = false;

  _Repeat? get _repeat => switch (_rule.unit) {
    RepeatUnit.once => _Repeat.once,
    RepeatUnit.day when _rule.interval == 1 => _Repeat.daily,
    RepeatUnit.week when _rule.interval == 1 => _Repeat.weekly,
    _ => null,
  };

  void _quick(_Repeat mode) {
    setState(() {
      _quickDays = mode == _Repeat.weekly
          ? {..._rule.weekdays, if (_rule.weekdays.isEmpty) _date.weekday}
          : null;
      _rule = switch (mode) {
        _Repeat.once => _Preset.none.rule(_date, _rule),
        _Repeat.daily => _Preset.daily.rule(_date, _rule),
        _Repeat.weekly => _weekly(),
      };
    });
  }

  Recurrence _weekly() => Recurrence(
    unit: RepeatUnit.week,
    weekdays: _quickDays!,
    until: _rule.until,
    count: _rule.count,
  );

  void _toggleDay(int day) {
    setState(() {
      final days = _quickDays!;
      if (!days.remove(day)) days.add(day);
      if (days.isNotEmpty) _rule = _weekly();
    });
  }

  Future<void> _chooseRepeat() async {
    FocusScope.of(context).unfocus();
    final value = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(
        builder: (_) => _RepeatEditor(start: _date, initial: _rule),
      ),
    );
    if (mounted && value != null) {
      setState(() {
        _rule = value;
        _quickDays = null;
      });
    }
  }

  TimeOfDay _initialTime() {
    final minutes = widget.initial?.minutes;
    if (minutes != null) {
      return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    }
    final hour = JournalClock.now().hour;
    return hour < 23
        ? TimeOfDay(hour: hour + 1, minute: 0)
        : const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  PlanDraft _draft(int? lead) => PlanDraft(
    title: _nameController.text.trim(),
    start: _date,
    minutes: _time.hour * 60 + _time.minute,
    areaId: _areaId,
    color: _color,
    notifyBefore: lead,
    rule: _rule,
  );

  DateTime? get _firstDate =>
      _quickDays?.isEmpty == true ? null : _rule.onOrAfter(_date, _date);

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _blank = true);
      _titleFocus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_titleFocus.context case final field?) {
          Scrollable.ensureVisible(field, alignment: .35);
        }
      });
      return;
    }
    var draft = _draft(_notifyBefore);
    if (hasAppleServices && _notifyBefore != null) {
      final preview = _preview(draft);
      if (preview.missed) {
        final confirmed = await _confirmMissedAlert(context, preview);
        if (!mounted || confirmed != true) return;
        if (preview.next == null) draft = _draft(null);
      }
    }
    if (!mounted) return;
    final item = widget.item;
    if (item != null && !widget.single && item.series.repeating) {
      final s = Strings.of(context);
      try {
        if (widget.store.wouldRemovePlanWork(item, draft)) {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              scrollable: true,
              backgroundColor: context.palette.surface,
              title: Text(s.planEdit, style: context._title),
              content: Text(s.workScheduleConfirm),
              actions: [
                TextButton(
                  key: const ValueKey('work-schedule-cancel'),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(s.cancel),
                ),
                FilledButton(
                  key: const ValueKey('work-schedule-confirm'),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(s.save),
                ),
              ],
            ),
          );
          if (confirmed != true || !mounted) return;
        }
      } on Object {
        if (mounted) _workMessage(context, s.planError);
        return;
      }
    }
    if (mounted) Navigator.pop(context, draft);
  }

  Future<void> _chooseDate() async {
    FocusScope.of(context).unfocus();
    final value = await _pickScheduleDate(
      context,
      start: _date,
      until: _rule.until,
      choosingEnd: false,
      earliest: widget.initial?.repeating == true ? widget.date : _earliest,
      rule: _rule,
    );
    if (!mounted || value == null || value == _date) return;
    setState(() {
      if (_rule.unit == RepeatUnit.year && _rule.monthDay != null) {
        _rule = Recurrence(
          unit: RepeatUnit.year,
          interval: _rule.interval,
          until: _rule.until,
          count: _rule.count,
        );
      }
      _date = value;
    });
  }

  Future<void> _chooseTime() async {
    FocusScope.of(context).unfocus();
    final value = await showTaskTimeDialog(context, _time);
    if (mounted && value != null) setState(() => _time = value);
  }

  Future<void> _chooseArea() async {
    final id = await _pickPlanArea(context, widget.areas, _areaId);
    if (mounted && id != null) setState(() => _areaId = id.isEmpty ? null : id);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final isNew = widget.initial == null;
    return _PlanForm(
      keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
      action: _saveButton(isNew ? s.planCreate : s.save),
      child: _form(s, isNew),
    );
  }

  Widget _form(Strings s, bool isNew) {
    final first = _firstDate;
    final preview =
        hasAppleServices &&
            _notifyBefore != null &&
            first != null &&
            !first.isAfter(_latest)
        ? _preview(_draft(_notifyBefore))
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('plan-back'),
                onPressed: () => Navigator.pop(context),
                tooltip: s.back,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: context.palette.accent,
                  size: 20,
                ),
              ),
              Expanded(
                child: Text(
                  isNew ? s.planNew : s.planEdit,
                  style: context._title.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(s.areaName, style: context._title),
          const SizedBox(height: 12),
          _titleInput(s),
          const SizedBox(height: 18),
          _options(s),
          const SizedBox(height: 24),
          if (widget.single)
            _RepeatNote(s.planOnlyThis)
          else ...[
            _ScheduleLink(
              id: 'plan-repeat-row',
              icon: Icons.repeat_rounded,
              label: s.planRepeat,
              detail: _quickDays?.isEmpty == true
                  ? s.planWeekly
                  : _ruleName(s, _rule, _date),
              end: _rule.repeating ? _endLabel(s, _rule) : null,
              onTap: _chooseRepeat,
            ),
            const SizedBox(height: 12),
            JournalSegments<_Repeat>(
              prefix: 'plan',
              options: {
                _Repeat.once: s.planOnce,
                _Repeat.daily: s.planDaily,
                _Repeat.weekly: s.planWeekly,
              },
              selected: _repeat,
              onChanged: _quick,
            ),
            if (_quickDays case final days?) ...[
              const SizedBox(height: 14),
              _Weekdays(
                prefix: 'plan-weekday',
                selected: days,
                onTap: _toggleDay,
              ),
            ],
            if (first == null || first != _date) ...[
              const SizedBox(height: 12),
              if (first == null || first.isAfter(_latest))
                _RepeatNote(
                  _quickDays?.isEmpty == true
                      ? s.planChooseDays
                      : s.repeatNoDates,
                  error: true,
                )
              else
                _RepeatNote(
                  '${s.planNext} · ${DateFormat.yMMMEd(s.localeName).format(first)}',
                ),
            ],
            if (widget.initial?.repeating == true) ...[
              const SizedBox(height: 12),
              _RepeatNote(s.planSeriesHint),
            ],
          ],
          if (hasAppleServices) ...[
            const SizedBox(height: 18),
            _ScheduleLink(
              id: 'plan-notification',
              label: s.alerts,
              detail: _leadLabel(s, _notifyBefore),
              end: preview?.description(context),
              color: _notifyBefore == null
                  ? context.palette.muted
                  : context.palette.mint,
              icon: _notifyBefore == null
                  ? Icons.notifications_off_outlined
                  : Icons.notifications_active_outlined,
              onTap: _chooseNotification,
            ),
          ],
          const SizedBox(height: 18),
          TaskColorPicker(
            value: _color,
            onChanged: (value) => setState(() => _color = value),
          ),
        ],
      ),
    );
  }

  _AlertPreview _preview(PlanDraft draft) {
    final now = JournalClock.now();
    final first = taskAlertTime(
      draft.firstDate,
      draft.minutes,
      draft.notifyBefore,
    );
    final next = nextTaskAlert(
      widget.store,
      draft,
      now,
      item: widget.item,
      onlyThis: widget.single,
    );
    return _AlertPreview(
      first: first,
      next: next,
      missed: first == null || !first.isAfter(now),
    );
  }

  Future<void> _chooseNotification() async {
    FocusScope.of(context).unfocus();
    final first = _firstDate;
    final s = Strings.of(context);
    final title = _nameController.text.trim();
    var lead = _notifyBefore;
    final previewKey = GlobalKey();
    final applied = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (page, update) {
            final valid = first != null && !first.isAfter(_latest);
            final preview = valid && lead != null
                ? _preview(_draft(lead))
                : null;
            return _RepeatPage(
              title: s.planWhenAlert,
              cancelKey: 'plan-notify-cancel',
              actionKey: 'plan-notify-apply',
              action: s.repeatApply,
              onApply: () => Navigator.pop(page, true),
              children: [
                _TaskInfo(
                  icon: Icons.event_outlined,
                  title: title.isEmpty ? s.planNew : title,
                  detail: valid
                      ? _taskDateTime(
                          page,
                          first,
                          _time.hour * 60 + _time.minute,
                        )
                      : s.repeatNoDates,
                ),
                const SizedBox(height: 22),
                Text(s.alerts, style: context._title),
                const SizedBox(height: 12),
                _RepeatGroup(
                  children: [
                    for (final option in <int?>[
                      null,
                      ...PlanDraft.notificationOffsets,
                    ])
                      _RepeatOption(
                        id: 'plan-notify-${option ?? 'off'}',
                        icon: switch (option) {
                          null => Icons.notifications_off_outlined,
                          0 => Icons.notifications_active_outlined,
                          _ => Icons.schedule_rounded,
                        },
                        color: lead == option
                            ? context.palette.accent
                            : context.palette.muted,
                        selected: lead == option,
                        label: _leadLabel(s, option),
                        onTap: () {
                          update(() => lead = option);
                          if (option == null) return;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (previewKey.currentContext case final target?) {
                              Scrollable.ensureVisible(
                                target,
                                alignmentPolicy: ScrollPositionAlignmentPolicy
                                    .keepVisibleAtEnd,
                                duration: const Duration(milliseconds: 180),
                              );
                            }
                          });
                        },
                      ),
                  ],
                ),
                if (preview != null) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    key: const ValueKey('plan-notify-preview'),
                    liveRegion: true,
                    child: KeyedSubtree(
                      key: previewKey,
                      child: preview.info(page),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
    if (mounted && applied == true) setState(() => _notifyBefore = lead);
  }

  Widget _titleInput(Strings s) {
    final inputBorder = OutlineInputBorder(
      borderSide: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(16),
    );
    return TextField(
      key: const ValueKey('plan-title'),
      controller: _nameController,
      focusNode: _titleFocus,
      maxLength: PlanDraft.maxTitleLength,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      style: TextStyle(
        color: context.palette.text,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      onChanged: (value) {
        if (_blank && value.trim().isNotEmpty) {
          setState(() => _blank = false);
        }
      },
      decoration: InputDecoration(
        hintText: s.planNameHint,
        hintStyle: TextStyle(color: context.palette.muted),
        errorText: _blank ? s.emptyName : null,
        counterText: '',
        suffixIcon: Icon(
          Icons.edit_outlined,
          size: 21,
          color: context.palette.accent,
        ),
        filled: true,
        fillColor: context.palette.surface,
        border: inputBorder,
        enabledBorder: inputBorder,
        contentPadding: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _options(Strings s) {
    final area = widget.areas.where((area) => area.id == _areaId).firstOrNull;
    final dateFormat = _date.year == JournalClock.now().year
        ? DateFormat.MMMMd(s.localeName)
        : DateFormat.yMMMd(s.localeName);
    return Material(
      color: context.palette.surface,
      shape: context._shape,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _row(
            'plan-area',
            s.calendarFilter,
            area == null ? s.planNoArea : areaTitle(s, area),
            area == null
                ? Icons.layers_outlined
                : areaIcon(area.id, icon: area.icon),
            _chooseArea,
            color: area == null
                ? context.palette.accent
                : areaColor(area.id, context.palette),
          ),
          Divider(height: 1, indent: 56, color: context.palette.border),
          _row(
            'plan-date',
            s.planDate,
            dateFormat.format(_date),
            Icons.calendar_today_outlined,
            widget.single ? null : _chooseDate,
          ),
          Divider(height: 1, indent: 56, color: context.palette.border),
          _row(
            'plan-time',
            s.planTime,
            _time.format(context),
            Icons.schedule_rounded,
            _chooseTime,
          ),
        ],
      ),
    );
  }

  Widget _saveButton(String label) => FilledButton(
    key: const ValueKey('plan-save'),
    onPressed: _firstDate?.isAfter(_latest) == false ? _save : null,
    style: context._planActionStyle,
    child: Text(label, textAlign: TextAlign.center),
  );

  Widget _row(
    String key,
    String title,
    String value,
    IconData icon,
    VoidCallback? onTap, {
    Color? color,
  }) {
    color ??= context.palette.accent;
    return InkWell(
      key: ValueKey(key),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 55),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SizedBox.square(
                  dimension: 32,
                  child: Icon(icon, color: color, size: 19),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Text(
                  title,
                  style: context._title.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                flex: 3,
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox.square(
                dimension: 18,
                child: onTap == null
                    ? null
                    : Icon(
                        Icons.chevron_right_rounded,
                        color: context.palette.muted,
                        size: 18,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<TimeOfDay?> showTaskTimeDialog(
  BuildContext context,
  TimeOfDay initial, {
  String? title,
}) => showDialog<TimeOfDay>(
  context: context,
  builder: (_) => _TaskTimeDialog(initial: initial, title: title),
);

class _TaskTimeDialog extends StatefulWidget {
  const _TaskTimeDialog({required this.initial, this.title});

  final TimeOfDay initial;
  final String? title;

  @override
  State<_TaskTimeDialog> createState() => _TaskTimeDialogState();
}

class _TaskTimeDialogState extends State<_TaskTimeDialog> {
  late TimeOfDay _selected = widget.initial;
  bool _typing = false;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final title = widget.title ?? s.planTime;
    if (_typing) {
      return TimePickerTheme(
        data: TimePickerThemeData(
          shape: context._shape,
          backgroundColor: context.palette.surface,
        ),
        child: TimePickerDialog(
          initialTime: _selected,
          initialEntryMode: TimePickerEntryMode.inputOnly,
          helpText: title,
          cancelText: s.cancel,
          confirmText: s.done,
        ),
      );
    }
    final labels = MaterialLocalizations.of(context);
    final format = labels.timeOfDayFormat(
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.schedule_rounded, color: context.palette.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context._title.copyWith(fontSize: 21),
                ),
              ),
            ),
            IconButton(
              tooltip: labels.inputTimeModeButtonLabel,
              color: context.palette.accent,
              icon: const Icon(Icons.keyboard_outlined),
              onPressed: () => setState(() => _typing = true),
            ),
          ],
        ),
        Flexible(
          child: SizedBox(
            height: 220,
            child: _wheels(hourFormat(of: format) != HourFormat.h),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextButton(
                key: const ValueKey('plan-time-cancel'),
                style: TextButton.styleFrom(
                  foregroundColor: context.palette.accent,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: () => Navigator.pop(context),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(s.cancel)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                key: const ValueKey('plan-time-done'),
                style: context._planActionStyle.copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
                ),
                onPressed: () => Navigator.pop(context, _selected),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(s.done)),
              ),
            ),
          ],
        ),
      ],
    );
    return Dialog(
      shape: context._shape,
      backgroundColor: context.palette.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      constraints: const BoxConstraints(maxWidth: 364),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        child: LayoutBuilder(
          builder: (_, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight.clamp(260, double.infinity),
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  Widget _wheels(bool use24h) {
    final scroll = ScrollConfiguration.of(context);
    final initial = widget.initial;
    return ScrollConfiguration(
      behavior: scroll.copyWith(
        dragDevices: {...scroll.dragDevices, PointerDeviceKind.mouse},
      ),
      child: ios.CupertinoTheme(
        data: ios.CupertinoThemeData(
          brightness: Theme.of(context).brightness,
          textTheme: ios.CupertinoTextThemeData(
            dateTimePickerTextStyle: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w700,
              color: context.palette.text,
              fontSize: 26,
            ),
          ),
        ),
        child: ios.CupertinoDatePicker(
          key: const ValueKey('plan-time-picker'),
          mode: ios.CupertinoDatePickerMode.time,
          // Only the wall time matters. Keep it independent of DST changes today.
          initialDateTime: DateTime(2000, 1, 15, initial.hour, initial.minute),
          use24hFormat: use24h,
          showTimeSeparator: true,
          itemExtent: 44,
          selectionOverlayBuilder:
              (_, {required columnCount, required selectedIndex}) =>
                  ios.CupertinoPickerDefaultSelectionOverlay(
                    background: context.palette.accent.withValues(alpha: .15),
                    capStartEdge: selectedIndex == 0,
                    capEndEdge: selectedIndex == columnCount - 1,
                  ),
          onDateTimeChanged: (date) => _selected = TimeOfDay.fromDateTime(date),
        ),
      ),
    );
  }
}

Future<String?> _pickPlanArea(
  BuildContext context,
  List<Area> areas,
  String? selected, {
  String prefix = 'plan',
}) {
  FocusScope.of(context).unfocus();
  final s = Strings.of(context);
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    backgroundColor: context.palette.surface,
    builder: (context) => SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          ListTile(
            title: Text(
              s.calendarFilter,
              style: context._title.copyWith(fontSize: 22),
            ),
            trailing: IconButton(
              tooltip: s.close,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
          for (final area in <Area?>[null, ...areas])
            ListTile(
              key: ValueKey('$prefix-area-${area?.id ?? 'none'}'),
              leading: area == null
                  ? const Icon(Icons.layers_clear_outlined, size: 28)
                  : AreaBadge(area.id, icon: area.icon),
              title: Text(area == null ? s.planNoArea : areaTitle(s, area)),
              selected: selected == area?.id,
              selectedTileColor: context.palette.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              trailing: selected == area?.id
                  ? Icon(Icons.check_rounded, color: context.palette.accent)
                  : null,
              onTap: () => Navigator.pop(context, area?.id ?? ''),
            ),
        ],
      ),
    ),
  );
}

String _leadLabel(Strings s, int? lead) => switch (lead) {
  null => s.alertOff,
  0 => s.alertAtStart,
  60 => s.planHourBefore,
  _ => s.planMinutesBefore(
    NumberFormat.decimalPattern(s.localeName).format(lead),
  ),
};
