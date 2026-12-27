import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/holiday_calendar.dart';
import '../data/holiday_catalog.dart';
import 'app_theme.dart';
import 'journal_clock.dart';

/// Only completed themes are registered. No placeholder can mask a real holiday.
@immutable
class HolidayThemes {
  const HolidayThemes({
    this.enabled = false,
    this.region,
    this.palettes = const {},
  });

  final bool enabled;
  final String? region;
  final Map<Holiday, AppPalette> palettes;
}

/// Lives above the navigator, including onboarding and the lock screen.
class HolidayThemeBuilder extends StatefulWidget {
  const HolidayThemeBuilder({
    super.key,
    required this.themes,
    required this.language,
    required this.builder,
    required this.child,
  });

  final HolidayThemes themes;
  final String? language;
  final Widget Function(HolidaySchedule? schedule, Widget child) builder;
  final Widget child;

  @override
  State<HolidayThemeBuilder> createState() => _HolidayThemeBuilderState();
}

class _HolidayThemeBuilderState extends State<HolidayThemeBuilder>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('app.denoti.journal/calendar');
  HolidaySchedule? _schedule;
  Timer? _timer;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed' && mounted) _refresh();
    });
    _schedule = _read();
  }

  @override
  void didUpdateWidget(HolidayThemeBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themes != widget.themes ||
        oldWidget.language != widget.language) {
      _schedule = _read();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _refresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _hidden =
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
    if (_hidden) {
      _timer?.cancel();
    } else {
      _refresh();
    }
  }

  HolidaySchedule? _read() {
    _timer?.cancel();
    final themes = widget.themes;
    if (!themes.enabled || themes.palettes.isEmpty) return null;

    final now = JournalClock.now();
    if (!_hidden) {
      final midnight = DateTime(now.year, now.month, now.day + 1);
      var delay = midnight.difference(now);
      // Other desktop runners have no wall-clock change notification.
      if ((Platform.isWindows || Platform.isLinux) &&
          delay > const Duration(minutes: 1)) {
        delay = const Duration(minutes: 1);
      }
      _timer = Timer(delay, _refresh);
    }
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final region = holidayRegion(
      selected: themes.region,
      systemRegion: locale.countryCode,
      language: widget.language ?? locale.languageCode,
    );
    return HolidayCalendar(
      available: themes.palettes.keys.toSet(),
      region: region,
    ).resolve(now);
  }

  void _refresh() {
    final next = _read();
    if (next != _schedule) setState(() => _schedule = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(_schedule, widget.child);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _channel.setMethodCallHandler(null);
    _timer?.cancel();
    super.dispose();
  }
}
