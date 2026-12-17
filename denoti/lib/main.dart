import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'data/journal_store.dart';
import 'l10n/generated/strings.dart';
import 'ui/journal_shell.dart';
import 'ui/alarm_screen.dart';
import 'ui/languages.dart';
import 'ui/protection.dart' as security;
import 'ui/protection_gate.dart';
import 'welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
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
    if (store != null) return Denoti(store: store!);
    return _Application(
      home: Builder(
        builder: (context) {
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
                          FilledButton(onPressed: open, child: Text(s.retry)),
                        ],
                      ),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        },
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
      theme: ThemeData(
        fontFamily: 'Manrope',
        scaffoldBackgroundColor: const Color(0xFF0C1020),
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color(0xFFC2B0FF),
        ),
        snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          insetPadding: EdgeInsets.fromLTRB(18, 8, 18, 110),
        ),
      ),
      builder: (context, child) => guarded
          ? AlarmHost(
              store: store,
              child: ProtectionGate(child: child!),
            )
          : child!,
      home: home,
    );
  }
}

class Denoti extends StatefulWidget {
  const Denoti({
    super.key,
    required this.store,
    this.protectionChannel = security.protectionChannel,
  });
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

  late String? language = widget.store.language;
  late bool started = widget.store.started;

  void _changeLanguage(String? value) {
    widget.store.setLanguage(value);
    setState(() => language = value);
  }

  @override
  Widget build(BuildContext context) {
    return security.ProtectionScope(
      notifier: protection,
      child: LanguageScope(
        selected: language,
        onChange: _changeLanguage,
        child: _Application(
          guarded: true,
          language: language,
          store: started ? widget.store : null,
          home: started
              ? JournalShell(store: widget.store)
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
    );
  }
}
