import 'package:flutter/services.dart' show appBuildName, appBuildNumber;

// Standalone test runners can compile without Flutter's build defines.
const fallbackBuildVersion = '0.1.0+45';
const buildVersion = appBuildName == null || appBuildNumber == null
    ? fallbackBuildVersion
    : '$appBuildName+$appBuildNumber';
