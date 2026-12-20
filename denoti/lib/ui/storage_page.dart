import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'native_services.dart';
import 'protection_page.dart';

const _sourceUrl = 'https://github.com/KratosHome/denoti';

extension StorageDevice on TargetPlatform {
  IconData get storageIcon => switch (this) {
    TargetPlatform.macOS => Icons.laptop_mac_rounded,
    TargetPlatform.windows || TargetPlatform.linux => Icons.computer_rounded,
    TargetPlatform.iOS => Icons.phone_iphone_rounded,
    _ => Icons.smartphone_rounded,
  };

  String localTitle(Strings s) => switch (this) {
    TargetPlatform.macOS => s.localMac,
    TargetPlatform.iOS || TargetPlatform.android => s.localPhone,
    _ => s.localDevice,
  };

  String location(Strings s) => switch (this) {
    TargetPlatform.macOS => s.settingsMac,
    TargetPlatform.iOS || TargetPlatform.android => s.settingsPhone,
    _ => s.settingsDevice,
  };
}

TextStyle _body(BuildContext context) => TextStyle(
  color: context.palette.muted,
  fontSize: 15,
  height: 1.5,
  fontWeight: FontWeight.w500,
);
TextStyle _title(BuildContext context) => TextStyle(
  color: context.palette.text,
  fontSize: 20,
  height: 1.35,
  fontWeight: FontWeight.w800,
);

class JournalButton extends StatelessWidget {
  const JournalButton({super.key, required this.onTap, required this.text});
  final VoidCallback onTap;
  final String text;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        foregroundColor: context.palette.onAccent,
        backgroundColor: context.palette.accent,
        minimumSize: const Size.fromHeight(56),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          const SizedBox(width: 22),
          Expanded(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Icon(Icons.arrow_forward_rounded, size: 22),
        ],
      ),
    );
  }
}

Future<void> showStorage(
  BuildContext context,
  VoidCallback onStart, {
  bool fromSettings = false,
}) async {
  final start = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) =>
          _StoragePage(showBackup: fromSettings && hasAppleServices),
    ),
  );
  if (start == true && context.mounted) onStart();
}

class _StoragePage extends StatelessWidget {
  const _StoragePage({required this.showBackup});
  final bool showBackup;

  Future<void> _openSource(BuildContext context) async {
    try {
      if (await launchUrl(
        Uri.parse(_sourceUrl),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } on PlatformException {
      // The platform may have no default browser.
    } on MissingPluginException {
      // Keep the address available even without a registered URL handler.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(Strings.of(context).sourceCode),
        content: const SelectableText(
          _sourceUrl,
          textDirection: TextDirection.ltr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(Strings.of(context).close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 20, 6),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: s.close,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: context.palette.text,
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            s.storage,
                            style: _title(context).copyWith(fontSize: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const LocalStorageBanner(expanded: true),
                        if (showBackup) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            key: const ValueKey('storage-backup'),
                            onPressed: () => showJournalBackup(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: context.palette.mint,
                              side: BorderSide(color: context.palette.border),
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            icon: const Icon(
                              Icons.lock_outline_rounded,
                              size: 20,
                            ),
                            label: Text(
                              s.backupTitle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        DecoratedBox(
                          key: const ValueKey('storage-sync-card'),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                context.palette.softAccent,
                                context.palette.surface,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              context.palette.radius,
                            ),
                            border: Border.all(color: context.palette.border),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.cloud_outlined,
                                      size: 26,
                                      color: context.palette.accent,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: _Badge(
                                        text: s.settingsSoon,
                                        color: context.palette.accent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(s.sync, style: _title(context)),
                                const SizedBox(height: 6),
                                Text(s.settingsSyncInfo, style: _body(context)),
                                const SizedBox(height: 16),
                                Text(
                                  s.settingsPrice,
                                  style: _title(context).copyWith(
                                    color: context.palette.accent,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(s.syncPrivacy, style: _body(context)),
                                const SizedBox(height: 4),
                                TextButton.icon(
                                  key: const ValueKey('storage-source-code'),
                                  onPressed: () => _openSource(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: context.palette.accent,
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(44, 44),
                                  ),
                                  icon: const Icon(
                                    Icons.open_in_new_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.sourceCode),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  color: context.palette.muted,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.planDetails,
                                  style: _body(context).copyWith(fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  child: JournalButton(
                    text: s.goJournal,
                    onTap: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LocalStorageBanner extends StatelessWidget {
  const LocalStorageBanner({super.key, this.expanded = false});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final platform = Theme.of(context).platform;
    final device = platform.storageIcon;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: context.palette.border),
        borderRadius: BorderRadius.circular(context.palette.radius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.palette.radius),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: context.palette.surface,
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerEnd,
                  widthFactor: .65,
                  child: Image.asset(
                    context.palette.image,
                    fit: BoxFit.cover,
                    alignment: const Alignment(.5, -.1),
                    matchTextDirection: true,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      context.palette.surface,
                      context.palette.surface.withValues(alpha: .94),
                      context.palette.surface.withValues(alpha: .58),
                    ],
                    stops: const [.35, .57, 1],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: expanded ? 164 : 100),
              child: Padding(
                padding: EdgeInsets.all(expanded ? 20 : 16),
                child: expanded
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Icon(
                                device,
                                size: 23,
                                color: context.palette.mint,
                              ),
                              Text(
                                s.settingsNow,
                                style: _body(context).copyWith(
                                  color: context.palette.mint,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                platform.location(s),
                                style: _title(context),
                              ),
                              _Badge(
                                text: s.settingsFree,
                                color: context.palette.mint,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.storagePrivacy,
                            style: _body(context)
                                .copyWith(color: context.palette.text),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Icon(device, color: context.palette.mint, size: 23),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  platform.localTitle(s),
                                  style: _title(context).copyWith(fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.settingsOffline,
                                  style: _body(context)
                                      .copyWith(color: context.palette.text),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
          height: 1.25,
        ),
      ),
    ),
  );
}
