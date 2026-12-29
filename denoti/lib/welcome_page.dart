import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'build_info.dart';
import 'l10n/generated/strings.dart';
import 'startup_trace.dart';
import 'ui/app_theme.dart';
import 'ui/languages.dart';
import 'ui/native_services.dart';
import 'ui/storage_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onStart});
  final VoidCallback onStart;

  static const _portraitRatio = 1343 / 1920;
  static const _wideArtworkFraction = .48;

  static bool _wide(Size size) => size.width >= 780 && size.width > size.height;

  static double _height(Size size, EdgeInsets padding) {
    final top = math.max(padding.top + 8, size.height < 755 ? 50.0 : 60.0);
    return math.max(
      top + (size.width < 500 ? 110 : 94),
      (size.height * (size.height - padding.bottom < 840 ? .265 : .302)).clamp(
        152.0,
        344.0,
      ),
    );
  }

  // Use the same cache key while the protection check is still in progress.
  static ImageProvider artwork(AppPalette palette, MediaQueryData view) {
    final size = view.size;
    final wide = _wide(size);
    final width = size.width * (wide ? _wideArtworkFraction : .68);
    final height = wide ? size.height : _height(size, view.padding);
    final pixels =
        math.max(width, height * _portraitRatio) * view.devicePixelRatio;
    final cacheWidth = switch (pixels) {
      <= 540 => 540,
      <= 810 => 810,
      <= 1080 => 1080,
      _ => null,
    };
    return ResizeImage.resizeIfNeeded(
      cacheWidth,
      null,
      AssetImage(palette.welcomeAsset),
    );
  }

  @override
  Widget build(BuildContext context) {
    startupTrace?.afterFrame(context, StartupEvent.welcomeFrame);
    // Rotation can replace both panels while their routes are open.
    void language() => chooseLanguage(context);
    void storage() => showStorage(context, onStart);

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth, height = box.maxHeight;
          final padding = MediaQuery.paddingOf(context);
          final wide = _wide(box.biggest);
          final compact = height < 755;
          final stackLanguage = width < 500;
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final horizontal = wide
              ? (width * .05).clamp(32.0, 80.0)
              : (width * .051).clamp(18.0, 36.0);
          final top = math.max(padding.top + 8, compact ? 50.0 : 60.0);
          final availableHeight = height - padding.bottom;
          final imageHeight = _height(box.biggest, padding);
          Widget inset(Widget child) => SafeArea(
            top: false,
            bottom: false,
            left: !wide || rtl,
            right: !wide || !rtl,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 455 : 510),
                  child: child,
                ),
              ),
            ),
          );
          final intro = _Intro(
            compact: wide ? height < 500 : availableHeight < (rtl ? 850 : 800),
            wide: wide,
            onStorage: storage,
          );
          final body = Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (!wide)
                        SizedBox(
                          height: imageHeight,
                          width: double.infinity,
                          child: _Scene(
                            wide: false,
                            stackLanguage: stackLanguage,
                            top: top,
                            onLanguage: language,
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: wide
                              ? padding.top + 26
                              : compact
                              ? 10
                              : 18,
                        ),
                        child: inset(intro),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: compact ? 12 : 18,
                  bottom: math.max(16, padding.bottom + (compact ? 9 : 19)),
                ),
                child: inset(
                  JournalButton(
                    text: Strings.of(context).start,
                    onTap: startupTrace == null
                        ? onStart
                        : () {
                            startupTrace?.mark(StartupEvent.startTap);
                            onStart();
                          },
                  ),
                ),
              ),
            ],
          );
          if (!wide) return body;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 48,
                child: _Scene(
                  wide: true,
                  top: math.max(padding.top + 12, 36),
                  onLanguage: language,
                ),
              ),
              Expanded(
                flex: 52,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 640),
                    child: body,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene({
    required this.wide,
    required this.top,
    this.stackLanguage = false,
    required this.onLanguage,
  });
  final bool wide;
  final double top;
  final bool stackLanguage;
  final VoidCallback onLanguage;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final size = MediaQuery.sizeOf(context);
    final compactArtwork =
        size.width < 370 || (stackLanguage && size.height < 755);
    // The quiet top-left of the portrait can be cropped or opposite the logo.
    final protectBrand =
        wide &&
        (rtl ||
            size.width * WelcomePage._wideArtworkFraction >
                size.height * WelcomePage._portraitRatio);
    final fadeStart = protectBrand
        ? ((top + 64) / size.height).clamp(.1, .5)
        : .1;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRSuperellipse(
          borderRadius: BorderRadius.circular(wide ? 14 : 11),
          child: Image.asset(
            'assets/icon.png',
            cacheWidth: 512,
            width: wide ? 52 : 44,
            excludeFromSemantics: true,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Denoti',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: wide ? 31 : 27,
                  height: 36 / 27,
                  fontWeight: FontWeight.w800,
                  color: context.palette.text,
                  letterSpacing: -.54,
                ),
              ),
              Text(
                '${Strings.of(context).buildLabel} ${displayBuildVersion(context)}',
                key: const ValueKey('welcome-build'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: wide ? context.palette.muted : context.palette.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final language = Tooltip(
      message: Strings.of(context).editLanguage,
      child: TextButton.icon(
        key: const ValueKey('welcome-language'),
        onPressed: onLanguage,
        style: TextButton.styleFrom(
          foregroundColor: context.palette.text,
          backgroundColor: context.palette.raised,
          minimumSize: const Size(64, 36),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          side: BorderSide(color: context.palette.border),
        ),
        icon: const Icon(Icons.language_rounded, size: 18),
        label: Text(
          Localizations.localeOf(context).languageCode.toUpperCase(),
          textScaler: TextScaler.noScaling,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        FractionallySizedBox(
          alignment: AlignmentDirectional.centerEnd,
          widthFactor: wide ? 1 : .68,
          child: Image(
            image: WelcomePage.artwork(context.palette, MediaQuery.of(context)),
            frameBuilder: startupTrace == null
                ? null
                : (context, child, frame, _) {
                    if (frame != null) {
                      startupTrace?.afterFrame(
                        context,
                        StartupEvent.coverFrame,
                      );
                    }
                    return child;
                  },
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => ColoredBox(color: context.palette.sky),
          ),
        ),
        if (!wide)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  context.palette.background,
                  context.palette.background.withValues(alpha: 0),
                ],
                stops: compactArtwork ? const [.55, .87] : const [.33, .61],
              ),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                context.palette.background.withValues(alpha: .94),
                context.palette.background.withValues(
                  alpha: protectBrand ? .86 : .74,
                ),
                context.palette.background.withValues(alpha: 0),
                context.palette.background.withValues(alpha: 0),
                context.palette.background.withValues(alpha: wide ? .16 : 1),
              ],
              stops: wide
                  ? [0, fadeStart, math.max(.31, fadeStart + .14), .85, 1]
                  : const [0, .22, .55, .78, 1],
            ),
          ),
        ),
        if (!wide)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const AlignmentDirectional(-.46, -.2),
                radius: .68,
                colors: [
                  context.palette.background.withValues(alpha: .84),
                  context.palette.background.withValues(alpha: 0),
                ],
                stops: const [.34, 1],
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
            left: !wide || !rtl,
            right: !wide || rtl,
            child: stackLanguage
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      brand,
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 56),
                        child: language,
                      ),
                    ],
                  )
                : Row(
                    spacing: 12,
                    children: [
                      Flexible(child: brand),
                      language,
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
    required this.onStorage,
  });
  final bool compact;
  final bool wide;
  final VoidCallback onStorage;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final platform = Theme.of(context).platform;
    final gap = compact ? 10.0 : 17.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            s.welcomeTitle,
            style: TextStyle(
              fontSize: compact
                  ? 30
                  : wide
                  ? 38
                  : 35,
              height: 43 / 35,
              color: context.palette.text,
              fontWeight: FontWeight.w800,
              letterSpacing: -.7,
            ),
          ),
        ),
        SizedBox(height: compact ? 14 : 24),
        _Feature(
          icon: Icons.sentiment_satisfied_alt_rounded,
          color: context.palette.accent,
          title: s.welcomeJournal,
          detail: s.welcomeJournalDetail,
        ),
        SizedBox(height: gap),
        _Feature(
          icon: Icons.check_circle_outline_rounded,
          color: context.palette.mint,
          title: s.welcomePlans,
          detail: hasAppleServices
              ? s.welcomePlansDetail
              : s.welcomeTasksDetail,
        ),
        SizedBox(height: gap),
        _Feature(
          icon: Icons.bar_chart_rounded,
          color: context.palette.gold,
          title: s.welcomeStats,
          detail: s.welcomeStatsDetail,
        ),
        SizedBox(height: compact ? 14 : 24),
        Material(
          color: context.palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: context.palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _Feature(
                icon: platform.storageIcon,
                color: context.palette.mint,
                title: platform.localTitle(s),
                detail: s.localDetail,
                inset: compact ? 8 : 12,
              ),
              Divider(
                height: 1,
                indent: 50,
                endIndent: 16,
                color: context.palette.border,
              ),
              _Feature(
                icon: Icons.cloud_outlined,
                color: context.palette.accent,
                title: s.sync,
                detail: '${s.syncDetail}\n${s.syncPrivacy}',
                inset: compact ? 8 : 12,
                onTap: onStorage,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    this.inset,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title, detail;
  final double? inset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final highlight = inset == null;
    final row = MergeSemantics(
      child: Padding(
        padding: highlight
            ? EdgeInsets.zero
            : EdgeInsets.symmetric(horizontal: 16, vertical: inset!),
        child: Row(
          children: [
            if (highlight)
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: color.withValues(alpha: .12),
                ),
                child: Icon(icon, color: color, size: 25),
              )
            else
              Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: highlight ? 16 : 15,
                      height: 1.32,
                      color: context.palette.text,
                    ),
                  ),
                  SizedBox(height: highlight ? 4 : 2),
                  Text(
                    detail,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: highlight ? 14 : 13,
                      height: 1.38,
                      color: context.palette.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 21,
                color: context.palette.faint,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
