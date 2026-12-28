import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import '../sync/journal_channel.dart';
import 'account_page.dart';
import 'app_theme.dart';
import 'storage_page.dart' show StorageDevice;

typedef _Summary = ({String title, String? hint, IconData icon, Color color});

class _Status {
  _Status(AccountSession session)
    : configured = session.client != null,
      needsUnlock = session.trust?.needsUnlock == true,
      connected = session.connected,
      restoring = session.restoring,
      needsUpdate =
          session.trust?.peers.any((peer) => !peer.accountSync) == true,
      channel = session.syncChannel,
      issue = session.restoreIssue {
    final active = channel;
    if (active == null) return;
    issue = active.status.value.issue;
    if (!active.sync.enabled || issue == DeliveryIssue.session) return;
    try {
      queuedDelivery = active.sync.queuedDelivery;
      if (!needsUnlock) decisions = active.sync.conflicts.length;
      stats = active.sync.deliveryStats;
    } on Object {
      // A failed local read must never look like an empty queue.
      issue = DeliveryIssue.local;
    }
  }

  final bool configured, connected, restoring, needsUnlock, needsUpdate;
  final JournalChannel? channel;
  DeliveryIssue? issue;
  SyncDeliveryStats? stats;
  bool queuedDelivery = false;
  int decisions = 0;
  DeliveryStatus? get status => channel?.status.value;

  _Summary describe(Strings s, AppPalette p) {
    _Summary line(String title, IconData icon, Color color, [String? hint]) =>
        (title: title, hint: hint, icon: icon, color: color);
    if (!configured) {
      return line(
        s.authLocal,
        Icons.devices_rounded,
        p.accent,
        s.syncServerMissing,
      );
    }
    if (needsUnlock) {
      return line(
        s.trustUnlock,
        Icons.lock_outline_rounded,
        p.gold,
        s.trustUnlockHint,
      );
    }
    if (restoring && channel == null) {
      return line(s.syncWaiting, Icons.sync_rounded, p.accent);
    }
    if (issue == DeliveryIssue.session) {
      return line(
        s.authLocal,
        Icons.lock_outline_rounded,
        p.gold,
        s.authSessionEnded,
      );
    }
    if (status?.paused == true) {
      return line(s.paused, Icons.pause_circle_outline_rounded, p.gold);
    }
    if (status?.retrying == true) {
      return line(s.syncSending, Icons.sync_rounded, p.accent);
    }
    if (issue case final problem?) {
      final hint = switch (problem) {
        DeliveryIssue.connection => s.syncConnectionError,
        DeliveryIssue.storage => s.trustVaultError,
        DeliveryIssue.trust => s.trustError,
        DeliveryIssue.local => s.syncLocalError,
        DeliveryIssue.session => s.authSessionEnded,
      };
      return line(s.syncFailed, Icons.error_outline_rounded, p.danger, hint);
    }
    if (stats == null) {
      if (!connected) {
        return line(
          s.authLocal,
          Icons.devices_rounded,
          p.accent,
          s.authLocalInfo,
        );
      }
      if (channel == null) {
        return line(s.syncWaiting, Icons.devices_rounded, p.gold, s.trustStart);
      }
      return line(s.settingsOff, Icons.sync_disabled_rounded, p.muted);
    }
    if (!status!.hasPeers) {
      return line(
        s.syncNeedsPeer,
        Icons.devices_rounded,
        p.gold,
        needsUpdate ? s.syncUpdateDevice : s.syncAwaitingPair,
      );
    }
    if (stats!.recovering) {
      return line(
        s.syncRecovering,
        Icons.update_rounded,
        p.gold,
        s.syncReconcileHint,
      );
    }
    if (channel!.delivery.value == DeliveryState.sending) {
      return line(s.syncSending, Icons.sync_rounded, p.accent);
    }
    if (stats!.queued > 0) {
      return line(s.syncWaitingDelivery, Icons.cloud_done_outlined, p.blue);
    }
    if (channel!.delivery.value == DeliveryState.online) {
      return line(
        s.syncOnline,
        Icons.check_circle_outline_rounded,
        p.mint,
        stats!.pending == 0 ? s.syncNoPackets : null,
      );
    }
    return line(
      s.syncWaiting,
      Icons.schedule_rounded,
      p.muted,
      stats!.pending == 0 ? s.syncNoPackets : null,
    );
  }
}

// Listen only while settings are visible. A renewal can replace the channel
// without changing whether the account is signed in.
class _WatchStatus extends StatelessWidget {
  const _WatchStatus(this.session, this.builder);
  final AccountSession session;
  final Widget Function(_Status) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session.syncChanges,
    builder: (_, _) {
      final channel = session.syncChannel;
      if (channel == null) return builder(_Status(session));
      return ListenableBuilder(
        listenable: Listenable.merge([
          channel.status,
          channel.delivery,
          channel.sync.revision,
        ]),
        builder: (_, _) => builder(_Status(session)),
      );
    },
  );
}

