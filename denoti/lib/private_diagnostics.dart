import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

// Error strings, stacks, widget descriptions and lazy diagnostics can each
// contain journal text or credentials. Never format them, even in debug builds.
void installPrivateDiagnostics() {
  FlutterError.onError = _frameworkError;
  FlutterError.presentError = _frameworkError;
  ErrorWidget.builder = (_) => ErrorWidget.withDetails(
    message: kDebugMode ? 'Denoti: widget error' : '',
  );
  PlatformDispatcher.instance.onError = (_, _) {
    if (kDebugMode) debugPrint('Denoti: uncaught application error');
    return true;
  };
}

void _frameworkError(FlutterErrorDetails details) {
  if (kDebugMode && !details.silent) debugPrint('Denoti: framework error');
}
