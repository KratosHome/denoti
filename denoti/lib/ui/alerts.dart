import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../data/notification_schedule.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'native_services.dart';

const alertsChannel = MethodChannel('app.denoti.journal/alerts');
const builtInSounds = ['dew', 'orbit', 'chime', 'tide'];

Future<void>? _installation;
bool _installed = false;
Future<void> installSounds() =>
    _installed ? Future.value() : (_installation ??= _install());

Future<void> _install() async {
  try {
    final sounds = <String, Uint8List>{};
    for (final name in builtInSounds) {
      final data = await rootBundle.load('assets/alerts/$name.wav');
      sounds[name] = Uint8List.sublistView(data);
    }
    if (await alertsChannel.invokeMethod<bool>('installSounds', sounds) !=
        true) {
      throw StateError('Sound installation failed');
    }
    _installed = true;
  } finally {
    _installation = null;
  }
}

typedef AlertState = ({String status, bool needed});
typedef TaskAlertReceipt = ({String status, DateTime? scheduled});
final _sessions = Expando<AlertSession>();
AlertSession alertsFor(JournalStore store) =>
    _sessions[store] ??= AlertSession(store);

/// Queue writes and permission prompts so an old snapshot can never replace
/// a newer edit, even if the app resumes during the permission dialog.
class AlertSession {
  AlertSession(this.store);
  final JournalStore store;
  int limit = 60;
  bool timerNotifications = true;
  Future<void>? timerSettingsReady;
  final state = ValueNotifier<AlertState>((status: 'unset', needed: false));
  Future<void> _queue = Future.value();
  Future<void> get idle => _queue;
  Future<TaskAlertReceipt>? _queuedRefresh;
  String? _journalBody, _goalBody, _timerBody;
  final journalCutoff = ValueNotifier<DateTime?>(null);

  /// Match the saved occurrences, not the date an advance alert fires.
  Future<TaskAlertReceipt> syncTask(
    int planId, {
    required bool ask,
    DateTime? onlyDay,
    DateTime? fromDay,
  }) {
    final first = fromDay == null ? null : DateUtils.dateOnly(fromDay);
    return _sync(
      ask: ask,
      matches: (alert) {
        final item = alert.plan;
        return item != null &&
            item.id == planId &&
            (onlyDay == null || DateUtils.isSameDay(item.date, onlyDay)) &&
            (first == null || !item.date.isBefore(first));
      },
    );
  }

  Future<TaskAlertReceipt> syncWorkTimer(
    WorkTarget target, {
    required bool ask,
  }) => _sync(ask: ask, matches: (alert) => alert.timerTarget == target);

  Future<void> refresh({
    bool ask = false,
    String? journalBody,
    String? goalBody,
    String? timerBody,
    bool dayChanged = false,
  }) {
    // Edits from other screens also replace the entire planner queue.
    if (journalBody != null) _journalBody = journalBody;
    if (goalBody != null) _goalBody = goalBody;
    if (timerBody != null) _timerBody = timerBody;
    return _sync(ask: ask, dayChanged: dayChanged);
  }

