import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'strings_ar.dart';
import 'strings_bn.dart';
import 'strings_de.dart';
import 'strings_en.dart';
import 'strings_es.dart';
import 'strings_fr.dart';
import 'strings_hi.dart';
import 'strings_id.dart';
import 'strings_it.dart';
import 'strings_ja.dart';
import 'strings_ko.dart';
import 'strings_nl.dart';
import 'strings_pl.dart';
import 'strings_pt.dart';
import 'strings_ru.dart';
import 'strings_th.dart';
import 'strings_tr.dart';
import 'strings_uk.dart';
import 'strings_vi.dart';
import 'strings_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Strings
/// returned by `Strings.of(context)`.
///
/// Applications need to include `Strings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Strings.localizationsDelegates,
///   supportedLocales: Strings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Strings.supportedLocales
/// property.
abstract class Strings {
  Strings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Strings of(BuildContext context) {
    return Localizations.of<Strings>(context, Strings)!;
  }

  static const LocalizationsDelegate<Strings> delegate = _StringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'What makes your\nday better?'**
  String get welcomeTitle;

  /// No description provided for @welcomeJournal.
  ///
  /// In en, this message translates to:
  /// **'Mood and notes'**
  String get welcomeJournal;

  /// No description provided for @welcomeJournalDetail.
  ///
  /// In en, this message translates to:
  /// **'Rate work, exercise and relationships.'**
  String get welcomeJournalDetail;

  /// No description provided for @welcomePlans.
  ///
  /// In en, this message translates to:
  /// **'Recurring plans'**
  String get welcomePlans;

  /// No description provided for @welcomePlansDetail.
  ///
  /// In en, this message translates to:
  /// **'Tasks, reminders and alarms.'**
  String get welcomePlansDetail;

  /// No description provided for @welcomeStats.
  ///
  /// In en, this message translates to:
  /// **'Stats and calendar'**
  String get welcomeStats;

  /// No description provided for @welcomeStatsDetail.
  ///
  /// In en, this message translates to:
  /// **'See which days you felt better.'**
  String get welcomeStatsDetail;

  /// No description provided for @localPhone.
  ///
  /// In en, this message translates to:
  /// **'Entries stay on your phone'**
  String get localPhone;

  /// No description provided for @localMac.
  ///
  /// In en, this message translates to:
  /// **'Entries stay on your Mac'**
  String get localMac;

  /// No description provided for @localDetail.
  ///
  /// In en, this message translates to:
  /// **'Free, no sign-up needed.'**
  String get localDetail;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync across devices'**
  String get sync;

  /// No description provided for @syncDetail.
  ///
  /// In en, this message translates to:
  /// **'Coming soon · \$5 a month'**
  String get syncDetail;

  /// No description provided for @syncPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The server keeps encrypted changes until delivery, for up to 30 days.'**
  String get syncPrivacy;

  /// No description provided for @syncOnlineOnly.
  ///
  /// In en, this message translates to:
  /// **'Both devices must be online at the same time. Changes stay on the device where you made them until the other device confirms receipt.'**
  String get syncOnlineOnly;

  /// No description provided for @syncConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please consent again to allow delayed delivery.'**
  String get syncConsentRequired;

  /// No description provided for @syncQueueConsent.
  ///
  /// In en, this message translates to:
  /// **'Enable delayed delivery'**
  String get syncQueueConsent;

  /// No description provided for @syncQueueTerms.
  ///
  /// In en, this message translates to:
  /// **'Denoti automatically receives changes when you open it, even if the other device is offline. Sync uses end-to-end encryption. Turning it off stops transfers. The server deletes changes it already received once the receiving device confirms it saved them or after 30 days, whichever comes first.'**
  String get syncQueueTerms;

  /// No description provided for @authTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get authTitle;

  /// No description provided for @authLocal.
  ///
  /// In en, this message translates to:
  /// **'Local mode'**
  String get authLocal;

  /// No description provided for @authLocalInfo.
  ///
  /// In en, this message translates to:
  /// **'When you sign in, Denoti automatically syncs saved history, edits and deletions across devices on the same account for categories selected on both. This includes daily counts and task links to Relationships if you enable those categories.'**
  String get authLocalInfo;

  /// No description provided for @authUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sign-in hasn’t been set up for this build yet.'**
  String get authUnavailable;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in without a Denoti password'**
  String get authSignIn;

  /// No description provided for @authEnter.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Denoti'**
  String get authEnter;

  /// No description provided for @authContinueWith.
  ///
  /// In en, this message translates to:
  /// **'Sign in with {provider}'**
  String authContinueWith(String provider);

  /// No description provided for @authConnected.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get authConnected;

  /// No description provided for @authMethods.
  ///
  /// In en, this message translates to:
  /// **'Sign-in methods'**
  String get authMethods;

  /// No description provided for @authCode.
  ///
  /// In en, this message translates to:
  /// **'One-time code'**
  String get authCode;

  /// No description provided for @authCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the 12-character code from the Denoti page in your browser and paste it here within 2 minutes.'**
  String get authCodeHint;

  /// No description provided for @authCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is invalid or expired. Start sign-in again.'**
  String get authCodeInvalid;

  /// No description provided for @authLink.
  ///
  /// In en, this message translates to:
  /// **'Add a sign-in method'**
  String get authLink;

  /// No description provided for @authConfirmLink.
  ///
  /// In en, this message translates to:
  /// **'Add this sign-in method to the current profile? Use only your own account.'**
  String get authConfirmLink;

  /// No description provided for @authConflict.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is already linked to another profile or has already been added.'**
  String get authConflict;

  /// No description provided for @authError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in. Try again.'**
  String get authError;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Sign in again.'**
  String get authSessionEnded;

  /// No description provided for @authSignOutError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t end the session on the server. Check your connection and try again.'**
  String get authSignOutError;

  /// No description provided for @trustTitle.
  ///
  /// In en, this message translates to:
  /// **'Trusted devices'**
  String get trustTitle;

  /// No description provided for @trustStart.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get trustStart;

  /// No description provided for @trustHere.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get trustHere;

  /// No description provided for @trustReady.
  ///
  /// In en, this message translates to:
  /// **'Trusted'**
  String get trustReady;

  /// No description provided for @trustRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh list'**
  String get trustRefresh;

  /// No description provided for @trustRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke access'**
  String get trustRevoke;

  /// No description provided for @trustRevokeHint.
  ///
  /// In en, this message translates to:
  /// **'This will sign the device out. Its local entries will stay on it. Sign in again on that device to reconnect.'**
  String get trustRevokeHint;

  /// No description provided for @trustReset.
  ///
  /// In en, this message translates to:
  /// **'Change device key'**
  String get trustReset;

  /// No description provided for @trustResetHint.
  ///
  /// In en, this message translates to:
  /// **'This will delete the current key and end the session. Sign in again to create a new key.'**
  String get trustResetHint;

  /// No description provided for @trustDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get trustDelete;

  /// No description provided for @trustDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your profile, sign-in methods and sessions on all devices. Your local entries will stay on your devices.'**
  String get trustDeleteHint;

  /// No description provided for @trustError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t verify access. Refresh the list and try again.'**
  String get trustError;

  /// No description provided for @trustUnlock.
  ///
  /// In en, this message translates to:
  /// **'Allow Keychain access'**
  String get trustUnlock;

  /// No description provided for @trustUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'To restore sign-in, let Denoti read your saved session from the macOS Keychain. Enter your password only in the system dialog.'**
  String get trustUnlockHint;

  /// No description provided for @syncAwaitingPair.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the same account on another device. Sync will start automatically.'**
  String get syncAwaitingPair;

  /// No description provided for @syncUpdateDevice.
  ///
  /// In en, this message translates to:
  /// **'Update and open Denoti on the other device.'**
  String get syncUpdateDevice;

  /// No description provided for @trustVaultError.
  ///
  /// In en, this message translates to:
  /// **'Secure storage is unavailable. Unlock your device and try again.'**
  String get trustVaultError;

  /// No description provided for @trustSignOutHint.
  ///
  /// In en, this message translates to:
  /// **'Signing out will delete this device’s key. Your local entries will stay on this device.'**
  String get trustSignOutHint;

  /// No description provided for @syncConflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicting changes'**
  String get syncConflicts;

  /// No description provided for @syncConflictHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which version to keep. Other fields will stay the same.'**
  String get syncConflictHint;

  /// No description provided for @syncNoConflicts.
  ///
  /// In en, this message translates to:
  /// **'All conflicts resolved.'**
  String get syncNoConflicts;

  /// No description provided for @syncQueue.
  ///
  /// In en, this message translates to:
  /// **'Awaiting delivery'**
  String get syncQueue;

  /// No description provided for @syncToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get syncToSend;

  /// No description provided for @syncOnServer.
  ///
  /// In en, this message translates to:
  /// **'On the server'**
  String get syncOnServer;

  /// No description provided for @syncNeedsChoice.
  ///
  /// In en, this message translates to:
  /// **'Needs a decision'**
  String get syncNeedsChoice;

  /// No description provided for @syncCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare versions'**
  String get syncCompare;

  /// No description provided for @syncDecideLater.
  ///
  /// In en, this message translates to:
  /// **'Decide later'**
  String get syncDecideLater;

  /// No description provided for @syncOtherDevice.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get syncOtherDevice;

  /// No description provided for @syncMergeManually.
  ///
  /// In en, this message translates to:
  /// **'Merge manually'**
  String get syncMergeManually;

  /// No description provided for @syncKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get syncKeepBoth;

  /// No description provided for @syncPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get syncPreview;

  /// No description provided for @syncOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get syncOriginal;

  /// No description provided for @syncCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get syncCopy;

  /// No description provided for @syncLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get syncLinks;

  /// No description provided for @syncNoLinks.
  ///
  /// In en, this message translates to:
  /// **'No links'**
  String get syncNoLinks;

  /// No description provided for @syncChoose.
  ///
  /// In en, this message translates to:
  /// **'Keep this version'**
  String get syncChoose;

  /// No description provided for @syncRemoved.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get syncRemoved;

  /// No description provided for @syncKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep entry'**
  String get syncKeep;

  /// No description provided for @syncCleared.
  ///
  /// In en, this message translates to:
  /// **'Clear field'**
  String get syncCleared;

  /// No description provided for @syncLocalVersion.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get syncLocalVersion;

  /// No description provided for @syncStale.
  ///
  /// In en, this message translates to:
  /// **'The entry has changed. Review the versions again.'**
  String get syncStale;

  /// No description provided for @syncAreaName.
  ///
  /// In en, this message translates to:
  /// **'Area name'**
  String get syncAreaName;

  /// No description provided for @syncAreaIcon.
  ///
  /// In en, this message translates to:
  /// **'Area icon'**
  String get syncAreaIcon;

  /// No description provided for @syncAreaQuestion.
  ///
  /// In en, this message translates to:
  /// **'Area question'**
  String get syncAreaQuestion;

  /// No description provided for @syncCounterValue.
  ///
  /// In en, this message translates to:
  /// **'Daily counter value'**
  String get syncCounterValue;

  /// No description provided for @syncRelationshipLink.
  ///
  /// In en, this message translates to:
  /// **'Task link to Relationships'**
  String get syncRelationshipLink;

  /// No description provided for @syncEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get syncEntry;

  /// No description provided for @syncQueueHint.
  ///
  /// In en, this message translates to:
  /// **'Changes stay in this device’s queue until each receiving device confirms it saved them. With delayed delivery enabled, the server keeps encrypted changes for up to 30 days.'**
  String get syncQueueHint;

  /// No description provided for @syncStart.
  ///
  /// In en, this message translates to:
  /// **'Enable sync'**
  String get syncStart;

  /// No description provided for @syncScope.
  ///
  /// In en, this message translates to:
  /// **'Verified devices will sync saved history, new entries, edits and deletions only for categories enabled on both devices. These can include your counter settings, daily counts and task links to Relationships.'**
  String get syncScope;

  /// No description provided for @syncCategories.
  ///
  /// In en, this message translates to:
  /// **'Sync categories'**
  String get syncCategories;

  /// No description provided for @syncCategoriesHint.
  ///
  /// In en, this message translates to:
  /// **'Your choices apply to this device. Saved history, new entries, edits and deletions sync only for categories enabled on both devices. Turning off a category also turns off any categories that depend on it. Local data stays on this device. Enable attachments separately.'**
  String get syncCategoriesHint;

  /// No description provided for @syncRequires.
  ///
  /// In en, this message translates to:
  /// **'First enable {categories}'**
  String syncRequires(String categories);

  /// No description provided for @syncCatDay.
  ///
  /// In en, this message translates to:
  /// **'Daily mood and text'**
  String get syncCatDay;

  /// No description provided for @syncCatAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas, fields and order'**
  String get syncCatAreas;

  /// No description provided for @syncCatEntries.
  ///
  /// In en, this message translates to:
  /// **'Area entries and ratings'**
  String get syncCatEntries;

  /// No description provided for @syncCatPlans.
  ///
  /// In en, this message translates to:
  /// **'Tasks, repeats and subtasks'**
  String get syncCatPlans;

  /// No description provided for @syncCatNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes and links'**
  String get syncCatNotes;

  /// No description provided for @syncCatTimers.
  ///
  /// In en, this message translates to:
  /// **'Timers'**
  String get syncCatTimers;

  /// No description provided for @syncCatGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals and rewards'**
  String get syncCatGoals;

  /// No description provided for @syncCatReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders and alerts'**
  String get syncCatReminders;

  /// No description provided for @syncCatAlarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get syncCatAlarms;

  /// No description provided for @syncCatCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter and daily counts'**
  String get syncCatCounter;

  /// No description provided for @syncCatRelationships.
  ///
  /// In en, this message translates to:
  /// **'Task links to Relationships'**
  String get syncCatRelationships;

  /// No description provided for @syncCatRules.
  ///
  /// In en, this message translates to:
  /// **'App time limit rules'**
  String get syncCatRules;

  /// No description provided for @syncCatPreferences.
  ///
  /// In en, this message translates to:
  /// **'Language, theme and statistics cards'**
  String get syncCatPreferences;

  /// No description provided for @syncAttachments.
  ///
  /// In en, this message translates to:
  /// **'Voice notes and drawings'**
  String get syncAttachments;

  /// No description provided for @syncAttachmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Turn this on separately on both compatible devices.'**
  String get syncAttachmentsHint;

  /// No description provided for @syncAttachmentsConsent.
  ///
  /// In en, this message translates to:
  /// **'Verified devices will sync voice notes and drawings from all saved days, including past entries, edits and deletions. Drafts and files over 5 MiB stay here. Turning this off keeps your saved copies.'**
  String get syncAttachmentsConsent;

  /// No description provided for @syncAttachmentsLarge.
  ///
  /// In en, this message translates to:
  /// **'Local files over 5 MiB'**
  String get syncAttachmentsLarge;

  /// No description provided for @syncAttachmentKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep attachment'**
  String get syncAttachmentKeep;

  /// No description provided for @syncExcluded.
  ///
  /// In en, this message translates to:
  /// **'Notes and other entries in Relationships, cycle data, drafts, health data and security settings stay on this device. Voice notes and drawings require separate consent.'**
  String get syncExcluded;

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get syncWaiting;

  /// No description provided for @syncSending.
  ///
  /// In en, this message translates to:
  /// **'Sending changes…'**
  String get syncSending;

  /// No description provided for @syncOnline.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get syncOnline;

  /// No description provided for @syncRetrying.
  ///
  /// In en, this message translates to:
  /// **'Will retry automatically'**
  String get syncRetrying;

  /// No description provided for @syncLastExchange.
  ///
  /// In en, this message translates to:
  /// **'Last successful sync'**
  String get syncLastExchange;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'No sync yet'**
  String get syncNever;

  /// No description provided for @syncQueued.
  ///
  /// In en, this message translates to:
  /// **'Of these, on the server'**
  String get syncQueued;

  /// No description provided for @syncExpires.
  ///
  /// In en, this message translates to:
  /// **'Next expiry'**
  String get syncExpires;

  /// No description provided for @syncNoPackets.
  ///
  /// In en, this message translates to:
  /// **'Queue empty'**
  String get syncNoPackets;

  /// No description provided for @syncRecovering.
  ///
  /// In en, this message translates to:
  /// **'Rechecking changes'**
  String get syncRecovering;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @syncConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and make sure the server is available.'**
  String get syncConnectionError;

  /// No description provided for @syncLocalError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t prepare changes on this device.'**
  String get syncLocalError;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncServerMissing.
  ///
  /// In en, this message translates to:
  /// **'No sync server is configured for this build.'**
  String get syncServerMissing;

  /// No description provided for @syncNeedsPeer.
  ///
  /// In en, this message translates to:
  /// **'Waiting for another device'**
  String get syncNeedsPeer;

  /// No description provided for @syncWaitingDelivery.
  ///
  /// In en, this message translates to:
  /// **'Waiting for delivery confirmation'**
  String get syncWaitingDelivery;

  /// No description provided for @syncReconcileHint.
  ///
  /// In en, this message translates to:
  /// **'The retention period has ended. Denoti will resend the latest changes.'**
  String get syncReconcileHint;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportWrite.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get supportWrite;

  /// No description provided for @supportIntro.
  ///
  /// In en, this message translates to:
  /// **'The Denoti team will receive your message in a private Telegram chat.'**
  String get supportIntro;

  /// No description provided for @supportTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get supportTopic;

  /// No description provided for @supportBug.
  ///
  /// In en, this message translates to:
  /// **'Bug'**
  String get supportBug;

  /// No description provided for @supportIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get supportIdea;

  /// No description provided for @supportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get supportQuestion;

  /// No description provided for @supportMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get supportMessage;

  /// No description provided for @supportHint.
  ///
  /// In en, this message translates to:
  /// **'What happened or what could we improve?'**
  String get supportHint;

  /// No description provided for @supportContact.
  ///
  /// In en, this message translates to:
  /// **'How can we reach you?'**
  String get supportContact;

  /// No description provided for @supportContactHint.
  ///
  /// In en, this message translates to:
  /// **'Email or @username'**
  String get supportContactHint;

  /// No description provided for @supportNoContact.
  ///
  /// In en, this message translates to:
  /// **'We can only reply if you include your contact details.'**
  String get supportNoContact;

  /// No description provided for @supportInvalidContact.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or Telegram username in the format @username.'**
  String get supportInvalidContact;

  /// No description provided for @supportDevice.
  ///
  /// In en, this message translates to:
  /// **'Include platform and app version'**
  String get supportDevice;

  /// No description provided for @supportPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'What we send'**
  String get supportPrivacyTitle;

  /// No description provided for @supportScreenshotAdd.
  ///
  /// In en, this message translates to:
  /// **'Add screenshot'**
  String get supportScreenshotAdd;

  /// No description provided for @supportScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get supportScreenshot;

  /// No description provided for @supportScreenshotPreview.
  ///
  /// In en, this message translates to:
  /// **'View screenshot'**
  String get supportScreenshotPreview;

  /// No description provided for @supportScreenshotRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove screenshot'**
  String get supportScreenshotRemove;

  /// No description provided for @supportScreenshotError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this image. Choose another one.'**
  String get supportScreenshotError;

  /// No description provided for @supportScreenshotLimit.
  ///
  /// In en, this message translates to:
  /// **'Messages with a screenshot can have up to {limit} characters. Shorten the text or remove the screenshot.'**
  String supportScreenshotLimit(int limit);

  /// No description provided for @supportPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only the screenshot you select is attached. Hide passwords and access codes. Journal entries and error logs aren’t added automatically.'**
  String get supportPrivacy;

  /// No description provided for @supportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportSend;

  /// No description provided for @supportSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get supportSending;

  /// No description provided for @supportSent.
  ///
  /// In en, this message translates to:
  /// **'Message delivered'**
  String get supportSent;

  /// No description provided for @supportThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping us improve Denoti!'**
  String get supportThanks;

  /// No description provided for @supportNew.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get supportNew;

  /// No description provided for @supportOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get supportOffline;

  /// No description provided for @supportDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved on this device.'**
  String get supportDraftSaved;

  /// No description provided for @supportDraftError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the draft on this device.'**
  String get supportDraftError;

  /// No description provided for @supportUnknown.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get supportUnknown;

  /// No description provided for @supportUnknownDetail.
  ///
  /// In en, this message translates to:
  /// **'We don’t know yet if your message arrived. Check its status to avoid sending it twice.'**
  String get supportUnknownDetail;

  /// No description provided for @supportCheck.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get supportCheck;

  /// No description provided for @supportLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again in a minute.'**
  String get supportLimited;

  /// No description provided for @supportDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You can send up to 5 requests from this network in 24 hours. Try again later.'**
  String get supportDailyLimit;

  /// No description provided for @supportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send. Try again later.'**
  String get supportUnavailable;

  /// No description provided for @supportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check your message and contact details.'**
  String get supportInvalid;

  /// No description provided for @supportRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry sending'**
  String get supportRetry;

  /// No description provided for @supportNumber.
  ///
  /// In en, this message translates to:
  /// **'Request number'**
  String get supportNumber;

  /// No description provided for @supportReply.
  ///
  /// In en, this message translates to:
  /// **'We’ll reply using the contact details you provided.'**
  String get supportReply;

  /// No description provided for @supportTeam.
  ///
  /// In en, this message translates to:
  /// **'Denoti team'**
  String get supportTeam;

  /// No description provided for @supportExplain.
  ///
  /// In en, this message translates to:
  /// **'Describe a problem or share an idea. No subscription needed.'**
  String get supportExplain;

