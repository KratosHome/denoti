part of 'protection_page.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool recovering = false;
  @override
  Widget build(BuildContext context) {
    final c = ProtectionScope.of(context);
    final s = Strings.of(context);
    if (recovering || c.missing) {
      void back() => setState(() => recovering = false);
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && !c.busy && !c.missing) back();
        },
        child: _Page(
          title: s.protectRecover,
          back: c.busy
              ? null
              : c.missing
              ? c.load
              : back,
          child: const _PasswordForm(step: _Step.recover),
        ),
      );
    }
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                heightFactor: .44,
                widthFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    image: context.palette.headerDecoration(
                      alignment: const Alignment(.64, 0),
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          context.palette.background.withValues(alpha: .55),
                          context.palette.background.withValues(alpha: .62),
                          context.palette.background,
                        ],
                        stops: const [0, .5, 1],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, size) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: size.maxHeight),
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 470),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 24,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const _Logo(),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      'Denoti',
                                      style: TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        color: context.palette.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 42),
                            Text(
                              s.protectLocked,
                              style: _title(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.biometric
                                  ? s.protectEnterBio(c.method!)
                                  : s.protectEnter,
                              style: _body(context),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            const _PasswordForm(step: _Step.login),
                            const SizedBox(height: 14),
                            TextButton(
                              key: const ValueKey('protection-recover'),
                              onPressed: c.busy
                                  ? null
                                  : () => setState(() => recovering = true),
                              child: Text(
                                s.protectForgot,
                                style: _body(context).copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: context.palette.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Image.asset(
      'assets/icon.png',
      width: 58,
      height: 58,
      excludeFromSemantics: true,
    ),
  );
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({super.key, required this.step, this.success});
  final _Step step;
  final VoidCallback? success;
  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _current = TextEditingController(),
      _password = TextEditingController(),
      _repeat = TextEditingController();
  String? _error;
  bool get _strong => _password.text.characters.length >= 8;
  bool get _match =>
      _password.text.isNotEmpty && _password.text == _repeat.text;
  bool get _new =>
      const {_Step.create, _Step.change, _Step.recover}.contains(widget.step);
  bool get _verify =>
      const {_Step.change, _Step.disable, _Step.bio}.contains(widget.step);
  bool get _login => widget.step == _Step.login;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit({bool biometric = false}) async {
    final c = ProtectionScope.of(context);
    final s = Strings.of(context);
    if (c.busy ||
        (_new && (!_strong || !_match)) ||
        (!biometric && (_verify || _login) && _current.text.isEmpty)) {
      return;
    }
    FocusScope.of(context).unfocus();
    final recovering = widget.step == _Step.recover;
    final action = switch (widget.step) {
      _Step.login => biometric ? 'biometric' : 'unlock',
      _Step.bio => 'setBiometric',
      _Step.disable => 'disable',
      _Step.change => 'change',
      _Step.create => 'create',
      _Step.recover => 'recover',
      _ => throw StateError('Invalid password operation'),
    };
    final result = await c.run(action, {
      if (_new) 'password': _password.text,
      if (_login && !biometric) 'password': _current.text,
      if (_verify && !biometric) 'current': _current.text,
      if (widget.step == _Step.bio) 'value': !c.biometric,
      if (biometric || widget.step == _Step.bio || recovering)
        'reason': recovering ? s.protectRecoveryReason : s.protectBioReason,
    });
    if (!mounted) return;
    if (result == null) {
      widget.success?.call();
      return;
    }
    if (result == 'invalid') _current.clear();
    setState(
      () => _error = switch (result) {
        'invalid' => c.retryAfter > 0 ? s.protectWait : s.protectInvalid,
        'throttled' => s.protectWait,
        'weak' => s.protectMinimum,
        'cancelled' => null,
        _ when recovering => s.protectRecoveryFailed,
        _ when biometric || widget.step == _Step.bio => s.protectBioUnavailable,
        _ => s.protectError,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final c = ProtectionScope.of(context);
    final recovery = widget.step == _Step.recover;
    final requiresCurrent = _verify || _login;
    final validNew = !_new || (_strong && _match);
    final ready = validNew && (!requiresCurrent || _current.text.isNotEmpty);
    void edit(String value) => setState(() => _error = null);
    final canBio = c.biometric && requiresCurrent;
    return _PasswordColumn(
      children: [
        if (!_login) ...[
          _Banner(
            icon: recovery
                ? Icons.lock_reset_rounded
                : Icons.lock_outline_rounded,
            title: _new ? s.protectHeading : s.protectConfirm,
            description: switch (widget.step) {
              _Step.disable => s.protectDisableHint,
              _Step.bio => s.protectBioReason,
              _Step.recover => s.protectRecoveryReason,
              _ => s.protectLocal,
            },
          ),
          const SizedBox(height: 22),
        ],
        if (recovery) ...[
          _Note(s.protectRecoveryHint),
          const SizedBox(height: 20),
        ],
        if (requiresCurrent)
          _Secret(
            id: _login ? 'password' : 'current',
            label: _login ? s.protectPassword : s.protectCurrent,
            controller: _current,
            onChanged: edit,
            submit: _new ? null : _submit,
          ),
        if (_new) ...[
          if (_verify) const SizedBox(height: 18),
          _Secret(
            id: 'new',
            label: s.protectNew,
            controller: _password,
            onChanged: edit,
          ),
          const SizedBox(height: 18),
          _Secret(
            id: 'repeat',
            label: s.protectRepeat,
            controller: _repeat,
            onChanged: edit,
            submit: _submit,
          ),
          const SizedBox(height: 16),
          _Check(s.protectMinimum, valid: _strong),
          const SizedBox(height: 7),
          _Check(
            _repeat.text.isNotEmpty && !_match
                ? s.protectMismatch
                : s.protectMatches,
            valid: _match,
            invalid: _repeat.text.isNotEmpty && !_match,
          ),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: _body(context).copyWith(color: context.palette.danger),
              ),
            ),
          ),
        const SizedBox(height: 20),
        _Action(
          id: _login
              ? 'open'
              : _new
              ? 'save'
              : 'confirm',
          label: _login
              ? s.protectOpen
              : _new
              ? s.protectSave
              : widget.step == _Step.disable
              ? s.protectDisable
              : s.protectConfirm,
          icon: _login ? Icons.lock_open_rounded : Icons.check_rounded,
          onTap: ready ? _submit : null,
        ),
        if (canBio) ...[
          const SizedBox(height: 12),
          _Action(
            id: _login ? 'bio-login' : 'bio-confirm',
            secondary: true,
            label: s.protectBiometricLogin(c.method!),
            icon: c.kind == 'touch'
                ? Icons.fingerprint_rounded
                : Icons.face_retouching_natural_outlined,
            onTap: validNew ? () => _submit(biometric: true) : null,
          ),
        ],
        if (widget.step == _Step.create) ...[
          const SizedBox(height: 22),
          _Note(s.protectRecoveryHint),
        ],
      ],
    );
  }
}

/// Traverse the fields first, then their visibility buttons in the same order.
class _PasswordColumn extends StatelessWidget {
  const _PasswordColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    policy: OrderedTraversalPolicy(secondary: WidgetOrderTraversalPolicy()),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _Secret extends StatefulWidget {
  const _Secret({
    super.key,
    required this.id,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.submit,
  });
  final String id, label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback? submit;
  @override
  State<_Secret> createState() => _SecretState();
}

class _SecretState extends State<_Secret> with WidgetsBindingObserver {
  bool hide = true;
  late final VoidCallback _releasePreviewGuard;

  // Masking the last character can widen it without changing the selection.
  bool _keepCaretVisible(ScrollMetricsNotification notification) {
    final selection = widget.controller.selection;
    if (!hide || !selection.isValid || !selection.isCollapsed) return false;
    final editor = notification.context
        .findAncestorStateOfType<EditableTextState>();
    if (editor == null || !editor.widget.focusNode.hasPrimaryFocus) {
      return false;
    }
    final render = editor.renderEditable;
    final caret = render.getLocalRectForCaret(selection.extent);
    if (caret.left < 0 || caret.right > render.size.width) {
      editor.bringIntoView(selection.extent);
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _releasePreviewGuard = context
        .getInheritedWidgetOfExactType<ProtectionScope>()!
        .notifier!
        .protectPasswordField();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!hide && state != AppLifecycleState.resumed) {
      setState(() => hide = true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _releasePreviewGuard();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final field = TextField(
      key: ValueKey('protection-${widget.id}'),
      controller: widget.controller,
      obscureText: hide,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: null,
      textInputAction: widget.submit == null
          ? TextInputAction.next
          : TextInputAction.done,
      onSubmitted: widget.submit == null ? null : (_) => widget.submit!(),
      onChanged: widget.onChanged,
      readOnly: ProtectionScope.of(context).busy,
      style: TextStyle(fontSize: 17, color: context.palette.text),
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: _body(context),
        fillColor: context.palette.field,
        filled: true,
        contentPadding: const EdgeInsets.fromLTRB(18, 19, 10, 19),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: context.palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: context.palette.accent, width: 1.5),
        ),
        suffixIcon: FocusTraversalOrder(
          order: const NumericFocusOrder(2),
          child: IconButton(
            tooltip: hide ? s.protectShow : s.protectHide,
            onPressed: () => setState(() => hide = !hide),
            icon: Icon(
              hide ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              size: 21,
              color: context.palette.muted,
            ),
          ),
        ),
      ),
    );
    return FocusTraversalOrder(
      order: const NumericFocusOrder(1),
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _keepCaretVisible,
        child: field,
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check(this.text, {required this.valid, this.invalid = false});
  final String text;
  final bool valid, invalid;
  @override
  Widget build(BuildContext context) {
    final color = valid
        ? context.palette.mint
        : invalid
        ? context.palette.danger
        : context.palette.muted;
    return Row(
      children: [
        Icon(
          valid
              ? Icons.check_circle_outline_rounded
              : invalid
              ? Icons.error_outline_rounded
              : Icons.circle_outlined,
          size: 17,
          color: color,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text, style: _body(context).copyWith(color: color)),
        ),
      ],
    );
  }
}
