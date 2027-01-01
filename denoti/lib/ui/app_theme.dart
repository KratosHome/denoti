import 'package:material_ui/material_ui.dart';

import '../data/holiday_calendar.dart';
import '../data/preference_values.dart' show canonicalThemeKey;

/// The enum name is the stable key for both shared and local themes.
enum AppTheme implements AppPalette {
  orbit(
    radius: 19,
    background: Color(0xff0f1219),
    surface: Color(0xff1a1e28),
    raised: Color(0xff252b38),
    field: Color(0xff141720),
    border: Color(0xff343b49),
    text: Color(0xfff3f5ff),
    muted: Color(0xffaab3c9),
    accent: Color(0xffa9c2ff),
    onAccent: Color(0xff101d39),
    softAccent: Color(0xff283752),
    red: Color(0xffff8295),
    coral: Color(0xffffa080),
    green: Color(0xff9cde83),
    mint: Color(0xff76d9b8),
    blue: Color(0xffadcbff),
    gold: Color(0xfffad18e),
    pink: Color(0xfff4aebd),
    danger: Color(0xffff989f),
    sky: Color(0xff111a29),
  ),
  porcelain(
    radius: 13,
    light: true,
    titleFont: 'Lora',
    background: Color(0xfff8f5ef),
    surface: Color(0xfffffdf9),
    raised: Color(0xffedeae3),
    field: Color(0xfff6f3ed),
    border: Color(0xffd9d7d1),
    text: Color(0xff19253d),
    muted: Color(0xff606774),
    accent: Color(0xff204da2),
    onAccent: Color(0xffffffff),
    softAccent: Color(0xffe3ebfc),
    red: Color(0xffb62c47),
    coral: Color(0xffac4221),
    green: Color(0xff457322),
    mint: Color(0xff186952),
    blue: Color(0xff23569d),
    gold: Color(0xff8b530f),
    pink: Color(0xff9d465d),
    danger: Color(0xffb73542),
    sky: Color(0xfffbf1e1),
  ),
  shchedryk(
    radius: 18,
    titleFont: 'Lora',
    background: Color(0xff092424),
    surface: Color(0xff123332),
    raised: Color(0xff1c4340),
    field: Color(0xff0c2b2c),
    border: Color(0xff31504b),
    text: Color(0xfffff7e6),
    muted: Color(0xffb0cac0),
    accent: Color(0xffffd287),
    onAccent: Color(0xff362000),
    softAccent: Color(0xff4c4130),
    red: Color(0xffff898d),
    coral: Color(0xffffa885),
    green: Color(0xffacdd7f),
    mint: Color(0xff87dbb7),
    blue: Color(0xffafdfdf),
    gold: Color(0xffffd48a),
    pink: Color(0xffffa69a),
    danger: Color(0xffff9b90),
    sky: Color(0xff073334),
  ),
  afterglow(
    radius: 12,
    titleFont: 'Georgia',
    background: Color(0xff21171f),
    surface: Color(0xff30232c),
    raised: Color(0xff432f36),
    field: Color(0xff291c26),
    border: Color(0xff503943),
    text: Color(0xfffff4eb),
    muted: Color(0xffd1b6b9),
    accent: Color(0xffffad7d),
    onAccent: Color(0xff36180f),
    softAccent: Color(0xff56352f),
    red: Color(0xffff8191),
    coral: Color(0xffffa17e),
    green: Color(0xffb4de83),
    mint: Color(0xff9cdcbf),
    blue: Color(0xffffbc9a),
    gold: Color(0xffffd59d),
    pink: Color(0xfff5aec0),
    danger: Color(0xffff999d),
    sky: Color(0xff432031),
  ),
  matcha(
    radius: 24,
    light: true,
    background: Color(0xfff2f4e7),
    surface: Color(0xfffcfcf5),
    raised: Color(0xffe7ebd9),
    field: Color(0xffeff1e4),
    border: Color(0xffd6dcc6),
    text: Color(0xff172c22),
    muted: Color(0xff556554),
    accent: Color(0xff255e3e),
    onAccent: Color(0xfffffff3),
    softAccent: Color(0xffddecc4),
    red: Color(0xffab3042),
    coral: Color(0xffa74924),
    green: Color(0xff4f701e),
    mint: Color(0xff206245),
    blue: Color(0xff2b654d),
    gold: Color(0xff84571d),
    pink: Color(0xff994744),
    danger: Color(0xffae323b),
    sky: Color(0xfff5f0cc),
  );

