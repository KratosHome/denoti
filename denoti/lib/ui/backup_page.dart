part of 'protection_page.dart';

Future<void> showJournalBackup(BuildContext context) async {
  if (!hasAppleServices) return;
  final access = ProtectionScope.of(context);
  if (access.blocked) return;
  final automatic = context
      .findAncestorStateOfType<_JournalRestoreHostState>()
      ?._automatic;
  if (automatic == null) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => _BackupPage(
        key: ValueKey(ProtectionScope.of(context).generation),
        automatic: automatic,
      ),
    ),
  );
}

const _backupChannel = MethodChannel('app.denoti.journal/backup');

/// Local copy management and a separate, verified file import.
class _BackupPage extends StatefulWidget {
  const _BackupPage({super.key, required this.automatic});
  final _AutomaticBackups automatic;

  @override
  State<_BackupPage> createState() => _BackupPageState();
}

enum _BackupState { loading, unreadable, stale, create, verify, replace }

enum _ExportState { idle, saving, saved, failed }

class _BackupPageState extends State<_BackupPage> {
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  _BackupState _step = _BackupState.loading;
  int? _modified;
  _ExportState _export = _ExportState.idle;
  bool _exportingAutomatic = false;
  _ImportFile? _selection;
  bool _picking = false;
  bool _choosingFolder = false;
  String? _pickError;
  bool _submitting = false;
  bool _verified = false;
  String? _error;

  bool get _busy =>
      _submitting ||
      _picking ||
      _choosingFolder ||
      _export == _ExportState.saving;

  bool get _creating =>
      _step == _BackupState.create || _step == _BackupState.replace;

  bool get _valid {
    final text = _password.text;
    return text.isNotEmpty &&
        utf8.encode(text).length <= 1024 &&
        (!_creating ||
            (text.trim().characters.length >= 12 && text == _repeat.text));
  }

