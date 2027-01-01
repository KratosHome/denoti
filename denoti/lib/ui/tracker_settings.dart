import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart';
import 'counter_history.dart';
import 'editor_frame.dart';
import 'journal_integer.dart';
import 'native_services.dart';
import 'period_history.dart';
import 'sync_editor.dart';
import 'track_reminder.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(fontSize: 14, color: context.palette.muted, height: 1.45);
const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

Future<void> refreshTrackReminder(
  BuildContext context,
  JournalStore store,
) async {
  final strings = Strings.of(context);
  if (!await syncTrackReminder(store, strings) && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.reminderError)));
  }
}

Future<void> showTrackerSettings(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final setup = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 540),
    backgroundColor: context.palette.background,
    builder: (_) => _TrackerEditor(store, onChanged),
  );
  if (setup == true && context.mounted) {
    await showPeriodHistory(context, store, () {
      onChanged();
      refreshTrackReminder(context, store);
    });
  }
}

class _TrackerEditor extends StatefulWidget {
  const _TrackerEditor(this.store, this.onChanged);
  final JournalStore store;
  final VoidCallback onChanged;

  @override
  State<_TrackerEditor> createState() => _TrackerEditorState();
}

class _TrackerEditorState extends State<_TrackerEditor> {
  late TrackerSettings _initial = widget.store.trackerSettings;
  late final _relationship = widget.store
      .listAreas()
      .where((a) => a.id == 'love')
      .firstOrNull;
  late TrackerSettings _settings = _initial;
  bool _holdingSync = false;
  bool _saving = false;
  String? _error;

  Strings get s => Strings.of(context);

  @override
  void initState() {
    super.initState();
    _holdSync(true);
  }

  @override
  void dispose() {
    _holdSync(false);
    super.dispose();
  }

  void _holdSync(bool hold) {
    if (_holdingSync == hold) return;
    _holdingSync = hold;
    syncEditors(widget.store).value += hold ? 1 : -1;
  }

  // Only the counter switch and emoji can change on another device.
  void _refreshCounter() {
    final latest = widget.store.trackerSettings;
    _settings = _settings.copyWith(
      counter: _settings.counter == _initial.counter ? latest.counter : null,
      emoji: _settings.emoji == _initial.emoji ? latest.emoji : null,
    );
    _initial = latest;
  }

  Future<void> _openCounterHistory() async {
    if (!_holdingSync || _saving) return;
    _holdSync(false);
    try {
      await showCounterHistory(context, widget.store, widget.onChanged);
    } finally {
      if (mounted) _holdSync(true);
    }
    if (!mounted) return;
    try {
      setState(_refreshCounter);
    } on Object {
      setState(() => _error = s.readError);
    }
  }