  static const standard = [orbit, porcelain, afterglow, matcha];

  // Keep legacy sync keys readable without rewriting another device's choice.
  static AppTheme baseFromKey(String? key) {
    final theme = fromKey(key);
    return standard.contains(theme) ? theme : orbit;
  }

  const AppTheme({
    this.titleFont = 'Manrope',
    required this.sky,
    this.light = false,
    required this.radius,
    required this.background,
    required this.surface,
    required this.raised,
    required this.field,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.softAccent,
    required this.red,
    required this.coral,
    required this.green,
    required this.mint,
    required this.blue,
    required this.gold,
    required this.pink,
    required this.danger,
  });

  @override
  final String titleFont;
  @override
  final Color sky;
  @override
  final bool light;
  @override
  final double radius;
  @override
  final Color background, surface, raised, field, border;
  @override
  final Color text, muted, accent, onAccent, softAccent;
  @override
  final Color red, coral, green, mint, blue, gold, pink, danger;

  @override
  double get dateRadius => switch (this) {
    orbit => 16,
    porcelain => 9,
    shchedryk => 15,
    afterglow => 8,
    matcha => 26,
  };

  @override
  bool get outlined => this != orbit && this != matcha;

  @override
  String get headerAsset => 'assets/themes/${name}_header.webp';

  @override
  String get welcomeAsset => 'assets/themes/${name}_welcome.webp';

  @override
  bool get mirrorHeaderInRtl => true;

  @override
  double get dayHeaderEndInset => 0;

  // Resolve previous local preferences without rewriting the journal on launch.
  static AppTheme fromKey(String? key) {
    final name = canonicalThemeKey(key);
    return values.where((theme) => theme.name == name).firstOrNull ?? orbit;
  }
}

/// Display tokens only. Transient palettes never enter the list of saved keys.
@immutable
class AppPalette {
  const AppPalette({
    required this.headerAsset,
    required this.welcomeAsset,
    this.mirrorHeaderInRtl = true,
    this.dayHeaderEndInset = 0,
    required this.dateRadius,
    this.outlined = true,
    this.titleFont = 'Manrope',
    required this.sky,
    this.light = false,
    required this.radius,
    required this.background,
    required this.surface,
    required this.raised,
    required this.field,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.softAccent,
    required this.red,
    required this.coral,
    required this.green,
    required this.mint,
    required this.blue,
    required this.gold,
    required this.pink,
    required this.danger,
  });

  final String headerAsset, welcomeAsset;
  final bool mirrorHeaderInRtl;
  final double dayHeaderEndInset;
  final double dateRadius;
  final bool outlined;
  final String titleFont;
  final Color sky;
  final bool light;
  final double radius;
  final Color background, surface, raised, field, border;
  final Color text, muted, accent, onAccent, softAccent;
  final Color red, coral, green, mint, blue, gold, pink, danger;
}

