import 'dart:async';

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'journal_clock.dart';

class DayClock extends StatefulWidget {
  const DayClock({
    super.key,
    required this.date,
    required this.style,
    this.now = JournalClock.now,
  });

  final String date;
  final TextStyle style;
  final DateTime Function() now;

  @override
  State<DayClock> createState() => _DayClockState();
}

class _DayClockState extends State<DayClock> {
  late final AppLifecycleListener _lifecycle;
  late DateTime _time;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _tick?.cancel(),
      onShow: _refresh,
      onResume: _refresh,
    );
    _readTime();
  }

  void _refresh() => setState(_readTime);

  void _readTime() {
    _tick?.cancel();
    _time = widget.now();
    const minute = Duration.microsecondsPerMinute;
    final left = minute - _time.microsecondsSinceEpoch % minute;
    _tick = Timer(Duration(microseconds: left), _refresh);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time = DateFormat(
      'HH:mm',
      Strings.of(context).localeName,
    ).format(_time);
    return Text('$time · ${widget.date}', style: widget.style);
  }
}
