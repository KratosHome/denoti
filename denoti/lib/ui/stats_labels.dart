import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';

String statsLabel(Strings s, StatsMetric metric) => switch (metric) {
  StatsMetric.tasks => s.tasks,
  StatsMetric.timer => s.workTimer,
  StatsMetric.mood => s.mood,
  StatsMetric.goals => s.statsShortGoals,
  StatsMetric.focus => s.statsShortFocus,
  StatsMetric.meetings => s.statsShortMeetings,
  StatsMetric.distance => s.areaDistance,
  StatsMetric.activity => s.sport,
  StatsMetric.walks => s.statsWalks,
  StatsMetric.sleep => s.sleep,
  StatsMetric.entries => s.entries,
  StatsMetric.notes => s.notes,
  StatsMetric.counter => s.emojiCounter,
  StatsMetric.fields => s.statsFieldSummary,
};
