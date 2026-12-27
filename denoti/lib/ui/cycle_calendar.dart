part of 'period_history.dart';

const _dateRadius = BorderRadius.all(Radius.circular(12));

class _CycleCalendar extends StatelessWidget {
  const _CycleCalendar({
    required this.month,
    required this.today,
    required this.periods,
    required this.marks,
    required this.drafts,
    required this.estimate,
    required this.onMove,
    required this.onSelect,
  });

  final DateTime month, today;
  final List<Period> periods;
  final Set<DateTime> marks, drafts;
  final DateTime? estimate;
  final ValueChanged<DateTime> onMove, onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final smallCaption = _caption(context).copyWith(fontSize: 12);
    final s = Strings.of(context);
    final leading = DateUtils.firstDayOffset(
      month.year,
      month.month,
      MaterialLocalizations.of(context),
    );
    final weekday = DateFormat.E(s.localeName);
    final date = DateFormat.yMMMMd(s.localeName);
    final numbers = NumberFormat.decimalPattern(s.localeName);
    final length = DateUtils.getDaysInMonth(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final visible = periods
        .where(
          (p) => !p.start.isAfter(last) && !(p.end ?? today).isBefore(month),
        )
        .toList();
    final inMonth = DateUtils.isSameMonth(month, estimate);
    return Material(
      color: palette.surface,
      shape: _shape(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 2, 7, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('cycle-calendar-prev'),
                  tooltip: s.previousMonth,
                  onPressed: month.isAfter(DateTime(1900))
                      ? () => onMove(DateTime(month.year, month.month - 1))
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(s.localeName).format(month),
                    textAlign: TextAlign.center,
                    style: _title,
                  ),
                ),
                IconButton(
                  key: const ValueKey('cycle-calendar-next'),
                  tooltip: s.nextMonth,
                  onPressed: last.isBefore(estimate ?? today)
                      ? () => onMove(DateTime(month.year, month.month + 1))
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Table(
              children: [
                TableRow(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(3, 0, 3, 4),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              weekday.format(
                                DateUtils.addDaysToDate(month, i - leading),
                              ),
                              style: smallCaption,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                for (var row = 1 - leading; row <= length; row += 7)
                  TableRow(
                    children: [
                      for (var n = row; n < row + 7; n++)
                        if (n < 1 || n > length)
                          const SizedBox.shrink()
                        else
                          _cell(
                            palette,
                            s,
                            DateTime(month.year, month.month, n),
                            date,
                            numbers,
                            visible,
                          ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                if (visible.isNotEmpty)
                  _legend(smallCaption, s.periodDay, palette.pink),
                if (inMonth)
                  _legend(
                    smallCaption,
                    s.estimatedStart,
                    palette.accent,
                    dashed: true,
                  ),
                _legend(smallCaption, s.cycleDetails, palette.mint),
                if (drafts.isNotEmpty)
                  _legend(smallCaption, s.draft, palette.gold),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(
    TextStyle caption,
    String label,
    Color color, {
    bool dashed = false,
  }) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: dashed
              ? CustomPaint(
                  painter: _EstimateOutline(color),
                  size: const Size.square(14),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: const SizedBox.square(dimension: 7),
                ),
        ),
        TextSpan(text: '  $label'),
      ],
    ),
    style: caption,
  );

  Widget _dot(String key, Color color) => DecoratedBox(
    key: ValueKey(key),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: const SizedBox.square(dimension: 5),
  );

  Widget _cell(
    AppPalette palette,
    Strings s,
    DateTime day,
    DateFormat date,
    NumberFormat numbers,
    List<Period> visible,
  ) {
    final enabled = !day.isAfter(today);
    final current = day == today;
    final predicted = day == estimate;
    final recorded = enabled && visible.any((p) => p.contains(day));
    final marked = marks.contains(day);
    final draft = drafts.contains(day);
    final iso = day.toIso8601String().split('T').first;
    final color = recorded
        ? palette.pink
        : predicted
        ? palette.accent
        : enabled
        ? palette.text
        : palette.faint;
    final label = [
      date.format(day),
      if (current) s.today,
      if (recorded) s.periodDay,
      if (predicted) s.estimatedStart,
      if (marked) s.cycleDetails,
      if (draft) s.draft,
    ].join(' · ');
    return Semantics(
      key: ValueKey('cycle-date-$iso'),
      button: true,
      enabled: enabled,
      label: label,
      hint: enabled ? s.editCheckIn : null,
      child: InkWell(
        onTap: enabled ? () => onSelect(day) : null,
        borderRadius: _dateRadius,
        child: Container(
          height: 40,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: recorded ? palette.pink.withValues(alpha: .15) : null,
            border: current && !predicted
                ? Border.all(color: palette.accent)
                : null,
            borderRadius: _dateRadius,
          ),
          child: CustomPaint(
            painter: predicted ? _EstimateOutline(palette.accent) : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  bottom: 4,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExcludeSemantics(
                        child: Text(
                          numbers.format(day.day),
                          style: _title.copyWith(fontSize: 14, color: color),
                        ),
                      ),
                    ),
                  ),
                ),
                if (marked || draft)
                  Positioned(
                    bottom: 4,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        if (marked) _dot('cycle-dot-$iso', palette.mint),
                        if (draft) _dot('cycle-draft-$iso', palette.gold),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EstimateOutline extends CustomPainter {
  const _EstimateOutline(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(_dateRadius.toRRect((Offset.zero & size).deflate(1)));
    final outline = path.computeMetrics().first;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double pos = 0; pos < outline.length; pos += 7) {
      canvas.drawPath(outline.extractPath(pos, pos + 3), paint);
    }
  }

  @override
  bool shouldRepaint(_EstimateOutline oldDelegate) =>
      color != oldDelegate.color;
}

class _CycleDayEditor extends StatefulWidget {
  const _CycleDayEditor({
    required this.store,
    required this.date,
    required this.saved,
    required this.initial,
    required this.onSaved,
  });

  final JournalStore store;
  final DateTime date;
  final TrackDay saved, initial;
  final VoidCallback onSaved;

  @override
  State<_CycleDayEditor> createState() => _CycleDayEditorState();
}

class _CycleDayEditorState extends State<_CycleDayEditor> {
  late TrackDay _entry = widget.initial;
  bool _failed = false;

  void _save() {
    try {
      widget.store.saveCycleDay(widget.date, _entry);
    } on Object {
      setState(() => _failed = true);
      return;
    }
    widget.onSaved();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            DateFormat.yMMMMEEEEd(s.localeName).format(widget.date),
            style: _title.copyWith(color: context.palette.pink),
          ),
          const SizedBox(height: 6),
          if (widget.initial != widget.saved)
            Text(
              s.privateDraft,
              style: _caption(context).copyWith(color: context.palette.accent),
            )
          else if (!widget.initial.hasCycleData)
            Visibility(
              visible: !_entry.hasCycleData,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Text(s.privateNoData, style: _caption(context)),
            ),
          const SizedBox(height: 16),
          CycleCheckInFields(
            keyPrefix: 'private-',
            entry: _entry,
            onChanged: (value) => setState(() {
              _entry = value;
              _failed = false;
            }),
          ),
          const SizedBox(height: 16),
          Text(s.privateOnly, style: _caption(context)),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                s.saveError,
                style: _caption(context).copyWith(color: context.palette.pink),
              ),
            ),
          const SizedBox(height: 14),
          FilledButton(
            key: const ValueKey('cycle-day-save'),
            style: _button(context),
            onPressed: _entry != widget.saved || _entry != widget.initial
                ? _save
                : null,
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}
