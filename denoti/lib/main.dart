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
  // Development builds also run in release mode on physical devices.
  static const _repeat = bool.fromEnvironment(
    'DENOTI_REPEAT_WELCOME',
    defaultValue: true,
  );

  const Denoti.bootstrap({
    super.key,
    Future<Directory> Function() this.directory =
        getApplicationSupportDirectory,
    this.protectionChannel = security.protectionChannel,
  }) : store = null,
       repeatWelcome = _repeat;

  const Denoti.launch({
    super.key,
    required JournalStore this.store,
    this.protectionChannel = security.protectionChannel,
  }) : directory = null,
       repeatWelcome = _repeat;

  const Denoti({
    super.key,
    required JournalStore this.store,
    this.protectionChannel = security.protectionChannel,
  }) : directory = null,
       repeatWelcome = false;

  final bool repeatWelcome;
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
  bool _repeatWelcome = false;
  String? _language;
  bool _localTheme = false;
  bool _syncPreferences = false;
  AppTheme _theme = AppTheme.orbit;
  ThemeData? _material;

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
    if (!_started || _repeatWelcome) {
      // Welcome and the lock screen share this bundled image and cache key.
      unawaited(precacheImage(AssetImage(_theme.cover), context));
    }
  }

  void _attach(JournalStore store) {
    _started = store.started;
    _repeatWelcome = _started && widget.repeatWelcome;
    _readPreferences(store);
    _store = store;
    store.preferencesRevision.addListener(_preferencesChanged);
    _protection = security.ProtectionController(store, widget.protectionChannel)
      ..start(initial: _status);
    _status = null;
  }

  @override
  void dispose() {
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
    final next = AppTheme.fromKey(appearance.key);
    if (_theme != next) {
      _theme = next;
      _material = null;
    }
  }

  Widget _home() {
    final store = _store;
    if (store == null) {
      if (!_failed) return JournalTransition(key: _loadingKey);
      return Builder(
        builder: (context) {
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
                    FilledButton(
                      onPressed: () {
                        if (_failed) _open();
                      },
                      child: Text(s.retry),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
    if (_started) {
      return JournalShell(store: store, repeatWelcome: _repeatWelcome);
    }
    return Builder(
      builder: (context) => WelcomePage(
        onStart: () {
          try {
            store.markStarted();
            setState(() => _started = true);
          } on Object {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(Strings.of(context).saveError)),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      selected: _theme,
      onChange: (next) => _store!.setThemeKey(next.name),
      localThemeEnabled: _localTheme,
      onLocalThemeChanged: _localTheme || _syncPreferences
          ? _store!.setLocalThemeEnabled
          : null,
      child: security.ProtectionScope(
        notifier: _protection,
        child: LanguageScope(
          selected: _language,
          onChange: (value) => _store!.setLanguage(value),
          syncEnabled: _syncPreferences,
          child: _Application(
            loadingKey: _loadingKey,
            guarded: _protection != null,
            material: _material ??= _theme.material,
            language: _language,
            store: _started ? _store : null,
            home: _home(),
          ),
        ),
      ),
    );
  }
}