  /// No description provided for @supportRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get supportRequired;

  /// No description provided for @supportSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'If changes don’t appear'**
  String get supportSyncTitle;

  /// No description provided for @supportSyncOnline.
  ///
  /// In en, this message translates to:
  /// **'Connect both devices to the internet and open Denoti on each one.'**
  String get supportSyncOnline;

  /// No description provided for @supportSyncAccount.
  ///
  /// In en, this message translates to:
  /// **'Make sure both devices use the same Denoti profile.'**
  String get supportSyncAccount;

  /// No description provided for @supportSyncTrust.
  ///
  /// In en, this message translates to:
  /// **'Check that both devices are trusted and syncing is on for the data you need.'**
  String get supportSyncTrust;

  /// No description provided for @supportMine.
  ///
  /// In en, this message translates to:
  /// **'My request'**
  String get supportMine;

  /// No description provided for @supportNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get supportNotProvided;

  /// No description provided for @supportCheckInfo.
  ///
  /// In en, this message translates to:
  /// **'Checking the status won’t create a new request.'**
  String get supportCheckInfo;

  /// No description provided for @supportChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get supportChecking;

  /// No description provided for @analyticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsLocal.
  ///
  /// In en, this message translates to:
  /// **'Denoti calculates journal statistics on this device.'**
  String get analyticsLocal;

  /// No description provided for @analyticsReport.
  ///
  /// In en, this message translates to:
  /// **'With your permission, the Denoti sync server receives only the app version, platform and sync result category. Reports contain no journal entries or identifiers.'**
  String get analyticsReport;

  /// No description provided for @analyticsRetention.
  ///
  /// In en, this message translates to:
  /// **'The server keeps only aggregate counts in memory and resets them daily at 00:00 UTC.'**
  String get analyticsRetention;

  /// No description provided for @analyticsToggle.
  ///
  /// In en, this message translates to:
  /// **'Send technical reports'**
  String get analyticsToggle;

  /// No description provided for @analyticsChoice.
  ///
  /// In en, this message translates to:
  /// **'You can turn off reports here at any time. Sync will keep working.'**
  String get analyticsChoice;

  /// No description provided for @analyticsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No sync server is configured for this build. Reports are not sent.'**
  String get analyticsUnavailable;

  /// No description provided for @planColor.
  ///
  /// In en, this message translates to:
  /// **'Task color'**
  String get planColor;

  /// No description provided for @colorAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get colorAuto;

  /// No description provided for @colorAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get colorAccent;

  /// No description provided for @colorLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get colorLavender;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colorMint;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get backupTitle;

  /// No description provided for @backupAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get backupAutomatic;

  /// No description provided for @backupAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'On this device, Denoti saves a separate backup 5 minutes after the last change.'**
  String get backupAutomaticHint;

  /// No description provided for @backupAutomaticUnlock.
  ///
  /// In en, this message translates to:
  /// **'Create or verify a manual backup so Denoti can save the key in this device’s Keychain.'**
  String get backupAutomaticUnlock;

  /// No description provided for @backupAutomaticActive.
  ///
  /// In en, this message translates to:
  /// **'Backups resume automatically when you unlock or restart the app.'**
  String get backupAutomaticActive;

  /// No description provided for @backupAutomaticKeyError.
  ///
  /// In en, this message translates to:
  /// **'Can’t access the backup key in Keychain. Verify the manual backup again.'**
  String get backupAutomaticKeyError;

  /// No description provided for @backupAutomaticKeyRemovalError.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups are off. Unlock Keychain to remove the saved key.'**
  String get backupAutomaticKeyRemovalError;

  /// No description provided for @backupAutomaticKeyPending.
  ///
  /// In en, this message translates to:
  /// **'Checking Keychain…'**
  String get backupAutomaticKeyPending;

  /// No description provided for @backupAutomaticFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the automatic backup.'**
  String get backupAutomaticFailed;

  /// No description provided for @backupAutomaticExport.
  ///
  /// In en, this message translates to:
  /// **'Save automatic backup…'**
  String get backupAutomaticExport;

  /// No description provided for @backupAutomaticLatest.
  ///
  /// In en, this message translates to:
  /// **'Last backup on this device'**
  String get backupAutomaticLatest;

  /// No description provided for @backupFolderLatest.
  ///
  /// In en, this message translates to:
  /// **'Last saved to folder'**
  String get backupFolderLatest;

  /// No description provided for @backupTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get backupTimeUnknown;

  /// No description provided for @backupFolder.
  ///
  /// In en, this message translates to:
  /// **'Additional backup folder'**
  String get backupFolder;

  /// No description provided for @backupFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Denoti keeps this device’s last 7 encrypted backups in the folder you choose, locally or in iCloud Drive.'**
  String get backupFolderHint;

  /// No description provided for @backupFolderChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose folder…'**
  String get backupFolderChoose;

  /// No description provided for @backupFolderChange.
  ///
  /// In en, this message translates to:
  /// **'Change folder…'**
  String get backupFolderChange;

  /// No description provided for @backupFolderRemove.
  ///
  /// In en, this message translates to:
  /// **'Stop using this folder'**
  String get backupFolderRemove;

  /// No description provided for @backupFolderError.
  ///
  /// In en, this message translates to:
  /// **'Can’t use this folder. Check access or choose another folder.'**
  String get backupFolderError;

  /// No description provided for @backupFolderWriteError.
  ///
  /// In en, this message translates to:
  /// **'The local copy is safe. Couldn’t save the additional copy.'**
  String get backupFolderWriteError;

  /// No description provided for @backupFolderLocal.
  ///
  /// In en, this message translates to:
  /// **'Only on this device'**
  String get backupFolderLocal;

  /// No description provided for @backupAutomaticReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this preference.'**
  String get backupAutomaticReadError;

  /// No description provided for @backupAutomaticError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your preference. Try again.'**
  String get backupAutomaticError;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'The backup includes your journal entries, voice notes and drawings. You can create and verify it without signing in.'**
  String get backupIntro;

  /// No description provided for @backupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use a separate password with at least 12 characters. Keep it somewhere safe. Denoti can’t recover it.'**
  String get backupPasswordHint;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create and verify'**
  String get backupCreate;

  /// No description provided for @backupReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace backup'**
  String get backupReplace;

  /// No description provided for @backupReplacePrompt.
  ///
  /// In en, this message translates to:
  /// **'Replace the previous backup once the new one passes verification?'**
  String get backupReplacePrompt;

  /// No description provided for @backupVerify.
  ///
  /// In en, this message translates to:
  /// **'Test recovery'**
  String get backupVerify;

  /// No description provided for @backupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recovery verified. Your journal entries are unchanged.'**
  String get backupSuccess;

  /// No description provided for @backupCreateError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t create and verify the backup. Check your available storage and try again.'**
  String get backupCreateError;

  /// No description provided for @backupVerifyError.
  ///
  /// In en, this message translates to:
  /// **'Check your password. The backup may be damaged or unavailable.'**
  String get backupVerifyError;

  /// No description provided for @backupReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check for an existing backup.'**
  String get backupReadError;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Your journal is too large to back up on this device.'**
  String get backupTooLarge;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Save file…'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'The file will contain your data as it was when you created the backup. You’ll need the backup password to open it.'**
  String get backupExportHint;

  /// No description provided for @backupExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Encrypted file saved.'**
  String get backupExportSuccess;

  /// No description provided for @backupExportError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the file. Check your available storage or choose another folder.'**
  String get backupExportError;

  /// No description provided for @backupExportStale.
  ///
  /// In en, this message translates to:
  /// **'The local backup has changed or is unavailable. Refresh and try again.'**
  String get backupExportStale;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Restore from file…'**
  String get backupImport;

  /// No description provided for @backupImportHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password for the selected backup to verify it without changing your journal.'**
  String get backupImportHint;

  /// No description provided for @backupImportCheck.
  ///
  /// In en, this message translates to:
  /// **'Verify file'**
  String get backupImportCheck;

  /// No description provided for @backupImportPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get backupImportPreview;

  /// No description provided for @backupImportDate.
  ///
  /// In en, this message translates to:
  /// **'File modified'**
  String get backupImportDate;

  /// No description provided for @backupImportAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get backupImportAttachments;

  /// No description provided for @backupImportWarning.
  ///
  /// In en, this message translates to:
  /// **'Restoring will replace your current journal with the data in the backup. Any changes missing from the backup will be lost.'**
  String get backupImportWarning;

  /// No description provided for @backupImportReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the file. Choose a .denoti backup you can access.'**
  String get backupImportReadError;

  /// No description provided for @backupImportIncompatible.
  ///
  /// In en, this message translates to:
  /// **'This version of Denoti doesn’t support the format or data structure of this backup.'**
  String get backupImportIncompatible;

  /// No description provided for @backupImportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file exceeds the maximum backup size.'**
  String get backupImportTooLarge;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore journal…'**
  String get backupRestore;

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace journal'**
  String get backupRestoreConfirm;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter the backup password to confirm the replacement. Sync will turn off on this device. If anything goes wrong, your current data will be kept.'**
  String get backupRestoreHint;

  /// No description provided for @backupRestoreProgress.
  ///
  /// In en, this message translates to:
  /// **'Restoring journal…'**
  String get backupRestoreProgress;

  /// No description provided for @backupRestoreSuccess.
  ///
  /// In en, this message translates to:
  /// **'Journal restored. Sync is off on this device.'**
  String get backupRestoreSuccess;

  /// No description provided for @backupRestoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t restore your journal. Your current data is intact.'**
  String get backupRestoreError;

  /// No description provided for @backupRestorePasswordError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect backup password. Try again.'**
  String get backupRestorePasswordError;

  /// No description provided for @backupRestoreWarning.
  ///
  /// In en, this message translates to:
  /// **'Unsent changes will be removed from the queue. Restored entries will stay on this device until you turn sync back on.'**
  String get backupRestoreWarning;

  /// No description provided for @backupRestoreAlarms.
  ///
  /// In en, this message translates to:
  /// **'Restored alarms will be paused.'**
  String get backupRestoreAlarms;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @storage.
  ///
  /// In en, this message translates to:
  /// **'Data storage'**
  String get storage;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @macFree.
  ///
  /// In en, this message translates to:
  /// **'On your Mac · Free'**
  String get macFree;

  /// No description provided for @phoneFree.
  ///
  /// In en, this message translates to:
  /// **'On your phone · Free'**
  String get phoneFree;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Write offline. Your entries are stored on this device.'**
  String get offline;

  /// No description provided for @comingPrice.
  ///
  /// In en, this message translates to:
  /// **'Coming soon · \$5 a month'**
  String get comingPrice;

  /// No description provided for @planDetails.
  ///
  /// In en, this message translates to:
  /// **'A subscription will only be needed to sync your journal across devices.'**
  String get planDetails;

  /// No description provided for @goJournal.
  ///
  /// In en, this message translates to:
  /// **'Open journal'**
  String get goJournal;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @alarms.
  ///
  /// In en, this message translates to:
  /// **'Alarms'**
  String get alarms;

  /// No description provided for @alarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarm;

  /// No description provided for @alarmAdd.
  ///
  /// In en, this message translates to:
  /// **'Add alarm'**
  String get alarmAdd;

  /// No description provided for @alarmNew.
  ///
  /// In en, this message translates to:
  /// **'New alarm'**
  String get alarmNew;

  /// No description provided for @alarmEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit alarm'**
  String get alarmEdit;

  /// No description provided for @alarmDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete alarm'**
  String get alarmDelete;

  /// No description provided for @alarmRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'This alarm and any snoozed alert will be deleted.'**
  String get alarmRemoveHint;

  /// No description provided for @alarmName.
  ///
  /// In en, this message translates to:
  /// **'Alarm name'**
  String get alarmName;

  /// No description provided for @alarmWake.
  ///
  /// In en, this message translates to:
  /// **'Wake up'**
  String get alarmWake;

  /// No description provided for @alarmNext.
  ///
  /// In en, this message translates to:
  /// **'Next alarm'**
  String get alarmNext;

  /// No description provided for @alarmEmpty.
  ///
  /// In en, this message translates to:
  /// **'No alarms yet'**
  String get alarmEmpty;

  /// No description provided for @alarmNoNext.
  ///
  /// In en, this message translates to:
  /// **'No upcoming alarms'**
  String get alarmNoNext;

  /// No description provided for @alarmSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze for 10 min'**
  String get alarmSnooze;

  /// No description provided for @alarmStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get alarmStop;

  /// No description provided for @alarmSnoozed.
  ///
  /// In en, this message translates to:
  /// **'Snoozed'**
  String get alarmSnoozed;

  /// No description provided for @alarmRinging.
  ///
  /// In en, this message translates to:
  /// **'It’s time'**
  String get alarmRinging;

  /// No description provided for @alarmTest.
  ///
  /// In en, this message translates to:
  /// **'Test sound'**
  String get alarmTest;

  /// No description provided for @alarmPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow alarms'**
  String get alarmPermission;

  /// No description provided for @alarmDenied.
  ///
  /// In en, this message translates to:
  /// **'Alarms are off in system settings. Your schedule is saved.'**
  String get alarmDenied;

  /// No description provided for @alarmFallback.
  ///
  /// In en, this message translates to:
  /// **'Only standard reminders are available on this device. Sound depends on your notification and Focus settings.'**
  String get alarmFallback;

  /// No description provided for @alarmLimit.
  ///
  /// In en, this message translates to:
  /// **'Some alarms couldn’t be scheduled. Turn off unused alarms or shorten the schedule.'**
  String get alarmLimit;

  /// No description provided for @alarmPast.
  ///
  /// In en, this message translates to:
  /// **'Choose a future time or change the repeat settings.'**
  String get alarmPast;

  /// No description provided for @alarmDevice.
  ///
  /// In en, this message translates to:
  /// **'Alarm device'**
  String get alarmDevice;

  /// No description provided for @alarmDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Open Denoti on the selected device to receive the schedule and allow alarms.'**
  String get alarmDeviceHint;

  /// No description provided for @alarmSignal.
  ///
  /// In en, this message translates to:
  /// **'Alarm time'**
  String get alarmSignal;

  /// No description provided for @alarmEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get alarmEnabled;

  /// No description provided for @alarmDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get alarmDisabled;

  /// No description provided for @alarmUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t schedule the alarm. Check permissions and try again.'**
  String get alarmUnavailable;

  /// No description provided for @alarmHorizon.
  ///
  /// In en, this message translates to:
  /// **'For custom schedules, Denoti sets the next few alarms in advance. Open the app regularly to schedule more.'**
  String get alarmHorizon;

  /// No description provided for @alarmUsage.
  ///
  /// In en, this message translates to:
  /// **'Denoti uses alarms to alert you at the time you choose, even when your screen is locked.'**
  String get alarmUsage;

  /// No description provided for @alarmPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get alarmPreview;

  /// No description provided for @alarmCancelSnooze.
  ///
  /// In en, this message translates to:
  /// **'Cancel snooze'**
  String get alarmCancelSnooze;

  /// No description provided for @alarmCheck.
  ///
  /// In en, this message translates to:
  /// **'Preview alarm'**
  String get alarmCheck;

  /// No description provided for @alarmMacNotice.
  ///
  /// In en, this message translates to:
  /// **'Mac uses notifications. Sound depends on notification settings and Focus. You may not hear the alert while your Mac sleeps.'**
  String get alarmMacNotice;

  /// No description provided for @alarmHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get alarmHaptics;

  /// No description provided for @alarmHapticsSystem.
  ///
  /// In en, this message translates to:
  /// **'Controlled by iOS'**
  String get alarmHapticsSystem;

  /// No description provided for @alarmTrial.
  ///
  /// In en, this message translates to:
  /// **'Test alert'**
  String get alarmTrial;

  /// No description provided for @alarmTrialAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule a test alert'**
  String get alarmTrialAction;

  /// No description provided for @alarmTrialHint.
  ///
  /// In en, this message translates to:
  /// **'Save to schedule one real alert. It may sound even in silent mode.'**
  String get alarmTrialHint;

  /// No description provided for @alarmTrialFallback.
  ///
  /// In en, this message translates to:
  /// **'Save to schedule one test notification.'**
  String get alarmTrialFallback;

  /// No description provided for @alarmSoundFallback.
  ///
  /// In en, this message translates to:
  /// **'Sound unavailable. The system sound will play instead.'**
  String get alarmSoundFallback;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @addReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get addReminder;

  /// No description provided for @createReminder.
  ///
  /// In en, this message translates to:
  /// **'Create reminder'**
  String get createReminder;

  /// No description provided for @deleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get deleteReminder;

  /// No description provided for @deleteReminderHint.
  ///
  /// In en, this message translates to:
  /// **'This reminder and all its upcoming notifications will be deleted.'**
  String get deleteReminderHint;

  /// No description provided for @reminderText.
  ///
  /// In en, this message translates to:
  /// **'Reminder text'**
  String get reminderText;

  /// No description provided for @reminderPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'For example, water the plants'**
  String get reminderPlaceholder;

  /// No description provided for @reminderTimes.
  ///
  /// In en, this message translates to:
  /// **'Notification times'**
  String get reminderTimes;

  /// No description provided for @reminderTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Up to three times a day. Each notification counts separately.'**
  String get reminderTimeHint;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @removeTime.
  ///
  /// In en, this message translates to:
  /// **'Remove time'**
  String get removeTime;

  /// No description provided for @duplicateTime.
  ///
  /// In en, this message translates to:
  /// **'This time is already selected'**
  String get duplicateTime;

  /// No description provided for @noReminderTimes.
  ///
  /// In en, this message translates to:
  /// **'All notification times have passed. Change the time or date.'**
  String get noReminderTimes;

  /// No description provided for @activeReminders.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeReminders;

  /// No description provided for @taskReminders.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get taskReminders;

  /// No description provided for @noReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get noReminders;

  /// No description provided for @noRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the days and times when you want to be notified.'**
  String get noRemindersHint;

  /// No description provided for @pauseReminder.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseReminder;

  /// No description provided for @resumeReminder.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeReminder;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @nextAlert.
  ///
  /// In en, this message translates to:
  /// **'Next notification'**
  String get nextAlert;

  /// No description provided for @alertSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get alertSound;

  /// No description provided for @alertSounds.
  ///
  /// In en, this message translates to:
  /// **'Notification sounds'**
  String get alertSounds;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get alerts;

  /// No description provided for @alertOff.
  ///
  /// In en, this message translates to:
  /// **'No notification'**
  String get alertOff;

  /// No description provided for @alertAtStart.
  ///
  /// In en, this message translates to:
  /// **'At start'**
  String get alertAtStart;

  /// No description provided for @alertBefore.
  ///
  /// In en, this message translates to:
  /// **'Before start'**
  String get alertBefore;

  /// No description provided for @alertDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off. Allow them in system settings.'**
  String get alertDenied;

  /// No description provided for @alertFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update notifications. Try again.'**
  String get alertFailed;

  /// No description provided for @enableAlerts.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get enableAlerts;

  /// No description provided for @alertEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications allowed'**
  String get alertEnabled;

  /// No description provided for @alertHorizon.
  ///
  /// In en, this message translates to:
  /// **'Denoti schedules up to 60 upcoming notifications. Open the app to refresh the schedule.'**
  String get alertHorizon;

  /// No description provided for @soundSystem.
  ///
  /// In en, this message translates to:
  /// **'System sound'**
  String get soundSystem;

  /// No description provided for @soundSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get soundSilent;

  /// No description provided for @soundInherit.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get soundInherit;

  /// No description provided for @soundDew.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get soundDew;

  /// No description provided for @soundOrbit.
  ///
  /// In en, this message translates to:
  /// **'Soft notes'**
  String get soundOrbit;

  /// No description provided for @soundChime.
  ///
  /// In en, this message translates to:
  /// **'Chime'**
  String get soundChime;

  /// No description provided for @soundTide.
  ///
  /// In en, this message translates to:
  /// **'Tide'**
  String get soundTide;

  /// No description provided for @soundAdd.
  ///
  /// In en, this message translates to:
  /// **'Import sound'**
  String get soundAdd;

  /// No description provided for @soundBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in sounds'**
  String get soundBuiltIn;

  /// No description provided for @soundCustom.
  ///
  /// In en, this message translates to:
  /// **'My sounds'**
  String get soundCustom;

  /// No description provided for @soundPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview sound'**
  String get soundPreview;

  /// No description provided for @soundRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete sound'**
  String get soundRemove;

  /// No description provided for @soundRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Selections using this sound will revert to their defaults.'**
  String get soundRemoveHint;

  /// No description provided for @soundInvalid.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this sound. Choose another audio file.'**
  String get soundInvalid;

  /// No description provided for @soundLimit.
  ///
  /// In en, this message translates to:
  /// **'Choose an audio file shorter than 30 seconds.'**
  String get soundLimit;

  /// No description provided for @soundGroups.
  ///
  /// In en, this message translates to:
  /// **'Notification types'**
  String get soundGroups;

  /// No description provided for @soundAreaHint.
  ///
  /// In en, this message translates to:
  /// **'The area sound overrides the group sound. You can also choose a sound for an individual reminder.'**
  String get soundAreaHint;

  /// No description provided for @soundImportHint.
  ///
  /// In en, this message translates to:
  /// **'Audio must be under 30 seconds. The file is stored on this device.'**
  String get soundImportHint;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @planAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get planAdd;

  /// No description provided for @planNew.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get planNew;

  /// No description provided for @planCreate.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get planCreate;

  /// No description provided for @planNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, a walk by the river'**
  String get planNameHint;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get planEdit;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get planRemove;

