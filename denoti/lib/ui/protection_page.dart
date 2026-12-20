import 'dart:convert' show utf8;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import '../sync/sync_exchange.dart' show BackupDecision;
import 'native_services.dart';
import 'protection.dart';

part 'backup_page.dart';
part 'protection_form.dart';

const _purple = Color(0xffc2b0ff);
const _mint = Color(0xff76ddc1);
const _muted = Color(0xffbdc4dd);
const _red = Color(0xffffa1b4);
const _white = Color(0xfff6f6ff);
const _panel = Color(0xff181d32);
const _line = Color(0xff2b314a);
const _title = TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 23,
  height: 1.32,
  color: _white,
);
const _heading = TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 18,
  height: 1.4,
  color: _white,
);
const _body = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  height: 1.45,
  color: _muted,
);

enum _Step {
  overview,
  create,
  change,
  disable,
  bio,
  created,
  changed,
  login,
  recover,
}

class ProtectionPage extends StatefulWidget {
  const ProtectionPage({super.key});
  @override
  State<ProtectionPage> createState() => _ProtectionPageState();
}

class _ProtectionPageState extends State<ProtectionPage> {
  _Step step = _Step.overview;

  void go(_Step next) {
    FocusScope.of(context).unfocus();
    setState(() => step = next);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final access = ProtectionScope.of(context);
    final main = step == _Step.overview;
    final complete = step == _Step.created || step == _Step.changed;
    void back() => main ? Navigator.of(context).pop() : go(_Step.overview);
    return PopScope(
      canPop: main && !access.busy,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && !main && !access.busy) back();
      },
      child: _Page(
        title: switch (step) {
          _Step.create => s.protectCreate,
          _Step.change => s.protectChange,
          _Step.disable => s.protectDisable,
          _Step.bio => access.method ?? s.protectBiometrics,
          _ => s.protectTitle,
        },
        back: access.busy ? null : back,
        child: main
            ? _Overview(go: go)
            : complete
            ? _Complete(changed: step == _Step.changed, done: back)
            : _PasswordForm(
                key: ValueKey(step),
                step: step,
                success: () => go(switch (step) {
                  _Step.create => _Step.created,
                  _Step.change => _Step.changed,
                  _ => _Step.overview,
                }),
              ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.back, required this.child});
  final String title;
  final VoidCallback? back;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            key: ValueKey(title),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: Strings.of(context).back,
                      onPressed: back,
                      style: IconButton.styleFrom(
                        backgroundColor: _panel,
                        foregroundColor: _purple,
                      ),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(title, style: _title),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Overview extends StatelessWidget {
  const _Overview({required this.go});
  final ValueChanged<_Step> go;

  @override
  Widget build(BuildContext context) {
    final c = ProtectionScope.of(context);
    final s = Strings.of(context);
    final canBio = c.method != null;
    final intervals = {0: s.protectNow, 60: s.protectOne, 300: s.protectFive};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Banner(
          icon: c.enabled
              ? Icons.verified_user_outlined
              : Icons.lock_open_rounded,
          title: c.enabled ? s.protectEnabled : s.protectDisabled,
          description: c.enabled ? s.protectLocal : s.protectIntro,
        ),
        const SizedBox(height: 24),
        if (!c.enabled) ...[
          _Action(
            id: 'create',
            label: s.protectCreate,
            icon: Icons.key_rounded,
            onTap: () => go(_Step.create),
          ),
          const SizedBox(height: 20),
          _Note(s.protectRecoveryHint),
        ] else ...[
          Text(s.protectUnlocking, style: _heading),
          const SizedBox(height: 10),
          _Panel(
            children: [
              _Option(
                id: 'change',
                icon: Icons.key_rounded,
                title: s.protectAppPassword,
                subtitle: s.protectChange,
                onTap: () => go(_Step.change),
              ),
              _Option(
                id: 'bio',
                icon: c.kind == 'touch'
                    ? Icons.fingerprint_rounded
                    : Icons.face_retouching_natural_outlined,
                title: c.method ?? s.protectBiometrics,
                subtitle: canBio ? s.protectBioHint : s.protectBioUnavailable,
                onTap: canBio ? () => go(_Step.bio) : null,
                end: IgnorePointer(
                  child: Switch.adaptive(
                    value: c.biometric,
                    onChanged: canBio ? (_) {} : null,
                    activeTrackColor: _purple,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(s.protectAuto, style: _heading),
          const SizedBox(height: 4),
          Text(s.protectWhen, style: _body),
          const SizedBox(height: 12),
          _Panel(
            children: [
              for (final entry in intervals.entries)
                _Option(
                  id: 'delay-${entry.key}',
                  title: entry.value,
                  selected: c.delay == entry.key,
                  onTap: () async {
                    if (c.delay == entry.key) return;
                    final error = await c.run('setDelay', {
                      'seconds': entry.key,
                    });
                    if (error != null &&
                        error != 'cancelled' &&
                        context.mounted &&
                        !c.blocked) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(s.protectError)));
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          _Action(
            id: 'now',
            label: s.protectLock,
            icon: Icons.lock_outline_rounded,
            onTap: c.lock,
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('protection-disable'),
            onPressed: c.busy ? null : () => go(_Step.disable),
            child: Text(
              s.protectDisable,
              style: _body.copyWith(color: _red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    );
  }
}

class _Complete extends StatelessWidget {
  const _Complete({required this.changed, required this.done});
  final bool changed;
  final VoidCallback done;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final c = ProtectionScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Banner(
          icon: Icons.check_circle_outline_rounded,
          title: changed ? s.protectChanged : s.protectSaved,
          description: c.biometric
              ? s.protectNextBio(c.method!)
              : s.protectNext,
        ),
        const SizedBox(height: 26),
        Text(s.protectCheck, style: _heading),
        const SizedBox(height: 8),
        Text(s.protectCheckHint, style: _body),
        const SizedBox(height: 20),
        _Action(
          id: 'now',
          label: s.protectLock,
          icon: Icons.lock_outline_rounded,
          onTap: c.lock,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: done,
          child: Text(
            s.done,
            style: _heading.copyWith(fontSize: 16, color: _purple),
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.title,
    required this.description,
  });
  final IconData icon;
  final String title, description;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      image: const DecorationImage(
        image: AssetImage('assets/landscape.png'),
        fit: BoxFit.cover,
        alignment: Alignment.centerRight,
      ),
      border: Border.all(color: const Color(0xff403965)),
      borderRadius: BorderRadius.circular(22),
    ),
    clipBehavior: Clip.antiAlias,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xf41b1937), Color(0xbf1b1937), Color(0x331b1937)],
          stops: [0, .57, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: _purple, size: 29),
            const SizedBox(height: 12),
            Text(title, style: _heading.copyWith(fontSize: 20)),
            const SizedBox(height: 5),
            Text(
              description,
              style: _body.copyWith(color: const Color(0xffe1e2f4)),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Material(
    color: _panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(19),
      side: const BorderSide(color: _line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final item in children) ...[
          if (item != children.first)
            const Divider(height: 1, indent: 16, endIndent: 16, color: _line),
          item,
        ],
      ],
    ),
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.id,
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.end,
    this.selected,
  });
  final String id, title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final Widget? end;
  final bool? selected;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('protection-$id'),
        onTap: ProtectionScope.of(context).busy ? null : onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: subtitle == null ? 14 : 12,
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: _purple, size: 25),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _heading.copyWith(
                        fontSize: 16,
                        color: selected == true ? _purple : _white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: _body.copyWith(fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              end ??
                  (selected == null
                      ? const Icon(Icons.chevron_right_rounded, color: _muted)
                      : Icon(
                          selected!
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: selected! ? _purple : const Color(0xff646d8e),
                          size: 22,
                        )),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.only(top: 1),
        child: Icon(Icons.info_outline_rounded, size: 19, color: _purple),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: _body)),
    ],
  );
}

class _Action extends StatelessWidget {
  const _Action({
    required this.id,
    required this.label,
    required this.icon,
    required this.onTap,
    this.secondary = false,
  });
  final String id, label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool secondary;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    key: ValueKey('protection-$id'),
    onPressed: ProtectionScope.of(context).busy ? null : onTap,
    style: FilledButton.styleFrom(
      backgroundColor: secondary ? _panel : _purple,
      foregroundColor: secondary ? _purple : const Color(0xff1a1532),
      disabledBackgroundColor: const Color(0xff2c2d4a),
      minimumSize: const Size(0, 54),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      textStyle: const TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w800,
        fontFamily: 'Manrope',
      ),
    ),
    icon: Icon(icon, size: 21),
    label: Text(label, textAlign: TextAlign.center),
  );
}
