part of 'protection_page.dart';

/// A closed page or interrupted session is not consent to skip the backup.
/// The ordinary settings page cannot grant permission for a later pairing.
Future<BackupDecision> showJournalBackup(
  BuildContext context, {
  bool beforePairing = false,
}) async {
  final access = ProtectionScope.of(context);
  if (!hasAppleServices || access.blocked) return BackupDecision.failed;
  final generation = access.generation;
  final result = await Navigator.of(context).push<BackupDecision>(
    MaterialPageRoute(
      builder: (context) => _BackupPage(
        key: ValueKey(ProtectionScope.of(context).generation),
        beforePairing: beforePairing,
      ),
    ),
  );
  if (!context.mounted ||
      !beforePairing ||
      access.blocked ||
      access.generation != generation) {
    return BackupDecision.pending;
  }
  return result ?? BackupDecision.pending;
}

/// A local restore rehearsal. The journal is never replaced by this screen.
class _BackupPage extends StatefulWidget {
  const _BackupPage({super.key, required this.beforePairing});
  final bool beforePairing;

  @override
  State<_BackupPage> createState() => _BackupPageState();
}

enum _BackupState { loading, unreadable, create, verify, replace }

class _BackupPageState extends State<_BackupPage> {
  static const _channel = MethodChannel('app.denoti.journal/backup');
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  _BackupState _step = _BackupState.loading;
  int? _modified;
  bool _busy = false;
  bool _verified = false;
  String? _error;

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
      final stamp = await _channel.invokeMethod<int>('lastModified');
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
      _verified = false;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_valid || ProtectionScope.of(context).blocked) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _verified = false;
    });
    try {
      final stamp = await _channel.invokeMethod<int>(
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
      final s = Strings.of(context);
      _error = switch (error) {
        PlatformException(code: 'tooLarge') => s.backupTooLarge,
        _ => _creating ? s.backupCreateError : s.backupVerifyError,
      };
    } finally {
      if (mounted) {
        _password.clear();
        _repeat.clear();
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final replacing = _step == _BackupState.replace;
    void edit(String _) => setState(() {
      _verified = false;
      _error = null;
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
            if (_step == _BackupState.loading)
              const LinearProgressIndicator()
            else if (_step == _BackupState.unreadable) ...[
              Text(
                s.backupReadError,
                style: _body(context).copyWith(color: context.palette.danger),
              ),
              TextButton(onPressed: _load, child: Text(s.retry)),
            ] else ...[
              if (_modified case final stamp?) ...[
                _Banner(
                  icon: _verified
                      ? Icons.verified_outlined
                      : Icons.lock_outline_rounded,
                  title: DateFormat.yMMMd(s.localeName)
                      .add_Hm()
                      .format(DateTime.fromMillisecondsSinceEpoch(stamp)),
                  description: _verified
                      ? s.backupSuccess
                      : replacing
                      ? s.backupReplacePrompt
                      : s.backupTitle,
                ),
                const SizedBox(height: 20),
              ],
              if (widget.beforePairing && _verified)
                _Action(
                  id: 'backup-done',
                  label: s.done,
                  icon: Icons.check_rounded,
                  onTap: () => Navigator.pop(context, BackupDecision.verified),
                )
              else ...[
                if (_creating) ...[
                  Text(s.backupPasswordHint, style: _body(context)),
                  const SizedBox(height: 16),
                ],
                AbsorbPointer(
                  absorbing: _busy,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          _Check(
                            s.protectMismatch,
                            valid: false,
                            invalid: true,
                          ),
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
                if (_busy) ...[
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
                  icon: _creating
                      ? Icons.save_outlined
                      : Icons.verified_outlined,
                  onTap: !_busy && _valid ? _submit : null,
                ),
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
                if (widget.beforePairing && !replacing && _error == null)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.pop(context, BackupDecision.declined),
                    child: Text(s.backupSkip),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