  /// No description provided for @planRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete task?'**
  String get planRemoveConfirm;

  /// No description provided for @planOnlyThis.
  ///
  /// In en, this message translates to:
  /// **'This task only'**
  String get planOnlyThis;

  /// No description provided for @planFollowing.
  ///
  /// In en, this message translates to:
  /// **'This and future tasks'**
  String get planFollowing;

  /// No description provided for @planOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get planOnce;

  /// No description provided for @planDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get planDaily;

  /// No description provided for @planWeekly.
  ///
  /// In en, this message translates to:
  /// **'Pick days'**
  String get planWeekly;

  /// No description provided for @planWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get planWeekdays;

  /// No description provided for @planRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get planRepeat;

  /// No description provided for @planChooseDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day of the week'**
  String get planChooseDays;

  /// No description provided for @planNoArea.
  ///
  /// In en, this message translates to:
  /// **'No area'**
  String get planNoArea;

  /// No description provided for @planDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get planDate;

  /// No description provided for @planTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get planTime;

  /// No description provided for @planPending.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get planPending;

  /// No description provided for @planCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get planCompleted;

  /// No description provided for @planEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks for this day'**
  String get planEmpty;

  /// No description provided for @planNext.
  ///
  /// In en, this message translates to:
  /// **'Next occurrence'**
  String get planNext;

  /// No description provided for @planPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get planPrevWeek;

  /// No description provided for @planNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get planNextWeek;

  /// No description provided for @planError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save changes. Try again.'**
  String get planError;

  /// No description provided for @planUndo.
  ///
  /// In en, this message translates to:
  /// **'Mark as incomplete'**
  String get planUndo;

  /// No description provided for @planCheck.
  ///
  /// In en, this message translates to:
  /// **'Mark as complete'**
  String get planCheck;

  /// No description provided for @planAllDone.
  ///
  /// In en, this message translates to:
  /// **'All tasks completed'**
  String get planAllDone;

  /// No description provided for @planOnceHint.
  ///
  /// In en, this message translates to:
  /// **'This task won’t repeat after you complete it.'**
  String get planOnceHint;

  /// No description provided for @planDailyHint.
  ///
  /// In en, this message translates to:
  /// **'This task will appear every day.'**
  String get planDailyHint;

  /// No description provided for @planScope.
  ///
  /// In en, this message translates to:
  /// **'What would you like to change?'**
  String get planScope;

  /// No description provided for @planSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'Previous days won’t change.'**
  String get planSeriesHint;

  /// No description provided for @repeatNone.
  ///
  /// In en, this message translates to:
  /// **'Don’t repeat'**
  String get repeatNone;

  /// No description provided for @repeatWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get repeatWeekends;

  /// No description provided for @repeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get repeatWeekly;

  /// No description provided for @repeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get repeatMonthly;

  /// No description provided for @repeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get repeatYearly;

  /// No description provided for @repeatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom schedule'**
  String get repeatCustom;

  /// No description provided for @repeatCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Interval, days of the week or month'**
  String get repeatCustomHint;

  /// No description provided for @repeatApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get repeatApply;

  /// No description provided for @repeatEnd.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get repeatEnd;

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeatUnlimited.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get repeatUnlimited;

  /// No description provided for @repeatUntil.
  ///
  /// In en, this message translates to:
  /// **'On a date'**
  String get repeatUntil;

  /// No description provided for @repeatCount.
  ///
  /// In en, this message translates to:
  /// **'After a set number'**
  String get repeatCount;

  /// No description provided for @repeatCountHint.
  ///
  /// In en, this message translates to:
  /// **'Each occurrence counts separately.'**
  String get repeatCountHint;

  /// No description provided for @repeatInclusive.
  ///
  /// In en, this message translates to:
  /// **'Including this date'**
  String get repeatInclusive;

  /// No description provided for @repeatEndTitle.
  ///
  /// In en, this message translates to:
  /// **'When should the repeats end?'**
  String get repeatEndTitle;

  /// No description provided for @repeatDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get repeatDays;

  /// No description provided for @repeatWeeks.
  ///
  /// In en, this message translates to:
  /// **'Weeks'**
  String get repeatWeeks;

  /// No description provided for @repeatMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get repeatMonths;

  /// No description provided for @repeatYears.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get repeatYears;

  /// No description provided for @repeatDayUnit.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get repeatDayUnit;

  /// No description provided for @repeatWeekUnit.
  ///
  /// In en, this message translates to:
  /// **'wk'**
  String get repeatWeekUnit;

  /// No description provided for @repeatMonthUnit.
  ///
  /// In en, this message translates to:
  /// **'mo'**
  String get repeatMonthUnit;

  /// No description provided for @repeatYearUnit.
  ///
  /// In en, this message translates to:
  /// **'yr'**
  String get repeatYearUnit;

  /// No description provided for @repeatEvery.
  ///
  /// In en, this message translates to:
  /// **'Repeat every'**
  String get repeatEvery;

  /// No description provided for @repeatOnDays.
  ///
  /// In en, this message translates to:
  /// **'Days of the week'**
  String get repeatOnDays;

  /// No description provided for @repeatByDate.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get repeatByDate;

  /// No description provided for @repeatByWeekday.
  ///
  /// In en, this message translates to:
  /// **'By weekday'**
  String get repeatByWeekday;

  /// No description provided for @repeatOrdinal.
  ///
  /// In en, this message translates to:
  /// **'Week of the month'**
  String get repeatOrdinal;

  /// No description provided for @repeatFirst.
  ///
  /// In en, this message translates to:
  /// **'First'**
  String get repeatFirst;

  /// No description provided for @repeatSecond.
  ///
  /// In en, this message translates to:
  /// **'Second'**
  String get repeatSecond;

  /// No description provided for @repeatThird.
  ///
  /// In en, this message translates to:
  /// **'Third'**
  String get repeatThird;

  /// No description provided for @repeatFourth.
  ///
  /// In en, this message translates to:
  /// **'Fourth'**
  String get repeatFourth;

  /// No description provided for @repeatLast.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get repeatLast;

  /// No description provided for @repeatDayOfMonth.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get repeatDayOfMonth;

  /// No description provided for @repeatSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get repeatSchedule;

  /// No description provided for @repeatNoDates.
  ///
  /// In en, this message translates to:
  /// **'No dates match this schedule. Change the rule or end date.'**
  String get repeatNoDates;

  /// No description provided for @repeatMonday.
  ///
  /// In en, this message translates to:
  /// **'The week starts on Monday.'**
  String get repeatMonday;

  /// No description provided for @repeatUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming dates'**
  String get repeatUpcoming;

  /// No description provided for @repeatShortMonth.
  ///
  /// In en, this message translates to:
  /// **'If the selected day doesn’t exist in a month, the task falls on that month’s last day. Later dates still follow the original schedule.'**
  String get repeatShortMonth;

  /// No description provided for @repeatEveryDays.
  ///
  /// In en, this message translates to:
  /// **'Every {value} days'**
  String repeatEveryDays(String value);

  /// No description provided for @repeatEveryWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {value} weeks'**
  String repeatEveryWeeks(String value);

  /// No description provided for @repeatEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {value} months'**
  String repeatEveryMonths(String value);

  /// No description provided for @repeatEveryYears.
  ///
  /// In en, this message translates to:
  /// **'Every {value} years'**
  String repeatEveryYears(String value);

  /// No description provided for @repeatOnDate.
  ///
  /// In en, this message translates to:
  /// **'Day {value}'**
  String repeatOnDate(String value);

  /// No description provided for @repeatUpTo.
  ///
  /// In en, this message translates to:
  /// **'Through {value}'**
  String repeatUpTo(String value);

  /// No description provided for @repeatAfter.
  ///
  /// In en, this message translates to:
  /// **'End after {value}'**
  String repeatAfter(String value);

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @apps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get apps;

  /// No description provided for @usageDevices.
  ///
  /// In en, this message translates to:
  /// **'By device'**
  String get usageDevices;

  /// No description provided for @usagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get usagePhone;

  /// No description provided for @usageComputer.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get usageComputer;

  /// No description provided for @usageSum.
  ///
  /// In en, this message translates to:
  /// **'Total across devices'**
  String get usageSum;

  /// No description provided for @usageSumHint.
  ///
  /// In en, this message translates to:
  /// **'Time on each device counts separately, even when used at the same time. Limits apply per device.'**
  String get usageSumHint;

  /// No description provided for @usageShare.
  ///
  /// In en, this message translates to:
  /// **'Share daily totals'**
  String get usageShare;

  /// No description provided for @usageShareHint.
  ///
  /// In en, this message translates to:
  /// **'Only daily usage and device type are shared. App names stay private. Turn sharing off to remove totals at the next sync.'**
  String get usageShareHint;

  /// No description provided for @usageManual.
  ///
  /// In en, this message translates to:
  /// **'Enter daily total'**
  String get usageManual;

  /// No description provided for @usageManualSource.
  ///
  /// In en, this message translates to:
  /// **'Entered manually'**
  String get usageManualSource;

  /// No description provided for @usageAppleHint.
  ///
  /// In en, this message translates to:
  /// **'Apple only shows Screen Time in its system report. To see iPhone usage on your computer, enter the daily total manually.'**
  String get usageAppleHint;

  /// No description provided for @usageWaiting.
  ///
  /// In en, this message translates to:
  /// **'Turn on sharing of daily totals on both devices.'**
  String get usageWaiting;

  /// No description provided for @usageNoSource.
  ///
  /// In en, this message translates to:
  /// **'This device hasn’t shared any data for this period.'**
  String get usageNoSource;

  /// No description provided for @usageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get usageUpdated;

  /// No description provided for @usageInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a duration between 0 and 24 hours.'**
  String get usageInvalid;

  /// No description provided for @usageNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect both devices to Denoti sync to share totals.'**
  String get usageNotConnected;

  /// No description provided for @usageUpgrade.
  ///
  /// In en, this message translates to:
  /// **'The server and both devices must support sharing daily totals.'**
  String get usageUpgrade;

  /// No description provided for @usagePartial.
  ///
  /// In en, this message translates to:
  /// **'Only days with data are included.'**
  String get usagePartial;

  /// No description provided for @usageClear.
  ///
  /// In en, this message translates to:
  /// **'Remove daily total'**
  String get usageClear;

  /// No description provided for @usageDeviceLocal.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get usageDeviceLocal;

  /// No description provided for @usageAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get usageAutomatic;

  /// No description provided for @usageOff.
  ///
  /// In en, this message translates to:
  /// **'Time tracking is off'**
  String get usageOff;

  /// No description provided for @appTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'App usage'**
  String get appTimeTitle;

  /// No description provided for @appTimeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data for this period yet'**
  String get appTimeEmpty;

  /// No description provided for @appTimeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Automatic tracking is unavailable in this version.'**
  String get appTimeUnavailable;

  /// No description provided for @appTimePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow time tracking?'**
  String get appTimePermission;

  /// No description provided for @appTimeConsent.
  ///
  /// In en, this message translates to:
  /// **'Give Denoti access to Screen Time. You can revoke access in system settings.'**
  String get appTimeConsent;

  /// No description provided for @appTimeAndroidConsent.
  ///
  /// In en, this message translates to:
  /// **'In Android settings, give Denoti access to app usage statistics. Per-app data stays on this device. Daily totals are shared only with your permission.'**
  String get appTimeAndroidConsent;

  /// No description provided for @appTimeAndroidSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get appTimeAndroidSettings;

  /// No description provided for @appTimeAndroidAlerts.
  ///
  /// In en, this message translates to:
  /// **'The app stays available. Android may deliver notifications late.'**
  String get appTimeAndroidAlerts;

  /// No description provided for @appTimeAndroidTask.
  ///
  /// In en, this message translates to:
  /// **'The report includes all time spent in the app. The task timer runs separately.'**
  String get appTimeAndroidTask;

  /// No description provided for @appTimeAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get appTimeAllow;

  /// No description provided for @appTimeDenied.
  ///
  /// In en, this message translates to:
  /// **'Screen Time access is off. Check your system settings.'**
  String get appTimeDenied;

  /// No description provided for @appTimeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check access'**
  String get appTimeCheck;

  /// No description provided for @appTimeAppleGuide.
  ///
  /// In en, this message translates to:
  /// **'In Settings, open Screen Time and turn on App & Website Activity. The system tracks usage even when Denoti is closed.'**
  String get appTimeAppleGuide;

  /// No description provided for @appTimePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Denoti doesn’t read what’s on your screen.'**
  String get appTimePrivacy;

  /// No description provided for @appTimeTracking.
  ///
  /// In en, this message translates to:
  /// **'Time tracking'**
  String get appTimeTracking;

  /// No description provided for @appTimeTrackingHint.
  ///
  /// In en, this message translates to:
  /// **'Once enabled, Denoti tracks time in the active app while Denoti is running. Per-app data stays on this device. Daily totals are shared only with your permission.'**
  String get appTimeTrackingHint;

  /// No description provided for @appTimeDesktopHint.
  ///
  /// In en, this message translates to:
  /// **'While Denoti is running, it tracks time in the active app. Per-app data stays on this device. Daily totals are shared only with your permission.'**
  String get appTimeDesktopHint;

  /// No description provided for @appTimeWayland.
  ///
  /// In en, this message translates to:
  /// **'Denoti can’t identify the active app in this Wayland session. You can use a task timer or switch to an X11 session.'**
  String get appTimeWayland;

  /// No description provided for @appTimeIdle.
  ///
  /// In en, this message translates to:
  /// **'Tracking pauses after 5 minutes of inactivity.'**
  String get appTimeIdle;

  /// No description provided for @appTimeWaiting.
  ///
  /// In en, this message translates to:
  /// **'Use another app for a few seconds, then return here.'**
  String get appTimeWaiting;

  /// No description provided for @appTimeError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update time tracking. Try again.'**
  String get appTimeError;

  /// No description provided for @appTimeManual.
  ///
  /// In en, this message translates to:
  /// **'To track time manually, start a timer in a task.'**
  String get appTimeManual;

  /// No description provided for @appTimeTasks.
  ///
  /// In en, this message translates to:
  /// **'Go to tasks'**
  String get appTimeTasks;

  /// No description provided for @appTimeLink.
  ///
  /// In en, this message translates to:
  /// **'Link to journal'**
  String get appTimeLink;

  /// No description provided for @appTimeByArea.
  ///
  /// In en, this message translates to:
  /// **'By area'**
  String get appTimeByArea;

  /// No description provided for @appTimeUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Unlinked'**
  String get appTimeUnlinked;

  /// No description provided for @appTimeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'All time spent in this app counts toward the selected area.'**
  String get appTimeAutomatic;

  /// No description provided for @appTimeDuringTask.
  ///
  /// In en, this message translates to:
  /// **'Time in this app only counts while a timer is running for the selected task or one of its subtasks. This doesn’t change the timer.'**
  String get appTimeDuringTask;

  /// No description provided for @appTimeSelectApps.
  ///
  /// In en, this message translates to:
  /// **'Choose apps'**
  String get appTimeSelectApps;

  /// No description provided for @appTimeFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Choose individual apps, excluding categories and websites. The report shows their total usage separately from the timer.'**
  String get appTimeFilterHint;

  /// No description provided for @appTimeNoTask.
  ///
  /// In en, this message translates to:
  /// **'No task'**
  String get appTimeNoTask;

  /// No description provided for @appTimeLinkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the link. Try again.'**
  String get appTimeLinkError;

  /// No description provided for @appTimeAllApps.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get appTimeAllApps;

  /// No description provided for @appRules.
  ///
  /// In en, this message translates to:
  /// **'Shared rules'**
  String get appRules;

  /// No description provided for @appRuleName.
  ///
  /// In en, this message translates to:
  /// **'Rule name'**
  String get appRuleName;

  /// No description provided for @appRuleCreate.
  ///
  /// In en, this message translates to:
  /// **'Create shared rule'**
  String get appRuleCreate;

  /// No description provided for @appRuleUse.
  ///
  /// In en, this message translates to:
  /// **'Apply rule'**
  String get appRuleUse;

  /// No description provided for @appRulesHint.
  ///
  /// In en, this message translates to:
  /// **'The rule name, time limit, reminders and journal link sync across verified devices. Choose the app separately on each device. Usage time and blocking settings stay on that device.'**
  String get appRulesHint;

  /// No description provided for @appRuleStop.
  ///
  /// In en, this message translates to:
  /// **'Unlink app'**
  String get appRuleStop;

  /// No description provided for @appRuleStopHint.
  ///
  /// In en, this message translates to:
  /// **'Your current settings will stay on this device.'**
  String get appRuleStopHint;

  /// No description provided for @appRuleDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this rule on all devices?'**
  String get appRuleDelete;

  /// No description provided for @appRulePending.
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get appRulePending;

  /// No description provided for @appRulesUpdate.
  ///
  /// In en, this message translates to:
  /// **'To share rules, update Denoti on both devices and the server.'**
  String get appRulesUpdate;

  /// No description provided for @appRulesOffline.
  ///
  /// In en, this message translates to:
  /// **'Turn on journal sync to share rules.'**
  String get appRulesOffline;

  /// No description provided for @appRulePrivate.
  ///
  /// In en, this message translates to:
  /// **'This link can’t be shared with other devices.'**
  String get appRulePrivate;

  /// No description provided for @appLimits.
  ///
  /// In en, this message translates to:
  /// **'Time limits'**
  String get appLimits;

  /// No description provided for @appLimit.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get appLimit;

  /// No description provided for @appLimitAdd.
  ///
  /// In en, this message translates to:
  /// **'Add limit'**
  String get appLimitAdd;

  /// No description provided for @appLimitRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove limit'**
  String get appLimitRemove;

  /// No description provided for @appLimitDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get appLimitDaily;

  /// No description provided for @appLimitWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get appLimitWeekly;

  /// No description provided for @appLimitMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get appLimitMonthly;

  /// No description provided for @appLimitCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom period'**
  String get appLimitCustom;

  /// No description provided for @appLimitGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal for this period'**
  String get appLimitGoal;

  /// No description provided for @appLimitLeft.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get appLimitLeft;

  /// No description provided for @appLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get appLimitReached;

  /// No description provided for @appLimitOver.
  ///
  /// In en, this message translates to:
  /// **'Over limit by'**
  String get appLimitOver;

  /// No description provided for @appLimitUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get appLimitUpcoming;

  /// No description provided for @appLimitEnded.
  ///
  /// In en, this message translates to:
  /// **'Period ended'**
  String get appLimitEnded;

  /// No description provided for @appLimitUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get appLimitUsed;

  /// No description provided for @appLimitHint.
  ///
  /// In en, this message translates to:
  /// **'The limit shows how much time you’ve used this period. The app stays available.'**
  String get appLimitHint;

  /// No description provided for @appLimitSelect.
  ///
  /// In en, this message translates to:
  /// **'Choose one app without selecting any categories or websites.'**
  String get appLimitSelect;

  /// No description provided for @appLimitError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the limits. Try again.'**
  String get appLimitError;

  /// No description provided for @appLimitMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get appLimitMax;

  /// No description provided for @appLimitAtEnd.
  ///
  /// In en, this message translates to:
  /// **'When the limit is reached'**
  String get appLimitAtEnd;

  /// No description provided for @appLimitNotifyHint.
  ///
  /// In en, this message translates to:
  /// **'We’ll notify you when time runs out. You can also get an early warning.'**
  String get appLimitNotifyHint;

  /// No description provided for @appLimitWarning.
  ///
  /// In en, this message translates to:
  /// **'You have {minutes} min left before you reach your limit.'**
  String appLimitWarning(int minutes);

  /// No description provided for @appLimitRestrict.
  ///
  /// In en, this message translates to:
  /// **'Restrict access'**
  String get appLimitRestrict;

  /// No description provided for @appLimitRestricted.
  ///
  /// In en, this message translates to:
  /// **'Access restricted'**
  String get appLimitRestricted;

  /// No description provided for @appLimitRestore.
  ///
  /// In en, this message translates to:
  /// **'You can use the app again on {date} at 12:00 AM.'**
  String appLimitRestore(String date);

  /// No description provided for @appLimitRestrictHint.
  ///
  /// In en, this message translates to:
  /// **'When time runs out, Screen Time will block access to the app.'**
  String get appLimitRestrictHint;

  /// No description provided for @appLimitAlertsOnly.
  ///
  /// In en, this message translates to:
  /// **'Notifications only'**
  String get appLimitAlertsOnly;

  /// No description provided for @appLimitRestrictError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t set the restriction. Check Screen Time access and try again.'**
  String get appLimitRestrictError;

  /// No description provided for @appLimitGoalHint.
  ///
  /// In en, this message translates to:
  /// **'For periods longer than 7 days, this device only shows usage time. It won’t send notifications or block the app.'**
  String get appLimitGoalHint;

  /// No description provided for @appLimitMonitorError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t enable notifications for this limit. Try turning off another limit or changing the period.'**
  String get appLimitMonitorError;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsJournal.
  ///
  /// In en, this message translates to:
  /// **'My journal'**
  String get settingsJournal;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get settingsData;

  /// No description provided for @settingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get settingsOffline;

  /// No description provided for @settingsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsOn;

  /// No description provided for @settingsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsOff;

  /// No description provided for @settingsVisibleAreas.
  ///
  /// In en, this message translates to:
  /// **'In journal'**
  String get settingsVisibleAreas;

  /// No description provided for @settingsCustomSounds.
  ///
  /// In en, this message translates to:
  /// **'Customised sounds'**
  String get settingsCustomSounds;

