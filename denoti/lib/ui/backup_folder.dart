part of 'protection_page.dart';

enum _FolderOperation { load, choose, remove, deliver }

/// The folder permission and archive history stay on the native side.
class _BackupFolder extends ChangeNotifier {
  ({String name, bool pending, int? lastSavedAt})? _status;
  String? get name => _status?.name;
  bool get pending => _status?.pending ?? false;
  int? get lastSavedAt => _status?.lastSavedAt;
  bool error = false;
  int _generation = 0;
  _FolderOperation? _operation;
  bool _queued = false;

  bool get busy => _operation != null;
  bool get choosing => _operation == _FolderOperation.choose;
  bool get delivering => _operation == _FolderOperation.deliver;

  Future<void> load({bool retryPending = false}) =>
      _run(_FolderOperation.load, retryPending: retryPending);
  Future<void> choose() => _run(_FolderOperation.choose);
  Future<void> remove() => _run(_FolderOperation.remove);
  Future<void> deliver() => _run(_FolderOperation.deliver);

  Future<void> _run(
    _FolderOperation operation, {
    bool retryPending = false,
  }) async {
    if (busy && !(delivering && operation == _FolderOperation.remove)) {
      if (operation == _FolderOperation.deliver || retryPending) _queued = true;
      return;
    }
    final generation = ++_generation;
    _operation = operation;
    error = false;
    notifyListeners();
    try {
      if (operation == _FolderOperation.remove) {
        final removed = await _backupChannel.invokeMethod<bool>(
          'removeAutomaticBackupFolder',
        );
        if (generation != _generation) return;
        if (removed != true) throw const FormatException();
        _status = null;
        return;
      }
      final status = await _backupChannel.invokeMapMethod<String, Object?>(
        switch (operation) {
          _FolderOperation.choose => 'chooseAutomaticBackupFolder',
          _FolderOperation.deliver => 'saveAutomaticBackupToFolder',
          _ => 'getAutomaticBackupFolder',
        },
      );
      if (generation != _generation) return;
      if (status == null) {
        if (operation != _FolderOperation.choose) _status = null;
        return;
      }
      final label = status['name'];
      final waiting = status['pending'];
      if (label is! String || label.isEmpty || waiting is! bool) {
        throw const FormatException();
      }
      final savedAt = status['lastSavedAt'] as int?;
      if (savedAt != null && (savedAt <= 0 || savedAt > 8640000000000000)) {
        throw const FormatException();
      }
      _status = (name: label, pending: waiting, lastSavedAt: savedAt);
    } on Object {
      if (generation == _generation) error = true;
    } finally {
      if (generation == _generation) {
        _operation = null;
        notifyListeners();
        if (_queued || (retryPending && pending && !error)) {
          _queued = false;
          unawaited(deliver());
        }
      }
    }
  }

  void reset() {
    _generation++;
    _status = null;
    _operation = null;
    error = _queued = false;
  }
}

class _BackupFolderPanel extends StatelessWidget {
  const _BackupFolderPanel({
    required this.folder,
    required this.enabled,
    required this.active,
    required this.choose,
  });

  final _BackupFolder folder;
  final bool enabled, active;
  final VoidCallback choose;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return ListenableBuilder(
      listenable: folder,
      builder: (context, _) {
        final selected = folder.name != null;
        final failed = folder.pending && !folder.delivering;
        final available = enabled && !folder.busy;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                s.backupFolder,
                style: _heading(context).copyWith(fontSize: 16),
              ),
              if (selected || (!folder.error && !folder.busy))
                Row(
                  children: [
                    Icon(
                      selected ? Icons.folder_outlined : Icons.devices_outlined,
                      size: 20,
                      color: context.palette.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        folder.name ?? s.backupFolderLocal,
                        style: _body(context)
                            .copyWith(color: context.palette.text),
                      ),
                    ),
                  ],
                ),
              Text(s.backupFolderHint, style: _body(context)),
              if (selected)
                _BackupTime(
                  key: const ValueKey('backup-folder-time'),
                  label: s.backupFolderLatest,
                  stamp: folder.lastSavedAt,
                ),
              if (folder.busy) const LinearProgressIndicator(),
              if (folder.error || failed)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    folder.error
                        ? s.backupFolderError
                        : s.backupFolderWriteError,
                    style: _body(context)
                        .copyWith(color: context.palette.danger),
                  ),
                ),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    key: const ValueKey('backup-folder-choose'),
                    onPressed: available ? choose : null,
                    child: Text(
                      selected ? s.backupFolderChange : s.backupFolderChoose,
                    ),
                  ),
                  if (selected || folder.error)
                    TextButton(
                      key: const ValueKey('backup-folder-remove'),
                      onPressed: available || (enabled && folder.delivering)
                          ? folder.remove
                          : null,
                      child: Text(s.backupFolderRemove),
                    ),
                  if (folder.error || (failed && active))
                    TextButton(
                      key: const ValueKey('backup-folder-retry'),
                      onPressed: !available
                          ? null
                          : failed && active
                          ? folder.deliver
                          : folder.load,
                      child: Text(s.retry),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
