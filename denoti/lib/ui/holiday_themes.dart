import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/holiday_calendar.dart';
import '../data/holiday_catalog.dart';
import '../data/preference_values.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';

extension HolidayLabel on Holiday {
  String label(Strings s) => switch (this) {
    Holiday.newYear => '${s.themeShchedryk} · ${s.holidayNewYear}',
    Holiday.christmas => s.holidayChristmas,
    Holiday.easter => s.holidayEaster,
    Holiday.valentinesDay => s.holidayValentinesDay,
    Holiday.halloween => s.holidayHalloween,
    Holiday.polandConstitution => s.holidayPolandConstitution,
    Holiday.vyshyvanka => s.holidayVyshyvanka,
    Holiday.ukraineConstitution => s.holidayUkraineConstitution,
    Holiday.ukraineIndependence => s.holidayUkraineIndependence,
    Holiday.saintNicholas => s.holidaySaintNicholas,
    Holiday.springFestival => s.holidaySpringFestival,
    Holiday.seollal => s.holidaySeollal,
    Holiday.tet => s.holidayTet,
    Holiday.songkran => s.holidaySongkran,
    Holiday.eidAlFitr => s.holidayEidAlFitr,
    Holiday.eidAlAdha => s.holidayEidAlAdha,
    Holiday.diwali => s.holidayDiwali,
    Holiday.holi => s.holidayHoli,
    Holiday.thanksgiving => s.holidayThanksgiving,
    Holiday.canadaDay => s.holidayCanadaDay,
    Holiday.usIndependence => s.holidayUsIndependence,
    Holiday.quebecNationalDay => s.holidayQuebecNationalDay,
    Holiday.bastilleDay => s.holidayBastilleDay,
    Holiday.kingsDay => s.holidayKingsDay,
    Holiday.belgiumNationalDay => s.holidayBelgiumNationalDay,
    Holiday.germanUnity => s.holidayGermanUnity,
    Holiday.polandIndependence => s.holidayPolandIndependence,
    Holiday.italyRepublic => s.holidayItalyRepublic,
    Holiday.ferragosto => s.holidayFerragosto,
    Holiday.threeKings => s.holidayThreeKings,
    Holiday.spainNationalDay => s.holidaySpainNationalDay,
    Holiday.portugalFreedom => s.holidayPortugalFreedom,
    Holiday.portugalDay => s.holidayPortugalDay,
    Holiday.brazilCarnival => s.holidayBrazilCarnival,
    Holiday.brazilIndependence => s.holidayBrazilIndependence,
    Holiday.mexicoIndependence => s.holidayMexicoIndependence,
    Holiday.dayOfTheDead => s.holidayDayOfTheDead,
    Holiday.lanternFestival => s.holidayLanternFestival,
    Holiday.dragonBoat => s.holidayDragonBoat,
    Holiday.midAutumn => s.holidayMidAutumn,
    Holiday.chuseok => s.holidayChuseok,
    Holiday.greeneryDay => s.holidayGreeneryDay,
    Holiday.childrensDay => s.holidayChildrensDay,
    Holiday.marineDay => s.holidayMarineDay,
    Holiday.mountainDay => s.holidayMountainDay,
    Holiday.hangulDay => s.holidayHangulDay,
    Holiday.tetTrungThu => s.holidayTetTrungThu,
    Holiday.vietnamIndependence => s.holidayVietnamIndependence,
    Holiday.loyKrathong => s.holidayLoyKrathong,
    Holiday.indiaRepublic => s.holidayIndiaRepublic,
    Holiday.indiaIndependence => s.holidayIndiaIndependence,
    Holiday.durgaPuja => s.holidayDurgaPuja,
    Holiday.bengaliNewYear => s.holidayBengaliNewYear,
    Holiday.nyepi => s.holidayNyepi,
    Holiday.waisak => s.holidayWaisak,
    Holiday.indonesiaIndependence => s.holidayIndonesiaIndependence,
    Holiday.bangladeshIndependence => s.holidayBangladeshIndependence,
    Holiday.uaeUnion => s.holidayUaeUnion,
    Holiday.shamElNessim => s.holidayShamElNessim,
    Holiday.turkeyChildren => s.holidayTurkeyChildren,
    Holiday.turkeyRepublic => s.holidayTurkeyRepublic,
    Holiday.saintDavid => s.holidaySaintDavid,
    Holiday.saintGeorge => s.holidaySaintGeorge,
    Holiday.womensDay => s.holidayWomensDay,
    Holiday.labourDay => s.holidayLabourDay,
    Holiday.saintPatrick => s.holidaySaintPatrick,
    Holiday.aprilFools => s.holidayAprilFools,
    Holiday.internationalCatDay => s.holidayInternationalCatDay,
    Holiday.internationalDogDay => s.holidayInternationalDogDay,
    Holiday.worldTourismDay => s.holidayWorldTourismDay,
    Holiday.internationalCoffeeDay => s.holidayInternationalCoffeeDay,
    Holiday.worldSmileDay => s.holidayWorldSmileDay,
    Holiday.internationalMusicDay => s.holidayInternationalMusicDay,
    Holiday.worldAnimalDay => s.holidayWorldAnimalDay,
    Holiday.worldKindnessDay => s.holidayWorldKindnessDay,
    Holiday.internationalMensDay => s.holidayInternationalMensDay,
    Holiday.internationalHappinessDay => s.holidayInternationalHappinessDay,
    Holiday.worldHealthDay => s.holidayWorldHealthDay,
    Holiday.earthDay => s.holidayEarthDay,
    Holiday.worldBookDay => s.holidayWorldBookDay,
    Holiday.mothersDay => s.holidayMothersDay,
    Holiday.internationalFamilyDay => s.holidayInternationalFamilyDay,
    Holiday.worldOceansDay => s.holidayWorldOceansDay,
    Holiday.fathersDay => s.holidayFathersDay,
    Holiday.internationalYogaDay => s.holidayInternationalYogaDay,
    Holiday.internationalFriendshipDay => s.holidayInternationalFriendshipDay,
    Holiday.internationalPeaceDay => s.holidayInternationalPeaceDay,
    Holiday.worldMentalHealthDay => s.holidayWorldMentalHealthDay,
    Holiday.worldChildrensDay => s.holidayWorldChildrensDay,
    Holiday.worldMeditationDay => s.holidayWorldMeditationDay,
    Holiday.ukraineUnity => s.holidayUkraineUnity,
    Holiday.ukraineTrinity => s.holidayUkraineTrinity,
    Holiday.ivanKupala => s.holidayIvanKupala,
    Holiday.ukraineStatehood => s.holidayUkraineStatehood,
    Holiday.ukraineFlag => s.holidayUkraineFlag,
    Holiday.ukraineDefenders => s.holidayUkraineDefenders,
    Holiday.ukraineArmedForces => s.holidayUkraineArmedForces,
    Holiday.birthday => s.holidayBirthday,
  };
}

