import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart';
import 'area_style.dart';

TextStyle _label(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontWeight: FontWeight.w600);
TextStyle _caption(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 12, height: 1.4);

class CycleCard extends StatelessWidget {
  const CycleCard({
    super.key,
    required this.store,
    required this.day,
    required this.today,
    required this.periods,
    required this.settings,
    required this.entry,
    required this.onChanged,
    required this.onPeriodsChanged,
    required this.onHistory,
    required this.onEdit,
  });

  final JournalStore store;
  final DateTime day, today;
  final List<Period> periods;
  final TrackerSettings settings;
  final TrackDay entry;
  final ValueChanged<TrackDay> onChanged;
  final VoidCallback onPeriodsChanged, onHistory, onEdit;

  // Period dates belong to the timeline. Only daily details go into the draft.
  Future<void> _mark(BuildContext context, Period? open) async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(open == null ? s.periodStart : s.periodEnd),
        content: Text(
          '${open == null ? s.startDate : s.endDate} · ${DateFormat.yMMMMd(s.localeName).format(day)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('cycle-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      store.putPeriod(
        open == null ? Period(start: day) : Period(start: open.start, end: day),
        replacing: open?.start,
      );
    } on Object catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error is ArgumentError ? s.periodOverlap : s.saveError),
        ),
      );
      return;
    }
    onPeriodsChanged();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final anchor = periods.reversed
        .where((p) => dayDistance(p.start, day) >= 0)
        .firstOrNull;
    final inPeriod = anchor?.contains(day) ?? false;
    final open = inPeriod && anchor?.end == null ? anchor : null;
    // Opening a new range before an existing one would overlap it. In that
    // case the history editor can accept both dates at once.
    final canStart =
        periods.isEmpty ||
        (periods.last.end != null && dayDistance(periods.last.end!, day) > 0);
    final canMark = dayDistance(day, today) >= 0 && (canStart || open != null);
    final (actionKey, actionLabel) = switch ((canMark, open)) {
      (false, _) => ('cycle-history', s.periodHistory),
      (true, null) => ('cycle-start', s.periodStart),
      (true, _) => ('cycle-end', s.periodEnd),
    };
    final isToday = dayDistance(today, day) == 0;
    final estimate = isToday ? nextPeriod(periods, settings) : null;
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMMd(s.localeName);
    return JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.palette.pink.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.local_florist_rounded,
                  size: 19,
                  color: context.palette.pink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.cycle,
                      style: TextStyle(
                        color: context.palette.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (anchor != null)
                      Text(
                        '${inPeriod ? s.periodDay : s.cycleDay} · ${number.format(dayDistance(anchor.start, day) + 1)}',
                        style: _caption(context).copyWith(
                          color: context.palette.pink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              if (canMark)
                IconButton(
                  key: const ValueKey('cycle-history'),
                  tooltip: s.periodHistory,
                  color: context.palette.muted,
                  onPressed: onHistory,
                  icon: const Icon(Icons.calendar_month_outlined, size: 21),
                ),
              IconButton(
                key: const ValueKey('cycle-edit'),
                tooltip: s.privateTrackers,
                color: context.palette.muted,
                onPressed: onEdit,
                icon: const Icon(Icons.tune_rounded, size: 21),
              ),
            ],
          ),
          if (estimate != null &&
              dayDistance(today, estimate) >= (open == null ? 0 : 1)) ...[
            const SizedBox(height: 6),
            Text(
              '${s.estimatedStart} · ${date.format(estimate)}',
              style: _label(context),
            ),
            Text(s.estimateHint, style: _caption(context)),
          ] else if (isToday && estimate != null && open == null) ...[
            const SizedBox(height: 6),
            Text(s.cycleMissed, style: _caption(context)),
          ],
          const SizedBox(height: 10),
          FilledButton(
            key: ValueKey(actionKey),
            onPressed: canMark ? () => _mark(context, open) : onHistory,
            style: FilledButton.styleFrom(
              foregroundColor: context.palette.pink,
              backgroundColor: context.palette.pink.withValues(alpha: .12),
              minimumSize: const Size.fromHeight(44),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(actionLabel, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 12),
          CycleCheckInFields(entry: entry, onChanged: onChanged),
          const SizedBox(height: 4),
          Text(s.cycleDayHint, style: _caption(context)),
        ],
      ),
    );
  }
}

