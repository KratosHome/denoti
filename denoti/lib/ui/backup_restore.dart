part of 'protection_page.dart';

/// Keep the lock screen and the local store alive while disposing every route
/// that could save a stale editor, deliver changes or schedule old alarms.
class JournalRestoreHost extends StatefulWidget {
  const JournalRestoreHost({
    super.key,
    required this.store,
    required this.builder,
  });
  final JournalStore? store;
  final Widget Function(Widget? restore) builder;

  @override
  State<JournalRestoreHost> createState() => _JournalRestoreHostState();
}

enum _RestoreStep { restoring, password, failed }

class _JournalRestoreHostState extends State<JournalRestoreHost> {
  _ImportFile? _file;
  _RestoreStep _step = _RestoreStep.restoring;
  _AutomaticBackups? _automatic;

  void _attachBackups() {
    final store = widget.store;
    final access = ProtectionScope.of(context);
    if (_automatic?.store == store && _automatic?.access == access) return;
    _automatic?.dispose();
    _automatic = store == null ? null : _AutomaticBackups(store, access);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attachBackups();
  }

  @override
  void didUpdateWidget(JournalRestoreHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) _attachBackups();
  }

  bool start(_ImportFile file, String password) {
    final store = widget.store;
    final access = ProtectionScope.of(context);
    if (store == null ||
        access.blocked ||
        access.busy ||
        (_file != null && _step != _RestoreStep.password)) {
      return false;
    }
    _automatic?.pauseForRestore();
    setState(() {
      _file = file;
      _step = _RestoreStep.restoring;
    });
    unawaited(_restore(store, access, file.id, password));
    return true;
  }

  Future<void> _restore(
    JournalStore store,
    ProtectionController access,
    String id,
    String password,
  ) async {
    final generation = access.generation;
    try {
      await withSyncEditor(store, () async {
        await WidgetsBinding.instance.endOfFrame;
        const timeout = Duration(seconds: 10);
        await alarmsFor(store).idle.timeout(timeout);
        await alertsFor(store).idle.timeout(timeout);
        if (!mounted ||
            access.blocked ||
            access.busy ||
            generation != access.generation ||
            widget.store != store) {
          throw StateError('Restore interrupted');
        }
        store.prepareForRestore();
        // Once submitted we must await the transaction even if the screen locks.
        final committed = await _backupChannel.invokeMethod<bool>(
          'restoreImport',
          {'id': id, 'password': password, 'confirmed': true},
        );
        if (committed != true) throw const FormatException();
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _step = error is PlatformException && error.code == 'invalidPassword'
            ? _RestoreStep.password
            : _RestoreStep.failed;
      });
      return;
    }
    if (!mounted) return;
    setState(() => _file = null);
    store.journalRestored();
    _automatic?.finishRestore();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.of(context).backupRestoreSuccess)),
      );
    });
  }

  void _cancel() {
    if (_step == _RestoreStep.restoring) return;
    unawaited(_discardImport(_file!.id));
    setState(() => _file = null);
    _automatic?.finishRestore();
  }

  @override
  void dispose() {
    _automatic?.dispose();
    if (_file case final file?) unawaited(_discardImport(file.id));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    if (file == null) return widget.builder(null);
    final s = Strings.of(context);
    final failed = _step == _RestoreStep.failed;
    return widget.builder(
      Overlay.wrap(
        child: _step == _RestoreStep.password
            ? _RestoreConfirmation(
                key: ValueKey(ProtectionScope.of(context).generation),
                file: file,
                cancel: _cancel,
                confirm: (password) => start(file, password),
                wrongPassword: true,
              )
            : Scaffold(
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (failed) ...[
                            _ImportError(s.backupRestoreError),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _cancel,
                              child: Text(s.close),
                            ),
                          ] else ...[
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(
                              s.backupRestoreProgress,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _RestoreConfirmation extends StatefulWidget {
  const _RestoreConfirmation({
    super.key,
    required this.file,
    required this.cancel,
    required this.confirm,
    this.wrongPassword = false,
  });
  final _ImportFile file;
  final VoidCallback cancel;
  final ValueChanged<String> confirm;
  final bool wrongPassword;

  @override
  State<_RestoreConfirmation> createState() => _RestoreConfirmationState();
}

class _RestoreConfirmationState extends State<_RestoreConfirmation> {
  final _password = TextEditingController();
  late bool _wrong = widget.wrongPassword;
  bool get _valid =>
      _password.text.isNotEmpty && utf8.encode(_password.text).length <= 1024;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_valid) return;
    FocusScope.of(context).unfocus();
    final password = _password.text;
    _password.clear();
    widget.confirm(password);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) widget.cancel();
      },
      child: _Page(
        title: s.backupRestoreConfirm,
        back: widget.cancel,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Banner(
              icon: Icons.warning_amber_rounded,
              title: widget.file.name,
              description: s.backupImportWarning,
            ),
            const SizedBox(height: 16),
            _Note(s.backupRestoreWarning),
            const SizedBox(height: 12),
            _Note(s.backupRestoreAlarms),
            const SizedBox(height: 16),
            Text(s.backupRestoreHint, style: _body(context)),
            const SizedBox(height: 12),
            _PasswordColumn(
              children: [
                _Secret(
                  id: 'restore-password',
                  label: s.protectPassword,
                  controller: _password,
                  onChanged: (_) => setState(() => _wrong = false),
                  submit: () => FocusScope.of(context).unfocus(),
                ),
              ],
            ),
            if (_wrong) ...[
              const SizedBox(height: 12),
              _ImportError(s.backupRestorePasswordError),
            ],
            const SizedBox(height: 16),
            _Action(
              id: 'restore-confirm',
              label: s.backupRestoreConfirm,
              icon: Icons.restore_rounded,
              onTap: _valid ? _submit : null,
            ),
            TextButton(onPressed: widget.cancel, child: Text(s.cancel)),
          ],
        ),
      ),
    );
  }
}