/// Only completed themes are registered. No placeholder can mask a real holiday.
@immutable
class HolidayThemes {
  const HolidayThemes({
    this.enabled = false,
    this.region,
    this.birthday,
    this.palettes = const {},
  });

  final bool enabled;
  final String? region;
  final HolidayBirthday? birthday;
  final Map<Holiday, AppPalette> palettes;

  bool matches(HolidayThemes other) =>
      enabled == other.enabled &&
      region == other.region &&
      birthday == other.birthday &&
      palettes == other.palettes;

  String? resolveRegion(String? automatic) =>
      holidayRegion(selected: region, systemRegion: automatic, language: '');
}

/// The journal and its modal routes share one local preview. It is never
/// serialized with saved preferences or recomputed from a day entry.
class HolidayControls extends InheritedWidget {
  const HolidayControls({
    super.key,
    required this.themes,
    required this.automaticRegion,
    required this.preview,
    required this.onPreview,
    required this.onEnabledChanged,
    required this.onRegionChanged,
    required this.onBirthdayChanged,
    required super.child,
  });

  final HolidayThemes themes;
  final String? automaticRegion;
  final Holiday? preview;
  final ValueChanged<Holiday?> onPreview;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<String?> onRegionChanged;
  final ValueChanged<HolidayBirthday?> onBirthdayChanged;

  String? get region => themes.resolveRegion(automaticRegion);

  static HolidayControls? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HolidayControls>();

  @override
  bool updateShouldNotify(HolidayControls oldWidget) =>
      !oldWidget.themes.matches(themes) ||
      oldWidget.automaticRegion != automaticRegion ||
      oldWidget.preview != preview ||
      oldWidget.onEnabledChanged != onEnabledChanged ||
      oldWidget.onRegionChanged != onRegionChanged ||
      oldWidget.onBirthdayChanged != onBirthdayChanged;
}

/// Lives above the navigator, including onboarding and the lock screen.
class HolidayThemeBuilder extends StatefulWidget {
  const HolidayThemeBuilder({
    super.key,
    required this.themes,
    required this.language,
    required this.onEnabledChanged,
    required this.onRegionChanged,
    required this.onBirthdayChanged,
    required this.builder,
    required this.child,
  });

  final HolidayThemes themes;
  final String? language;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<String?> onRegionChanged;
  final ValueChanged<HolidayBirthday?> onBirthdayChanged;
  final Widget Function(
    HolidaySchedule? schedule,
    Holiday? preview,
    Widget child,
  )
  builder;
  final Widget child;

  @override
  State<HolidayThemeBuilder> createState() => _HolidayThemeBuilderState();
}

class _HolidayThemeBuilderState extends State<HolidayThemeBuilder>
    with WidgetsBindingObserver {
  static const _channel = MethodChannel('app.denoti.journal/calendar');
  HolidaySchedule? _schedule;
  Holiday? _preview;
  String? _automaticRegion;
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
    if (!widget.themes.palettes.containsKey(_preview) ||
        oldWidget.onEnabledChanged != widget.onEnabledChanged) {
      _preview = null;
    }
    if (!oldWidget.themes.matches(widget.themes) ||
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
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    _automaticRegion = holidayRegion(
      systemRegion: locale.countryCode,
      language: widget.language ?? locale.languageCode,
    );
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
    return HolidayCalendar(
      available: themes.palettes.keys.toSet(),
      region: themes.resolveRegion(_automaticRegion),
      birthday: themes.birthday,
    ).resolve(now);
  }

  void _refresh() {
    final previousRegion = _automaticRegion;
    final next = _read();
    if (next != _schedule || previousRegion != _automaticRegion) {
      setState(() => _schedule = next);
    }
  }

  @override
  Widget build(BuildContext context) => HolidayControls(
    themes: widget.themes,
    automaticRegion: _automaticRegion,
    preview: _preview,
    onPreview: _setPreview,
    onEnabledChanged: widget.onEnabledChanged,
    onRegionChanged: widget.onRegionChanged,
    onBirthdayChanged: widget.onBirthdayChanged,
    child: widget.builder(_schedule, _preview, widget.child),
  );

  void _setPreview(Holiday? value) {
    if (value != null && !widget.themes.palettes.containsKey(value)) return;
    setState(() => _preview = value);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _channel.setMethodCallHandler(null);
    _timer?.cancel();
    super.dispose();
  }
}
