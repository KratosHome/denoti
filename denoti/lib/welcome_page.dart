import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'l10n/generated/strings.dart';
import 'ui/languages.dart';

const _bg = Color(0xff0c1020);
const _white = Color(0xfff6f6ff);
const _muted = Color(0xffbdc4dd);
const _accent = Color(0xffc2b0ff);
const _mint = Color(0xff76ddc1);
const _ink = Color(0xff211a3f);
const _divider = Color(0xff2b314a);

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth, height = box.maxHeight;
          final padding = MediaQuery.paddingOf(context);
          final wide = width >= 780 && width > height;
          final compact = height < 755;
          final gap = compact ? 16.0 : 23.0;
          final horizontal = wide
              ? (width * .05).clamp(32.0, 80.0)
              : (width * .051).clamp(18.0, 36.0);
          final top = math.max(padding.top + 8, compact ? 50.0 : 60.0);
          final imageHeight = math.max(
            top + 94,
            (height * (compact ? .286 : .318)).clamp(152.0, 344.0),
          );

          final content = _Intro(
            compact: compact,
            wide: wide,
            onStart: onStart,
          );

          if (wide) {
            // Keep each half independent when the folding display opens.
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 48,
                  child: _Scene(
                    wide: true,
                    top: math.max(padding.top + 12, 36),
                  ),
                ),
                Expanded(
                  flex: 52,
                  child: SafeArea(
                    left: false,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontal,
                          vertical: 28,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 455),
                          child: content,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final bottom = math.max(
            16.0,
            padding.bottom + (compact ? 9.0 : 19.0),
          );
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: _Scene(wide: false, top: top),
                ),
                SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontal,
                      gap + (compact ? 1 : 7),
                      horizontal,
                      bottom,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 510,
                        minHeight: math.max(
                          0,
                          height -
                              imageHeight -
                              gap -
                              (compact ? 1 : 7) -
                              bottom,
                        ),
                      ),
                      child: content,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({required this.wide, required this.top});
  final bool wide;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/landscape.png',
          fit: BoxFit.cover,
          alignment: wide ? const Alignment(.63, 0) : const Alignment(.42, 0),
          excludeFromSemantics: true,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: wide ? Alignment.centerLeft : Alignment.topCenter,
              end: wide ? Alignment.centerRight : Alignment.bottomCenter,
              colors: wide
                  ? const [
                      Color(0x110C1020),
                      Colors.transparent,
                      Color(0x220C1020),
                    ]
                  : const [
                      Color(0x550C1020),
                      Colors.transparent,
                      Colors.transparent,
                      _bg,
                    ],
              stops: wide ? null : const [0, .38, .78, 1],
            ),
          ),
        ),
        Positioned.directional(
          textDirection: Directionality.of(context),
          top: top,
          start: wide ? 36 : 22,
          end: 16,
          child: SafeArea(
            top: false,
            bottom: false,
            child: Row(
              children: [
                ClipRSuperellipse(
                  borderRadius: BorderRadius.circular(wide ? 14 : 11),
                  child: Image.asset(
                    'assets/icon.png',
                    width: wide ? 52 : 44,
                    excludeFromSemantics: true,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Denoti',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: wide ? 31 : 27,
                      height: 36 / 27,
                      fontWeight: FontWeight.w800,
                      color: _white,
                      letterSpacing: -.54,
                      shadows: const [
                        Shadow(blurRadius: 16, color: Color(0x66000022)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  key: const ValueKey('welcome-language'),
                  tooltip: Strings.of(context).editLanguage,
                  onPressed: () => chooseLanguage(context),
                  icon: const Icon(
                    Icons.language_rounded,
                    size: 22,
                    color: Color(0xffe5e0ff),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({
    required this.compact,
    required this.wide,
    required this.onStart,
  });
  final bool compact;
  final bool wide;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final mac = Theme.of(context).platform == TargetPlatform.macOS;
    final small = compact && !wide;
    final titleSize = wide
        ? 38.0
        : small
        ? 30.0
        : 35.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                s.welcomeTitle,
                style: TextStyle(
                  fontSize: titleSize,
                  height: 43 / 35,
                  color: _white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
              ),
            ),
            SizedBox(height: small ? 10 : 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                s.welcomeBody,
                style: TextStyle(
                  fontSize: 16,
                  height: small ? 1.4 : 25 / 16,
                  fontWeight: FontWeight.w500,
                  color: _muted,
                ),
              ),
            ),
            SizedBox(height: small ? 6 : 15),
            _Feature(
              compact: small,
              icon: mac ? Icons.laptop_mac_rounded : Icons.phone_iphone_rounded,
              color: _mint,
              title: mac ? s.localMac : s.localPhone,
              detail: s.localDetail,
            ),
            const Divider(height: 1, indent: 62, endIndent: 6, color: _divider),
            _Feature(
              compact: small,
              icon: Icons.cloud_outlined,
              color: _accent,
              title: s.sync,
              detail: s.syncDetail,
              onTap: () => showStorage(context, onStart),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.only(
            top: wide
                ? 34
                : small
                ? 12
                : 24,
          ),
          child: _StartButton(text: s.start, onTap: onStart),
        ),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.compact,
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    this.onTap,
  });

  final bool compact;
  final IconData icon;
  final Color color;
  final String title, detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(horizontal: 3, vertical: compact ? 11 : 21),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: color.withValues(alpha: .12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    height: 22 / 16,
                    color: _white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 19 / 14,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.chevron_right_rounded,
              size: 21,
              color: Color(0xff969fbd),
            ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: row,
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onTap, required this.text});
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

Future<void> showStorage(BuildContext context, VoidCallback onStart) async {
  final s = Strings.of(context);
  final mac = Theme.of(context).platform == TargetPlatform.macOS;
  final start = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: const Color(0xff171c31),
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.storage,
                    style: TextStyle(
                      color: _white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(sheet),
                  icon: const Icon(Icons.close_rounded, color: _muted),
                ),
              ],
            ),
            _Feature(
              compact: false,
              icon: Icons.lock_outline_rounded,
              color: _mint,
              title: mac ? s.macFree : s.phoneFree,
              detail: s.offline,
            ),
            const Divider(height: 1, color: _divider),
            _Feature(
              compact: false,
              icon: Icons.cloud_outlined,
              color: _accent,
              title: s.comingPrice,
              detail: s.planDetails,
            ),
            const SizedBox(height: 8),
            _StartButton(
              text: s.goJournal,
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      ),
    ),
  );
  if (start == true && context.mounted) onStart();
}
