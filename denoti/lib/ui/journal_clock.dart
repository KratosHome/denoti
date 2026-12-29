import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;

/// One local clock for date labels, pickers and previews across all routes.
abstract final class JournalClock {
  @visibleForTesting
  static DateTime? debugNow;

  static DateTime now() => (kDebugMode ? debugNow : null) ?? DateTime.now();
}
