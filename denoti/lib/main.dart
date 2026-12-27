import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'data/journal_store.dart';
import 'day_page.dart';
import 'l10n/generated/strings.dart';
import 'private_diagnostics.dart';
import 'ui/app_theme.dart';
import 'ui/editor_frame.dart';
import 'ui/holiday_themes.dart';
import 'ui/journal_shell.dart';
import 'ui/keyboard_dismiss.dart';
import 'ui/alarm_screen.dart';
import 'ui/languages.dart';
import 'ui/native_services.dart';
import 'ui/protection.dart' as security;
import 'ui/protection_gate.dart';
import 'ui/timer_commands.dart';
import 'welcome_page.dart';

@pragma('vm:entry-point')
Future<void> timerCommandMain() {
  _initialize();
  return runBackgroundTimer();
}

void _initialize() {
  WidgetsFlutterBinding.ensureInitialized();
  installPrivateDiagnostics();
}

Future<void> main() async {
  _initialize();
  runApp(const _Bootstrap());
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  JournalStore? store;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    open();
  }

  Future<void> open() async {
    if (failed) setState(() => failed = false);
    try {
      final directory = await getApplicationSupportDirectory();
      if (!mounted) return;
      final opened = JournalStore.open(directory);
      setState(() => store = opened);
    } on Object {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    store?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (store != null) return Denoti.launch(store: store!);
    return _Application(
      home: JournalOpening(failed: failed, retry: open),
    );
  }
}

class JournalOpening extends StatelessWidget {
  const JournalOpening({super.key, required this.failed, required this.retry});
  final bool failed;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      body: Center(
        child: failed
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.readError, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: retry, child: Text(s.retry)),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

class _Application extends StatelessWidget {
  const _Application({
    required this.home,
    this.language,
    this.store,
    this.guarded = false,
  });
  final bool guarded;
  final JournalStore? store;
  final Widget home;
  final String? language;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return MaterialApp(
      title: 'Denoti',
      debugShowCheckedModeBanner: false,
      locale: language == null ? null : Locale(language!),
      supportedLocales: Strings.supportedLocales,
      localeListResolutionCallback: (requested, supported) {
        for (final item in requested ?? const <Locale>[]) {
          final candidate = Locale(item.languageCode);
          if (supported.contains(candidate)) return candidate;
        }
        return const Locale('en');
      },
      localizationsDelegates: Strings.localizationsDelegates,
      theme: palette.material,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        Widget page = child!;
        if (guarded) {
          page = ProtectionGate(child: page);
          if (hasAppleServices) page = AlarmHost(store: store, child: page);
        }
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: palette.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          child: _KeyboardViewport(child: page),
        );
      },
      home: home,
    );
  }
}

// Flutter reveals the caret when the keyboard grows. Rotating into
// landscape shrinks the keyboard but can shrink the viewport even more.
class _KeyboardViewport extends StatefulWidget {
  const _KeyboardViewport({required this.child});
  final Widget child;

  @override
  State<_KeyboardViewport> createState() => _KeyboardViewportState();
}

