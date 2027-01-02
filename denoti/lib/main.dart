import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'data/journal_store.dart';
import 'day_page.dart';
import 'l10n/generated/strings.dart';
import 'private_diagnostics.dart';
import 'startup_trace.dart';
import 'ui/app_theme.dart';
import 'ui/editor_frame.dart';
import 'ui/holiday_palettes.dart';
import 'ui/holiday_themes.dart';
import 'ui/journal_loading.dart';
import 'ui/journal_shell.dart';
import 'ui/keyboard_dismiss.dart';
import 'ui/alarm_screen.dart';
import 'ui/languages.dart';
import 'ui/native_services.dart';
import 'ui/protection.dart' as security;
import 'ui/protection_gate.dart';
import 'ui/protection_page.dart' show JournalRestoreHost;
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
  final trace = startupTrace;
  _initialize();
  trace?.attach();
  runApp(const Denoti.bootstrap());
}

class JournalOpenError extends StatelessWidget {
  const JournalOpenError({super.key, required this.retry});
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.readError, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(onPressed: retry, child: Text(s.retry)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Application extends StatelessWidget {
  const _Application({
    required this.home,
    required this.loadingKey,
    required this.material,
    this.language,
    this.store,
    this.guarded = false,
  });
  final bool guarded;
  final JournalStore? store;
  final Widget home;
  final Key loadingKey;
  final ThemeData material;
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
      theme: material,
      themeAnimationDuration: Duration.zero,
      builder: (context, child) {
        Widget page = child!;
        if (guarded) {
          Widget protect(Widget body) =>
              ProtectionGate(loadingKey: loadingKey, child: body);
          page = hasAppleServices
              ? JournalRestoreHost(
                  store: store,
                  builder: (restore) => AlarmHost(
                    store: restore == null ? store : null,
                    child: protect(restore ?? child),
                  ),
                )
              : protect(page);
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
  static const _installedHolidays = HolidayThemes(palettes: holidayPalettes);

  // Development builds also run in release mode on physical devices.
  static const _repeat = bool.fromEnvironment(
    'DENOTI_REPEAT_WELCOME',
    defaultValue: true,
  );

  const Denoti.bootstrap({
    super.key,
    Future<Directory> Function() this.directory =
        getApplicationSupportDirectory,
    this.activePalette,
    this.holidays = _installedHolidays,
    this.protectionChannel = security.protectionChannel,
  }) : store = null,
       repeatWelcome = _repeat;

  const Denoti.launch({
    super.key,
    required JournalStore this.store,
    this.activePalette,
    this.holidays = _installedHolidays,
    this.protectionChannel = security.protectionChannel,
  }) : directory = null,
       repeatWelcome = _repeat;

  const Denoti({
    super.key,
    required JournalStore this.store,
    this.activePalette,
    this.holidays = _installedHolidays,
    this.protectionChannel = security.protectionChannel,
  }) : directory = null,
       repeatWelcome = false;

  final bool repeatWelcome;
  final AppPalette? activePalette;
  final HolidayThemes holidays;
  final MethodChannel protectionChannel;
  final JournalStore? store;
  final Future<Directory> Function()? directory;

  @override
  State<Denoti> createState() => _DenotiState();
}

class _DenotiState extends State<Denoti> {
  // Move the same animation from the initial route to the protection gate.
  final _loadingKey = GlobalKey();
  JournalStore? _store;
  security.StartupStatus? _status;
  security.ProtectionController? _protection;
  AppLifecycleListener? _errorListener;
  bool _failed = false;
  bool _started = false;
  Timer? _startRetry;
  bool _repeatWelcome = false;
  String? _language;
  bool _localTheme = false;
  bool _syncPreferences = false;
  AppTheme _theme = AppTheme.orbit;
  bool _warmWelcome = false;
  bool? _holidaysEnabled;
  String? _region;
  bool _hasRegion = false;
  AppPalette? _materialPalette;
  late ThemeData _material;

  @override
  void initState() {
    super.initState();
    final existing = widget.store;
    if (existing != null) {
      _attach(existing);
    } else {
      _open();
    }
  }

  Future<void> _open() async {
    if (_failed) {
      _errorListener?.dispose();
      _errorListener = null;
      setState(() => _failed = false);
    }
    JournalStore? openedStore;
    try {
      // path_provider does synchronous work before yielding on iOS.
      if (hasAppleServices && defaultTargetPlatform == TargetPlatform.iOS) {
        _status = security.StartupStatus(widget.protectionChannel);
      }
      startupTrace?.mark(StartupEvent.pathStart);
      final directory = await widget.directory!();
      if (!mounted) return;
      startupTrace?.mark(StartupEvent.pathEnd);
      startupTrace?.mark(StartupEvent.dbStart);
      final opened = JournalStore.open(directory);
      openedStore = opened;
      startupTrace?.mark(StartupEvent.dbEnd);
      _attach(opened);
      setState(() {});
    } on Object {
      _status?.dispose();
      _status = null;
      openedStore?.close();
      if (!mounted) return;
      startupTrace?.mark(StartupEvent.startupError);
      setState(() => _failed = true);
      _errorListener = security.watchStartupError(
        () => mounted && _failed && _store == null && _protection == null,
      );
      return;
    }
  }

  void _attach(JournalStore store) {
    _started = store.started;
    _repeatWelcome = _started && widget.repeatWelcome;
    _warmWelcome = widget.store == null && (!_started || _repeatWelcome);
    _readPreferences(store);
    _store = store;
    store.preferencesRevision.addListener(_preferencesChanged);
    _protection = security.ProtectionController(store, widget.protectionChannel)
      ..start(initial: _status);
    _status = null;
  }

  @override
  void dispose() {
    _startRetry?.cancel();
    _errorListener?.dispose();
    _status?.dispose();
    _store?.preferencesRevision.removeListener(_preferencesChanged);
    _protection?.dispose();
    if (widget.store == null) _store?.close();
    super.dispose();
  }

  void _preferencesChanged() {
    setState(() => _readPreferences(_store!));
  }

  void _readPreferences(JournalStore store) {
    _language = store.language;
    final appearance = store.themePreference;
    _localTheme = appearance.local;
    _syncPreferences =
        store.hasSyncEnabled &&
        store.syncCategories.contains(SyncCategory.preferences);
    _theme = AppTheme.baseFromKey(appearance.key);
    final saved = store.holidayPreferences;
    _holidaysEnabled = saved.enabled;
    _region = saved.region;
    _hasRegion = saved.hasRegion;
  }

  void _startJournal(
    BuildContext context,
    JournalStore store, [
    int attempt = 0,
  ]) {
    if (_started || attempt == 0 && _startRetry != null) return;
    try {
      // A background timer may have the write lock. Never block a frame
      // waiting for it or open the journal before the preference is saved.
      store.withoutBusyWait(store.markStarted);
    } on Object catch (error) {
      if (JournalStore.isBusy(error) && attempt < 5) {
        _startRetry = Timer(Duration(milliseconds: 50 << attempt), () {
          if (!mounted) return;
          if (!context.mounted) {
            setState(() => _startRetry = null);
            return;
          }
          _startJournal(context, store, attempt + 1);
        });
        if (attempt == 0) setState(() {});
        return;
      }
      setState(() => _startRetry = null);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).saveError)));
      return;
    }
    setState(() {
      _startRetry = null;
      _started = true;
    });
  }

