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

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Track your mood and jot down what happened. In a week, see which days felt better and what they had in common.'**
  String get welcomeBody;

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
  /// **'No sign-up. Your journal is free.'**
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

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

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

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get saved;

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
  /// **'Save your first entry to see your stats.'**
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