extension PaletteStyle on AppPalette {
  Widget directionalHeader(
    BuildContext context, {
    AlignmentGeometry alignment = Alignment.center,
    Widget? child,
  }) {
    if (mirrorHeaderInRtl || Directionality.of(context) != TextDirection.rtl) {
      if (child == null) {
        return headerImage(alignment: alignment, matchTextDirection: true);
      }
      return Ink(
        decoration: BoxDecoration(
          image: headerDecoration(
            alignment: alignment,
            matchTextDirection: true,
          ),
        ),
        child: child,
      );
    }

    // Crop the illustrated end without reversing flags. Cards reserve more
    // space for their multi-line captions than the page header does.
    final isCard = child != null;
    final art = ColoredBox(
      color: sky,
      child: FractionallySizedBox(
        widthFactor: isCard ? .43 : .62,
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [sky.withValues(alpha: 0), sky],
              stops: const [.72, 1],
            ),
          ),
          child: headerImage(alignment: Alignment(isCard ? .56 : .95, -.28)),
        ),
      ),
    );
    if (child == null) return art;
    return Stack(
      children: [
        Positioned.fill(child: art),
        Material(type: MaterialType.transparency, child: child),
      ],
    );
  }

  Image headerImage({
    double? height,
    double? width,
    AlignmentGeometry alignment = Alignment.center,
    bool matchTextDirection = false,
  }) => Image.asset(
    headerAsset,
    height: height,
    width: width,
    alignment: alignment,
    matchTextDirection: matchTextDirection,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.high,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => SizedBox(
      height: height,
      width: width,
      child: ColoredBox(color: sky),
    ),
  );

  DecorationImage headerDecoration({
    AlignmentGeometry alignment = Alignment.center,
    bool matchTextDirection = false,
    double opacity = 1,
  }) => DecorationImage(
    image: AssetImage(headerAsset),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.high,
    alignment: alignment,
    opacity: opacity,
    matchTextDirection: matchTextDirection,
    // Keep the underlying themed surface when optional artwork is unavailable.
    onError: (_, _) {},
  );

  Color mood(int value) => switch (value) {
    1 => red,
    2 => coral,
    3 => gold,
    4 => green,
    5 => mint,
    _ => muted,
  };

  TextStyle pageTitle(double size, {double? height}) => TextStyle(
    color: text,
    fontSize: size,
    height: height,
    fontFamily: titleFont,
    fontFamilyFallback: titleFont == 'Georgia'
        ? const ['Lora', 'serif', 'Manrope']
        : null,
    fontWeight: titleFont == 'Manrope' ? FontWeight.w800 : FontWeight.w700,
  );

  BoxDecoration get panelDecoration => BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radius),
    border: outlined ? Border.all(color: border) : null,
    boxShadow: light
        ? [
            BoxShadow(
              color: text.withValues(alpha: .055),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ]
        : null,
  );

  Color get faint => light ? muted : Color.lerp(muted, surface, .19)!;

  ThemeData get material {
    final brightness = light ? Brightness.light : Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: onAccent,
          primaryContainer: softAccent,
          onPrimaryContainer: text,
          secondary: mint,
          onSecondary: onAccent,
          secondaryContainer: softAccent,
          onSecondaryContainer: text,
          tertiary: gold,
          onTertiary: onAccent,
          tertiaryContainer: raised,
          onTertiaryContainer: text,
          surface: surface,
          onSurface: text,
          onSurfaceVariant: muted,
          surfaceContainerLowest: field,
          surfaceContainerLow: surface,
          surfaceContainer: surface,
          surfaceContainerHigh: raised,
          surfaceContainerHighest: raised,
          outline: muted,
          outlineVariant: border,
          error: danger,
          onError: onAccent,
          surfaceTint: Colors.transparent,
        );
    return ThemeData(
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: background,
      colorScheme: scheme,
      dividerColor: border,
      iconTheme: IconThemeData(color: text),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: .27),
        selectionHandleColor: accent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBackgroundColor: surface,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: raised,
        actionTextColor: accent,
        contentTextStyle: TextStyle(color: text, fontFamily: 'Manrope'),
      ),
    );
  }
}

class ThemeScope extends InheritedWidget {
  const ThemeScope({
    super.key,
    required this.selected,
    AppPalette? activePalette,
    this.holidaySchedule,
    required this.onChange,
    this.localThemeEnabled = false,
    this.onLocalThemeChanged,
    required super.child,
  }) : activePalette = activePalette ?? selected;

  final AppTheme selected;
  final AppPalette activePalette;
  final HolidaySchedule? holidaySchedule;
  final ValueChanged<AppTheme> onChange;
  final bool localThemeEnabled;
  final ValueChanged<bool>? onLocalThemeChanged;

  static ThemeScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>();

  static ThemeScope of(BuildContext context) => maybeOf(context)!;

  @override
  bool updateShouldNotify(ThemeScope oldWidget) =>
      oldWidget.selected != selected ||
      oldWidget.activePalette != activePalette ||
      oldWidget.holidaySchedule != holidaySchedule ||
      oldWidget.localThemeEnabled != localThemeEnabled ||
      oldWidget.onLocalThemeChanged != onLocalThemeChanged;
}

extension JournalPalette on BuildContext {
  AppTheme get selectedTheme =>
      ThemeScope.maybeOf(this)?.selected ?? AppTheme.orbit;
  AppPalette get palette =>
      ThemeScope.maybeOf(this)?.activePalette ?? AppTheme.orbit;
}