  /// No description provided for @settingsSystemSounds.
  ///
  /// In en, this message translates to:
  /// **'System sounds'**
  String get settingsSystemSounds;

  /// No description provided for @settingsSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get settingsSync;

  /// No description provided for @settingsSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get settingsSoon;

  /// No description provided for @settingsFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get settingsFree;

  /// No description provided for @settingsNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get settingsNow;

  /// No description provided for @settingsPrice.
  ///
  /// In en, this message translates to:
  /// **'\$5 a month'**
  String get settingsPrice;

  /// No description provided for @settingsPhone.
  ///
  /// In en, this message translates to:
  /// **'On your phone'**
  String get settingsPhone;

  /// No description provided for @settingsMac.
  ///
  /// In en, this message translates to:
  /// **'On your Mac'**
  String get settingsMac;

  /// No description provided for @settingsSyncInfo.
  ///
  /// In en, this message translates to:
  /// **'Denoti automatically receives changes when you open it, even if the other device is offline.'**
  String get settingsSyncInfo;

  /// No description provided for @protectTitle.
  ///
  /// In en, this message translates to:
  /// **'App protection'**
  String get protectTitle;

  /// No description provided for @protectEnabled.
  ///
  /// In en, this message translates to:
  /// **'Journal protected'**
  String get protectEnabled;

  /// No description provided for @protectDisabled.
  ///
  /// In en, this message translates to:
  /// **'No password required'**
  String get protectDisabled;

  /// No description provided for @protectIntro.
  ///
  /// In en, this message translates to:
  /// **'Create a password so only you can open your journal on this device.'**
  String get protectIntro;

  /// No description provided for @protectLocal.
  ///
  /// In en, this message translates to:
  /// **'Your password applies to this device.'**
  String get protectLocal;

  /// No description provided for @protectUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking'**
  String get protectUnlocking;

  /// No description provided for @protectAppPassword.
  ///
  /// In en, this message translates to:
  /// **'App password'**
  String get protectAppPassword;

  /// No description provided for @protectPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get protectPassword;

  /// No description provided for @protectCreate.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get protectCreate;

  /// No description provided for @protectChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get protectChange;

  /// No description provided for @protectDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn off protection'**
  String get protectDisable;

  /// No description provided for @protectDisableHint.
  ///
  /// In en, this message translates to:
  /// **'If you turn off protection, your journal will open without a password.'**
  String get protectDisableHint;

  /// No description provided for @protectBioHint.
  ///
  /// In en, this message translates to:
  /// **'Instead of typing your password'**
  String get protectBioHint;

  /// No description provided for @protectBioUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometrics unavailable. Use your password.'**
  String get protectBioUnavailable;

  /// No description provided for @protectBioReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm access to your Denoti journal.'**
  String get protectBioReason;

  /// No description provided for @protectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm access'**
  String get protectConfirm;

  /// No description provided for @protectAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto-lock'**
  String get protectAuto;

  /// No description provided for @protectWhen.
  ///
  /// In en, this message translates to:
  /// **'When should your journal lock after you leave the app?'**
  String get protectWhen;

  /// No description provided for @protectNow.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get protectNow;

  /// No description provided for @protectOne.
  ///
  /// In en, this message translates to:
  /// **'After 1 minute'**
  String get protectOne;

  /// No description provided for @protectFive.
  ///
  /// In en, this message translates to:
  /// **'After 5 minutes'**
  String get protectFive;

  /// No description provided for @protectLock.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get protectLock;

  /// No description provided for @protectNew.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get protectNew;

  /// No description provided for @protectHeading.
  ///
  /// In en, this message translates to:
  /// **'Journal password'**
  String get protectHeading;

  /// No description provided for @protectCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get protectCurrent;

  /// No description provided for @protectRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get protectRepeat;

  /// No description provided for @protectMinimum.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get protectMinimum;

  /// No description provided for @protectMatches.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get protectMatches;

  /// No description provided for @protectMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don’t match'**
  String get protectMismatch;

  /// No description provided for @protectSave.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get protectSave;

  /// No description provided for @protectSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get protectSaved;

  /// No description provided for @protectChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get protectChanged;

  /// No description provided for @protectNext.
  ///
  /// In en, this message translates to:
  /// **'Use your new password next time you open your journal.'**
  String get protectNext;

  /// No description provided for @protectCheck.
  ///
  /// In en, this message translates to:
  /// **'Test the lock'**
  String get protectCheck;

  /// No description provided for @protectCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Lock your journal now to see the unlock screen.'**
  String get protectCheckHint;

  /// No description provided for @protectLocked.
  ///
  /// In en, this message translates to:
  /// **'Journal locked'**
  String get protectLocked;

  /// No description provided for @protectEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter your app password.'**
  String get protectEnter;

  /// No description provided for @protectOpen.
  ///
  /// In en, this message translates to:
  /// **'Open journal'**
  String get protectOpen;

  /// No description provided for @protectInvalid.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Try again.'**
  String get protectInvalid;

  /// No description provided for @protectWait.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a few minutes or recover access.'**
  String get protectWait;

  /// No description provided for @protectForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get protectForgot;

  /// No description provided for @protectRecover.
  ///
  /// In en, this message translates to:
  /// **'Recover access'**
  String get protectRecover;

  /// No description provided for @protectRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'You can reset your password by verifying your identity on this device. Anyone who knows the device passcode or password can do this.'**
  String get protectRecoveryHint;

  /// No description provided for @protectRecoveryReason.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to reset your Denoti password.'**
  String get protectRecoveryReason;

  /// No description provided for @protectRecoveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t verify your identity. Check your device’s security settings.'**
  String get protectRecoveryFailed;

  /// No description provided for @protectError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check your protection settings. Try again.'**
  String get protectError;

  /// No description provided for @protectShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get protectShow;

  /// No description provided for @protectHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get protectHide;

  /// No description provided for @protectBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Biometrics'**
  String get protectBiometrics;

  /// No description provided for @protectBiometricLogin.
  ///
  /// In en, this message translates to:
  /// **'Unlock with {method}'**
  String protectBiometricLogin(String method);

  /// No description provided for @protectEnterBio.
  ///
  /// In en, this message translates to:
  /// **'Enter your app password or use {method}.'**
  String protectEnterBio(String method);

  /// No description provided for @protectNextBio.
  ///
  /// In en, this message translates to:
  /// **'Next time you open your journal, enter your new password or use {method}.'**
  String protectNextBio(String method);

  /// No description provided for @myDay.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get myDay;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @moodTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get moodTitle;

  /// No description provided for @mood1.
  ///
  /// In en, this message translates to:
  /// **'Very bad'**
  String get mood1;

  /// No description provided for @mood2.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get mood2;

  /// No description provided for @mood3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get mood3;

  /// No description provided for @mood4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get mood4;

  /// No description provided for @mood5.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get mood5;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'My note'**
  String get note;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'What stood out today?'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Try again.'**
  String get saveError;

  /// No description provided for @readError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read your entries. They’re still on this device.'**
  String get readError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @themeTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeTitle;

  /// No description provided for @themeLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Theme on this device only'**
  String get themeLocalOnly;

  /// No description provided for @themeLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off to restore the latest account theme.'**
  String get themeLocalHint;

  /// No description provided for @themeSharedHint.
  ///
  /// In en, this message translates to:
  /// **'Your theme is shared. Turn on to keep the current theme here.'**
  String get themeSharedHint;

  /// No description provided for @themeOrbit.
  ///
  /// In en, this message translates to:
  /// **'Orbit'**
  String get themeOrbit;

  /// No description provided for @themePorcelain.
  ///
  /// In en, this message translates to:
  /// **'Porcelain'**
  String get themePorcelain;

  /// No description provided for @themeShchedryk.
  ///
  /// In en, this message translates to:
  /// **'Shchedryk'**
  String get themeShchedryk;

  /// No description provided for @themeAfterglow.
  ///
  /// In en, this message translates to:
  /// **'Afterglow'**
  String get themeAfterglow;

  /// No description provided for @themeMatcha.
  ///
  /// In en, this message translates to:
  /// **'Matcha'**
  String get themeMatcha;

  /// No description provided for @themeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get themeStandard;

  /// No description provided for @themeHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holidays'**
  String get themeHoliday;

  /// No description provided for @themeBase.
  ///
  /// In en, this message translates to:
  /// **'Base theme · {name}'**
  String themeBase(String name);

  /// No description provided for @themeActive.
  ///
  /// In en, this message translates to:
  /// **'Now · {name}'**
  String themeActive(String name);

  /// No description provided for @themeReturn.
  ///
  /// In en, this message translates to:
  /// **'“{name}” returns on {date}'**
  String themeReturn(String date, String name);

  /// No description provided for @themeUntil.
  ///
  /// In en, this message translates to:
  /// **'Through {date}'**
  String themeUntil(String date);

  /// No description provided for @holidayEnabled.
  ///
  /// In en, this message translates to:
  /// **'Change theme for holidays'**
  String get holidayEnabled;

  /// No description provided for @holidayHint.
  ///
  /// In en, this message translates to:
  /// **'7 days before and 7 days after each holiday'**
  String get holidayHint;

  /// No description provided for @holidayCalendar.
  ///
  /// In en, this message translates to:
  /// **'Holiday calendar'**
  String get holidayCalendar;

  /// No description provided for @holidayAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get holidayAutomatic;

  /// No description provided for @holidayInternational.
  ///
  /// In en, this message translates to:
  /// **'International holidays'**
  String get holidayInternational;

  /// No description provided for @holidayDeviceRegion.
  ///
  /// In en, this message translates to:
  /// **'Device region · {name}'**
  String holidayDeviceRegion(String name);

  /// No description provided for @holidayLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'The app language won’t change'**
  String get holidayLanguageHint;

  /// No description provided for @holidayRegionSearch.
  ///
  /// In en, this message translates to:
  /// **'Country or region'**
  String get holidayRegionSearch;

  /// No description provided for @holidayRegions.
  ///
  /// In en, this message translates to:
  /// **'Countries and regions'**
  String get holidayRegions;

  /// No description provided for @holidayNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get holidayNow;

  /// No description provided for @holidayUpNext.
  ///
  /// In en, this message translates to:
  /// **'Next theme'**
  String get holidayUpNext;

  /// No description provided for @holidayFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date} — {name}'**
  String holidayFrom(String date, String name);

  /// No description provided for @holidayPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get holidayPreview;

  /// No description provided for @holidayPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview theme'**
  String get holidayPreviewAction;

  /// No description provided for @holidayPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview themes'**
  String get holidayPreviewTitle;

  /// No description provided for @holidayBrowse.
  ///
  /// In en, this message translates to:
  /// **'All holidays'**
  String get holidayBrowse;

  /// No description provided for @holidayCatalog.
  ///
  /// In en, this message translates to:
  /// **'Holiday themes'**
  String get holidayCatalog;

  /// No description provided for @holidayPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Previewing won’t change your base theme'**
  String get holidayPreviewHint;

  /// No description provided for @holidaySearch.
  ///
  /// In en, this message translates to:
  /// **'Holiday name'**
  String get holidaySearch;

  /// No description provided for @holidayEndPreview.
  ///
  /// In en, this message translates to:
  /// **'End preview'**
  String get holidayEndPreview;

  /// No description provided for @holidayDisable.
  ///
  /// In en, this message translates to:
  /// **'Turn off holiday themes'**
  String get holidayDisable;

  /// No description provided for @holidayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No holiday themes yet'**
  String get holidayEmpty;

  /// No description provided for @holidayEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'You’ll be able to turn on automatic switching when the first themes arrive.'**
  String get holidayEmptyHint;

  /// No description provided for @holidayBackToStandard.
  ///
  /// In en, this message translates to:
  /// **'Back to standard themes'**
  String get holidayBackToStandard;

  /// No description provided for @holidayNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get holidayNoResults;

  /// No description provided for @holidayNoUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming changes'**
  String get holidayNoUpcoming;

  /// No description provided for @holidayLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Themes and calendar saved on this device'**
  String get holidayLocalHint;

  /// No description provided for @holidaySharedHint.
  ///
  /// In en, this message translates to:
  /// **'Themes and the holiday calendar sync across compatible devices'**
  String get holidaySharedHint;

  /// No description provided for @holidayNewYear.
  ///
  /// In en, this message translates to:
  /// **'New Year'**
  String get holidayNewYear;

  /// No description provided for @holidayChristmas.
  ///
  /// In en, this message translates to:
  /// **'Christmas'**
  String get holidayChristmas;

  /// No description provided for @holidayEaster.
  ///
  /// In en, this message translates to:
  /// **'Easter'**
  String get holidayEaster;

  /// No description provided for @holidayValentinesDay.
  ///
  /// In en, this message translates to:
  /// **'Valentine’s Day'**
  String get holidayValentinesDay;

  /// No description provided for @holidayHalloween.
  ///
  /// In en, this message translates to:
  /// **'Halloween'**
  String get holidayHalloween;

  /// No description provided for @holidayLabourDay.
  ///
  /// In en, this message translates to:
  /// **'Labour Day'**
  String get holidayLabourDay;

  /// No description provided for @holidayPolandConstitution.
  ///
  /// In en, this message translates to:
  /// **'Polish Constitution Day'**
  String get holidayPolandConstitution;

  /// No description provided for @holidayVyshyvanka.
  ///
  /// In en, this message translates to:
  /// **'Vyshyvanka Day'**
  String get holidayVyshyvanka;

  /// No description provided for @holidayUkraineConstitution.
  ///
  /// In en, this message translates to:
  /// **'Constitution Day of Ukraine'**
  String get holidayUkraineConstitution;

  /// No description provided for @holidayUkraineIndependence.
  ///
  /// In en, this message translates to:
  /// **'Independence Day of Ukraine'**
  String get holidayUkraineIndependence;

  /// No description provided for @holidaySaintNicholas.
  ///
  /// In en, this message translates to:
  /// **'Saint Nicholas Day'**
  String get holidaySaintNicholas;

  /// No description provided for @holidaySpringFestival.
  ///
  /// In en, this message translates to:
  /// **'Spring Festival'**
  String get holidaySpringFestival;

  /// No description provided for @holidaySeollal.
  ///
  /// In en, this message translates to:
  /// **'Seollal'**
  String get holidaySeollal;

  /// No description provided for @holidayTet.
  ///
  /// In en, this message translates to:
  /// **'Tết'**
  String get holidayTet;

  /// No description provided for @holidaySongkran.
  ///
  /// In en, this message translates to:
  /// **'Songkran'**
  String get holidaySongkran;

  /// No description provided for @holidayEidAlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get holidayEidAlFitr;

  /// No description provided for @holidayEidAlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get holidayEidAlAdha;

  /// No description provided for @holidayDiwali.
  ///
  /// In en, this message translates to:
  /// **'Diwali'**
  String get holidayDiwali;

  /// No description provided for @holidayHoli.
  ///
  /// In en, this message translates to:
  /// **'Holi'**
  String get holidayHoli;

  /// No description provided for @holidayThanksgiving.
  ///
  /// In en, this message translates to:
  /// **'Thanksgiving'**
  String get holidayThanksgiving;

  /// No description provided for @holidayCanadaDay.
  ///
  /// In en, this message translates to:
  /// **'Canada Day'**
  String get holidayCanadaDay;

  /// No description provided for @holidayUsIndependence.
  ///
  /// In en, this message translates to:
  /// **'U.S. Independence Day'**
  String get holidayUsIndependence;

  /// No description provided for @holidayQuebecNationalDay.
  ///
  /// In en, this message translates to:
  /// **'Quebec National Day'**
  String get holidayQuebecNationalDay;

  /// No description provided for @holidayBastilleDay.
  ///
  /// In en, this message translates to:
  /// **'French National Day'**
  String get holidayBastilleDay;

  /// No description provided for @holidayKingsDay.
  ///
  /// In en, this message translates to:
  /// **'King’s Day'**
  String get holidayKingsDay;

  /// No description provided for @holidayBelgiumNationalDay.
  ///
  /// In en, this message translates to:
  /// **'Belgian National Day'**
  String get holidayBelgiumNationalDay;

  /// No description provided for @holidayGermanUnity.
  ///
  /// In en, this message translates to:
  /// **'German Unity Day'**
  String get holidayGermanUnity;

  /// No description provided for @holidayPolandIndependence.
  ///
  /// In en, this message translates to:
  /// **'Polish Independence Day'**
  String get holidayPolandIndependence;

  /// No description provided for @holidayItalyRepublic.
  ///
  /// In en, this message translates to:
  /// **'Italian Republic Day'**
  String get holidayItalyRepublic;

  /// No description provided for @holidayFerragosto.
  ///
  /// In en, this message translates to:
  /// **'Ferragosto'**
  String get holidayFerragosto;

  /// No description provided for @holidayThreeKings.
  ///
  /// In en, this message translates to:
  /// **'Three Kings Day'**
  String get holidayThreeKings;

  /// No description provided for @holidaySpainNationalDay.
  ///
  /// In en, this message translates to:
  /// **'National Day of Spain'**
  String get holidaySpainNationalDay;

  /// No description provided for @holidayPortugalFreedom.
  ///
  /// In en, this message translates to:
  /// **'Freedom Day'**
  String get holidayPortugalFreedom;

  /// No description provided for @holidayPortugalDay.
  ///
  /// In en, this message translates to:
  /// **'Portugal Day'**
  String get holidayPortugalDay;

  /// No description provided for @holidayBrazilCarnival.
  ///
  /// In en, this message translates to:
  /// **'Brazilian Carnival'**
  String get holidayBrazilCarnival;

  /// No description provided for @holidayBrazilIndependence.
  ///
  /// In en, this message translates to:
  /// **'Brazilian Independence Day'**
  String get holidayBrazilIndependence;

  /// No description provided for @holidayMexicoIndependence.
  ///
  /// In en, this message translates to:
  /// **'Mexican Independence Day'**
  String get holidayMexicoIndependence;

  /// No description provided for @holidayDayOfTheDead.
  ///
  /// In en, this message translates to:
  /// **'Day of the Dead'**
  String get holidayDayOfTheDead;

  /// No description provided for @holidayLanternFestival.
  ///
  /// In en, this message translates to:
  /// **'Lantern Festival'**
  String get holidayLanternFestival;

  /// No description provided for @holidayDragonBoat.
  ///
  /// In en, this message translates to:
  /// **'Dragon Boat Festival'**
  String get holidayDragonBoat;

  /// No description provided for @holidayMidAutumn.
  ///
  /// In en, this message translates to:
  /// **'Mid-Autumn Festival'**
  String get holidayMidAutumn;

  /// No description provided for @holidayChuseok.
  ///
  /// In en, this message translates to:
  /// **'Chuseok'**
  String get holidayChuseok;

  /// No description provided for @holidayGreeneryDay.
  ///
  /// In en, this message translates to:
  /// **'Greenery Day'**
  String get holidayGreeneryDay;

  /// No description provided for @holidayChildrensDay.
  ///
  /// In en, this message translates to:
  /// **'Children’s Day'**
  String get holidayChildrensDay;

  /// No description provided for @holidayMarineDay.
  ///
  /// In en, this message translates to:
  /// **'Marine Day'**
  String get holidayMarineDay;

  /// No description provided for @holidayMountainDay.
  ///
  /// In en, this message translates to:
  /// **'Mountain Day'**
  String get holidayMountainDay;

  /// No description provided for @holidayHangulDay.
  ///
  /// In en, this message translates to:
  /// **'Hangul Day'**
  String get holidayHangulDay;

  /// No description provided for @holidayTetTrungThu.
  ///
  /// In en, this message translates to:
  /// **'Tết Trung Thu'**
  String get holidayTetTrungThu;

  /// No description provided for @holidayVietnamIndependence.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese Independence Day'**
  String get holidayVietnamIndependence;

  /// No description provided for @holidayLoyKrathong.
  ///
  /// In en, this message translates to:
  /// **'Loy Krathong'**
  String get holidayLoyKrathong;

  /// No description provided for @holidayIndiaRepublic.
  ///
  /// In en, this message translates to:
  /// **'Indian Republic Day'**
  String get holidayIndiaRepublic;

  /// No description provided for @holidayIndiaIndependence.
  ///
  /// In en, this message translates to:
  /// **'Indian Independence Day'**
  String get holidayIndiaIndependence;

  /// No description provided for @holidayDurgaPuja.
  ///
  /// In en, this message translates to:
  /// **'Durga Puja'**
  String get holidayDurgaPuja;

  /// No description provided for @holidayBengaliNewYear.
  ///
  /// In en, this message translates to:
  /// **'Bengali New Year'**
  String get holidayBengaliNewYear;

  /// No description provided for @holidayNyepi.
  ///
  /// In en, this message translates to:
  /// **'Nyepi'**
  String get holidayNyepi;

  /// No description provided for @holidayWaisak.
  ///
  /// In en, this message translates to:
  /// **'Vesak'**
  String get holidayWaisak;

  /// No description provided for @holidayIndonesiaIndependence.
  ///
  /// In en, this message translates to:
  /// **'Indonesian Independence Day'**
  String get holidayIndonesiaIndependence;

  /// No description provided for @holidayBangladeshIndependence.
  ///
  /// In en, this message translates to:
  /// **'Bangladeshi Independence Day'**
  String get holidayBangladeshIndependence;

  /// No description provided for @holidayUaeUnion.
  ///
  /// In en, this message translates to:
  /// **'UAE Union Day'**
  String get holidayUaeUnion;

  /// No description provided for @holidayShamElNessim.
  ///
  /// In en, this message translates to:
  /// **'Sham El-Nessim'**
  String get holidayShamElNessim;

