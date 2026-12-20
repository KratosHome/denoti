import 'package:material_ui/material_ui.dart';

/// The enum name is also the stable key in the local appearance preference.
enum AppTheme {
  moon(
    radius: 20,
    background: Color(0xff0c1020),
    surface: Color(0xff181d32),
    raised: Color(0xff242b45),
    field: Color(0xff14192d),
    border: Color(0xff303854),
    text: Color(0xfff6f6ff),
    muted: Color(0xffbdc4dd),
    accent: Color(0xffc2b0ff),
    onAccent: Color(0xff211a3f),
    softAccent: Color(0xff383258),
    mint: Color(0xff76ddc1),
    blue: Color(0xff93bfff),
    gold: Color(0xfff8cd86),
    pink: Color(0xffffa1c2),
    danger: Color(0xffff9bb0),
  ),
  aurora(
    radius: 24,
    background: Color(0xff061c21),
    surface: Color(0xff0d2b30),
    raised: Color(0xff183d42),
    field: Color(0xff0b242a),
    border: Color(0xff21464d),
    text: Color(0xffe8fffa),
    muted: Color(0xffa6ced1),
    accent: Color(0xff72f1cb),
    onAccent: Color(0xff042a28),
    softAccent: Color(0xff135043),
    mint: Color(0xff72f1cb),
    blue: Color(0xff8bdfef),
    gold: Color(0xffffdb93),
    pink: Color(0xfff8adcb),
    danger: Color(0xffffa294),
  ),
  ember(
    radius: 10,
    background: Color(0xff161515),
    surface: Color(0xff211f1e),
    raised: Color(0xff302d2b),
    field: Color(0xff1d1917),
    border: Color(0xff3b3532),
    text: Color(0xfffff7ee),
    muted: Color(0xffc9bfba),
    accent: Color(0xffff9b5f),
    onAccent: Color(0xff321506),
    softAccent: Color(0xff51311f),
    mint: Color(0xffadd9ab),
    blue: Color(0xffffc598),
    gold: Color(0xffffd184),
    pink: Color(0xffffaca8),
    danger: Color(0xffff998d),
  ),
  coast(
    radius: 19,
    light: true,
    background: Color(0xffedf5fd),
    surface: Color(0xffffffff),
    raised: Color(0xffeaf3ff),
    field: Color(0xfff5f9ff),
    border: Color(0xffd2e2f2),
    text: Color(0xff122c4c),
    muted: Color(0xff536d86),
    accent: Color(0xff145dbd),
    onAccent: Color(0xffffffff),
    softAccent: Color(0xffdcebff),
    mint: Color(0xff076953),
    blue: Color(0xff225ba9),
    gold: Color(0xff855000),
    pink: Color(0xffa32f66),
    danger: Color(0xffac273f),
  ),
  sakura(
    radius: 28,
    light: true,
    background: Color(0xfffff2f3),
    surface: Color(0xfffffffd),
    raised: Color(0xfffbe8ed),
    field: Color(0xfffff9fa),
    border: Color(0xfff3dde2),
    text: Color(0xff462532),
    muted: Color(0xff815b67),
    accent: Color(0xffa92f57),
    onAccent: Color(0xffffffff),
    softAccent: Color(0xfffadde6),
    mint: Color(0xff19644e),
    blue: Color(0xff794383),
    gold: Color(0xff88520e),
    pink: Color(0xffa92f57),
    danger: Color(0xffb51c36),
  ),
  carpathians(
    radius: 12,
    light: true,
    background: Color(0xfff5f2e5),
    surface: Color(0xfffffdf4),
    raised: Color(0xffedeedc),
    field: Color(0xfffaf9ee),
    border: Color(0xffdedbc5),
    text: Color(0xff1e342b),
    muted: Color(0xff59664f),
    accent: Color(0xff29583f),
    onAccent: Color(0xfffffff2),
    softAccent: Color(0xffddead5),
    mint: Color(0xff206147),
    blue: Color(0xff356749),
    gold: Color(0xff79500b),
    pink: Color(0xff96365a),
    danger: Color(0xffa22d2a),
  ),
  newYear(
    radius: 21,
    background: Color(0xff071528),
    surface: Color(0xff102540),
    raised: Color(0xff1c3755),
    field: Color(0xff0c1f35),
    border: Color(0xff2c4864),
    text: Color(0xfffff9ed),
    muted: Color(0xffc6daed),
    accent: Color(0xffffda8a),
    onAccent: Color(0xff33200f),
    softAccent: Color(0xff423c33),
    mint: Color(0xff8beacb),
    blue: Color(0xffaee2fb),
    gold: Color(0xffffda8a),
    pink: Color(0xffffacbc),
    danger: Color(0xffffab95),
  );

  const AppTheme({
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
    required this.mint,
    required this.blue,
    required this.gold,
    required this.pink,
    required this.danger,
  });

  final bool light;
  final double radius;
  final Color background, surface, raised, field, border;
  final Color text, muted, accent, onAccent, softAccent;
  final Color mint, blue, gold, pink, danger;

  Color get faint => Color.lerp(muted, surface, light ? .08 : .19)!;
  String get image => 'assets/themes/$name.jpg';
  String get cover => this == moon ? 'assets/landscape.png' : image;

  static AppTheme fromKey(String? key) =>
      values.where((theme) => theme.name == key).firstOrNull ?? moon;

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
      dialogTheme: DialogThemeData(backgroundColor: surface),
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
    required this.onChange,
    required super.child,
  });

  final AppTheme selected;
  final ValueChanged<AppTheme> onChange;

  static ThemeScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ThemeScope>()!;

  @override
  bool updateShouldNotify(ThemeScope oldWidget) =>
      oldWidget.selected != selected;
}

extension JournalPalette on BuildContext {
  AppTheme get palette =>
      dependOnInheritedWidgetOfExactType<ThemeScope>()?.selected ??
      AppTheme.moon;
}
