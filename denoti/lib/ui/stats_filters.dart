part of 'insights.dart';

String _dates(Strings s, DateTime first, DateTime last, {bool year = true}) {
  final fmt = year || first.year != last.year
      ? DateFormat.yMMMd(s.localeName)
      : DateFormat.MMMd(s.localeName);
  if (first == last) return fmt.format(first);
  if (s.localeName == 'uk' && DateUtils.isSameMonth(first, last)) {
    return '${first.day}–${(year ? DateFormat.yMMMMd('uk') : DateFormat.MMMMd('uk')).format(last).replaceFirst(RegExp(r'\s+р\.$'), '')}';
  }
  return '${fmt.format(first)} – ${fmt.format(last)}';
}

class _StatsHeader extends StatelessWidget {
  const _StatsHeader({
    required this.view,
    required this.wide,
    required this.period,
    required this.snapshot,
    required this.area,
    required this.allAreas,
    required this.onPeriod,
    required this.onAreas,
    required this.onView,
    required this.onCounter,
    required this.onCards,
  });
  final _StatsView view;
  final bool wide;
  final _Period period;
  final StatsSnapshot snapshot;
  final Area? area;
  final List<Area> allAreas;
  final VoidCallback onPeriod, onCards;
  final VoidCallback? onAreas, onCounter;
  final ValueChanged<_StatsView> onView;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    final ai = view == _StatsView.ai;
    final tabs = JournalSegments<_StatsView>(
      prefix: 'stats',
      selected: view,
      onChanged: onView,
      options: {
        _StatsView.overview: s.statsOverview,
        _StatsView.calendar: s.calendar,
        _StatsView.areas: s.statsAreas,
      },
    );
    final first = snapshot.first;
    final last = snapshot.last;
    final title = switch (period) {
      _Period.year => DateFormat.y(s.localeName).format(first),
      _Period.month => _dateLabel(
        DateFormat.yMMMM(s.localeName).format(first),
        s,
      ),
      _Period.all => s.statsAllTime,
      _ => _dates(
        s,
        first,
        last,
        year: wide || first.year != JournalClock.now().year,
      ),
    };
    final periodPicker = _Picker(
      key: const ValueKey('stats-period'),
      label: title,
      color: p.text,
      icon: Icons.calendar_today_outlined,
      onTap: onPeriod,
    );
    final areaPicker = _Picker(
      key: const ValueKey('calendar-filter'),
      label: area != null
          ? areaTitle(s, area!)
          : snapshot.areaIds.isEmpty
          ? s.calendarAll
          : wide && snapshot.areas.isNotEmpty && snapshot.areas.length <= 3
          ? allAreas
                .where((a) => snapshot.areaIds.contains(a.id))
                .map((a) => areaTitle(s, a))
                .join(', ')
          : '${s.statsAreas} · ${snapshot.areaIds.length}',
      color: area == null ? p.text : areaColor(area!.id, p),
      icon: area == null
          ? Icons.tune_rounded
          : areaIcon(area!.id, icon: area!.icon),
      onTap: onAreas,
    );
    final action = FilledButton.icon(
      key: const ValueKey('stats-ai'),
      style: FilledButton.styleFrom(
        backgroundColor: wide ? p.accent : p.softAccent,
        foregroundColor: wide ? p.onAccent : p.accent,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: () => onView(ai ? _StatsView.overview : _StatsView.ai),
      icon: Icon(
        ai ? Icons.arrow_back_rounded : Icons.auto_awesome_outlined,
        size: 18,
      ),
      label: Text(
        ai ? s.statsOverview : s.statsMyAi,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
    final heading = Text(
      ai ? s.statsMyAi : s.stats,
      style: p.pageTitle(wide ? 31 : 29),
    );
    final counter = IconButton(
      key: const ValueKey('stats-private'),
      tooltip: s.counterStats,
      onPressed: onCounter,
      icon: Icon(Icons.numbers_rounded, color: p.muted, size: 21),
    );
    final prev = ai ? null : snapshot.previous;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (wide)
          Row(
            children: [
              Expanded(child: heading),
              SizedBox(width: 350, child: tabs),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onCounter != null) counter,
                    const SizedBox(width: 6),
                    Flexible(child: action),
                  ],
                ),
              ),
            ],
          )
        else
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              heading,
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [if (onCounter != null) counter, action],
              ),
            ],
          ),
        if (ai)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(s.statsAiIntro, style: p.sub),
          ),
        const SizedBox(height: 10),
        if (wide)
          Row(
            children: [
              Flexible(flex: 5, child: periodPicker),
              if (onAreas != null) ...[
                const SizedBox(width: 10),
                Flexible(flex: 4, child: areaPicker),
              ],
              const SizedBox(width: 14),
              Expanded(
                flex: 7,
                child: prev == null
                    ? const SizedBox.shrink()
                    : Text(
                        '${s.statsCompare} · ${_dates(s, prev.first, prev.last, year: false)}',
                        style: p.sub,
                      ),
              ),
              if (view == _StatsView.overview)
                Flexible(
                  flex: 5,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const ValueKey('stats-customize'),
                      onPressed: onCards,
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: Text(s.statsCards),
                    ),
                  ),
                ),
            ],
          )
        else ...[
          LayoutBuilder(
            builder: (context, box) {
              if (onAreas == null) return periodPicker;
              if (box.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(14) > 17) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    periodPicker,
                    const SizedBox(height: 6),
                    areaPicker,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 13, child: periodPicker),
                  const SizedBox(width: 8),
                  Expanded(flex: 12, child: areaPicker),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          tabs,
        ],
        if (period == _Period.all ||
            period == _Period.year ||
            (ai && period == _Period.month))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 8,
              children: [
                if (period == _Period.year) Text(period.title(s), style: p.sub),
                Text(_dates(s, first, last), style: p.sub),
              ],
            ),
          ),
      ],
    );
  }
}