  /// No description provided for @holidayTurkeyChildren.
  ///
  /// In en, this message translates to:
  /// **'National Sovereignty and Children’s Day'**
  String get holidayTurkeyChildren;

  /// No description provided for @holidayTurkeyRepublic.
  ///
  /// In en, this message translates to:
  /// **'Turkish Republic Day'**
  String get holidayTurkeyRepublic;

  /// No description provided for @holidaySaintDavid.
  ///
  /// In en, this message translates to:
  /// **'Saint David’s Day'**
  String get holidaySaintDavid;

  /// No description provided for @holidaySaintGeorge.
  ///
  /// In en, this message translates to:
  /// **'Saint George’s Day'**
  String get holidaySaintGeorge;

  /// No description provided for @holidayWomensDay.
  ///
  /// In en, this message translates to:
  /// **'International Women’s Day'**
  String get holidayWomensDay;

  /// No description provided for @holidaySaintPatrick.
  ///
  /// In en, this message translates to:
  /// **'Saint Patrick’s Day'**
  String get holidaySaintPatrick;

  /// No description provided for @holidayAprilFools.
  ///
  /// In en, this message translates to:
  /// **'April Fools’ Day'**
  String get holidayAprilFools;

  /// No description provided for @holidayInternationalCatDay.
  ///
  /// In en, this message translates to:
  /// **'International Cat Day'**
  String get holidayInternationalCatDay;

  /// No description provided for @holidayInternationalDogDay.
  ///
  /// In en, this message translates to:
  /// **'International Dog Day'**
  String get holidayInternationalDogDay;

  /// No description provided for @holidayWorldTourismDay.
  ///
  /// In en, this message translates to:
  /// **'World Tourism Day'**
  String get holidayWorldTourismDay;

  /// No description provided for @holidayInternationalCoffeeDay.
  ///
  /// In en, this message translates to:
  /// **'International Coffee Day'**
  String get holidayInternationalCoffeeDay;

  /// No description provided for @holidayInternationalMusicDay.
  ///
  /// In en, this message translates to:
  /// **'International Music Day'**
  String get holidayInternationalMusicDay;

  /// No description provided for @holidayWorldSmileDay.
  ///
  /// In en, this message translates to:
  /// **'World Smile Day'**
  String get holidayWorldSmileDay;

  /// No description provided for @holidayWorldAnimalDay.
  ///
  /// In en, this message translates to:
  /// **'World Animal Day'**
  String get holidayWorldAnimalDay;

  /// No description provided for @holidayWorldKindnessDay.
  ///
  /// In en, this message translates to:
  /// **'World Kindness Day'**
  String get holidayWorldKindnessDay;

  /// No description provided for @holidayInternationalMensDay.
  ///
  /// In en, this message translates to:
  /// **'International Men’s Day'**
  String get holidayInternationalMensDay;

  /// No description provided for @holidayInternationalHappinessDay.
  ///
  /// In en, this message translates to:
  /// **'International Day of Happiness'**
  String get holidayInternationalHappinessDay;

  /// No description provided for @holidayWorldHealthDay.
  ///
  /// In en, this message translates to:
  /// **'World Health Day'**
  String get holidayWorldHealthDay;

  /// No description provided for @holidayEarthDay.
  ///
  /// In en, this message translates to:
  /// **'Earth Day'**
  String get holidayEarthDay;

  /// No description provided for @holidayWorldBookDay.
  ///
  /// In en, this message translates to:
  /// **'World Book Day'**
  String get holidayWorldBookDay;

  /// No description provided for @holidayMothersDay.
  ///
  /// In en, this message translates to:
  /// **'Mother’s Day'**
  String get holidayMothersDay;

  /// No description provided for @holidayInternationalFamilyDay.
  ///
  /// In en, this message translates to:
  /// **'International Day of Families'**
  String get holidayInternationalFamilyDay;

  /// No description provided for @holidayWorldOceansDay.
  ///
  /// In en, this message translates to:
  /// **'World Oceans Day'**
  String get holidayWorldOceansDay;

  /// No description provided for @holidayFathersDay.
  ///
  /// In en, this message translates to:
  /// **'Father’s Day'**
  String get holidayFathersDay;

  /// No description provided for @holidayInternationalYogaDay.
  ///
  /// In en, this message translates to:
  /// **'International Day of Yoga'**
  String get holidayInternationalYogaDay;

  /// No description provided for @holidayInternationalFriendshipDay.
  ///
  /// In en, this message translates to:
  /// **'International Day of Friendship'**
  String get holidayInternationalFriendshipDay;

  /// No description provided for @holidayInternationalPeaceDay.
  ///
  /// In en, this message translates to:
  /// **'International Day of Peace'**
  String get holidayInternationalPeaceDay;

  /// No description provided for @holidayWorldMentalHealthDay.
  ///
  /// In en, this message translates to:
  /// **'World Mental Health Day'**
  String get holidayWorldMentalHealthDay;

  /// No description provided for @holidayWorldChildrensDay.
  ///
  /// In en, this message translates to:
  /// **'World Children’s Day'**
  String get holidayWorldChildrensDay;

  /// No description provided for @holidayWorldMeditationDay.
  ///
  /// In en, this message translates to:
  /// **'World Meditation Day'**
  String get holidayWorldMeditationDay;

  /// No description provided for @holidayUkraineUnity.
  ///
  /// In en, this message translates to:
  /// **'Unity Day of Ukraine'**
  String get holidayUkraineUnity;

  /// No description provided for @holidayUkraineTrinity.
  ///
  /// In en, this message translates to:
  /// **'Pentecost'**
  String get holidayUkraineTrinity;

  /// No description provided for @holidayIvanKupala.
  ///
  /// In en, this message translates to:
  /// **'Ivan Kupala'**
  String get holidayIvanKupala;

  /// No description provided for @holidayUkraineStatehood.
  ///
  /// In en, this message translates to:
  /// **'Ukrainian Statehood Day'**
  String get holidayUkraineStatehood;

  /// No description provided for @holidayUkraineFlag.
  ///
  /// In en, this message translates to:
  /// **'National Flag Day of Ukraine'**
  String get holidayUkraineFlag;

  /// No description provided for @holidayUkraineDefenders.
  ///
  /// In en, this message translates to:
  /// **'Defenders of Ukraine Day'**
  String get holidayUkraineDefenders;

  /// No description provided for @holidayUkraineArmedForces.
  ///
  /// In en, this message translates to:
  /// **'Armed Forces Day of Ukraine'**
  String get holidayUkraineArmedForces;

  /// No description provided for @holidayBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get holidayBirthday;

  /// No description provided for @holidayBirthdaySet.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get holidayBirthdaySet;

  /// No description provided for @holidayBirthdayHint.
  ///
  /// In en, this message translates to:
  /// **'Only the month and day are saved. The theme appears on this device only on your birthday.'**
  String get holidayBirthdayHint;

  /// No description provided for @holidayBirthdayRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove date'**
  String get holidayBirthdayRemove;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get systemLanguage;

  /// No description provided for @languageSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Language syncs across your account. With “System language”, each device uses its own language.'**
  String get languageSyncHint;

  /// No description provided for @searchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Find a language'**
  String get searchLanguage;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No languages found'**
  String get noResults;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @localOnly.
  ///
  /// In en, this message translates to:
  /// **'Only on this device'**
  String get localOnly;

  /// No description provided for @monthEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries this month'**
  String get monthEmpty;

  /// No description provided for @weekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your first entry to see your stats.'**
  String get weekEmpty;

  /// No description provided for @entries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get entries;

  /// No description provided for @lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastWeek;

  /// No description provided for @averageMood.
  ///
  /// In en, this message translates to:
  /// **'Average mood'**
  String get averageMood;

  /// No description provided for @mood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get mood;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @noEntry.
  ///
  /// In en, this message translates to:
  /// **'No entry for this day'**
  String get noEntry;

  /// No description provided for @editDay.
  ///
  /// In en, this message translates to:
  /// **'Open in Day'**
  String get editDay;

  /// No description provided for @statsAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get statsAllTime;

  /// No description provided for @statsCustomDates.
  ///
  /// In en, this message translates to:
  /// **'Custom dates'**
  String get statsCustomDates;

  /// No description provided for @statsEmptyRange.
  ///
  /// In en, this message translates to:
  /// **'No data for these dates'**
  String get statsEmptyRange;

  /// No description provided for @statsCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare with previous period'**
  String get statsCompare;

  /// No description provided for @statsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get statsReset;

  /// No description provided for @statsAreas.
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get statsAreas;

  /// No description provided for @statsMyAi.
  ///
  /// In en, this message translates to:
  /// **'My AI'**
  String get statsMyAi;

  /// No description provided for @statsCards.
  ///
  /// In en, this message translates to:
  /// **'Customize metrics'**
  String get statsCards;

  /// No description provided for @statsByArea.
  ///
  /// In en, this message translates to:
  /// **'Metrics by area'**
  String get statsByArea;

  /// No description provided for @statsCompletedDaily.
  ///
  /// In en, this message translates to:
  /// **'Completed by day'**
  String get statsCompletedDaily;

  /// No description provided for @statsRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get statsRemaining;

  /// No description provided for @statsMultiHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a name for one area or check multiple areas.'**
  String get statsMultiHint;

  /// No description provided for @statsSeparate.
  ///
  /// In en, this message translates to:
  /// **'Focus and timer hours are counted separately.'**
  String get statsSeparate;

  /// No description provided for @statsLow.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get statsLow;

  /// No description provided for @statsHigh.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get statsHigh;

  /// No description provided for @statsDaily.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get statsDaily;

  /// No description provided for @statsSavedTimers.
  ///
  /// In en, this message translates to:
  /// **'Saved timer time'**
  String get statsSavedTimers;

  /// No description provided for @statsTimerHint.
  ///
  /// In en, this message translates to:
  /// **'Completing a task pauses its timers and keeps the time tracked.'**
  String get statsTimerHint;

  /// No description provided for @statsShortGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get statsShortGoals;

  /// No description provided for @statsShortFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get statsShortFocus;

  /// No description provided for @statsShortMeetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get statsShortMeetings;

  /// No description provided for @statsAiIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a period, areas and metrics. Preview the report, then copy it with the prompt and paste it into your AI chat.'**
  String get statsAiIntro;

  /// No description provided for @statsAiPrompt.
  ///
  /// In en, this message translates to:
  /// **'This is a report from my Denoti journal. Reply in English. Use only the data shown. If I included a question, answer it first. Highlight patterns, compare periods when available and suggest two practical next steps. Point out gaps and don’t treat missing values as zero.'**
  String get statsAiPrompt;

  /// No description provided for @statsAiNoteCount.
  ///
  /// In en, this message translates to:
  /// **'Number of notes'**
  String get statsAiNoteCount;

  /// No description provided for @statsAiDaysWithData.
  ///
  /// In en, this message translates to:
  /// **'Only days with data'**
  String get statsAiDaysWithData;

  /// No description provided for @statsAiWeeklyGoals.
  ///
  /// In en, this message translates to:
  /// **'Weekly goals'**
  String get statsAiWeeklyGoals;

  /// No description provided for @statsAiSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get statsAiSummary;

  /// No description provided for @statsAiMetrics.
  ///
  /// In en, this message translates to:
  /// **'Include in report'**
  String get statsAiMetrics;

  /// No description provided for @statsAiQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question for AI'**
  String get statsAiQuestion;

  /// No description provided for @statsAiTemplates.
  ///
  /// In en, this message translates to:
  /// **'Question templates'**
  String get statsAiTemplates;

  /// No description provided for @statsAiPatterns.
  ///
  /// In en, this message translates to:
  /// **'Find patterns'**
  String get statsAiPatterns;

  /// No description provided for @statsAiCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare periods'**
  String get statsAiCompare;

  /// No description provided for @statsAiPlan.
  ///
  /// In en, this message translates to:
  /// **'Suggest a plan'**
  String get statsAiPlan;

  /// No description provided for @statsAiNoQuestion.
  ///
  /// In en, this message translates to:
  /// **'No question'**
  String get statsAiNoQuestion;

  /// No description provided for @statsAiExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded from the report'**
  String get statsAiExcluded;

  /// No description provided for @statsAiPrivate.
  ///
  /// In en, this message translates to:
  /// **'Entry and note text, attachments, task and custom area names, private trackers, Apple Health data, screen time and calendar events. Only heart ratings are included for Relationships.'**
  String get statsAiPrivate;

  /// No description provided for @statsAiOpen.
  ///
  /// In en, this message translates to:
  /// **'Preview report'**
  String get statsAiOpen;

  /// No description provided for @statsAiPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get statsAiPreview;

  /// No description provided for @statsAiMissing.
  ///
  /// In en, this message translates to:
  /// **'—  No value for this day'**
  String get statsAiMissing;

  /// No description provided for @statsAiSelect.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one metric'**
  String get statsAiSelect;

  /// No description provided for @statsAiNoData.
  ///
  /// In en, this message translates to:
  /// **'No data to report'**
  String get statsAiNoData;

  /// No description provided for @statsAiCopied.
  ///
  /// In en, this message translates to:
  /// **'Report copied'**
  String get statsAiCopied;

  /// No description provided for @statsAiFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not share the report. Try another option.'**
  String get statsAiFailed;

  /// No description provided for @statsOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get statsOverview;

  /// No description provided for @calendarAll.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get calendarAll;

  /// No description provided for @calendarDots.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get calendarDots;

  /// No description provided for @calendarScores.
  ///
  /// In en, this message translates to:
  /// **'Scores'**
  String get calendarScores;

  /// No description provided for @calendarFaces.
  ///
  /// In en, this message translates to:
  /// **'Faces'**
  String get calendarFaces;

  /// No description provided for @calendarFilter.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get calendarFilter;

  /// No description provided for @calendarFilterHint.
  ///
  /// In en, this message translates to:
  /// **'What should appear below each date?'**
  String get calendarFilterHint;

  /// No description provided for @calendarMood.
  ///
  /// In en, this message translates to:
  /// **'Daily mood'**
  String get calendarMood;

  /// No description provided for @calendarUnrated.
  ///
  /// In en, this message translates to:
  /// **'Unrated'**
  String get calendarUnrated;

  /// No description provided for @calendarAreaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entry for this area on this day'**
  String get calendarAreaEmpty;

  /// No description provided for @calendarDotsHint.
  ///
  /// In en, this message translates to:
  /// **'A dot marks a day with an entry.'**
  String get calendarDotsHint;

  /// No description provided for @calendarHeartHint.
  ///
  /// In en, this message translates to:
  /// **'The heart shows the rating for the day.'**
  String get calendarHeartHint;

  /// No description provided for @calendarAreaScore.
  ///
  /// In en, this message translates to:
  /// **'Area rating'**
  String get calendarAreaScore;

  /// No description provided for @calendarDayDetails.
  ///
  /// In en, this message translates to:
  /// **'Daily entry'**
  String get calendarDayDetails;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dataInfo.
  ///
  /// In en, this message translates to:
  /// **'Your journal'**
  String get dataInfo;

  /// No description provided for @recentEntries.
  ///
  /// In en, this message translates to:
  /// **'Recent entries'**
  String get recentEntries;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @noMood.
  ///
  /// In en, this message translates to:
  /// **'Mood not set'**
  String get noMood;

  /// No description provided for @editLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get editLanguage;

  /// No description provided for @migrationWarning.
  ///
  /// In en, this message translates to:
  /// **'Some older entries couldn’t be imported. The originals are still on this device.'**
  String get migrationWarning;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @areas.
  ///
  /// In en, this message translates to:
  /// **'Life areas'**
  String get areas;

  /// No description provided for @manageAreas.
  ///
  /// In en, this message translates to:
  /// **'Manage areas'**
  String get manageAreas;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @addArea.
  ///
  /// In en, this message translates to:
  /// **'Add area'**
  String get addArea;

  /// No description provided for @editArea.
  ///
  /// In en, this message translates to:
  /// **'Edit area'**
  String get editArea;

  /// No description provided for @areaName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get areaName;

  /// No description provided for @areaExample.
  ///
  /// In en, this message translates to:
  /// **'For example, reading'**
  String get areaExample;

  /// No description provided for @areaScale.
  ///
  /// In en, this message translates to:
  /// **'Rating scale'**
  String get areaScale;

  /// No description provided for @faces.
  ///
  /// In en, this message translates to:
  /// **'Faces'**
  String get faces;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points 1–5'**
  String get points;

  /// No description provided for @hearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get hearts;

  /// No description provided for @heartLow.
  ///
  /// In en, this message translates to:
  /// **'Difficult'**
  String get heartLow;

  /// No description provided for @heartHigh.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get heartHigh;

  /// No description provided for @scaleHint.
  ///
  /// In en, this message translates to:
  /// **'New ratings will use this scale. Past ratings keep their original scale.'**
  String get scaleHint;

  /// No description provided for @metricName.
  ///
  /// In en, this message translates to:
  /// **'Extra number field'**
  String get metricName;

  /// No description provided for @metricExample.
  ///
  /// In en, this message translates to:
  /// **'For example, pages'**
  String get metricExample;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @showInJournal.
  ///
  /// In en, this message translates to:
  /// **'Show in journal'**
  String get showInJournal;

  /// No description provided for @saveArea.
  ///
  /// In en, this message translates to:
  /// **'Save area'**
  String get saveArea;

  /// No description provided for @emptyName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get emptyName;

  /// No description provided for @duplicateName.
  ///
  /// In en, this message translates to:
  /// **'This name is already taken'**
  String get duplicateName;

  /// No description provided for @hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hidden;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @sport.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get sport;

  /// No description provided for @love.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get love;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hours;

  /// No description provided for @walk.
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get walk;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @savedState.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedState;

  /// No description provided for @dayEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get dayEdit;

  /// No description provided for @dayDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get dayDiscard;

  /// No description provided for @dayDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this draft?'**
  String get dayDiscardTitle;

  /// No description provided for @dayDiscardHint.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes for this day will be lost. Any saved entry will stay intact.'**
  String get dayDiscardHint;

  /// No description provided for @dayDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get dayDelete;

  /// No description provided for @dayDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the entry for {date}?'**
  String dayDeleteTitle(String date);

  /// No description provided for @dayDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'This removes the mood, journal text, area ratings and comments, and draft for this day. Linked notes and tracker history stay intact. You can’t undo this action.'**
  String get dayDeleteHint;

  /// No description provided for @dayDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get dayDeleted;

  /// No description provided for @dayDraftError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the draft on this device.'**
  String get dayDraftError;

  /// No description provided for @dayInvalidFields.
  ///
  /// In en, this message translates to:
  /// **'Check the values in the area fields'**
  String get dayInvalidFields;

  /// No description provided for @dayDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the entry. Try again.'**
  String get dayDeleteError;

  /// No description provided for @dayActions.
  ///
  /// In en, this message translates to:
  /// **'Entry actions'**
  String get dayActions;

  /// No description provided for @dayReadOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get dayReadOnly;

  /// No description provided for @dayOlderDrafts.
  ///
  /// In en, this message translates to:
  /// **'Older drafts'**
  String get dayOlderDrafts;

  /// No description provided for @dayReadOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'You can edit today and the five previous days.'**
  String get dayReadOnlyHint;

  /// No description provided for @dayGoalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a goal'**
  String get dayGoalAdd;

  /// No description provided for @dayGoalHint.
  ///
  /// In en, this message translates to:
  /// **'For example, walk three times a week.'**
  String get dayGoalHint;

  /// No description provided for @dayGoalWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk more'**
  String get dayGoalWalk;

  /// No description provided for @dayGoalWork.
  ///
  /// In en, this message translates to:
  /// **'Write a work note'**
  String get dayGoalWork;

  /// No description provided for @dayGoalFrequency.
  ///
  /// In en, this message translates to:
  /// **'Days per week'**
  String get dayGoalFrequency;

  /// No description provided for @dayGoalMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minimum walk duration'**
  String get dayGoalMinutes;

  /// No description provided for @dayGoalSave.
  ///
  /// In en, this message translates to:
  /// **'Save goal'**
  String get dayGoalSave;

  /// No description provided for @dayGoalEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get dayGoalEdit;

  /// No description provided for @dayGoalRemove.
  ///
  /// In en, this message translates to:
  /// **'Delete goal'**
  String get dayGoalRemove;

  /// No description provided for @dayGoalRule.
  ///
  /// In en, this message translates to:
  /// **'Only saved entries for this week count.'**
  String get dayGoalRule;

  /// No description provided for @dayGoalError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update the goal. Try again.'**
  String get dayGoalError;

  /// No description provided for @dayGoalProgress.
  ///
  /// In en, this message translates to:
  /// **'{count} of {target}'**
  String dayGoalProgress(String count, String target);

  /// No description provided for @dayGoalWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly goal'**
  String get dayGoalWeek;

  /// No description provided for @areaNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get areaNote;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get invalidNumber;

  /// No description provided for @manageHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an area to edit it. Drag the handle to reorder.'**
  String get manageHint;

  /// No description provided for @removeArea.
  ///
  /// In en, this message translates to:
  /// **'Remove area'**
  String get removeArea;

  /// No description provided for @removeAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Past entries will stay. You can restore this area from “Add area”.'**
  String get removeAreaHint;

  /// No description provided for @removeCycleHint.
  ///
  /// In en, this message translates to:
  /// **'Cycle reminders will also be turned off.'**
  String get removeCycleHint;

  /// No description provided for @removeLoveHint.
  ///
  /// In en, this message translates to:
  /// **'The counter will turn off.'**
  String get removeLoveHint;

  /// No description provided for @dragArea.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get dragArea;

