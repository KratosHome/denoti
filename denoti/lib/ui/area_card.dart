import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../health/health_summary.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'area_style.dart';
import 'health_labels.dart';
import 'journal_integer.dart';
import 'native_services.dart';
import 'sync_editor.dart';
import 'work_timer.dart';

part 'area_inputs.dart';

const _title = TextStyle(fontWeight: FontWeight.w700, fontSize: 17);

class JournalCard extends StatelessWidget {
  const JournalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: context.palette.panelDecoration,
    child: Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(context.palette.radius),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class RatingRow extends StatelessWidget {
  const RatingRow({
    super.key,
    required this.scale,
    required this.rating,
    required this.onChanged,
    this.area,
    this.keyPrefix,
  });
  final AreaScale scale;
  final int? rating;
  final ValueChanged<int?> onChanged;
  final Area? area;
  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    final hearts = scale == AreaScale.hearts;
    final inactiveText = scale == AreaScale.points
        ? palette.text
        : palette.muted;
    final shape = BorderRadius.circular(hearts ? 14 : 32);
    final animation = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 145);
    final count = scale.maxRating;
    final numbers = NumberFormat.decimalPattern(s.localeName);
    final big = area == null;
    final size = big ? 52.0 : 44.0;
    final inactiveFill = big && palette != AppTheme.matcha
        ? Colors.transparent
        : palette.raised;
    final title = big ? s.mood : areaTitle(s, area!);
    final prefix = keyPrefix ?? (big ? 'mood' : 'area-${area!.id}');
    final options = <Widget>[];
    for (int i = 1; i <= count; i++) {
      final value = i;
      final selected = value == rating;
      final text = ratingLabel(s, scale, value, areaId: area?.id);
      final label = big ? text : '$title · $text';
      final active = ratingColor(palette, scale, value);
      final activeText = hearts ? active : palette.onAccent;
      final activeFill = hearts ? active.withValues(alpha: .12) : active;
      final fg = selected ? activeText : inactiveText;
      final fill = selected ? activeFill : inactiveFill;
      final option = Semantics(
        selected: selected,
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: InkWell(
            key: ValueKey(big ? '$prefix-$value' : '$prefix-rate-$value'),
            borderRadius: shape,
            onTap: () => onChanged(selected ? null : value),
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: shape,
                  border: big && selected
                      ? Border.all(color: active.withValues(alpha: .65))
                      : null,
                ),
                child: AnimatedContainer(
                  duration: animation,
                  margin: big ? const EdgeInsets.all(2) : null,
                  decoration: BoxDecoration(
                    borderRadius: shape,
                    border: hearts && selected
                        ? Border.all(color: active)
                        : null,
                    color: fill,
                    boxShadow: selected && !hearts
                        ? [
                            BoxShadow(
                              color: active.withValues(
                                alpha: palette.light ? .17 : .25,
                              ),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  padding: hearts
                      ? const EdgeInsets.symmetric(horizontal: 8, vertical: 9)
                      : null,
                  constraints: hearts
                      ? const BoxConstraints(minHeight: 44)
                      : null,
                  child: switch (scale) {
                    AreaScale.faces => FaceIcon(
                      value,
                      color: fg,
                      size: big ? (selected ? 31 : 30) : 26,
                    ),
                    AreaScale.points => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        numbers.format(value),
                        style: _title.copyWith(color: fg),
                      ),
                    ),
                    AreaScale.hearts => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          value == 1
                              ? Icons.heart_broken_outlined
                              : (selected
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded),
                          size: 20,
                          color: fg,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: fg,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  },
                ),
              ),
            ),
          ),
        ),
      );
      if (hearts) {
        if (i > 1) options.add(const SizedBox(width: 10));
        options.add(Expanded(child: option));
      } else {
        options.add(SizedBox.square(dimension: size, child: option));
      }
    }
    if (hearts) return Row(children: options);
    return LayoutBuilder(
      builder: (_, bounds) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: bounds.maxWidth >= size * count
              ? options
              : [
                  for (final w in options)
                    Expanded(
                      child: FittedBox(fit: BoxFit.scaleDown, child: w),
                    ),
                ],
        );
      },
    );
  }
}

class AreaCard extends StatefulWidget {
  const AreaCard({
    super.key,
    required this.area,
    required this.day,
    required this.entry,
    required this.onChanged,
    required this.onEdit,
    this.journalToday,
    this.onCheckpoint,
    this.counter,
    this.store,
    this.tasks,
    this.healthRecords,
    this.healthSummary,
    this.initialWork,
  });

