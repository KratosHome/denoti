import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'area_card.dart';
import 'area_style.dart';
import 'journal_integer.dart';
import 'sync_editor.dart';

part 'counter_editor.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 14, height: 1.4);
const _title = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);

Future<void> showCounterHistory(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  DateTime? initialDay,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final s = Strings.of(context);
  final TrackerSettings settings;
  try {
    settings = store.trackerSettings;
  } on Object {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(s.readError)));
    return;
  }
  if (!settings.counter) return;
  await showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 520),
    backgroundColor: context.palette.background,
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.counterStats,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  key: const ValueKey('counter-close'),
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(context),
                  style: IconButton.styleFrom(
                    backgroundColor: context.palette.surface,
                    foregroundColor: context.palette.muted,
                  ),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Flexible(child: _History(store, onChanged, initialDay)),
          ],
        ),
      ),
    ),
  );
}

enum _Span { week, month, year }

class _History extends StatefulWidget {
  const _History(this.store, this.onChanged, this.initialDay);
  final VoidCallback onChanged;
  final DateTime? initialDay;
  final JournalStore store;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  final _today = DateUtils.dateOnly(JournalClock.now());
  late DateTime _day = widget.initialDay ?? _today;
  _Span _span = _Span.month;
  bool _failed = false;
  bool _enabled = true;
  late String _emoji;
  late Map<DateTime, int> _counts, _moods, _drafts;

  @override
  void initState() {
    super.initState();
    syncUpdates(widget.store).addListener(_refresh);
    _read();
  }

