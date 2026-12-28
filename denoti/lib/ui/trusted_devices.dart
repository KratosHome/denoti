part of 'account_page.dart';

const _platforms = {
  'ios': 'iOS',
  'macos': 'macOS',
  'android': 'Android',
  'linux': 'Linux',
  'windows': 'Windows',
};

String _deviceName(TrustDevice device) =>
    '${_platforms[device.platform]} · ${device.id.substring(0, 6).toUpperCase()}';

extension _TrustedDevices on _AccountPageState {
  String _name(TrustDevice device) => _deviceName(device);

  String _syncTerms(Strings s, JournalSync sync) =>
      sync.queuedDelivery ? s.syncQueueTerms : s.syncOnlineOnly;

  Widget _categoryRow(Strings s, JournalStore store, JournalChannel? channel) {
    final selected = channel?.sync.categories ?? store.syncCategories;
    final number = NumberFormat.decimalPattern(s.localeName);
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(context.palette.radius),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const ValueKey('sync-categories'),
        onTap: () => _chooseCategories(store),
        title: Text(
          s.syncCategories,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${number.format(selected.length)}/${number.format(SyncCategory.values.length)}',
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.palette.muted),
            ),
            Icon(Icons.chevron_right_rounded, color: context.palette.muted),
          ],
        ),
      ),
    );
  }

  Future<bool> _confirm({
    required String title,
    required String details,
    String? action,
    bool destructive = false,
  }) async {
    final session = _session;
    final accountGeneration = session._generation;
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
        content: Text(details),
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
        identical(session, _session) &&
        session._generation == accountGeneration &&
        session.connected &&
        access?.blocked != true &&
        access?.generation == generation;
  }

  Future<void> _revoke(TrustDevice peer) => _run(() async {
    final s = Strings.of(context);
    if (await _confirm(
      title: _name(peer),
      details: s.trustRevokeHint,
      action: s.trustRevoke,
      destructive: true,
    )) {
      final account = _session;
      final trust = account.trust!;
      final profileId = trust.profileId;
      final deviceId = trust.deviceId;
      await trust.revoke(peer);
      final sync = account._channel?.sync;
      if (sync != null &&
          sync.profileId == profileId &&
          sync.deviceId == deviceId) {
        sync.cancelDelivery(revokedPeer: peer.id);
      }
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
    final trust = account.trust!;
    try {
      await trust.deleteProfile();
      if (!trust.hasProfile) await account._channel?.disable();
    } finally {
      if (!trust.hasProfile) account._set(null);
    }
    if (mounted) _reset();
  }, managing: true);

  Future<void> _toggleSync(JournalChannel channel, bool enabled) =>
      _run(() async {
        if (!enabled) {
          await channel.disable();
          return;
        }
        final s = Strings.of(context);
        final trust = _trust!;
        final approved = trust.verifiedPeerIds.toSet();
        if (approved.isEmpty && trust.trusted && !channel.sync.enabled) {
          await channel.enable();
          return;
        }
        final peers = trust.peers
            .where((peer) => approved.contains(peer.id))
            .map(_name)
            .join(', ');
        final accepted = await _confirm(
          title: s.sync,
          details: [
            peers,
            s.syncScope,
            if (channel.sync.categories.contains(SyncCategory.rules))
              s.appRulesHint,
            s.syncExcluded,
            s.authLocalInfo,
            s.syncQueueTerms,
          ].join('\n\n'),
          action: channel.sync.enabled ? s.syncQueueConsent : s.syncStart,
        );
        if (!accepted || !mounted || !identical(channel, _session._channel)) {
          return;
        }
        final current = trust.verifiedPeerIds;
        if (!trust.trusted ||
            approved.length != current.length ||
            !approved.containsAll(current)) {
          throw AuthFailure.conflict;
        }
        await channel.enable();
      }, managing: true);

  Future<void> _toggleAttachments(JournalChannel channel, bool value) => _run(
    () async {
      if (value) {
        final s = Strings.of(context);
        final accepted = await _confirm(
          title: s.syncAttachments,
          details: '${s.syncAttachmentsConsent}\n\n${s.syncAttachmentsHint}',
          action: s.syncStart,
        );
        if (!accepted || !mounted || _trust?.trusted != true) return;
      }
      if (!identical(channel, _session.syncChannel) || !channel.sync.enabled) {
        return;
      }
      await channel.setAttachmentsEnabled(value);
    },
    managing: true,
  );

  Widget _attachmentToggle(Strings s, JournalChannel channel) {
    final sync = channel.sync;
    final enabled = sync.attachmentsEnabled;
    final large = enabled ? sync.oversizedAttachmentCount : 0;
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(context.palette.radius),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile.adaptive(
        key: const ValueKey('sync-attachments'),
        value: enabled,
        onChanged: enabled || _session.connected && _trust?.trusted == true
            ? (value) => _toggleAttachments(channel, value)
            : null,
        title: Text(
          s.syncAttachments,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            s.syncAttachmentsHint,
            if (large > 0) '${s.syncAttachmentsLarge} · $large',
          ].join('\n'),
          style: TextStyle(color: context.palette.muted),
        ),
      ),
    );
  }

  Widget _syncPanel(Strings s, JournalChannel channel, TrustedSession trust) =>
      ValueListenableBuilder(
        valueListenable: channel.delivery,
        builder: (context, status, _) {
          final enabled = channel.sync.enabled;
          final ready = trust.verifiedPeerIds.isNotEmpty;
          final description = switch (status) {
            DeliveryState.off => s.settingsOff,
            DeliveryState.waiting => ready ? s.syncWaiting : s.syncNeedsPeer,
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
              onChanged: enabled || trust.trusted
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
          if (!enabled) return toggle;
          if (channel.sync.queuedDelivery) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [toggle, _attachmentToggle(s, channel)],
            );
          }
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
            onPressed: () => _run(_session._registerDevice, managing: true),
          ),
        ],
      ),
      if (here == null) ...[
        FilledButton.icon(
          key: const ValueKey('trust-start'),
          icon: const Icon(Icons.add_moderator_outlined),
          onPressed: () => _run(_session._registerDevice, managing: true),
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
                  trust.trusted ? s.trustReady : s.syncWaiting,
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
                                trust.verified(peer) && peer.trusted
                                    ? s.trustReady
                                    : !peer.accountSync
                                    ? s.syncUpdateDevice
                                    : s.trustError,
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
                  ],
              ],
            ),
          ),
        ),
      ],
    ];
  }
}