  final JournalStore? store;
  final DayWorkSnapshot? initialWork;
  final Widget? tasks;
  final Widget? healthRecords;
  final HealthDaySummary? healthSummary;
  final Area area;
  final DateTime day;
  final DateTime? journalToday;
  final AreaEntry entry;
  final ValueChanged<AreaEntry> onChanged;
  final VoidCallback onEdit;
  final ValueChanged<AreaEntry>? onCheckpoint;
  final Widget? counter;

  @override
  State<AreaCard> createState() => _AreaCardState();
}

// Protect unapplied edits if the same entry is opened through Notes.
final _expandedArea = Expando<(DateTime, String)>();

bool isAreaBeingEdited(JournalStore store, DateTime day, String? areaId) =>
    _expandedArea[store] == (day, areaId);

class _AreaCardState extends State<AreaCard> {
  int _revision = 0;
  late AreaEntry _entry = widget.entry;
  ValueNotifier<HealthDaySummary?>? _editorSummary;

  @override
  void didUpdateWidget(AreaCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A sheet, including one opened before a resize, can replace the
    // initial values of the number and answer fields on this card.
    if (_entry != widget.entry) {
      _entry = widget.entry;
      _revision++;
    }
    final editor = _editorSummary;
    if (editor != null && oldWidget.healthSummary != widget.healthSummary) {
      // The editor is in a separate overlay, outside this build subtree.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _editorSummary == editor) {
          editor.value = widget.healthSummary;
        }
      });
    }
  }

  void _change(AreaEntry value) {
    // The keyboard and the next tap can both arrive before a rebuild.
    _entry = value;
    widget.onChanged(value);
  }

  Future<void> _expand() async {
    FocusScope.of(context).unfocus();
    // The card can be replaced when the window crosses the two-column
    // breakpoint. Its callbacks still belong to the day that opened the sheet.
    final card = widget;
    final store = card.store;
    final original = _entry;
    var draft = original;
    var checkpoint = original;
    Future<void> edit() async {
      if (store != null) _expandedArea[store] = (card.day, card.area.id);
      final summary = _editorSummary = ValueNotifier(card.healthSummary);
      try {
        final result = await showModalBottomSheet<AreaEntry>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          constraints: const BoxConstraints(maxWidth: 560),
          backgroundColor: context.palette.background,
          builder: (_) => _AreaEditor(
            area: card.area,
            day: card.day,
            initial: original,
            healthSummary: summary,
            onChanged: (value) => draft = value,
            onBackground: () {
              if (draft == checkpoint) return;
              card.onCheckpoint?.call(draft);
              checkpoint = draft;
            },
          ),
        );
        // Only explicit Cancel returns the original. Back, drag and barrier
        // dismissal keep the latest input, including invalid numeric drafts.
        final value = result ?? draft;
        if (value == original) {
          if (checkpoint != original) card.onCheckpoint?.call(original);
          return;
        }
        card.onChanged(value);
      } finally {
        _editorSummary = null;
        summary.dispose();
        if (store != null) _expandedArea[store] = null;
      }
    }

    if (store == null) {
      await edit();
    } else {
      await withSyncEditor(store, edit);
    }
  }

  void _setClosed(bool closed) {
    final store = widget.store!;
    final id = widget.area.id;
    final day = widget.day;
    final journalToday = widget.journalToday;
    final s = Strings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final notify =
          closed &&
          hasAppleServices &&
          store.workTimer(WorkTarget.area(id, day))?.notify == true;
      if (!store.setAreaClosed(
        id,
        day,
        closed,
        now: JournalClock.now(),
        journalToday: journalToday,
      )) {
        return;
      }
      FocusScope.of(context).unfocus();
      if (notify) unawaited(syncAlerts(context, store));
      messenger.clearSnackBars();
      if (closed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(s.areaClosedToday),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
            persist: false,
            action: SnackBarAction(
              label: s.areaUndo,
              onPressed: () {
                if (mounted &&
                    widget.store == store &&
                    widget.area.id == id &&
                    widget.day == day &&
                    widget.journalToday == journalToday) {
                  _setClosed(false);
                }
              },
            ),
          ),
        );
      }
    } on Object catch (error) {
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(
              JournalStore.isStorageFull(error) ? s.mediaNoSpace : s.saveError,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final day = widget.day;
    if (store == null) return _card(context);
    final id = widget.area.id;
    return ValueListenableBuilder(
      valueListenable: store.workRevision,
      child: _card(context),
      builder: (context, _, open) {
        final initial = widget.initialWork;
        final closed = initial != null && initial.matches(store, day)
            ? initial.isClosed(id)
            : store.isAreaClosed(id, day);
        return closed ? _card(context, closed: true) : open!;
      },
    );
  }

  Widget _heading(String title, {Key? labelKey}) {
    final label = Text(
      title,
      key: labelKey,
      style: _title.copyWith(fontSize: 15, fontWeight: FontWeight.w800),
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        // Leave room for the title when the chevron and checkbox share a line.
        if (bounds.maxWidth <
            42 + MediaQuery.textScalerOf(context).scale(100)) {
          return label;
        }
        return Row(
          children: [
            AreaBadge(widget.area.id, icon: widget.area.icon),
            const SizedBox(width: 10),
            Flexible(child: label),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, {bool closed = false}) {
    final s = Strings.of(context);
    final area = widget.area;
    final id = area.id;
    final title = areaTitle(s, area);
    final store = widget.store;
    final summary = _areaTime(s, id, widget.healthSummary, _entry);
    final timer = store == null
        ? null
        : WorkTimerButton(
            store: store,
            initialWork: widget.initialWork,
            target: WorkTarget.area(id, widget.day),
            readOnly: closed,
            summary: summary,
            title: title,
            areaId: id,
          );
    final actions = [
      IconButton(
        key: ValueKey('area-$id-expand'),
        onPressed: _expand,
        tooltip: '${s.areaExpandNote} · $title',
        color: areaColor(id, context.palette),
        icon: const Icon(Icons.open_in_full_rounded, size: 19),
      ),
      IconButton(
        key: ValueKey('area-$id-edit'),
        onPressed: widget.onEdit,
        tooltip: '${s.editArea} · $title',
        color: context.palette.muted,
        icon: const Icon(Icons.tune_rounded, size: 20),
      ),
    ];
    final check = store == null
        ? null
        : Tooltip(
            message: closed ? s.areaReopenToday : s.areaCloseToday,
            child: Checkbox(
              key: ValueKey('area-$id-${closed ? 'reopen' : 'close'}'),
              value: closed,
              semanticLabel: title,
              side: BorderSide(color: context.palette.mint, width: 1.9),
              activeColor: context.palette.mint,
              checkColor: context.palette.surface,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              visualDensity: VisualDensity.standard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              onChanged: (_) => _setClosed(!closed),
            ),
          );
    final controls = summary != null && timer != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (closed)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              timer,
            ],
          )
        : Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: timer,
                ),
              ),
              ...actions,
            ],
          );
    final details = [
      if (summary != null && store == null)
        _SummaryText(
          key: ValueKey('area-$id-health-summary'),
          summary: summary,
        ),
      const SizedBox(height: 14),
      _AreaFields(
        key: ValueKey((id, widget.day, _revision)),
        area: area,
        readEntry: () => _entry,
        healthSummary: widget.healthSummary,
        counter: widget.counter,
        onChanged: _change,
      ),
      ?widget.healthRecords,
      ?widget.tasks,
    ];
    if (closed) {
      return JournalCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: ListTileTheme.merge(
          horizontalTitleGap: 4,
          child: ExpansionTile(
            key: ValueKey((store, id, widget.day)),
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            shape: const Border(),
            collapsedShape: const Border(),
            expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
            controlAffinity: ListTileControlAffinity.leading,
            title: _heading(title, labelKey: ValueKey('area-$id-details')),
            trailing: check,
            iconColor: context.palette.muted,
            collapsedIconColor: context.palette.muted,
            textColor: context.palette.text,
            collapsedTextColor: context.palette.text,
            expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
                ? AnimationStyle.noAnimation
                : null,
            onExpansionChanged: (expanded) {
              if (!expanded) FocusScope.of(context).unfocus();
            },
            children: [controls, ...details],
          ),
        ),
      );
    }
    return JournalCard(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, bounds) {
              final narrow =
                  timer != null && (summary != null || bounds.maxWidth < 446);
              final heading = Row(
                children: [
                  Expanded(child: _heading(title)),
                  if (!narrow) ?timer,
                  if (!narrow || summary != null) ...actions,
                  ?check,
                ],
              );
              if (!narrow) return heading;
              return Column(
                children: [heading, const SizedBox(height: 2), controls],
              );
            },
          ),
          ...details,
        ],
      ),
    );
  }
}

