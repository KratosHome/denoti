import 'package:flutter/services.dart';

enum AppTimeAccess {
  unavailable,
  notDetermined,
  approved,
  denied,
  failed;

  static const channel = OptionalMethodChannel('app.denoti.journal/app-time');

  static Future<AppTimeAccess> status() =>
      _read('screenTimeStatus')
          .timeout(const Duration(seconds: 3), onTimeout: () => unavailable);
  static Future<AppTimeAccess> request() => _read('requestScreenTime');

  static Future<AppTimeAccess> _read(String method) async {
    try {
      final result = await channel.invokeMethod<Object?>(method);
      return values.firstWhere(
        (value) => value.name == result,
        orElse: () => unavailable,
      );
    } on PlatformException {
      return failed;
    }
  }
}