  Widget _home() {
    final store = _store;
    if (store == null) {
      if (!_failed) return JournalTransition(key: _loadingKey);
      return JournalOpenError(
        retry: () {
          if (_failed) _open();
        },
      );
    }
    if (_started) {
      return JournalShell(store: store, repeatWelcome: _repeatWelcome);
    }
    return Builder(
      builder: (context) => WelcomePage(
        starting: _startRetry != null,
        onStart: () => _startJournal(context, store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    final holidays = HolidayThemes(
      enabled: _holidaysEnabled ?? widget.holidays.enabled,
      region: _hasRegion ? _region : widget.holidays.region,
      birthday: store == null
          ? widget.holidays.birthday
          : store.holidayBirthday,
      palettes: widget.holidays.palettes,
    );
    return HolidayThemeBuilder(
      themes: holidays,
      language: _language,
      onEnabledChanged: store?.setHolidayThemesEnabled ?? (_) {},
      onRegionChanged: store?.setHolidayCalendarRegion ?? (_) {},
      onBirthdayChanged: store?.setHolidayBirthday ?? (_) {},
      builder: (schedule, preview, home) {
        final palette =
            widget.activePalette ??
            holidays.palettes[preview ?? schedule?.active] ??
            _theme;
        if (_warmWelcome) {
          _warmWelcome = false;
          final view = MediaQueryData.fromView(View.of(context));
          unawaited(precacheImage(WelcomePage.artwork(palette, view), context));
        }
        if (_materialPalette != palette) {
          _materialPalette = palette;
          _material = palette.material;
        }
        return ThemeScope(
          selected: _theme,
          activePalette: palette,
          holidaySchedule: schedule,
          onChange: (next) => store!.setThemeKey(next.name),
          localThemeEnabled: _localTheme,
          onLocalThemeChanged: _localTheme || _syncPreferences
              ? store!.setLocalThemeEnabled
              : null,
          child: security.ProtectionScope(
            notifier: _protection,
            child: LanguageScope(
              selected: _language,
              onChange: (value) => store!.setLanguage(value),
              syncEnabled: _syncPreferences,
              child: _Application(
                loadingKey: _loadingKey,
                guarded: _protection != null,
                material: _material,
                language: _language,
                store: _started ? store : null,
                home: home,
              ),
            ),
          ),
        );
      },
      child: _home(),
    );
  }
}
