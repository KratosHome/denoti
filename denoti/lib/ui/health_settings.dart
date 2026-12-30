part of 'settings_page.dart';

class _HealthSettings extends StatefulWidget {
  const _HealthSettings({
    super.key,
    required this.journals,
    this.fixedType,
    required this.onAreasChanged,
    this.day,
    this.readEntry,
  });

  final HealthJournals? journals;
  final HealthType? fixedType;
  final VoidCallback onAreasChanged;
  final DateTime? day;
  final AreaEntry? Function()? readEntry;

  @override
  State<_HealthSettings> createState() => _HealthSettingsState();
}

enum _HealthStatus {
  checking,
  unavailable,
  checkFailed,
  ready,
  loading,
  cancelled,
  failed,
  preview,
}

class _HealthSettingsState extends State<_HealthSettings> with _Measurements {
  static const _access = HealthAccess();
  final _selected = <HealthType>{};
  final _requested = <HealthType>{};
  @override
  late var _day = widget.day ?? DateUtils.dateOnly(JournalClock.now());
  var _status = _HealthStatus.checking;
  SleepResult? _sleep;
  WorkoutResult? _workouts;
  final _stops = <VoidCallback>[];
  late ProtectionController _protection;
  bool _hidden = false, _resumePreview = false;
  late final AppLifecycleListener _lifecycle;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    if (widget.fixedType case final type?) _selected.add(type);
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() {
        _hidden = true;
        _pause();
      }),
      onResume: () {
        _hidden = false;
        _resumeIfVisible();
      },
    );
    if (widget.journals != null) _check();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _protection = ProtectionScope.of(context);
    if (_protection.blocked) {
      // The system authorization sheet can briefly obscure the app.
      if (_status == _HealthStatus.preview || _stops.isNotEmpty) _pause();
    } else {
      _resumeIfVisible();
    }
  }

  void _pause() {
    if (_status != _HealthStatus.preview && _status != _HealthStatus.loading) {
      return;
    }
    final resume = _status == _HealthStatus.preview;
    _clear();
    _resumePreview = resume;
  }

  void _resumeIfVisible() {
    if (!_resumePreview ||
        _hidden ||
        _protection.blocked ||
        ModalRoute.isCurrentOf(context) != true) {
      return;
    }
    // Restore only a previously opened preview. Never trigger authorization here.
    _resumePreview = false;
    if (_requested.containsAll(_selected)) unawaited(_preview());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _clear();
    super.dispose();
  }

  void _clear() {
    _revision++;
    _resumePreview = false;
    for (final stop in _stops) {
      stop();
    }
    _stops.clear();
    _sleep = null;
    _workouts = null;
    _status = _HealthStatus.ready;
  }

  Future<void> _check() async {
    if (_status != _HealthStatus.checking) {
      setState(() => _status = _HealthStatus.checking);
    }
    final available = await _read(_access.isAvailable());
    if (!mounted) return;
    setState(
      () => _status = switch (available) {
        true => _HealthStatus.ready,
        false => _HealthStatus.unavailable,
        null => _HealthStatus.checkFailed,
      },
    );
  }

  Future<T?> _read<T>(Future<T> query) async {
    try {
      return await query.timeout(const Duration(seconds: 15));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<void> _preview() async {
    if (widget.journals == null ||
        _selected.isEmpty ||
        _status == _HealthStatus.loading) {
      return;
    }
    setState(() {
      _clear();
      _status = _HealthStatus.loading;
    });
    final revision = _revision;
    bool current() => mounted && revision == _revision;
    final pending = _selected.difference(_requested);
    if (pending.isNotEmpty) {
      try {
        await _access.requestAccess(pending);
      } on PlatformException catch (error) {
        if (current()) {
          setState(
            () => _status = switch (error.code) {
              'cancelled' => _HealthStatus.cancelled,
              'unavailable' => _HealthStatus.unavailable,
              _ => _HealthStatus.failed,
            },
          );
        }
        return;
      } on MissingPluginException {
        if (current()) setState(() => _status = _HealthStatus.unavailable);
        return;
      }
      if (!mounted || revision != _revision) return;
      if (ModalRoute.of(context)?.isCurrent != true) {
        setState(_clear);
        return;
      }
      // The prompt finished. HealthKit does not disclose read permission.
      _requested.addAll(pending);
    }
    if (_hidden || _protection.blocked) {
      setState(() {
        _clear();
        _resumePreview = true;
      });
      return;
    }
    // Keep the other category usable if one HealthKit query fails.
    final waiting = {..._selected};
    void watch<T>(HealthType type, Stream<T> stream, void Function(T?) assign) {
      void received(T? value) {
        if (!current()) return;
        setState(() {
          assign(value);
          waiting.remove(type);
          if (waiting.isEmpty) _status = _HealthStatus.preview;
        });
      }

      _stops.add(
        listenHealth<T>(
          stream,
          onData: received,
          onFailure: () => received(null),
        ),
      );
    }

    if (_selected.contains(HealthType.workouts)) {
      watch(
        HealthType.workouts,
        _access.watchWorkouts(_day),
        (value) => _workouts = value,
      );
    }
    if (_selected.contains(HealthType.sleep)) {
      watch(
        HealthType.sleep,
        _access.watchSleep(_day),
        (value) => _sleep = value,
      );
    }
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(JournalClock.now());
    final s = Strings.of(context);
    final day = await showDatePicker(
      context: context,
      currentDate: today,
      initialDate: _day.isAfter(today) ? today : _day,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: s.planDate,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (mounted && day != null && day != _day) {
      setState(() {
        _day = day;
        _clear();
      });
    }
  }

  Future<void> _forget(HealthType type, {required bool dayOnly}) async {
    final journals = widget.journals;
    if (journals == null) return;
    final sleep = type == HealthType.sleep;
    final journal = sleep ? journals.sleep : journals.workouts;
    final s = Strings.of(context);
    final day = _day;
    final (label, messageBody) = switch ((sleep, dayOnly)) {
      (true, true) => (s.healthClearSleepDay, s.healthClearSleepDayHint),
      (true, false) => (s.healthClearSleep, s.healthClearSleepHint),
      (false, true) => (s.healthClearDay, s.healthClearDayHint),
      (false, false) => (s.healthClear, s.healthClearHint),
    };
    final revision = _revision;
    final clear = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(label),
        content: Text(
          dayOnly
              ? '${DateFormat.yMMMd(s.localeName).format(day)}\n\n$messageBody'
              : messageBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('health-clear-confirm'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (!mounted || revision != _revision || clear != true) return;
    setState(() {
      _clear();
      _status = _HealthStatus.checking;
    });
    var message = s.done;
    try {
      if (dayOnly) {
        await journal.clearDay(day);
      } else {
        await journal.clear();
      }
    } on Object {
      message = s.saveError;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
      await _check();
    }
  }

  Widget _choice(HealthType type, String label, IconData icon, Color color) =>
      CheckboxListTile.adaptive(
        key: ValueKey('health-${type.name}'),
        value: _selected.contains(type),
        activeColor: context.palette.accent,
        checkColor: context.palette.onAccent,
        title: Text(label, style: _rowTitle(context)),
        secondary: _rowIcon(icon, color),
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
        minTileHeight: 62,
        onChanged: _status == _HealthStatus.loading
            ? null
            : (value) => setState(() {
                if (value == true) {
                  _selected.add(type);
                } else {
                  _selected.remove(type);
                }
                _clear();
              }),
      );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final loading = _status == _HealthStatus.loading;
    final hint = TextStyle(fontSize: 14, height: 1.45, color: p.muted);
    final showResult = _status == _HealthStatus.preview;
    final sleep = _sleep;
    final workouts = _workouts;
    final sleepSelected = _selected.contains(HealthType.sleep);
    final workoutsSelected = _selected.contains(HealthType.workouts);
    final empty =
        sleepSelected && (sleep?.sessions.isEmpty ?? true) ||
        workoutsSelected && (workouts?.sourceNames.isEmpty ?? true);
    final unavailable = _status == _HealthStatus.unavailable;
    final canClear = !loading && _status != _HealthStatus.checking;
    final fixedDay = widget.day != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.text,
        leading: IconButton(
          tooltip: s.back,
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
        title: Text(s.healthTitle),
        actions: [
          if (widget.journals != null)
            if (_selected.length == 1)
              IconButton(
                key: ValueKey(fixedDay ? 'health-clear-day' : 'health-clear'),
                tooltip: sleepSelected
                    ? (fixedDay ? s.healthClearSleepDay : s.healthClearSleep)
                    : (fixedDay ? s.healthClearDay : s.healthClear),
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: canClear
                    ? () => _forget(_selected.single, dayOnly: fixedDay)
                    : null,
              )
            else
              PopupMenuButton<HealthType>(
                enabled: canClear,
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: '${s.healthClearSleep} · ${s.healthClear}',
                onSelected: (type) => _forget(type, dayOnly: false),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: HealthType.sleep,
                    child: Text(s.healthClearSleep),
                  ),
                  PopupMenuItem(
                    value: HealthType.workouts,
                    child: Text(s.healthClear),
                  ),
                ],
              ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Text(
                    sleepSelected && !workoutsSelected
                        ? s.healthSleepHint
                        : workoutsSelected && !sleepSelected
                        ? s.healthWorkoutHint
                        : s.healthHint,
                    style: hint,
                  ),
                  if (widget.journals == null)
                    Text(s.protectLocked, style: _rowTitle(context))
                  else if (_status == _HealthStatus.checking)
                    const Center(child: CircularProgressIndicator.adaptive())
                  else if (unavailable ||
                      _status == _HealthStatus.checkFailed) ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        unavailable ? s.healthUnavailable : s.healthError,
                        style: _rowTitle(context),
                      ),
                    ),
                    Text(s.healthHelp, style: hint),
                    OutlinedButton(onPressed: _check, child: Text(s.retry)),
                  ] else ...[
                    if (widget.day != null)
                      Text(
                        '${sleepSelected ? s.sleep : s.healthWorkouts} · ${DateFormat.yMMMd(s.localeName).format(_day)}',
                        style: _rowTitle(context),
                      )
                    else ...[
                      JournalCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _choice(
                              HealthType.sleep,
                              s.sleep,
                              Icons.bedtime_outlined,
                              p.blue,
                            ),
                            Divider(
                              height: 1,
                              indent: 70,
                              endIndent: 16,
                              color: p.border,
                            ),
                            _choice(
                              HealthType.workouts,
                              s.healthWorkouts,
                              Icons.directions_run_rounded,
                              p.mint,
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        key: const ValueKey('health-date'),
                        onPressed: loading ? null : _pickDate,
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 19,
                        ),
                        label: Text(
                          DateFormat.yMMMd(s.localeName).format(_day),
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ],
                    if (sleepSelected) Text(s.healthSleepWindow, style: hint),
                    FilledButton(
                      key: const ValueKey('health-read'),
                      onPressed: loading || _selected.isEmpty ? null : _preview,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                      ),
                      child: loading
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator.adaptive(),
                            )
                          : Text(
                              _selected.isNotEmpty &&
                                      _requested.containsAll(_selected)
                                  ? s.healthPreview
                                  : s.healthRead,
                              textAlign: TextAlign.center,
                            ),
                    ),
                    if (_status == _HealthStatus.cancelled ||
                        _status == _HealthStatus.failed)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _status == _HealthStatus.cancelled
                              ? s.healthCancelled
                              : s.healthError,
                          style: hint.copyWith(color: p.text),
                        ),
                      ),
                    if (!fixedDay) _HealthSetup(hint: hint),
                    if (showResult && sleepSelected)
                      _results(s.sleep, sleep == null, [
                        if (sleep != null && sleep.sessions.isNotEmpty)
                          _SleepReview(
                            key: ValueKey(_revision),
                            day: _day,
                            result: sleep,
                            journal: widget.journals?.sleep,
                            readEntry: widget.readEntry,
                            onAreasChanged: widget.onAreasChanged,
                          ),
                      ]),
                    if (showResult && workoutsSelected)
                      _results(s.healthWorkouts, workouts == null, [
                        if (workouts != null && workouts.sourceNames.isNotEmpty)
                          _WorkoutReview(
                            key: ValueKey(_revision),
                            day: _day,
                            result: workouts,
                            journal: widget.journals?.workouts,
                            readEntry: widget.readEntry,
                            onAreasChanged: widget.onAreasChanged,
                          ),
                      ]),
                    if ((showResult && empty) ||
                        _status == _HealthStatus.failed)
                      Text(s.healthHelp, style: hint),
                    if (widget.journals != null &&
                        widget.day == null &&
                        (showResult || _status == _HealthStatus.failed))
                      for (final type in _selected)
                        TextButton(
                          key: ValueKey(
                            type == HealthType.sleep
                                ? 'health-clear-sleep-day'
                                : 'health-clear-day',
                          ),
                          onPressed: () => _forget(type, dayOnly: true),
                          child: Text(
                            type == HealthType.sleep
                                ? s.healthClearSleepDay
                                : s.healthClearDay,
                            textAlign: TextAlign.center,
                          ),
                        ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _results(String title, bool failed, List<Widget> rows) {
    final s = Strings.of(context);
    return Semantics(
      liveRegion: true,
      child: JournalCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: _rowTitle(context)),
            ),
            if (rows.isEmpty)
              Text(
                failed ? s.healthError : s.healthEmpty,
                style: TextStyle(color: context.palette.muted),
              ),
            ...rows,
          ],
        ),
      ),
    );
  }
}