  /// No description provided for @areaTemplates.
  ///
  /// In en, this message translates to:
  /// **'Built-in areas'**
  String get areaTemplates;

  /// No description provided for @restoreArea.
  ///
  /// In en, this message translates to:
  /// **'Restore area'**
  String get restoreArea;

  /// No description provided for @customArea.
  ///
  /// In en, this message translates to:
  /// **'Custom area'**
  String get customArea;

  /// No description provided for @removedAreas.
  ///
  /// In en, this message translates to:
  /// **'Removed areas'**
  String get removedAreas;

  /// No description provided for @activeArea.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get activeArea;

  /// No description provided for @enableArea.
  ///
  /// In en, this message translates to:
  /// **'Add to journal'**
  String get enableArea;

  /// No description provided for @privateTrackers.
  ///
  /// In en, this message translates to:
  /// **'Trackers'**
  String get privateTrackers;

  /// No description provided for @privacyHint.
  ///
  /// In en, this message translates to:
  /// **'When sync is on, verified devices share counter settings and daily counts. Cycle data stays on this device.'**
  String get privacyHint;

  /// No description provided for @emojiCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get emojiCounter;

  /// No description provided for @counterHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an emoji for the counter in Relationships.'**
  String get counterHint;

  /// No description provided for @counterStats.
  ///
  /// In en, this message translates to:
  /// **'Counter history'**
  String get counterStats;

  /// No description provided for @counterUp.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get counterUp;

  /// No description provided for @counterDown.
  ///
  /// In en, this message translates to:
  /// **'Subtract one'**
  String get counterDown;

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get activeDays;

  /// No description provided for @totalCount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalCount;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @withEvents.
  ///
  /// In en, this message translates to:
  /// **'Days with events'**
  String get withEvents;

  /// No description provided for @withoutEvents.
  ///
  /// In en, this message translates to:
  /// **'Other recorded days'**
  String get withoutEvents;

  /// No description provided for @noEvents.
  ///
  /// In en, this message translates to:
  /// **'No saved events for this period'**
  String get noEvents;

  /// No description provided for @cycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle'**
  String get cycle;

  /// No description provided for @cycleDay.
  ///
  /// In en, this message translates to:
  /// **'Cycle day'**
  String get cycleDay;

  /// No description provided for @periodDay.
  ///
  /// In en, this message translates to:
  /// **'Day of period'**
  String get periodDay;

  /// No description provided for @estimatedStart.
  ///
  /// In en, this message translates to:
  /// **'Estimated next start'**
  String get estimatedStart;

  /// No description provided for @estimateHint.
  ///
  /// In en, this message translates to:
  /// **'Dates are approximate. Do not use them for contraception.'**
  String get estimateHint;

  /// No description provided for @periodStart.
  ///
  /// In en, this message translates to:
  /// **'Start period'**
  String get periodStart;

  /// No description provided for @periodEnd.
  ///
  /// In en, this message translates to:
  /// **'End period'**
  String get periodEnd;

  /// No description provided for @periodHistory.
  ///
  /// In en, this message translates to:
  /// **'Period calendar'**
  String get periodHistory;

  /// No description provided for @periodOverlap.
  ///
  /// In en, this message translates to:
  /// **'Check the dates. Periods cannot overlap or start in the future.'**
  String get periodOverlap;

  /// No description provided for @flow.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get flow;

  /// No description provided for @lightFlow.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightFlow;

  /// No description provided for @mediumFlow.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get mediumFlow;

  /// No description provided for @heavyFlow.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get heavyFlow;

  /// No description provided for @feeling.
  ///
  /// In en, this message translates to:
  /// **'How you feel'**
  String get feeling;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @pain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get pain;

  /// No description provided for @tired.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get tired;

  /// No description provided for @bloating.
  ///
  /// In en, this message translates to:
  /// **'Bloating'**
  String get bloating;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cycleDayHint.
  ///
  /// In en, this message translates to:
  /// **'Details are saved automatically with the day’s entry.'**
  String get cycleDayHint;

  /// No description provided for @addPeriod.
  ///
  /// In en, this message translates to:
  /// **'Add period'**
  String get addPeriod;

  /// No description provided for @editPeriod.
  ///
  /// In en, this message translates to:
  /// **'Edit dates'**
  String get editPeriod;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get endDate;

  /// No description provided for @ongoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get ongoing;

  /// No description provided for @removePeriod.
  ///
  /// In en, this message translates to:
  /// **'Delete dates'**
  String get removePeriod;

  /// No description provided for @removePeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Only the dates will be deleted. Daily details will stay.'**
  String get removePeriodHint;

  /// No description provided for @noPeriods.
  ///
  /// In en, this message translates to:
  /// **'Add the dates of your last period to start tracking.'**
  String get noPeriods;

  /// No description provided for @cycleLength.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get cycleLength;

  /// No description provided for @periodLength.
  ///
  /// In en, this message translates to:
  /// **'Period length'**
  String get periodLength;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysUnit;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @cycleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your usual lengths in days if known. After three full cycles, estimates use your recent history.'**
  String get cycleHint;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Private reminder'**
  String get reminder;

  /// No description provided for @reminderHint.
  ///
  /// In en, this message translates to:
  /// **'On the estimated start date, without personal details.'**
  String get reminderHint;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'Take a moment for yourself.'**
  String get reminderBody;

  /// No description provided for @reminderError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t set the reminder. Check notification permissions.'**
  String get reminderError;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @lengthError.
  ///
  /// In en, this message translates to:
  /// **'Use whole days. Period length cannot exceed cycle length.'**
  String get lengthError;

  /// No description provided for @cycleDetails.
  ///
  /// In en, this message translates to:
  /// **'Daily check-ins'**
  String get cycleDetails;

  /// No description provided for @areaIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Area icon'**
  String get areaIconTitle;

  /// No description provided for @areaQuestionLabel.
  ///
  /// In en, this message translates to:
  /// **'Note prompt'**
  String get areaQuestionLabel;

  /// No description provided for @areaQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'What stood out?'**
  String get areaQuestionHint;

  /// No description provided for @areaWorkPrompt.
  ///
  /// In en, this message translates to:
  /// **'What went well today?'**
  String get areaWorkPrompt;

  /// No description provided for @areaSportPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your workout?'**
  String get areaSportPrompt;

  /// No description provided for @areaLovePrompt.
  ///
  /// In en, this message translates to:
  /// **'What brought us closer today?'**
  String get areaLovePrompt;

  /// No description provided for @areaSleepPrompt.
  ///
  /// In en, this message translates to:
  /// **'How did you sleep?'**
  String get areaSleepPrompt;

  /// No description provided for @areaPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal card preview'**
  String get areaPreviewTitle;

  /// No description provided for @areaCreate.
  ///
  /// In en, this message translates to:
  /// **'Create area'**
  String get areaCreate;

  /// No description provided for @areaCreated.
  ///
  /// In en, this message translates to:
  /// **'Area added'**
  String get areaCreated;

  /// No description provided for @areaFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily fields'**
  String get areaFieldsTitle;

  /// No description provided for @areaAddField.
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get areaAddField;

  /// No description provided for @areaEditField.
  ///
  /// In en, this message translates to:
  /// **'Edit field'**
  String get areaEditField;

  /// No description provided for @areaRemoveField.
  ///
  /// In en, this message translates to:
  /// **'Remove field'**
  String get areaRemoveField;

  /// No description provided for @areaRemoveFieldHint.
  ///
  /// In en, this message translates to:
  /// **'This field will no longer appear in new entries. Previous answers will be kept.'**
  String get areaRemoveFieldHint;

  /// No description provided for @areaFieldName.
  ///
  /// In en, this message translates to:
  /// **'Field name'**
  String get areaFieldName;

  /// No description provided for @areaFieldDuplicate.
  ///
  /// In en, this message translates to:
  /// **'A field with this name already exists'**
  String get areaFieldDuplicate;

  /// No description provided for @areaFieldKind.
  ///
  /// In en, this message translates to:
  /// **'Answer type'**
  String get areaFieldKind;

  /// No description provided for @areaFieldNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get areaFieldNumber;

  /// No description provided for @areaFieldText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get areaFieldText;

  /// No description provided for @areaFieldYesNo.
  ///
  /// In en, this message translates to:
  /// **'Yes or no'**
  String get areaFieldYesNo;

  /// No description provided for @areaYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get areaYes;

  /// No description provided for @areaNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get areaNo;

  /// No description provided for @areaFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus time'**
  String get areaFocus;

  /// No description provided for @areaMeetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get areaMeetings;

  /// No description provided for @areaDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get areaDistance;

  /// No description provided for @areaTogether.
  ///
  /// In en, this message translates to:
  /// **'Time together'**
  String get areaTogether;

  /// No description provided for @areaKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get areaKm;

  /// No description provided for @areaExpandNote.
  ///
  /// In en, this message translates to:
  /// **'Expand note'**
  String get areaExpandNote;

  /// No description provided for @areaApplyNote.
  ///
  /// In en, this message translates to:
  /// **'Back to daily entry'**
  String get areaApplyNote;

  /// No description provided for @areaDecimalHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from 0 to 999999 with up to three decimal places.'**
  String get areaDecimalHint;

  /// No description provided for @areaNoteLimit.
  ///
  /// In en, this message translates to:
  /// **'Up to 2,000 characters'**
  String get areaNoteLimit;

  /// No description provided for @areaPreviousField.
  ///
  /// In en, this message translates to:
  /// **'Field from a previous entry'**
  String get areaPreviousField;

  /// No description provided for @areaAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get areaAnswerHint;

  /// No description provided for @areaFieldSample.
  ///
  /// In en, this message translates to:
  /// **'Journal preview'**
  String get areaFieldSample;

  /// No description provided for @areaFieldOptional.
  ///
  /// In en, this message translates to:
  /// **'All fields are optional.'**
  String get areaFieldOptional;

  /// No description provided for @areaFieldAdded.
  ///
  /// In en, this message translates to:
  /// **'Field added'**
  String get areaFieldAdded;

  /// No description provided for @areaGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get areaGood;

  /// No description provided for @cycleNoEstimate.
  ///
  /// In en, this message translates to:
  /// **'Add a start date and your usual cycle length, or log four start dates for an estimate.'**
  String get cycleNoEstimate;

  /// No description provided for @cycleMissed.
  ///
  /// In en, this message translates to:
  /// **'The estimated date has passed. Add any missing dates to update the estimate.'**
  String get cycleMissed;

  /// No description provided for @cycleOpen.
  ///
  /// In en, this message translates to:
  /// **'Add the last day when the period ends.'**
  String get cycleOpen;

  /// No description provided for @privateOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved separately from the journal. This won’t change the day’s other entries.'**
  String get privateOnly;

  /// No description provided for @editCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Edit daily details'**
  String get editCheckIn;

  /// No description provided for @privateDraft.
  ///
  /// In en, this message translates to:
  /// **'Includes your unsaved changes for this date.'**
  String get privateDraft;

  /// No description provided for @privateNoData.
  ///
  /// In en, this message translates to:
  /// **'No marks on this date'**
  String get privateNoData;

  /// No description provided for @editCounter.
  ///
  /// In en, this message translates to:
  /// **'Edit count'**
  String get editCounter;

  /// No description provided for @privateCounterHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a date to add or edit events. Set the count to zero to remove the mark.'**
  String get privateCounterHint;

  /// No description provided for @privateRestore.
  ///
  /// In en, this message translates to:
  /// **'Turn the tracker back on to see your history. Reminders stay off until you enable them again.'**
  String get privateRestore;

  /// No description provided for @privateCounterHidden.
  ///
  /// In en, this message translates to:
  /// **'To see the counter in your day, show the Relationships area.'**
  String get privateCounterHidden;

  /// No description provided for @voiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceTitle;

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get voiceStart;

  /// No description provided for @voiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get voiceRecording;

  /// No description provided for @voicePaused.
  ///
  /// In en, this message translates to:
  /// **'Recording paused'**
  String get voicePaused;

  /// No description provided for @voiceResume.
  ///
  /// In en, this message translates to:
  /// **'Resume recording'**
  String get voiceResume;

  /// No description provided for @voicePause.
  ///
  /// In en, this message translates to:
  /// **'Pause recording'**
  String get voicePause;

  /// No description provided for @voiceFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish recording'**
  String get voiceFinish;

  /// No description provided for @voicePlay.
  ///
  /// In en, this message translates to:
  /// **'Listen to recording'**
  String get voicePlay;

  /// No description provided for @voicePausePlay.
  ///
  /// In en, this message translates to:
  /// **'Pause playback'**
  String get voicePausePlay;

  /// No description provided for @voiceRedo.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get voiceRedo;

  /// No description provided for @voiceHint.
  ///
  /// In en, this message translates to:
  /// **'Audio sync requires separate consent. You can add text to your entry.'**
  String get voiceHint;

  /// No description provided for @voicePermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access for Denoti in system settings to record a voice note.'**
  String get voicePermission;

  /// No description provided for @voiceInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Recording interrupted. Check the audio before continuing.'**
  String get voiceInterrupted;

  /// No description provided for @voiceTooShort.
  ///
  /// In en, this message translates to:
  /// **'Recording too short. Try again.'**
  String get voiceTooShort;

  /// No description provided for @voiceLimit.
  ///
  /// In en, this message translates to:
  /// **'Recording limit reached (10 minutes).'**
  String get voiceLimit;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No microphone available. Check the input device.'**
  String get voiceUnavailable;

  /// No description provided for @voiceError.
  ///
  /// In en, this message translates to:
  /// **'Audio unavailable. Try again.'**
  String get voiceError;

  /// No description provided for @voiceDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Voice recording saved to the day’s draft'**
  String get voiceDraftSaved;

  /// No description provided for @mediaNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage. Free up space and try again.'**
  String get mediaNoSpace;

  /// No description provided for @mediaAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach to entry'**
  String get mediaAttach;

  /// No description provided for @mediaDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get mediaDiscardTitle;

  /// No description provided for @mediaDiscardHint.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes to this attachment will be lost. Your entry will stay as it was.'**
  String get mediaDiscardHint;

  /// No description provided for @mediaDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get mediaDiscard;

  /// No description provided for @inkTitle.
  ///
  /// In en, this message translates to:
  /// **'Handwritten note'**
  String get inkTitle;

  /// No description provided for @inkPen.
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get inkPen;

  /// No description provided for @inkEraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get inkEraser;

  /// No description provided for @inkUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get inkUndo;

  /// No description provided for @inkRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get inkRedo;

  /// No description provided for @inkClear.
  ///
  /// In en, this message translates to:
  /// **'Clear canvas'**
  String get inkClear;

  /// No description provided for @inkPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get inkPreview;

  /// No description provided for @inkEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit drawing'**
  String get inkEdit;

  /// No description provided for @inkHint.
  ///
  /// In en, this message translates to:
  /// **'Write with a stylus, finger or mouse. Your note is saved as a drawing.'**
  String get inkHint;

  /// No description provided for @inkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the drawing.'**
  String get inkError;

  /// No description provided for @inkColor.
  ///
  /// In en, this message translates to:
  /// **'Pen color'**
  String get inkColor;

  /// No description provided for @inkSize.
  ///
  /// In en, this message translates to:
  /// **'Stroke width'**
  String get inkSize;

  /// No description provided for @inkLimit.
  ///
  /// In en, this message translates to:
  /// **'Drawing limit reached. Undo a stroke or clear the canvas.'**
  String get inkLimit;

  /// No description provided for @mediaVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get mediaVoice;

  /// No description provided for @mediaInk.
  ///
  /// In en, this message translates to:
  /// **'Handwriting'**
  String get mediaInk;

  /// No description provided for @mediaRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove attachment'**
  String get mediaRemove;

  /// No description provided for @mediaRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Other notes will stay.'**
  String get mediaRemoveHint;

  /// No description provided for @mediaOpenError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the attachment. Try again.'**
  String get mediaOpenError;

  /// No description provided for @mediaMicUsage.
  ///
  /// In en, this message translates to:
  /// **'Record a voice note to attach to your day. Audio sync requires separate consent.'**
  String get mediaMicUsage;

  /// No description provided for @voicePlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get voicePlaying;

  /// No description provided for @journalPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal reminders'**
  String get journalPromptTitle;

  /// No description provided for @journalPromptQuestion.
  ///
  /// In en, this message translates to:
  /// **'When should we remind you to write?'**
  String get journalPromptQuestion;

  /// No description provided for @journalPromptBody.
  ///
  /// In en, this message translates to:
  /// **'How was your day? Take a moment to write.'**
  String get journalPromptBody;

  /// No description provided for @journalMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get journalMorning;

  /// No description provided for @journalNoon.
  ///
  /// In en, this message translates to:
  /// **'Lunchtime'**
  String get journalNoon;

  /// No description provided for @journalEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get journalEvening;

  /// No description provided for @journalCustomTime.
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get journalCustomTime;

  /// No description provided for @journalWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Days of the week'**
  String get journalWeekdays;

  /// No description provided for @journalChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day of the week.'**
  String get journalChooseDay;

  /// No description provided for @journalSkipSaved.
  ///
  /// In en, this message translates to:
  /// **'Skip reminders after saving today’s entry'**
  String get journalSkipSaved;

  /// No description provided for @journalSameTime.
  ///
  /// In en, this message translates to:
  /// **'If two times match, you’ll get just one notification.'**
  String get journalSameTime;

  /// No description provided for @journalCustomHint.
  ///
  /// In en, this message translates to:
  /// **'You can combine a custom time with other reminders.'**
  String get journalCustomHint;

  /// No description provided for @journalChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose the hour and minute.'**
  String get journalChooseTime;

  /// No description provided for @journalPermissionHint.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Denoti to receive reminders.'**
  String get journalPermissionHint;

  /// No description provided for @journalTimeHint.
  ///
  /// In en, this message translates to:
  /// **'You can choose more than one option.'**
  String get journalTimeHint;

  /// No description provided for @journalChooseSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose a reminder time.'**
  String get journalChooseSlot;

  /// No description provided for @journalSavedToday.
  ///
  /// In en, this message translates to:
  /// **'Today’s entry is already saved.'**
  String get journalSavedToday;

  /// No description provided for @journalOtherReminders.
  ///
  /// In en, this message translates to:
  /// **'Other reminders'**
  String get journalOtherReminders;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'My goals'**
  String get goalsTitle;

  /// No description provided for @goalNew.
  ///
  /// In en, this message translates to:
  /// **'New goal'**
  String get goalNew;

  /// No description provided for @goalCreate.
  ///
  /// In en, this message translates to:
  /// **'Create goal'**
  String get goalCreate;

  /// No description provided for @goalName.
  ///
  /// In en, this message translates to:
  /// **'Goal name'**
  String get goalName;

  /// No description provided for @goalArea.
  ///
  /// In en, this message translates to:
  /// **'Life area'**
  String get goalArea;

  /// No description provided for @goalRuleTitle.
  ///
  /// In en, this message translates to:
  /// **'How to make a day count'**
  String get goalRuleTitle;

  /// No description provided for @goalNoteRule.
  ///
  /// In en, this message translates to:
  /// **'Write a note in the selected area. Only one entry per day counts.'**
  String get goalNoteRule;

  /// No description provided for @goalWalkRule.
  ///
  /// In en, this message translates to:
  /// **'Under Exercise, select Walk and enter the duration.'**
  String get goalWalkRule;

  /// No description provided for @goalNoteDays.
  ///
  /// In en, this message translates to:
  /// **'Days with a note'**
  String get goalNoteDays;

  /// No description provided for @goalWalkFrom.
  ///
  /// In en, this message translates to:
  /// **'Walks of at least'**
  String get goalWalkFrom;

  /// No description provided for @goalPrefs.
  ///
  /// In en, this message translates to:
  /// **'What do you enjoy?'**
  String get goalPrefs;

  /// No description provided for @goalPark.
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get goalPark;

  /// No description provided for @goalMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get goalMusic;

  /// No description provided for @goalFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get goalFriends;

  /// No description provided for @goalPrefsHint.
  ///
  /// In en, this message translates to:
  /// **'Your tips are based on these preferences.'**
  String get goalPrefsHint;

  /// No description provided for @goalRemindDays.
  ///
  /// In en, this message translates to:
  /// **'Reminder days'**
  String get goalRemindDays;

  /// No description provided for @goalRemindHint.
  ///
  /// In en, this message translates to:
  /// **'You can make progress any day of the week.'**
  String get goalRemindHint;

  /// No description provided for @goalAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Time to take a step toward your goal.'**
  String get goalAlertBody;

  /// No description provided for @goalEnd.
  ///
  /// In en, this message translates to:
  /// **'End goal'**
  String get goalEnd;

  /// No description provided for @goalEndHint.
  ///
  /// In en, this message translates to:
  /// **'Reminders will stop. Your progress for this week and past weeks will stay in your history.'**
  String get goalEndHint;

  /// No description provided for @goalEnded.
  ///
  /// In en, this message translates to:
  /// **'Goal ended'**
  String get goalEnded;

  /// No description provided for @goalAdded.
  ///
  /// In en, this message translates to:
  /// **'Goal added'**
  String get goalAdded;

  /// No description provided for @goalThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get goalThisWeek;

  /// No description provided for @goalLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get goalLastWeek;

  /// No description provided for @goalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active goals yet'**
  String get goalEmpty;

  /// No description provided for @goalEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an area and decide how many days a week you want to spend on it.'**
  String get goalEmptyHint;

  /// No description provided for @goalNoAreas.
  ///
  /// In en, this message translates to:
  /// **'To create a goal, add or enable an area in Settings.'**
  String get goalNoAreas;

