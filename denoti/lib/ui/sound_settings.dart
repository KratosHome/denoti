import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../data/notification_schedule.dart';
import '../l10n/generated/strings.dart';
import 'alarm_session.dart';
import 'alerts.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'track_reminder.dart';

String soundLabel(Strings s, JournalStore store, String? sound) =>
    switch (sound) {
      null || 'inherit' => s.soundInherit,
      'silent' => s.soundSilent,
      'system' => s.soundSystem,
      'dew' => s.soundDew,
      'orbit' => s.soundOrbit,
      'chime' => s.soundChime,
      'tide' => s.soundTide,
      _ => store.customSounds[sound] ?? s.soundSystem,
    };

Future<void> showSoundSettings(BuildContext context, JournalStore store) =>
    Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => _Sounds(store: store)));

/// Null cancels. 'inherit' clears an override, distinct from choosing the system sound.
Future<String?> chooseSound(
  BuildContext context,
  JournalStore store, {
  required String group,
  String? areaId,
  String? selected,
  bool groupDefault = false,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    builder: (_) => _Sounds(
      store: store,
      picker: true,
      groupDefault: groupDefault,
      selected: selected ?? 'inherit',
      group: group,
      areaId: areaId,
    ),
  ),
);

class _Sounds extends StatefulWidget {
  const _Sounds({
    required this.store,
    this.picker = false,
    this.groupDefault = false,
    this.group,
    this.selected,
    this.areaId,
  });
  final JournalStore store;
  final bool picker, groupDefault;
  final String? group, selected, areaId;
  @override
  State<_Sounds> createState() => _SoundsState();
}

class _SoundsState extends State<_Sounds> {
  TextStyle get _label => TextStyle(
    fontWeight: FontWeight.w700,
    color: context.palette.text,
    fontSize: 16,
  );
  TextStyle get _caption =>
      TextStyle(color: context.palette.muted, fontSize: 13, height: 1.42);

  JournalStore get store => widget.store;
  bool get _alarm => widget.group == 'alarm';
  String? _playing;
  int _previewRevision = 0;
  bool _busy = false;
  Timer? _reset;