class SyncStatusLabel extends StatelessWidget {
  const SyncStatusLabel({super.key, required this.session});
  final AccountSession session;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    return _WatchStatus(session, (state) {
      final summary = state.describe(s, palette);
      final count = state.stats?.pending ?? 0;
      if (state.issue == DeliveryIssue.session && !state.restoring) {
        return Text(s.authSessionEnded, style: TextStyle(color: palette.gold));
      }
      final number = NumberFormat.decimalPattern(s.localeName);
      final text = [
        if (state.decisions > 0)
          '${s.syncNeedsChoice} · ${number.format(state.decisions)}',
        summary.title,
        if (count > 0) '${s.syncQueue} · ${number.format(count)}',
      ].join(' · ');
      return Text(
        text,
        style: TextStyle(
          color: state.decisions == 0 ? summary.color : palette.gold,
        ),
      );
    });
  }
}

class SyncStatusPage extends StatelessWidget {
  const SyncStatusPage({
    super.key,
    required this.session,
    required this.store,
    required this.onAreasChanged,
  });
  final AccountSession session;
  final JournalStore store;
  final VoidCallback onAreasChanged;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        foregroundColor: p.text,
        leading: IconButton(
          tooltip: s.close,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(s.settingsSync),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _WatchStatus(
              session,
              (state) => _body(context, s, p, state),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Strings s, AppPalette p, _Status state) {
    final summary = state.describe(s, p);
    final status = state.status;
    final issue = state.issue;
    final active = state.channel?.sync.enabled == true;
    final retryable =
        state.configured &&
        !state.needsUnlock &&
        issue != DeliveryIssue.session &&
        (active || issue != null);
    final busy =
        state.restoring ||
        status?.busy == true ||
        status?.retrying == true ||
        status?.paused == true;
    final body = TextStyle(color: p.muted, fontSize: 15, height: 1.45);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(p.radius),
              border: Border.all(color: p.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Semantics(
                    liveRegion: true,
                    header: true,
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: summary.color.withValues(alpha: .12),
                          child: Icon(summary.icon, color: summary.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            summary.title,
                            style: TextStyle(
                              color: p.text,
                              fontSize: 18,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (summary.hint case final hint?) Text(hint, style: body),
                  if (issue != null &&
                      !state.needsUnlock &&
                      active &&
                      status?.paused == false &&
                      status?.retrying == false &&
                      issue != DeliveryIssue.session)
                    Text(s.syncRetrying, style: body),
                  if (!state.configured || state.stats != null) ...[
                    Divider(height: 8, color: p.border),
                    ..._metrics(context, s, state),
                    if (state.decisions > 0)
                      OutlinedButton.icon(
                        key: const ValueKey('sync-status-compare'),
                        onPressed: () => session
                            .conflictSection(
                              state.channel!.sync,
                              onAreasChanged,
                            )
                            .compare(context),
                        icon: const Icon(Icons.compare_arrows_rounded),
                        label: Text(s.syncCompare, textAlign: TextAlign.center),
                      ),
                  ],
                ],
              ),
            ),
          ),
          if (retryable)
            FilledButton.icon(
              key: const ValueKey('sync-status-retry'),
              onPressed: busy ? null : () => session.retrySync(store),
              style: FilledButton.styleFrom(
                backgroundColor: p.accent,
                foregroundColor: p.onAccent,
                minimumSize: const Size(0, 50),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 18,
                ),
              ),
              icon: const Icon(Icons.sync_rounded),
              label: Text(
                issue != null
                    ? s.retry
                    : status?.hasPeers == false
                    ? s.trustRefresh
                    : s.syncNow,
                textAlign: TextAlign.center,
              ),
            ),
          if (active &&
              !state.needsUnlock &&
              status?.hasPeers == true &&
              issue != DeliveryIssue.session)
            Text(
              state.queuedDelivery ? s.syncQueueHint : s.syncOnlineOnly,
              style: body,
            )
          else if (!state.configured)
            Text(s.offline, style: body),
          if (state.configured)
            OutlinedButton.icon(
              key: const ValueKey('sync-status-account'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => AccountPage(
                    session: session,
                    store: store,
                    onAreasChanged: onAreasChanged,
                  ),
                ),
              ),
              icon: const Icon(Icons.manage_accounts_outlined),
              label: Text(s.authTitle, textAlign: TextAlign.center),
            ),
        ],
      ),
    );
  }

  List<Widget> _metrics(BuildContext context, Strings s, _Status state) {
    final stats = state.stats;
    final p = context.palette;
    final number = NumberFormat.decimalPattern(s.localeName);
    String date(DateTime at) {
      final local = at.toLocal();
      final time = MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(local),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );
      return '${DateFormat.yMMMd(s.localeName).format(local)} · $time';
    }

    Widget metric(String key, String label, String value) => MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 4,
        children: [
          Text(label, style: TextStyle(color: p.muted, height: 1.35)),
          Text(
            value,
            key: ValueKey('sync-status-$key'),
            style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    if (stats == null) {
      return [
        metric('storage', s.storage, Theme.of(context).platform.location(s)),
        metric('disabled', s.sync, s.settingsOff),
      ];
    }
    return [
      metric(
        'last',
        s.syncLastExchange,
        stats.lastExchangeAt == null
            ? s.syncNever
            : date(stats.lastExchangeAt!),
      ),
      metric(
        'pending',
        s.syncToSend,
        number.format(stats.pending - stats.queued),
      ),
      if (state.queuedDelivery) ...[
        metric('queued', s.syncOnServer, number.format(stats.queued)),
        if (stats.expiresAt case final expiry?)
          metric('expires', s.syncExpires, date(expiry)),
      ],
      if (!state.needsUnlock)
        metric('decisions', s.syncNeedsChoice, number.format(state.decisions)),
    ];
  }
}
