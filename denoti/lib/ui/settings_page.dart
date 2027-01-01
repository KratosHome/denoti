import 'dart:async' show TimeoutException, Timer, unawaited;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart'
    show MissingPluginException, PlatformException;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../build_info.dart';
import '../data/journal_store.dart';
import '../health/health_access.dart';
import '../health/health_journals.dart';
import '../health/health_importer.dart';
import 'health_labels.dart';
import '../health/sleep_import.dart';
import '../health/sleep_journal.dart';
import '../health/workout_import.dart';
import '../health/workout_journal.dart';
import '../l10n/generated/strings.dart';
import '../support/support_client.dart';
import 'app_theme.dart';
import 'tabs.dart';
import 'theme_picker.dart';
import 'account_page.dart';
import 'analytics_settings.dart';
import 'area_settings.dart';
import 'area_card.dart' show JournalCard;
import 'journal_clock.dart';
import 'languages.dart';
import 'native_services.dart';
import 'plans_page.dart';
import 'protection.dart';
import 'protection_page.dart';
import 'sound_settings.dart';
import 'storage_page.dart';
import 'support_page.dart';
import 'sync_status.dart';
import 'timer_activity.dart';
import 'tracker_settings.dart';

part 'health_settings.dart';
part 'health_sources.dart';
part 'health_day.dart';
part 'sleep_review.dart';
part 'sport_workouts.dart';

