import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/strings.dart';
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

const _white = Color(0xfff6f6ff);
const _muted = Color(0xffbdc4dd);
const _accent = Color(0xffc2b0ff);
const _mint = Color(0xff76ddc1);
const _ink = Color(0xff211a3f);
const _body = TextStyle(
  color: _muted,
  fontSize: 15,
  height: 1.5,
  fontWeight: FontWeight.w500,
);
const _title = TextStyle(
  color: _white,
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
        foregroundColor: _ink,
        backgroundColor: _accent,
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
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: _white,
                        ),
                      ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            s.storage,
                            style: _title.copyWith(fontSize: 22),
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
                              foregroundColor: _mint,
                              side: const BorderSide(color: Color(0xff325854)),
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
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xff282544), Color(0xff191d32)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: const Color(0xff433b64)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.cloud_outlined,
                                      size: 26,
                                      color: _accent,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: _Badge(
                                        text: s.settingsSoon,
                                        color: _accent,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Text(s.sync, style: _title),
                                const SizedBox(height: 6),
                                Text(s.syncOnlineOnly, style: _body),
                                const SizedBox(height: 16),
                                Text(
                                  s.settingsPrice,
                                  style: _title.copyWith(
                                    color: _accent,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(s.syncPrivacy, style: _body),
                                const SizedBox(height: 4),
                                TextButton.icon(
                                  key: const ValueKey('storage-source-code'),
                                  onPressed: () => _openSource(context),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _accent,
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
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.info_outline_rounded,
                                  color: _muted,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  s.planDetails,
                                  style: _body.copyWith(fontSize: 14),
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
        border: Border.all(color: const Color(0xff353b5a)),
        borderRadius: BorderRadius.circular(22),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xff191f39),
                child: FractionallySizedBox(
                  alignment: AlignmentDirectional.centerEnd,
                  widthFactor: .65,
                  child: Image.asset(
                    'assets/landscape.png',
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
                    colors: const [
                      Color(0xff191f39),
                      Color(0xf0181e38),
                      Color(0x22171d32),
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
                              Icon(device, size: 23, color: _mint),
                              Text(
                                s.settingsNow,
                                style: _body.copyWith(
                                  color: _mint,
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
                              Text(platform.location(s), style: _title),
                              _Badge(text: s.settingsFree, color: _mint),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.storagePrivacy,
                            style: _body.copyWith(
                              color: const Color(0xffe0e4f8),
                              shadows: const [Shadow(blurRadius: 7)],
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Icon(device, color: _mint, size: 23),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  platform.localTitle(s),
                                  style: _title.copyWith(fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.settingsOffline,
                                  style: _body.copyWith(
                                    color: const Color(0xffd4daf0),
                                  ),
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