  @override
  void initState() {
    super.initState();
    _load();
    widget.automatic.refresh();
  }

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_step != _BackupState.loading) {
      setState(() => _step = _BackupState.loading);
    }
    try {
      final stamp = await _backupChannel.invokeMethod<int>('lastModified');
      if (!mounted) return;
      setState(() {
        _modified = stamp;
        _step = stamp == null ? _BackupState.create : _BackupState.verify;
      });
    } on Object {
      if (mounted) setState(() => _step = _BackupState.unreadable);
    }
  }

  void _change(_BackupState next) {
    FocusScope.of(context).unfocus();
    _password.clear();
    _repeat.clear();
    setState(() {
      _step = next;
      _pickError = null;
      _verified = false;
      _export = _ExportState.idle;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_valid || ProtectionScope.of(context).blocked) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _pickError = null;
      _export = _ExportState.idle;
      _error = null;
      _verified = false;
    });
    try {
      final stamp = await widget.automatic.submit(
        _creating ? 'create' : 'verify',
        {'password': _password.text, if (_creating) 'expected': _modified},
      );
      if (stamp == null) throw const FormatException();
      if (!mounted) return;
      _modified = stamp;
      _step = _BackupState.verify;
      _verified = true;
    } on Object catch (error) {
      if (!mounted) return;
      if (error is PlatformException && error.code == 'stale') {
        _step = _BackupState.stale;
        return;
      }
      final s = Strings.of(context);
      _error = switch (error) {
        PlatformException(code: 'tooLarge') => s.backupTooLarge,
        _ => _creating ? s.backupCreateError : s.backupVerifyError,
      };
    } finally {
      if (mounted) {
        _password.clear();
        _repeat.clear();
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _saveFile({bool automatic = false}) async {
    final stamp = automatic ? widget.automatic.lastModified : _modified;
    if (_busy ||
        (!automatic && _step != _BackupState.verify) ||
        stamp == null ||
        ProtectionScope.of(context).blocked) {
      return;
    }
    FocusScope.of(context).unfocus();
    _password.clear();
    _repeat.clear();
    setState(() {
      _exportingAutomatic = automatic;
      _export = _ExportState.saving;
      _pickError = null;
      _error = null;
    });
    try {
      final name = await _backupChannel.invokeMethod<String>(
        automatic ? 'exportAutomatic' : 'export',
        {'expected': stamp},
      );
      if (!mounted) return;
      setState(() {
        _export = name == null ? _ExportState.idle : _ExportState.saved;
      });
    } on Object catch (error) {
      if (!mounted) return;
      if (automatic) {
        setState(() => _export = _ExportState.failed);
        widget.automatic.refresh();
      } else if (error is PlatformException && error.code == 'stale') {
        _change(_BackupState.stale);
      } else {
        setState(() => _export = _ExportState.failed);
      }
    }
  }

  Future<void> _chooseFolder() async {
    final access = ProtectionScope.of(context);
    if (_busy || access.busy || access.blocked) return;
    FocusScope.of(context).unfocus();
    _password.clear();
    _repeat.clear();
    setState(() => _choosingFolder = true);
    try {
      await widget.automatic.folder.choose();
    } finally {
      if (mounted) setState(() => _choosingFolder = false);
    }
  }

  List<Widget> _exportStatus(Strings s) => [
    if (_export != _ExportState.idle) ...[
      const SizedBox(height: 10),
      if (_export == _ExportState.saving)
        const LinearProgressIndicator()
      else
        Semantics(
          liveRegion: true,
          child: Text(
            _export == _ExportState.saved
                ? s.backupExportSuccess
                : s.backupExportError,
            style: _body(context).copyWith(
              color: _export == _ExportState.saved
                  ? context.palette.accent
                  : context.palette.danger,
            ),
          ),
        ),
    ],
  ];

  Future<void> _pickImport() async {
    final access = ProtectionScope.of(context);
    if (_busy || access.blocked || access.busy) return;
    final generation = access.generation;
    _change(_step);
    setState(() => _picking = true);
    String? pending;
    try {
      final result = await _backupChannel.invokeMapMethod<String, Object?>(
        'pickImport',
      );
      if (result == null) return;
      pending = result['id'] as String;
      if (!mounted || access.generation != generation || access.locked) return;
      final name = result['name'] as String;
      final modified = DateTime.fromMillisecondsSinceEpoch(
        result['modified'] as int,
      );
      if (pending.isEmpty || name.isEmpty || name.contains('/')) {
        throw const FormatException();
      }
      _selection = (id: pending, name: name, modified: modified);
      pending = null;
    } on Object catch (error) {
      if (mounted) _pickError = _importError(Strings.of(context), error);
    } finally {
      if (pending != null) unawaited(_discardImport(pending));
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    if (_selection case final file?) {
      return _BackupImport(
        file: file,
        close: () => setState(() => _selection = null),
      );
    }
    final replacing = _step == _BackupState.replace;
    void edit(String _) => setState(() {
      _verified = false;
      _error = null;
      _pickError = null;
      if (_export != _ExportState.saving) _export = _ExportState.idle;
    });
    void back() =>
        replacing ? _change(_BackupState.verify) : Navigator.pop(context);
    return PopScope(
      canPop: !_busy && !replacing,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_busy && replacing) back();
      },
      child: _Page(
        title: s.backupTitle,
        back: _busy ? null : back,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Note(s.backupIntro),
            const SizedBox(height: 20),
            if (!replacing && _step != _BackupState.loading) ...[
              _Action(
                id: 'backup-import',
                label: s.backupImport,
                icon: Icons.folder_open_rounded,
                secondary: true,
                onTap: _busy ? null : _pickImport,
              ),
              if (_picking) ...[
                const SizedBox(height: 10),
                const LinearProgressIndicator(),
              ],
              if (_pickError case final message?) ...[
                const SizedBox(height: 10),
                _ImportError(message),
              ],
              const SizedBox(height: 20),
            ],
            if (_step == _BackupState.loading)
              const LinearProgressIndicator()
            else if (_step == _BackupState.unreadable ||
                _step == _BackupState.stale) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _step == _BackupState.stale
                      ? s.backupExportStale
                      : s.backupReadError,
                  style: _body(context).copyWith(color: context.palette.danger),
                ),
              ),
              TextButton(onPressed: _busy ? null : _load, child: Text(s.retry)),
            ] else ...[
              if (_modified case final stamp?) ...[
                _Banner(
                  icon: _verified
                      ? Icons.verified_outlined
                      : Icons.lock_outline_rounded,
                  title: DateFormat.yMMMd(s.localeName)
                      .add_Hm()
                      .format(DateTime.fromMillisecondsSinceEpoch(stamp)),
                  description: replacing
                      ? s.backupReplacePrompt
                      : s.backupExportHint,
                ),
                if (!replacing) ...[
                  const SizedBox(height: 12),
                  _Action(
                    id: 'backup-export',
                    label: s.backupExport,
                    icon: Icons.file_download_outlined,
                    secondary: !_verified,
                    onTap: _busy ? null : _saveFile,
                  ),
                  if (!_exportingAutomatic) ..._exportStatus(s),
                ],
                const SizedBox(height: 20),
              ],
              if (_creating) ...[
                Text(s.backupPasswordHint, style: _body(context)),
                const SizedBox(height: 16),
              ],
              AbsorbPointer(
                absorbing: _busy,
                child: _PasswordColumn(
                  children: [
                    _Secret(
                      key: ValueKey(_step),
                      id: 'backup-password',
                      label: _creating ? s.protectNew : s.protectPassword,
                      controller: _password,
                      onChanged: edit,
                      submit: _creating ? null : _submit,
                    ),
                    if (_creating) ...[
                      const SizedBox(height: 16),
                      _Secret(
                        id: 'backup-repeat',
                        label: s.protectRepeat,
                        controller: _repeat,
                        onChanged: edit,
                        submit: _submit,
                      ),
                      if (_repeat.text.isNotEmpty &&
                          _password.text != _repeat.text) ...[
                        const SizedBox(height: 10),
                        _Check(s.protectMismatch, valid: false, invalid: true),
                      ],
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (_error case final error?) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: _body(context)
                        .copyWith(color: context.palette.danger),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_submitting) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
              ],
              _Action(
                id: 'backup-submit',
                label: replacing
                    ? s.backupReplace
                    : _creating
                    ? s.backupCreate
                    : s.backupVerify,
                icon: _creating ? Icons.save_outlined : Icons.verified_outlined,
                onTap: !_busy && _valid ? _submit : null,
              ),
              if (_verified) ...[
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: true,
                  child: Text(s.backupSuccess, style: _body(context)),
                ),
              ],
              if (_modified != null) ...[
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _change(
                          replacing
                              ? _BackupState.verify
                              : _BackupState.replace,
                        ),
                  child: Text(
                    replacing ? s.cancel : s.backupReplace,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
            if (!replacing) ...[
              const SizedBox(height: 24),
              _AutomaticBackupPreference(
                enabled: !_busy,
                automatic: widget.automatic,
                export: () => _saveFile(automatic: true),
                chooseFolder: _chooseFolder,
              ),
              if (_exportingAutomatic) ..._exportStatus(s),
            ],
          ],
        ),
      ),
    );
  }
}

