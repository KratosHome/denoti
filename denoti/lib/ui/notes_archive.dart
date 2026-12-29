import 'package:intl/intl.dart' show DateFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'notes_dates.dart';

/// A view over calendar links. Browsing it never changes a note's folder.
class NotesArchive extends StatefulWidget {
  const NotesArchive({
    super.key,
    required this.counts,
    required this.day,
    required this.onDay,
    required this.oldestFirst,
    required this.onSort,
    required this.compact,
  });

  final Map<DateTime, int> counts;
  final DateTime day;
  final ValueChanged<DateTime> onDay;
  final bool oldestFirst;
  final VoidCallback onSort;
  final bool compact;

  @override
  State<NotesArchive> createState() => _NotesArchiveState();
}

class _Year {
  int total = 0;
  final months = <int, Map<int, int>>{};

  static Map<int, _Year> group(Map<DateTime, int> counts) {
    final years = <int, _Year>{};
    for (final entry in counts.entries) {
      if (entry.value <= 0) continue;
      final date = entry.key;
      final year = years[date.year] ??= _Year();
      final days = year.months[date.month] ??= {};
      days[date.day] = (days[date.day] ?? 0) + entry.value;
      year.total += entry.value;
    }
    return years;
  }
}

class _NotesArchiveState extends State<NotesArchive> {
  late Map<int, _Year> _years = _Year.group(widget.counts);
  late int? _year = widget.day.year;
  late int? _month = widget.day.month;

