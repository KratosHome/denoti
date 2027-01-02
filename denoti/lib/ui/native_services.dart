import 'dart:io';

import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/services.dart' show EventChannel;

// The Swift channels are registered by the Apple runners. The themed
// platform (and the platform emulated by widget tests) can differ from the OS.
bool get hasAppleServices =>
    (kDebugMode ? debugAppleServicesOverride : null) ??
    (Platform.isIOS || Platform.isMacOS);

@visibleForTesting
bool? debugAppleServicesOverride;

final networkAvailability = const EventChannel('app.denoti.journal/network')
    .receiveBroadcastStream()
    .where((value) => value is bool)
    .cast<bool>();