  void _set(TrackerSettings value) => setState(() {
    _settings = value;
    _error = null;
  });

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final strings = s;
    final store = widget.store;
    try {
      _refreshCounter();
    } on Object {
      setState(() => _error = strings.readError);
      return;
    }
    final cycle = _settings.cycleLength;
    final period = _settings.periodLength;
    if (_settings.cycle &&
        (cycle == 0 ||
            period == 0 ||
            (cycle != null && period != null && period > cycle))) {
      setState(() => _error = strings.lengthError);
      return;
    }
    final settings = _settings.cycle
        ? _settings
        : _settings.copyWith(
            reminders: false,
            cycleLength: _initial.cycleLength,
            periodLength: _initial.periodLength,
          );
    setState(() => _saving = true);
    try {
      store.setTrackerSettings(settings);
      if (hasAppleServices && (settings.reminders || _initial.reminders)) {
        final ok = await syncTrackReminder(
          store,
          strings,
          requestPermission: settings.reminders && !_initial.reminders,
        );
        if (!ok) {
          // The trackers work offline even when notifications are unavailable.
          final disabled = settings.copyWith(reminders: false);
          store.setTrackerSettings(disabled);
          if (!mounted) return;
          widget.onChanged();
          setState(() {
            _settings = disabled;
            _saving = false;
            _error = strings.reminderError;
          });
          return;
        }
      }
      if (!mounted) return;
      widget.onChanged();
      Navigator.pop(
        context,
        settings.cycle && !_initial.cycle && store.periods().isEmpty,
      );
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = strings.saveError;
      });
    }
  }

  Future<void> _chooseTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (mounted && picked != null) {
      _set(
        _settings.copyWith(reminderMinutes: picked.hour * 60 + picked.minute),
      );
    }
  }

  TimeOfDay get _time => TimeOfDay(
    hour: _settings.reminderMinutes ~/ 60,
    minute: _settings.reminderMinutes % 60,
  );

  Widget _toggle(
    String key,
    String title,
    bool value,
    ValueChanged<bool> change,
  ) => SwitchListTile.adaptive(
    key: ValueKey(key),
    contentPadding: EdgeInsets.zero,
    activeTrackColor: context.palette.accent,
    title: Text(title, style: _title),
    value: value,
    onChanged: change,
  );

  Widget _length(
    String key,
    String label,
    int? days,
    ValueChanged<int?> change,
  ) => Row(
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      const SizedBox(width: 10),
      SizedBox(
        width: 96,
        child: TextFormField(
          key: ValueKey(key),
          initialValue: days == null
              ? ''
              : NumberFormat('0', s.localeName).format(days),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          maxLength: 3,
          inputFormatters: [JournalIntegerFormatter()],
          decoration: InputDecoration(
            isDense: true,
            hintText: '—',
            counterText: '',
            filled: true,
            fillColor: context.palette.field,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (value) => change(int.tryParse(asciiDigits(value))),
        ),
      ),
    ],
  );

  Widget _counter() {
    final area = _relationship;
    return JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _toggle(
            'tracker-counter',
            s.emojiCounter,
            _settings.counter,
            (v) => _set(_settings.copyWith(counter: v)),
          ),
          Text(s.counterHint, style: _caption(context)),
          if (_settings.counter) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 4,
              runSpacing: 6,
              children: [
                for (final emoji in TrackerSettings.counterEmojis)
                  Semantics(
                    button: true,
                    selected: _settings.emoji == emoji,
                    child: InkWell(
                      key: ValueKey('emoji-$emoji'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _set(_settings.copyWith(emoji: emoji)),
                      child: Container(
                        alignment: Alignment.center,
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: _settings.emoji == emoji
                              ? context.palette.softAccent
                              : context.palette.raised,
                          border: Border.all(
                            color: _settings.emoji == emoji
                                ? context.palette.accent
                                : context.palette.border,
                          ),
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 22),
                          textScaler: TextScaler.noScaling,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (area != null && !area.visible)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  s.privateCounterHidden,
                  style: TextStyle(color: context.palette.gold),
                ),
              ),
            if (_initial.counter)
              _history(
                'tracker-counter-history',
                s.counterStats,
                _openCounterHistory,
              ),
          ] else if (_initial.counter) ...[
            const SizedBox(height: 8),
            Text(
              s.privateRestore,
              style: _caption(context).copyWith(color: context.palette.accent),
            ),
          ],
        ],
      ),
    );
  }

  Widget _history(String id, String label, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: ListTile(
      key: ValueKey(id),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: context.palette.raised,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Icon(
        Icons.calendar_month_outlined,
        color: context.palette.accent,
        size: 20,
      ),
      title: Text(
        label,
        style: _title.copyWith(color: context.palette.accent, fontSize: 14),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: context.palette.muted),
      onTap: onTap,
    ),
  );

  Widget _cycle() => JournalCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _toggle(
          'tracker-cycle',
          s.cycle,
          _settings.cycle,
          (v) => _set(_settings.copyWith(cycle: v)),
        ),
        if (_settings.cycle) ...[
          Text(s.cycleHint, style: _caption(context)),
          const SizedBox(height: 14),
          _length(
            'cycle-length',
            s.cycleLength,
            _settings.cycleLength,
            (v) => _set(_settings.copyWith(cycleLength: v)),
          ),
          const SizedBox(height: 10),
          _length(
            'period-length',
            s.periodLength,
            _settings.periodLength,
            (v) => _set(_settings.copyWith(periodLength: v)),
          ),
          if (hasAppleServices) ...[
            const SizedBox(height: 10),
            Divider(color: context.palette.border),
            _toggle(
              'tracker-reminders',
              s.reminder,
              _settings.reminders,
              (v) => _set(_settings.copyWith(reminders: v)),
            ),
            Text(s.reminderHint, style: _caption(context)),
            if (_settings.reminders)
              ListTile(
                key: const ValueKey('tracker-time'),
                contentPadding: EdgeInsets.zero,
                onTap: _chooseTime,
                title: Text(s.reminderTime),
                subtitle: Text(s.reminderBody, style: _caption(context)),
                trailing: Text(
                  _time.format(context),
                  style: _title.copyWith(color: context.palette.accent),
                ),
              ),
          ],
          if (_initial.cycle)
            _history(
              'tracker-cycle-history',
              s.periodHistory,
              () => showPeriodHistory(context, widget.store, () {
                widget.onChanged();
                refreshTrackReminder(context, widget.store);
              }),
            ),
        ] else
          Text(
            _initial.cycle ? s.privateRestore : s.periodHistory,
            style: _initial.cycle
                ? _caption(context).copyWith(color: context.palette.accent)
                : _caption(context),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: EditorFrame(
          shrinkWrap: true,
          header: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.privateTrackers,
                    style: _title.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          action: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                  child: Text(
                    _error!,
                    style: TextStyle(color: context.palette.pink),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: FilledButton(
                  key: const ValueKey('tracker-save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    foregroundColor: context.palette.onAccent,
                    backgroundColor: context.palette.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: _title.copyWith(fontFamily: 'Manrope'),
                  ),
                  onPressed: _saving ? null : _save,
                  child: Text(s.save),
                ),
              ),
            ],
          ),
          child: IgnorePointer(
            ignoring: _saving,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _counter(),
                  const SizedBox(height: 12),
                  _cycle(),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: context.palette.muted,
                        size: 19,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(s.privacyHint, style: _caption(context)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