Future<T?> _statsSheet<T>(BuildContext context, Widget content) =>
    _statsModal<T>(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
        child: content,
      ),
    );

Future<T?> _statsModal<T>(BuildContext context, Widget content) =>
    showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 580),
      backgroundColor: context.palette.surface,
      builder: (sheet) => SafeArea(top: false, child: content),
    );

Widget _sheetTitle(BuildContext context, String title, VoidCallback reset) {
  final s = Strings.of(context);
  return Row(
    children: [
      Expanded(child: Text(title, style: context.palette.heading)),
      Flexible(
        child: TextButton(onPressed: reset, child: Text(s.statsReset)),
      ),
      IconButton(
        tooltip: s.close,
        icon: const Icon(Icons.close_rounded),
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}

typedef _Dates = ({
  _Period period,
  DateTime date,
  DateTimeRange? range,
  bool compare,
});

class _DateFilter extends StatefulWidget {
  const _DateFilter({
    required this.period,
    required this.first,
    required this.last,
    required this.today,
    required this.compare,
  });
  final DateTime first, last, today;
  final _Period period;
  final bool compare;
  @override
  State<_DateFilter> createState() => _DateFilterState();
}

class _DateFilterState extends State<_DateFilter> {
  late bool compare = widget.compare;
  late DateTime date = widget.last;
  void _apply(_Period period, {DateTimeRange? range, DateTime? anchor}) {
    Navigator.pop<_Dates>(context, (
      period: period,
      date: anchor ?? range?.end ?? date,
      range: range,
      compare: compare,
    ));
  }

  Future<void> _choose(_Period period) async {
    if (period == _Period.custom) {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(1),
        lastDate: widget.today,
        currentDate: widget.today,
        initialDateRange: DateTimeRange(start: widget.first, end: widget.last),
        saveText: Strings.of(context).done,
      );
      if (mounted && range != null) _apply(period, range: range);
    } else if (period == _Period.day) {
      final day = await showDatePicker(
        context: context,
        firstDate: DateTime(1),
        lastDate: widget.today,
        currentDate: widget.today,
        initialDate: date,
      );
      if (mounted && day != null) _apply(period, anchor: day);
    } else {
      _apply(period, anchor: period == _Period.all ? widget.today : date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final mode = widget.period;
    final flexible = mode != _Period.custom && mode != _Period.all;
    final first = flexible ? mode.start(date) : widget.first;
    final last = flexible
        ? (mode.end(first).isBefore(widget.today)
              ? mode.end(first)
              : widget.today)
        : widget.last;
    final prev = _offset(first, -dayDistance(first, last) - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sheetTitle(context, s.statsPeriod, () {
          compare = true;
          _apply(_Period.week, anchor: widget.today);
        }),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final n =
                MediaQuery.textScalerOf(context).scale(14) > 19 ||
                    box.maxWidth < 295
                ? 2
                : 3;
            return Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in _Period.values)
                  SizedBox(
                    width: (box.maxWidth - 6 * (n - 1)) / n,
                    child: TextButton(
                      key: ValueKey('stats-period-${item.name}'),
                      onPressed: () => _choose(item),
                      style: TextButton.styleFrom(
                        backgroundColor: item == mode ? p.softAccent : p.raised,
                        foregroundColor: item == mode ? p.accent : p.text,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(item.title(s), textAlign: TextAlign.center),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        if (flexible)
          CalendarDatePicker(
            initialDate: date,
            currentDate: widget.today,
            firstDate: DateTime(1),
            lastDate: widget.today,
            onDateChanged: (value) => setState(() => date = value),
          ),
        if (mode != _Period.all)
          SwitchListTile.adaptive(
            key: const ValueKey('stats-compare'),
            contentPadding: EdgeInsets.zero,
            title: Text(s.statsCompare),
            subtitle: prev.year < 1
                ? null
                : Text(_dates(s, prev, _offset(first, -1)), style: p.sub),
            value: compare,
            onChanged: (value) => setState(() => compare = value),
          ),
        FilledButton(
          key: const ValueKey('stats-apply-period'),
          onPressed: () => _apply(
            mode,
            range: mode == _Period.custom
                ? DateTimeRange(start: first, end: last)
                : null,
          ),
          child: Text(
            '${s.done} · ${_dates(s, first, last)}',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _AreaFilter extends StatefulWidget {
  const _AreaFilter({required this.data, required this.ids});
  final _RangeData data;
  final Set<String> ids;
  @override
  State<_AreaFilter> createState() => _AreaFilterState();
}

class _AreaFilterState extends State<_AreaFilter> {
  late final ids = {...widget.ids};
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    void apply(Set<String> result) => Navigator.pop(context, result);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sheetTitle(context, s.statsAreas, () => setState(ids.clear)),
        Text(s.statsMultiHint, style: p.sub),
        ListTile(
          key: const ValueKey('calendar-filter-all'),
          leading: const Icon(Icons.grid_view_rounded),
          title: Text(s.calendarAll),
          trailing: ids.isEmpty ? Icon(Icons.check, color: p.accent) : null,
          onTap: () => apply(<String>{}),
        ),
        for (final a in widget.data.areas)
          ListTile(
            key: ValueKey('calendar-filter-${a.id}'),
            leading: AreaBadge(a.id, icon: a.icon),
            title: Text(areaTitle(s, a)),
            selected: ids.contains(a.id),
            subtitle: Text(
              [
                if (!a.visible) s.hidden,
                ..._calendarScales(widget.data, a).map((v) => scaleTitle(s, v)),
              ].join(' · '),
              style: p.sub,
            ),
            trailing: Checkbox(
              key: ValueKey('stats-check-${a.id}'),
              value: ids.contains(a.id),
              semanticLabel: areaTitle(s, a),
              onChanged: (checked) => setState(() {
                if (checked == true) {
                  ids.add(a.id);
                } else {
                  ids.remove(a.id);
                }
              }),
            ),
            onTap: () => apply({a.id}),
          ),
        FilledButton(
          key: const ValueKey('stats-apply-areas'),
          onPressed: () => apply(ids),
          child: Text(
            ids.isEmpty ? s.calendarAll : '${s.done} · ${ids.length}',
          ),
        ),
      ],
    );
  }
}

class _CardPicker extends StatefulWidget {
  const _CardPicker({required this.cards, required this.counterEnabled});
  final bool counterEnabled;
  final List<StatsMetric> cards;
  @override
  State<_CardPicker> createState() => _CardPickerState();
}

class _CardPickerState extends State<_CardPicker> {
  late List<StatsMetric> selected = [...widget.cards];
  void _move(int i, int d) => setState(() {
    final item = selected.removeAt(i);
    selected.insert(i + d, item);
  });
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sheetTitle(
          context,
          s.statsCards,
          () => setState(() => selected = [...StatsMetric.defaults]),
        ),
        for (final (i, m) in selected.indexed)
          Row(
            key: ValueKey('stats-selected-${m.name}'),
            children: [
              Expanded(
                child: Text(
                  statsLabel(s, m),
                  style: context.palette.heading.copyWith(fontSize: 15),
                ),
              ),
              IconButton(
                key: ValueKey('stats-up-${m.name}'),
                tooltip: s.moveUp,
                onPressed: i > 0 ? () => _move(i, -1) : null,
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              IconButton(
                key: ValueKey('stats-down-${m.name}'),
                tooltip: s.moveDown,
                onPressed: i < selected.length - 1 ? () => _move(i, 1) : null,
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
              IconButton(
                key: ValueKey('stats-hide-${m.name}'),
                tooltip: s.hidden,
                onPressed: selected.length > 1
                    ? () => setState(() => selected.remove(m))
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
        const Divider(),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final m in StatsMetric.values.where(
              (m) =>
                  !selected.contains(m) &&
                  (widget.counterEnabled || m != StatsMetric.counter),
            ))
              ActionChip(
                key: ValueKey('stats-add-${m.name}'),
                avatar: const Icon(Icons.add_rounded, size: 18),
                label: Text(statsLabel(s, m)),
                onPressed: () => setState(() => selected.add(m)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('stats-apply-cards'),
          onPressed: () => Navigator.pop(context, selected),
          child: Text(s.save),
        ),
      ],
    );
  }
}
