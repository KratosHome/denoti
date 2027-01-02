part of 'protection_page.dart';

/// Owned by the journal, not the settings route. Only Swift holds the session key.
class _AutomaticBackups extends ChangeNotifier with WidgetsBindingObserver {
  _AutomaticBackups(this.store, this.access) {
    access.addListener(_checkAccess);
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  static const delay = Duration(minutes: 5);
  final JournalStore store;
  final ProtectionController access;
  final folder = _BackupFolder();
  StreamSubscription<void>? _changes;
  Timer? _timer;
  DateTime? _deadline;
  int _epoch = 0;
  bool _authorizing = false;
  bool _dirty = false;
  bool _disposed = false;
  bool _restoring = false;
  bool _checked = false;

  bool requested = false;
  bool active = false;
  bool saving = false;
  bool failed = false;
  bool checkingKey = false;
  bool keyFailed = false;
  bool removalFailed = false;
  int? lastModified;

  void preferenceChanged(bool enabled, {bool pendingRemoval = false}) {
    if (_disposed) return;
    removalFailed = pendingRemoval;
    if (requested == enabled && !checkingKey) return;
    requested = enabled;
    if (!enabled) stop();
  }

  void pauseForRestore() {
    _restoring = true;
    stop();
  }

  void finishRestore() {
    _restoring = false;
    _checked = false;
    _checkAccess();
  }

  bool get _canResume =>
      !_disposed &&
      !_restoring &&
      !access.blocked &&
      !access.busy &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  Future<void> _resume() async {
    final epoch = _epoch;
    _checked = true;
    keyFailed = false;
    try {
      final enabled = await _backupChannel.invokeMethod<bool>(
        'getAutomaticBackupRequested',
      );
      if (epoch != _epoch || enabled == null) return;
      preferenceChanged(enabled);
      if (!enabled) return;
      if (!_canResume) {
        _checked = false;
        return;
      }
      // Capture edits made while the native queue checks the saved key.
      checkingKey = true;
      notifyListeners();
      if (!_watch()) return;
      final deadline = await _backupChannel.invokeMethod<int>(
        'resumeAutomaticSession',
      );
      if (epoch != _epoch) return;
      if (deadline == null) {
        checkingKey = false;
        stop();
        notifyListeners();
        return;
      }
      active = true;
      // Show the saved selection even if the provider stalls during retry.
      unawaited(folder.load(retryPending: true));
      if (!_dirty && deadline > 0) {
        final remaining = DateTime.fromMillisecondsSinceEpoch(deadline)
            .difference(DateTime.now());
        _schedule(remaining > delay ? delay : remaining);
      } else if (_dirty) {
        _rememberDeadline();
      }
    } on Object catch (error) {
      if (epoch != _epoch) return;
      if (error is PlatformException && error.code == 'keyRemoval') {
        preferenceChanged(false, pendingRemoval: true);
      } else {
        stop(keepPending: true);
        keyFailed = requested;
      }
      notifyListeners();
    } finally {
      if (epoch == _epoch) {
        checkingKey = false;
        notifyListeners();
        _saveIfDue();
      }
    }
  }

  Future<void> refresh() async {
    final previous = lastModified;
    try {
      final stamp = await _backupChannel.invokeMethod<int>(
        'lastAutomaticModified',
      );
      if (_disposed || previous != lastModified) return;
      lastModified = stamp;
      notifyListeners();
    } on Object {
      // The manual archive and its controls remain independent of this file.
    }
  }

  Future<int?> submit(String method, Map<String, Object?> args) async {
    if (checkingKey) stop(keepPending: true);
    if (!requested) return _backupChannel.invokeMethod<int>(method, args);
    final epoch = _epoch;
    _authorizing = true;
    try {
      final result = await _backupChannel.invokeMapMethod<String, Object?>(
        method,
        {...args, 'automatic': true},
      );
      final stamp = result?['modified'] as int?;
      if (stamp != null && epoch == _epoch) {
        if (result?['keySaved'] != true) {
          stop(keepPending: true);
          keyFailed = true;
          notifyListeners();
        } else if (_watch()) {
          active = true;
          failed = keyFailed = false;
          if (_dirty) _rememberDeadline();
          notifyListeners();
        }
      }
      return stamp;
    } on PlatformException catch (error) {
      if (error.code == 'stale' && epoch == _epoch) stop();
      rethrow;
    } finally {
      if (epoch == _epoch) {
        _authorizing = false;
        _saveIfDue();
      }
    }
  }

  bool _watch() {
    try {
      _changes ??= store.watchBackupChanges().listen(
        (_) => _schedule(delay),
        onError: (_) => _watchFailed(),
      );
      return true;
    } on Object {
      _watchFailed();
      return false;
    }
  }

  void _watchFailed() {
    stop();
    failed = true;
    notifyListeners();
  }

  void _schedule(Duration remaining) {
    _dirty = true;
    _timer?.cancel();
    if (remaining <= Duration.zero) {
      _due();
      return;
    }
    _deadline = DateTime.now().add(remaining);
    _timer = Timer(remaining, _due);
    if (active) _rememberDeadline();
  }

  void _rememberDeadline() {
    final stamp = (_deadline ?? DateTime.now()).millisecondsSinceEpoch;
    _backupChannel
        .invokeMethod<void>('scheduleAutomaticBackup', stamp)
        .ignore();
  }

  void _due() {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
    failed = false;
    _saveIfDue();
  }

  void _checkAccess() {
    if (access.locked || access.failed) {
      _checked = false;
      stop(keepPending: true);
    } else if (_canResume && !_checked) {
      unawaited(_resume());
    } else {
      _saveIfDue();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      _checked = false;
      stop();
    } else if (state == AppLifecycleState.resumed) {
      if (keyFailed || removalFailed) _checked = false;
      final deadline = _deadline;
      if (deadline != null && !DateTime.now().isBefore(deadline)) {
        _due();
      }
      _checkAccess();
    }
  }

  void retry() {
    failed = false;
    _saveIfDue();
    notifyListeners();
  }

  Future<void> _saveIfDue() async {
    if (!active ||
        !_dirty ||
        _timer != null ||
        _authorizing ||
        saving ||
        failed ||
        access.blocked ||
        access.busy ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final epoch = _epoch;
    _dirty = false;
    saving = true;
    notifyListeners();
    try {
      final stamp = await _backupChannel.invokeMethod<int>('createAutomatic');
      if (epoch != _epoch) return;
      if (stamp == null) throw const FormatException();
      lastModified = stamp;
      unawaited(folder.deliver());
    } on Object catch (error) {
      if (epoch != _epoch) return;
      if (error is PlatformException && error.code == 'stale') {
        stop(keepPending: true);
        return;
      }
      // A later edit already has its own retry deadline.
      failed = !_dirty || _timer != null;
      _dirty = true;
    } finally {
      if (epoch == _epoch) {
        saving = false;
        notifyListeners();
        // A later edit may already have waited five minutes during this write.
        if (_dirty && !failed) _saveIfDue();
      }
    }
  }

  void stop({bool keepPending = false}) {
    final wasActive = active || _authorizing || checkingKey || folder.choosing;
    if (!requested || access.blocked || _restoring || _disposed) folder.reset();
    _epoch++;
    active = _authorizing = checkingKey = failed = keyFailed = false;
    _dirty = keepPending && (_dirty || saving);
    saving = false;
    if (!_dirty) {
      _timer?.cancel();
      _timer = null;
      _deadline = null;
    }
    unawaited(_changes?.cancel());
    _changes = null;
    if (wasActive) {
      _backupChannel.invokeMethod<void>('endAutomaticSession').ignore();
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    access.removeListener(_checkAccess);
    WidgetsBinding.instance.removeObserver(this);
    stop();
    folder.dispose();
    super.dispose();
  }
}