class _AreaEditor extends StatefulWidget {
  const _AreaEditor({
    required this.area,
    required this.day,
    required this.initial,
    required this.healthSummary,
    required this.onChanged,
    required this.onBackground,
  });

  final Area area;
  final DateTime day;
  final AreaEntry initial;
  final ValueNotifier<HealthDaySummary?> healthSummary;
  final ValueChanged<AreaEntry> onChanged;
  final VoidCallback onBackground;

  @override
  State<_AreaEditor> createState() => _AreaEditorState();
}

class _AreaEditorState extends State<_AreaEditor> {
  late AreaEntry _draft = widget.initial;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _checkpoint,
      onHide: _checkpoint,
      onDetach: _checkpoint,
    );
  }

  void _checkpoint() {
    if (ModalRoute.of(context)?.isActive == true) widget.onBackground();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final area = widget.area;
    final id = area.id;
    final valid =
        _draft.validDuration(id) && _draft.validMetric && _draft.validAnswers;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AreaBadge(id, icon: area.icon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          areaTitle(s, area),
                          style: _title.copyWith(fontSize: 21),
                        ),
                        Text(
                          DateFormat.MMMMEEEEd(s.localeName).format(widget.day),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.palette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: ValueKey('area-$id-cancel'),
                    onPressed: () => Navigator.pop(context, widget.initial),
                    tooltip: s.cancel,
                    color: context.palette.muted,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder(
                valueListenable: widget.healthSummary,
                builder: (_, summary, _) => _AreaFields(
                  area: area,
                  readEntry: () => _draft,
                  healthSummary: summary,
                  expanded: true,
                  onChanged: (v) {
                    setState(() => _draft = v);
                    widget.onChanged(v);
                  },
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: ValueKey('area-$id-apply'),
                onPressed: valid ? () => Navigator.pop(context, _draft) : null,
                style: FilledButton.styleFrom(
                  backgroundColor: context.palette.accent,
                  foregroundColor: context.palette.onAccent,
                  minimumSize: const Size.fromHeight(48),
                  textStyle: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(s.areaApplyNote, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaFields extends StatelessWidget {
  const _AreaFields({
    super.key,
    required this.area,
    required this.readEntry,
    required this.onChanged,
    required this.healthSummary,
    this.expanded = false,
    this.counter,
  });

  final Area area;
  final ValueGetter<AreaEntry> readEntry;
  final HealthDaySummary? healthSummary;
  final bool expanded;
  final ValueChanged<AreaEntry> onChanged;
  final Widget? counter;

  void _answer(AreaField field, String value) {
    final entry = readEntry();
    final answers = {
      for (final answer in entry.allAnswers) answer.field.id: answer,
    };
    if (value.trim().isEmpty) {
      answers.remove(field.id);
    } else {
      answers[field.id] = AreaAnswer(field: field, value: value);
    }
    onChanged(
      entry.copyWith(
        answers: answers.values.toList(),
        metric: null,
        field: '',
        unit: '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final id = area.id;
    final entry = readEntry();
    final prefix = expanded ? 'area-$id-full' : 'area-$id';
    final color = areaColor(id, context.palette);
    final scale = entry.rating == null ? area.scale : entry.scale;
    final isSport = id == 'sport';
    final duration = isSport ? healthSummary?.sport : healthSummary?.sleep;
    final imported = duration != null && duration > Duration.zero;
    final configured = {for (final f in area.allFields) f.id: f};
    final answers = {for (final a in entry.allAnswers) a.field.id: a};
    final fields = {
      ...configured,
      for (final a in answers.values) a.field.id: a.field,
    };

    Widget manualDuration(BuildContext context) {
      if (imported &&
          !expanded &&
          entry.duration == null &&
          !entry.walk &&
          !Focus.of(context).hasFocus) {
        return const SizedBox.shrink();
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Measure(
            key: ValueKey('$prefix-duration'),
            title: imported ? s.healthManual : s.duration,
            icon: Icons.timer_outlined,
            unit: isSport ? s.minutes : s.hours,
            maximum: AreaEntry.maxDuration(id),
            integer: true,
            valid: entry.validDuration(id),
            color: color,
            value: entry.duration == null
                ? ''
                : NumberFormat('0', s.localeName).format(entry.duration),
            onChanged: (text) =>
                onChanged(readEntry().copyWith(duration: int.tryParse(text))),
          ),
          if (isSport)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                key: ValueKey('$prefix-walk'),
                selected: entry.walk,
                onSelected: (v) => onChanged(readEntry().copyWith(walk: v)),
                visualDensity: VisualDensity.compact,
                backgroundColor: context.palette.field,
                selectedColor: color.withValues(alpha: .15),
                checkmarkColor: color,
                avatar: entry.walk
                    ? null
                    : Icon(
                        Icons.directions_walk_rounded,
                        size: 18,
                        color: color,
                      ),
                label: Text(s.walk),
                labelStyle: TextStyle(
                  color: entry.walk ? color : context.palette.muted,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide(
                  color: entry.walk ? color : context.palette.border,
                ),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (expanded) ...[
          if (_areaTime(s, id, healthSummary, entry) case final summary?)
            _SummaryText(
              key: ValueKey('$prefix-health-summary'),
              summary: summary,
            ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(s.calendarAreaScore, style: _title.copyWith(fontSize: 15)),
              if (entry.rating case final rating?)
                Text(
                  ratingLabel(s, scale, rating, areaId: id),
                  style: TextStyle(
                    color: ratingColor(context.palette, scale, rating),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        RatingRow(
          area: area,
          scale: scale,
          keyPrefix: prefix,
          rating: entry.rating,
          onChanged: (v) => onChanged(
            readEntry().copyWith(
              scale: v == null ? area.scale : scale,
              rating: v,
            ),
          ),
        ),
        if (scale != area.scale)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              s.scaleHint,
              style: TextStyle(fontSize: 12, color: context.palette.muted),
            ),
          ),
        const SizedBox(height: 14),
        Text(
          areaQuestion(s, area),
          style: _title.copyWith(
            fontSize: expanded ? 16 : 14,
            color: expanded ? context.palette.text : context.palette.muted,
          ),
        ),
        const SizedBox(height: 8),
        _NoteInput(
          inputKey: '$prefix-note',
          label: '${s.areaNote} · ${areaTitle(s, area)}',
          color: color,
          expanded: expanded,
          note: entry.note,
          onChanged: (note) => onChanged(readEntry().copyWith(note: note)),
        ),
        if (isSport || id == 'sleep') ...[
          // A measurement can arrive while the user is typing. Never replace
          // their focused field or prefill it with a second copy of the time.
          Focus(
            key: ValueKey('$prefix-manual'),
            canRequestFocus: false,
            child: Builder(builder: manualDuration),
          ),
        ],
        for (final field in fields.values)
          _AnswerInput(
            key: ValueKey(field),
            inputKey: field.id == 'legacy'
                ? '$prefix-metric'
                : '$prefix-field-${field.id}',
            field: field,
            historical: configured[field.id] != field,
            answer: answers[field.id],
            color: color,
            onChanged: (text) => _answer(field, text),
          ),
        ?counter,
      ],
    );
  }
}

DailyTimerSummary? _areaTime(
  Strings s,
  String id,
  HealthDaySummary? summary,
  AreaEntry entry,
) {
  if (summary == null || (id != 'sport' && id != 'sleep')) return null;
  final sport = id == 'sport';
  final measured = sport ? summary.sport : summary.sleep;
  if (measured == Duration.zero) return null;
  final manual = sport && entry.validDuration(id)
      ? Duration(minutes: entry.duration ?? 0)
      : Duration.zero;
  final parts = [
    if (sport)
      for (final item in summary.workoutSessions)
        (workoutLabel(s, item.kind), item.duration)
    else ...[
      if (summary.night > Duration.zero) (s.healthNight, summary.night),
      if (summary.nap > Duration.zero) (s.healthNap, summary.nap),
    ],
    if (manual > Duration.zero) (s.healthManual, manual),
  ];
  return (
    label: parts.length == 1 ? parts.single.$1 : s.healthTotal,
    total: measured + manual,
    details: parts.length < 2 ? null : _TimeDetails(parts),
  );
}

class _TimeDetails extends StatelessWidget {
  const _TimeDetails(this.parts);

  final List<(String, Duration)> parts;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    Widget row((String, Duration) item) {
      final line = '${item.$1} · ${healthDuration(s, item.$2)}';
      return Text(
        line,
        semanticsLabel: item.$1 == s.healthManual
            ? line
            : '${s.healthFrom} · $line',
        style: TextStyle(
          color: context.palette.text,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (parts.length > 6) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 240),
        child: ListView.separated(
          primary: false,
          shrinkWrap: true,
          itemBuilder: (_, index) => row(parts[index]),
          separatorBuilder: (_, _) => const SizedBox(height: 6),
          itemCount: parts.length,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: parts.map(row).toList(),
    );
  }
}

class _SummaryText extends StatelessWidget {
  const _SummaryText({required super.key, required this.summary});

  final DailyTimerSummary summary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          '${summary.label} · ${healthDuration(Strings.of(context), summary.total)}',
          style: _title.copyWith(color: context.palette.text),
        ),
        ?summary.details,
      ],
    ),
  );
}
