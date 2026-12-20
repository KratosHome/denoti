import 'package:flutter/foundation.dart' show ValueListenable, setEquals;
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';
import 'protection.dart';

const _panel = Color(0xff181e34);
const _accent = Color(0xffc2b0ff);
const _muted = Color(0xffbdc4dd);
const _danger = Color(0xffffa1c2);
const _heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w800);

class SyncConflictSection extends StatelessWidget {
  const SyncConflictSection({
    super.key,
    required this.sync,
    required this.onChanged,
    this.activeSync,
  });

  final JournalSync sync;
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

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final format = NumberFormat.decimalPattern(s.localeName);
    return ValueListenableBuilder(
      valueListenable: sync.revision,
      builder: (_, _, _) {
        final count = sync.conflicts.length;
        return Material(
          color: _panel,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('sync-conflicts'),
            onTap: () {
              if (!_active || _protection(context)?.blocked == true) return;
              Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => _guard(_ConflictPage(source: this)),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    count == 0
                        ? Icons.sync_rounded
                        : Icons.compare_arrows_rounded,
                    color: count == 0 ? _accent : const Color(0xfff8cd86),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          '${s.syncConflicts} · ${format.format(count)}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${s.syncQueue} · ${format.format(sync.pendingCount)}',
                          style: const TextStyle(color: _muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: _muted),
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
  'name' => s.syncAreaName,
  'icon' => s.syncAreaIcon,
  'question' => s.syncAreaQuestion,
  _ => s.syncEntry,
};

String _title(Strings s, SyncConflict conflict) => conflict.title.trim().isEmpty
    ? '${s.syncEntry} · ${_shortId(conflict.recordId)}'
    : conflict.title;

Widget _value(Strings s, SyncConflict conflict, SyncVariant variant) {
  final text = variant.value;
  if (conflict.field == 'deleted') {
    return text == '1'
        ? Text(s.syncRemoved, style: const TextStyle(color: _danger))
        : Text(s.syncKeep);
  }
  if (text == null || text.trim().isEmpty) return Text(s.syncCleared);
  final icon = areaIcons[text];
  if (conflict.field == 'icon' && icon != null) {
    return Icon(icon.$1, size: 30, color: _accent, semanticLabel: icon.$2);
  }
  return Text(text, style: const TextStyle(fontWeight: FontWeight.w600));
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
              Text(_title(s, conflict), style: _heading),
              Text(_field(s, conflict), style: const TextStyle(color: _muted)),
              _value(s, conflict, choice),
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
                  final count = NumberFormat.decimalPattern(s.localeName)
                      .format(widget.sync.pendingCount);
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: conflicts.length + 1,
                    itemBuilder: (context, index) => index == 0
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              Text('${s.syncQueue} · $count', style: _heading),
                              Text(
                                s.syncQueueHint,
                                style: const TextStyle(color: _muted),
                              ),
                              Text(
                                conflicts.isEmpty
                                    ? s.syncNoConflicts
                                    : s.syncConflictHint,
                                style: const TextStyle(
                                  color: _accent,
                                  fontWeight: FontWeight.w700,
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
    return Container(
      key: ValueKey('sync-field-${conflict.recordId}-${conflict.field}'),
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Semantics(
            header: true,
            child: Text(_title(s, conflict), style: _heading),
          ),
          Text(_field(s, conflict), style: const TextStyle(color: _accent)),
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
                        color: const Color(0xff101528),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.devices_rounded,
                                color: _muted,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  variant.deviceId == local
                                      ? s.syncLocalVersion
                                      : _shortId(variant.deviceId),
                                  style: const TextStyle(color: _muted),
                                ),
                              ),
                            ],
                          ),
                          _value(s, conflict, variant),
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
        ],
      ),
    );
  }
}