class CycleCheckInFields extends StatelessWidget {
  const CycleCheckInFields({
    super.key,
    required this.entry,
    required this.onChanged,
    this.keyPrefix = '',
  });

  final TrackDay entry;
  final ValueChanged<TrackDay> onChanged;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _choices(
          context,
          'flow',
          s.flow,
          [s.lightFlow, s.mediumFlow, s.heavyFlow],
          entry.flow,
          (value) => onChanged(entry.copyWith(flow: value)),
        ),
        const SizedBox(height: 6),
        _choices(
          context,
          'feeling',
          s.feeling,
          [s.mood2, s.mood3, s.mood4],
          entry.feeling,
          (value) => onChanged(entry.copyWith(feeling: value)),
        ),
        const SizedBox(height: 10),
        Text(s.symptoms, style: _label(context)),
        Wrap(
          spacing: 6,
          children: [
            _symptom(
              context,
              'pain',
              s.pain,
              entry.pain,
              (v) => entry.copyWith(pain: v),
            ),
            _symptom(
              context,
              'tired',
              s.tired,
              entry.tired,
              (v) => entry.copyWith(tired: v),
            ),
            _symptom(
              context,
              'bloating',
              s.bloating,
              entry.bloating,
              (v) => entry.copyWith(bloating: v),
            ),
          ],
        ),
      ],
    );
  }

  Widget _choices(
    BuildContext context,
    String id,
    String label,
    List<String> options,
    int selected,
    ValueChanged<int> onSelect,
  ) {
    // The three feeling icons represent levels 2, 3 and 4 of the day scale.
    final accent = id == 'flow'
        ? context.palette.pink
        : context.palette.mood(selected + 1);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        Text(label, style: _label(context)),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            for (int i = 1; i <= options.length; i++)
              IconButton(
                key: ValueKey('$keyPrefix$id-$i'),
                tooltip: '$label · ${options[i - 1]}',
                isSelected: i == selected,
                onPressed: () => onSelect(i == selected ? 0 : i),
                style: IconButton.styleFrom(
                  fixedSize: const Size(54, 44),
                  padding: EdgeInsets.zero,
                  backgroundColor: i == selected
                      ? accent
                      : context.palette.raised,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  side: BorderSide(
                    color: i == selected ? accent : context.palette.border,
                  ),
                ),
                icon: id == 'flow'
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int n = 0; n < i; n++)
                            Icon(
                              Icons.water_drop_rounded,
                              size: 15,
                              color: i == selected
                                  ? context.palette.onAccent
                                  : accent,
                            ),
                        ],
                      )
                    : FaceIcon(
                        i + 1,
                        color: i == selected
                            ? context.palette.onAccent
                            : context.palette.muted,
                        size: 25,
                      ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _symptom(
    BuildContext context,
    String id,
    String label,
    bool selected,
    TrackDay Function(bool) update,
  ) => FilterChip(
    key: ValueKey('${keyPrefix}symptom-$id'),
    label: Text(label),
    selected: selected,
    backgroundColor: context.palette.field,
    selectedColor: context.palette.pink.withValues(alpha: .14),
    checkmarkColor: context.palette.pink,
    labelStyle: _label(
      context,
    ).copyWith(color: selected ? context.palette.pink : context.palette.muted),
    side: BorderSide(
      color: selected ? context.palette.pink : context.palette.border,
    ),
    onSelected: (v) => onChanged(update(v)),
  );
}
