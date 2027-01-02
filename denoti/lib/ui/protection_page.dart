import 'dart:async' show StreamSubscription, Timer, unawaited;
import 'dart:convert' show utf8;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alarm_session.dart';
import 'alerts.dart';
import 'app_theme.dart';
import 'native_services.dart';
import 'protection.dart';
import 'sync_editor.dart';

part 'automatic_backups.dart';
part 'backup_folder.dart';
part 'backup_import.dart';
part 'backup_page.dart';
part 'backup_restore.dart';
part 'protection_form.dart';

TextStyle _title(BuildContext context) => TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 23,
  height: 1.32,
  color: context.palette.text,
);
TextStyle _heading(BuildContext context) => TextStyle(
  fontWeight: FontWeight.w800,
  fontSize: 18,
  height: 1.4,
  color: context.palette.text,
);
TextStyle _body(BuildContext context) => TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  height: 1.45,
  color: context.palette.muted,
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
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: Strings.of(context).back,
                      onPressed: back,
                      style: IconButton.styleFrom(
                        backgroundColor: context.palette.surface,
                        foregroundColor: context.palette.accent,
                      ),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 19,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(title, style: _title(context)),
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
          Text(s.protectUnlocking, style: _heading(context)),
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
                    activeTrackColor: context.palette.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(s.protectAuto, style: _heading(context)),
          const SizedBox(height: 4),
          Text(s.protectWhen, style: _body(context)),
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
              style: _body(context).copyWith(
                color: context.palette.danger,
                fontWeight: FontWeight.w700,
              ),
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
        Text(s.protectCheck, style: _heading(context)),
        const SizedBox(height: 8),
        Text(s.protectCheckHint, style: _body(context)),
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
            style: _heading(context)
                .copyWith(fontSize: 16, color: context.palette.accent),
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
      image: context.palette.headerDecoration(alignment: Alignment.centerRight),
      border: Border.all(color: context.palette.border),
      borderRadius: BorderRadius.circular(context.palette.radius),
    ),
    clipBehavior: Clip.antiAlias,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            context.palette.surface,
            context.palette.surface.withValues(alpha: .9),
            context.palette.surface.withValues(alpha: .62),
          ],
          stops: const [0, .57, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: context.palette.accent, size: 29),
            const SizedBox(height: 12),
            Text(title, style: _heading(context).copyWith(fontSize: 20)),
            const SizedBox(height: 5),
            Text(
              description,
              style: _body(context).copyWith(color: context.palette.text),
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
    color: context.palette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.palette.radius),
      side: BorderSide(color: context.palette.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final item in children) ...[
          if (item != children.first)
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: context.palette.border,
            ),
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
                Icon(icon, color: context.palette.accent, size: 25),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: _heading(context).copyWith(
                        fontSize: 16,
                        color: selected == true
                            ? context.palette.accent
                            : context.palette.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: _body(context).copyWith(fontSize: 13),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              end ??
                  (selected == null
                      ? Icon(
                          Icons.chevron_right_rounded,
                          color: context.palette.muted,
                        )
                      : Icon(
                          selected!
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: selected!
                              ? context.palette.accent
                              : context.palette.faint,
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
      Padding(
        padding: const EdgeInsets.only(top: 1),
        child: Icon(
          Icons.info_outline_rounded,
          size: 19,
          color: context.palette.accent,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: _body(context))),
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
      backgroundColor: secondary
          ? context.palette.surface
          : context.palette.accent,
      foregroundColor: secondary
          ? context.palette.accent
          : context.palette.onAccent,
      disabledBackgroundColor: context.palette.field,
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