TextStyle _rowTitle(BuildContext context) => TextStyle(
  fontSize: 16,
  height: 22 / 16,
  fontWeight: FontWeight.w700,
  color: context.palette.text,
);

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.store,
    required this.account,
    required this.onAreasChanged,
    required this.onReminders,
    required this.onDay,
    required this.healthImporter,
  });

  final JournalStore store;
  final HealthImporter healthImporter;
  final AccountSession account;
  final VoidCallback onAreasChanged, onReminders, onDay;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    timerActivityFor(widget.store).initialize();
  }

  @override
  void didUpdateWidget(SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      timerActivityFor(widget.store).initialize();
    }
  }

  Future<void> _sounds() async {
    await showSoundSettings(context, widget.store);
    if (mounted) setState(() {});
  }

  Future<void> _journal() async {
    await showJournalPrompt(context, widget.store);
    if (mounted) setState(() {});
  }

  Future<void> _analytics() async {
    await showAnalyticsSettings(
      context,
      widget.store,
      widget.account.client?.origin,
    );
    if (mounted) setState(() {});
  }

  void _openAccount() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AccountPage(
          session: widget.account,
          store: widget.store,
          onAreasChanged: widget.onAreasChanged,
        ),
      ),
    );
  }

  Widget _accountEntry({bool inStorage = false}) => ListenableBuilder(
    listenable: widget.account,
    builder: (context, _) {
      final s = Strings.of(context);
      final connected = widget.account.connected;
      final canSignIn = !connected && widget.account.client != null;
      final title = canSignIn ? s.authEnter : s.authTitle;
      if (inStorage) {
        return OutlinedButton.icon(
          key: const ValueKey('storage-account'),
          onPressed: _openAccount,
          icon: const Icon(Icons.account_circle_outlined),
          label: Text(title, textAlign: TextAlign.center),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            foregroundColor: context.palette.accent,
            side: BorderSide(color: context.palette.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
      return StorageBanner(
        child: Material(
          type: MaterialType.transparency,
          child: _Row(
            key: const ValueKey('settings-account'),
            icon: connected
                ? Icons.verified_user_outlined
                : Icons.account_circle_outlined,
            color: connected ? context.palette.mint : context.palette.accent,
            title: title,
            detail: widget.store.hasSyncEnabled
                ? SyncStatusLabel(session: widget.account)
                : Text(
                    connected
                        ? s.authConnected
                        : Theme.of(context).platform.localTitle(s),
                  ),
            onTap: _openAccount,
            minHeight: 100,
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final store = widget.store;
    final timer = timerActivityFor(store);
    final number = NumberFormat.decimalPattern(s.localeName);
    final access = ProtectionScope.of(context);
    final system = LanguageScope.of(context).selected == null;
    final language =
        languageNames[Localizations.localeOf(context).languageCode]!;
    final trackers = store.trackerSettings;
    final areas = store
        .listAreas()
        .where((a) => a.id != 'cycle' && a.visible)
        .length;
    final changedSounds = store.changedSoundCount;
    final origin = widget.account.client?.origin;
    final reports = origin == null
        ? store.analyticsRecipient.value != null
        : store.analyticsEnabled(origin);

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            key: const PageStorageKey('settings'),
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              JournalTabs.contentInset(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.settings,
                  style: context.palette.pageTitle(30, height: 1.4),
                ),
                const SizedBox(height: 12),
                _accountEntry(),
                _Group(
                  title: s.settingsJournal,
                  rows: [
                    _Row(
                      key: const ValueKey('settings-theme'),
                      icon: Icons.palette_outlined,
                      color: context.palette.accent,
                      title: s.themeTitle,
                      detail: Text(currentThemeLabel(context)),
                      onTap: () => showThemePicker(context),
                    ),
                    _Row(
                      key: const ValueKey('settings-areas'),
                      icon: Icons.tune_rounded,
                      color: context.palette.blue,
                      title: s.areas,
                      detail: Text(
                        '${s.settingsVisibleAreas} · ${number.format(areas)}',
                      ),
                      onTap: () =>
                          manageAreas(context, store, widget.onAreasChanged),
                    ),
                    _Row(
                      key: const ValueKey('settings-trackers'),
                      icon: Icons.tune_rounded,
                      color: context.palette.pink,
                      title: s.privateTrackers,
                      detail: Text(
                        trackers.cycle || trackers.counter
                            ? s.settingsOn
                            : s.settingsOff,
                      ),
                      onTap: () => showTrackerSettings(
                        context,
                        store,
                        widget.onAreasChanged,
                      ),
                    ),
                    if (hasAppleServices) ...[
                      _Row(
                        key: const ValueKey('settings-journal'),
                        icon: Icons.menu_book_rounded,
                        color: context.palette.mint,
                        title: s.journalPromptTitle,
                        detail: Text(
                          journalPromptSummary(context, store.journalReminder),
                        ),
                        onTap: _journal,
                      ),
                      _Row(
                        key: const ValueKey('settings-reminders'),
                        icon: Icons.notifications_none_rounded,
                        color: context.palette.gold,
                        title: s.journalOtherReminders,
                        detail: ActiveReminderCount(store: store),
                        onTap: widget.onReminders,
                      ),
                      _Row(
                        key: const ValueKey('settings-sounds'),
                        icon: Icons.graphic_eq_rounded,
                        color: context.palette.accent,
                        title: s.alertSounds,
                        detail: Text(
                          changedSounds == 0
                              ? s.settingsSystemSounds
                              : '${s.settingsCustomSounds} · ${number.format(changedSounds)}',
                        ),
                        onTap: _sounds,
                      ),
                    ],
                  ],
                ),
                ListenableBuilder(
                  listenable: timer,
                  builder: (context, _) {
                    if (!timer.available) return const SizedBox.shrink();
                    return _Group(
                      title: s.workTimer,
                      rows: [
                        _timerSwitch(
                          context,
                          key: 'settings-timer-notifications',
                          icon: Icons.notifications_active_outlined,
                          color: context.palette.gold,
                          title: s.timerNotifications,
                          value: timer.notifications,
                          onChanged: timer.busy
                              ? null
                              : (value) =>
                                    timer.setNotifications(context, value),
                        ),
                        _timerSwitch(
                          context,
                          key: 'settings-timer-lock-screen',
                          icon: Icons.lock_clock_outlined,
                          color: context.palette.mint,
                          title: s.timerLockScreen,
                          value: timer.lockScreen,
                          onChanged: timer.busy
                              ? null
                              : (value) => timer.setLockScreen(context, value),
                        ),
                      ],
                    );
                  },
                ),
                if (hasAppleServices &&
                    defaultTargetPlatform == TargetPlatform.iOS)
                  _Group(
                    title: s.healthIntegrations,
                    rows: [
                      _Row(
                        key: const ValueKey('settings-health'),
                        icon: Icons.favorite_outline_rounded,
                        color: context.palette.pink,
                        title: s.healthTitle,
                        detail: Text('${s.sleep} · ${s.healthWorkouts}'),
                        onTap: () => _openHealth(
                          context,
                          widget.store,
                          widget.account,
                          widget.onAreasChanged,
                          widget.healthImporter,
                        ),
                      ),
                    ],
                  ),
                _Group(
                  title: s.settingsData,
                  rows: [
                    if (hasAppleServices)
                      _Row(
                        key: const ValueKey('settings-protection'),
                        icon: Icons.shield_outlined,
                        color: context.palette.accent,
                        title: s.protectTitle,
                        detail: Text(
                          !access.enabled
                              ? s.settingsOff
                              : access.biometric
                              ? '${s.protectPassword} · ${access.method}'
                              : s.protectPassword,
                        ),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (context) => ProtectionPage(
                              key: ValueKey(
                                ProtectionScope.of(context).generation,
                              ),
                            ),
                          ),
                        ),
                      ),
                    _Row(
                      key: const ValueKey('settings-language'),
                      icon: Icons.language_rounded,
                      color: context.palette.blue,
                      title: s.language,
                      detail: Text(
                        system ? '${s.systemLanguage} · $language' : language,
                      ),
                      onTap: () => chooseLanguage(context),
                    ),
                    _Row(
                      key: const ValueKey('settings-storage'),
                      icon: Icons.cloud_outlined,
                      color: context.palette.mint,
                      title: s.storage,
                      detail: Text(Theme.of(context).platform.location(s)),
                      onTap: () => showStorage(
                        context,
                        widget.onDay,
                        fromSettings: true,
                        accountAction: _accountEntry(inStorage: true),
                      ),
                    ),
                    _Row(
                      key: const ValueKey('settings-sync'),
                      icon: Icons.sync_rounded,
                      color: context.palette.blue,
                      title: s.settingsSync,
                      detail: SyncStatusLabel(session: widget.account),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => SyncStatusPage(
                            session: widget.account,
                            store: widget.store,
                            onAreasChanged: widget.onAreasChanged,
                          ),
                        ),
                      ),
                    ),
                    _Row(
                      key: const ValueKey('settings-analytics'),
                      icon: Icons.insights_rounded,
                      color: context.palette.blue,
                      title: s.analyticsTitle,
                      detail: Text(reports ? s.settingsOn : s.settingsOff),
                      onTap: _analytics,
                    ),
                  ],
                ),
                _Group(
                  title: s.supportTitle,
                  rows: [
                    _Row(
                      key: const ValueKey('settings-support'),
                      icon: Icons.chat_bubble_outline_rounded,
                      color: context.palette.mint,
                      title: s.supportWrite,
                      detail: Text(
                        [
                          s.supportBug,
                          s.supportIdea,
                          s.supportQuestion,
                        ].join(' · '),
                      ),
                      onTap: () {
                        final trust = widget.account.trust;
                        final profile = trust != null && trust.hasProfile
                            ? '$origin/${trust.profileId}'
                            : 'local';
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => SupportPage(
                              store: store,
                              profile: profile,
                              client: SupportClient(origin),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                if (store.skippedImports > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 18),
                    child: Text(
                      s.migrationWarning,
                      style: TextStyle(color: context.palette.gold),
                    ),
                  ),
                const SizedBox(height: 20),
                Text(
                  '${s.buildLabel} ${displayBuildVersion(context)}',
                  key: const ValueKey('settings-build'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.palette.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 14),
      Semantics(
        header: true,
        child: Text(
          title,
          style: TextStyle(
            color: context.palette.text,
            fontSize: 18,
            height: 26 / 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      const SizedBox(height: 8),
      JournalCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final row in rows) ...[
              if (row != rows.first)
                Divider(
                  height: 1,
                  indent: 70,
                  endIndent: 16,
                  color: context.palette.border,
                ),
              row,
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _rowIcon(IconData icon, Color color) => Container(
  height: 40,
  width: 40,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(13),
    color: color.withValues(alpha: .12),
  ),
  child: Icon(icon, size: 22, color: color),
);

Widget _timerSwitch(
  BuildContext context, {
  required String key,
  required IconData icon,
  required Color color,
  required String title,
  required bool value,
  required ValueChanged<bool>? onChanged,
}) => SwitchListTile.adaptive(
  key: ValueKey(key),
  secondary: _rowIcon(icon, color),
  title: Text(title, style: _rowTitle(context)),
  contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
  horizontalTitleGap: 14,
  minTileHeight: 64,
  minVerticalPadding: 9,
  activeTrackColor: context.palette.accent,
  value: value,
  onChanged: onChanged,
);

class _Row extends StatelessWidget {
  const _Row({
    required super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.onTap,
    this.minHeight = 64,
  });

  final IconData icon;
  final Color color;
  final String title;
  final Widget detail;
  final VoidCallback onTap;
  final double minHeight;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 16),
            child: Row(
              children: [
                _rowIcon(icon, color),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: _rowTitle(context)),
                      const SizedBox(height: 3),
                      DefaultTextStyle(
                        style: DefaultTextStyle.of(context).style.copyWith(
                          fontSize: 13,
                          height: 18 / 13,
                          fontWeight: FontWeight.w500,
                          color: context.palette.muted,
                        ),
                        child: detail,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: context.palette.faint,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
