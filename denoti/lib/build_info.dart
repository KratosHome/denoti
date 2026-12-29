import 'package:flutter/services.dart' show appBuildName, appBuildNumber;
import 'package:flutter/widgets.dart'
    show BuildContext, Directionality, TextDirection;

// Standalone test runners can compile without Flutter's build defines.
const fallbackBuildVersion = '0.1.0+100';
const buildVersion = appBuildName == null || appBuildNumber == null
    ? fallbackBuildVersion
    : '$appBuildName+$appBuildNumber';

// Isolate the version from RTL labels so the build suffix stays after '+'.
String displayBuildVersion(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? '\u2066$buildVersion\u2069'
    : buildVersion;