  @override
  void didUpdateWidget(NotesArchive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.counts != oldWidget.counts) _years = _Year.group(widget.counts);
    if (!DateUtils.isSameDay(widget.day, oldWidget.day)) {
      _year = widget.day.year;
      _month = widget.day.month;
    }
  }

  Future<void> _calendar() async {
    final chosen = await pickNotesDate(
      context,
      widget.day,
      markedDays: {
        for (final entry in widget.counts.entries)
          if (entry.value > 0) entry.key.toIso8601String().split('T').first,
      },
    );
    if (mounted && chosen != null) widget.onDay(chosen);
  }

  Widget _header(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final sort = widget.oldestFirst ? s.notesSortOld : s.notesSortNew;
    final icon = Icon(
      widget.oldestFirst
          ? Icons.arrow_upward_rounded
          : Icons.arrow_downward_rounded,
      size: 19,
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(s.notesByDate, style: p.pageTitle(widget.compact ? 16 : 20)),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_years.isNotEmpty)
              if (widget.compact)
                IconButton(
                  key: const ValueKey('notes-archive-sort'),
                  tooltip: sort,
                  color: p.accent,
                  icon: icon,
                  onPressed: widget.onSort,
                )
              else
                Flexible(
                  child: TextButton.icon(
                    key: const ValueKey('notes-archive-sort'),
                    icon: icon,
                    label: Text(sort),
                    onPressed: widget.onSort,
                  ),
                ),
            IconButton(
              key: const ValueKey('notes-archive-calendar'),
              tooltip: s.calendar,
              color: p.accent,
              icon: const Icon(Icons.calendar_month_outlined, size: 21),
              onPressed: _calendar,
            ),
          ],
        ),
      ],
    );
  }

  List<int> _ordered(Iterable<int> keys) =>
      keys.toList()
        ..sort((a, b) => widget.oldestFirst ? a.compareTo(b) : b.compareTo(a));

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final keys = _ordered(_years.keys);
    final year = _year == null || _years.containsKey(_year)
        ? _year
        : keys.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context),
        if (keys.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              s.notesNoResults,
              style: TextStyle(color: context.palette.muted),
            ),
          ),
        for (final y in keys) ...[
          _row(
            id: 'year-$y',
            title: MaterialLocalizations.of(context).formatYear(DateTime(y)),
            count: _years[y]!.total,
            icon: Icons.folder_copy_outlined,
            open: y == year,
            depth: 0,
            onTap: () => setState(() {
              _year = y == year ? null : y;
              _month = y == widget.day.year ? widget.day.month : null;
            }),
          ),
          if (y == year) ..._months(y, _years[y]!.months),
        ],
      ],
    );
  }

  Iterable<Widget> _months(int year, Map<int, Map<int, int>> months) sync* {
    final locale = Strings.of(context).localeName;
    final keys = _ordered(months.keys);
    final month = _month == null || months.containsKey(_month)
        ? _month
        : keys.first;
    final format = DateFormat.MMMM(locale);
    for (final m in keys) {
      final days = months[m]!;
      yield _row(
        id: 'month-$year-$m',
        title: toBeginningOfSentenceCase(
          format.format(DateTime(year, m)),
          locale,
        ),
        count: days.values.reduce((a, b) => a + b),
        icon: month == m ? Icons.folder_open_outlined : Icons.folder_outlined,
        open: month == m,
        depth: 1,
        onTap: () => setState(() {
          _year = year;
          _month = month == m ? null : m;
        }),
      );
      if (month != m) continue;
      final dates = [for (final d in _ordered(days.keys)) DateTime(year, m, d)];
      if (widget.compact) {
        final format = DateFormat.MMMMd(locale);
        for (final date in dates) {
          yield _row(
            id: 'day-${date.toIso8601String().split('T').first}',
            title: format.format(date),
            count: days[date.day]!,
            date: date,
            icon: Icons.calendar_month_outlined,
            depth: 2,
            onTap: () => widget.onDay(date),
          );
        }
      } else {
        final weekday = MediaQuery.textScalerOf(context).scale(16) >= 24
            ? DateFormat.E(locale)
            : DateFormat.EEEE(locale);
        yield Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Material(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(context.palette.radius),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final date in dates) ...[
                  if (date != dates.first)
                    const Divider(indent: 70, endIndent: 12, height: 1),
                  _day(date, days[date.day]!, weekday),
                ],
              ],
            ),
          ),
        );
      }
    }
  }

  Widget _day(DateTime date, int count, DateFormat weekday) {
    final p = context.palette;
    final s = Strings.of(context);
    final local = MaterialLocalizations.of(context);
    final selected = DateUtils.isSameDay(widget.day, date);
    final today = DateUtils.isSameDay(JournalClock.now(), date);
    final title = toBeginningOfSentenceCase(
      weekday.format(date).replaceAll('ʼ', '’'),
      s.localeName,
    );
    final info = '${s.notes} · ${local.formatDecimal(count)}';
    return Semantics(
      selected: selected,
      button: true,
      label: local.formatFullDate(date),
      value: today ? '$info · ${s.today}' : info,
      child: InkWell(
        key: ValueKey(
          'notes-archive-day-${date.toIso8601String().split('T').first}',
        ),
        onTap: () => widget.onDay(date),
        child: ExcludeSemantics(
          child: ListTile(
            minTileHeight: 72,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: selected ? p.accent : p.softAccent,
                borderRadius: BorderRadius.circular(p.dateRadius),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  local.formatDecimal(date.day),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: selected ? p.onAccent : p.accent,
                  ),
                ),
              ),
            ),
            title: Text(
              title,
              style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
            ),
            subtitle: Text(
              today ? '$info · ${s.today}' : info,
              style: TextStyle(color: p.muted),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: p.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _row({
    required String id,
    required String title,
    required int count,
    required IconData icon,
    required int depth,
    required VoidCallback onTap,
    bool? open,
    DateTime? date,
  }) {
    final p = context.palette;
    final local = MaterialLocalizations.of(context);
    final selected = DateUtils.isSameDay(widget.day, date);
    final compact = widget.compact;
    final chevron = Icon(
      open == true ? Icons.expand_more_rounded : Icons.chevron_right_rounded,
      size: compact ? 18 : 20,
      color: p.muted,
    );
    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : 6),
      child: Material(
        color: compact
            ? (selected ? p.softAccent : Colors.transparent)
            : p.surface,
        borderRadius: BorderRadius.circular(compact ? 12 : 14),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          expanded: open,
          selected: date == null ? null : selected,
          child: InkWell(
            key: ValueKey('notes-archive-$id'),
            onTap: onTap,
            child: Container(
              constraints: BoxConstraints(minHeight: compact ? 44 : 52),
              padding: EdgeInsetsDirectional.fromSTEB(
                compact ? 6 + depth * 16 : 12,
                6,
                10,
                6,
              ),
              child: Row(
                children: [
                  if (compact)
                    SizedBox(width: 20, child: open == null ? null : chevron),
                  Icon(
                    icon,
                    size: compact ? 18 : 21,
                    color: !selected && date != null ? p.muted : p.accent,
                  ),
                  SizedBox(width: compact ? 6 : 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: compact ? 14 : 16,
                        fontWeight: FontWeight.w700,
                        color: selected ? p.accent : p.text,
                      ),
                    ),
                  ),
                  Text(
                    local.formatDecimal(count),
                    style: TextStyle(
                      fontSize: 13,
                      color: selected ? p.accent : p.muted,
                    ),
                  ),
                  if (!compact) chevron,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