  Future<TaskAlertReceipt> _sync({
    required bool ask,
    bool dayChanged = false,
    bool Function(PlannedAlert)? matches,
  }) {
    if (!hasAppleServices) {
      return Future.value((status: 'unset', scheduled: null));
    }
    // Incoming batches can outpace the native queue. Share a refresh only
    // until it starts reading the store, never across a prompt or receipt.
    final passive = !ask && !dayChanged && matches == null;
    if (passive && _queuedRefresh != null) return _queuedRefresh!;
    late final Future<TaskAlertReceipt> result;
    result = _queue.then<TaskAlertReceipt>((_) async {
      var needed = state.value.needed;
      String status;
      DateTime? scheduled;
      try {
        // Fallback alarms can resize the planner queue while iOS returns
        // timer settings. The pending read already includes that change.
        try {
          if (timerSettingsReady != null) await timerSettingsReady;
        } finally {
          if (identical(_queuedRefresh, result)) _queuedRefresh = null;
        }
        final now = DateTime.now();
        if (dayChanged) {
          final rule = store.journalReminder;
          if ((!rule.enabled || !rule.skipSaved) &&
              !store.weeklyGoals(now).any((g) => g.rule.weekdays != 0)) {
            return (status: state.value.status, scheduled: null);
          }
        }
        late final strings = lookupStrings(Locale(store.language ?? 'en'));
        final upcoming = plannedAlerts(
          store,
          now,
          limit: limit,
          journalBody: _journalBody ?? strings.journalPromptBody,
          goalBody: _goalBody ?? strings.goalAlertBody,
          timerBody: timerNotifications
              ? _timerBody ?? strings.timerEndedBody
              : null,
        );
        needed = upcoming.isNotEmpty;
        // With no journal slots in a full queue, a later time is a preview only.
        journalCutoff.value =
            needed &&
                upcoming.length == limit &&
                !upcoming.any((item) => item.isJournal)
            ? upcoming.last.date
            : null;
        final alerts = upcoming.map((a) => a.toMap()).toList();
        if (upcoming.any((alert) => builtInSounds.contains(alert.sound))) {
          try {
            await installSounds();
          } on Object {
            // Still reconcile cancellations and unaffected alerts. The next
            // refresh retries installation using the saved local melody.
            for (final alert in alerts) {
              if (builtInSounds.contains(alert['sound'])) {
                alert['sound'] = 'system';
              }
            }
          }
        }
        status =
            await alertsChannel.invokeMethod<String>('sync', {
              'requestPermission': ask,
              'alerts': alerts,
            }) ??
            'error';
        if (status == 'ok' && matches != null) {
          // Apple drops expired triggers while the permission prompt is open.
          final confirmed = DateTime.now();
          for (final alert in upcoming) {
            if (matches(alert) && alert.date.isAfter(confirmed)) {
              scheduled = alert.date;
              break;
            }
          }
        }
      } on MissingPluginException {
        status = needed || ask || state.value.needed ? 'error' : 'unset';
      } on Object {
        status = 'error';
      }
      // Even an empty replacement can fail, leaving a stale alert scheduled.
      state.value = (status: status, needed: needed || status == 'error');
      return (status: status, scheduled: scheduled);
    });
    _queuedRefresh = passive ? result : null;
    _queue = result.then<void>((_) {});
    return result;
  }
}

Future<void> syncAlerts(
  BuildContext context,
  JournalStore store, {
  bool ask = false,
}) async {
  final session = alertsFor(store);
  await session.refresh(ask: ask);
  if (!context.mounted) return;
  final status = session.state.value.status;
  if (status != 'error' && (!ask || status == 'ok')) return;
  final s = Strings.of(context);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(status == 'error' ? s.alertFailed : s.alertDenied),
      ),
    );
}

// Asking for permission alone must not change the planner's pending queue.
Future<String> requestAlertPermission() async {
  try {
    return await alertsChannel.invokeMethod<String>('requestPermission') ??
        'error';
  } on PlatformException {
    return 'error';
  } on MissingPluginException {
    return 'error';
  }
}

Future<bool> openAlertSettings() async {
  try {
    return await alertsChannel.invokeMethod<bool>('settings') == true;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

Future<void> enableAlerts(BuildContext context, JournalStore store) async {
  if (alertsFor(store).state.value.status != 'denied') {
    await syncAlerts(context, store, ask: true);
    return;
  }
  if (await openAlertSettings()) return;
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).alertDenied)));
  }
}

class AlertsWarning extends StatelessWidget {
  const AlertsWarning({super.key, required this.store});
  final JournalStore store;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return ValueListenableBuilder<AlertState>(
      valueListenable: alertsFor(store).state,
      builder: (context, value, _) {
        if (!value.needed || value.status == 'ok') {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Material(
            color: context.palette.gold.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(14),
            child: ListTile(
              key: const ValueKey('plans-notifications-warning'),
              leading: Icon(
                Icons.notifications_off_outlined,
                color: context.palette.gold,
              ),
              title: Text(switch (value.status) {
                'error' => s.alertFailed,
                'denied' => s.alertDenied,
                _ => s.enableAlerts,
              }, style: TextStyle(color: context.palette.text, fontSize: 13)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => value.status == 'error'
                  ? syncAlerts(context, store)
                  : enableAlerts(context, store),
            ),
          ),
        );
      },
    );
  }
}