class _KeyboardViewportState extends State<_KeyboardViewport> {
  Size _viewport = Size.zero;
  bool _inline = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_fieldChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_fieldChanged);
    super.dispose();
  }

  void _fieldChanged() {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    // Keep the bar in place during the keyboard's closing animation.
    if (field == null) return;
    final editor = field.context.findAncestorWidgetOfExactType<EditorFrame>();
    final inline =
        editor?.handlesKeyboard == true ||
        field.context.findAncestorWidgetOfExactType<DayPage>() != null;
    if (inline != _inline) setState(() => _inline = inline);
  }

  void _revealCursor(Size viewport, double inset) {
    final previous = _viewport;
    _viewport = viewport;
    if (previous == Size.zero || inset == 0 || previous == viewport) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || viewport != _viewport) return;
      final focus = FocusManager.instance.primaryFocus?.context;
      final field = focus?.findAncestorStateOfType<EditableTextState>();
      if (field == null || !field.widget.focusNode.hasFocus) return;
      final selection = field.widget.controller.selection;
      if (!selection.isValid) return;
      final render = field.renderEditable;
      if (!render.attached || !render.hasSize) return;
      if (render.size.height + 36 <= viewport.height) {
        Scrollable.ensureVisible(field.context, alignment: .5);
      }
      field.bringIntoView(selection.extent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final show = keyboard > 0 && !_inline;
    final visible = media.size.height - keyboard;
    // In landscape keep the full height for the caret and note toolbar.
    final side = show && visible < 280 && media.size.width >= 560;
    final rail = side ? 48.0 : 0.0;
    final bar = show && !side ? 44.0 : 0.0;
    final width = media.size.width - rail;
    _revealCursor(Size(width, visible - bar), keyboard);
    return SnackBarTheme(
      data: Theme.of(context).snackBarTheme.copyWith(
        behavior: _viewport.height < 240
            ? SnackBarBehavior.fixed
            : SnackBarBehavior.floating,
        insetPadding: _viewport.height < 240
            ? null
            : const EdgeInsets.fromLTRB(18, 8, 18, 110),
      ),
      child: ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(end: rail),
              child: MediaQuery(
                data: media.copyWith(
                  size: Size(width, media.size.height),
                  viewInsets: media.viewInsets.copyWith(bottom: keyboard + bar),
                ),
                child: widget.child,
              ),
            ),
            if (show)
              Positioned(
                left: 0,
                right: 0,
                bottom: keyboard,
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: SizedBox(
                      height: 44,
                      child: Material(
                        type: MaterialType.transparency,
                        child: KeyboardDismissButton(showLabel: !side),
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

class Denoti extends StatefulWidget {
  // Development builds also run in release mode on physical devices.
  const Denoti.launch({
    super.key,
    required this.store,
    this.activePalette,
    this.holidays = const HolidayThemes(),
    this.protectionChannel = security.protectionChannel,
  }) : repeatWelcome = const bool.fromEnvironment(
         'DENOTI_REPEAT_WELCOME',
         defaultValue: true,
       );

  const Denoti({
    super.key,
    required this.store,
    this.activePalette,
    this.holidays = const HolidayThemes(),
    this.protectionChannel = security.protectionChannel,
  }) : repeatWelcome = false;
  final bool repeatWelcome;
  final AppPalette? activePalette;
  final HolidayThemes holidays;
  final MethodChannel protectionChannel;
  final JournalStore store;

  @override
  State<Denoti> createState() => _DenotiState();
}

class _DenotiState extends State<Denoti> {
  late final protection = security.ProtectionController(
    widget.store,
    widget.protectionChannel,
  )..start();

  @override
  void dispose() {
    protection.dispose();
    super.dispose();
  }

  late bool started;
  late final bool _repeatWelcome;

  @override
  void initState() {
    super.initState();
    started = widget.store.started;
    _repeatWelcome = started && widget.repeatWelcome;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.store.preferencesRevision,
    builder: (context, _, _) => _buildWithPreferences(),
  );

  Widget _buildWithPreferences() {
    final store = widget.store;
    final language = store.language;
    final local = store.localThemeEnabled;
    final selected = AppTheme.fromKey(store.themeKey);
    final saved = store.holidayPreferences;
    final holidays = HolidayThemes(
      enabled: saved.enabled ?? widget.holidays.enabled,
      region: saved.hasRegion ? saved.region : widget.holidays.region,
      palettes: widget.holidays.palettes,
    );
    final syncPreferences =
        store.hasSyncEnabled &&
        store.syncCategories.contains(SyncCategory.preferences);
    return HolidayThemeBuilder(
      themes: holidays,
      language: language,
      onEnabledChanged: store.setHolidayThemesEnabled,
      onRegionChanged: store.setHolidayCalendarRegion,
      builder: (schedule, preview, child) => ThemeScope(
        selected: selected,
        activePalette:
            widget.activePalette ??
            holidays.palettes[preview ?? schedule?.active],
        holidaySchedule: schedule,
        onChange: (next) => store.setThemeKey(next.name),
        localThemeEnabled: local,
        onLocalThemeChanged: local || syncPreferences
            ? store.setLocalThemeEnabled
            : null,
        child: child,
      ),
      child: security.ProtectionScope(
        notifier: protection,
        child: LanguageScope(
          selected: language,
          onChange: store.setLanguage,
          syncEnabled: syncPreferences,
          child: _Application(
            guarded: true,
            language: language,
            store: started ? widget.store : null,
            home: started
                ? JournalShell(
                    store: widget.store,
                    repeatWelcome: _repeatWelcome,
                  )
                : Builder(
                    builder: (context) => WelcomePage(
                      onStart: () {
                        try {
                          widget.store.markStarted();
                          setState(() => started = true);
                        } on Object {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(Strings.of(context).saveError),
                            ),
                          );
                        }
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
