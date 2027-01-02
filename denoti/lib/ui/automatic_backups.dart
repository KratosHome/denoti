part of 'protection_page.dart';

/// Owned by the journal, not the settings route. Only Swift holds the session key.
class _AutomaticBackups extends ChangeNotifier with WidgetsBindingObserver {
  _AutomaticBackups(this.store, this.access) {
    access.addListener(_checkAccess);
    WidgetsBinding.instance.addObserver(this);
  }

  static const delay = Duration(minutes: 5);
  final JournalStore store;
  final ProtectionController access;
  StreamSubscription<void>? _changes;
  Timer? _timer;
  DateTime? _deadline;
  int _epoch = 0;
  bool _authorizing = false;
  bool _dirty = false;
  bool _disposed = false;

  bool requested = false;
  bool active = false;
  bool saving = false;
  bool failed = false;
  int? lastModified;

  void preferenceChanged(bool enabled) {
    if (_disposed || requested == enabled) return;
    requested = enabled;
    if (!enabled) stop();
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
    if (!requested) return _backupChannel.invokeMethod<int>(method, args);
    final epoch = _epoch;
    _authorizing = true;
    try {
      final stamp = await _backupChannel.invokeMethod<int>(method, {
        ...args,
        'automatic': true,
      });
      if (stamp != null && epoch == _epoch) {
        try {
          _changes ??= store.watchBackupChanges().listen(
            (_) => _changed(),
            onError: (_) => _watchFailed(),
          );
          active = true;
          failed = false;
          notifyListeners();
        } on Object {
          _watchFailed();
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

  void _watchFailed() {
    stop();
    failed = true;
    notifyListeners();
  }

  void _changed() {
    _dirty = true;
    _timer?.cancel();
    _deadline = DateTime.now().add(delay);
    _timer = Timer(delay, _due);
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
      stop(keepPending: true);
    } else {
      _saveIfDue();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      stop();
    } else if (state == AppLifecycleState.resumed) {
      final deadline = _deadline;
      if (deadline != null && !DateTime.now().isBefore(deadline)) {
        _due();
      } else {
        _saveIfDue();
      }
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
    final wasActive = active || _authorizing;
    _epoch++;
    active = _authorizing = failed = false;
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
    super.dispose();
  }
}