class _BackupTime extends StatelessWidget {
  const _BackupTime({
    required super.key,
    required this.label,
    required this.stamp,
  });

  final String label;
  final int? stamp;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final value = switch (stamp) {
      final time? => DateFormat.yMMMd(
        s.localeName,
      ).add_Hm().format(DateTime.fromMillisecondsSinceEpoch(time)),
      null => s.backupTimeUnknown,
    };
    final body = _body(context);
    final children = [
      Text(label, style: body),
      Text(
        value,
        style: stamp == null
            ? body
            : body.copyWith(
                color: context.palette.text,
                fontWeight: FontWeight.w600,
              ),
      ),
    ];
    return Semantics(
      container: true,
      liveRegion: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 400) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: children,
            );
          }
          return SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 2,
              children: children,
            ),
          );
        },
      ),
    );
  }
}

class _AutomaticBackupPreference extends StatefulWidget {
  const _AutomaticBackupPreference({
    required this.enabled,
    required this.automatic,
    required this.export,
    required this.chooseFolder,
  });

  final _AutomaticBackups automatic;
  final VoidCallback export;
  final VoidCallback chooseFolder;

  final bool enabled;

  @override
  State<_AutomaticBackupPreference> createState() =>
      _AutomaticBackupPreferenceState();
}

