import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/journal_store.dart';
import 'app_time_access.dart';
import 'desktop_usage.dart';
import 'usage_limit.dart';

UsageSource? get currentUsageSource => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => UsageSource.iPhone,
  TargetPlatform.android => UsageSource.android,
  TargetPlatform.macOS => UsageSource.mac,
  TargetPlatform.windows => UsageSource.windows,
  TargetPlatform.linux => UsageSource.linux,
  _ => null,
};

typedef LocalUsage = ({bool enabled, Map<int, int> days});

// Deliberately ignore per-task allocations, names, limits and notification
// thresholds. They are not additional foreground time.
Future<LocalUsage> readUsageDays(
  UsageSource source,
  DateTime from,
  DateTime to, {
  DesktopUsage? desktop,
}) async {
  if (source.manual) throw UnsupportedError('Native report only');
  final android = source == UsageSource.android;
  final report = desktop != null
      ? await desktop.report(from, to)
      : await AppTimeAccess.channel
            .invokeMapMethod<String, dynamic>(
              android ? 'androidUsage' : 'macUsage',
              {
                'from': from.millisecondsSinceEpoch,
                'to': to.millisecondsSinceEpoch,
                if (android) 'refresh': true,
              },
            )
            .timeout(Duration(seconds: android ? 12 : 3));
  if (report == null ||
      report['failed'] == true ||
      report['status'] == 'unavailable' ||
      report['status'] == 'wayland') {
    throw const FormatException('Unavailable report');
  }
  final enabled = report['enabled'] as bool;
  final result = <int, int>{};
  final start = usageDayNumber(from), end = usageDayNumber(to);
  if (enabled || !android) {
    for (final row in report['apps'] as List) {
      if (row case {'days': Map days}) {
        for (final entry in days.entries) {
          final key = int.tryParse(entry.key.toString());
          final ms = entry.value;
          if (key != null && key >= start && key < end && ms is int && ms > 0) {
            result[key] = (result[key] ?? 0) + ms;
          }
        }
      }
    }
  }
  return (enabled: enabled, days: result);
}

// Follows the unlocked journal, not the lifetime of the Apps tab. Never
// request authorization here. The OS tracker must already be running.
final class ScreenTimePublisher {
  JournalSync? _sync;
  DesktopUsage? _desktop;
  Timer? _timer;
  String? _consent;
  int _generation = 0;

  void attach(JournalSync? sync, DesktopUsage? desktop) {
    if (currentUsageSource?.manual != false || identical(_sync, sync)) return;
    _sync?.revision.removeListener(_changed);
    _sync = sync;
    _desktop = desktop;
    _sync?.revision.addListener(_changed);
    _schedule();
  }

  void _changed() {
    if (_consent != _sync?.screenConsent) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final generation = ++_generation;
    final source = currentUsageSource;
    final sync = _sync;
    final consent = _consent = sync?.screenConsent;
    if (sync == null || consent == null || source == null || source.manual) {
      return;
    }
    Future<void> refresh() async {
      if (_generation != generation || sync.screenConsent != consent) return;
      try {
        final date = DateTime.now();
        // Revisit yesterday across midnight or a suspension. Backfill missed
        // days on resume, never days before opt-in.
        final last =
            sync.localScreenSummary?.days.keys.lastOrNull ??
            sync.screenStartDay!;
        final start = DateTime(last ~/ 10000, last ~/ 100 % 100, last % 100);
        final earliest = DateTime(date.year, date.month, date.day - 30);
        final yesterday = DateTime(date.year, date.month, date.day - 1);
        final from = start.isBefore(earliest)
            ? earliest
            : start.isAfter(yesterday)
            ? yesterday
            : start;
        final report = await readUsageDays(
          source,
          from,
          DateTime(date.year, date.month, date.day + 1),
          desktop: _desktop,
        );
        if (_generation != generation || sync.screenConsent != consent) return;
        if (report.enabled) {
          sync.updateTrackedTime(source, report.days, consent: consent);
        } else if (source == UsageSource.android) {
          sync.clearTrackedTime(consent);
        }
      } on Object {
        // A failed read cannot replace a previously measured day with zero.
      } finally {
        if (_generation == generation && sync.screenConsent == consent) {
          _timer = Timer(const Duration(minutes: 5), refresh);
        }
      }
    }

    unawaited(refresh());
  }

  void dispose() => attach(null, null);
}
