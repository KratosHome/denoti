part of 'protection_page.dart';

typedef _ImportFile = ({String id, String name, DateTime modified});
typedef _ImportCounts = ({int entries, int attachments});

Future<void> _discardImport(String id) async {
  try {
    await _backupChannel.invokeMethod<void>('discardImport', {'id': id});
  } on PlatformException {
    // A closed window or a completed restore already released this selection.
  } on MissingPluginException {
    // The native channel disconnected first.
  }
}

String _importError(Strings s, Object error) => switch (error) {
  PlatformException(code: 'incompatible') => s.backupImportIncompatible,
  PlatformException(code: 'tooLarge') => s.backupImportTooLarge,
  _ => s.backupImportReadError,
};

class _ImportError extends StatelessWidget {
  const _ImportError(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: _body(context).copyWith(color: context.palette.danger),
    ),
  );
}

class _BackupImport extends StatefulWidget {
  const _BackupImport({required this.file, required this.close});
  final _ImportFile file;
  final VoidCallback close;

  @override
  State<_BackupImport> createState() => _BackupImportState();
}

class _BackupImportState extends State<_BackupImport> {
  final _password = TextEditingController();
  _ImportCounts? _counts;
  bool _checking = false;
  bool _confirming = false;
  bool _handedOff = false;
  bool _retry = true;
  String? _error;

  bool get _valid =>
      _password.text.isNotEmpty && utf8.encode(_password.text).length <= 1024;

  @override
  void dispose() {
    if (!_handedOff) unawaited(_discardImport(widget.file.id));
    _password.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final access = ProtectionScope.of(context);
    if (_checking || !_retry || !_valid || access.blocked || access.busy) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final pending = _backupChannel.invokeMapMethod<String, int>(
        'previewImport',
        {'id': widget.file.id, 'password': _password.text},
      );
      _password.clear();
      final result = await pending;
      if (!mounted) return;
      if (result
          case {'entries': final entries, 'attachments': final attachments}
          when entries >= 0 && attachments >= 0) {
        _counts = (entries: entries, attachments: attachments);
      } else {
        throw const FormatException();
      }
    } on Object catch (error) {
      if (!mounted) return;
      final s = Strings.of(context);
      _retry =
          error is PlatformException &&
          (error.code == 'invalidBackup' || error.code == 'invalidPassword');
      _error = _retry ? s.backupVerifyError : _importError(s, error);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final host = context.findAncestorStateOfType<_JournalRestoreHostState>();
    if (_confirming && host != null) {
      return _RestoreConfirmation(
        file: widget.file,
        cancel: () => setState(() => _confirming = false),
        confirm: (password) {
          if (!_handedOff) _handedOff = host.start(widget.file, password);
        },
      );
    }
    final date = DateFormat.yMMMd(s.localeName)
        .add_Hm()
        .format(widget.file.modified);
    return PopScope(
      key: ValueKey(_counts != null),
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !_checking) widget.close();
      },
      child: _Page(
        title: s.backupImportPreview,
        back: _checking ? null : widget.close,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Banner(
              icon: _counts == null
                  ? Icons.lock_outline_rounded
                  : Icons.verified_outlined,
              title: widget.file.name,
              description: '${s.backupImportDate} · $date',
            ),
            const SizedBox(height: 20),
            if (_counts case final counts?) ...[
              Semantics(
                liveRegion: true,
                child: _Check(s.backupSuccess, valid: true),
              ),
              const SizedBox(height: 16),
              _Panel(
                children: [
                  _count(context, s.entries, counts.entries),
                  _count(
                    context,
                    s.backupImportAttachments,
                    counts.attachments,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _Note(s.backupImportWarning),
              const SizedBox(height: 20),
              if (host != null) ...[
                _Action(
                  id: 'import-restore',
                  label: s.backupRestore,
                  icon: Icons.restore_rounded,
                  onTap: () => setState(() => _confirming = true),
                ),
                const SizedBox(height: 12),
              ],
              _Action(
                id: 'import-close',
                secondary: host != null,
                label: s.close,
                icon: Icons.close_rounded,
                onTap: widget.close,
              ),
            ] else ...[
              if (_retry) ...[
                _Note(s.backupImportHint),
                const SizedBox(height: 16),
                AbsorbPointer(
                  absorbing: _checking,
                  child: _PasswordColumn(
                    children: [
                      _Secret(
                        key: ValueKey(_checking),
                        id: 'import-password',
                        label: s.protectPassword,
                        controller: _password,
                        onChanged: (_) => setState(() => _error = null),
                        submit: _check,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_error case final message?) ...[
                _ImportError(message),
                const SizedBox(height: 12),
              ],
              if (_checking) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 12),
              ],
              if (_retry)
                _Action(
                  id: 'import-check',
                  label: s.backupImportCheck,
                  icon: Icons.verified_outlined,
                  onTap: !_checking && _valid ? _check : null,
                ),
              TextButton(
                onPressed: _checking ? null : widget.close,
                child: Text(_retry ? s.cancel : s.close),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _count(BuildContext context, String label, int value) =>
      MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            children: [
              Expanded(child: Text(label, style: _body(context))),
              const SizedBox(width: 12),
              Text('$value', style: _heading(context)),
            ],
          ),
        ),
      );
}
