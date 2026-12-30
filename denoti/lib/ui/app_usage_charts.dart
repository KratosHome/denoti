part of 'device_app_usage.dart';

class _ShareRing extends CustomPainter {
  _ShareRing(this.shares, this.colors);

  final List<double> shares;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 17.0;
    final bounds = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    var start = -math.pi / 2;
    for (final (i, share) in shares.indexed) {
      final sweep = 2 * math.pi * share;
      final gap = shares.length == 1 ? 0.0 : math.min(.026, sweep * .12);
      paint.color = colors[i % colors.length];
      canvas.drawArc(bounds, start + gap / 2, sweep - gap, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_ShareRing old) =>
      !listEquals(old.shares, shares) || !listEquals(old.colors, colors);
}

class UsageDailyBars extends StatelessWidget {
  const UsageDailyBars({
    super.key,
    required this.days,
    required this.color,
    this.selected,
    this.onSelect,
    this.phoneDays,
  });

  final Map<DateTime, int> days;
  final Map<DateTime, int>? phoneDays;
  final Color color;
  final DateTime? selected;
  final ValueChanged<DateTime>? onSelect;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final month = days.length > 7;
    final max = days.values.reduce(math.max);
    final date = DateFormat.yMMMEd(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final number = NumberFormat.decimalPattern(s.localeName);
    final text = TextStyle(
      fontSize: 12,
      color: p.muted,
      fontWeight: FontWeight.w600,
    );
    final height = onSelect == null ? 68.0 : 112.0;

    Widget column(DateTime day, int milliseconds) {
      final active = selected == day;
      final hasData = milliseconds > 0;
      final clickable = hasData && onSelect != null;
      final phone = phoneDays?[day] ?? 0;
      final label = !hasData
          ? s.appTimeEmpty
          : phoneDays == null
          ? _elapsed(milliseconds)
          : [
              _elapsed(milliseconds),
              if (phone > 0) '${s.usagePhone} · ${_elapsed(phone)}',
              if (milliseconds > phone)
                '${s.usageComputer} · ${_elapsed(milliseconds - phone)}',
            ].join('\n');
      final tint = selected == null || active
          ? color
          : color.withValues(alpha: .38);
      return Expanded(
        child: Tooltip(
          message: '${date.format(day)} · $label',
          triggerMode: onSelect == null ? TooltipTriggerMode.tap : null,
          child: Semantics(
            selected: active,
            button: clickable,
            child: InkWell(
              key: onSelect == null
                  ? null
                  : ValueKey('app-time-bar-${_dayKey(day)}'),
              onTap: clickable ? () => onSelect!(day) : null,
              borderRadius: BorderRadius.circular(6),
              child: ExcludeSemantics(
                child: Column(
                  children: [
                    SizedBox(
                      height: height,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: month ? .72 : .54,
                          child: Container(
                            height: hasData
                                ? math.max(3.0, height * milliseconds / max)
                                : 2,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: hasData ? tint : p.border,
                              borderRadius: BorderRadius.circular(
                                month ? 3 : 6,
                              ),
                            ),
                            child: phone > 0
                                ? Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      widthFactor: 1,
                                      heightFactor: phone / milliseconds,
                                      child: ColoredBox(color: p.mint),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    if (!month) ...[
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          weekday.format(day),
                          style: text.copyWith(color: active ? color : p.muted),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(_elapsed(max), textDirection: TextDirection.ltr, style: text),
            const SizedBox(width: 8),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Positioned(
              top: height / 2,
              left: 0,
              right: 0,
              child: const Divider(height: 1),
            ),
            Row(
              children: [
                for (final day in days.entries) column(day.key, day.value),
              ],
            ),
          ],
        ),
        if (month) ...[
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (int tick = 0; tick <= 4; tick++)
                Text(
                  number.format(1 + ((days.length - 1) * tick / 4).round()),
                  style: text,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
