import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueListenable, setEquals;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'app_usage_limits.dart' show ruleSummary;
import 'area_style.dart';
import 'holiday_regions.dart';
import 'languages.dart' show languageNames;
import 'note_folder_color.dart';
import 'note_sort_label.dart';
import 'plans_page.dart' show planScheduleLabel;
import 'protection.dart';
import 'task_color.dart';
import 'stats_labels.dart';
import 'theme_picker.dart' show ThemeLabel;

part 'sync_note_resolution.dart';

const _heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);

class SyncConflictSection extends StatelessWidget {
  const SyncConflictSection({
    super.key,
    required this.sync,
    required this.onChanged,
    this.activeSync,
    this.deviceNames = const {},
  });

  final JournalSync sync;
  final Map<String, String> deviceNames;
  final VoidCallback onChanged;
  final ValueListenable<JournalSync?>? activeSync;

  bool get _active => activeSync == null || identical(sync, activeSync!.value);

  // A route or a confirmation may outlive the authenticated settings page.
  Widget _guard(Widget child, {bool dialog = false}) {
    final session = activeSync;
    if (session == null) return child;
    return ValueListenableBuilder(
      valueListenable: session,
      child: child,
      builder: (context, current, content) {
        if (identical(sync, current)) return content!;
        final s = Strings.of(context);
        if (dialog) {
          return AlertDialog(
            scrollable: true,
            content: Text(s.authSessionEnded),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(s.close),
              ),
            ],
          );
        }
        return Scaffold(
          appBar: AppBar(),
          body: Center(child: Text(s.authSessionEnded)),
        );
      },
    );
  }

  void compare(BuildContext context) {
    if (!_active || _protection(context)?.blocked == true) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => _guard(_ConflictPage(source: this))),
    );
  }

  Widget _summary(BuildContext context, int count) {
    final s = Strings.of(context);
    final p = context.palette;
    final stats = sync.deliveryStats;
    final number = NumberFormat.decimalPattern(s.localeName);
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final (label, value) in [
          (s.syncToSend, stats.pending - stats.queued),
          (s.syncOnServer, stats.queued),
          (s.syncNeedsChoice, count),
        ])
          Text(
            '$label · ${number.format(value)}',
            style: label == s.syncNeedsChoice && count != 0
                ? TextStyle(color: p.gold, fontWeight: FontWeight.w800)
                : TextStyle(color: p.muted),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return ValueListenableBuilder(
      valueListenable: sync.revision,
      builder: (_, _, _) {
        if (!_active) return const SizedBox.shrink();
        final count = sync.conflicts.length;
        return Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(p.radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('sync-conflicts'),
            onTap: () => compare(context),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    children: [
                      Icon(
                        count == 0
                            ? Icons.sync_rounded
                            : Icons.compare_arrows_rounded,
                        color: count == 0 ? p.accent : p.gold,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          count == 0 ? s.syncConflicts : s.syncCompare,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.muted),
                    ],
                  ),
                  _summary(context, count),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

ProtectionController? _protection(BuildContext context) =>
    context.getInheritedWidgetOfExactType<ProtectionScope>()?.notifier;

String _shortId(String id) => id.split('-').first.toUpperCase();

String _field(Strings s, SyncConflict conflict) => switch (conflict.field) {
  'name' when conflict.kind == 'noteFolder' => s.notesFolderName,
  'parent' || 'folder' => s.notesFolder,
  'position' => s.notesSortManual,
  'mode' when conflict.kind == 'noteSort' => s.notesSorting,
  'name' => conflict.kind == 'appRule' ? s.appRuleName : s.syncAreaName,
  'limit' => s.appLimit,
  'link' => s.appTimeLink,
  'icon' => s.syncAreaIcon,
  'question' => s.syncAreaQuestion,
  'scale' => s.areaScale,
  'visible' => s.showInJournal,
  'title' when conflict.kind == 'reminder' => s.reminderText,
  'title' => conflict.kind == 'note' ? s.notesTitle : s.areaName,
  'minutes' => s.planTime,
  'area' => s.goalArea,
  'stop' => s.scheduleEndTitle,
  'rule' => s.goalRuleTitle,
  'target' => s.dayGoalFrequency,
  'preferences' => s.goalPrefs,
  'color' when conflict.kind == 'noteFolderColor' => s.notesFolderColor,
  'color' => s.planColor,
  'schedule' || 'schedules' => s.repeatSchedule,
  'paused' when conflict.kind == 'alarm' => s.alarm,
  'snooze' => s.alarmSnooze,
  'ringOn' => s.alarmDevice,
  'enabled' => s.emojiCounter,
  'linked' => s.syncRelationshipLink,
  'media' => s.syncAttachments,
  'value' when conflict.kind == 'statsPreference' => s.statsOverview,
  'value' when conflict.kind == 'preference' =>
    conflict.title == 'theme' ? s.themeTitle : s.language,
  'value' when conflict.kind == 'holidayPreference' => switch (conflict.title) {
    'holidayEnabled' => s.holidayEnabled,
    'holidayRegion' => s.holidayCalendar,
    _ => s.syncEntry,
  },
  'delta' => s.syncCounterValue,
  'emoji' => s.syncAreaIcon,
  'paused' => s.reminderLabel,
  'morning' => s.journalMorning,
  'noon' => s.journalNoon,
  'evening' => s.journalEvening,
  'skipSaved' => s.journalSkipSaved,
  'customTime' => s.journalCustomTime,
  'weekdays' => s.journalWeekdays,
  'offset' => s.taskReminders,
  'goalTime' => s.goalRemindDays,
  'exceptions' => s.planRepeat,
  'plan' => s.tasks,
  'day' => s.planDate,
  'details' => s.subtaskDetails,
  'pinned' => s.notesPinned,
  'days' => s.notesForDay,
  'areas' => s.notesForArea,
  'tasks' => s.notesForTask,
  'body' => s.notesTextMode,
  'mood' => s.mood,
  'note' => s.areaNote,
  'timer' => s.workTimer,
  'duration' => s.duration,
  'walk' => s.walk,
  'rating' => s.statsRatings,
  'metric' => s.metricName,
  'fields' || 'answers' => s.areaFieldsTitle,
  'order' => s.areas,
  'deleted' when conflict.kind == 'areaClosure' => s.areaClosedToday,
  _ => s.syncEntry,
};

String _areaLabel(Strings s, JournalSync sync, String id) {
  final title = sync.referenceTitle('area', id);
  if (title != null && title != id) return title;
  return switch (id) {
    'work' => s.work,
    'sport' => s.sport,
    'sleep' => s.sleep,
    _ => _shortId(id),
  };
}

String _title(Strings s, JournalSync sync, SyncConflict conflict) {
  if (conflict.kind == 'attachment') {
    final parts = conflict.title.split('/');
    final date = DateTime.tryParse(parts.first);
    if (date == null || parts.length != 2) return s.syncAttachments;
    final type = parts.last == 'voice' ? s.mediaVoice : s.mediaInk;
    return '$type · ${DateFormat.yMMMd(s.localeName).format(date)}';
  }
  if (conflict.kind == 'noteSort') {
    final scope = conflict.title;
    final label = switch (scope) {
      'all' => s.notesAllTab,
      'day' => s.notesForDayFilter,
      'dates' => s.notesByDate,
      'folders:-' => s.notesMyFolders,
      'notes:-' => s.notesUnfiled,
      _ => null,
    };
    if (label != null) return '${s.notes} · $label';
    final section = scope.startsWith('folders:') ? s.notesSubfolders : s.notes;
    final name = sync.referenceTitle('noteFolder', scope.split(':').last);
    return name == null ? section : '$name · $section';
  }
  if (conflict.kind == 'statsPreference') return s.stats;
  if (conflict.kind == 'preference') return s.settings;
  if (conflict.kind == 'holidayPreference') return s.holidayCatalog;
  if (conflict.kind == 'counterSettings') return s.emojiCounter;
  if (conflict.kind == 'areaOrder') return s.areas;
  if (conflict.kind == 'journalReminder') return s.journalPromptTitle;
  if (const {
    'goal',
    'goalVersion',
    'goalAlert',
    'planAlert',
    'relationshipLink',
  }.contains(conflict.kind)) {
    final name = conflict.title.split(' · ');
    final day = conflict.kind == 'goal' ? null : DateTime.tryParse(name.last);
    if (day != null) name.removeLast();
    final title = name.join(' · ').trim();
    final fallback =
        conflict.kind == 'planAlert' || conflict.kind == 'relationshipLink'
        ? s.tasks
        : s.dayGoalWeek;
    return [
      title.isEmpty ? fallback : title,
      if (day != null) DateFormat.yMMMd(s.localeName).format(day),
    ].join(' · ');
  }
  if (conflict.areaRef case final ref?) {
    final name = _areaLabel(s, sync, ref);
    final day = DateTime.tryParse(conflict.title);
    return day == null
        ? name
        : '$name · ${DateFormat.yMMMd(s.localeName).format(day)}';
  }
  return conflict.title.trim().isEmpty
      ? '${s.syncEntry} · ${_shortId(conflict.recordId)}'
      : conflict.title;
}

String _displayValue(
  BuildContext context,
  JournalSync sync,
  SyncConflict conflict,
  String text, {
  String? linkField,
}) {
  final s = Strings.of(context);
  final field = linkField ?? conflict.field;
  String reference(String kind, String id) => kind == 'area'
      ? _areaLabel(s, sync, id)
      : sync.referenceTitle(kind, id) ?? _shortId(id);

  String time(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  String date(String key) =>
      DateFormat.yMMMd(s.localeName).format(DateTime.parse(key));
  String weekdays(int mask) {
    if (mask == 0) return s.settingsOff;
    final day = DateFormat.E(s.localeName);
    return [
      for (var i = 0; i < 7; i++)
        if (mask & (1 << i) != 0) day.format(DateTime(2024, 1, i + 1)),
    ].join(', ');
  }

  String details(List<dynamic> row, int start) => [
    row[start] as String,
    time(row[start + 1] as int),
    if (row[start + 2] case final String id) reference('area', id),
    taskColorLabel(s, row[start + 3] as int?),
  ].join(' · ');
  String schedule(List<dynamic> row) {
    final start = DateTime.parse(row[0] as String);
    final mask = row[4] as int;
    final rule = Recurrence(
      unit: RepeatUnit.values.byName(row[2] as String),
      interval: row[3] as int,
      weekdays: {
        for (var i = 0; i < 7; i++)
          if (mask & (1 << i) != 0) i + 1,
      },
      monthDay: row[5] as int?,
      ordinal: row[6] as int?,
      until: DateTime.tryParse(row[7] as String? ?? ''),
      count: row[8] as int?,
    );
    return [
      date(row.first as String),
      if (field == 'schedule')
        if (row[1] case final int minutes)
          time(minutes)
        else
          (row[1] as List).cast<int>().map(time).join(', '),
      if (row[1] case final String end when end != row.first) date(end),
      planScheduleLabel(s, rule, start),
      if (row.length > 9) details(row, 9),
    ].join(' · ');
  }

  try {
    switch (field) {
      case 'mode' when conflict.kind == 'noteSort':
        return NoteSort.values
            .byName(text)
            .label(s, dates: conflict.title == 'dates');
      case 'folder':
      case 'parent':
        return reference('noteFolder', text);
      case 'position':
        return NumberFormat.decimalPattern(s.localeName)
            .format(int.parse(text) + 1);
      case 'schedule':
        return schedule(jsonDecode(text) as List);
      case 'paused':
        return text == '1' ? s.paused : s.active;
      case 'ringOn':
        return text.substring(0, 6).toUpperCase();
      case 'morning' ||
          'noon' ||
          'evening' ||
          'snooze' ||
          'enabled' ||
          'linked':
        return text == '1' ? s.settingsOn : s.settingsOff;
      case 'weekdays':
        return weekdays(int.parse(text));
      case 'customTime':
        final [bool enabled, int minutes] = jsonDecode(text) as List;
        return [if (!enabled) s.settingsOff, time(minutes)].join(' · ');
      case 'goalTime':
        final [int mask, int minutes] = jsonDecode(text) as List;
        return '${weekdays(mask)} · ${time(minutes)}';
      case 'offset':
        return switch (int.parse(text)) {
          0 => s.alertAtStart,
          60 => s.planHourBefore,
          final lead => s.planMinutesBefore(
            NumberFormat.decimalPattern(s.localeName).format(lead),
          ),
        };
      case 'rule':
        final [String name, String area, int minimum] =
            jsonDecode(text) as List;
        final walk = minimum > 0;
        final minutes = NumberFormat.decimalPattern(s.localeName)
            .format(minimum);
        return [
          name.isNotEmpty ? name : (walk ? s.dayGoalWalk : s.dayGoalWork),
          reference('area', area),
          walk ? '${s.goalWalkFrom} $minutes ${s.minutes}' : s.goalNoteDays,
        ].join(' · ');
      case 'target':
        return NumberFormat.decimalPattern(s.localeName)
            .format(int.parse(text));
      case 'preferences':
        final mask = int.parse(text);
        final selected = [
          if (mask & 1 != 0) s.goalPark,
          if (mask & 2 != 0) s.goalMusic,
          if (mask & 4 != 0) s.goalFriends,
        ];
        return selected.isEmpty ? s.syncCleared : selected.join(' · ');
      case 'rating':
        final value = jsonDecode(text) as Map;
        final rating = value['rating'] as int?;
        if (rating == null) return s.syncCleared;
        return ratingLabel(
          s,
          AreaScale.values.byName(value['scale'] as String),
          rating,
          areaId: conflict.areaRef,
        );
      case 'duration':
        return '$text ${conflict.areaRef == 'sleep' ? s.hours : s.minutes}';
      case 'metric':
        final value = jsonDecode(text) as Map;
        if (value['metric'] == null) return s.syncCleared;
        return "${value['field']} ${value['metric']} ${value['unit']}".trim();
      case 'fields' || 'answers':
        final definitions = field == 'fields';
        final raw = jsonDecode(text);
        final items = definitions
            ? (raw['fields'] as List? ?? [])
            : raw as List;
        final lines = <String>[];
        if (definitions && raw['field'] != '') {
          lines.add("${raw['field']} ${raw['unit']}".trim());
        }
        for (final item in items.cast<Map<String, dynamic>>()) {
          final answer = definitions ? null : AreaAnswer.fromJson(item);
          final f = answer?.field ?? AreaField.fromJson(item);
          final value = answer == null
              ? fieldKindTitle(s, f.kind)
              : f.kind == AreaFieldKind.yesNo
              ? (answer.value == 'yes' ? s.areaYes : s.areaNo)
              : answer.value;
          lines.add('${fieldTitle(s, f)} · $value ${fieldUnit(s, f)}'.trim());
        }
        return lines.isEmpty ? s.syncCleared : lines.join('\n');
      case 'limit':
        return ruleSummary(
          s,
          Map<String, Object>.from(jsonDecode(text) as Map),
        );
      case 'link':
        final parts = text.split(':');
        return reference(parts.first, parts.last);
      case 'color' when conflict.kind == 'noteFolderColor':
        return FolderColor.values[int.parse(text)].label(s);
      case 'color':
        return taskColorLabel(s, int.parse(text));
      case 'scale':
        return scaleTitle(s, AreaScale.values.byName(text));
      case 'mood':
        return ratingLabel(s, AreaScale.faces, int.parse(text));
      case 'minutes':
        return time(int.parse(text));
      case 'area' || 'plan':
        return reference(field, text);
      case 'day' || 'stop':
        return date(text);
      case 'visible' || 'pinned' || 'walk' || 'skipSaved':
        return text == '1' ? s.areaYes : s.areaNo;
      case 'tasks' ||
          'days' ||
          'areas' ||
          'order' ||
          'schedules' ||
          'exceptions':
        final values = jsonDecode(text) as List;
        if (values.isEmpty) return s.syncCleared;
        return values
            .map((item) {
              if (field == 'days') return date(item as String);
              if (field == 'areas' || field == 'order') {
                return reference('area', item as String);
              }
              final row = item as List;
              if (field == 'tasks') {
                final label = reference('plan', row.first as String);
                return row.last == null
                    ? label
                    : '$label · ${date(row.last as String)}';
              }
              if (field == 'schedules') return schedule(row);
              return [
                date(row.first as String),
                row[1] == 1
                    ? s.planCompleted
                    : row[2] == 1
                    ? s.syncRemoved
                    : s.planPending,
                if (row.length > 3) details(row, 3),
              ].join(' · ');
            })
            .join('\n');
      default:
        return text;
    }
  } on Object {
    return s.readError;
  }
}

// A bounded word diff keeps separate edits visible. Long notes only scan
// their common edges, without splitting grapheme clusters or allocating a grid.
TextSpan _highlight(AppPalette p, String text, String other) {
  final changed = TextStyle(
    backgroundColor: p.softAccent,
    color: p.text,
    decoration: TextDecoration.underline,
    decorationColor: p.accent,
    decorationThickness: 2,
  );
  final tokens = RegExp(r'\s+|\S+');
  List<String> words(String value) =>
      tokens.allMatches(value).take(257).map((m) => m[0]!).toList();
  final left = words(text);
  final right = words(other);
  if (left.length > 256 ||
      right.length > 256 ||
      left.length == 1 && right.length == 1) {
    final a = text.characters.iterator;
    final b = other.characters.iterator;
    var start = 0;
    while (a.moveNext() && b.moveNext() && a.current == b.current) {
      start += a.current.length;
    }
    final x = text.characters.iteratorAtEnd;
    final y = other.characters.iteratorAtEnd;
    var suffix = 0;
    while (x.moveBack() && y.moveBack() && x.current == y.current) {
      final size = suffix + x.current.length;
      if (start + size > text.length || start + size > other.length) break;
      suffix = size;
    }
    final end = text.length - suffix;
    return TextSpan(
      children: [
        TextSpan(text: text.substring(0, start)),
        TextSpan(text: text.substring(start, end), style: changed),
        TextSpan(text: text.substring(end)),
      ],
    );
  }

  final lengths = List.generate(
    left.length + 1,
    (_) => List.filled(right.length + 1, 0),
  );
  for (var i = left.length - 1; i >= 0; i--) {
    for (var j = right.length - 1; j >= 0; j--) {
      final down = lengths[i + 1][j];
      final across = lengths[i][j + 1];
      lengths[i][j] = left[i] == right[j]
          ? 1 + lengths[i + 1][j + 1]
          : down > across
          ? down
          : across;
    }
  }
  final spans = <TextSpan>[];
  for (int i = 0, j = 0; i < left.length;) {
    if (j < right.length && left[i] == right[j]) {
      spans.add(TextSpan(text: left[i++]));
      j++;
    } else if (j < right.length && lengths[i][j + 1] > lengths[i + 1][j]) {
      j++;
    } else {
      spans.add(TextSpan(text: left[i++], style: changed));
    }
  }
  return TextSpan(children: spans);
}

Widget _value(
  BuildContext context,
  JournalSync sync,
  SyncConflict conflict,
  SyncVariant variant, {
  bool highlight = false,
}) {
  final s = Strings.of(context);
  final text = variant.value;
  if (conflict.kind == 'statsPreference') {
    return Text(
      StatsMetric.parse(text)?.map((m) => statsLabel(s, m)).join(' · ') ??
          s.readError,
    );
  }
  if (conflict.kind == 'holidayPreference') {
    return Text(switch ((conflict.title, text)) {
      ('holidayEnabled', '1') => s.settingsOn,
      ('holidayEnabled', '0') => s.settingsOff,
      ('holidayRegion', null) => s.holidayAutomatic,
      ('holidayRegion', final code?) when holidayRegionCodes.contains(code) =>
        holidayRegionName(code, s.localeName),
      _ => s.readError,
    });
  }
  if (conflict.kind == 'preference') {
    if (conflict.title == 'theme') return Text(AppTheme.fromKey(text).label(s));
    return Text(
      text == null ? s.systemLanguage : languageNames[text] ?? s.readError,
    );
  }
  if (conflict.kind == 'attachment') {
    if (conflict.field == 'deleted') {
      return text == '1'
          ? Text(s.mediaRemove, style: TextStyle(color: context.palette.danger))
          : Text(s.syncAttachmentKeep);
    }
    // Never display raw attachment metadata or file bytes.
    if (text == null) return Text(s.mediaRemove);
    try {
      if (jsonDecode(text) case [String _, int duration, int bytes]) {
        final size = NumberFormat.decimalPattern(s.localeName);
        return Text(
          [
            if (duration > 0)
              '${duration ~/ 60000}:${((duration ~/ 1000) % 60).toString().padLeft(2, '0')}',
            if (bytes < 1024)
              '${size.format(bytes)} B'
            else
              '${size.format(bytes / 1024)} KiB',
          ].join(' · '),
        );
      }
    } on FormatException {
      return Text(s.mediaOpenError);
    }
    return Text(s.mediaOpenError);
  }
  if (conflict.field == 'deleted' && conflict.kind == 'areaClosure') {
    return Text(text == '1' ? s.areaReopenToday : s.areaCloseToday);
  }
  if (conflict.field == 'deleted') {
    return text == '1'
        ? Text(s.syncRemoved, style: TextStyle(color: context.palette.danger))
        : Text(s.syncKeep);
  }
  if (text == null && conflict.field == 'folder') return Text(s.notesUnfiled);
  if (text == null && conflict.field == 'parent') return Text(s.notesMyFolders);
  if (conflict.field == 'color' && text == null) return Text(s.colorAuto);
  if (conflict.field == 'area' && text == null) return Text(s.planNoArea);
  if (conflict.field == 'offset' && text == null) return Text(s.alertOff);
  if (conflict.field == 'stop' && text == null) return Text(s.repeatUnlimited);
  if (text == null || text.trim().isEmpty) return Text(s.syncCleared);
  final icon = areaIcons[text];
  if (conflict.field == 'icon' && icon != null) {
    return Icon(
      icon.$1,
      size: 30,
      color: context.palette.accent,
      semanticLabel: icon.$2,
    );
  }
  final label = _displayValue(context, sync, conflict, text);
  const style = TextStyle(fontWeight: FontWeight.w600);
  if (highlight &&
      const {
        'title',
        'name',
        'question',
        'details',
        'body',
        'note',
      }.contains(conflict.field)) {
    final other = conflict.variants.where((v) => v.value != text).firstOrNull;
    if (other != null) {
      return Text.rich(
        _highlight(context.palette, label, other.value ?? ''),
        style: style,
      );
    }
  }
  return Text(label, style: style);
}

class _ConflictPage extends StatefulWidget {
  const _ConflictPage({required this.source});
  final SyncConflictSection source;
  JournalSync get sync => source.sync;

  @override
  State<_ConflictPage> createState() => _ConflictPageState();
}

class _ConflictPageState extends State<_ConflictPage> {
  bool _saving = false;

  Future<void> _editNote(
    SyncConflict conflict,
    SyncNotePreview preview, {
    required bool keepBoth,
  }) async {
    final source = widget.source;
    final access = _protection(context);
    final generation = access?.generation;
    bool active() =>
        mounted &&
        source._active &&
        access?.blocked != true &&
        generation == access?.generation &&
        identical(_protection(context), access);
    if (_saving || !active()) return;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: keepBoth,
      builder: (_) => source._guard(
        _NoteResolution(
          sync: source.sync,
          conflict: conflict,
          preview: preview,
          keepBoth: keepBoth,
          onConfirm: (text) async {
            if (!active()) throw StateError('Session changed');
            if (text == null) {
              await source.sync.keepBothNotes(preview);
            } else {
              await source.sync.mergeNote(preview, text);
            }
          },
        ),
        dialog: true,
      ),
    );
    if (!mounted || !active() || accepted == null) return;
    if (accepted) {
      source.onChanged();
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).syncStale)));
    }
  }

  Future<void> _select(SyncConflict conflict, SyncVariant choice) async {
    final access = _protection(context);
    if (_saving || !widget.source._active || access?.blocked == true) return;
    final generation = access?.generation;
    final source = widget.source;
    final sync = widget.sync;
    final device = sync.deviceId;
    Set<(String, String, String?)> snapshot(SyncConflict value) => {
      for (final v in value.variants) (v.operationId, v.deviceId, v.value),
    };
    final variants = snapshot(conflict);
    final result = conflict.kind == 'plan' && conflict.field == 'exceptions'
        ? sync.previewPlanChoice(conflict, choice)
        : choice;
    final s = Strings.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => source._guard(
        AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          title: Text(s.syncChoose),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(_title(s, widget.sync, conflict), style: _heading),
              Text(
                _field(s, conflict),
                style: TextStyle(color: context.palette.muted),
              ),
              _value(context, sync, conflict, result),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              key: const ValueKey('sync-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.confirm),
            ),
          ],
        ),
        dialog: true,
      ),
    );
    if (accepted != true ||
        !mounted ||
        !widget.source._active ||
        access?.blocked == true ||
        access?.generation != generation ||
        !identical(_protection(context), access)) {
      return;
    }
    setState(() => _saving = true);
    try {
      // A receipt for another record may change the queue while the dialog is open.
      final current = sync.conflicts
          .where(
            (c) => c.recordId == conflict.recordId && c.field == conflict.field,
          )
          .firstOrNull;
      if (device != sync.deviceId ||
          current == null ||
          current.title != conflict.title ||
          !setEquals(variants, snapshot(current))) {
        throw StateError('Stale selection');
      }
      await sync.resolve(conflict, choice.operationId);
      if (mounted &&
          widget.source._active &&
          access?.blocked != true &&
          access?.generation == generation) {
        widget.source.onChanged();
      }
    } catch (error) {
      if (!mounted ||
          access?.blocked == true ||
          !widget.source._active ||
          access?.generation != generation) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error is StateError ? s.syncStale : s.saveError),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            s.syncConflicts,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: IconButton(
            tooltip: s.back,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: _saving ? null : () => Navigator.of(context).maybePop(),
          ),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ValueListenableBuilder(
                valueListenable: widget.sync.revision,
                builder: (_, _, _) {
                  if (!widget.source._active) return Text(s.authSessionEnded);
                  final conflicts = widget.sync.conflicts;
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: conflicts.length + 1,
                    itemBuilder: (context, index) => index == 0
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              widget.source._summary(context, conflicts.length),
                              Text(
                                conflicts.isEmpty
                                    ? s.syncNoConflicts
                                    : s.syncConflictHint,
                                style: TextStyle(
                                  color: context.palette.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (conflicts.isNotEmpty)
                                Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: TextButton(
                                    key: const ValueKey('sync-later'),
                                    onPressed: _saving
                                        ? null
                                        : () => Navigator.maybePop(context),
                                    child: Text(s.syncDecideLater),
                                  ),
                                ),
                              if (_saving) const LinearProgressIndicator(),
                            ],
                          )
                        : _fieldCard(s, conflicts[index - 1]),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldCard(Strings s, SyncConflict conflict) {
    final local = widget.sync.deviceId;
    final preview =
        conflict.kind == 'note' &&
            (conflict.field == 'title' || conflict.field == 'body')
        ? widget.sync.previewNote(conflict)
        : null;
    return Container(
      key: ValueKey('sync-field-${conflict.recordId}-${conflict.field}'),
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(context.palette.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(_title(s, widget.sync, conflict), style: _heading),
          ),
          Text(
            _field(s, conflict),
            style: TextStyle(color: context.palette.accent),
          ),
          LayoutBuilder(
            builder: (context, bounds) {
              final wide =
                  bounds.maxWidth >=
                  MediaQuery.textScalerOf(context).scale(14) * 36;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final variant in conflict.variants)
                    Container(
                      width: wide
                          ? (bounds.maxWidth - 12) / 2
                          : bounds.maxWidth,
                      decoration: BoxDecoration(
                        color: context.palette.raised,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.devices_rounded,
                                color: context.palette.muted,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  variant.deviceId == local
                                      ? s.syncLocalVersion
                                      : widget.source.deviceNames[variant
                                                .deviceId] ??
                                            '${s.syncOtherDevice} · ${_shortId(variant.deviceId)}',
                                  style: TextStyle(
                                    color: context.palette.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _value(
                            context,
                            widget.sync,
                            conflict,
                            variant,
                            highlight: true,
                          ),
                          OutlinedButton(
                            key: ValueKey(
                              'sync-choose-${conflict.field}-${variant.operationId}',
                            ),
                            onPressed: _saving
                                ? null
                                : () => _select(conflict, variant),
                            child: Text(
                              s.syncChoose,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          if (preview != null)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  key: ValueKey(
                    'sync-merge-${conflict.recordId}-${conflict.field}',
                  ),
                  onPressed: _saving
                      ? null
                      : () => _editNote(conflict, preview, keepBoth: false),
                  child: Text(s.syncMergeManually, textAlign: TextAlign.center),
                ),
                if (preview.canKeepBoth)
                  OutlinedButton(
                    key: ValueKey(
                      'sync-both-${conflict.recordId}-${conflict.field}',
                    ),
                    onPressed: _saving
                        ? null
                        : () => _editNote(conflict, preview, keepBoth: true),
                    child: Text(s.syncKeepBoth, textAlign: TextAlign.center),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