mixin _Measurements<T extends StatefulWidget> on State<T> {
  DateTime get _day;

  String _sleepLabel(SleepKind kind) {
    final s = Strings.of(context);
    return kind == SleepKind.night ? s.healthNight : s.healthNap;
  }

  Widget _sleepMeasurement(
    SleepResult result,
    SleepSession item, {
    bool showDuration = true,
    bool showStages = true,
  }) {
    final summary = _measurement(
      result.sourceNames[item.source]!,
      showDuration ? item.duration : null,
      item.start,
      item.end,
    );
    final stages = item.stageDurations;
    if (!showStages ||
        !stages.keys.any((stage) => stage != SleepStage.asleepUnspecified)) {
      return summary;
    }
    final s = Strings.of(context);
    final labels = {
      SleepStage.asleepCore: s.healthSleepCore,
      SleepStage.asleepDeep: s.healthSleepDeep,
      SleepStage.asleepREM: s.healthSleepREM,
      SleepStage.asleepUnspecified: s.healthSleepUnspecified,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        summary,
        Text(s.healthSleepStages, style: _rowTitle(context)),
        for (final entry in labels.entries)
          if (stages[entry.key] case final duration?)
            Text(
              '${entry.value} · ${_duration(duration)}',
              style: TextStyle(color: context.palette.muted, height: 1.4),
            ),
      ],
    );
  }

  String _duration(Duration duration) {
    final s = Strings.of(context);
    final format = NumberFormat.decimalPattern(s.localeName).format;
    final minutes = duration.inMinutes.remainder(60);
    return [
      if (duration.inHours > 0) '${format(duration.inHours)} ${s.hours}',
      if (minutes > 0) '${format(minutes)} ${s.minutes}',
      if (duration.inMinutes == 0) '<${format(1)} ${s.minutes}',
    ].join(' ');
  }

  String _workoutTitle(WorkoutResult result, ImportedWorkout item) {
    final s = Strings.of(context);
    final kind = switch (item.kind) {
      WorkoutKind.walking => s.walk,
      WorkoutKind.running => s.healthRunning,
      WorkoutKind.cycling => s.healthCycling,
      WorkoutKind.swimming => s.healthSwimming,
      WorkoutKind.strength => s.healthStrength,
      WorkoutKind.hiking => s.healthHiking,
      WorkoutKind.yoga => s.healthYoga,
      WorkoutKind.hiit => s.healthHiit,
      WorkoutKind.elliptical => s.healthElliptical,
      WorkoutKind.rowing => s.healthRowing,
      WorkoutKind.pilates => s.healthPilates,
      WorkoutKind.other => s.healthOtherWorkout,
    };
    return '$kind · ${result.sourceNames[item.source]!}';
  }

  Widget _workout(
    WorkoutResult result,
    ImportedWorkout item, {
    bool showDistance = true,
  }) => _measurement(
    _workoutTitle(result, item),
    item.activeDuration,
    item.start,
    item.end,
    showDistance ? item.distanceMeters : null,
  );

  Widget _measurement(
    String title,
    Duration? duration,
    DateTime start,
    DateTime end, [
    double? distance,
  ]) {
    final s = Strings.of(context);
    final time = DateFormat.jm(s.localeName);
    final from = start.toLocal(), to = end.toLocal();
    String stamp(DateTime t) => DateUtils.isSameDay(t, _day)
        ? time.format(t)
        : DateFormat.MMMd(s.localeName).add_jm().format(t);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: context.palette.muted, height: 1.4),
          ),
          Text(
            [
              '${stamp(from)} – ${stamp(to)}',
              if (duration != null) _duration(duration),
              if (distance != null)
                '${NumberFormat('0.##', s.localeName).format(distance / 1000)} ${s.healthKm}',
            ].join(' · '),
            style: TextStyle(
              color: context.palette.text,
              fontWeight: FontWeight.w600,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
