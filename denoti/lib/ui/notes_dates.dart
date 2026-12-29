import 'package:intl/intl.dart' show DateFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart' show Area;
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard;
import 'area_style.dart';
import 'journal_clock.dart';

final _first = DateTime(1);
final _last = DateTime(9999, 12, 31);

class NotesDateHeader extends StatelessWidget {
  const NotesDateHeader({
    super.key,
    required this.day,
    required this.onDay,
    required this.markedDays,
    required this.areas,
    required this.areaId,
    required this.onArea,
    this.trailing,
  });

  final DateTime day;
  final ValueChanged<DateTime> onDay;
  final Set<String> markedDays;
  final List<Area> areas;
  final String? areaId;
  final ValueChanged<String?> onArea;
  final Widget? trailing;

  Future<void> _pickDate(BuildContext context) async {
    final chosen = await pickNotesDate(context, day, markedDays: markedDays);
    if (chosen != null && context.mounted) onDay(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final local = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(JournalClock.now());
    final start = DateUtils.addDaysToDate(
      day,
      -((day.weekday - local.firstDayOfWeekIndex) % 7),
    );
    final end = DateUtils.addDaysToDate(start, 6);
    final short = DateFormat.E(s.localeName);
    final long = DateFormat.yMMMMEEEEd(s.localeName);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final target = Theme.of(context).platform == TargetPlatform.android
        ? 48.0
        : 44.0;
    final button = IconButton.styleFrom(
      minimumSize: Size.square(target),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final textButton = TextButton.styleFrom(
      minimumSize: Size(target, target),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 5),
    );

    void step(bool forward) {
      if (forward ? !end.isBefore(_last) : !start.isAfter(_first)) return;
      final next = DateUtils.addDaysToDate(day, forward ? 7 : -7);
      onDay(
        next.isAfter(_last)
            ? _last
            : next.isBefore(_first)
            ? _first
            : next,
      );
    }

    String label(DateFormat format) => toBeginningOfSentenceCase(
      format.format(day).replaceAll('ʼ', '’'),
      s.localeName,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final compact = width < 440 * scale;
        final narrow = width < 330 * scale;
        final month = TextButton(
          key: const ValueKey('notes-pick-date'),
          onPressed: () => _pickDate(context),
          style: textButton.copyWith(
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!narrow) ...[
                const Icon(Icons.calendar_month_outlined, size: 18),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label(DateFormat.yMMMM(s.localeName)),
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(Icons.expand_more_rounded, size: 18),
            ],
          ),
        );
        final split = width < 260 * scale;
        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (narrow && !split)
              IconButton(
                key: const ValueKey('notes-today'),
                tooltip: s.today,
                style: button,
                color: palette.accent,
                icon: const Icon(Icons.today_outlined, size: 20),
                onPressed: () => onDay(DateUtils.dateOnly(JournalClock.now())),
              )
            else
              Flexible(
                child: TextButton(
                  key: const ValueKey('notes-today'),
                  style: textButton,
                  onPressed: () =>
                      onDay(DateUtils.dateOnly(JournalClock.now())),
                  child: Text(s.today),
                ),
              ),
            IconButton(
              key: const ValueKey('notes-prev-week'),
              tooltip: s.planPrevWeek,
              style: button,
              color: palette.accent,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: start.isAfter(_first) ? () => step(false) : null,
            ),
            IconButton(
              key: const ValueKey('notes-next-week'),
              tooltip: s.planNextWeek,
              style: button,
              color: palette.accent,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: end.isBefore(_last) ? () => step(true) : null,
            ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JournalCard(
              padding: const EdgeInsets.fromLTRB(5, 2, 5, 8),
              child: Column(
                children: [
                  if (split) ...[
                    month,
                    actions,
                  ] else
                    Row(
                      children: [
                        Expanded(child: month),
                        actions,
                      ],
                    ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragEnd: (drag) {
                      final speed = drag.primaryVelocity ?? 0;
                      if (speed.abs() > 80) step(rtl ? speed > 0 : speed < 0);
                    },
                    child: Row(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: _dayCell(
                              context,
                              DateUtils.addDaysToDate(start, i),
                              selectedDay: day,
                              today: today,
                              markedDays: markedDays,
                              onDay: onDay,
                              long: long,
                              short: short,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  label(
                    compact
                        ? DateFormat.MMMMd(s.localeName)
                        : DateFormat.MMMMEEEEd(s.localeName),
                  ),
                  key: const ValueKey('notes-selected-date'),
                  style: palette.pageTitle(compact ? 16 : 18),
                ),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [_areaFilter(context, target), ?trailing],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _areaFilter(BuildContext context, double target) {
    final s = Strings.of(context);
    final p = context.palette;
    final options = {
      '': s.calendarAll,
      for (final area in areas)
        if (area.id != 'cycle') area.id: areaTitle(s, area),
    };
    final title = options[areaId] ?? s.calendarAll;
    return PopupMenuButton<String>(
      key: const ValueKey('notes-area-filter'),
      tooltip: s.calendarFilter,
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(p.radius),
      ),
      onSelected: (id) => onArea(id.isEmpty ? null : id),
      itemBuilder: (context) => [
        for (final option in options.entries)
          CheckedPopupMenuItem(
            key: ValueKey('notes-filter-${option.key}'),
            checked: option.key == (areaId ?? ''),
            value: option.key,
            child: Text(option.value),
          ),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: target),
        child: Center(
          widthFactor: 1,
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(11, 7, 7, 7),
            decoration: BoxDecoration(
              color: areaId == null ? p.surface : p.softAccent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.layers_outlined, size: 16, color: p.muted),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.text,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, size: 18, color: p.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _dayCell(
  BuildContext context,
  DateTime date, {
  required DateTime selectedDay,
  required DateTime today,
  required Set<String> markedDays,
  required ValueChanged<DateTime> onDay,
  required DateFormat long,
  DateFormat? short,
  bool outsideMonth = false,
}) {
  if (date.isBefore(_first) || date.isAfter(_last)) {
    return const SizedBox.shrink();
  }
  final p = context.palette;
  final selected = DateUtils.isSameDay(selectedDay, date);
  final key = date.toIso8601String().split('T').first;
  final marked = markedDays.contains(key);
  final radius = BorderRadius.circular(p.dateRadius);
  final foreground = selected
      ? p.onAccent
      : date == today
      ? p.accent
      : outsideMonth
      ? p.muted
      : p.text;
  final prefix = short == null ? 'calendar' : 'day';
  Widget label(String text, Color color, double size) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
  return Semantics(
    label: long.format(date),
    button: true,
    selected: selected,
    value: marked ? Strings.of(context).notes : null,
    child: InkWell(
      key: ValueKey('notes-$prefix-$key'),
      borderRadius: radius,
      onTap: () => onDay(date),
      child: ExcludeSemantics(
        child: Center(
          child: Ink(
            width: short == null ? 46 : 64,
            decoration: BoxDecoration(
              color: selected ? p.accent : null,
              borderRadius: radius,
            ),
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (short != null)
                  label(
                    toBeginningOfSentenceCase(short.format(date)),
                    selected ? p.onAccent : p.muted,
                    12,
                  ),
                label(
                  MaterialLocalizations.of(context).formatDecimal(date.day),
                  foreground,
                  17,
                ),
                const SizedBox(height: 3),
                SizedBox.square(
                  dimension: 5,
                  child: marked
                      ? DecoratedBox(
                          key: ValueKey(
                            short == null
                                ? 'notes-calendar-dot-$key'
                                : 'notes-dot-$key',
                          ),
                          decoration: BoxDecoration(
                            color: selected ? p.onAccent : p.mint,
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<DateTime?> pickNotesDate(
  BuildContext context,
  DateTime day, {
  Set<String> markedDays = const {},
}) {
  FocusScope.of(context).unfocus();
  final calendar = _NotesCalendar(day, markedDays);
  final background = context.palette.surface;
  if (MediaQuery.sizeOf(context).width < 600) {
    return showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: background,
      useSafeArea: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => SafeArea(top: false, child: calendar),
    );
  }
  return showDialog<DateTime>(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: background,
      child: SizedBox(width: 416, child: calendar),
    ),
  );
}

class _NotesCalendar extends StatefulWidget {
  const _NotesCalendar(this.day, this.markedDays);
  final DateTime day;
  final Set<String> markedDays;

  @override
  State<_NotesCalendar> createState() => _NotesCalendarState();
}

class _NotesCalendarState extends State<_NotesCalendar> {
  late DateTime month = DateTime(widget.day.year, widget.day.month);
  bool choosingYear = false;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final today = DateUtils.dateOnly(JournalClock.now());
    final short = DateFormat.E(s.localeName);
    final long = DateFormat.yMMMMEEEEd(s.localeName);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = DateUtils.firstDayOffset(
      month.year,
      month.month,
      MaterialLocalizations.of(context),
    );
    final first = DateUtils.addDaysToDate(month, -offset);
    void select(DateTime date) => Navigator.pop(context, date);
    void step(int delta) =>
        setState(() => month = DateUtils.addMonthsToMonthDate(month, delta));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(child: Text(s.calendar, style: p.pageTitle(22))),
              IconButton(
                tooltip: s.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  key: const ValueKey('notes-calendar-year'),
                  style: TextButton.styleFrom(
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  onPressed: () => setState(() => choosingYear = !choosingYear),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          toBeginningOfSentenceCase(
                            DateFormat.yMMMM(s.localeName).format(month),
                            s.localeName,
                          ),
                          style: p.pageTitle(17),
                        ),
                      ),
                      Icon(
                        choosingYear
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                    ],
                  ),
                ),
              ),
              if (!choosingYear) ...[
                IconButton(
                  key: const ValueKey('notes-calendar-prev'),
                  tooltip: s.previousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: month.isAfter(_first) ? () => step(-1) : null,
                ),
                IconButton(
                  key: const ValueKey('notes-calendar-next'),
                  tooltip: s.nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed:
                      month.year == _last.year && month.month == _last.month
                      ? null
                      : () => step(1),
                ),
              ],
            ],
          ),
          if (choosingYear)
            SizedBox(
              height: 300,
              child: YearPicker(
                firstDate: _first,
                lastDate: _last,
                selectedDate: month,
                onChanged: (date) => setState(() {
                  month = DateTime(date.year, month.month);
                  choosingYear = false;
                }),
              ),
            )
          else ...[
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          short.format(DateUtils.addDaysToDate(first, i)),
                          style: TextStyle(
                            color: p.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (var row = 0; row < days + offset; row += 7)
              Row(
                children: [
                  for (var i = row; i < row + 7; i++)
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: _dayCell(
                          context,
                          DateUtils.addDaysToDate(first, i),
                          selectedDay: widget.day,
                          today: today,
                          markedDays: widget.markedDays,
                          onDay: select,
                          long: long,
                          outsideMonth: i < offset || i >= days + offset,
                        ),
                      ),
                    ),
                ],
              ),
          ],
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: p.mint),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(s.notes, style: TextStyle(color: p.muted)),
                    ),
                  ],
                ),
                FilledButton.tonal(
                  key: const ValueKey('notes-calendar-today'),
                  onPressed: () =>
                      select(DateUtils.dateOnly(JournalClock.now())),
                  child: Text(s.today),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
