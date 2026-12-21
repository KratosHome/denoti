part of 'account_page.dart';

const _platforms = {
  'ios': 'iOS',
  'macos': 'macOS',
  'android': 'Android',
  'linux': 'Linux',
  'windows': 'Windows',
};

extension _TrustedDevices on _AccountPageState {
  String _name(TrustDevice device) =>
      '${_platforms[device.platform]} · ${device.id.substring(0, 6).toUpperCase()}';

  String _syncTerms(Strings s, JournalSync sync) =>
      sync.queuedDelivery ? s.syncQueueTerms : s.syncOnlineOnly;

  Future<bool> _confirm({
    required String title,
    required String details,
    String? code,
    String? action,
    bool destructive = false,
  }) async {
    final access = context
        .getInheritedWidgetOfExactType<ProtectionScope>()
        ?.notifier;
    final generation = access?.generation;
    if (access?.blocked == true) return false;
    final s = Strings.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            if (code != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${code.substring(0, 4)}  ${code.substring(4, 8)}  ${code.substring(8)}',
                  key: const ValueKey('trust-code'),
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: context.palette.mint,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            Text(details),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('trust-confirm'),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: context.palette.danger,
                    foregroundColor: context.palette.onAccent,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action ?? s.confirm),
          ),
        ],
      ),
    );
    return accepted == true &&
        mounted &&
        _session.connected &&
        access?.blocked != true &&
        access?.generation == generation;
  }

  Future<void> _enroll() => _run(() async {
    final s = Strings.of(context);
    final token = _session._token;
    final decision = hasAppleServices
        ? await showJournalBackup(context, beforePairing: true)
        : await _confirm(
            title: s.backupTitle,
            details: s.trustBackup,
            action: s.backupSkip,
          )
        ? BackupDecision.declined
        : BackupDecision.pending;
    if (!mounted || !decision.allowsConnection || _session._token != token) {
      return;
    }
    await _trust!.enroll(decision);
  }, managing: true);

  Future<void> _compare(TrustDevice peer) => _run(() async {
    final s = Strings.of(context);
    final trust = _trust!;
    final code = await trust.comparison(peer);
    if (!mounted || !_session.connected) return;
    final sync = _session._channel?.sync;
    if (await _confirm(
      title: _name(peer),
      details: sync != null && sync.enabled
          ? '${s.trustCodeInfo}\n\n${s.syncNewDevices}\n\n${s.syncScope}\n\n${s.appRulesHint}\n\n${s.syncExcluded}\n\n${_syncTerms(s, sync)}'
          : s.trustCodeInfo,
      code: code,
      action: s.trustMatch,
    )) {
      await trust.confirm(peer, code);
    }
  }, managing: true);

  Future<void> _revoke(TrustDevice peer) => _run(() async {
    final s = Strings.of(context);
    if (await _confirm(
      title: _name(peer),
      details: s.trustRevokeHint,
      action: s.trustRevoke,
      destructive: true,
    )) {
      final account = _session;
      await _trust!.revoke(peer);
      account._channel?.sync.cancelDelivery(revokedPeer: peer.id);
    }
  }, managing: true);

  Future<void> _deleteProfile() => _run(() async {
    final s = Strings.of(context);
    final account = _session;
    if (!await _confirm(
      title: s.trustDelete,
      details: s.trustDeleteHint,
      action: s.trustDelete,
      destructive: true,
    )) {
      return;
    }
    try {
      await account.trust!.deleteProfile();
      await account._channel?.disable();
    } finally {
      if (!account.trust!.enrolled) account._set(null);
    }
    if (mounted) _reset();
  }, managing: true);

  Future<void> _toggleSync(
    JournalChannel channel,
    bool enabled,
  ) => _run(() async {
    if (!enabled) {
      await channel.disable();
      return;
    }
    final s = Strings.of(context);
    final trust = _trust!;
    final approved = trust.verifiedPeerIds.toSet();
    if (approved.isEmpty) return;
    final peers = trust.peers
        .where((peer) => approved.contains(peer.id))
        .map(_name)
        .join(', ');
    final accepted = await _confirm(
      title: s.sync,
      details:
          '$peers\n\n${s.syncScope}\n\n${s.appRulesHint}\n\n${s.syncExcluded}\n\n${s.syncNewDevices}\n\n${s.syncQueueTerms}',
      action: channel.sync.enabled ? s.syncQueueConsent : s.syncStart,
    );
    if (!accepted || !mounted || !identical(channel, _session._channel)) return;
    final current = trust.verifiedPeerIds;
    if (!trust.trusted ||
        approved.length != current.length ||
        !approved.containsAll(current)) {
      throw AuthFailure.conflict;
    }
    await channel.enable();
  }, managing: true);

  Widget _syncPanel(Strings s, JournalChannel channel, TrustedSession trust) =>
      ValueListenableBuilder(
        valueListenable: channel.delivery,
        builder: (context, status, _) {
          final enabled = channel.sync.enabled;
          final ready = trust.verifiedPeerIds.isNotEmpty;
          final description = switch (status) {
            DeliveryState.off => ready ? s.settingsOff : s.trustIntro,
            DeliveryState.waiting => s.syncWaiting,
            DeliveryState.sending => s.syncSending,
            DeliveryState.online => s.syncOnline,
            DeliveryState.retrying => s.syncRetrying,
            DeliveryState.unauthorized => s.authSessionEnded,
          };
          final toggle = Material(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(context.palette.radius),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile.adaptive(
              key: const ValueKey('sync-enabled'),
              value: enabled,
              onChanged: enabled || ready
                  ? (value) => _toggleSync(channel, value)
                  : null,
              title: Text(
                s.sync,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                description,
                style: TextStyle(
                  color: status == DeliveryState.online
                      ? context.palette.mint
                      : context.palette.muted,
                ),
              ),
            ),
          );
          if (!enabled || channel.sync.queuedDelivery) return toggle;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              toggle,
              Text(
                s.syncConsentRequired,
                style: TextStyle(color: context.palette.muted),
              ),
              if (_session.connected && trust.trusted && ready)
                OutlinedButton.icon(
                  key: const ValueKey('sync-queue-consent'),
                  icon: const Icon(Icons.cloud_sync_outlined),
                  onPressed: () => _toggleSync(channel, true),
                  label: Text(s.syncQueueConsent),
                ),
            ],
          );
        },
      );

  List<Widget> _devicePanel(
    Strings s,
    TrustedSession trust,
    TextStyle? heading,
  ) {
    final here = trust.current;
    return [
      Row(
        children: [
          Expanded(child: Text(s.trustTitle, style: heading)),
          IconButton(
            key: const ValueKey('trust-refresh'),
            tooltip: s.trustRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _run(trust.refreshDevices, managing: true),
          ),
        ],
      ),
      if (here == null) ...[
        Text(s.trustIntro, style: TextStyle(color: context.palette.muted)),
        FilledButton.icon(
          key: const ValueKey('trust-start'),
          icon: const Icon(Icons.add_moderator_outlined),
          onPressed: _enroll,
          label: Text(s.trustStart),
        ),
      ] else ...[
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.palette.radius),
            color: context.palette.surface,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${s.trustHere} · ${_name(here)}', style: heading),
                Text(
                  trust.trusted ? s.trustReady : s.trustPending,
                  style: TextStyle(
                    color: trust.trusted
                        ? context.palette.mint
                        : context.palette.muted,
                  ),
                ),
                for (final peer in trust.peers)
                  if (trust.trusted || peer.trusted) ...[
                    const Divider(height: 26),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_name(peer), style: heading),
                              Text(
                                !peer.trusted
                                    ? s.trustWaiting
                                    : trust.verified(peer)
                                    ? s.trustLinked
                                    : s.trustReady,
                                style: TextStyle(
                                  color: trust.verified(peer)
                                      ? context.palette.mint
                                      : context.palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (trust.trusted)
                          IconButton(
                            key: ValueKey('trust-revoke-${peer.id}'),
                            tooltip: s.trustRevoke,
                            onPressed: () => _revoke(peer),
                            icon: const Icon(Icons.link_off_rounded),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      key: ValueKey('trust-check-${peer.id}'),
                      onPressed: () => _compare(peer),
                      icon: const Icon(Icons.pin_outlined),
                      label: Text(s.trustCheck),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ],
    ];
  }
}
