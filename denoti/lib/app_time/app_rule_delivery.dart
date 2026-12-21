import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_time_access.dart';
import 'desktop_usage.dart';
import 'usage_limit.dart';

const screenTimeLimitsChannel = OptionalMethodChannel(
  'app.denoti.journal/app-time-limits',
);

Future<bool> writeUsageLink(
  String id, {
  DesktopUsage? desktop,
  String? areaId,
  int? planId,
}) async {
  if (desktop != null) {
    return desktop.setLink(id, areaId: areaId, planId: planId);
  }
  final android = defaultTargetPlatform == TargetPlatform.android;
  return await AppTimeAccess.channel
          .invokeMethod<bool>(
            android ? 'androidSetUsageLink' : 'macSetUsageLink',
            {'bundleID': id, 'areaID': ?areaId, 'planID': ?planId},
          )
          .timeout(
            Duration(seconds: android ? 12 : 3),
            onTimeout: () => false,
          ) ==
      true;
}

Future<bool> writeUsageLimit(
  Strings s,
  Map<String, Object> settings, {
  DesktopUsage? desktop,
  bool ios = false,
}) async {
  if (desktop != null) return desktop.setLimit(settings);
  final lead = settings['notifyBefore'];
  final android = defaultTargetPlatform == TargetPlatform.android;
  final channel = ios ? screenTimeLimitsChannel : AppTimeAccess.channel;
  return await channel
          .invokeMethod<bool>(
            ios
                ? 'setUsageLimit'
                : android
                ? 'androidSetUsageLimit'
                : 'macSetUsageLimit',
            {
              ...settings,
              if (lead is int) ...{
                'alertTitle': s.appLimit,
                'reachedText': s.appLimitReached,
                if (lead > 0) 'warningText': s.appLimitWarning(lead),
              },
            },
          )
          .timeout(
            Duration(seconds: ios || android ? 15 : 3),
            onTimeout: () => false,
          ) ==
      true;
}

Map<String, Object> portableSettings(Map<String, Object> settings) => {
  for (final key in const [
    'period',
    'minutes',
    'enabled',
    'notifyBefore',
    'start',
    'end',
  ])
    key: ?settings[key],
};

bool isLongGoal(Map<String, Object> settings) =>
    settings['period'] == 'month' ||
    settings['period'] == 'custom' &&
        limitDays(
              UsageLimit.decode([
                {...settings, 'id': 'goal'},
              ])['goal']!.custom!,
            ) >
            7;

/// Apply only rules the user previously associated with a local application.
/// Permission changes, conflicts and locally protected apps wait for review.
Future<bool> applyAppRules(
  JournalSync sync,
  Strings strings, {
  DesktopUsage? desktop,
  required bool Function() active,
}) async {
  final ios = defaultTargetPlatform == TargetPlatform.iOS;
  var changed = false;
  Map<String, UsageLimit>? limits;
  for (final app in sync.boundAppIds) {
    if (!active() || !sync.enabled) break;
    final rule = sync.boundAppRule(app);
    if (rule == null ||
        rule.conflicted ||
        rule.unavailableLink ||
        !sync.appRulePending(app)) {
      continue;
    }
    bool current() =>
        active() &&
        sync.enabled &&
        sync.boundAppRule(app)?.version == rule.version;
    try {
      final settings = {'id': app, ...rule.settings};
      if (ios) {
        limits ??= UsageLimit.decode(
          await screenTimeLimitsChannel
              .invokeListMethod<Object?>('usageLimits')
              .timeout(const Duration(seconds: 3)),
        );
        final local = limits[app];
        if (local == null || local.restrictAccess || !current()) continue;
        if (isLongGoal(settings)) settings.remove('notifyBefore');
      }
      if (settings['notifyBefore'] != null &&
          settings['enabled'] == true &&
          !sync.appRuleAlertsAllowed(app)) {
        continue;
      }
      if (!await writeUsageLimit(
            strings,
            settings,
            desktop: desktop,
            ios: ios,
          ) ||
          !current()) {
        continue;
      }
      if (!ios &&
          !await writeUsageLink(
            app,
            desktop: desktop,
            areaId: rule.areaId,
            planId: rule.planId,
          )) {
        continue;
      }
      if (!current()) continue;
      sync.bindAppRule(
        app,
        rule,
        alertsAllowed: sync.appRuleAlertsAllowed(app),
      );
      changed = true;
    } on PlatformException {
      // Retain the previous applied revision and retry on the next resume.
    } on TimeoutException {
      continue;
    }
  }
  return changed;
}