class _AutomaticBackupPreferenceState
    extends State<_AutomaticBackupPreference> {
  bool? _requested;
  bool _pending = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _update();
  }

  Future<void> _update([bool? next]) async {
    if (_pending) return;
    final automatic = widget.automatic;
    setState(() {
      _pending = true;
      _failed = false;
    });
    try {
      final result = await _backupChannel.invokeMethod<bool>(
        next == null
            ? 'getAutomaticBackupRequested'
            : 'setAutomaticBackupRequested',
        next,
      );
      if (result == null || (next != null && result != next)) {
        throw const FormatException();
      }
      if (mounted || next != null) automatic.preferenceChanged(result);
      if (mounted && result) unawaited(automatic.folder.load());
      _requested = result;
    } on Object catch (error) {
      if (error is PlatformException && error.code == 'keyRemoval') {
        automatic.preferenceChanged(false, pendingRemoval: true);
        _requested = false;
      } else {
        _failed = true;
      }
    } finally {
      if (mounted) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final access = ProtectionScope.of(context);
    final canChange =
        widget.enabled && !_pending && !access.busy && !access.blocked;
    final value = _requested;
    final title = Text(
      s.backupAutomatic,
      style: _heading(context)
          .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
    );
    final automatic = widget.automatic;
    Widget deviceTime() => _BackupTime(
      key: const ValueKey('backup-device-time'),
      label: s.backupAutomaticLatest,
      stamp: automatic.lastModified,
    );
    return ListenableBuilder(
      listenable: automatic,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (value == null) ...[
            title,
            if (_pending)
              const LinearProgressIndicator()
            else ...[
              _error(context, s.backupAutomaticReadError),
              TextButton(
                onPressed: canChange ? _update : null,
                child: Text(s.retry),
              ),
            ],
            if (automatic.lastModified != null) deviceTime(),
          ] else
            _Panel(
              children: [
                MergeSemantics(
                  child: InkWell(
                    onTap: canChange ? () => _update(!value) : null,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              title,
                              ExcludeFocus(
                                child: Switch.adaptive(
                                  key: const ValueKey('backup-automatic'),
                                  value: value,
                                  activeTrackColor: context.palette.accent,
                                  onChanged: canChange ? _update : null,
                                ),
                              ),
                            ],
                          ),
                          Text(s.backupAutomaticHint, style: _body(context)),
                          if (value && !automatic.keyFailed)
                            Text(
                              automatic.checkingKey
                                  ? s.backupAutomaticKeyPending
                                  : automatic.active
                                  ? s.backupAutomaticActive
                                  : s.backupAutomaticUnlock,
                              style: _body(context)
                                  .copyWith(color: context.palette.text),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (value || automatic.lastModified != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: deviceTime(),
                  ),
                if (_failed)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: _error(context, s.backupAutomaticError),
                  ),
                if (value)
                  _BackupFolderPanel(
                    folder: automatic.folder,
                    enabled: canChange && !automatic.saving,
                    active: automatic.active,
                    choose: widget.chooseFolder,
                  ),
              ],
            ),
          if (automatic.saving) const LinearProgressIndicator(),
          if (automatic.removalFailed) ...[
            _error(context, s.backupAutomaticKeyRemovalError),
            TextButton(
              onPressed: canChange ? _update : null,
              child: Text(s.retry),
            ),
          ],
          if (automatic.keyFailed) _error(context, s.backupAutomaticKeyError),
          if (automatic.failed) ...[
            _error(context, s.backupAutomaticFailed),
            if (automatic.active)
              TextButton(
                onPressed: canChange ? automatic.retry : null,
                child: Text(s.retry),
              ),
          ],
          if (automatic.lastModified != null)
            _Action(
              id: 'backup-automatic-export',
              label: s.backupAutomaticExport,
              icon: Icons.file_download_outlined,
              secondary: true,
              onTap: canChange && !automatic.saving ? widget.export : null,
            ),
        ],
      ),
    );
  }

  Widget _error(BuildContext context, String message) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: _body(context).copyWith(color: context.palette.danger),
    ),
  );
}
