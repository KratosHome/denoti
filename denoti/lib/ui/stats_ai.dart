import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard;
import 'native_services.dart';
import 'protection.dart';
import 'segments.dart';
import 'stats_ai_report.dart';

enum _Mode { summary, daily }

enum _Delivery { markdown, csv, copy, share }

class StatsAiView extends StatelessWidget {
  const StatsAiView({
    super.key,
    required this.snapshot,
    required this.onFilters,
  });
  final StatsSnapshot snapshot;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    final access = context
        .dependOnInheritedWidgetOfExactType<ProtectionScope>()
        ?.notifier;
    if (access?.locked == true) return const SizedBox.shrink();
    return _ReportForm(
      key: ValueKey(access?.generation),
      snapshot: snapshot,
      onFilters: onFilters,
      blocked: access?.blocked ?? false,
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({
    super.key,
    required this.snapshot,
    required this.onFilters,
    required this.blocked,
  });
  final StatsSnapshot snapshot;
  final VoidCallback onFilters;
  final bool blocked;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  static const _files = MethodChannel('app.denoti.journal/markdown');

  final _question = TextEditingController();
  final _start = GlobalKey();
  var _daily = false, _preview = false, _compare = true, _busy = false;
  var _onlyDaysWithData = false;
  Set<StatsAiMetric>? _selection;
  String? _status;

  @override
  void didUpdateWidget(_ReportForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final a = widget.snapshot, b = oldWidget.snapshot;
    if (a != b) {
      _preview = false;
      _status = null;
      if (a.first != b.first ||
          a.last != b.last ||
          !setEquals(a.areaIds, b.areaIds)) {
        _selection = null;
        _compare = true;
      }
    }
  }

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _switchPreview(bool show) {
    FocusScope.of(context).unfocus();
    setState(() {
      _preview = show;
      _status = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final anchor = _start.currentContext;
      if (anchor != null) {
        Scrollable.ensureVisible(anchor);
      }
    });
  }

  Future<void> _deliver(StatsAiReport report, _Delivery action) async {
    if (_busy ||
        widget.blocked ||
        report.selected.isEmpty ||
        widget.snapshot != report.snapshot ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _status = null;
    });
    final s = report.strings;
    String? status;
    try {
      switch (action) {
        case _Delivery.copy:
          await Clipboard.setData(ClipboardData(text: report.text()));
          status = s.statsAiCopied;
        case _Delivery.share:
          await _files.invokeMethod<void>('shareText', report.text());
        case _Delivery.csv || _Delivery.markdown:
          final csv = action == _Delivery.csv;
          final name = await _files.invokeMethod<String>(
            csv ? 'saveCsv' : 'save',
            {
              'name': csv ? 'Denoti.csv' : 'Denoti.md',
              'bytes': utf8.encode(
                csv ? report.csv() : report.text(markdown: true),
              ),
            },
          );
          if (name != null) status = s.notesFileSaved;
      }
    } on MissingPluginException {
      status = s.statsAiFailed;
    } on PlatformException {
      status = action == _Delivery.markdown || action == _Delivery.csv
          ? s.notesFileWriteError
          : s.statsAiFailed;
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          if (!widget.blocked && report.snapshot == widget.snapshot) {
            _status = status;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final report = StatsAiReport(
      widget.snapshot,
      s,
      daily: _daily,
      onlyDaysWithData: _daily && _onlyDaysWithData,
      question: _question.text.trim(),
      selection: _selection,
      compare: _compare,
    );
    void toggle(StatsAiMetric key) => setState(() {
      final next = report.selected.toSet();
      if (!next.remove(key)) next.add(key);
      _selection = next;
      _status = null;
    });
    if (report.available.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JournalCard(
            child: Column(
              children: [
                Icon(
                  Icons.insert_chart_outlined_rounded,
                  color: p.muted,
                  size: 32,
                ),
                const SizedBox(height: 12),
                Text(
                  s.statsAiNoData,
                  style: p.pageTitle(18),
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  key: const ValueKey('ai-filters'),
                  onPressed: widget.onFilters,
                  child: Text(s.editPeriod),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _Exclusions(),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= 800 &&
            MediaQuery.textScalerOf(context).scale(14) <= 17;
        final form = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JournalSegments<_Mode>(
              prefix: 'ai-mode',
              options: {
                _Mode.summary: s.statsAiSummary,
                _Mode.daily: s.statsDaily,
              },
              selected: _daily ? _Mode.daily : _Mode.summary,
              onChanged: (mode) => setState(() {
                _daily = mode == _Mode.daily;
                _status = null;
              }),
            ),
            const SizedBox(height: 16),
            Text(s.statsAiMetrics, style: p.pageTitle(18)),
            const SizedBox(height: 8),
            JournalCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Column(
                children: [
                  for (final key in report.available) ...[
                    if (key != report.available.first)
                      Divider(color: p.border, height: 1),
                    _Toggle(
                      key: ValueKey('ai-metric-${key.name}'),
                      label: report.label(key),
                      value: report.value(
                        key,
                        widget.snapshot.totals,
                        areas: widget.snapshot.byArea,
                      ),
                      selected: report.selected.contains(key),
                      onTap: () => toggle(key),
                    ),
                  ],
                  if (widget.snapshot.previous case final prev?
                      when report.canCompare) ...[
                    Divider(color: p.border, height: 1),
                    _Toggle(
                      key: const ValueKey('ai-compare'),
                      label: s.statsPrevious,
                      value: report.range(prev),
                      selected: _compare,
                      onTap: () => setState(() {
                        _compare = !_compare;
                        _status = null;
                      }),
                    ),
                  ],
                  if (_daily && widget.snapshot.dayCount > 1) ...[
                    Divider(color: p.border, height: 1),
                    _Toggle(
                      key: const ValueKey('ai-days-with-data'),
                      label: s.statsAiDaysWithData,
                      value: report.coverage(widget.snapshot),
                      selected: _onlyDaysWithData,
                      onTap: () => setState(() {
                        _onlyDaysWithData = !_onlyDaysWithData;
                        _status = null;
                      }),
                    ),
                  ],
                ],
              ),
            ),
            if (report.selected.contains(StatsAiMetric.timer)) ...[
              const SizedBox(height: 8),
              Text(
                s.statsTimerHint,
                style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(s.statsAiQuestion, style: p.pageTitle(18)),
                ),
                PopupMenuButton<String>(
                  key: const ValueKey('ai-templates'),
                  tooltip: s.statsAiTemplates,
                  color: p.raised,
                  icon: Icon(Icons.edit_outlined, color: p.accent),
                  onSelected: (text) => setState(() {
                    _question.text = text;
                    _status = null;
                  }),
                  itemBuilder: (_) => [
                    for (final item in [
                      s.statsAiPatterns,
                      if (report.previous != null) s.statsAiCompare,
                      s.statsAiPlan,
                      '',
                    ])
                      PopupMenuItem(
                        value: item,
                        child: Text(
                          item.isEmpty ? s.statsAiNoQuestion : item,
                          style: TextStyle(color: p.text),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            JournalCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: TextField(
                key: const ValueKey('ai-question'),
                controller: _question,
                onChanged: (_) => setState(() => _status = null),
                textCapitalization: TextCapitalization.sentences,
                enableIMEPersonalizedLearning: false,
                autocorrect: false,
                enableSuggestions: false,
                minLines: 2,
                maxLines: 5,
                maxLength: 2000,
                buildCounter:
                    (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) => currentLength < 1900
                    ? null
                    : Text(
                        '$currentLength/$maxLength',
                        style: TextStyle(color: p.muted),
                      ),
                style: TextStyle(fontSize: 16, color: p.text, height: 1.4),
                decoration: InputDecoration.collapsed(
                  hintText: s.statsAiNoQuestion,
                  hintStyle: TextStyle(color: p.muted),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _Exclusions(),
            if (!wide) ...[
              const SizedBox(height: 16),
              FilledButton(
                key: const ValueKey('ai-preview'),
                onPressed: report.selected.isEmpty
                    ? null
                    : () => _switchPreview(true),
                style: _primary(p),
                child: Text(
                  report.selected.isEmpty ? s.statsAiSelect : s.statsAiOpen,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        );
        final preview = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (report.selected.isEmpty)
              JournalCard(
                child: Text(s.statsAiSelect, style: TextStyle(color: p.muted)),
              )
            else ...[
              _Preview(
                report: report,
                onBack: wide ? null : () => _switchPreview(false),
                onRemove: wide || report.selected.length <= 1 ? null : toggle,
              ),
              if (!wide) ...[const SizedBox(height: 16), const _Exclusions()],
              const SizedBox(height: 16),
              _actions(context, report),
              if (_status case final message?)
                Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      message,
                      style: TextStyle(color: p.muted),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ),
            ],
          ],
        );
        return PopScope(
          canPop: wide || !_preview,
          onPopInvokedWithResult: (popped, _) {
            if (!popped && _preview && !wide) _switchPreview(false);
          },
          child: Column(
            key: _start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 43, child: form),
                    const SizedBox(width: 22),
                    Expanded(flex: 57, child: preview),
                  ],
                )
              else if (_preview)
                preview
              else
                form,
            ],
          ),
        );
      },
    );
  }

  ButtonStyle _primary(AppPalette p) => FilledButton.styleFrom(
    minimumSize: const Size(80, 50),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    textStyle: const TextStyle(
      fontFamily: 'Manrope',
      fontWeight: FontWeight.w700,
      fontSize: 15,
    ),
    foregroundColor: p.onAccent,
    backgroundColor: p.accent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(p.radius - 3),
    ),
  );

  Widget _actions(BuildContext context, StatsAiReport report) {
    final p = context.palette;
    final m = MaterialLocalizations.of(context);
    final native = hasAppleServices || Platform.isAndroid;
    final labels = {
      if (native) _Delivery.markdown: 'Markdown',
      if (native) _Delivery.csv: 'CSV',
      _Delivery.copy: m.copyButtonLabel,
      if (native) _Delivery.share: m.shareButtonLabel,
    };
    Widget button(_Delivery action) => FilledButton(
      key: ValueKey('ai-${action.name}'),
      style: action == _Delivery.copy
          ? _primary(p)
          : FilledButton.styleFrom(
              minimumSize: const Size(68, 50),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(p.radius - 3),
              ),
              backgroundColor: p.raised,
              foregroundColor: p.accent,
            ),
      onPressed: _busy || widget.blocked
          ? null
          : () => _deliver(report, action),
      child: Text(labels[action]!, textAlign: TextAlign.center),
    );
    if (!native) return button(_Delivery.copy);
    return LayoutBuilder(
      builder: (context, size) {
        final width = size.maxWidth;
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final columns = width >= 500 * scale
            ? 4
            : width >= 248 * scale
            ? 2
            : 1;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final action in labels.keys)
              SizedBox(width: (width + 8) / columns - 8, child: button(action)),
          ],
        );
      },
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    super.key,
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });
  final String label, value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: selected ? p.accent : p.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Line(label: label, value: value),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 3,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.text,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: p.accent,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Exclusions extends StatelessWidget {
  const _Exclusions();

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(p.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: p.mint),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.statsAiExcluded,
                    style: TextStyle(
                      color: p.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              s.statsAiPrivate,
              style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.report,
    required this.onBack,
    required this.onRemove,
  });
  final StatsAiReport report;
  final VoidCallback? onBack;
  final ValueChanged<StatsAiMetric>? onRemove;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.statsAiPreview, style: p.pageTitle(19))),
              if (onBack != null)
                IconButton(
                  key: const ValueKey('ai-edit'),
                  tooltip: s.back,
                  onPressed: onBack,
                  icon: Icon(Icons.edit_outlined, color: p.accent),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            s.statsAiPrompt,
            style: TextStyle(color: p.text, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 14),
          Text(
            'Denoti · ${report.title}',
            style: TextStyle(
              color: p.text,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Text(report.range(report.snapshot), style: TextStyle(color: p.muted)),
          if (report.question.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              report.question,
              style: TextStyle(color: p.text, height: 1.5, fontSize: 16),
            ),
          ],
          for (final section in [report.snapshot, ?report.previous]) ...[
            Divider(color: p.border, height: 28),
            if (section != report.snapshot)
              Text(
                '${s.statsPrevious} · ${report.range(section)}',
                style: TextStyle(color: p.muted, height: 1.6),
              ),
            for (final row in report.summary(section))
              if (row.metric case final metric?
                  when onRemove != null && section == report.snapshot)
                Row(
                  children: [
                    Expanded(
                      child: _Line(label: row.label, value: row.value),
                    ),
                    IconButton(
                      key: ValueKey('ai-remove-${metric.name}'),
                      tooltip:
                          '${MaterialLocalizations.of(context).deleteButtonTooltip} · ${report.label(metric)}',
                      onPressed: () => onRemove!(metric),
                      icon: Icon(
                        Icons.remove_circle_outline_rounded,
                        size: 20,
                        color: p.muted,
                      ),
                    ),
                  ],
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: _Line(label: row.label, value: row.value),
                ),
          ],
          if (report.selected.contains(StatsAiMetric.timer)) ...[
            const SizedBox(height: 8),
            Text(
              s.statsTimerHint,
              style: TextStyle(color: p.muted, fontSize: 13, height: 1.4),
            ),
          ],
          if (report.daily) ...[
            const SizedBox(height: 16),
            _Daily(report: report),
            const SizedBox(height: 10),
            Text(
              s.statsAiMissing,
              style: TextStyle(color: p.muted, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _Daily extends StatelessWidget {
  const _Daily({required this.report});
  final StatsAiReport report;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    Widget row(List<String> values, {bool header = false}) => Row(
      children: [
        for (final (index, value) in values.indexed)
          SizedBox(
            width: (index == 0 ? 104 : 122) * scale,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                top: 7,
                bottom: 7,
                end: 8,
              ),
              child: Text(
                value,
                style: TextStyle(
                  color: header ? p.muted : p.text,
                  fontSize: 13,
                  fontWeight: header ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: (104 + 122 * report.selected.length) * scale,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(report.dailyHeader, header: true),
            Divider(color: p.border, height: 1),
            if (report.dailyRowCount <= 7)
              for (var i = 0; i < report.dailyRowCount; i++)
                row(report.dailyRow(i))
            else
              SizedBox(
                height: 280,
                child: ListView.builder(
                  key: ValueKey((
                    report.snapshot.first,
                    report.snapshot.last,
                    report.onlyDaysWithData,
                  )),
                  primary: false,
                  padding: EdgeInsets.zero,
                  itemCount: report.dailyRowCount,
                  itemBuilder: (_, index) => row(report.dailyRow(index)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
