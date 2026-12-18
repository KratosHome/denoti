import 'dart:async';

import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    // These suites install mock Swift channels even on non-Apple CI hosts.
    debugAppleServicesOverride = true;
    addTearDown(() => debugAppleServicesOverride = null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(protectionChannel, (call) async {
          if (call.method != 'status') throw UnsupportedError(call.method);
          return const {
            'accepted': true,
            'enabled': false,
            'biometric': false,
            'delay': 0,
            'retryAfter': 0,
            'kind': 'none',
          };
        });
  });
  await testMain();
}