  @override
  void dispose() {
    syncUpdates(widget.store).removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    setState(_read);
    if (!_failed && !_enabled && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  void _read() {
    // Include the edges of weeks crossing New Year. Only keep numbers here.
    final first = DateTime(_day.year - 1, 12, 26);
    final yearEnd = DateTime(_day.year + 1, 1, 6);
    final last = yearEnd.isAfter(_today) ? _today : yearEnd;
    try {
      final settings = widget.store.trackerSettings;
      _enabled = settings.counter;
      _emoji = settings.emoji;
      _counts = {
        for (final e in widget.store.readTracking(first, last).entries)
          if (e.value.count > 0) e.key: e.value.count,
      };
      _drafts = {
        for (final e in widget.store.readTrackingDrafts(first, last).entries)
          if (e.value.count != (_counts[e.key] ?? 0)) e.key: e.value.count,
      };
      _moods = {
        for (final e in widget.store.readBetween(first, last).entries)
          if (e.value.mood case final int mood) e.key: mood,
      };
      _failed = false;
    } on Object {
      _failed = true;
    }
  }

  void _move(int delta) {
    final last = DateTime(_day.year, _day.month + delta + 1, 0);
    setState(() {
      final year = _day.year;
      _day = last.isAfter(_today) ? _today : last;
      if (year != _day.year) _read();
    });
  }

  Future<void> _edit() => withSyncEditor(widget.store, _editDay);

  Future<void> _editDay() async {
    final s = Strings.of(context);
    final store = widget.store;
    final day = _day;
    final int saved, value;
    try {
      if (!store.trackerSettings.counter) return;
      saved = store.readTracking(day, day)[day]?.count ?? 0;
      value = store.readDraft(day)?.tracking.count ?? saved;
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.readError)));
      return;
    }
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.palette.background,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (context) => _CounterEditor(
        day: day,
        initial: value,
        hasDraft: value != saved,
        emoji: _emoji,
        onSave: (count) => store.saveCounter(day, count),
      ),
    );
    if (changed == true && mounted) {
      setState(_read);
      widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    if (_failed) {
      return SingleChildScrollView(
        child: Column(
          children: [
            Text(s.readError),
            TextButton(onPressed: () => setState(_read), child: Text(s.retry)),
          ],
        ),
      );
    }
    if (!_enabled) return const SizedBox.shrink();
    final number = NumberFormat.decimalPattern(s.localeName);
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 6,
            children: [
              for (final span in _Span.values)
                Expanded(
                  child: Semantics(
                    selected: span == _span,
                    child: FilledButton(
                      key: ValueKey('counter-${span.name}'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 10,
                        ),
                        minimumSize: const Size(0, 44),
                        backgroundColor: span == _span
                            ? context.palette.pink
                            : context.palette.surface,
                        foregroundColor: span == _span
                            ? context.palette.onAccent
                            : context.palette.muted,
                      ),
                      onPressed: () => setState(() => _span = span),
                      child: Text(switch (span) {
                        _Span.week => s.week,
                        _Span.month => s.month,
                        _Span.year => s.year,
                      }, textAlign: TextAlign.center),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _summary(s, number),
          const SizedBox(height: 10),
          _calendar(s, number),
        ],
      ),
    );
  }

  Widget _summary(Strings s, NumberFormat number) {
    final offset =
        (_day.weekday - MaterialLocalizations.of(context).firstDayOfWeekIndex) %
        7;
    final (start, end) = switch (_span) {
      _Span.week => (
        DateUtils.addDaysToDate(_day, -offset),
        DateUtils.addDaysToDate(_day, 6 - offset),
      ),
      _Span.month => (
        DateTime(_day.year, _day.month),
        DateTime(_day.year, _day.month + 1, 0),
      ),
      _Span.year => (DateTime(_day.year), DateTime(_day.year, 12, 31)),
    };
    bool inRange(DateTime d) =>
        !d.isBefore(start) && !d.isAfter(end) && !d.isAfter(_today);
    final counts = _counts.entries.where((e) => inRange(e.key)).toList();
    final total = counts.fold(0, (sum, e) => sum + e.value);
    final withEvents = <int>[], withoutEvents = <int>[];
    for (final e in _moods.entries) {
      if (!inRange(e.key)) continue;
      (_counts.containsKey(e.key) ? withEvents : withoutEvents).add(e.value);
    }
    final date = DateFormat.yMMMd(s.localeName);
    final title = switch (_span) {
      _Span.week => '${date.format(start)} – ${date.format(end)}',
      _Span.month => DateFormat.yMMMM(s.localeName).format(start),
      _Span.year => DateFormat.y(s.localeName).format(start),
    };
    return JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: _title, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Row(
            children: [
              _metric(s.totalCount, '$_emoji ${number.format(total)}'),
              _metric(s.activeDays, number.format(counts.length)),
            ],
          ),
          if (counts.isEmpty) ...[
            const SizedBox(height: 10),
            Text(
              s.noEvents,
              style: _caption(context),
              textAlign: TextAlign.center,
            ),
          ],
          if (withEvents.isNotEmpty && withoutEvents.isNotEmpty) ...[
            Divider(height: 24, color: context.palette.border),
            Text(s.averageMood, style: _title),
            _average(s.withEvents, withEvents, s.localeName),
            _average(s.withoutEvents, withoutEvents, s.localeName),
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, String value) => Expanded(
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: _title.copyWith(color: context.palette.pink, fontSize: 24),
          ),
        ),
        Text(label, style: _caption(context), textAlign: TextAlign.center),
      ],
    ),
  );

  Widget _average(String label, List<int> moods, String locale) {
    final average = moods.reduce((a, b) => a + b) / moods.length;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: Text(label, style: _caption(context))),
          FaceIcon(average.round(), color: context.palette.pink, size: 20),
          Text(NumberFormat('0.0', locale).format(average), style: _title),
        ],
      ),
    );
  }

  Widget _calendar(Strings s, NumberFormat number) {
    final first = DateTime(_day.year, _day.month);
    final last = DateTime(_day.year, _day.month + 1, 0);
    final leading = DateUtils.firstDayOffset(
      first.year,
      first.month,
      MaterialLocalizations.of(context),
    );
    final weekday = DateFormat.E(s.localeName);
    final date = DateFormat.yMMMd(s.localeName);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMMMM(s.localeName).format(first),
                style: _title,
              ),
            ),
            IconButton(
              key: const ValueKey('counter-prev'),
              tooltip: s.previousMonth,
              onPressed: first.year == 1 && first.month == 1
                  ? null
                  : () => _move(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              key: const ValueKey('counter-next'),
              tooltip: s.nextMonth,
              onPressed: last.isBefore(_today) ? () => _move(1) : null,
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
                    padding: const EdgeInsets.fromLTRB(2, 0, 2, 6),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          weekday.format(
                            DateUtils.addDaysToDate(first, i - leading),
                          ),
                          style: _caption(context),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            for (var row = 1 - leading; row <= last.day; row += 7)
              TableRow(
                children: [
                  for (var n = row; n < row + 7; n++)
                    if (n < 1 || n > last.day)
                      const SizedBox.shrink()
                    else
                      _cell(DateTime(first.year, first.month, n), date, number),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            key: const ValueKey('counter-edit'),
            onTap: _edit,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(date.format(_day), style: _title),
            subtitle: Text(
              _drafts.containsKey(_day)
                  ? '${s.draft} · $_emoji ×${number.format(_drafts[_day])}'
                  : _counts.containsKey(_day)
                  ? '$_emoji ×${number.format(_counts[_day])}'
                  : s.privateNoData,
              style: _drafts.containsKey(_day)
                  ? _caption(context).copyWith(color: context.palette.gold)
                  : _caption(context),
            ),
            trailing: Icon(
              Icons.edit_outlined,
              color: context.palette.pink,
              semanticLabel: s.editCounter,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(s.privateCounterHint, style: _caption(context)),
      ],
    );
  }

  Widget _cell(DateTime day, DateFormat date, NumberFormat number) {
    final selected = day == _day;
    final enabled = !day.isAfter(_today);
    final draft = _drafts.containsKey(day);
    final count = _drafts[day] ?? _counts[day];
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: date.format(day),
      value: count == null
          ? null
          : [
              if (draft) Strings.of(context).draft,
              _emoji,
              number.format(count),
            ].join(' '),
      child: Material(
        color: selected ? context.palette.pink : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: ValueKey('counter-day-${day.day}'),
          borderRadius: radius,
          onTap: enabled ? () => setState(() => _day = day) : null,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 44,
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        number.format(day.day),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? context.palette.onAccent
                              : enabled
                              ? context.palette.text
                              : context.palette.faint,
                        ),
                      ),
                      Text(
                        count == null
                            ? ''
                            : '${draft ? '• ' : ''}×${number.format(count)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? context.palette.onAccent
                              : draft
                              ? context.palette.gold
                              : context.palette.pink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