  /// No description provided for @goalIdea.
  ///
  /// In en, this message translates to:
  /// **'An idea for a new goal'**
  String get goalIdea;

  /// No description provided for @goalWorkHint.
  ///
  /// In en, this message translates to:
  /// **'Write down what you got done today.'**
  String get goalWorkHint;

  /// No description provided for @goalParkHint.
  ///
  /// In en, this message translates to:
  /// **'Take a familiar path through the park.'**
  String get goalParkHint;

  /// No description provided for @goalMusicHint.
  ///
  /// In en, this message translates to:
  /// **'Put on your favorite music for your walk.'**
  String get goalMusicHint;

  /// No description provided for @goalFriendsHint.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends for a walk.'**
  String get goalFriendsHint;

  /// No description provided for @goalCounted.
  ///
  /// In en, this message translates to:
  /// **'Entries that counted'**
  String get goalCounted;

  /// No description provided for @goalNoEntries.
  ///
  /// In en, this message translates to:
  /// **'No entries have counted yet'**
  String get goalNoEntries;

  /// No description provided for @goalReward.
  ///
  /// In en, this message translates to:
  /// **'Your reward'**
  String get goalReward;

  /// No description provided for @goalRewardItems.
  ///
  /// In en, this message translates to:
  /// **'Dawn theme and Waves sound'**
  String get goalRewardItems;

  /// No description provided for @goalRewardHint.
  ///
  /// In en, this message translates to:
  /// **'Your reward for reaching this goal has been saved. Customization options will be available later.'**
  String get goalRewardHint;

  /// No description provided for @goalArchived.
  ///
  /// In en, this message translates to:
  /// **'Past weeks are read-only.'**
  String get goalArchived;

  /// No description provided for @goalHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals last week'**
  String get goalHistoryEmpty;

  /// No description provided for @goalInactive.
  ///
  /// In en, this message translates to:
  /// **'This area is hidden. Reminders are paused.'**
  String get goalInactive;

  /// No description provided for @goalProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal progress'**
  String get goalProgressTitle;

  /// No description provided for @goalOpenEntry.
  ///
  /// In en, this message translates to:
  /// **'Open entry'**
  String get goalOpenEntry;

  /// No description provided for @goalCountedToday.
  ///
  /// In en, this message translates to:
  /// **'Today already counts'**
  String get goalCountedToday;

  /// No description provided for @calendarFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Your entries will appear here'**
  String get calendarFirstTitle;

  /// No description provided for @calendarFirstHint.
  ///
  /// In en, this message translates to:
  /// **'Write your first entry. You can find it by date later.'**
  String get calendarFirstHint;

  /// No description provided for @calendarFirstAction.
  ///
  /// In en, this message translates to:
  /// **'Write your first entry'**
  String get calendarFirstAction;

  /// No description provided for @calendarNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No entries for the selected area this month.'**
  String get calendarNoMatches;

  /// No description provided for @calendarClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Show all areas'**
  String get calendarClearFilter;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get calendarToday;

  /// No description provided for @archiveWeek.
  ///
  /// In en, this message translates to:
  /// **'Weekly stats'**
  String get archiveWeek;

  /// No description provided for @archiveWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries this week.'**
  String get archiveWeekEmpty;

  /// No description provided for @statsRatedOf.
  ///
  /// In en, this message translates to:
  /// **'Rated days · {count} of {total}'**
  String statsRatedOf(String count, String total);

  /// No description provided for @statsHighDays.
  ///
  /// In en, this message translates to:
  /// **'You rated {count} of {total} days 4 or 5.'**
  String statsHighDays(String count, String total);

  /// No description provided for @statsViewEntries.
  ///
  /// In en, this message translates to:
  /// **'View all entries'**
  String get statsViewEntries;

  /// No description provided for @statsBestMonth.
  ///
  /// In en, this message translates to:
  /// **'Best month'**
  String get statsBestMonth;

  /// No description provided for @statsStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak (days)'**
  String get statsStreak;

  /// No description provided for @statsUnrated.
  ///
  /// In en, this message translates to:
  /// **'Entries without a rating'**
  String get statsUnrated;

  /// No description provided for @statsRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings'**
  String get statsRatings;

  /// No description provided for @statsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous period'**
  String get statsPrevious;

  /// No description provided for @statsNext.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get statsNext;

  /// No description provided for @statsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current period'**
  String get statsCurrent;

  /// No description provided for @statsPeriod.
  ///
  /// In en, this message translates to:
  /// **'Overview period'**
  String get statsPeriod;

  /// No description provided for @statsThrough.
  ///
  /// In en, this message translates to:
  /// **'Through {date}'**
  String statsThrough(String date);

  /// No description provided for @statsYearEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries this year'**
  String get statsYearEmpty;

  /// No description provided for @statsSample.
  ///
  /// In en, this message translates to:
  /// **'Example · Weekly overview'**
  String get statsSample;

  /// No description provided for @statsStart.
  ///
  /// In en, this message translates to:
  /// **'What lifts your mood?'**
  String get statsStart;

  /// No description provided for @statsHint.
  ///
  /// In en, this message translates to:
  /// **'Rate your day and note what you did. After a few days, you’ll see when you felt better.'**
  String get statsHint;

  /// No description provided for @statsChange.
  ///
  /// In en, this message translates to:
  /// **'Compared with the same weekdays last week'**
  String get statsChange;

  /// No description provided for @statsInsight.
  ///
  /// In en, this message translates to:
  /// **'This week at a glance'**
  String get statsInsight;

  /// No description provided for @statsPeak.
  ///
  /// In en, this message translates to:
  /// **'Highest mood · {score} out of 5'**
  String statsPeak(String score);

  /// No description provided for @statsNoRatings.
  ///
  /// In en, this message translates to:
  /// **'Add a mood rating to see your average.'**
  String get statsNoRatings;

  /// No description provided for @statsFieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Additional fields'**
  String get statsFieldSummary;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statsAverage;

  /// No description provided for @statsWalks.
  ///
  /// In en, this message translates to:
  /// **'Walks'**
  String get statsWalks;

  /// No description provided for @statsWalkTime.
  ///
  /// In en, this message translates to:
  /// **'Time spent walking'**
  String get statsWalkTime;

  /// No description provided for @statsTimedWalks.
  ///
  /// In en, this message translates to:
  /// **'Walks with a duration'**
  String get statsTimedWalks;

  /// No description provided for @statsScaleNote.
  ///
  /// In en, this message translates to:
  /// **'Only ratings on the same scale are compared.'**
  String get statsScaleNote;

  /// No description provided for @statsNoAreaScore.
  ///
  /// In en, this message translates to:
  /// **'No ratings for this area in this period.'**
  String get statsNoAreaScore;

  /// No description provided for @statsRelated.
  ///
  /// In en, this message translates to:
  /// **'Related entries'**
  String get statsRelated;

  /// No description provided for @statsWalkMood.
  ///
  /// In en, this message translates to:
  /// **'Walks and mood'**
  String get statsWalkMood;

  /// No description provided for @statsWithWalk.
  ///
  /// In en, this message translates to:
  /// **'Walk marked'**
  String get statsWithWalk;

  /// No description provided for @statsNoWalkMark.
  ///
  /// In en, this message translates to:
  /// **'No walk marked'**
  String get statsNoWalkMark;

  /// No description provided for @statsWalkMissing.
  ///
  /// In en, this message translates to:
  /// **'To compare, rate your mood on days with and without a walk marked.'**
  String get statsWalkMissing;

  /// No description provided for @statsWalkCaution.
  ///
  /// In en, this message translates to:
  /// **'One week is too short to draw conclusions. You may also have walked on days without a mark.'**
  String get statsWalkCaution;

  /// No description provided for @statsLocalTip.
  ///
  /// In en, this message translates to:
  /// **'Based on your entries · On this device'**
  String get statsLocalTip;

  /// No description provided for @statsWalkIdea.
  ///
  /// In en, this message translates to:
  /// **'How about a {minutes}-minute walk? Rate your mood afterwards.'**
  String statsWalkIdea(String minutes);

  /// No description provided for @statsWalkPlan.
  ///
  /// In en, this message translates to:
  /// **'View walking plan'**
  String get statsWalkPlan;

  /// No description provided for @statsCreateWalk.
  ///
  /// In en, this message translates to:
  /// **'Plan a walk'**
  String get statsCreateWalk;

  /// No description provided for @statsEnableSport.
  ///
  /// In en, this message translates to:
  /// **'Enable the exercise area to plan a walk.'**
  String get statsEnableSport;

  /// No description provided for @statsWalkDiff.
  ///
  /// In en, this message translates to:
  /// **'Difference in average mood'**
  String get statsWalkDiff;

  /// No description provided for @statsRatedDays.
  ///
  /// In en, this message translates to:
  /// **'Days with a rating'**
  String get statsRatedDays;

  /// No description provided for @statsWalkDays.
  ///
  /// In en, this message translates to:
  /// **'Days with a walk marked'**
  String get statsWalkDays;

  /// No description provided for @statsLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest mood rating'**
  String get statsLowest;

  /// No description provided for @planWhenAlert.
  ///
  /// In en, this message translates to:
  /// **'When to remind me'**
  String get planWhenAlert;

  /// No description provided for @planAlertPast.
  ///
  /// In en, this message translates to:
  /// **'The reminder time has passed.'**
  String get planAlertPast;

  /// No description provided for @planAlertMissing.
  ///
  /// In en, this message translates to:
  /// **'This time doesn’t exist on that date because the clocks change.'**
  String get planAlertMissing;

  /// No description provided for @planAlertNone.
  ///
  /// In en, this message translates to:
  /// **'No upcoming notification for this task.'**
  String get planAlertNone;

  /// No description provided for @planAlertSkip.
  ///
  /// In en, this message translates to:
  /// **'Save without a notification?'**
  String get planAlertSkip;

  /// No description provided for @planAlertLater.
  ///
  /// In en, this message translates to:
  /// **'Only future reminders will be scheduled.'**
  String get planAlertLater;

  /// No description provided for @planAlertFull.
  ///
  /// In en, this message translates to:
  /// **'The notification queue is full. Open Denoti closer to the task date to refresh it.'**
  String get planAlertFull;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved'**
  String get planSaved;

  /// No description provided for @planAlertScheduled.
  ///
  /// In en, this message translates to:
  /// **'Notification scheduled'**
  String get planAlertScheduled;

  /// No description provided for @planAlertNotSet.
  ///
  /// In en, this message translates to:
  /// **'Notification not scheduled'**
  String get planAlertNotSet;

  /// No description provided for @planMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before'**
  String planMinutesBefore(String minutes);

  /// No description provided for @planHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get planHourBefore;

  /// No description provided for @repeatReminderMonth.
  ///
  /// In en, this message translates to:
  /// **'If the date is missing, the reminder falls on the last day of that month. Later dates follow the original schedule.'**
  String get repeatReminderMonth;

  /// No description provided for @repeatAlarmMonth.
  ///
  /// In en, this message translates to:
  /// **'If the date is missing, the alarm rings on the last day of that month. Later dates follow the original schedule.'**
  String get repeatAlarmMonth;

  /// No description provided for @repeatTaskCount.
  ///
  /// In en, this message translates to:
  /// **'Each scheduled task counts once, even if you skip it.'**
  String get repeatTaskCount;

  /// No description provided for @repeatReminderCount.
  ///
  /// In en, this message translates to:
  /// **'Each reminder time counts separately. Pausing does not extend the schedule.'**
  String get repeatReminderCount;

  /// No description provided for @repeatAlarmCount.
  ///
  /// In en, this message translates to:
  /// **'Each scheduled alarm counts once. Snoozing does not add a repeat.'**
  String get repeatAlarmCount;

  /// No description provided for @repeatSlotsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Per day — {times} · Scheduled days — {days}'**
  String repeatSlotsPerDay(String times, String days);

  /// No description provided for @repeatLastAlert.
  ///
  /// In en, this message translates to:
  /// **'Last notification'**
  String get repeatLastAlert;

  /// No description provided for @repeatLastAlarm.
  ///
  /// In en, this message translates to:
  /// **'Last alarm'**
  String get repeatLastAlarm;

  /// No description provided for @soundRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove the sound. Try again.'**
  String get soundRemoveFailed;

  /// No description provided for @soundFromArea.
  ///
  /// In en, this message translates to:
  /// **'Area sound'**
  String get soundFromArea;

  /// No description provided for @soundFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Group sound'**
  String get soundFromGroup;

  /// No description provided for @soundForReminder.
  ///
  /// In en, this message translates to:
  /// **'This reminder'**
  String get soundForReminder;

  /// No description provided for @scheduleStartHint.
  ///
  /// In en, this message translates to:
  /// **'The schedule starts on this day.'**
  String get scheduleStartHint;

  /// No description provided for @scheduleEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get scheduleEndTitle;

  /// No description provided for @scheduleEndHint.
  ///
  /// In en, this message translates to:
  /// **'The schedule includes this day.'**
  String get scheduleEndHint;

  /// No description provided for @scheduleChooseEnd.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get scheduleChooseEnd;

  /// No description provided for @scheduleTaskAt.
  ///
  /// In en, this message translates to:
  /// **'Task at {time}'**
  String scheduleTaskAt(String time);

  /// No description provided for @scheduleStartInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a start date on or before the last day.'**
  String get scheduleStartInvalid;

  /// No description provided for @notesAllTab.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notesAllTab;

  /// No description provided for @notesFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get notesFolders;

  /// No description provided for @notesFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get notesFolder;

  /// No description provided for @notesFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get notesFolderName;

  /// No description provided for @notesUnfiled.
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get notesUnfiled;

  /// No description provided for @notesMyFolders.
  ///
  /// In en, this message translates to:
  /// **'My folders'**
  String get notesMyFolders;

  /// No description provided for @notesByDate.
  ///
  /// In en, this message translates to:
  /// **'By date'**
  String get notesByDate;

  /// No description provided for @notesNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get notesNewFolder;

  /// No description provided for @notesEditFolder.
  ///
  /// In en, this message translates to:
  /// **'Edit folder'**
  String get notesEditFolder;

  /// No description provided for @notesFolderColor.
  ///
  /// In en, this message translates to:
  /// **'Folder color'**
  String get notesFolderColor;

  /// No description provided for @notesMoveFolder.
  ///
  /// In en, this message translates to:
  /// **'Move folder'**
  String get notesMoveFolder;

  /// No description provided for @notesMove.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get notesMove;

  /// No description provided for @notesDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get notesDeleteFolder;

  /// No description provided for @notesDeleteFolderHint.
  ///
  /// In en, this message translates to:
  /// **'Notes will move to Unfiled. Subfolders will move up one level.'**
  String get notesDeleteFolderHint;

  /// No description provided for @notesSorting.
  ///
  /// In en, this message translates to:
  /// **'Sort order'**
  String get notesSorting;

  /// No description provided for @notesSortName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get notesSortName;

  /// No description provided for @notesSortChanged.
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get notesSortChanged;

  /// No description provided for @notesSortNew.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get notesSortNew;

  /// No description provided for @notesSortOld.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get notesSortOld;

  /// No description provided for @notesSortManual.
  ///
  /// In en, this message translates to:
  /// **'Custom order'**
  String get notesSortManual;

  /// No description provided for @notesFolderSearch.
  ///
  /// In en, this message translates to:
  /// **'Search folders'**
  String get notesFolderSearch;

  /// No description provided for @notesEmptyFolder.
  ///
  /// In en, this message translates to:
  /// **'Empty folder'**
  String get notesEmptyFolder;

  /// No description provided for @notesSubfolders.
  ///
  /// In en, this message translates to:
  /// **'Subfolders'**
  String get notesSubfolders;

  /// No description provided for @notesLinkDay.
  ///
  /// In en, this message translates to:
  /// **'Link to day'**
  String get notesLinkDay;

  /// No description provided for @notesCreate.
  ///
  /// In en, this message translates to:
  /// **'Create note'**
  String get notesCreate;

  /// No description provided for @notesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Write down your first thought'**
  String get notesEmptyTitle;

  /// No description provided for @notesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Start with a few words.'**
  String get notesEmptyBody;

  /// No description provided for @notesSearch.
  ///
  /// In en, this message translates to:
  /// **'Search notes'**
  String get notesSearch;

  /// No description provided for @notesPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get notesPinned;

  /// No description provided for @notesRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get notesRecent;

  /// No description provided for @notesResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get notesResults;

  /// No description provided for @notesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No notes found'**
  String get notesNoResults;

  /// No description provided for @notesClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get notesClearSearch;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get notesTitle;

  /// No description provided for @notesBody.
  ///
  /// In en, this message translates to:
  /// **'Write down your thought…'**
  String get notesBody;

  /// No description provided for @notesSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get notesSaving;

  /// No description provided for @notesSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the note. Your text is still here.'**
  String get notesSaveError;

  /// No description provided for @notesPin.
  ///
  /// In en, this message translates to:
  /// **'Pin note'**
  String get notesPin;

  /// No description provided for @notesUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin note'**
  String get notesUnpin;

  /// No description provided for @notesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get notesDelete;

  /// No description provided for @notesDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this note?'**
  String get notesDeleteTitle;

  /// No description provided for @notesDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The note and its links will be deleted. Your journal and tasks will stay unchanged.'**
  String get notesDeleteBody;

  /// No description provided for @notesActionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update notes. Try again.'**
  String get notesActionError;

  /// No description provided for @notesEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Add a title or text to keep this note.'**
  String get notesEmptyError;

  /// No description provided for @notesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get notesEdit;

  /// No description provided for @noteLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get noteLink;

  /// No description provided for @noteLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link note'**
  String get noteLinkTitle;

  /// No description provided for @noteLinkHint.
  ///
  /// In en, this message translates to:
  /// **'You can add multiple links.'**
  String get noteLinkHint;

  /// No description provided for @noteUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get noteUnlink;

  /// No description provided for @noteLinkTask.
  ///
  /// In en, this message translates to:
  /// **'Choose a task'**
  String get noteLinkTask;

  /// No description provided for @noteLinkArea.
  ///
  /// In en, this message translates to:
  /// **'Choose an area'**
  String get noteLinkArea;

  /// No description provided for @noteLinkDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get noteLinkDay;

  /// No description provided for @noteLinkSeries.
  ///
  /// In en, this message translates to:
  /// **'Entire series'**
  String get noteLinkSeries;

  /// No description provided for @noteLinkOnce.
  ///
  /// In en, this message translates to:
  /// **'Only this occurrence'**
  String get noteLinkOnce;

  /// No description provided for @noteLinkDayHint.
  ///
  /// In en, this message translates to:
  /// **'Linking a day won’t change its rating or stats.'**
  String get noteLinkDayHint;

  /// No description provided for @noteLinkNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noteLinkNoResults;

  /// No description provided for @notesForDay.
  ///
  /// In en, this message translates to:
  /// **'Notes for the day'**
  String get notesForDay;

  /// No description provided for @notesAll.
  ///
  /// In en, this message translates to:
  /// **'All notes'**
  String get notesAll;

  /// No description provided for @notesLinkExisting.
  ///
  /// In en, this message translates to:
  /// **'Link existing note'**
  String get notesLinkExisting;

  /// No description provided for @notesNoneForDay.
  ///
  /// In en, this message translates to:
  /// **'No notes for this day yet'**
  String get notesNoneForDay;

  /// No description provided for @notesLinkEmpty.
  ///
  /// In en, this message translates to:
  /// **'No other notes to link'**
  String get notesLinkEmpty;

  /// No description provided for @notesUnlinkDayHint.
  ///
  /// In en, this message translates to:
  /// **'The note will stay in your list. Its other links will remain intact.'**
  String get notesUnlinkDayHint;

  /// No description provided for @notesForDayFilter.
  ///
  /// In en, this message translates to:
  /// **'This day'**
  String get notesForDayFilter;

  /// No description provided for @notesForArea.
  ///
  /// In en, this message translates to:
  /// **'Area notes'**
  String get notesForArea;

  /// No description provided for @notesAllInArea.
  ///
  /// In en, this message translates to:
  /// **'All in this area'**
  String get notesAllInArea;

  /// No description provided for @notesOnDate.
  ///
  /// In en, this message translates to:
  /// **'For {date}'**
  String notesOnDate(String date);

  /// No description provided for @notesNoneForArea.
  ///
  /// In en, this message translates to:
  /// **'No notes in this area yet'**
  String get notesNoneForArea;

  /// No description provided for @notesNoneForAreaDay.
  ///
  /// In en, this message translates to:
  /// **'No notes in this area for the selected day'**
  String get notesNoneForAreaDay;

  /// No description provided for @notesUnlinkAreaHint.
  ///
  /// In en, this message translates to:
  /// **'The note and its other links will stay intact.'**
  String get notesUnlinkAreaHint;

  /// No description provided for @notesInactiveArea.
  ///
  /// In en, this message translates to:
  /// **'This area is hidden or deleted. Restore it in My day to link notes.'**
  String get notesInactiveArea;

  /// No description provided for @notesCreateHere.
  ///
  /// In en, this message translates to:
  /// **'Create here'**
  String get notesCreateHere;

  /// No description provided for @notesNoActiveAreas.
  ///
  /// In en, this message translates to:
  /// **'Add an area in Day to link notes to it.'**
  String get notesNoActiveAreas;

  /// No description provided for @notesLinkAreaDay.
  ///
  /// In en, this message translates to:
  /// **'The note will be linked to both the area and the selected day.'**
  String get notesLinkAreaDay;