  @override
  void initState() {
    super.initState();
    if (!widget.picker) unawaited(alertsFor(store).refresh());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_alarm &&
        ModalRoute.isCurrentOf(context) == false &&
        _playing != null) {
      unawaited(_stop());
    }
  }

  @override
  void dispose() {
    _reset?.cancel();
    if (_playing != null) unawaited(_stop());
    super.dispose();
  }

  Future<void> _stop() async {
    _previewRevision++;
    _reset?.cancel();
    if (_playing == null) return;
    _playing = null;
    try {
      await alertsChannel.invokeMethod<void>('stopPreview');
    } on Object {
      // No player is active when the channel is unavailable.
    }
  }

  void _error(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _preview(String id) async {
    if (_busy) return;
    final s = Strings.of(context);
    final stop = _playing == id;
    final stopping = _stop();
    final revision = _previewRevision;
    setState(() => _playing = stop ? null : id);
    await stopping;
    if (stop || !mounted || revision != _previewRevision) return;
    try {
      if (!_alarm && builtInSounds.contains(id)) await installSounds();
      if (!mounted || revision != _previewRevision) return;
      final duration = await alertsChannel.invokeMethod<int>('preview', {
        'sound': id,
        if (_alarm) 'alarm': true,
      });
      if (!mounted || revision != _previewRevision) return;
      if (duration == null || duration <= 0) {
        throw const FormatException('Invalid preview duration');
      }
      _reset = Timer(Duration(milliseconds: duration), () {
        if (mounted && _playing == id) setState(() => _playing = null);
      });
    } on Object {
      if (!mounted || revision != _previewRevision) return;
      setState(() => _playing = null);
      _error(s.soundInvalid);
    }
  }

  Future<void> _import() async {
    if (_busy) return;
    final s = Strings.of(context);
    setState(() => _busy = true);
    await _stop();
    try {
      if (!mounted) return;
      final file = await alertsChannel.invokeMapMethod<String, String>(
        'importSound',
      );
      if (file == null) return;
      final id = file['id']!;
      try {
        store.addSound(id, file['label']!);
      } on Object {
        await alertsChannel.invokeMethod<bool>('deleteSound', {'sound': id});
        rethrow;
      }
      if (mounted && widget.picker) Navigator.pop(context, id);
    } on PlatformException catch (e) {
      _error(e.code == 'tooLong' ? s.soundLimit : s.soundInvalid);
    } on Object {
      _error(s.soundInvalid);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reschedule(JournalStore db, Strings s) async {
    // Finish replacing queued notifications even if settings closed during I/O.
    if (mounted) {
      await syncAlerts(context, db);
    } else {
      await alertsFor(db).refresh();
    }
    if (db.alarms().isNotEmpty) {
      if (mounted) {
        await syncAlarms(context, db);
      } else {
        await alarmsFor(db).refresh(s);
      }
    }
    if (db.trackerSettings.reminders && !await syncTrackReminder(db, s)) {
      _error(s.reminderError);
    }
  }

  Future<void> _delete(String id) async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(s.soundRemove),
        content: Text('${soundLabel(s, store, id)}\n\n${s.soundRemoveHint}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('sound-delete-confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(
              s.soundRemove,
              style: TextStyle(color: dialog.palette.danger),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final db = store;
    var removed = false;
    setState(() => _busy = true);
    try {
      await _stop();
      // Native removal is idempotent. Keep the library entry for retries.
      final deleted = await alertsChannel.invokeMethod<bool>('deleteSound', {
        'sound': id,
      });
      if (deleted != true) {
        _error(s.soundRemoveFailed);
        return;
      }
      db.removeSound(id);
      removed = true;
      await _reschedule(db, s);
    } on Object {
      _error(removed ? s.alertFailed : s.soundRemoveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _group(String key) async {
    if (_busy) return;
    final isArea = key.startsWith('area:');
    final s = Strings.of(context);
    await _stop();
    if (!mounted) return;
    setState(() {});
    final choice = await chooseSound(
      context,
      store,
      group: key,
      groupDefault: true,
      selected: store.soundFor(key) ?? (isArea ? 'inherit' : 'system'),
    );
    if (!mounted) return;
    if (choice == null) return;
    try {
      store.setSound(key, choice == 'inherit' ? null : choice);
      setState(() {});
      await _reschedule(store, s);
    } on Object {
      _error(s.alertFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 18, 10),
                  child: Row(
                    children: [
                      IconButton(
                        key: const ValueKey('sounds-back'),
                        tooltip: s.back,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: context.palette.accent,
                          size: 20,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.picker ? s.alertSound : s.alertSounds,
                          style: _label.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (_busy)
                        const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: widget.picker ? _picker(s) : _settings(s),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _settings(Strings s) {
    final areas = store
        .listAreas()
        .where((a) => a.id != 'cycle' && a.visible)
        .toList();
    Widget row(String group, String title, Widget badge) {
      final choice =
          store.soundFor(group) ??
          (group.startsWith('area:') ? 'inherit' : 'system');
      return ListTile(
        key: ValueKey('sound-group-$group'),
        leading: badge,
        title: Text(title, style: _label),
        subtitle: Text(soundLabel(s, store, choice), style: _caption),
        trailing: Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: context.palette.muted,
        ),
        onTap: () => _group(group),
      );
    }

    return [
      ValueListenableBuilder<AlertState>(
        valueListenable: alertsFor(store).state,
        builder: (context, value, _) {
          final ok = value.status == 'ok';
          return _panel([
            ListTile(
              key: const ValueKey('notifications-permission'),
              leading: _badge(
                ok
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_outlined,
                ok ? context.palette.mint : context.palette.accent,
              ),
              title: Text(ok ? s.alertEnabled : s.enableAlerts, style: _label),
              subtitle: value.status == 'denied'
                  ? Text(s.alertDenied, style: _caption)
                  : null,
              trailing: Icon(
                ok ? Icons.check_rounded : Icons.chevron_right_rounded,
                color: ok ? context.palette.mint : context.palette.muted,
              ),
              onTap: ok ? null : () => enableAlerts(context, store),
            ),
          ]);
        },
      ),
      _heading(s.soundGroups),
      _panel([
        row(
          'task',
          s.tasks,
          _badge(Icons.checklist_rounded, context.palette.accent),
        ),
        row(
          'journal',
          s.journalPromptTitle,
          _badge(Icons.menu_book_rounded, context.palette.accent),
        ),
        row(
          'goal',
          s.goalsTitle,
          _badge(Icons.flag_outlined, context.palette.mint),
        ),
        row(
          'reminder',
          s.reminders,
          _badge(Icons.notifications_none_rounded, context.palette.mint),
        ),
        row(
          'alarm',
          s.alarms,
          _badge(Icons.alarm_rounded, context.palette.gold),
        ),
        row('cycle', s.cycle, const AreaBadge('cycle')),
      ]),
      _heading(s.soundCustom),
      _panel([
        _importRow(s),
        for (final id in store.customSounds.keys) _sound(s, id, manage: true),
      ]),
      _hint(s.soundImportHint),
      if (areas.isNotEmpty) ...[
        _heading(s.areas),
        _panel([
          for (final area in areas)
            row(
              'area:${area.id}',
              areaTitle(s, area),
              AreaBadge(area.id, icon: area.icon),
            ),
        ]),
        _hint(s.soundAreaHint),
      ],
      _hint(s.alertHorizon),
      _hint(s.alarmHorizon),
    ];
  }

  List<Widget> _picker(Strings s) {
    final group = widget.group!;
    final individual = !widget.groupDefault;
    final inherited = group.startsWith('area:') || individual;
    final custom = store.customSounds.keys;
    return [
      _panel([
        if (inherited)
          _sound(
            s,
            'inherit',
            detail: group.startsWith('area:')
                ? null
                : soundLabel(
                    s,
                    store,
                    effectiveSound(store, group, areaId: widget.areaId),
                  ),
          ),
        _sound(s, 'system'),
        if (group != 'alarm') _sound(s, 'silent'),
      ]),
      _heading(s.soundBuiltIn),
      _panel([for (final id in builtInSounds) _sound(s, id)]),
      _heading(s.soundCustom),
      _panel([_importRow(s), for (final id in custom) _sound(s, id)]),
      _hint(s.soundImportHint),
    ];
  }

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 12),
    child: Text(title, style: _label.copyWith(fontSize: 17)),
  );
  Widget _hint(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
    child: Text(title, style: _caption),
  );
  Widget _panel(List<Widget> children) => Material(
    color: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.palette.radius),
      side: BorderSide(color: context.palette.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final child in children) ...[
          if (child != children.first)
            Divider(
              color: context.palette.border,
              height: 1,
              indent: 60,
              endIndent: 14,
            ),
          child,
        ],
      ],
    ),
  );
  Widget _badge(IconData icon, Color color) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(10),
    ),
    child: SizedBox.square(
      dimension: 32,
      child: Icon(icon, color: color, size: 19),
    ),
  );
  Widget _importRow(Strings s) => ListTile(
    key: const ValueKey('sound-import'),
    leading: _badge(Icons.file_upload_outlined, context.palette.accent),
    title: Text(
      s.soundAdd,
      style: _label.copyWith(color: context.palette.accent),
    ),
    onTap: _busy ? null : _import,
  );
  Widget _sound(Strings s, String id, {String? detail, bool manage = false}) {
    final selected = id == widget.selected;
    final simple = const ['silent', 'system', 'inherit'].contains(id);
    final playing = id == _playing;
    final (icon, color) = switch (id) {
      'silent' => (Icons.volume_off_outlined, context.palette.muted),
      'inherit' => (Icons.layers_outlined, context.palette.muted),
      'system' => (Icons.volume_up_outlined, context.palette.accent),
      'dew' => (Icons.water_drop_outlined, context.palette.blue),
      'orbit' => (Icons.blur_circular_rounded, context.palette.accent),
      'chime' => (Icons.notifications_none_rounded, context.palette.gold),
      'tide' => (Icons.waves_rounded, context.palette.mint),
      _ => (Icons.audiotrack_outlined, context.palette.pink),
    };
    final preview = IconButton(
      key: ValueKey('sound-preview-$id'),
      tooltip: playing ? (_alarm ? s.alarmStop : s.close) : s.soundPreview,
      onPressed: _busy ? null : () => _preview(id),
      style: _alarm
          ? IconButton.styleFrom(
              minimumSize: const Size.square(48),
              backgroundColor: color.withValues(alpha: playing ? .22 : .1),
            )
          : null,
      icon: Icon(
        playing
            ? Icons.stop_circle_outlined
            : Icons.play_circle_outline_rounded,
        color: color,
        size: 26,
      ),
    );
    final tile = Semantics(
      selected: selected,
      child: ListTile(
        key: ValueKey('sound-item-$id'),
        tileColor: _alarm && selected
            ? context.palette.accent.withValues(alpha: .08)
            : null,
        contentPadding: const EdgeInsetsDirectional.only(
          start: 16,
          end: 8,
          top: 2,
          bottom: 2,
        ),
        leading: _badge(icon, color),
        title: Text(
          soundLabel(s, store, id),
          style: _label.copyWith(
            color: selected ? context.palette.accent : null,
          ),
        ),
        subtitle: detail == null ? null : Text(detail, style: _caption),
        onTap: _busy
            ? null
            : manage
            ? () => _preview(id)
            : () => Navigator.pop(context, id),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!simple && !_alarm) preview,
            if (manage)
              IconButton(
                key: ValueKey('sound-delete-$id'),
                tooltip: s.soundRemove,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: context.palette.danger,
                ),
                onPressed: _busy ? null : () => _delete(id),
              )
            else
              SizedBox.square(
                dimension: 36,
                child: Icon(
                  selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: selected
                      ? context.palette.accent
                      : context.palette.muted,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
    if (!_alarm || simple) return tile;
    return Row(
      children: [
        Expanded(child: tile),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
          child: preview,
        ),
      ],
    );
  }
}
