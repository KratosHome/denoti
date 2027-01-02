// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StringsEn extends Strings {
  StringsEn([String locale = 'en']) : super(locale);

  @override
  String get welcomeTitle => 'What makes your\nday better?';

  @override
  String get welcomeJournal => 'Mood and notes';

  @override
  String get welcomeJournalDetail => 'Rate work, exercise and relationships.';

  @override
  String get welcomePlans => 'Recurring plans';

  @override
  String get welcomePlansDetail => 'Tasks, reminders and alarms.';

  @override
  String get welcomeStats => 'Stats and calendar';

  @override
  String get welcomeStatsDetail => 'See which days you felt better.';

  @override
  String get localPhone => 'Entries stay on your phone';

  @override
  String get localMac => 'Entries stay on your Mac';

  @override
  String get localDetail => 'Free, no sign-up needed.';

  @override
  String get sync => 'Sync across devices';

  @override
  String get syncDetail => 'Coming soon · \$5 a month';

  @override
  String get syncPrivacy =>
      'The server keeps encrypted changes until delivery, for up to 30 days.';

  @override
  String get syncOnlineOnly =>
      'Both devices must be online at the same time. Changes stay on the device where you made them until the other device confirms receipt.';

  @override
  String get syncConsentRequired =>
      'Please consent again to allow delayed delivery.';

  @override
  String get syncQueueConsent => 'Enable delayed delivery';

  @override
  String get syncQueueTerms =>
      'Denoti automatically receives changes when you open it, even if the other device is offline. Sync uses end-to-end encryption. Turning it off stops transfers. The server deletes changes it already received once the receiving device confirms it saved them or after 30 days, whichever comes first.';

  @override
  String get authTitle => 'Account';

  @override
  String get authLocal => 'Local mode';

  @override
  String get authLocalInfo =>
      'When you sign in, Denoti automatically syncs saved history, edits and deletions across devices on the same account for categories selected on both. This includes daily counts and task links to Relationships if you enable those categories.';

  @override
  String get authUnavailable =>
      'Sign-in hasn’t been set up for this build yet.';

  @override
  String get authSignIn => 'Sign in without a Denoti password';

  @override
  String get authEnter => 'Sign in to Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Sign in with $provider';
  }

  @override
  String get authConnected => 'Signed in';

  @override
  String get authMethods => 'Sign-in methods';

  @override
  String get authCode => 'One-time code';

  @override
  String get authCodeHint =>
      'Copy the 12-character code from the Denoti page in your browser and paste it here within 2 minutes.';

  @override
  String get authCodeInvalid =>
      'This code is invalid or expired. Start sign-in again.';

  @override
  String get authLink => 'Add a sign-in method';

  @override
  String get authConfirmLink =>
      'Add this sign-in method to the current profile? Use only your own account.';

  @override
  String get authConflict =>
      'This sign-in method is already linked to another profile or has already been added.';

  @override
  String get authError => 'Couldn’t sign in. Try again.';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSessionEnded => 'Your session ended. Sign in again.';

  @override
  String get authSignOutError =>
      'Couldn’t end the session on the server. Check your connection and try again.';

  @override
  String get trustTitle => 'Trusted devices';

  @override
  String get trustStart => 'Retry connection';

  @override
  String get trustHere => 'This device';

  @override
  String get trustReady => 'Trusted';

  @override
  String get trustRefresh => 'Refresh list';

  @override
  String get trustRevoke => 'Revoke access';

  @override
  String get trustRevokeHint =>
      'This will sign the device out. Its local entries will stay on it. Sign in again on that device to reconnect.';

  @override
  String get trustReset => 'Change device key';

  @override
  String get trustResetHint =>
      'This will delete the current key and end the session. Sign in again to create a new key.';

  @override
  String get trustDelete => 'Delete profile';

  @override
  String get trustDeleteHint =>
      'This will permanently delete your profile, sign-in methods and sessions on all devices. Your local entries will stay on your devices.';

  @override
  String get trustError =>
      'Couldn’t verify access. Refresh the list and try again.';

  @override
  String get trustUnlock => 'Allow Keychain access';

  @override
  String get trustUnlockHint =>
      'To restore sign-in, let Denoti read your saved session from the macOS Keychain. Enter your password only in the system dialog.';

  @override
  String get syncAwaitingPair =>
      'Sign in to the same account on another device. Sync will start automatically.';

  @override
  String get syncUpdateDevice => 'Update and open Denoti on the other device.';

  @override
  String get trustVaultError =>
      'Secure storage is unavailable. Unlock your device and try again.';

  @override
  String get trustSignOutHint =>
      'Signing out will delete this device’s key. Your local entries will stay on this device.';

  @override
  String get syncConflicts => 'Conflicting changes';

  @override
  String get syncConflictHint =>
      'Choose which version to keep. Other fields will stay the same.';

  @override
  String get syncNoConflicts => 'All conflicts resolved.';

  @override
  String get syncQueue => 'Awaiting delivery';

  @override
  String get syncToSend => 'Waiting to send';

  @override
  String get syncOnServer => 'On the server';

  @override
  String get syncNeedsChoice => 'Needs a decision';

  @override
  String get syncCompare => 'Compare versions';

  @override
  String get syncDecideLater => 'Decide later';

  @override
  String get syncOtherDevice => 'Other device';

  @override
  String get syncMergeManually => 'Merge manually';

  @override
  String get syncKeepBoth => 'Keep both';

  @override
  String get syncPreview => 'Preview';

  @override
  String get syncOriginal => 'Original';

  @override
  String get syncCopy => 'Copy';

  @override
  String get syncLinks => 'Links';

  @override
  String get syncNoLinks => 'No links';

  @override
  String get syncChoose => 'Keep this version';

  @override
  String get syncRemoved => 'Delete entry';

  @override
  String get syncKeep => 'Keep entry';

  @override
  String get syncCleared => 'Clear field';

  @override
  String get syncLocalVersion => 'On this device';

  @override
  String get syncStale => 'The entry has changed. Review the versions again.';

  @override
  String get syncAreaName => 'Area name';

  @override
  String get syncAreaIcon => 'Area icon';

  @override
  String get syncAreaQuestion => 'Area question';

  @override
  String get syncCounterValue => 'Daily counter value';

  @override
  String get syncRelationshipLink => 'Task link to Relationships';

  @override
  String get syncEntry => 'Entry';

  @override
  String get syncQueueHint =>
      'Changes stay in this device’s queue until each receiving device confirms it saved them. With delayed delivery enabled, the server keeps encrypted changes for up to 30 days.';

  @override
  String get syncStart => 'Enable sync';

  @override
  String get syncScope =>
      'Verified devices will sync saved history, new entries, edits and deletions only for categories enabled on both devices. These can include your counter settings, daily counts and task links to Relationships.';

  @override
  String get syncCategories => 'Sync categories';

  @override
  String get syncCategoriesHint =>
      'Your choices apply to this device. Saved history, new entries, edits and deletions sync only for categories enabled on both devices. Turning off a category also turns off any categories that depend on it. Local data stays on this device. Enable attachments separately.';

  @override
  String syncRequires(String categories) {
    return 'First enable $categories';
  }

  @override
  String get syncCatDay => 'Daily mood and text';

  @override
  String get syncCatAreas => 'Areas, fields and order';

  @override
  String get syncCatEntries => 'Area entries and ratings';

  @override
  String get syncCatPlans => 'Tasks, repeats and subtasks';

  @override
  String get syncCatNotes => 'Notes and links';

  @override
  String get syncCatTimers => 'Timers';

  @override
  String get syncCatGoals => 'Goals and rewards';

  @override
  String get syncCatReminders => 'Reminders and alerts';

  @override
  String get syncCatAlarms => 'Alarms';

  @override
  String get syncCatCounter => 'Counter and daily counts';

  @override
  String get syncCatRelationships => 'Task links to Relationships';

  @override
  String get syncCatRules => 'App time limit rules';

  @override
  String get syncCatPreferences => 'Language, theme and statistics cards';

  @override
  String get syncAttachments => 'Voice notes and drawings';

  @override
  String get syncAttachmentsHint =>
      'Turn this on separately on both compatible devices.';

  @override
  String get syncAttachmentsConsent =>
      'Verified devices will sync voice notes and drawings from all saved days, including past entries, edits and deletions. Drafts and files over 5 MiB stay here. Turning this off keeps your saved copies.';

  @override
  String get syncAttachmentsLarge => 'Local files over 5 MiB';

  @override
  String get syncAttachmentKeep => 'Keep attachment';

  @override
  String get syncExcluded =>
      'Notes and other entries in Relationships, cycle data, drafts, health data and security settings stay on this device. Voice notes and drawings require separate consent.';

  @override
  String get syncWaiting => 'Waiting to sync';

  @override
  String get syncSending => 'Sending changes…';

  @override
  String get syncOnline => 'Connected';

  @override
  String get syncRetrying => 'Will retry automatically';

  @override
  String get syncLastExchange => 'Last successful sync';

  @override
  String get syncNever => 'No sync yet';

  @override
  String get syncQueued => 'Of these, on the server';

  @override
  String get syncExpires => 'Next expiry';

  @override
  String get syncNoPackets => 'Queue empty';

  @override
  String get syncRecovering => 'Rechecking changes';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get syncConnectionError =>
      'Check your internet connection and make sure the server is available.';

  @override
  String get syncLocalError => 'Couldn’t prepare changes on this device.';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncServerMissing =>
      'No sync server is configured for this build.';

  @override
  String get syncNeedsPeer => 'Waiting for another device';

  @override
  String get syncWaitingDelivery => 'Waiting for delivery confirmation';

  @override
  String get syncReconcileHint =>
      'The retention period has ended. Denoti will resend the latest changes.';

  @override
  String get supportTitle => 'Support';

  @override
  String get supportWrite => 'Contact us';

  @override
  String get supportIntro =>
      'The Denoti team will receive your message in a private Telegram chat.';

  @override
  String get supportTopic => 'Topic';

  @override
  String get supportBug => 'Bug';

  @override
  String get supportIdea => 'Idea';

  @override
  String get supportQuestion => 'Question';

  @override
  String get supportMessage => 'Message';

  @override
  String get supportHint => 'What happened or what could we improve?';

  @override
  String get supportContact => 'How can we reach you?';

  @override
  String get supportContactHint => 'Email or @username';

  @override
  String get supportNoContact =>
      'We can only reply if you include your contact details.';

  @override
  String get supportInvalidContact =>
      'Enter a valid email or Telegram username in the format @username.';

  @override
  String get supportDevice => 'Include platform and app version';

  @override
  String get supportPrivacyTitle => 'What we send';

  @override
  String get supportScreenshotAdd => 'Add screenshot';

  @override
  String get supportScreenshot => 'Screenshot';

  @override
  String get supportScreenshotPreview => 'View screenshot';

  @override
  String get supportScreenshotRemove => 'Remove screenshot';

  @override
  String get supportScreenshotError =>
      'Couldn’t open this image. Choose another one.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Messages with a screenshot can have up to $limit characters. Shorten the text or remove the screenshot.';
  }

  @override
  String get supportPrivacy =>
      'Only the screenshot you select is attached. Hide passwords and access codes. Journal entries and error logs aren’t added automatically.';

  @override
  String get supportSend => 'Send';

  @override
  String get supportSending => 'Sending…';

  @override
  String get supportSent => 'Message delivered';

  @override
  String get supportThanks => 'Thanks for helping us improve Denoti!';

  @override
  String get supportNew => 'New message';

  @override
  String get supportOffline => 'No connection';

  @override
  String get supportDraftSaved => 'Draft saved on this device.';

  @override
  String get supportDraftError => 'Couldn’t save the draft on this device.';

  @override
  String get supportUnknown => 'Awaiting confirmation';

  @override
  String get supportUnknownDetail =>
      'We don’t know yet if your message arrived. Check its status to avoid sending it twice.';

  @override
  String get supportCheck => 'Check status';

  @override
  String get supportLimited => 'Too many requests. Try again in a minute.';

  @override
  String get supportDailyLimit =>
      'You can send up to 5 requests from this network in 24 hours. Try again later.';

  @override
  String get supportUnavailable => 'Couldn’t send. Try again later.';

  @override
  String get supportInvalid => 'Check your message and contact details.';

  @override
  String get supportRetry => 'Retry sending';

  @override
  String get supportNumber => 'Request number';

  @override
  String get supportReply =>
      'We’ll reply using the contact details you provided.';

  @override
  String get supportTeam => 'Denoti team';

  @override
  String get supportExplain =>
      'Describe a problem or share an idea. No subscription needed.';

  @override
  String get supportRequired => 'Required';

  @override
  String get supportSyncTitle => 'If changes don’t appear';

  @override
  String get supportSyncOnline =>
      'Connect both devices to the internet and open Denoti on each one.';

  @override
  String get supportSyncAccount =>
      'Make sure both devices use the same Denoti profile.';

  @override
  String get supportSyncTrust =>
      'Check that both devices are trusted and syncing is on for the data you need.';

  @override
  String get supportMine => 'My request';

  @override
  String get supportNotProvided => 'Not provided';

  @override
  String get supportCheckInfo =>
      'Checking the status won’t create a new request.';

  @override
  String get supportChecking => 'Checking…';

  @override
  String get analyticsTitle => 'Technical analytics';

  @override
  String get analyticsLocal =>
      'Denoti calculates journal statistics on this device.';

  @override
  String get analyticsReport =>
      'With your permission, the Denoti sync server receives only the app version, platform and sync result category. Reports contain no journal entries or identifiers.';

  @override
  String get analyticsRetention =>
      'The server keeps only aggregate counts in memory and resets them daily at 00:00 UTC.';

  @override
  String get analyticsToggle => 'Send technical reports';

  @override
  String get analyticsChoice =>
      'You can turn off reports here at any time. Sync will keep working.';

  @override
  String get analyticsUnavailable =>
      'No sync server is configured for this build. Reports are not sent.';

  @override
  String get planColor => 'Task color';

  @override
  String get colorAuto => 'Automatic';

  @override
  String get colorAccent => 'Accent';

  @override
  String get colorLavender => 'Lavender';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorPink => 'Pink';

  @override
  String get backupTitle => 'Encrypted backup';

  @override
  String get backupAutomatic => 'Automatic backups';

  @override
  String get backupAutomaticHint =>
      'On this device, Denoti saves a separate backup 5 minutes after the last change.';

  @override
  String get backupAutomaticUnlock =>
      'Create or verify a manual backup so Denoti can save the key in this device’s Keychain.';

  @override
  String get backupAutomaticActive =>
      'Backups resume automatically when you unlock or restart the app.';

  @override
  String get backupAutomaticKeyError =>
      'Can’t access the backup key in Keychain. Verify the manual backup again.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Automatic backups are off. Unlock Keychain to remove the saved key.';

  @override
  String get backupAutomaticKeyPending => 'Checking Keychain…';

  @override
  String get backupAutomaticFailed => 'Couldn’t update the automatic backup.';

  @override
  String get backupAutomaticExport => 'Save automatic backup…';

  @override
  String get backupAutomaticLatest => 'Last backup on this device';

  @override
  String get backupFolderLatest => 'Last saved to folder';

  @override
  String get backupTimeUnknown => 'No data yet';

  @override
  String get backupFolder => 'Additional backup folder';

  @override
  String get backupFolderHint =>
      'Denoti keeps this device’s last 7 encrypted backups in the folder you choose, locally or in iCloud Drive.';

  @override
  String get backupFolderChoose => 'Choose folder…';

  @override
  String get backupFolderChange => 'Change folder…';

  @override
  String get backupFolderRemove => 'Stop using this folder';

  @override
  String get backupFolderError =>
      'Can’t use this folder. Check access or choose another folder.';

  @override
  String get backupFolderWriteError =>
      'The local copy is safe. Couldn’t save the additional copy.';

  @override
  String get backupFolderLocal => 'Only on this device';

  @override
  String get backupAutomaticReadError => 'Couldn’t load this preference.';

  @override
  String get backupAutomaticError =>
      'Couldn’t save your preference. Try again.';

  @override
  String get backupIntro =>
      'The backup includes your journal entries, voice notes and drawings. You can create and verify it without signing in.';

  @override
  String get backupPasswordHint =>
      'Use a separate password with at least 12 characters. Keep it somewhere safe. Denoti can’t recover it.';

  @override
  String get backupCreate => 'Create and verify';

  @override
  String get backupReplace => 'Replace backup';

  @override
  String get backupReplacePrompt =>
      'Replace the previous backup once the new one passes verification?';

  @override
  String get backupVerify => 'Test recovery';

  @override
  String get backupSuccess =>
      'Recovery verified. Your journal entries are unchanged.';

  @override
  String get backupCreateError =>
      'Couldn’t create and verify the backup. Check your available storage and try again.';

  @override
  String get backupVerifyError =>
      'Check your password. The backup may be damaged or unavailable.';

  @override
  String get backupReadError => 'Couldn’t check for an existing backup.';

  @override
  String get backupTooLarge =>
      'Your journal is too large to back up on this device.';

  @override
  String get backupExport => 'Save file…';

  @override
  String get backupExportHint =>
      'The file will contain your data as it was when you created the backup. You’ll need the backup password to open it.';

  @override
  String get backupExportSuccess => 'Encrypted file saved.';

  @override
  String get backupExportError =>
      'Couldn’t save the file. Check your available storage or choose another folder.';

  @override
  String get backupExportStale =>
      'The local backup has changed or is unavailable. Refresh and try again.';

  @override
  String get backupImport => 'Restore from file…';

  @override
  String get backupImportHint =>
      'Enter the password for the selected backup to verify it without changing your journal.';

  @override
  String get backupImportCheck => 'Verify file';

  @override
  String get backupImportPreview => 'Preview';

  @override
  String get backupImportDate => 'File modified';

  @override
  String get backupImportAttachments => 'Attachments';

  @override
  String get backupImportWarning =>
      'Restoring will replace your current journal with the data in the backup. Any changes missing from the backup will be lost.';

  @override
  String get backupImportReadError =>
      'Couldn’t open the file. Choose a .denoti backup you can access.';

  @override
  String get backupImportIncompatible =>
      'This version of Denoti doesn’t support the format or data structure of this backup.';

  @override
  String get backupImportTooLarge =>
      'The file exceeds the maximum backup size.';

  @override
  String get backupRestore => 'Restore journal…';

  @override
  String get backupRestoreConfirm => 'Replace journal';

  @override
  String get backupRestoreHint =>
      'Re-enter the backup password to confirm the replacement. Sync will turn off on this device. If anything goes wrong, your current data will be kept.';

  @override
  String get backupRestoreProgress => 'Restoring journal…';

  @override
  String get backupRestoreSuccess =>
      'Journal restored. Sync is off on this device.';

  @override
  String get backupRestoreError =>
      'Couldn’t restore your journal. Your current data is intact.';

  @override
  String get backupRestorePasswordError =>
      'Incorrect backup password. Try again.';

  @override
  String get backupRestoreWarning =>
      'Unsent changes will be removed from the queue. Restored entries will stay on this device until you turn sync back on.';

  @override
  String get backupRestoreAlarms => 'Restored alarms will be paused.';

  @override
  String get start => 'Start';

  @override
  String get storage => 'Data storage';

  @override
  String get close => 'Close';

  @override
  String get macFree => 'On your Mac · Free';

  @override
  String get phoneFree => 'On your phone · Free';

  @override
  String get offline =>
      'Write offline. Your entries are stored on this device.';

  @override
  String get comingPrice => 'Coming soon · \$5 a month';

  @override
  String get planDetails =>
      'A subscription will only be needed to sync your journal across devices.';

  @override
  String get goJournal => 'Open journal';

  @override
  String get day => 'Day';

  @override
  String get calendar => 'Calendar';

  @override
  String get plans => 'Plans';

  @override
  String get tasks => 'Tasks';

  @override
  String get reminders => 'Reminders';

  @override
  String get alarms => 'Alarms';

  @override
  String get alarm => 'Alarm';

  @override
  String get alarmAdd => 'Add alarm';

  @override
  String get alarmNew => 'New alarm';

  @override
  String get alarmEdit => 'Edit alarm';

  @override
  String get alarmDelete => 'Delete alarm';

  @override
  String get alarmRemoveHint =>
      'This alarm and any snoozed alert will be deleted.';

  @override
  String get alarmName => 'Alarm name';

  @override
  String get alarmWake => 'Wake up';

  @override
  String get alarmNext => 'Next alarm';

  @override
  String get alarmEmpty => 'No alarms yet';

  @override
  String get alarmNoNext => 'No upcoming alarms';

  @override
  String get alarmSnooze => 'Snooze for 10 min';

  @override
  String get alarmStop => 'Stop';

  @override
  String get alarmSnoozed => 'Snoozed';

  @override
  String get alarmRinging => 'It’s time';

  @override
  String get alarmTest => 'Test sound';

  @override
  String get alarmPermission => 'Allow alarms';

  @override
  String get alarmDenied =>
      'Alarms are off in system settings. Your schedule is saved.';

  @override
  String get alarmFallback =>
      'Only standard reminders are available on this device. Sound depends on your notification and Focus settings.';

  @override
  String get alarmLimit =>
      'Some alarms couldn’t be scheduled. Turn off unused alarms or shorten the schedule.';

  @override
  String get alarmPast => 'Choose a future time or change the repeat settings.';

  @override
  String get alarmDevice => 'Alarm device';

  @override
  String get alarmDeviceHint =>
      'Open Denoti on the selected device to receive the schedule and allow alarms.';

  @override
  String get alarmSignal => 'Alarm time';

  @override
  String get alarmEnabled => 'On';

  @override
  String get alarmDisabled => 'Off';

  @override
  String get alarmUnavailable =>
      'Couldn’t schedule the alarm. Check permissions and try again.';

  @override
  String get alarmHorizon =>
      'For custom schedules, Denoti sets the next few alarms in advance. Open the app regularly to schedule more.';

  @override
  String get alarmUsage =>
      'Denoti uses alarms to alert you at the time you choose, even when your screen is locked.';

  @override
  String get alarmPreview => 'Preview';

  @override
  String get alarmCancelSnooze => 'Cancel snooze';

  @override
  String get alarmCheck => 'Preview alarm';

  @override
  String get alarmMacNotice =>
      'Mac uses notifications. Sound depends on notification settings and Focus. You may not hear the alert while your Mac sleeps.';

  @override
  String get alarmHaptics => 'Vibration';

  @override
  String get alarmHapticsSystem => 'Controlled by iOS';

  @override
  String get alarmTrial => 'Test alert';

  @override
  String get alarmTrialAction => 'Schedule a test alert';

  @override
  String get alarmTrialHint =>
      'Save to schedule one real alert. It may sound even in silent mode.';

  @override
  String get alarmTrialFallback => 'Save to schedule one test notification.';

  @override
  String get alarmSoundFallback =>
      'Sound unavailable. The system sound will play instead.';

  @override
  String get newReminder => 'New reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get createReminder => 'Create reminder';

  @override
  String get deleteReminder => 'Delete reminder';

  @override
  String get deleteReminderHint =>
      'This reminder and all its upcoming notifications will be deleted.';

  @override
  String get reminderText => 'Reminder text';

  @override
  String get reminderPlaceholder => 'For example, water the plants';

  @override
  String get reminderTimes => 'Notification times';

  @override
  String get reminderTimeHint =>
      'Up to three times a day. Each notification counts separately.';

  @override
  String get addTime => 'Add time';

  @override
  String get removeTime => 'Remove time';

  @override
  String get duplicateTime => 'This time is already selected';

  @override
  String get noReminderTimes =>
      'All notification times have passed. Change the time or date.';

  @override
  String get activeReminders => 'Active';

  @override
  String get taskReminders => 'Task reminders';

  @override
  String get noReminders => 'No reminders yet';

  @override
  String get noRemindersHint =>
      'Choose the days and times when you want to be notified.';

  @override
  String get pauseReminder => 'Pause';

  @override
  String get resumeReminder => 'Resume';

  @override
  String get paused => 'Paused';

  @override
  String get active => 'Active';

  @override
  String get ended => 'Ended';

  @override
  String get nextAlert => 'Next notification';

  @override
  String get alertSound => 'Sound';

  @override
  String get alertSounds => 'Notification sounds';

  @override
  String get alerts => 'Notifications';

  @override
  String get alertOff => 'No notification';

  @override
  String get alertAtStart => 'At start';

  @override
  String get alertBefore => 'Before start';

  @override
  String get alertDenied =>
      'Notifications are turned off. Allow them in system settings.';

  @override
  String get alertFailed => 'Couldn’t update notifications. Try again.';

  @override
  String get enableAlerts => 'Enable notifications';

  @override
  String get alertEnabled => 'Notifications allowed';

  @override
  String get alertHorizon =>
      'Denoti schedules up to 60 upcoming notifications. Open the app to refresh the schedule.';

  @override
  String get soundSystem => 'System sound';

  @override
  String get soundSilent => 'Silent';

  @override
  String get soundInherit => 'Default';

  @override
  String get soundDew => 'Drop';

  @override
  String get soundOrbit => 'Soft notes';

  @override
  String get soundChime => 'Chime';

  @override
  String get soundTide => 'Tide';

  @override
  String get soundAdd => 'Import sound';

  @override
  String get soundBuiltIn => 'Built-in sounds';

  @override
  String get soundCustom => 'My sounds';

  @override
  String get soundPreview => 'Preview sound';

  @override
  String get soundRemove => 'Delete sound';

  @override
  String get soundRemoveHint =>
      'Selections using this sound will revert to their defaults.';

  @override
  String get soundInvalid =>
      'Couldn’t open this sound. Choose another audio file.';

  @override
  String get soundLimit => 'Choose an audio file shorter than 30 seconds.';

  @override
  String get soundGroups => 'Notification types';

  @override
  String get soundAreaHint =>
      'The area sound overrides the group sound. You can also choose a sound for an individual reminder.';

  @override
  String get soundImportHint =>
      'Audio must be under 30 seconds. The file is stored on this device.';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String get planAdd => 'Add task';

  @override
  String get planNew => 'New task';

  @override
  String get planCreate => 'Create task';

  @override
  String get planNameHint => 'For example, a walk by the river';

  @override
  String get planEdit => 'Edit task';

  @override
  String get planRemove => 'Delete task';

  @override
  String get planRemoveConfirm => 'Delete task?';

  @override
  String get planOnlyThis => 'This task only';

  @override
  String get planFollowing => 'This and future tasks';

  @override
  String get planOnce => 'Once';

  @override
  String get planDaily => 'Daily';

  @override
  String get planWeekly => 'Pick days';

  @override
  String get planWeekdays => 'Weekdays';

  @override
  String get planRepeat => 'Repeat';

  @override
  String get planChooseDays => 'Choose at least one day of the week';

  @override
  String get planNoArea => 'No area';

  @override
  String get planDate => 'Date';

  @override
  String get planTime => 'Time';

  @override
  String get planPending => 'Planned';

  @override
  String get planCompleted => 'Completed';

  @override
  String get planEmpty => 'No tasks for this day';

  @override
  String get planNext => 'Next occurrence';

  @override
  String get planPrevWeek => 'Previous week';

  @override
  String get planNextWeek => 'Next week';

  @override
  String get planError => 'Couldn’t save changes. Try again.';

  @override
  String get planUndo => 'Mark as incomplete';

  @override
  String get planCheck => 'Mark as complete';

  @override
  String get planAllDone => 'All tasks completed';

  @override
  String get planOnceHint => 'This task won’t repeat after you complete it.';

  @override
  String get planDailyHint => 'This task will appear every day.';

  @override
  String get planScope => 'What would you like to change?';

  @override
  String get planSeriesHint => 'Previous days won’t change.';

  @override
  String get repeatNone => 'Don’t repeat';

  @override
  String get repeatWeekends => 'Weekends';

  @override
  String get repeatWeekly => 'Weekly';

  @override
  String get repeatMonthly => 'Monthly';

  @override
  String get repeatYearly => 'Yearly';

  @override
  String get repeatCustom => 'Custom schedule';

  @override
  String get repeatCustomHint => 'Interval, days of the week or month';

  @override
  String get repeatApply => 'Apply';

  @override
  String get repeatEnd => 'Ends';

  @override
  String get repeatNever => 'Never';

  @override
  String get repeatUnlimited => 'No end date';

  @override
  String get repeatUntil => 'On a date';

  @override
  String get repeatCount => 'After a set number';

  @override
  String get repeatCountHint => 'Each occurrence counts separately.';

  @override
  String get repeatInclusive => 'Including this date';

  @override
  String get repeatEndTitle => 'When should the repeats end?';

  @override
  String get repeatDays => 'Days';

  @override
  String get repeatWeeks => 'Weeks';

  @override
  String get repeatMonths => 'Months';

  @override
  String get repeatYears => 'Years';

  @override
  String get repeatDayUnit => 'd';

  @override
  String get repeatWeekUnit => 'wk';

  @override
  String get repeatMonthUnit => 'mo';

  @override
  String get repeatYearUnit => 'yr';

  @override
  String get repeatEvery => 'Repeat every';

  @override
  String get repeatOnDays => 'Days of the week';

  @override
  String get repeatByDate => 'By date';

  @override
  String get repeatByWeekday => 'By weekday';

  @override
  String get repeatOrdinal => 'Week of the month';

  @override
  String get repeatFirst => 'First';

  @override
  String get repeatSecond => 'Second';

  @override
  String get repeatThird => 'Third';

  @override
  String get repeatFourth => 'Fourth';

  @override
  String get repeatLast => 'Last';

  @override
  String get repeatDayOfMonth => 'Day of the month';

  @override
  String get repeatSchedule => 'Schedule';

  @override
  String get repeatNoDates =>
      'No dates match this schedule. Change the rule or end date.';

  @override
  String get repeatMonday => 'The week starts on Monday.';

  @override
  String get repeatUpcoming => 'Upcoming dates';

  @override
  String get repeatShortMonth =>
      'If the selected day doesn’t exist in a month, the task falls on that month’s last day. Later dates still follow the original schedule.';

  @override
  String repeatEveryDays(String value) {
    return 'Every $value days';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Every $value weeks';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Every $value months';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Every $value years';
  }

  @override
  String repeatOnDate(String value) {
    return 'Day $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Through $value';
  }

  @override
  String repeatAfter(String value) {
    return 'End after $value';
  }

  @override
  String get stats => 'Stats';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'By device';

  @override
  String get usagePhone => 'Phone';

  @override
  String get usageComputer => 'Computer';

  @override
  String get usageSum => 'Total across devices';

  @override
  String get usageSumHint =>
      'Time on each device counts separately, even when used at the same time. Limits apply per device.';

  @override
  String get usageShare => 'Share daily totals';

  @override
  String get usageShareHint =>
      'Only daily usage and device type are shared. App names stay private. Turn sharing off to remove totals at the next sync.';

  @override
  String get usageManual => 'Enter daily total';

  @override
  String get usageManualSource => 'Entered manually';

  @override
  String get usageAppleHint =>
      'Apple only shows Screen Time in its system report. To see iPhone usage on your computer, enter the daily total manually.';

  @override
  String get usageWaiting => 'Turn on sharing of daily totals on both devices.';

  @override
  String get usageNoSource =>
      'This device hasn’t shared any data for this period.';

  @override
  String get usageUpdated => 'Updated';

  @override
  String get usageInvalid => 'Enter a duration between 0 and 24 hours.';

  @override
  String get usageNotConnected =>
      'Connect both devices to Denoti sync to share totals.';

  @override
  String get usageUpgrade =>
      'The server and both devices must support sharing daily totals.';

  @override
  String get usagePartial => 'Only days with data are included.';

  @override
  String get usageClear => 'Remove daily total';

  @override
  String get usageDeviceLocal => 'This device';

  @override
  String get usageAutomatic => 'Automatic';

  @override
  String get usageOff => 'Time tracking is off';

  @override
  String get appTimeTitle => 'App usage';

  @override
  String get appTimeEmpty => 'No data for this period yet';

  @override
  String get appTimeUnavailable =>
      'Automatic tracking is unavailable in this version.';

  @override
  String get appTimePermission => 'Allow time tracking?';

  @override
  String get appTimeConsent =>
      'Give Denoti access to Screen Time. You can revoke access in system settings.';

  @override
  String get appTimeAndroidConsent =>
      'In Android settings, give Denoti access to app usage statistics. Per-app data stays on this device. Daily totals are shared only with your permission.';

  @override
  String get appTimeAndroidSettings => 'Open settings';

  @override
  String get appTimeAndroidAlerts =>
      'The app stays available. Android may deliver notifications late.';

  @override
  String get appTimeAndroidTask =>
      'The report includes all time spent in the app. The task timer runs separately.';

  @override
  String get appTimeAllow => 'Allow access';

  @override
  String get appTimeDenied =>
      'Screen Time access is off. Check your system settings.';

  @override
  String get appTimeCheck => 'Check access';

  @override
  String get appTimeAppleGuide =>
      'In Settings, open Screen Time and turn on App & Website Activity. The system tracks usage even when Denoti is closed.';

  @override
  String get appTimePrivacy => 'Denoti doesn’t read what’s on your screen.';

  @override
  String get appTimeTracking => 'Time tracking';

  @override
  String get appTimeTrackingHint =>
      'Once enabled, Denoti tracks time in the active app while Denoti is running. Per-app data stays on this device. Daily totals are shared only with your permission.';

  @override
  String get appTimeDesktopHint =>
      'While Denoti is running, it tracks time in the active app. Per-app data stays on this device. Daily totals are shared only with your permission.';

  @override
  String get appTimeWayland =>
      'Denoti can’t identify the active app in this Wayland session. You can use a task timer or switch to an X11 session.';

  @override
  String get appTimeIdle => 'Tracking pauses after 5 minutes of inactivity.';

  @override
  String get appTimeWaiting =>
      'Use another app for a few seconds, then return here.';

  @override
  String get appTimeError => 'Couldn’t update time tracking. Try again.';

  @override
  String get appTimeManual =>
      'To track time manually, start a timer in a task.';

  @override
  String get appTimeTasks => 'Go to tasks';

  @override
  String get appTimeLink => 'Link to journal';

  @override
  String get appTimeByArea => 'By area';

  @override
  String get appTimeUnlinked => 'Unlinked';

  @override
  String get appTimeAutomatic =>
      'All time spent in this app counts toward the selected area.';

  @override
  String get appTimeDuringTask =>
      'Time in this app only counts while a timer is running for the selected task or one of its subtasks. This doesn’t change the timer.';

  @override
  String get appTimeSelectApps => 'Choose apps';

  @override
  String get appTimeFilterHint =>
      'Choose individual apps, excluding categories and websites. The report shows their total usage separately from the timer.';

  @override
  String get appTimeNoTask => 'No task';

  @override
  String get appTimeLinkError => 'Couldn’t update the link. Try again.';

  @override
  String get appTimeAllApps => 'All apps';

  @override
  String get appRules => 'Shared rules';

  @override
  String get appRuleName => 'Rule name';

  @override
  String get appRuleCreate => 'Create shared rule';

  @override
  String get appRuleUse => 'Apply rule';

  @override
  String get appRulesHint =>
      'The rule name, time limit, reminders and journal link sync across verified devices. Choose the app separately on each device. Usage time and blocking settings stay on that device.';

  @override
  String get appRuleStop => 'Unlink app';

  @override
  String get appRuleStopHint =>
      'Your current settings will stay on this device.';

  @override
  String get appRuleDelete => 'Delete this rule on all devices?';

  @override
  String get appRulePending => 'Review changes';

  @override
  String get appRulesUpdate =>
      'To share rules, update Denoti on both devices and the server.';

  @override
  String get appRulesOffline => 'Turn on journal sync to share rules.';

  @override
  String get appRulePrivate => 'This link can’t be shared with other devices.';

  @override
  String get appLimits => 'Time limits';

  @override
  String get appLimit => 'Time limit';

  @override
  String get appLimitAdd => 'Add limit';

  @override
  String get appLimitRemove => 'Remove limit';

  @override
  String get appLimitDaily => 'Daily';

  @override
  String get appLimitWeekly => 'Weekly';

  @override
  String get appLimitMonthly => 'Monthly';

  @override
  String get appLimitCustom => 'Custom period';

  @override
  String get appLimitGoal => 'Goal for this period';

  @override
  String get appLimitLeft => 'Remaining';

  @override
  String get appLimitReached => 'Limit reached';

  @override
  String get appLimitOver => 'Over limit by';

  @override
  String get appLimitUpcoming => 'Not started yet';

  @override
  String get appLimitEnded => 'Period ended';

  @override
  String get appLimitUsed => 'Used';

  @override
  String get appLimitHint =>
      'The limit shows how much time you’ve used this period. The app stays available.';

  @override
  String get appLimitSelect =>
      'Choose one app without selecting any categories or websites.';

  @override
  String get appLimitError => 'Couldn’t update the limits. Try again.';

  @override
  String get appLimitMax => 'Maximum';

  @override
  String get appLimitAtEnd => 'When the limit is reached';

  @override
  String get appLimitNotifyHint =>
      'We’ll notify you when time runs out. You can also get an early warning.';

  @override
  String appLimitWarning(int minutes) {
    return 'You have $minutes min left before you reach your limit.';
  }

  @override
  String get appLimitRestrict => 'Restrict access';

  @override
  String get appLimitRestricted => 'Access restricted';

  @override
  String appLimitRestore(String date) {
    return 'You can use the app again on $date at 12:00 AM.';
  }

  @override
  String get appLimitRestrictHint =>
      'When time runs out, Screen Time will block access to the app.';

  @override
  String get appLimitAlertsOnly => 'Notifications only';

  @override
  String get appLimitRestrictError =>
      'Couldn’t set the restriction. Check Screen Time access and try again.';

  @override
  String get appLimitGoalHint =>
      'For periods longer than 7 days, this device only shows usage time. It won’t send notifications or block the app.';

  @override
  String get appLimitMonitorError =>
      'Couldn’t enable notifications for this limit. Try turning off another limit or changing the period.';

  @override
  String get settings => 'Settings';

  @override
  String get settingsJournal => 'My journal';

  @override
  String get settingsData => 'My data';

  @override
  String get settingsOffline => 'Works offline';

  @override
  String get settingsOn => 'On';

  @override
  String get settingsOff => 'Off';

  @override
  String get settingsVisibleAreas => 'In journal';

  @override
  String get settingsCustomSounds => 'Customised sounds';

  @override
  String get settingsSystemSounds => 'System sounds';

  @override
  String get settingsSync => 'Sync';

  @override
  String get settingsSoon => 'Coming soon';

  @override
  String get settingsFree => 'Free';

  @override
  String get settingsNow => 'Now';

  @override
  String get settingsPrice => '\$5 a month';

  @override
  String get settingsPhone => 'On your phone';

  @override
  String get settingsMac => 'On your Mac';

  @override
  String get settingsSyncInfo =>
      'Denoti automatically receives changes when you open it, even if the other device is offline.';

  @override
  String get protectTitle => 'App protection';

  @override
  String get protectEnabled => 'Journal protected';

  @override
  String get protectDisabled => 'No password required';

  @override
  String get protectIntro =>
      'Create a password so only you can open your journal on this device.';

  @override
  String get protectLocal => 'Your password applies to this device.';

  @override
  String get protectUnlocking => 'Unlocking';

  @override
  String get protectAppPassword => 'App password';

  @override
  String get protectPassword => 'Password';

  @override
  String get protectCreate => 'Create password';

  @override
  String get protectChange => 'Change password';

  @override
  String get protectDisable => 'Turn off protection';

  @override
  String get protectDisableHint =>
      'If you turn off protection, your journal will open without a password.';

  @override
  String get protectBioHint => 'Instead of typing your password';

  @override
  String get protectBioUnavailable =>
      'Biometrics unavailable. Use your password.';

  @override
  String get protectBioReason => 'Confirm access to your Denoti journal.';

  @override
  String get protectConfirm => 'Confirm access';

  @override
  String get protectAuto => 'Auto-lock';

  @override
  String get protectWhen =>
      'When should your journal lock after you leave the app?';

  @override
  String get protectNow => 'Immediately';

  @override
  String get protectOne => 'After 1 minute';

  @override
  String get protectFive => 'After 5 minutes';

  @override
  String get protectLock => 'Lock now';

  @override
  String get protectNew => 'New password';

  @override
  String get protectHeading => 'Journal password';

  @override
  String get protectCurrent => 'Current password';

  @override
  String get protectRepeat => 'Repeat password';

  @override
  String get protectMinimum => 'At least 8 characters';

  @override
  String get protectMatches => 'Passwords match';

  @override
  String get protectMismatch => 'Passwords don’t match';

  @override
  String get protectSave => 'Save password';

  @override
  String get protectSaved => 'Password saved';

  @override
  String get protectChanged => 'Password changed';

  @override
  String get protectNext =>
      'Use your new password next time you open your journal.';

  @override
  String get protectCheck => 'Test the lock';

  @override
  String get protectCheckHint =>
      'Lock your journal now to see the unlock screen.';

  @override
  String get protectLocked => 'Journal locked';

  @override
  String get protectEnter => 'Enter your app password.';

  @override
  String get protectOpen => 'Open journal';

  @override
  String get protectInvalid => 'Incorrect password. Try again.';

  @override
  String get protectWait =>
      'Too many attempts. Wait a few minutes or recover access.';

  @override
  String get protectForgot => 'Forgot your password?';

  @override
  String get protectRecover => 'Recover access';

  @override
  String get protectRecoveryHint =>
      'You can reset your password by verifying your identity on this device. Anyone who knows the device passcode or password can do this.';

  @override
  String get protectRecoveryReason =>
      'Verify your identity to reset your Denoti password.';

  @override
  String get protectRecoveryFailed =>
      'Couldn’t verify your identity. Check your device’s security settings.';

  @override
  String get protectError =>
      'Couldn’t check your protection settings. Try again.';

  @override
  String get protectShow => 'Show password';

  @override
  String get protectHide => 'Hide password';

  @override
  String get protectBiometrics => 'Biometrics';

  @override
  String protectBiometricLogin(String method) {
    return 'Unlock with $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Enter your app password or use $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Next time you open your journal, enter your new password or use $method.';
  }

  @override
  String get myDay => 'My day';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get moodTitle => 'How was your day?';

  @override
  String get mood1 => 'Very bad';

  @override
  String get mood2 => 'Bad';

  @override
  String get mood3 => 'Okay';

  @override
  String get mood4 => 'Good';

  @override
  String get mood5 => 'Great';

  @override
  String get note => 'My note';

  @override
  String get noteHint => 'What stood out today?';

  @override
  String get save => 'Save';

  @override
  String get saveError => 'Couldn’t save. Try again.';

  @override
  String get readError =>
      'Couldn’t read your entries. They’re still on this device.';

  @override
  String get retry => 'Try again';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLocalOnly => 'Theme on this device only';

  @override
  String get themeLocalHint => 'Turn off to restore the latest account theme.';

  @override
  String get themeSharedHint =>
      'Your theme is shared. Turn on to keep the current theme here.';

  @override
  String get themeOrbit => 'Orbit';

  @override
  String get themePorcelain => 'Porcelain';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Afterglow';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standard';

  @override
  String get themeHoliday => 'Holidays';

  @override
  String themeBase(String name) {
    return 'Base theme · $name';
  }

  @override
  String themeActive(String name) {
    return 'Now · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '“$name” returns on $date';
  }

  @override
  String themeUntil(String date) {
    return 'Through $date';
  }

  @override
  String get holidayEnabled => 'Change theme for holidays';

  @override
  String get holidayHint => '7 days before and 7 days after each holiday';

  @override
  String get holidayCalendar => 'Holiday calendar';

  @override
  String get holidayAutomatic => 'Automatic';

  @override
  String get holidayInternational => 'International holidays';

  @override
  String holidayDeviceRegion(String name) {
    return 'Device region · $name';
  }

  @override
  String get holidayLanguageHint => 'The app language won’t change';

  @override
  String get holidayRegionSearch => 'Country or region';

  @override
  String get holidayRegions => 'Countries and regions';

  @override
  String get holidayNow => 'Now';

  @override
  String get holidayUpNext => 'Next theme';

  @override
  String holidayFrom(String date, String name) {
    return 'From $date — $name';
  }

  @override
  String get holidayPreview => 'Preview';

  @override
  String get holidayPreviewAction => 'Preview theme';

  @override
  String get holidayPreviewTitle => 'Preview themes';

  @override
  String get holidayBrowse => 'All holidays';

  @override
  String get holidayCatalog => 'Holiday themes';

  @override
  String get holidayPreviewHint => 'Previewing won’t change your base theme';

  @override
  String get holidaySearch => 'Holiday name';

  @override
  String get holidayEndPreview => 'End preview';

  @override
  String get holidayDisable => 'Turn off holiday themes';

  @override
  String get holidayEmpty => 'No holiday themes yet';

  @override
  String get holidayEmptyHint =>
      'You’ll be able to turn on automatic switching when the first themes arrive.';

  @override
  String get holidayBackToStandard => 'Back to standard themes';

  @override
  String get holidayNoResults => 'No matches';

  @override
  String get holidayNoUpcoming => 'No upcoming changes';

  @override
  String get holidayLocalHint => 'Themes and calendar saved on this device';

  @override
  String get holidaySharedHint =>
      'Themes and the holiday calendar sync across compatible devices';

  @override
  String get holidayNewYear => 'New Year';

  @override
  String get holidayChristmas => 'Christmas';

  @override
  String get holidayEaster => 'Easter';

  @override
  String get holidayValentinesDay => 'Valentine’s Day';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Labour Day';

  @override
  String get holidayPolandConstitution => 'Polish Constitution Day';

  @override
  String get holidayVyshyvanka => 'Vyshyvanka Day';

  @override
  String get holidayUkraineConstitution => 'Constitution Day of Ukraine';

  @override
  String get holidayUkraineIndependence => 'Independence Day of Ukraine';

  @override
  String get holidaySaintNicholas => 'Saint Nicholas Day';

  @override
  String get holidaySpringFestival => 'Spring Festival';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Eid al-Fitr';

  @override
  String get holidayEidAlAdha => 'Eid al-Adha';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Thanksgiving';

  @override
  String get holidayCanadaDay => 'Canada Day';

  @override
  String get holidayUsIndependence => 'U.S. Independence Day';

  @override
  String get holidayQuebecNationalDay => 'Quebec National Day';

  @override
  String get holidayBastilleDay => 'French National Day';

  @override
  String get holidayKingsDay => 'King’s Day';

  @override
  String get holidayBelgiumNationalDay => 'Belgian National Day';

  @override
  String get holidayGermanUnity => 'German Unity Day';

  @override
  String get holidayPolandIndependence => 'Polish Independence Day';

  @override
  String get holidayItalyRepublic => 'Italian Republic Day';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Three Kings Day';

  @override
  String get holidaySpainNationalDay => 'National Day of Spain';

  @override
  String get holidayPortugalFreedom => 'Freedom Day';

  @override
  String get holidayPortugalDay => 'Portugal Day';

  @override
  String get holidayBrazilCarnival => 'Brazilian Carnival';

  @override
  String get holidayBrazilIndependence => 'Brazilian Independence Day';

  @override
  String get holidayMexicoIndependence => 'Mexican Independence Day';

  @override
  String get holidayDayOfTheDead => 'Day of the Dead';

  @override
  String get holidayLanternFestival => 'Lantern Festival';

  @override
  String get holidayDragonBoat => 'Dragon Boat Festival';

  @override
  String get holidayMidAutumn => 'Mid-Autumn Festival';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Greenery Day';

  @override
  String get holidayChildrensDay => 'Children’s Day';

  @override
  String get holidayMarineDay => 'Marine Day';

  @override
  String get holidayMountainDay => 'Mountain Day';

  @override
  String get holidayHangulDay => 'Hangul Day';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Vietnamese Independence Day';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Indian Republic Day';

  @override
  String get holidayIndiaIndependence => 'Indian Independence Day';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Bengali New Year';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence => 'Indonesian Independence Day';

  @override
  String get holidayBangladeshIndependence => 'Bangladeshi Independence Day';

  @override
  String get holidayUaeUnion => 'UAE Union Day';

  @override
  String get holidayShamElNessim => 'Sham El-Nessim';

  @override
  String get holidayTurkeyChildren => 'National Sovereignty and Children’s Day';

  @override
  String get holidayTurkeyRepublic => 'Turkish Republic Day';

  @override
  String get holidaySaintDavid => 'Saint David’s Day';

  @override
  String get holidaySaintGeorge => 'Saint George’s Day';

  @override
  String get holidayWomensDay => 'International Women’s Day';

  @override
  String get holidaySaintPatrick => 'Saint Patrick’s Day';

  @override
  String get holidayAprilFools => 'April Fools’ Day';

  @override
  String get holidayInternationalCatDay => 'International Cat Day';

  @override
  String get holidayInternationalDogDay => 'International Dog Day';

  @override
  String get holidayWorldTourismDay => 'World Tourism Day';

  @override
  String get holidayInternationalCoffeeDay => 'International Coffee Day';

  @override
  String get holidayInternationalMusicDay => 'International Music Day';

  @override
  String get holidayWorldSmileDay => 'World Smile Day';

  @override
  String get holidayWorldAnimalDay => 'World Animal Day';

  @override
  String get holidayWorldKindnessDay => 'World Kindness Day';

  @override
  String get holidayInternationalMensDay => 'International Men’s Day';

  @override
  String get holidayInternationalHappinessDay =>
      'International Day of Happiness';

  @override
  String get holidayWorldHealthDay => 'World Health Day';

  @override
  String get holidayEarthDay => 'Earth Day';

  @override
  String get holidayWorldBookDay => 'World Book Day';

  @override
  String get holidayMothersDay => 'Mother’s Day';

  @override
  String get holidayInternationalFamilyDay => 'International Day of Families';

  @override
  String get holidayWorldOceansDay => 'World Oceans Day';

  @override
  String get holidayFathersDay => 'Father’s Day';

  @override
  String get holidayInternationalYogaDay => 'International Day of Yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'International Day of Friendship';

  @override
  String get holidayInternationalPeaceDay => 'International Day of Peace';

  @override
  String get holidayWorldMentalHealthDay => 'World Mental Health Day';

  @override
  String get holidayWorldChildrensDay => 'World Children’s Day';

  @override
  String get holidayWorldMeditationDay => 'World Meditation Day';

  @override
  String get holidayUkraineUnity => 'Unity Day of Ukraine';

  @override
  String get holidayUkraineTrinity => 'Pentecost';

  @override
  String get holidayIvanKupala => 'Ivan Kupala';

  @override
  String get holidayUkraineStatehood => 'Ukrainian Statehood Day';

  @override
  String get holidayUkraineFlag => 'National Flag Day of Ukraine';

  @override
  String get holidayUkraineDefenders => 'Defenders of Ukraine Day';

  @override
  String get holidayUkraineArmedForces => 'Armed Forces Day of Ukraine';

  @override
  String get holidayBirthday => 'Birthday';

  @override
  String get holidayBirthdaySet => 'Set date';

  @override
  String get holidayBirthdayHint =>
      'Only the month and day are saved. The theme appears on this device only on your birthday.';

  @override
  String get holidayBirthdayRemove => 'Remove date';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'System language';

  @override
  String get languageSyncHint =>
      'Language syncs across your account. With “System language”, each device uses its own language.';

  @override
  String get searchLanguage => 'Find a language';

  @override
  String get noResults => 'No languages found';

  @override
  String get preferences => 'Preferences';

  @override
  String get localOnly => 'Only on this device';

  @override
  String get monthEmpty => 'No entries this month';

  @override
  String get weekEmpty => 'Add your first entry to see your stats.';

  @override
  String get entries => 'Entries';

  @override
  String get lastWeek => 'Last 7 days';

  @override
  String get averageMood => 'Average mood';

  @override
  String get mood => 'Mood';

  @override
  String get notes => 'Notes';

  @override
  String get noEntry => 'No entry for this day';

  @override
  String get editDay => 'Open in Day';

  @override
  String get statsAllTime => 'All time';

  @override
  String get statsCustomDates => 'Custom dates';

  @override
  String get statsEmptyRange => 'No data for these dates';

  @override
  String get statsCompare => 'Compare with previous period';

  @override
  String get statsReset => 'Reset';

  @override
  String get statsAreas => 'Areas';

  @override
  String get statsMyAi => 'My AI';

  @override
  String get statsCards => 'Customize metrics';

  @override
  String get statsByArea => 'Metrics by area';

  @override
  String get statsCompletedDaily => 'Completed by day';

  @override
  String get statsRemaining => 'Remaining';

  @override
  String get statsMultiHint =>
      'Tap a name for one area or check multiple areas.';

  @override
  String get statsSeparate => 'Focus and timer hours are counted separately.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maximum';

  @override
  String get statsDaily => 'By day';

  @override
  String get statsSavedTimers => 'Saved timer time';

  @override
  String get statsTimerHint =>
      'Completing a task pauses its timers and keeps the time tracked.';

  @override
  String get statsShortGoals => 'Goals';

  @override
  String get statsShortFocus => 'Focus';

  @override
  String get statsShortMeetings => 'Meetings';

  @override
  String get statsAiIntro =>
      'Choose a period, areas and metrics. Preview the report, then copy it with the prompt and paste it into your AI chat.';

  @override
  String get statsAiPrompt =>
      'This is a report from my Denoti journal. Reply in English. Use only the data shown. If I included a question, answer it first. Highlight patterns, compare periods when available and suggest two practical next steps. Point out gaps and don’t treat missing values as zero.';

  @override
  String get statsAiNoteCount => 'Number of notes';

  @override
  String get statsAiDaysWithData => 'Only days with data';

  @override
  String get statsAiWeeklyGoals => 'Weekly goals';

  @override
  String get statsAiSummary => 'Summary';

  @override
  String get statsAiMetrics => 'Include in report';

  @override
  String get statsAiQuestion => 'Question for AI';

  @override
  String get statsAiTemplates => 'Question templates';

  @override
  String get statsAiPatterns => 'Find patterns';

  @override
  String get statsAiCompare => 'Compare periods';

  @override
  String get statsAiPlan => 'Suggest a plan';

  @override
  String get statsAiNoQuestion => 'No question';

  @override
  String get statsAiExcluded => 'Excluded from the report';

  @override
  String get statsAiPrivate =>
      'Entry and note text, attachments, task and custom area names, private trackers, Apple Health data, screen time and calendar events. Only heart ratings are included for Relationships.';

  @override
  String get statsAiOpen => 'Preview report';

  @override
  String get statsAiPreview => 'Preview';

  @override
  String get statsAiMissing => '—  No value for this day';

  @override
  String get statsAiSelect => 'Choose at least one metric';

  @override
  String get statsAiNoData => 'No data to report';

  @override
  String get statsAiCopied => 'Report copied';

  @override
  String get statsAiFailed => 'Could not share the report. Try another option.';

  @override
  String get statsOverview => 'Overview';

  @override
  String get calendarAll => 'All areas';

  @override
  String get calendarDots => 'Dots';

  @override
  String get calendarScores => 'Scores';

  @override
  String get calendarFaces => 'Faces';

  @override
  String get calendarFilter => 'Area';

  @override
  String get calendarFilterHint => 'What should appear below each date?';

  @override
  String get calendarMood => 'Daily mood';

  @override
  String get calendarUnrated => 'Unrated';

  @override
  String get calendarAreaEmpty => 'No entry for this area on this day';

  @override
  String get calendarDotsHint => 'A dot marks a day with an entry.';

  @override
  String get calendarHeartHint => 'The heart shows the rating for the day.';

  @override
  String get calendarAreaScore => 'Area rating';

  @override
  String get calendarDayDetails => 'Daily entry';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get dataInfo => 'Your journal';

  @override
  String get recentEntries => 'Recent entries';

  @override
  String get back => 'Back';

  @override
  String get noMood => 'Mood not set';

  @override
  String get editLanguage => 'Change language';

  @override
  String get migrationWarning =>
      'Some older entries couldn’t be imported. The originals are still on this device.';

  @override
  String get done => 'Done';

  @override
  String get areas => 'Life areas';

  @override
  String get manageAreas => 'Manage areas';

  @override
  String get manage => 'Manage';

  @override
  String get addArea => 'Add area';

  @override
  String get editArea => 'Edit area';

  @override
  String get areaName => 'Name';

  @override
  String get areaExample => 'For example, reading';

  @override
  String get areaScale => 'Rating scale';

  @override
  String get faces => 'Faces';

  @override
  String get points => 'Points 1–5';

  @override
  String get hearts => 'Hearts';

  @override
  String get heartLow => 'Difficult';

  @override
  String get heartHigh => 'Together';

  @override
  String get scaleHint =>
      'New ratings will use this scale. Past ratings keep their original scale.';

  @override
  String get metricName => 'Extra number field';

  @override
  String get metricExample => 'For example, pages';

  @override
  String get unit => 'Unit';

  @override
  String get showInJournal => 'Show in journal';

  @override
  String get saveArea => 'Save area';

  @override
  String get emptyName => 'Enter a name';

  @override
  String get duplicateName => 'This name is already taken';

  @override
  String get hidden => 'Hidden';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String get work => 'Work';

  @override
  String get sport => 'Exercise';

  @override
  String get love => 'Relationships';

  @override
  String get sleep => 'Sleep';

  @override
  String get duration => 'Duration';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get walk => 'Walk';

  @override
  String get draft => 'Draft';

  @override
  String get savedState => 'Saved';

  @override
  String get dayEdit => 'Edit';

  @override
  String get dayDiscard => 'Discard changes';

  @override
  String get dayDiscardTitle => 'Discard this draft?';

  @override
  String get dayDiscardHint =>
      'Unsaved changes for this day will be lost. Any saved entry will stay intact.';

  @override
  String get dayDelete => 'Delete entry';

  @override
  String dayDeleteTitle(String date) {
    return 'Delete the entry for $date?';
  }

  @override
  String get dayDeleteHint =>
      'This removes the mood, journal text, area ratings and comments, and draft for this day. Linked notes and tracker history stay intact. You can’t undo this action.';

  @override
  String get dayDeleted => 'Entry deleted';

  @override
  String get dayDraftError => 'Couldn’t save the draft on this device.';

  @override
  String get dayInvalidFields => 'Check the values in the area fields';

  @override
  String get dayDeleteError => 'Couldn’t delete the entry. Try again.';

  @override
  String get dayActions => 'Entry actions';

  @override
  String get dayReadOnly => 'View only';

  @override
  String get dayOlderDrafts => 'Older drafts';

  @override
  String get dayReadOnlyHint =>
      'You can edit today and the five previous days.';

  @override
  String get dayGoalAdd => 'Add a goal';

  @override
  String get dayGoalHint => 'For example, walk three times a week.';

  @override
  String get dayGoalWalk => 'Walk more';

  @override
  String get dayGoalWork => 'Write a work note';

  @override
  String get dayGoalFrequency => 'Days per week';

  @override
  String get dayGoalMinutes => 'Minimum walk duration';

  @override
  String get dayGoalSave => 'Save goal';

  @override
  String get dayGoalEdit => 'Edit goal';

  @override
  String get dayGoalRemove => 'Delete goal';

  @override
  String get dayGoalRule => 'Only saved entries for this week count.';

  @override
  String get dayGoalError => 'Couldn’t update the goal. Try again.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count of $target';
  }

  @override
  String get dayGoalWeek => 'Weekly goal';

  @override
  String get areaNote => 'Note';

  @override
  String get invalidNumber => 'Enter a whole number';

  @override
  String get manageHint =>
      'Tap an area to edit it. Drag the handle to reorder.';

  @override
  String get removeArea => 'Remove area';

  @override
  String get removeAreaHint =>
      'Past entries will stay. You can restore this area from “Add area”.';

  @override
  String get removeCycleHint => 'Cycle reminders will also be turned off.';

  @override
  String get removeLoveHint => 'The counter will turn off.';

  @override
  String get dragArea => 'Drag to reorder';

  @override
  String get areaTemplates => 'Built-in areas';

  @override
  String get restoreArea => 'Restore area';

  @override
  String get customArea => 'Custom area';

  @override
  String get removedAreas => 'Removed areas';

  @override
  String get activeArea => 'Already added';

  @override
  String get enableArea => 'Add to journal';

  @override
  String get privateTrackers => 'Trackers';

  @override
  String get privacyHint =>
      'When sync is on, verified devices share counter settings and daily counts. Cycle data stays on this device.';

  @override
  String get emojiCounter => 'Counter';

  @override
  String get counterHint => 'Choose an emoji for the counter in Relationships.';

  @override
  String get counterStats => 'Counter history';

  @override
  String get counterUp => 'Add one';

  @override
  String get counterDown => 'Subtract one';

  @override
  String get activeDays => 'Active days';

  @override
  String get totalCount => 'Total';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get withEvents => 'Days with events';

  @override
  String get withoutEvents => 'Other recorded days';

  @override
  String get noEvents => 'No saved events for this period';

  @override
  String get cycle => 'Cycle';

  @override
  String get cycleDay => 'Cycle day';

  @override
  String get periodDay => 'Day of period';

  @override
  String get estimatedStart => 'Estimated next start';

  @override
  String get estimateHint =>
      'Dates are approximate. Do not use them for contraception.';

  @override
  String get periodStart => 'Start period';

  @override
  String get periodEnd => 'End period';

  @override
  String get periodHistory => 'Period calendar';

  @override
  String get periodOverlap =>
      'Check the dates. Periods cannot overlap or start in the future.';

  @override
  String get flow => 'Flow';

  @override
  String get lightFlow => 'Light';

  @override
  String get mediumFlow => 'Medium';

  @override
  String get heavyFlow => 'Heavy';

  @override
  String get feeling => 'How you feel';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get pain => 'Pain';

  @override
  String get tired => 'Fatigue';

  @override
  String get bloating => 'Bloating';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get cycleDayHint =>
      'Details are saved automatically with the day’s entry.';

  @override
  String get addPeriod => 'Add period';

  @override
  String get editPeriod => 'Edit dates';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'Last day';

  @override
  String get ongoing => 'Ongoing';

  @override
  String get removePeriod => 'Delete dates';

  @override
  String get removePeriodHint =>
      'Only the dates will be deleted. Daily details will stay.';

  @override
  String get noPeriods =>
      'Add the dates of your last period to start tracking.';

  @override
  String get cycleLength => 'Cycle length';

  @override
  String get periodLength => 'Period length';

  @override
  String get daysUnit => 'days';

  @override
  String get optional => 'Optional';

  @override
  String get cycleHint =>
      'Enter your usual lengths in days if known. After three full cycles, estimates use your recent history.';

  @override
  String get reminder => 'Private reminder';

  @override
  String get reminderHint =>
      'On the estimated start date, without personal details.';

  @override
  String get reminderBody => 'Take a moment for yourself.';

  @override
  String get reminderError =>
      'Couldn’t set the reminder. Check notification permissions.';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get lengthError =>
      'Use whole days. Period length cannot exceed cycle length.';

  @override
  String get cycleDetails => 'Daily check-ins';

  @override
  String get areaIconTitle => 'Area icon';

  @override
  String get areaQuestionLabel => 'Note prompt';

  @override
  String get areaQuestionHint => 'What stood out?';

  @override
  String get areaWorkPrompt => 'What went well today?';

  @override
  String get areaSportPrompt => 'How was your workout?';

  @override
  String get areaLovePrompt => 'What brought us closer today?';

  @override
  String get areaSleepPrompt => 'How did you sleep?';

  @override
  String get areaPreviewTitle => 'Journal card preview';

  @override
  String get areaCreate => 'Create area';

  @override
  String get areaCreated => 'Area added';

  @override
  String get areaFieldsTitle => 'Daily fields';

  @override
  String get areaAddField => 'Add field';

  @override
  String get areaEditField => 'Edit field';

  @override
  String get areaRemoveField => 'Remove field';

  @override
  String get areaRemoveFieldHint =>
      'This field will no longer appear in new entries. Previous answers will be kept.';

  @override
  String get areaFieldName => 'Field name';

  @override
  String get areaFieldDuplicate => 'A field with this name already exists';

  @override
  String get areaFieldKind => 'Answer type';

  @override
  String get areaFieldNumber => 'Number';

  @override
  String get areaFieldText => 'Text';

  @override
  String get areaFieldYesNo => 'Yes or no';

  @override
  String get areaYes => 'Yes';

  @override
  String get areaNo => 'No';

  @override
  String get areaFocus => 'Focus time';

  @override
  String get areaMeetings => 'Meetings';

  @override
  String get areaDistance => 'Distance';

  @override
  String get areaTogether => 'Time together';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Expand note';

  @override
  String get areaApplyNote => 'Back to daily entry';

  @override
  String get areaDecimalHint =>
      'Enter a number from 0 to 999999 with up to three decimal places.';

  @override
  String get areaNoteLimit => 'Up to 2,000 characters';

  @override
  String get areaPreviousField => 'Field from a previous entry';

  @override
  String get areaAnswerHint => 'Your answer';

  @override
  String get areaFieldSample => 'Journal preview';

  @override
  String get areaFieldOptional => 'All fields are optional.';

  @override
  String get areaFieldAdded => 'Field added';

  @override
  String get areaGood => 'Good';

  @override
  String get cycleNoEstimate =>
      'Add a start date and your usual cycle length, or log four start dates for an estimate.';

  @override
  String get cycleMissed =>
      'The estimated date has passed. Add any missing dates to update the estimate.';

  @override
  String get cycleOpen => 'Add the last day when the period ends.';

  @override
  String get privateOnly =>
      'Saved separately from the journal. This won’t change the day’s other entries.';

  @override
  String get editCheckIn => 'Edit daily details';

  @override
  String get privateDraft => 'Includes your unsaved changes for this date.';

  @override
  String get privateNoData => 'No marks on this date';

  @override
  String get editCounter => 'Edit count';

  @override
  String get privateCounterHint =>
      'Pick a date to add or edit events. Set the count to zero to remove the mark.';

  @override
  String get privateRestore =>
      'Turn the tracker back on to see your history. Reminders stay off until you enable them again.';

  @override
  String get privateCounterHidden =>
      'To see the counter in your day, show the Relationships area.';

  @override
  String get voiceTitle => 'Voice note';

  @override
  String get voiceStart => 'Start recording';

  @override
  String get voiceRecording => 'Recording';

  @override
  String get voicePaused => 'Recording paused';

  @override
  String get voiceResume => 'Resume recording';

  @override
  String get voicePause => 'Pause recording';

  @override
  String get voiceFinish => 'Finish recording';

  @override
  String get voicePlay => 'Listen to recording';

  @override
  String get voicePausePlay => 'Pause playback';

  @override
  String get voiceRedo => 'Record again';

  @override
  String get voiceHint =>
      'Audio sync requires separate consent. You can add text to your entry.';

  @override
  String get voicePermission =>
      'Allow microphone access for Denoti in system settings to record a voice note.';

  @override
  String get voiceInterrupted =>
      'Recording interrupted. Check the audio before continuing.';

  @override
  String get voiceTooShort => 'Recording too short. Try again.';

  @override
  String get voiceLimit => 'Recording limit reached (10 minutes).';

  @override
  String get voiceUnavailable =>
      'No microphone available. Check the input device.';

  @override
  String get voiceError => 'Audio unavailable. Try again.';

  @override
  String get voiceDraftSaved => 'Voice recording saved to the day’s draft';

  @override
  String get mediaNoSpace => 'Not enough storage. Free up space and try again.';

  @override
  String get mediaAttach => 'Attach to entry';

  @override
  String get mediaDiscardTitle => 'Discard changes?';

  @override
  String get mediaDiscardHint =>
      'Unsaved changes to this attachment will be lost. Your entry will stay as it was.';

  @override
  String get mediaDiscard => 'Discard changes';

  @override
  String get inkTitle => 'Handwritten note';

  @override
  String get inkPen => 'Pen';

  @override
  String get inkEraser => 'Eraser';

  @override
  String get inkUndo => 'Undo';

  @override
  String get inkRedo => 'Redo';

  @override
  String get inkClear => 'Clear canvas';

  @override
  String get inkPreview => 'Preview';

  @override
  String get inkEdit => 'Edit drawing';

  @override
  String get inkHint =>
      'Write with a stylus, finger or mouse. Your note is saved as a drawing.';

  @override
  String get inkError => 'Couldn’t open the drawing.';

  @override
  String get inkColor => 'Pen color';

  @override
  String get inkSize => 'Stroke width';

  @override
  String get inkLimit =>
      'Drawing limit reached. Undo a stroke or clear the canvas.';

  @override
  String get mediaVoice => 'Voice';

  @override
  String get mediaInk => 'Handwriting';

  @override
  String get mediaRemove => 'Remove attachment';

  @override
  String get mediaRemoveHint => 'Other notes will stay.';

  @override
  String get mediaOpenError => 'Couldn’t open the attachment. Try again.';

  @override
  String get mediaMicUsage =>
      'Record a voice note to attach to your day. Audio sync requires separate consent.';

  @override
  String get voicePlaying => 'Playing';

  @override
  String get journalPromptTitle => 'Journal reminders';

  @override
  String get journalPromptQuestion => 'When should we remind you to write?';

  @override
  String get journalPromptBody => 'How was your day? Take a moment to write.';

  @override
  String get journalMorning => 'Morning';

  @override
  String get journalNoon => 'Lunchtime';

  @override
  String get journalEvening => 'Evening';

  @override
  String get journalCustomTime => 'Custom time';

  @override
  String get journalWeekdays => 'Days of the week';

  @override
  String get journalChooseDay => 'Choose at least one day of the week.';

  @override
  String get journalSkipSaved => 'Skip reminders after saving today’s entry';

  @override
  String get journalSameTime =>
      'If two times match, you’ll get just one notification.';

  @override
  String get journalCustomHint =>
      'You can combine a custom time with other reminders.';

  @override
  String get journalChooseTime => 'Choose the hour and minute.';

  @override
  String get journalPermissionHint =>
      'Allow notifications for Denoti to receive reminders.';

  @override
  String get journalTimeHint => 'You can choose more than one option.';

  @override
  String get journalChooseSlot => 'Choose a reminder time.';

  @override
  String get journalSavedToday => 'Today’s entry is already saved.';

  @override
  String get journalOtherReminders => 'Other reminders';

  @override
  String get goalsTitle => 'My goals';

  @override
  String get goalNew => 'New goal';

  @override
  String get goalCreate => 'Create goal';

  @override
  String get goalName => 'Goal name';

  @override
  String get goalArea => 'Life area';

  @override
  String get goalRuleTitle => 'How to make a day count';

  @override
  String get goalNoteRule =>
      'Write a note in the selected area. Only one entry per day counts.';

  @override
  String get goalWalkRule =>
      'Under Exercise, select Walk and enter the duration.';

  @override
  String get goalNoteDays => 'Days with a note';

  @override
  String get goalWalkFrom => 'Walks of at least';

  @override
  String get goalPrefs => 'What do you enjoy?';

  @override
  String get goalPark => 'Park';

  @override
  String get goalMusic => 'Music';

  @override
  String get goalFriends => 'Friends';

  @override
  String get goalPrefsHint => 'Your tips are based on these preferences.';

  @override
  String get goalRemindDays => 'Reminder days';

  @override
  String get goalRemindHint => 'You can make progress any day of the week.';

  @override
  String get goalAlertBody => 'Time to take a step toward your goal.';

  @override
  String get goalEnd => 'End goal';

  @override
  String get goalEndHint =>
      'Reminders will stop. Your progress for this week and past weeks will stay in your history.';

  @override
  String get goalEnded => 'Goal ended';

  @override
  String get goalAdded => 'Goal added';

  @override
  String get goalThisWeek => 'This week';

  @override
  String get goalLastWeek => 'Last week';

  @override
  String get goalEmpty => 'No active goals yet';

  @override
  String get goalEmptyHint =>
      'Choose an area and decide how many days a week you want to spend on it.';

  @override
  String get goalNoAreas =>
      'To create a goal, add or enable an area in Settings.';

  @override
  String get goalIdea => 'An idea for a new goal';

  @override
  String get goalWorkHint => 'Write down what you got done today.';

  @override
  String get goalParkHint => 'Take a familiar path through the park.';

  @override
  String get goalMusicHint => 'Put on your favorite music for your walk.';

  @override
  String get goalFriendsHint => 'Invite your friends for a walk.';

  @override
  String get goalCounted => 'Entries that counted';

  @override
  String get goalNoEntries => 'No entries have counted yet';

  @override
  String get goalReward => 'Your reward';

  @override
  String get goalRewardItems => 'Dawn theme and Waves sound';

  @override
  String get goalRewardHint =>
      'Your reward for reaching this goal has been saved. Customization options will be available later.';

  @override
  String get goalArchived => 'Past weeks are read-only.';

  @override
  String get goalHistoryEmpty => 'No goals last week';

  @override
  String get goalInactive => 'This area is hidden. Reminders are paused.';

  @override
  String get goalProgressTitle => 'Goal progress';

  @override
  String get goalOpenEntry => 'Open entry';

  @override
  String get goalCountedToday => 'Today already counts';

  @override
  String get calendarFirstTitle => 'Your entries will appear here';

  @override
  String get calendarFirstHint =>
      'Write your first entry. You can find it by date later.';

  @override
  String get calendarFirstAction => 'Write your first entry';

  @override
  String get calendarNoMatches =>
      'No entries for the selected area this month.';

  @override
  String get calendarClearFilter => 'Show all areas';

  @override
  String get calendarToday => 'Go to today';

  @override
  String get archiveWeek => 'Weekly stats';

  @override
  String get archiveWeekEmpty => 'No entries this week.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Rated days · $count of $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'You rated $count of $total days 4 or 5.';
  }

  @override
  String get statsViewEntries => 'View all entries';

  @override
  String get statsBestMonth => 'Best month';

  @override
  String get statsStreak => 'Longest streak (days)';

  @override
  String get statsUnrated => 'Entries without a rating';

  @override
  String get statsRatings => 'Ratings';

  @override
  String get statsPrevious => 'Previous period';

  @override
  String get statsNext => 'Next period';

  @override
  String get statsCurrent => 'Current period';

  @override
  String get statsPeriod => 'Overview period';

  @override
  String statsThrough(String date) {
    return 'Through $date';
  }

  @override
  String get statsYearEmpty => 'No entries this year';

  @override
  String get statsSample => 'Example · Weekly overview';

  @override
  String get statsStart => 'What lifts your mood?';

  @override
  String get statsHint =>
      'Rate your day and note what you did. After a few days, you’ll see when you felt better.';

  @override
  String get statsChange => 'Compared with the same weekdays last week';

  @override
  String get statsInsight => 'This week at a glance';

  @override
  String statsPeak(String score) {
    return 'Highest mood · $score out of 5';
  }

  @override
  String get statsNoRatings => 'Add a mood rating to see your average.';

  @override
  String get statsFieldSummary => 'Additional fields';

  @override
  String get statsAverage => 'Average';

  @override
  String get statsWalks => 'Walks';

  @override
  String get statsWalkTime => 'Time spent walking';

  @override
  String get statsTimedWalks => 'Walks with a duration';

  @override
  String get statsScaleNote => 'Only ratings on the same scale are compared.';

  @override
  String get statsNoAreaScore => 'No ratings for this area in this period.';

  @override
  String get statsRelated => 'Related entries';

  @override
  String get statsWalkMood => 'Walks and mood';

  @override
  String get statsWithWalk => 'Walk marked';

  @override
  String get statsNoWalkMark => 'No walk marked';

  @override
  String get statsWalkMissing =>
      'To compare, rate your mood on days with and without a walk marked.';

  @override
  String get statsWalkCaution =>
      'One week is too short to draw conclusions. You may also have walked on days without a mark.';

  @override
  String get statsLocalTip => 'Based on your entries · On this device';

  @override
  String statsWalkIdea(String minutes) {
    return 'How about a $minutes-minute walk? Rate your mood afterwards.';
  }

  @override
  String get statsWalkPlan => 'View walking plan';

  @override
  String get statsCreateWalk => 'Plan a walk';

  @override
  String get statsEnableSport => 'Enable the exercise area to plan a walk.';

  @override
  String get statsWalkDiff => 'Difference in average mood';

  @override
  String get statsRatedDays => 'Days with a rating';

  @override
  String get statsWalkDays => 'Days with a walk marked';

  @override
  String get statsLowest => 'Lowest mood rating';

  @override
  String get planWhenAlert => 'When to remind me';

  @override
  String get planAlertPast => 'The reminder time has passed.';

  @override
  String get planAlertMissing =>
      'This time doesn’t exist on that date because the clocks change.';

  @override
  String get planAlertNone => 'No upcoming notification for this task.';

  @override
  String get planAlertSkip => 'Save without a notification?';

  @override
  String get planAlertLater => 'Only future reminders will be scheduled.';

  @override
  String get planAlertFull =>
      'The notification queue is full. Open Denoti closer to the task date to refresh it.';

  @override
  String get planSaved => 'Task saved';

  @override
  String get planAlertScheduled => 'Notification scheduled';

  @override
  String get planAlertNotSet => 'Notification not scheduled';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minutes before';
  }

  @override
  String get planHourBefore => '1 hour before';

  @override
  String get repeatReminderMonth =>
      'If the date is missing, the reminder falls on the last day of that month. Later dates follow the original schedule.';

  @override
  String get repeatAlarmMonth =>
      'If the date is missing, the alarm rings on the last day of that month. Later dates follow the original schedule.';

  @override
  String get repeatTaskCount =>
      'Each scheduled task counts once, even if you skip it.';

  @override
  String get repeatReminderCount =>
      'Each reminder time counts separately. Pausing does not extend the schedule.';

  @override
  String get repeatAlarmCount =>
      'Each scheduled alarm counts once. Snoozing does not add a repeat.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Per day — $times · Scheduled days — $days';
  }

  @override
  String get repeatLastAlert => 'Last notification';

  @override
  String get repeatLastAlarm => 'Last alarm';

  @override
  String get soundRemoveFailed => 'Couldn’t remove the sound. Try again.';

  @override
  String get soundFromArea => 'Area sound';

  @override
  String get soundFromGroup => 'Group sound';

  @override
  String get soundForReminder => 'This reminder';

  @override
  String get scheduleStartHint => 'The schedule starts on this day.';

  @override
  String get scheduleEndTitle => 'End date';

  @override
  String get scheduleEndHint => 'The schedule includes this day.';

  @override
  String get scheduleChooseEnd => 'Select a date';

  @override
  String scheduleTaskAt(String time) {
    return 'Task at $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Choose a start date on or before the last day.';

  @override
  String get notesAllTab => 'All';

  @override
  String get notesFolders => 'Folders';

  @override
  String get notesFolder => 'Folder';

  @override
  String get notesFolderName => 'Folder name';

  @override
  String get notesUnfiled => 'Unfiled';

  @override
  String get notesMyFolders => 'My folders';

  @override
  String get notesByDate => 'By date';

  @override
  String get notesNewFolder => 'New folder';

  @override
  String get notesEditFolder => 'Edit folder';

  @override
  String get notesFolderColor => 'Folder color';

  @override
  String get notesMoveFolder => 'Move folder';

  @override
  String get notesMove => 'Move to folder';

  @override
  String get notesDeleteFolder => 'Delete folder?';

  @override
  String get notesDeleteFolderHint =>
      'Notes will move to Unfiled. Subfolders will move up one level.';

  @override
  String get notesSorting => 'Sort order';

  @override
  String get notesSortName => 'By name';

  @override
  String get notesSortChanged => 'Last modified';

  @override
  String get notesSortNew => 'Newest first';

  @override
  String get notesSortOld => 'Oldest first';

  @override
  String get notesSortManual => 'Custom order';

  @override
  String get notesFolderSearch => 'Search folders';

  @override
  String get notesEmptyFolder => 'Empty folder';

  @override
  String get notesSubfolders => 'Subfolders';

  @override
  String get notesLinkDay => 'Link to day';

  @override
  String get notesCreate => 'Create note';

  @override
  String get notesEmptyTitle => 'Write down your first thought';

  @override
  String get notesEmptyBody => 'Start with a few words.';

  @override
  String get notesSearch => 'Search notes';

  @override
  String get notesPinned => 'Pinned';

  @override
  String get notesRecent => 'Recent';

  @override
  String get notesResults => 'Search results';

  @override
  String get notesNoResults => 'No notes found';

  @override
  String get notesClearSearch => 'Clear search';

  @override
  String get notesTitle => 'Title';

  @override
  String get notesBody => 'Write down your thought…';

  @override
  String get notesSaving => 'Saving…';

  @override
  String get notesSaveError =>
      'Couldn’t save the note. Your text is still here.';

  @override
  String get notesPin => 'Pin note';

  @override
  String get notesUnpin => 'Unpin note';

  @override
  String get notesDelete => 'Delete note';

  @override
  String get notesDeleteTitle => 'Delete this note?';

  @override
  String get notesDeleteBody =>
      'The note and its links will be deleted. Your journal and tasks will stay unchanged.';

  @override
  String get notesActionError => 'Couldn’t update notes. Try again.';

  @override
  String get notesEmptyError => 'Add a title or text to keep this note.';

  @override
  String get notesEdit => 'Edit note';

  @override
  String get noteLink => 'Link';

  @override
  String get noteLinkTitle => 'Link note';

  @override
  String get noteLinkHint => 'You can add multiple links.';

  @override
  String get noteUnlink => 'Unlink';

  @override
  String get noteLinkTask => 'Choose a task';

  @override
  String get noteLinkArea => 'Choose an area';

  @override
  String get noteLinkDay => 'Choose a day';

  @override
  String get noteLinkSeries => 'Entire series';

  @override
  String get noteLinkOnce => 'Only this occurrence';

  @override
  String get noteLinkDayHint =>
      'Linking a day won’t change its rating or stats.';

  @override
  String get noteLinkNoResults => 'No matches';

  @override
  String get notesForDay => 'Notes for the day';

  @override
  String get notesAll => 'All notes';

  @override
  String get notesLinkExisting => 'Link existing note';

  @override
  String get notesNoneForDay => 'No notes for this day yet';

  @override
  String get notesLinkEmpty => 'No other notes to link';

  @override
  String get notesUnlinkDayHint =>
      'The note will stay in your list. Its other links will remain intact.';

  @override
  String get notesForDayFilter => 'This day';

  @override
  String get notesForArea => 'Area notes';

  @override
  String get notesAllInArea => 'All in this area';

  @override
  String notesOnDate(String date) {
    return 'For $date';
  }

  @override
  String get notesNoneForArea => 'No notes in this area yet';

  @override
  String get notesNoneForAreaDay =>
      'No notes in this area for the selected day';

  @override
  String get notesUnlinkAreaHint =>
      'The note and its other links will stay intact.';

  @override
  String get notesInactiveArea =>
      'This area is hidden or deleted. Restore it in My day to link notes.';

  @override
  String get notesCreateHere => 'Create here';

  @override
  String get notesNoActiveAreas => 'Add an area in Day to link notes to it.';

  @override
  String get notesLinkAreaDay =>
      'The note will be linked to both the area and the selected day.';

  @override
  String get notesForTask => 'Task notes';

  @override
  String get notesThisOccurrence => 'This occurrence';

  @override
  String get notesNoneForTask => 'No notes for this task yet';

  @override
  String get notesNoneForOccurrence => 'No notes for this occurrence yet';

  @override
  String get notesNoneForSeries => 'No notes linked to the entire series yet';

  @override
  String get notesUnlinkTaskHint =>
      'The note and its other links will stay intact.';

  @override
  String get notesUnlinkSeriesHint =>
      'This note will no longer apply to the entire series. Links to individual occurrences will stay intact.';

  @override
  String get notesAttachSeriesHint =>
      'The note will be available for every occurrence of this task.';

  @override
  String get notesAttachOccurrenceHint =>
      'The note will be linked only to this occurrence.';

  @override
  String get notesTaskUnavailable => 'This occurrence is no longer available.';

  @override
  String get notesTaskCalendarHint =>
      'Choose a day when the task is scheduled.';

  @override
  String get notesTextMode => 'Text';

  @override
  String get notesReadMode => 'Read';

  @override
  String get notesFormatting => 'Formatting';

  @override
  String get notesPlain => 'Plain text';

  @override
  String get notesHeading => 'Heading';

  @override
  String get notesBold => 'Bold';

  @override
  String get notesItalic => 'Italic';

  @override
  String get notesBullets => 'Bulleted list';

  @override
  String get notesNumbered => 'Numbered list';

  @override
  String get notesChecklist => 'Checklist';

  @override
  String get notesQuote => 'Quote';

  @override
  String get notesCode => 'Code';

  @override
  String get notesStrike => 'Strikethrough';

  @override
  String get notesLargerText => 'Enlarge text';

  @override
  String get notesNormalText => 'Normal text size';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get notesUndo => 'Undo';

  @override
  String get notesRedo => 'Redo';

  @override
  String get notesImportFile => 'Import .md';

  @override
  String get notesExportFile => 'Save .md';

  @override
  String get notesFilePreview => 'Read only';

  @override
  String get notesFileCopyHint =>
      'Denoti will add a copy. The original file will stay unchanged.';

  @override
  String get notesFileAdd => 'Add to notes';

  @override
  String get notesFileInvalid =>
      'Choose a UTF-8 text file with the .md or .markdown extension.';

  @override
  String get notesFileTooLarge => 'Choose a file up to 2 MB.';

  @override
  String get notesFileEmpty => 'The file contains no text.';

  @override
  String get notesFileReadError => 'Couldn’t read the file.';

  @override
  String get notesFileChooseAnother => 'Choose another file';

  @override
  String get notesFileWriteError =>
      'Couldn’t save the file. Choose another location or try again.';

  @override
  String get notesFileSaved => 'File saved';

  @override
  String get notesFileExportTitle => 'Save as a file';

  @override
  String get notesFileExportHint =>
      'The file will contain only the title and text. Links will stay in Denoti. Your app password won’t protect the file.';

  @override
  String get notesFileBack => 'Back to note';

  @override
  String get notesFileName => 'File name';

  @override
  String get notesFileDuplicate =>
      'This note already exists. Continuing will create another copy.';

  @override
  String get notesFileUnsupported =>
      'File selection isn’t available on this device.';

  @override
  String get hideKeyboard => 'Hide keyboard';

  @override
  String get localDevice => 'Entries only on this device';

  @override
  String get settingsDevice => 'On this device';

  @override
  String get storagePrivacy =>
      'Entries are stored on this device. With your permission, Denoti syncs changes between verified devices using end-to-end encryption. The server deletes changes once the receiving device confirms it saved them or after 30 days, whichever comes first.';

  @override
  String get welcomeTasksDetail => 'One-time and recurring tasks.';

  @override
  String get subtaskList => 'Subtasks';

  @override
  String get subtaskAdd => 'Add subtask';

  @override
  String get subtaskEdit => 'Edit subtask';

  @override
  String get subtaskDetails => 'Description';

  @override
  String get subtaskClose => 'Complete subtask';

  @override
  String get subtaskRemoved => 'Subtask completed';

  @override
  String get areaCloseToday => 'Mark complete for this day';

  @override
  String get areaReopenToday => 'Mark incomplete';

  @override
  String get areaClosedToday => 'Area completed for this day';

  @override
  String get areaUndo => 'Undo';

  @override
  String get timerNotifications => 'Timer notifications';

  @override
  String get timerLockScreen => 'Show on Lock Screen';

  @override
  String get timerLockDenied =>
      'Allow Live Activities for Denoti in iPhone Settings.';

  @override
  String get timerLockFailed => 'Couldn’t show the timer on the Lock Screen.';

  @override
  String get timerNextTask => 'Next';

  @override
  String get timerPause => 'Pause';

  @override
  String get timerResume => 'Resume';

  @override
  String get timerEndedBody => 'Time’s up. Check the timer in Denoti.';

  @override
  String get buildLabel => 'Build';

  @override
  String get workTimer => 'Timer';

  @override
  String get workEndTime => 'End time';

  @override
  String get workTimerReset => 'Reset timer';

  @override
  String get workTimerResetHint =>
      'The timer and its elapsed time will be reset.';

  @override
  String get workTimerExpired => 'Time’s up';

  @override
  String get workTimerAlert => 'Notify when time is up';

  @override
  String get workTimerRunning => 'Running';

  @override
  String get subtaskClearConfirm => 'Complete this task and keep its subtasks?';

  @override
  String get workScheduleConfirm =>
      'Changing the schedule will remove some occurrences along with their timers and subtasks. Save changes?';

  @override
  String get healthIntegrations => 'Integrations';

  @override
  String get healthAutoImport => 'Automatically add to journal';

  @override
  String get healthAutoHint =>
      'Sleep duration and the type and duration of each workout update automatically, including for previous days. When sync is on, this information is shared with your trusted devices.';

  @override
  String get healthAutoRemove =>
      'Remove automatic totals for the categories you turned off from your journal and synced devices? Manual entries will remain.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Workouts';

  @override
  String get healthHint =>
      'Preview the selected data on this iPhone. Denoti won’t save it to your journal or send it to a server.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'In Health, go to your profile → Apps and Services → Connect. Allow Connect to write sleep and workout data. Keep Garmin Connect open while you sync your watch. In Denoti, allow access to read the data you select.';

  @override
  String get healthSourceReview =>
      'Return to Denoti. The open preview refreshes automatically. If two sources show the same workout, add it only once.';

  @override
  String get healthSources => 'Data sources';

  @override
  String get healthSourceSetup => 'How to connect apps';

  @override
  String get healthStravaGuide =>
      'In Strava, go to You → Settings → Manage Apps and Devices → Health. Tap + → Connect, allow Strava to write workout data and turn on Send to Health.';

  @override
  String get healthPolarGuide =>
      'In Polar Flow, go to More → General Settings and turn on Apple Health. Allow Polar Flow to write sleep and workout data. If no data appears, tap Sync Now.';

  @override
  String get healthOuraGuide =>
      'In the Oura menu, go to Settings → Data Sharing → Apple Health and turn on Connect to Health. Allow Oura to write workouts and sleep data, including sleep stages. Gen3 and newer rings require an active Oura membership.';

  @override
  String get healthSleepStages => 'Sleep stages';

  @override
  String get healthSleepCore => 'Light sleep';

  @override
  String get healthSleepDeep => 'Deep sleep';

  @override
  String get healthSleepREM => 'REM sleep';

  @override
  String get healthSleepUnspecified => 'Stage unspecified';

  @override
  String get healthAllSources => 'All sources';

  @override
  String get healthWorkoutDuplicate =>
      'Different sources may have recorded the same workout. Choose which record to add.';

  @override
  String get healthRead => 'Request access and preview';

  @override
  String get healthUnavailable => 'Apple Health is unavailable on this device.';

  @override
  String get healthEmpty => 'No records available';

  @override
  String get healthHelp =>
      'Check Denoti’s access in Health → Profile → Apps. You can still enter data manually.';

  @override
  String get healthError => 'Couldn’t read data. Try again.';

  @override
  String get healthCancelled => 'Request cancelled.';

  @override
  String get healthSleepWindow =>
      'Nighttime sleep counts toward the day you wake up. You can add naps separately.';

  @override
  String get healthOverlap =>
      'Overlapping workouts are excluded from the total.';

  @override
  String get healthWalking => 'Walking';

  @override
  String get healthRunning => 'Running';

  @override
  String get healthCycling => 'Cycling';

  @override
  String get healthSwimming => 'Swimming';

  @override
  String get healthOtherWorkout => 'Other workout';

  @override
  String get healthTotal => 'Total';

  @override
  String get healthPreview => 'Preview';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Strength training';

  @override
  String get healthHiking => 'Hiking';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'High-intensity intervals';

  @override
  String get healthElliptical => 'Elliptical';

  @override
  String get healthRowing => 'Rowing';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Add to day';

  @override
  String get healthSkip => 'Skip';

  @override
  String get healthAdded => 'Added to day';

  @override
  String get healthSkipped => 'Skipped';

  @override
  String get healthKeep => 'Keep manual entry';

  @override
  String get healthSeparate => 'Count separately';

  @override
  String get healthConflict => 'Already counted?';

  @override
  String get healthConflictHint =>
      'If this is a different workout, count it separately. Your entry and timer will stay unchanged.';

  @override
  String get healthManual => 'Manual entry';

  @override
  String get healthReplace => 'Replace the overlapping workout?';

  @override
  String get healthReplaceHint =>
      'Only the selected workout will count in the total.';

  @override
  String get healthShowSport => 'Show Exercise in My day';

  @override
  String get healthClear => 'Clear workout choices';

  @override
  String get healthClearHint =>
      'Remove all saved choices for this journal on this iPhone? Health records and manual entries will stay unchanged.';

  @override
  String get healthMissing =>
      'Some confirmed workouts are unavailable. Check your records and permissions in Apple Health.';

  @override
  String get healthClearDay => 'Clear choices for this day';

  @override
  String get healthClearDayHint =>
      'Clear workout choices for this day on this iPhone? Manual entries and Health data will stay unchanged.';

  @override
  String get healthWorkoutHint =>
      'Only confirmed workouts appear in Exercise on this iPhone. Your health data is never sent to the server.';

  @override
  String get healthFrom => 'From Apple Health';

  @override
  String get healthReview => 'Review workouts';

  @override
  String get healthNight => 'Nighttime sleep';

  @override
  String get healthNap => 'Nap';

  @override
  String get healthReviewSleep => 'Review sleep';

  @override
  String get healthSleepHint =>
      'Only confirmed records appear in Sleep on this iPhone. Your data stays on this device.';

  @override
  String get healthSleepManual =>
      'You already have a manual entry. Keep it or show Apple Health sleep separately. The time won’t count twice.';

  @override
  String get healthSleepSeparate => 'Show separately';

  @override
  String get healthSleepOverlap => 'Choose one source for each sleep period.';

  @override
  String get healthSleepReplace =>
      'Replace the selected source for this sleep period?';

  @override
  String get healthShowSleep => 'Show Sleep in My day';

  @override
  String get healthSleepMissing =>
      'Some sleep records are unavailable. Check your records and permissions in Apple Health.';

  @override
  String get healthClearSleep => 'Clear sleep choices';

  @override
  String get healthClearSleepDay => 'Clear sleep choices for this day';

  @override
  String get healthClearSleepHint =>
      'Clear sleep choices for this journal on this iPhone? Manual entries and Health data will stay unchanged.';

  @override
  String get healthClearSleepDayHint =>
      'Clear sleep choices for this day? Manual entries and Health data will stay unchanged.';

  @override
  String get healthAsNap => 'Mark as nap';

  @override
  String get healthAsNight => 'Mark as nighttime sleep';
}