  /// No description provided for @notesForTask.
  ///
  /// In en, this message translates to:
  /// **'Task notes'**
  String get notesForTask;

  /// No description provided for @notesThisOccurrence.
  ///
  /// In en, this message translates to:
  /// **'This occurrence'**
  String get notesThisOccurrence;

  /// No description provided for @notesNoneForTask.
  ///
  /// In en, this message translates to:
  /// **'No notes for this task yet'**
  String get notesNoneForTask;

  /// No description provided for @notesNoneForOccurrence.
  ///
  /// In en, this message translates to:
  /// **'No notes for this occurrence yet'**
  String get notesNoneForOccurrence;

  /// No description provided for @notesNoneForSeries.
  ///
  /// In en, this message translates to:
  /// **'No notes linked to the entire series yet'**
  String get notesNoneForSeries;

  /// No description provided for @notesUnlinkTaskHint.
  ///
  /// In en, this message translates to:
  /// **'The note and its other links will stay intact.'**
  String get notesUnlinkTaskHint;

  /// No description provided for @notesUnlinkSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'This note will no longer apply to the entire series. Links to individual occurrences will stay intact.'**
  String get notesUnlinkSeriesHint;

  /// No description provided for @notesAttachSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'The note will be available for every occurrence of this task.'**
  String get notesAttachSeriesHint;

  /// No description provided for @notesAttachOccurrenceHint.
  ///
  /// In en, this message translates to:
  /// **'The note will be linked only to this occurrence.'**
  String get notesAttachOccurrenceHint;

  /// No description provided for @notesTaskUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This occurrence is no longer available.'**
  String get notesTaskUnavailable;

  /// No description provided for @notesTaskCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a day when the task is scheduled.'**
  String get notesTaskCalendarHint;

  /// No description provided for @notesTextMode.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get notesTextMode;

  /// No description provided for @notesReadMode.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get notesReadMode;

  /// No description provided for @notesFormatting.
  ///
  /// In en, this message translates to:
  /// **'Formatting'**
  String get notesFormatting;

  /// No description provided for @notesPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain text'**
  String get notesPlain;

  /// No description provided for @notesHeading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get notesHeading;

  /// No description provided for @notesBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get notesBold;

  /// No description provided for @notesItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get notesItalic;

  /// No description provided for @notesBullets.
  ///
  /// In en, this message translates to:
  /// **'Bulleted list'**
  String get notesBullets;

  /// No description provided for @notesNumbered.
  ///
  /// In en, this message translates to:
  /// **'Numbered list'**
  String get notesNumbered;

  /// No description provided for @notesChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get notesChecklist;

  /// No description provided for @notesQuote.
  ///
  /// In en, this message translates to:
  /// **'Quote'**
  String get notesQuote;

  /// No description provided for @notesCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get notesCode;

  /// No description provided for @notesStrike.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get notesStrike;

  /// No description provided for @notesLargerText.
  ///
  /// In en, this message translates to:
  /// **'Enlarge text'**
  String get notesLargerText;

  /// No description provided for @notesNormalText.
  ///
  /// In en, this message translates to:
  /// **'Normal text size'**
  String get notesNormalText;

  /// No description provided for @notesChecklistProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String notesChecklistProgress(int done, int total);

  /// No description provided for @notesUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get notesUndo;

  /// No description provided for @notesRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get notesRedo;

  /// No description provided for @notesImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import .md'**
  String get notesImportFile;

  /// No description provided for @notesExportFile.
  ///
  /// In en, this message translates to:
  /// **'Save .md'**
  String get notesExportFile;

  /// No description provided for @notesFilePreview.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get notesFilePreview;

  /// No description provided for @notesFileCopyHint.
  ///
  /// In en, this message translates to:
  /// **'Denoti will add a copy. The original file will stay unchanged.'**
  String get notesFileCopyHint;

  /// No description provided for @notesFileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to notes'**
  String get notesFileAdd;

  /// No description provided for @notesFileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a UTF-8 text file with the .md or .markdown extension.'**
  String get notesFileInvalid;

  /// No description provided for @notesFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Choose a file up to 2 MB.'**
  String get notesFileTooLarge;

  /// No description provided for @notesFileEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file contains no text.'**
  String get notesFileEmpty;

  /// No description provided for @notesFileReadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the file.'**
  String get notesFileReadError;

  /// No description provided for @notesFileChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get notesFileChooseAnother;

  /// No description provided for @notesFileWriteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save the file. Choose another location or try again.'**
  String get notesFileWriteError;

  /// No description provided for @notesFileSaved.
  ///
  /// In en, this message translates to:
  /// **'File saved'**
  String get notesFileSaved;

  /// No description provided for @notesFileExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Save as a file'**
  String get notesFileExportTitle;

  /// No description provided for @notesFileExportHint.
  ///
  /// In en, this message translates to:
  /// **'The file will contain only the title and text. Links will stay in Denoti. Your app password won’t protect the file.'**
  String get notesFileExportHint;

  /// No description provided for @notesFileBack.
  ///
  /// In en, this message translates to:
  /// **'Back to note'**
  String get notesFileBack;

  /// No description provided for @notesFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get notesFileName;

  /// No description provided for @notesFileDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This note already exists. Continuing will create another copy.'**
  String get notesFileDuplicate;

  /// No description provided for @notesFileUnsupported.
  ///
  /// In en, this message translates to:
  /// **'File selection isn’t available on this device.'**
  String get notesFileUnsupported;

  /// No description provided for @hideKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Hide keyboard'**
  String get hideKeyboard;

  /// No description provided for @localDevice.
  ///
  /// In en, this message translates to:
  /// **'Entries only on this device'**
  String get localDevice;

  /// No description provided for @settingsDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get settingsDevice;

  /// No description provided for @storagePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Entries are stored on this device. With your permission, Denoti syncs changes between verified devices using end-to-end encryption. The server deletes changes once the receiving device confirms it saved them or after 30 days, whichever comes first.'**
  String get storagePrivacy;

  /// No description provided for @welcomeTasksDetail.
  ///
  /// In en, this message translates to:
  /// **'One-time and recurring tasks.'**
  String get welcomeTasksDetail;

  /// No description provided for @subtaskList.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtaskList;

  /// No description provided for @subtaskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add subtask'**
  String get subtaskAdd;

  /// No description provided for @subtaskEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit subtask'**
  String get subtaskEdit;

  /// No description provided for @subtaskDetails.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get subtaskDetails;

  /// No description provided for @subtaskClose.
  ///
  /// In en, this message translates to:
  /// **'Complete subtask'**
  String get subtaskClose;

  /// No description provided for @subtaskRemoved.
  ///
  /// In en, this message translates to:
  /// **'Subtask completed'**
  String get subtaskRemoved;

  /// No description provided for @areaCloseToday.
  ///
  /// In en, this message translates to:
  /// **'Mark complete for this day'**
  String get areaCloseToday;

  /// No description provided for @areaReopenToday.
  ///
  /// In en, this message translates to:
  /// **'Mark incomplete'**
  String get areaReopenToday;

  /// No description provided for @areaClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Area completed for this day'**
  String get areaClosedToday;

  /// No description provided for @areaUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get areaUndo;

  /// No description provided for @timerNotifications.
  ///
  /// In en, this message translates to:
  /// **'Timer notifications'**
  String get timerNotifications;

  /// No description provided for @timerLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Show on Lock Screen'**
  String get timerLockScreen;

  /// No description provided for @timerLockDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow Live Activities for Denoti in iPhone Settings.'**
  String get timerLockDenied;

  /// No description provided for @timerLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t show the timer on the Lock Screen.'**
  String get timerLockFailed;

  /// No description provided for @timerNextTask.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get timerNextTask;

  /// No description provided for @timerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get timerResume;

  /// No description provided for @timerEndedBody.
  ///
  /// In en, this message translates to:
  /// **'Time’s up. Check the timer in Denoti.'**
  String get timerEndedBody;

  /// No description provided for @buildLabel.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get buildLabel;

  /// No description provided for @workTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get workTimer;

  /// No description provided for @workEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get workEndTime;

  /// No description provided for @workTimerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset timer'**
  String get workTimerReset;

  /// No description provided for @workTimerResetHint.
  ///
  /// In en, this message translates to:
  /// **'The timer and its elapsed time will be reset.'**
  String get workTimerResetHint;

  /// No description provided for @workTimerExpired.
  ///
  /// In en, this message translates to:
  /// **'Time’s up'**
  String get workTimerExpired;

  /// No description provided for @workTimerAlert.
  ///
  /// In en, this message translates to:
  /// **'Notify when time is up'**
  String get workTimerAlert;

  /// No description provided for @workTimerRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get workTimerRunning;

  /// No description provided for @subtaskClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Complete this task and keep its subtasks?'**
  String get subtaskClearConfirm;

  /// No description provided for @workScheduleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Changing the schedule will remove some occurrences along with their timers and subtasks. Save changes?'**
  String get workScheduleConfirm;

  /// No description provided for @healthIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get healthIntegrations;

  /// No description provided for @healthAutoImport.
  ///
  /// In en, this message translates to:
  /// **'Automatically add to journal'**
  String get healthAutoImport;

  /// No description provided for @healthAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Sleep duration and the type and duration of each workout update automatically, including for previous days. When sync is on, this information is shared with your trusted devices.'**
  String get healthAutoHint;

  /// No description provided for @healthAutoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove automatic totals for the categories you turned off from your journal and synced devices? Manual entries will remain.'**
  String get healthAutoRemove;

  /// No description provided for @healthTitle.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get healthTitle;

  /// No description provided for @healthWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get healthWorkouts;

  /// No description provided for @healthHint.
  ///
  /// In en, this message translates to:
  /// **'Preview the selected data on this iPhone. Denoti won’t save it to your journal or send it to a server.'**
  String get healthHint;

  /// No description provided for @healthGarminTitle.
  ///
  /// In en, this message translates to:
  /// **'Garmin Connect → Apple Health'**
  String get healthGarminTitle;

  /// No description provided for @healthGarminGuide.
  ///
  /// In en, this message translates to:
  /// **'In Health, go to your profile → Apps and Services → Connect. Allow Connect to write sleep and workout data. Keep Garmin Connect open while you sync your watch. In Denoti, allow access to read the data you select.'**
  String get healthGarminGuide;

  /// No description provided for @healthSourceReview.
  ///
  /// In en, this message translates to:
  /// **'Return to Denoti. The open preview refreshes automatically. If two sources show the same workout, add it only once.'**
  String get healthSourceReview;

  /// No description provided for @healthSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get healthSources;

  /// No description provided for @healthSourceSetup.
  ///
  /// In en, this message translates to:
  /// **'How to connect apps'**
  String get healthSourceSetup;

  /// No description provided for @healthStravaGuide.
  ///
  /// In en, this message translates to:
  /// **'In Strava, go to You → Settings → Manage Apps and Devices → Health. Tap + → Connect, allow Strava to write workout data and turn on Send to Health.'**
  String get healthStravaGuide;

  /// No description provided for @healthPolarGuide.
  ///
  /// In en, this message translates to:
  /// **'In Polar Flow, go to More → General Settings and turn on Apple Health. Allow Polar Flow to write sleep and workout data. If no data appears, tap Sync Now.'**
  String get healthPolarGuide;

  /// No description provided for @healthOuraGuide.
  ///
  /// In en, this message translates to:
  /// **'In the Oura menu, go to Settings → Data Sharing → Apple Health and turn on Connect to Health. Allow Oura to write workouts and sleep data, including sleep stages. Gen3 and newer rings require an active Oura membership.'**
  String get healthOuraGuide;

  /// No description provided for @healthSleepStages.
  ///
  /// In en, this message translates to:
  /// **'Sleep stages'**
  String get healthSleepStages;

  /// No description provided for @healthSleepCore.
  ///
  /// In en, this message translates to:
  /// **'Light sleep'**
  String get healthSleepCore;

  /// No description provided for @healthSleepDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep sleep'**
  String get healthSleepDeep;

  /// No description provided for @healthSleepREM.
  ///
  /// In en, this message translates to:
  /// **'REM sleep'**
  String get healthSleepREM;

  /// No description provided for @healthSleepUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Stage unspecified'**
  String get healthSleepUnspecified;

  /// No description provided for @healthAllSources.
  ///
  /// In en, this message translates to:
  /// **'All sources'**
  String get healthAllSources;

  /// No description provided for @healthWorkoutDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Different sources may have recorded the same workout. Choose which record to add.'**
  String get healthWorkoutDuplicate;

  /// No description provided for @healthRead.
  ///
  /// In en, this message translates to:
  /// **'Request access and preview'**
  String get healthRead;

  /// No description provided for @healthUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Apple Health is unavailable on this device.'**
  String get healthUnavailable;

  /// No description provided for @healthEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records available'**
  String get healthEmpty;

  /// No description provided for @healthHelp.
  ///
  /// In en, this message translates to:
  /// **'Check Denoti’s access in Health → Profile → Apps. You can still enter data manually.'**
  String get healthHelp;

  /// No description provided for @healthError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read data. Try again.'**
  String get healthError;

  /// No description provided for @healthCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get healthCancelled;

  /// No description provided for @healthSleepWindow.
  ///
  /// In en, this message translates to:
  /// **'Nighttime sleep counts toward the day you wake up. You can add naps separately.'**
  String get healthSleepWindow;

  /// No description provided for @healthOverlap.
  ///
  /// In en, this message translates to:
  /// **'Overlapping workouts are excluded from the total.'**
  String get healthOverlap;

  /// No description provided for @healthWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get healthWalking;

  /// No description provided for @healthRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get healthRunning;

  /// No description provided for @healthCycling.
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get healthCycling;

  /// No description provided for @healthSwimming.
  ///
  /// In en, this message translates to:
  /// **'Swimming'**
  String get healthSwimming;

  /// No description provided for @healthOtherWorkout.
  ///
  /// In en, this message translates to:
  /// **'Other workout'**
  String get healthOtherWorkout;

  /// No description provided for @healthTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get healthTotal;

  /// No description provided for @healthPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get healthPreview;

  /// No description provided for @healthKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get healthKm;

  /// No description provided for @healthStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength training'**
  String get healthStrength;

  /// No description provided for @healthHiking.
  ///
  /// In en, this message translates to:
  /// **'Hiking'**
  String get healthHiking;

  /// No description provided for @healthYoga.
  ///
  /// In en, this message translates to:
  /// **'Yoga'**
  String get healthYoga;

  /// No description provided for @healthHiit.
  ///
  /// In en, this message translates to:
  /// **'High-intensity intervals'**
  String get healthHiit;

  /// No description provided for @healthElliptical.
  ///
  /// In en, this message translates to:
  /// **'Elliptical'**
  String get healthElliptical;

  /// No description provided for @healthRowing.
  ///
  /// In en, this message translates to:
  /// **'Rowing'**
  String get healthRowing;

  /// No description provided for @healthPilates.
  ///
  /// In en, this message translates to:
  /// **'Pilates'**
  String get healthPilates;

  /// No description provided for @healthAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to day'**
  String get healthAdd;

  /// No description provided for @healthSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get healthSkip;

  /// No description provided for @healthAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to day'**
  String get healthAdded;

  /// No description provided for @healthSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get healthSkipped;

  /// No description provided for @healthKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep manual entry'**
  String get healthKeep;

  /// No description provided for @healthSeparate.
  ///
  /// In en, this message translates to:
  /// **'Count separately'**
  String get healthSeparate;

  /// No description provided for @healthConflict.
  ///
  /// In en, this message translates to:
  /// **'Already counted?'**
  String get healthConflict;

  /// No description provided for @healthConflictHint.
  ///
  /// In en, this message translates to:
  /// **'If this is a different workout, count it separately. Your entry and timer will stay unchanged.'**
  String get healthConflictHint;

  /// No description provided for @healthManual.
  ///
  /// In en, this message translates to:
  /// **'Manual entry'**
  String get healthManual;

  /// No description provided for @healthReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace the overlapping workout?'**
  String get healthReplace;

  /// No description provided for @healthReplaceHint.
  ///
  /// In en, this message translates to:
  /// **'Only the selected workout will count in the total.'**
  String get healthReplaceHint;

  /// No description provided for @healthShowSport.
  ///
  /// In en, this message translates to:
  /// **'Show Exercise in My day'**
  String get healthShowSport;

  /// No description provided for @healthClear.
  ///
  /// In en, this message translates to:
  /// **'Clear workout choices'**
  String get healthClear;

  /// No description provided for @healthClearHint.
  ///
  /// In en, this message translates to:
  /// **'Remove all saved choices for this journal on this iPhone? Health records and manual entries will stay unchanged.'**
  String get healthClearHint;

  /// No description provided for @healthMissing.
  ///
  /// In en, this message translates to:
  /// **'Some confirmed workouts are unavailable. Check your records and permissions in Apple Health.'**
  String get healthMissing;

  /// No description provided for @healthClearDay.
  ///
  /// In en, this message translates to:
  /// **'Clear choices for this day'**
  String get healthClearDay;

  /// No description provided for @healthClearDayHint.
  ///
  /// In en, this message translates to:
  /// **'Clear workout choices for this day on this iPhone? Manual entries and Health data will stay unchanged.'**
  String get healthClearDayHint;

  /// No description provided for @healthWorkoutHint.
  ///
  /// In en, this message translates to:
  /// **'Only confirmed workouts appear in Exercise on this iPhone. Your health data is never sent to the server.'**
  String get healthWorkoutHint;

  /// No description provided for @healthFrom.
  ///
  /// In en, this message translates to:
  /// **'From Apple Health'**
  String get healthFrom;

  /// No description provided for @healthReview.
  ///
  /// In en, this message translates to:
  /// **'Review workouts'**
  String get healthReview;

  /// No description provided for @healthNight.
  ///
  /// In en, this message translates to:
  /// **'Nighttime sleep'**
  String get healthNight;

  /// No description provided for @healthNap.
  ///
  /// In en, this message translates to:
  /// **'Nap'**
  String get healthNap;

  /// No description provided for @healthReviewSleep.
  ///
  /// In en, this message translates to:
  /// **'Review sleep'**
  String get healthReviewSleep;

  /// No description provided for @healthSleepHint.
  ///
  /// In en, this message translates to:
  /// **'Only confirmed records appear in Sleep on this iPhone. Your data stays on this device.'**
  String get healthSleepHint;

  /// No description provided for @healthSleepManual.
  ///
  /// In en, this message translates to:
  /// **'You already have a manual entry. Keep it or show Apple Health sleep separately. The time won’t count twice.'**
  String get healthSleepManual;

  /// No description provided for @healthSleepSeparate.
  ///
  /// In en, this message translates to:
  /// **'Show separately'**
  String get healthSleepSeparate;

  /// No description provided for @healthSleepOverlap.
  ///
  /// In en, this message translates to:
  /// **'Choose one source for each sleep period.'**
  String get healthSleepOverlap;

  /// No description provided for @healthSleepReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace the selected source for this sleep period?'**
  String get healthSleepReplace;

  /// No description provided for @healthShowSleep.
  ///
  /// In en, this message translates to:
  /// **'Show Sleep in My day'**
  String get healthShowSleep;

  /// No description provided for @healthSleepMissing.
  ///
  /// In en, this message translates to:
  /// **'Some sleep records are unavailable. Check your records and permissions in Apple Health.'**
  String get healthSleepMissing;

  /// No description provided for @healthClearSleep.
  ///
  /// In en, this message translates to:
  /// **'Clear sleep choices'**
  String get healthClearSleep;

  /// No description provided for @healthClearSleepDay.
  ///
  /// In en, this message translates to:
  /// **'Clear sleep choices for this day'**
  String get healthClearSleepDay;

  /// No description provided for @healthClearSleepHint.
  ///
  /// In en, this message translates to:
  /// **'Clear sleep choices for this journal on this iPhone? Manual entries and Health data will stay unchanged.'**
  String get healthClearSleepHint;

  /// No description provided for @healthClearSleepDayHint.
  ///
  /// In en, this message translates to:
  /// **'Clear sleep choices for this day? Manual entries and Health data will stay unchanged.'**
  String get healthClearSleepDayHint;

  /// No description provided for @healthAsNap.
  ///
  /// In en, this message translates to:
  /// **'Mark as nap'**
  String get healthAsNap;

  /// No description provided for @healthAsNight.
  ///
  /// In en, this message translates to:
  /// **'Mark as nighttime sleep'**
  String get healthAsNight;
}

class _StringsDelegate extends LocalizationsDelegate<Strings> {
  const _StringsDelegate();

  @override
  Future<Strings> load(Locale locale) {
    return SynchronousFuture<Strings>(lookupStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_StringsDelegate old) => false;
}

Strings lookupStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return StringsAr();
    case 'bn':
      return StringsBn();
    case 'de':
      return StringsDe();
    case 'en':
      return StringsEn();
    case 'es':
      return StringsEs();
    case 'fr':
      return StringsFr();
    case 'hi':
      return StringsHi();
    case 'id':
      return StringsId();
    case 'it':
      return StringsIt();
    case 'ja':
      return StringsJa();
    case 'ko':
      return StringsKo();
    case 'nl':
      return StringsNl();
    case 'pl':
      return StringsPl();
    case 'pt':
      return StringsPt();
    case 'ru':
      return StringsRu();
    case 'th':
      return StringsTh();
    case 'tr':
      return StringsTr();
    case 'uk':
      return StringsUk();
    case 'vi':
      return StringsVi();
    case 'zh':
      return StringsZh();
  }

  throw FlutterError(
    'Strings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
