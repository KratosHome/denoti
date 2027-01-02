// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class StringsBn extends Strings {
  StringsBn([String locale = 'bn']) : super(locale);

  @override
  String get welcomeTitle => 'কী করলে আপনার\nদিনটা ভালো কাটে?';

  @override
  String get welcomeJournal => 'মনের অবস্থা ও নোট';

  @override
  String get welcomeJournalDetail =>
      'কাজ, ব্যায়াম ও সম্পর্ক আলাদা করে মূল্যায়ন করুন।';

  @override
  String get welcomePlans => 'পুনরাবৃত্তির সূচি';

  @override
  String get welcomePlansDetail => 'কাজ, রিমাইন্ডার ও অ্যালার্ম।';

  @override
  String get welcomeStats => 'পরিসংখ্যান ও ক্যালেন্ডার';

  @override
  String get welcomeStatsDetail => 'কোন দিনগুলোতে মন ভালো ছিল দেখুন।';

  @override
  String get localPhone => 'ডায়েরি শুধু আপনার ফোনে';

  @override
  String get localMac => 'ডায়েরি শুধু আপনার Mac-এ';

  @override
  String get localDetail => 'বিনামূল্যে, সাইন আপ ছাড়াই।';

  @override
  String get sync => 'ডিভাইসগুলোর মধ্যে সিঙ্ক';

  @override
  String get syncDetail => 'শিগগিরই · মাসে ৫ মার্কিন ডলার';

  @override
  String get syncPrivacy =>
      'সার্ভার এনক্রিপ্ট করা পরিবর্তনগুলো পৌঁছানো পর্যন্ত, সর্বোচ্চ ৩০ দিন রাখে।';

  @override
  String get syncOnlineOnly =>
      'দুটি ডিভাইসকেই একই সময়ে অনলাইনে থাকতে হবে। অন্য ডিভাইসে পৌঁছানোর নিশ্চয়তা না পাওয়া পর্যন্ত পরিবর্তনগুলো যে ডিভাইসে করা হয়েছে সেখানেই থাকবে।';

  @override
  String get syncConsentRequired => 'পরে পরিবর্তন পাঠাতে আবার সম্মতি দিতে হবে।';

  @override
  String get syncQueueConsent => 'পরে পাঠানো চালু করুন';

  @override
  String get syncQueueTerms =>
      'অন্য ডিভাইস অফলাইনে থাকলেও Denoti খুললে পরিবর্তনগুলো স্বয়ংক্রিয়ভাবে চলে আসে। সিঙ্কের জন্য এন্ড-টু-এন্ড এনক্রিপশন ব্যবহার করা হয়। সিঙ্ক বন্ধ করলে আদান-প্রদান থেমে যায়। প্রাপক ডিভাইস সংরক্ষণ নিশ্চিত করলে বা সর্বোচ্চ ৩০ দিন পর সার্ভার ইতিমধ্যে পাওয়া পরিবর্তনগুলো মুছে দেয়।';

  @override
  String get authTitle => 'অ্যাকাউন্ট';

  @override
  String get authLocal => 'লোকাল মোড';

  @override
  String get authLocalInfo =>
      'সাইন ইন করলে Denoti একই অ্যাকাউন্টের দুই ডিভাইসে বেছে নেওয়া বিভাগগুলোর ইতিহাস, পরিবর্তন ও মুছে ফেলার তথ্য স্বয়ংক্রিয়ভাবে সিঙ্ক করে। সংশ্লিষ্ট বিভাগ চালু করলে কাউন্টারের দৈনিক মান ও “সম্পর্ক” ক্ষেত্রের সঙ্গে কাজের লিঙ্কও সিঙ্ক হয়।';

  @override
  String get authUnavailable =>
      'এই সংস্করণে সাইন ইন করার সুবিধা এখনও সেট আপ করা হয়নি।';

  @override
  String get authSignIn => 'Denoti-র পাসওয়ার্ড ছাড়াই সাইন ইন করুন';

  @override
  String get authEnter => 'Denoti-তে সাইন ইন করুন';

  @override
  String authContinueWith(String provider) {
    return '$provider দিয়ে সাইন ইন করুন';
  }

  @override
  String get authConnected => 'সাইন ইন করা হয়েছে';

  @override
  String get authMethods => 'সাইন ইন করার পদ্ধতি';

  @override
  String get authCode => 'একবার ব্যবহারযোগ্য কোড';

  @override
  String get authCodeHint =>
      'ব্রাউজারে Denoti পৃষ্ঠা থেকে ১২ অক্ষরের কোডটি কপি করে ২ মিনিটের মধ্যে এখানে পেস্ট করুন।';

  @override
  String get authCodeInvalid =>
      'কোডটি ভুল বা এর মেয়াদ শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get authLink => 'সাইন ইন করার পদ্ধতি যোগ করুন';

  @override
  String get authConfirmLink =>
      'বর্তমান প্রোফাইলে এই পদ্ধতিটি যোগ করবেন? শুধু নিজের অ্যাকাউন্ট ব্যবহার করুন।';

  @override
  String get authConflict =>
      'এই পদ্ধতিটি অন্য একটি প্রোফাইলের সঙ্গে যুক্ত আছে বা ইতিমধ্যে যোগ করা হয়েছে।';

  @override
  String get authError => 'সাইন ইন করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get authSignOut => 'সাইন আউট করুন';

  @override
  String get authSessionEnded => 'সেশনের মেয়াদ শেষ হয়েছে। আবার সাইন ইন করুন।';

  @override
  String get authSignOutError =>
      'সার্ভারে সেশন শেষ করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get trustTitle => 'বিশ্বস্ত ডিভাইস';

  @override
  String get trustStart => 'আবার সংযোগ করুন';

  @override
  String get trustHere => 'এই ডিভাইস';

  @override
  String get trustReady => 'বিশ্বস্ত';

  @override
  String get trustRefresh => 'তালিকা রিফ্রেশ করুন';

  @override
  String get trustRevoke => 'অ্যাক্সেস বাতিল করুন';

  @override
  String get trustRevokeHint =>
      'ওই ডিভাইস থেকে সাইন আউট করা হবে। স্থানীয় এন্ট্রিগুলো সেখানে থাকবে। আবার সংযোগ করতে ওই ডিভাইসে সাইন ইন করুন।';

  @override
  String get trustReset => 'ডিভাইসের কী পরিবর্তন করুন';

  @override
  String get trustResetHint =>
      'বর্তমান কী মুছে যাবে এবং সেশন শেষ হবে। নতুন কী তৈরি করতে আবার সাইন ইন করুন।';

  @override
  String get trustDelete => 'প্রোফাইল মুছুন';

  @override
  String get trustDeleteHint =>
      'আপনার প্রোফাইল, সাইন ইন করার পদ্ধতি ও সব ডিভাইসের সেশন স্থায়ীভাবে মুছে যাবে। ডিভাইসে সেভ করা লেখা থেকে যাবে।';

  @override
  String get trustError =>
      'অ্যাক্সেস নিশ্চিত করা যায়নি। তালিকা রিফ্রেশ করে আবার চেষ্টা করুন।';

  @override
  String get trustUnlock => 'কীচেইন ব্যবহারের অনুমতি দিন';

  @override
  String get trustUnlockHint =>
      'আবার সাইন ইন করতে Denoti-কে macOS কীচেইন থেকে আপনার সেভ করা সেশন পড়তে দিন। শুধু সিস্টেমের ডায়ালগে পাসওয়ার্ড লিখুন।';

  @override
  String get syncAwaitingPair =>
      'অন্য ডিভাইসে একই অ্যাকাউন্টে সাইন ইন করুন। সিঙ্ক স্বয়ংক্রিয়ভাবে শুরু হবে।';

  @override
  String get syncUpdateDevice => 'অন্য ডিভাইসে Denoti আপডেট করে খুলুন।';

  @override
  String get trustVaultError =>
      'সুরক্ষিত স্টোরেজ পাওয়া যাচ্ছে না। ডিভাইস আনলক করে আবার চেষ্টা করুন।';

  @override
  String get trustSignOutHint =>
      'সাইন আউট করলে এই ডিভাইসের কী মুছে যাবে। ডিভাইসে সেভ করা লেখা থেকে যাবে।';

  @override
  String get syncConflicts => 'পরস্পরবিরোধী পরিবর্তন';

  @override
  String get syncConflictHint =>
      'কোন সংস্করণটি রাখবেন তা বেছে নিন। অন্য ঘরগুলো বদলাবে না।';

  @override
  String get syncNoConflicts => 'সব বিরোধ মিটেছে।';

  @override
  String get syncQueue => 'পৌঁছানোর অপেক্ষায়';

  @override
  String get syncToSend => 'পাঠানোর অপেক্ষায়';

  @override
  String get syncOnServer => 'সার্ভারে আছে';

  @override
  String get syncNeedsChoice => 'সিদ্ধান্ত প্রয়োজন';

  @override
  String get syncCompare => 'সংস্করণ তুলনা করুন';

  @override
  String get syncDecideLater => 'পরে সিদ্ধান্ত নিন';

  @override
  String get syncOtherDevice => 'অন্য ডিভাইস';

  @override
  String get syncMergeManually => 'নিজে একত্র করুন';

  @override
  String get syncKeepBoth => 'দুটিই রাখুন';

  @override
  String get syncPreview => 'প্রাকদর্শন';

  @override
  String get syncOriginal => 'মূল';

  @override
  String get syncCopy => 'অনুলিপি';

  @override
  String get syncLinks => 'লিঙ্ক';

  @override
  String get syncNoLinks => 'কোনো লিঙ্ক নেই';

  @override
  String get syncChoose => 'এই সংস্করণটি রাখুন';

  @override
  String get syncRemoved => 'লেখাটি মুছুন';

  @override
  String get syncKeep => 'লেখাটি রাখুন';

  @override
  String get syncCleared => 'ঘরটি খালি করুন';

  @override
  String get syncLocalVersion => 'এই ডিভাইসে';

  @override
  String get syncStale => 'লেখাটি বদলেছে। সংস্করণগুলো আবার দেখে নিন।';

  @override
  String get syncAreaName => 'বিষয়ের নাম';

  @override
  String get syncAreaIcon => 'বিষয়ের আইকন';

  @override
  String get syncAreaQuestion => 'বিষয়ের প্রশ্ন';

  @override
  String get syncCounterValue => 'কাউন্টারের দৈনিক মান';

  @override
  String get syncRelationshipLink => '“সম্পর্ক” ক্ষেত্রের সঙ্গে কাজের লিঙ্ক';

  @override
  String get syncEntry => 'লেখা';

  @override
  String get syncQueueHint =>
      'প্রতিটি প্রাপক সংরক্ষণ নিশ্চিত না করা পর্যন্ত পরিবর্তনগুলো এই ডিভাইসের সারিতে থাকে। পরে পাঠানো চালু থাকলে সার্ভার এনক্রিপ্ট করা পরিবর্তনগুলো সর্বোচ্চ ৩০ দিন রাখে।';

  @override
  String get syncStart => 'সিঙ্ক চালু করুন';

  @override
  String get syncScope =>
      'যাচাই করা দুই ডিভাইসেই চালু থাকা বিভাগগুলোর সংরক্ষিত ইতিহাস, নতুন এন্ট্রি, পরিবর্তন ও মুছে ফেলার তথ্য সিঙ্ক হবে। এর মধ্যে কাউন্টারের সেটিংস, দৈনিক মান ও “সম্পর্ক” ক্ষেত্রের সঙ্গে কাজের লিঙ্কও থাকতে পারে।';

  @override
  String get syncCategories => 'সিঙ্কের বিভাগ';

  @override
  String get syncCategoriesHint =>
      'এই পছন্দ এই ডিভাইসের জন্য প্রযোজ্য। শুধু দুই ডিভাইসেই চালু থাকা বিভাগগুলোর সংরক্ষিত ইতিহাস, নতুন এন্ট্রি, পরিবর্তন ও মুছে ফেলার তথ্য সিঙ্ক হয়। কোনো বিভাগ বন্ধ করলে তার ওপর নির্ভরশীল বিভাগগুলোও বন্ধ হয়। ডিভাইসের ডেটা থেকে যায়। সংযুক্তি আলাদাভাবে চালু করুন।';

  @override
  String syncRequires(String categories) {
    return 'প্রথমে $categories চালু করুন';
  }

  @override
  String get syncCatDay => 'দিনের মেজাজ ও লেখা';

  @override
  String get syncCatAreas => 'ক্ষেত্র, ঘর ও ক্রম';

  @override
  String get syncCatEntries => 'ক্ষেত্রের এন্ট্রি ও মূল্যায়ন';

  @override
  String get syncCatPlans => 'কাজ, পুনরাবৃত্তি ও উপকাজ';

  @override
  String get syncCatNotes => 'নোট ও লিঙ্ক';

  @override
  String get syncCatTimers => 'টাইমার';

  @override
  String get syncCatGoals => 'লক্ষ্য ও পুরস্কার';

  @override
  String get syncCatReminders => 'রিমাইন্ডার ও সতর্কতা';

  @override
  String get syncCatAlarms => 'অ্যালার্ম';

  @override
  String get syncCatCounter => 'কাউন্টার ও দৈনিক মান';

  @override
  String get syncCatRelationships => '“সম্পর্ক” ক্ষেত্রের সঙ্গে কাজের লিঙ্ক';

  @override
  String get syncCatRules => 'অ্যাপের সময়সীমার নিয়ম';

  @override
  String get syncCatPreferences => 'ভাষা, থিম ও পরিসংখ্যান কার্ড';

  @override
  String get syncAttachments => 'ভয়েস নোট ও আঁকা ছবি';

  @override
  String get syncAttachmentsHint =>
      'দুটি সামঞ্জস্যপূর্ণ ডিভাইসেই আলাদাভাবে চালু করুন।';

  @override
  String get syncAttachmentsConsent =>
      'যাচাই করা ডিভাইসগুলোতে আগের দিনসহ সব সংরক্ষিত দিনের ভয়েস নোট ও আঁকা ছবি সিঙ্ক হবে। পরিবর্তন ও মুছে ফেলার তথ্যও সিঙ্ক হবে। খসড়া ও ৫ MiB-এর বড় ফাইল এখানেই থাকবে। বন্ধ করলে সংরক্ষিত কপি মুছবে না।';

  @override
  String get syncAttachmentsLarge => '৫ MiB-এর বড় স্থানীয় ফাইল';

  @override
  String get syncAttachmentKeep => 'সংযুক্তি রাখুন';

  @override
  String get syncExcluded =>
      '“সম্পর্ক” ক্ষেত্রের নোট ও অন্যান্য এন্ট্রি, মাসিক চক্রের তথ্য, খসড়া, স্বাস্থ্যতথ্য ও নিরাপত্তা সেটিংস এই ডিভাইসেই থাকবে। ভয়েস নোট ও আঁকা ছবির জন্য আলাদা সম্মতি প্রয়োজন।';

  @override
  String get syncWaiting => 'সিঙ্কের অপেক্ষায়';

  @override
  String get syncSending => 'পরিবর্তন পাঠানো হচ্ছে…';

  @override
  String get syncOnline => 'সংযুক্ত';

  @override
  String get syncRetrying => 'স্বয়ংক্রিয়ভাবে আবার চেষ্টা করা হবে';

  @override
  String get syncLastExchange => 'সর্বশেষ সফল সিঙ্ক';

  @override
  String get syncNever => 'এখনও সিঙ্ক হয়নি';

  @override
  String get syncQueued => 'এর মধ্যে সার্ভারে আছে';

  @override
  String get syncExpires => 'পরবর্তী মেয়াদ শেষ হবে';

  @override
  String get syncNoPackets => 'কিউ খালি';

  @override
  String get syncRecovering => 'আবার মিলিয়ে দেখা হচ্ছে';

  @override
  String get syncFailed => 'সিঙ্ক করা যায়নি';

  @override
  String get syncConnectionError =>
      'ইন্টারনেট সংযোগ ও সার্ভার চালু আছে কি না দেখুন।';

  @override
  String get syncLocalError => 'এই ডিভাইসে পরিবর্তনগুলো প্রস্তুত করা যায়নি।';

  @override
  String get syncNow => 'এখনই সিঙ্ক করুন';

  @override
  String get syncServerMissing => 'এই সংস্করণে সিঙ্ক সার্ভার সেট আপ করা নেই।';

  @override
  String get syncNeedsPeer => 'অন্য ডিভাইসের জন্য অপেক্ষা করা হচ্ছে';

  @override
  String get syncWaitingDelivery => 'পৌঁছানোর নিশ্চয়তার অপেক্ষায়';

  @override
  String get syncReconcileHint =>
      'সংরক্ষণের মেয়াদ শেষ হয়েছে। Denoti সর্বশেষ পরিবর্তনগুলো আবার পাঠাবে।';

  @override
  String get supportTitle => 'সহায়তা';

  @override
  String get supportWrite => 'আমাদের লিখুন';

  @override
  String get supportIntro =>
      'Denoti টিম Telegram-এর ব্যক্তিগত চ্যাটে আপনার বার্তা পাবে।';

  @override
  String get supportTopic => 'বিষয়';

  @override
  String get supportBug => 'ত্রুটি';

  @override
  String get supportIdea => 'ধারণা';

  @override
  String get supportQuestion => 'প্রশ্ন';

  @override
  String get supportMessage => 'বার্তা';

  @override
  String get supportHint => 'কী হয়েছে বা আমরা কী উন্নত করতে পারি?';

  @override
  String get supportContact => 'উত্তরের জন্য যোগাযোগের তথ্য';

  @override
  String get supportContactHint => 'ইমেল বা @username';

  @override
  String get supportNoContact =>
      'যোগাযোগের তথ্য ছাড়া আমরা উত্তর দিতে পারব না।';

  @override
  String get supportInvalidContact =>
      'সঠিক ইমেল ঠিকানা বা @username ফরম্যাটে Telegram ব্যবহারকারীর নাম লিখুন।';

  @override
  String get supportDevice => 'প্ল্যাটফর্ম ও অ্যাপের সংস্করণ যোগ করুন';

  @override
  String get supportPrivacyTitle => 'যা পাঠানো হবে';

  @override
  String get supportScreenshotAdd => 'স্ক্রিনশট যোগ করুন';

  @override
  String get supportScreenshot => 'স্ক্রিনশট';

  @override
  String get supportScreenshotPreview => 'স্ক্রিনশট দেখুন';

  @override
  String get supportScreenshotRemove => 'স্ক্রিনশট সরান';

  @override
  String get supportScreenshotError => 'ছবিটি খোলা যায়নি। অন্য ছবি বেছে নিন।';

  @override
  String supportScreenshotLimit(int limit) {
    return 'স্ক্রিনশটসহ বার্তায় সর্বোচ্চ $limitটি অক্ষর থাকতে পারে। লেখা ছোট করুন অথবা স্ক্রিনশট সরান।';
  }

  @override
  String get supportPrivacy =>
      'শুধু আপনার বেছে নেওয়া স্ক্রিনশট যুক্ত হবে। পাসওয়ার্ড ও অ্যাক্সেস কোড ঢেকে দিন। ডায়েরির লেখা বা ত্রুটির লগ স্বয়ংক্রিয়ভাবে যুক্ত হয় না।';

  @override
  String get supportSend => 'পাঠান';

  @override
  String get supportSending => 'পাঠানো হচ্ছে…';

  @override
  String get supportSent => 'বার্তা পৌঁছেছে';

  @override
  String get supportThanks => 'Denoti উন্নত করতে সাহায্য করার জন্য ধন্যবাদ!';

  @override
  String get supportNew => 'নতুন বার্তা';

  @override
  String get supportOffline => 'সংযোগ নেই';

  @override
  String get supportDraftSaved => 'এই ডিভাইসে খসড়া সংরক্ষণ করা হয়েছে।';

  @override
  String get supportDraftError => 'এই ডিভাইসে খসড়া সংরক্ষণ করা যায়নি।';

  @override
  String get supportUnknown => 'নিশ্চিতকরণের অপেক্ষায়';

  @override
  String get supportUnknownDetail =>
      'বার্তাটি পৌঁছেছে কি না তা এখনও জানা যায়নি। দুবার পাঠানো এড়াতে অবস্থা দেখুন।';

  @override
  String get supportCheck => 'অবস্থা দেখুন';

  @override
  String get supportLimited =>
      'অনেক বেশি অনুরোধ এসেছে। এক মিনিট পর আবার চেষ্টা করুন।';

  @override
  String get supportDailyLimit =>
      'এই নেটওয়ার্ক থেকে ২৪ ঘণ্টায় সর্বোচ্চ ৫টি অনুরোধ পাঠানো যায়। পরে আবার চেষ্টা করুন।';

  @override
  String get supportUnavailable => 'পাঠানো যায়নি। পরে আবার চেষ্টা করুন।';

  @override
  String get supportInvalid => 'বার্তা ও যোগাযোগের তথ্য যাচাই করুন।';

  @override
  String get supportRetry => 'আবার পাঠান';

  @override
  String get supportNumber => 'অনুরোধ নম্বর';

  @override
  String get supportReply => 'আপনার দেওয়া যোগাযোগের ঠিকানায় আমরা উত্তর দেব।';

  @override
  String get supportTeam => 'Denoti টিম';

  @override
  String get supportExplain =>
      'সমস্যার বিবরণ দিন বা আপনার ভাবনা জানান। এর জন্য সাবস্ক্রিপশন লাগে না।';

  @override
  String get supportRequired => 'আবশ্যক';

  @override
  String get supportSyncTitle => 'পরিবর্তন দেখা না গেলে';

  @override
  String get supportSyncOnline =>
      'দুটি ডিভাইসই ইন্টারনেটে যুক্ত করে দুটিতেই Denoti খুলুন।';

  @override
  String get supportSyncAccount =>
      'দুটি ডিভাইসেই একই Denoti প্রোফাইল বেছে নেওয়া হয়েছে কি না দেখুন।';

  @override
  String get supportSyncTrust =>
      'দুটি ডিভাইসই বিশ্বস্ত কি না এবং প্রয়োজনীয় তথ্য সিঙ্ক করা চালু আছে কি না দেখুন।';

  @override
  String get supportMine => 'আমার অনুরোধ';

  @override
  String get supportNotProvided => 'দেওয়া হয়নি';

  @override
  String get supportCheckInfo => 'অবস্থা দেখলে নতুন অনুরোধ তৈরি হবে না।';

  @override
  String get supportChecking => 'যাচাই করা হচ্ছে…';

  @override
  String get analyticsTitle => 'প্রযুক্তিগত বিশ্লেষণ';

  @override
  String get analyticsLocal =>
      'Denoti এই ডিভাইসেই ডায়েরির পরিসংখ্যান হিসাব করে।';

  @override
  String get analyticsReport =>
      'আপনার সম্মতিতে Denoti-এর সিঙ্ক সার্ভার শুধু অ্যাপের সংস্করণ, প্ল্যাটফর্ম ও সিঙ্কের ফলাফলের ধরন পায়। রিপোর্টে ডায়েরির কোনো লেখা বা শনাক্তকারী থাকে না।';

  @override
  String get analyticsRetention =>
      'সার্ভার মেমরিতে শুধু মোট সংখ্যা রাখে এবং প্রতিদিন 00:00 UTC-তে তা শূন্য করে।';

  @override
  String get analyticsToggle => 'প্রযুক্তিগত রিপোর্ট পাঠান';

  @override
  String get analyticsChoice =>
      'এখান থেকে যেকোনো সময় রিপোর্ট বন্ধ করতে পারেন। সিঙ্ক চালু থাকবে।';

  @override
  String get analyticsUnavailable =>
      'এই সংস্করণে সিঙ্ক সার্ভার সেট করা হয়নি। কোনো রিপোর্ট পাঠানো হয় না।';

  @override
  String get planColor => 'কাজের রং';

  @override
  String get colorAuto => 'স্বয়ংক্রিয়';

  @override
  String get colorAccent => 'অ্যাকসেন্ট';

  @override
  String get colorLavender => 'ল্যাভেন্ডার';

  @override
  String get colorBlue => 'নীল';

  @override
  String get colorMint => 'মিন্ট';

  @override
  String get colorGold => 'সোনালি';

  @override
  String get colorPink => 'গোলাপি';

  @override
  String get backupTitle => 'এনক্রিপ্ট করা ব্যাকআপ';

  @override
  String get backupAutomatic => 'স্বয়ংক্রিয় ব্যাকআপ';

  @override
  String get backupAutomaticHint =>
      'শেষ পরিবর্তনের ৫ মিনিট পর Denoti এই ডিভাইসে একটি আলাদা ব্যাকআপ সংরক্ষণ করে।';

  @override
  String get backupAutomaticUnlock =>
      'নিজে একটি ব্যাকআপ তৈরি বা যাচাই করুন, যাতে Denoti এই ডিভাইসের কীচেইনে চাবিটি সংরক্ষণ করতে পারে।';

  @override
  String get backupAutomaticActive =>
      'অ্যাপ আনলক করলে বা আবার চালু করলে ব্যাকআপ নিজে থেকেই আবার শুরু হবে।';

  @override
  String get backupAutomaticKeyError =>
      'কীচেইনে ব্যাকআপের চাবি অ্যাক্সেস করা যাচ্ছে না। নিজের তৈরি ব্যাকআপটি আবার যাচাই করুন।';

  @override
  String get backupAutomaticKeyRemovalError =>
      'স্বয়ংক্রিয় ব্যাকআপ বন্ধ আছে। সংরক্ষিত কী মুছতে কীচেইন আনলক করো।';

  @override
  String get backupAutomaticKeyPending => 'কীচেইন যাচাই করা হচ্ছে…';

  @override
  String get backupAutomaticFailed => 'স্বয়ংক্রিয় ব্যাকআপ আপডেট করা যায়নি।';

  @override
  String get backupAutomaticExport => 'স্বয়ংক্রিয় ব্যাকআপ সংরক্ষণ করুন…';

  @override
  String get backupAutomaticLatest => 'এই ডিভাইসে সর্বশেষ ব্যাকআপ';

  @override
  String get backupFolderLatest => 'ফোল্ডারে শেষবার সেভ';

  @override
  String get backupTimeUnknown => 'এখনও কোনো তথ্য নেই';

  @override
  String get backupFolder => 'অতিরিক্ত ব্যাকআপ ফোল্ডার';

  @override
  String get backupFolderHint =>
      'এই ডিভাইসে বা iCloud Drive-এ বেছে নেওয়া ফোল্ডারে Denoti এই ডিভাইসের সর্বশেষ 7টি এনক্রিপ্ট করা ব্যাকআপ রাখে।';

  @override
  String get backupFolderChoose => 'ফোল্ডার বেছে নাও…';

  @override
  String get backupFolderChange => 'ফোল্ডার বদলাও…';

  @override
  String get backupFolderRemove => 'এই ফোল্ডার ব্যবহার বন্ধ করো';

  @override
  String get backupFolderError =>
      'এই ফোল্ডার ব্যবহার করা যাচ্ছে না। অনুমতি পরীক্ষা করো বা অন্য ফোল্ডার বেছে নাও।';

  @override
  String get backupFolderWriteError =>
      'স্থানীয় কপি নিরাপদ আছে। অতিরিক্ত কপি সংরক্ষণ করা যায়নি।';

  @override
  String get backupFolderLocal => 'শুধু এই ডিভাইসে';

  @override
  String get backupAutomaticReadError => 'এই সেটিং লোড করা যায়নি।';

  @override
  String get backupAutomaticError =>
      'আপনার পছন্দ সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get backupIntro =>
      'ব্যাকআপে আপনার ডায়েরির লেখা, ভয়েস নোট ও আঁকা ছবি থাকে। সাইন ইন না করেই ব্যাকআপ তৈরি ও যাচাই করতে পারেন।';

  @override
  String get backupPasswordHint =>
      'অন্তত ১২টি অক্ষরের একটি আলাদা পাসওয়ার্ড ব্যবহার করুন। এটি নিরাপদ জায়গায় রাখুন। Denoti এটি পুনরুদ্ধার করতে পারবে না।';

  @override
  String get backupCreate => 'তৈরি ও যাচাই করুন';

  @override
  String get backupReplace => 'ব্যাকআপ প্রতিস্থাপন করুন';

  @override
  String get backupReplacePrompt =>
      'নতুন ব্যাকআপের যাচাই সফল হলে সেটি দিয়ে আগের ব্যাকআপ প্রতিস্থাপন করবেন?';

  @override
  String get backupVerify => 'পুনরুদ্ধার করা যায় কি না যাচাই করুন';

  @override
  String get backupSuccess =>
      'পুনরুদ্ধার করা যায় বলে নিশ্চিত হওয়া গেছে। ডায়েরির লেখা পরিবর্তন করা হয়নি।';

  @override
  String get backupCreateError =>
      'ব্যাকআপ তৈরি ও যাচাই করা যায়নি। কতটা জায়গা খালি আছে দেখুন এবং আবার চেষ্টা করুন।';

  @override
  String get backupVerifyError =>
      'পাসওয়ার্ড পরীক্ষা করুন। ব্যাকআপটি ক্ষতিগ্রস্ত হয়ে থাকতে পারে বা এখন পাওয়া যাচ্ছে না।';

  @override
  String get backupReadError => 'ব্যাকআপ আছে কি না যাচাই করা যায়নি।';

  @override
  String get backupTooLarge =>
      'ডায়েরিটি এত বড় যে এই ডিভাইসে এর ব্যাকআপ তৈরি করা যাচ্ছে না।';

  @override
  String get backupExport => 'ফাইল সংরক্ষণ করুন…';

  @override
  String get backupExportHint =>
      'ব্যাকআপ তৈরির সময় আপনার তথ্য যেমন ছিল, ফাইলেও তেমনই থাকবে। ফাইলটি খুলতে ওই ব্যাকআপের পাসওয়ার্ড লাগবে।';

  @override
  String get backupExportSuccess => 'এনক্রিপ্ট করা ফাইলটি সংরক্ষণ করা হয়েছে।';

  @override
  String get backupExportError =>
      'ফাইলটি সংরক্ষণ করা যায়নি। কতটা জায়গা খালি আছে তা দেখুন বা অন্য ফোল্ডার বেছে নিন।';

  @override
  String get backupExportStale =>
      'স্থানীয় ব্যাকআপটি বদলে গেছে বা পাওয়া যাচ্ছে না। রিফ্রেশ করে আবার চেষ্টা করুন।';

  @override
  String get backupImport => 'ফাইল থেকে পুনরুদ্ধার করুন…';

  @override
  String get backupImportHint =>
      'ডায়েরিতে কোনো পরিবর্তন না করে নির্বাচিত ব্যাকআপটি যাচাই করতে সেটির পাসওয়ার্ড দিন।';

  @override
  String get backupImportCheck => 'ফাইল যাচাই করুন';

  @override
  String get backupImportPreview => 'পূর্বরূপ';

  @override
  String get backupImportDate => 'ফাইল পরিবর্তনের তারিখ';

  @override
  String get backupImportAttachments => 'সংযুক্তি';

  @override
  String get backupImportWarning =>
      'পুনরুদ্ধার করলে ব্যাকআপের ডেটা আপনার বর্তমান ডায়েরির জায়গা নেবে। ব্যাকআপে নেই এমন সব পরিবর্তন হারিয়ে যাবে।';

  @override
  String get backupImportReadError =>
      'ফাইলটি খোলা যায়নি। আপনার অ্যাক্সেস আছে এমন একটি .denoti ব্যাকআপ বেছে নিন।';

  @override
  String get backupImportIncompatible =>
      'Denoti-এর এই সংস্করণটি এই ব্যাকআপের ফরম্যাট বা ডেটার গঠন সমর্থন করে না।';

  @override
  String get backupImportTooLarge =>
      'ফাইলটি ব্যাকআপের জন্য অনুমোদিত সর্বোচ্চ আকারের চেয়ে বড়।';

  @override
  String get backupRestore => 'ডায়েরি পুনরুদ্ধার করুন…';

  @override
  String get backupRestoreConfirm => 'ডায়েরি প্রতিস্থাপন করুন';

  @override
  String get backupRestoreHint =>
      'প্রতিস্থাপন নিশ্চিত করতে এই ব্যাকআপের পাসওয়ার্ড আবার দিন। এই ডিভাইসে সিঙ্ক বন্ধ হয়ে যাবে। কোনো সমস্যা হলে আপনার বর্তমান ডেটা অক্ষত থাকবে।';

  @override
  String get backupRestoreProgress => 'ডায়েরি পুনরুদ্ধার করা হচ্ছে…';

  @override
  String get backupRestoreSuccess =>
      'ডায়েরি পুনরুদ্ধার করা হয়েছে। এই ডিভাইসে সিঙ্ক বন্ধ আছে।';

  @override
  String get backupRestoreError =>
      'ডায়েরি পুনরুদ্ধার করা যায়নি। আপনার বর্তমান ডেটা অক্ষত আছে।';

  @override
  String get backupRestorePasswordError =>
      'ব্যাকআপের পাসওয়ার্ড ভুল। আবার চেষ্টা করুন।';

  @override
  String get backupRestoreWarning =>
      'এখনও পাঠানো হয়নি এমন পরিবর্তনগুলো অপেক্ষার তালিকা থেকে সরিয়ে দেওয়া হবে। আপনি আবার সিঙ্ক চালু না করা পর্যন্ত পুনরুদ্ধার করা লেখাগুলো এই ডিভাইসেই থাকবে।';

  @override
  String get backupRestoreAlarms =>
      'পুনরুদ্ধার করা অ্যালার্মগুলো সাময়িকভাবে বন্ধ থাকবে।';

  @override
  String get start => 'শুরু করুন';

  @override
  String get storage => 'ডেটা সংরক্ষণ';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get macFree => 'আপনার Mac-এ · বিনামূল্যে';

  @override
  String get phoneFree => 'আপনার ফোনে · বিনামূল্যে';

  @override
  String get offline =>
      'ইন্টারনেট ছাড়াও লিখুন। আপনার লেখা এই ডিভাইসেই সংরক্ষিত থাকে।';

  @override
  String get comingPrice => 'শিগগিরই · মাসে ৫ মার্কিন ডলার';

  @override
  String get planDetails =>
      'শুধু একাধিক ডিভাইসে ডায়েরি সিঙ্ক করতে সাবস্ক্রিপশন লাগবে।';

  @override
  String get goJournal => 'ডায়েরি খুলুন';

  @override
  String get day => 'দিন';

  @override
  String get calendar => 'ক্যালেন্ডার';

  @override
  String get plans => 'পরিকল্পনা';

  @override
  String get tasks => 'কাজ';

  @override
  String get reminders => 'রিমাইন্ডার';

  @override
  String get alarms => 'অ্যালার্ম';

  @override
  String get alarm => 'অ্যালার্ম';

  @override
  String get alarmAdd => 'অ্যালার্ম যোগ করুন';

  @override
  String get alarmNew => 'নতুন অ্যালার্ম';

  @override
  String get alarmEdit => 'অ্যালার্ম বদলান';

  @override
  String get alarmDelete => 'অ্যালার্ম মুছুন';

  @override
  String get alarmRemoveHint =>
      'এই অ্যালার্মটি মুছে যাবে এবং স্নুজ করা থাকলে সেটিও বাতিল হবে।';

  @override
  String get alarmName => 'অ্যালার্মের নাম';

  @override
  String get alarmWake => 'ঘুম থেকে ওঠা';

  @override
  String get alarmNext => 'পরবর্তী অ্যালার্ম';

  @override
  String get alarmEmpty => 'এখনও কোনো অ্যালার্ম নেই';

  @override
  String get alarmNoNext => 'কোনো অ্যালার্ম সেট করা নেই';

  @override
  String get alarmSnooze => '১০ মিনিট স্নুজ করুন';

  @override
  String get alarmStop => 'থামান';

  @override
  String get alarmSnoozed => 'স্নুজ করা হয়েছে';

  @override
  String get alarmRinging => 'সময় হয়েছে';

  @override
  String get alarmTest => 'শব্দ পরীক্ষা করুন';

  @override
  String get alarmPermission => 'অ্যালার্মের অনুমতি দিন';

  @override
  String get alarmDenied =>
      'সিস্টেম সেটিংসে অ্যালার্ম বন্ধ আছে। সময়সূচি সংরক্ষিত হয়েছে।';

  @override
  String get alarmFallback =>
      'এই ডিভাইসে শুধু সাধারণ রিমাইন্ডার পাওয়া যায়। শব্দ হবে কি না তা বিজ্ঞপ্তি ও ফোকাস মোডের সেটিংসের ওপর নির্ভর করে।';

  @override
  String get alarmLimit =>
      'কিছু অ্যালার্ম সেট করা যায়নি। অপ্রয়োজনীয় অ্যালার্ম বন্ধ করুন বা সময়সূচির মেয়াদ কমান।';

  @override
  String get alarmPast =>
      'পরবর্তী কোনো সময় বেছে নিন বা পুনরাবৃত্তির সেটিংস বদলান।';

  @override
  String get alarmDevice => 'অ্যালার্মের ডিভাইস';

  @override
  String get alarmDeviceHint =>
      'সময়সূচি পেতে এবং অ্যালার্মের অনুমতি দিতে নির্বাচিত ডিভাইসে Denoti খুলুন।';

  @override
  String get alarmSignal => 'অ্যালার্মের সময়';

  @override
  String get alarmEnabled => 'চালু';

  @override
  String get alarmDisabled => 'বন্ধ';

  @override
  String get alarmUnavailable =>
      'অ্যালার্ম সেট করা যায়নি। অনুমতি পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get alarmHorizon =>
      'জটিল সময়সূচির ক্ষেত্রে Denoti আসন্ন কয়েকটি অ্যালার্ম আগেই সেট করে। পরের অ্যালার্মগুলো সেট করতে নিয়মিত অ্যাপ খুলুন।';

  @override
  String get alarmUsage =>
      'স্ক্রিন লক থাকলেও আপনার বেছে নেওয়া সময়ে জানাতে Denoti অ্যালার্ম ব্যবহার করে।';

  @override
  String get alarmPreview => 'প্রিভিউ';

  @override
  String get alarmCancelSnooze => 'স্নুজ বাতিল করুন';

  @override
  String get alarmCheck => 'অ্যালার্মের প্রিভিউ দেখুন';

  @override
  String get alarmMacNotice =>
      'Mac-এ বিজ্ঞপ্তির মাধ্যমে জানানো হয়। শব্দ হবে কি না তা বিজ্ঞপ্তি ও ফোকাসের সেটিংসের ওপর নির্ভর করে। Mac স্লিপ মোডে থাকলে শব্দ নাও হতে পারে।';

  @override
  String get alarmHaptics => 'কম্পন';

  @override
  String get alarmHapticsSystem => 'iOS নিয়ন্ত্রণ করে';

  @override
  String get alarmTrial => 'পরীক্ষামূলক অ্যালার্ম';

  @override
  String get alarmTrialAction => 'পরীক্ষামূলক অ্যালার্মের সময় ঠিক করুন';

  @override
  String get alarmTrialHint =>
      'একবারের জন্য সত্যিকারের অ্যালার্ম সেট করতে সংরক্ষণ করুন। সাইলেন্ট মোডেও এটি বাজতে পারে।';

  @override
  String get alarmTrialFallback =>
      'একটি পরীক্ষামূলক বিজ্ঞপ্তির সময় নির্ধারণ করতে সংরক্ষণ করুন।';

  @override
  String get alarmSoundFallback =>
      'এই শব্দটি পাওয়া যাচ্ছে না। এর বদলে সিস্টেমের শব্দ বাজবে।';

  @override
  String get newReminder => 'নতুন রিমাইন্ডার';

  @override
  String get editReminder => 'রিমাইন্ডার সম্পাদনা করুন';

  @override
  String get addReminder => 'রিমাইন্ডার যোগ করুন';

  @override
  String get createReminder => 'রিমাইন্ডার তৈরি করুন';

  @override
  String get deleteReminder => 'রিমাইন্ডার মুছুন';

  @override
  String get deleteReminderHint =>
      'এই রিমাইন্ডার ও এর জন্য নির্ধারিত সব আসন্ন বিজ্ঞপ্তি মুছে যাবে।';

  @override
  String get reminderText => 'রিমাইন্ডারের বার্তা';

  @override
  String get reminderPlaceholder => 'যেমন, গাছে পানি দেওয়া';

  @override
  String get reminderTimes => 'বিজ্ঞপ্তির সময়';

  @override
  String get reminderTimeHint =>
      'দিনে সর্বোচ্চ তিনবার। প্রতিটি বিজ্ঞপ্তি আলাদাভাবে গণনা করা হয়।';

  @override
  String get addTime => 'সময় যোগ করুন';

  @override
  String get removeTime => 'সময় সরান';

  @override
  String get duplicateTime => 'এই সময়টি আগেই বেছে নেওয়া হয়েছে';

  @override
  String get noReminderTimes =>
      'সব বিজ্ঞপ্তির সময় পেরিয়ে গেছে। সময় বা তারিখ বদলান।';

  @override
  String get activeReminders => 'সক্রিয়';

  @override
  String get taskReminders => 'কাজের রিমাইন্ডার';

  @override
  String get noReminders => 'এখনও কোনো রিমাইন্ডার নেই';

  @override
  String get noRemindersHint =>
      'যে দিন ও সময়ে বিজ্ঞপ্তি পেতে চান, তা বেছে নিন।';

  @override
  String get pauseReminder => 'বিরতি দিন';

  @override
  String get resumeReminder => 'আবার চালু করুন';

  @override
  String get paused => 'বিরতিতে আছে';

  @override
  String get active => 'সক্রিয়';

  @override
  String get ended => 'শেষ হয়েছে';

  @override
  String get nextAlert => 'পরের বিজ্ঞপ্তি';

  @override
  String get alertSound => 'শব্দ';

  @override
  String get alertSounds => 'বিজ্ঞপ্তির শব্দ';

  @override
  String get alerts => 'বিজ্ঞপ্তি';

  @override
  String get alertOff => 'কোনো বিজ্ঞপ্তি নয়';

  @override
  String get alertAtStart => 'শুরুতে';

  @override
  String get alertBefore => 'শুরুর আগে';

  @override
  String get alertDenied =>
      'বিজ্ঞপ্তি বন্ধ আছে। সিস্টেম সেটিংসে বিজ্ঞপ্তির অনুমতি দিন।';

  @override
  String get alertFailed => 'বিজ্ঞপ্তি আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get enableAlerts => 'বিজ্ঞপ্তি চালু করুন';

  @override
  String get alertEnabled => 'বিজ্ঞপ্তির অনুমতি আছে';

  @override
  String get alertHorizon =>
      'Denoti পরবর্তী সর্বোচ্চ ৬০টি বিজ্ঞপ্তির সময় নির্ধারণ করে। সময়সূচি আপডেট করতে অ্যাপটি খুলুন।';

  @override
  String get soundSystem => 'সিস্টেমের শব্দ';

  @override
  String get soundSilent => 'নিঃশব্দ';

  @override
  String get soundInherit => 'ডিফল্ট';

  @override
  String get soundDew => 'জলের ফোঁটা';

  @override
  String get soundOrbit => 'কোমল সুর';

  @override
  String get soundChime => 'ঘণ্টা';

  @override
  String get soundTide => 'জোয়ার';

  @override
  String get soundAdd => 'শব্দ আমদানি করুন';

  @override
  String get soundBuiltIn => 'অ্যাপের শব্দ';

  @override
  String get soundCustom => 'আমার শব্দ';

  @override
  String get soundPreview => 'শুনুন';

  @override
  String get soundRemove => 'শব্দ মুছুন';

  @override
  String get soundRemoveHint =>
      'এই শব্দ ব্যবহার করা সেটিংগুলো আবার ডিফল্ট হয়ে যাবে।';

  @override
  String get soundInvalid => 'এই শব্দটি খোলা যায়নি। অন্য অডিও ফাইল বেছে নিন।';

  @override
  String get soundLimit => '৩০ সেকেন্ডের কম দৈর্ঘ্যের অডিও ফাইল বেছে নিন।';

  @override
  String get soundGroups => 'বিজ্ঞপ্তির ধরন';

  @override
  String get soundAreaHint =>
      'বিষয়ের শব্দ গ্রুপের শব্দের চেয়ে অগ্রাধিকার পায়। প্রতিটি রিমাইন্ডারের জন্য আলাদা শব্দও বেছে নিতে পারেন।';

  @override
  String get soundImportHint =>
      'অডিওর দৈর্ঘ্য ৩০ সেকেন্ডের কম হতে হবে। ফাইলটি এই ডিভাইসে সংরক্ষিত থাকবে।';

  @override
  String get reminderLabel => 'রিমাইন্ডার';

  @override
  String get planAdd => 'কাজ যোগ করুন';

  @override
  String get planNew => 'নতুন কাজ';

  @override
  String get planCreate => 'কাজ তৈরি করুন';

  @override
  String get planNameHint => 'যেমন, নদীর ধারে হাঁটা';

  @override
  String get planEdit => 'কাজ সম্পাদনা করুন';

  @override
  String get planRemove => 'কাজ মুছুন';

  @override
  String get planRemoveConfirm => 'কাজটি মুছবেন?';

  @override
  String get planOnlyThis => 'শুধু এবার';

  @override
  String get planFollowing => 'এবার ও পরের প্রতিবার';

  @override
  String get planOnce => 'একবার';

  @override
  String get planDaily => 'প্রতিদিন';

  @override
  String get planWeekly => 'নির্দিষ্ট দিনে';

  @override
  String get planWeekdays => 'কর্মদিবসে';

  @override
  String get planRepeat => 'পুনরাবৃত্তি';

  @override
  String get planChooseDays => 'সপ্তাহের অন্তত একটি দিন বেছে নিন';

  @override
  String get planNoArea => 'কোনো বিষয় নেই';

  @override
  String get planDate => 'তারিখ';

  @override
  String get planTime => 'সময়';

  @override
  String get planPending => 'নির্ধারিত';

  @override
  String get planCompleted => 'সম্পন্ন';

  @override
  String get planEmpty => 'এই দিনের জন্য কোনো কাজ নেই';

  @override
  String get planNext => 'পরের পুনরাবৃত্তি';

  @override
  String get planPrevWeek => 'আগের সপ্তাহ';

  @override
  String get planNextWeek => 'পরের সপ্তাহ';

  @override
  String get planError => 'পরিবর্তনগুলো সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get planUndo => 'অসম্পন্ন হিসেবে চিহ্নিত করুন';

  @override
  String get planCheck => 'সম্পন্ন হিসেবে চিহ্নিত করুন';

  @override
  String get planAllDone => 'সব কাজ শেষ হয়েছে';

  @override
  String get planOnceHint => 'কাজটি শেষ হলে আর এর পুনরাবৃত্তি হবে না।';

  @override
  String get planDailyHint => 'কাজটি প্রতিদিন দেখা যাবে।';

  @override
  String get planScope => 'কী পরিবর্তন করবেন?';

  @override
  String get planSeriesHint => 'আগের দিনগুলোতে কোনো পরিবর্তন হবে না।';

  @override
  String get repeatNone => 'পুনরাবৃত্তি নয়';

  @override
  String get repeatWeekends => 'সপ্তাহান্তে';

  @override
  String get repeatWeekly => 'প্রতি সপ্তাহে';

  @override
  String get repeatMonthly => 'প্রতি মাসে';

  @override
  String get repeatYearly => 'প্রতি বছর';

  @override
  String get repeatCustom => 'নিজস্ব সময়সূচি';

  @override
  String get repeatCustomHint => 'ব্যবধান, সপ্তাহের দিন বা মাসের তারিখ';

  @override
  String get repeatApply => 'প্রয়োগ করুন';

  @override
  String get repeatEnd => 'শেষ';

  @override
  String get repeatNever => 'কখনো নয়';

  @override
  String get repeatUnlimited => 'শেষের তারিখ নেই';

  @override
  String get repeatUntil => 'নির্দিষ্ট তারিখে';

  @override
  String get repeatCount => 'নির্দিষ্ট সংখ্যক বার পরে';

  @override
  String get repeatCountHint => 'প্রতিবার আলাদাভাবে গণনা করা হয়।';

  @override
  String get repeatInclusive => 'এই তারিখসহ';

  @override
  String get repeatEndTitle => 'কখন পুনরাবৃত্তি শেষ হবে?';

  @override
  String get repeatDays => 'দিন';

  @override
  String get repeatWeeks => 'সপ্তাহ';

  @override
  String get repeatMonths => 'মাস';

  @override
  String get repeatYears => 'বছর';

  @override
  String get repeatDayUnit => 'দিন';

  @override
  String get repeatWeekUnit => 'সপ্তাহ';

  @override
  String get repeatMonthUnit => 'মাস';

  @override
  String get repeatYearUnit => 'বছর';

  @override
  String get repeatEvery => 'পুনরাবৃত্তির ব্যবধান';

  @override
  String get repeatOnDays => 'সপ্তাহের দিন';

  @override
  String get repeatByDate => 'তারিখ অনুযায়ী';

  @override
  String get repeatByWeekday => 'বার অনুযায়ী';

  @override
  String get repeatOrdinal => 'মাসের কততম সপ্তাহ';

  @override
  String get repeatFirst => 'প্রথম';

  @override
  String get repeatSecond => 'দ্বিতীয়';

  @override
  String get repeatThird => 'তৃতীয়';

  @override
  String get repeatFourth => 'চতুর্থ';

  @override
  String get repeatLast => 'শেষ';

  @override
  String get repeatDayOfMonth => 'মাসের দিন';

  @override
  String get repeatSchedule => 'সময়সূচি';

  @override
  String get repeatNoDates =>
      'এই সময়সূচির সঙ্গে কোনো তারিখ মেলে না। পুনরাবৃত্তির নিয়ম বা শেষের তারিখ বদলান।';

  @override
  String get repeatMonday => 'সপ্তাহ সোমবার থেকে শুরু হয়।';

  @override
  String get repeatUpcoming => 'আগামী তারিখগুলো';

  @override
  String get repeatShortMonth =>
      'কোনো মাসে বেছে নেওয়া তারিখটি না থাকলে কাজটি সেই মাসের শেষ দিনে হবে। পরের বারও মূল তারিখটি ধরে হিসাব করা হবে।';

  @override
  String repeatEveryDays(String value) {
    return 'প্রতি $value দিন পরপর';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'প্রতি $value সপ্তাহ পরপর';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'প্রতি $value মাস পরপর';
  }

  @override
  String repeatEveryYears(String value) {
    return 'প্রতি $value বছর পরপর';
  }

  @override
  String repeatOnDate(String value) {
    return 'মাসের $value তারিখ';
  }

  @override
  String repeatUpTo(String value) {
    return '$value পর্যন্ত, ওই দিনসহ';
  }

  @override
  String repeatAfter(String value) {
    return '$value বার পরে';
  }

  @override
  String get stats => 'পরিসংখ্যান';

  @override
  String get apps => 'অ্যাপ';

  @override
  String get usageDevices => 'ডিভাইস অনুযায়ী';

  @override
  String get usagePhone => 'ফোন';

  @override
  String get usageComputer => 'কম্পিউটার';

  @override
  String get usageSum => 'সব ডিভাইসের মোট সময়';

  @override
  String get usageSumHint =>
      'একসঙ্গে ব্যবহার করলেও প্রতিটি ডিভাইসের সময় আলাদা করে গোনা হয়। প্রতিটি ডিভাইসের সীমা আলাদাভাবে প্রযোজ্য।';

  @override
  String get usageShare => 'দৈনিক মোট সময় শেয়ার করুন';

  @override
  String get usageShareHint =>
      'শুধু দৈনিক মোট সময় ও ডিভাইসের ধরন শেয়ার করা হয়, অ্যাপের নাম নয়। শেয়ার করা বন্ধ করলে পরের সিঙ্কে মোট সময় মুছে যাবে।';

  @override
  String get usageManual => 'দিনের মোট সময় লিখুন';

  @override
  String get usageManualSource => 'নিজে লেখা';

  @override
  String get usageAppleHint =>
      'Apple শুধু সিস্টেম রিপোর্টে স্ক্রিন টাইম দেখায়। কম্পিউটারে iPhone ব্যবহারের সময় দেখতে দিনের মোট সময় নিজে লিখুন।';

  @override
  String get usageWaiting =>
      'দুই ডিভাইসেই মোট সময় শেয়ার করার সুবিধা চালু করুন।';

  @override
  String get usageNoSource => 'ডিভাইসটি এই সময়ের কোনো তথ্য পাঠায়নি।';

  @override
  String get usageUpdated => 'আপডেট হয়েছে';

  @override
  String get usageInvalid => '০ থেকে ২৪ ঘণ্টার মধ্যে সময় লিখুন।';

  @override
  String get usageNotConnected =>
      'মোট সময় শেয়ার করতে দুই ডিভাইসেই Denoti সিঙ্ক চালু করুন।';

  @override
  String get usageUpgrade =>
      'সার্ভার ও দুই ডিভাইসেই মোট সময় শেয়ার করার সুবিধা থাকতে হবে।';

  @override
  String get usagePartial => 'শুধু যেসব দিনের তথ্য আছে সেগুলো গোনা হয়েছে।';

  @override
  String get usageClear => 'দিনের মোট সময় মুছুন';

  @override
  String get usageDeviceLocal => 'এই ডিভাইস';

  @override
  String get usageAutomatic => 'স্বয়ংক্রিয়';

  @override
  String get usageOff => 'সময় গণনা বন্ধ আছে';

  @override
  String get appTimeTitle => 'অ্যাপ ব্যবহারের সময়';

  @override
  String get appTimeEmpty => 'এই সময়ের জন্য এখনও কোনো তথ্য নেই';

  @override
  String get appTimeUnavailable =>
      'এই সংস্করণে স্বয়ংক্রিয়ভাবে সময়ের হিসাব রাখা যায় না।';

  @override
  String get appTimePermission => 'সময়ের হিসাব রাখার অনুমতি দেবেন?';

  @override
  String get appTimeConsent =>
      'Denoti-কে স্ক্রিন টাইমের অ্যাক্সেস দিন। সিস্টেম সেটিংস থেকে অনুমতি ফিরিয়ে নিতে পারবেন।';

  @override
  String get appTimeAndroidConsent =>
      'Android সেটিংসে Denoti-কে অ্যাপ ব্যবহারের পরিসংখ্যান দেখার অনুমতি দিন। প্রতিটি অ্যাপের তথ্য এই ডিভাইসেই থাকে। শুধু আপনার অনুমতিতে দৈনিক মোট সময় শেয়ার করা হয়।';

  @override
  String get appTimeAndroidSettings => 'সেটিংস খুলুন';

  @override
  String get appTimeAndroidAlerts =>
      'অ্যাপটি ব্যবহার করতে পারবেন। Android থেকে বিজ্ঞপ্তি আসতে দেরি হতে পারে।';

  @override
  String get appTimeAndroidTask =>
      'রিপোর্টে অ্যাপ ব্যবহারের পুরো সময় ধরা হয়। কাজের টাইমার আলাদাভাবে চলে।';

  @override
  String get appTimeAllow => 'অ্যাক্সেস দিন';

  @override
  String get appTimeDenied =>
      'স্ক্রিন টাইমের অ্যাক্সেস বন্ধ আছে। সিস্টেম সেটিংস দেখুন।';

  @override
  String get appTimeCheck => 'অ্যাক্সেস যাচাই করুন';

  @override
  String get appTimeAppleGuide =>
      'সেটিংসে স্ক্রিন টাইম খুলে অ্যাপ ও ওয়েবসাইটের কার্যকলাপ চালু করুন। Denoti বন্ধ থাকলেও সিস্টেম সময় গণনা করে।';

  @override
  String get appTimePrivacy => 'Denoti স্ক্রিনে কী আছে তা পড়ে না।';

  @override
  String get appTimeTracking => 'সময়ের হিসাব';

  @override
  String get appTimeTrackingHint =>
      'এই সুবিধা চালু করলে Denoti যতক্ষণ চলবে, ততক্ষণ সক্রিয় অ্যাপে কাটানো সময়ের হিসাব রাখবে। প্রতিটি অ্যাপের তথ্য এই ডিভাইসেই থাকে। শুধু আপনার অনুমতিতে দৈনিক মোট সময় শেয়ার করা হয়।';

  @override
  String get appTimeDesktopHint =>
      'Denoti চালু থাকলে সক্রিয় অ্যাপে কাটানো সময়ের হিসাব রাখে। প্রতিটি অ্যাপের তথ্য এই ডিভাইসেই থাকে। শুধু আপনার অনুমতিতে দৈনিক মোট সময় শেয়ার করা হয়।';

  @override
  String get appTimeWayland =>
      'এই Wayland সেশনে Denoti কোন অ্যাপটি সক্রিয় তা শনাক্ত করতে পারে না। আপনি কোনো কাজের টাইমার ব্যবহার করতে পারেন বা X11 সেশনে যেতে পারেন।';

  @override
  String get appTimeIdle =>
      '৫ মিনিট নিষ্ক্রিয় থাকলে সময়ের হিসাব রাখা সাময়িকভাবে বন্ধ হয়।';

  @override
  String get appTimeWaiting =>
      'কয়েক সেকেন্ড অন্য কোনো অ্যাপ ব্যবহার করে এখানে ফিরে আসুন।';

  @override
  String get appTimeError => 'সময়ের হিসাব আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get appTimeManual =>
      'নিজে সময়ের হিসাব রাখতে কোনো কাজের টাইমার চালু করুন।';

  @override
  String get appTimeTasks => 'কাজের তালিকায় যান';

  @override
  String get appTimeLink => 'ডায়েরির সঙ্গে লিঙ্ক';

  @override
  String get appTimeByArea => 'বিষয় অনুযায়ী';

  @override
  String get appTimeUnlinked => 'লিঙ্ক নেই';

  @override
  String get appTimeAutomatic =>
      'অ্যাপে কাটানো পুরো সময়টাই বেছে নেওয়া বিষয়ের হিসাবে যোগ হয়।';

  @override
  String get appTimeDuringTask =>
      'শুধু বেছে নেওয়া কাজ বা তার কোনো উপকাজের টাইমার চলাকালীন অ্যাপে কাটানো সময় গণনা করা হয়। এতে টাইমারের কোনো পরিবর্তন হয় না।';

  @override
  String get appTimeSelectApps => 'অ্যাপ বেছে নিন';

  @override
  String get appTimeFilterHint =>
      'বিভাগ ও ওয়েবসাইট বাদ দিয়ে আলাদা আলাদা অ্যাপ বেছে নিন। রিপোর্টে টাইমারের সময় থেকে আলাদাভাবে অ্যাপগুলো ব্যবহারের মোট সময় দেখানো হয়।';

  @override
  String get appTimeNoTask => 'কোনো কাজ নেই';

  @override
  String get appTimeLinkError => 'লিঙ্ক পরিবর্তন করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get appTimeAllApps => 'সব অ্যাপ';

  @override
  String get appRules => 'শেয়ার করা নিয়ম';

  @override
  String get appRuleName => 'নিয়মের নাম';

  @override
  String get appRuleCreate => 'শেয়ার করার জন্য নিয়ম তৈরি করুন';

  @override
  String get appRuleUse => 'নিয়ম প্রয়োগ করুন';

  @override
  String get appRulesHint =>
      'যাচাই করা ডিভাইসগুলোর মধ্যে নিয়মের নাম, সময়সীমা, রিমাইন্ডার ও ডায়েরির লিঙ্ক সিঙ্ক হয়। প্রতিটি ডিভাইসে আলাদাভাবে অ্যাপ বেছে নিন। ব্যবহারের সময় ও ব্লক করার সেটিংস সেই ডিভাইসেই থাকে।';

  @override
  String get appRuleStop => 'অ্যাপের লিঙ্ক সরান';

  @override
  String get appRuleStopHint => 'বর্তমান সেটিংস এই ডিভাইসেই থাকবে।';

  @override
  String get appRuleDelete => 'সব ডিভাইস থেকে নিয়মটি মুছে ফেলবেন?';

  @override
  String get appRulePending => 'পরিবর্তনগুলো দেখুন';

  @override
  String get appRulesUpdate =>
      'নিয়ম শেয়ার করতে দুটি ডিভাইসে ও সার্ভারে Denoti আপডেট করুন।';

  @override
  String get appRulesOffline => 'নিয়ম শেয়ার করতে ডায়েরি সিঙ্ক চালু করুন।';

  @override
  String get appRulePrivate =>
      'এই লিঙ্ক অন্য ডিভাইসের সঙ্গে শেয়ার করা যাবে না।';

  @override
  String get appLimits => 'সময়সীমা';

  @override
  String get appLimit => 'সময়সীমা';

  @override
  String get appLimitAdd => 'সময়সীমা যোগ করুন';

  @override
  String get appLimitRemove => 'সময়সীমা সরান';

  @override
  String get appLimitDaily => 'প্রতিদিন';

  @override
  String get appLimitWeekly => 'প্রতি সপ্তাহে';

  @override
  String get appLimitMonthly => 'প্রতি মাসে';

  @override
  String get appLimitCustom => 'নিজের পছন্দের সময়কাল';

  @override
  String get appLimitGoal => 'এই সময়ের লক্ষ্য';

  @override
  String get appLimitLeft => 'বাকি আছে';

  @override
  String get appLimitReached => 'সময়সীমা শেষ';

  @override
  String get appLimitOver => 'অতিরিক্ত সময়';

  @override
  String get appLimitUpcoming => 'এখনও শুরু হয়নি';

  @override
  String get appLimitEnded => 'সময়কাল শেষ';

  @override
  String get appLimitUsed => 'ব্যবহৃত সময়';

  @override
  String get appLimitHint =>
      'নির্বাচিত সময়কালে অ্যাপটি কতক্ষণ ব্যবহার করেছেন তা এখানে দেখা যায়। সময়সীমা শেষ হলেও অ্যাপটি ব্যবহার করতে পারবেন।';

  @override
  String get appLimitSelect =>
      'বিভাগ বা ওয়েবসাইট বাদ দিয়ে একটি অ্যাপ বেছে নিন।';

  @override
  String get appLimitError => 'সময়সীমা আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get appLimitMax => 'সর্বোচ্চ';

  @override
  String get appLimitAtEnd => 'সময়সীমা শেষ হলে';

  @override
  String get appLimitNotifyHint =>
      'সময় শেষ হলে আমরা জানাব। চাইলে আগেও সতর্কবার্তা পেতে পারেন।';

  @override
  String appLimitWarning(int minutes) {
    return 'সময়সীমা শেষ হতে আর $minutes মিনিট বাকি।';
  }

  @override
  String get appLimitRestrict => 'অ্যাক্সেস সীমিত করুন';

  @override
  String get appLimitRestricted => 'অ্যাক্সেস সীমিত';

  @override
  String appLimitRestore(String date) {
    return '$date রাত ১২টা থেকে আবার অ্যাপটি ব্যবহার করতে পারবেন।';
  }

  @override
  String get appLimitRestrictHint =>
      'সময় শেষ হলে স্ক্রিন টাইম অ্যাপটির অ্যাক্সেস সীমিত করবে।';

  @override
  String get appLimitAlertsOnly => 'শুধু বিজ্ঞপ্তি';

  @override
  String get appLimitRestrictError =>
      'অ্যাক্সেস সীমিত করা যায়নি। স্ক্রিন টাইমের অনুমতি পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get appLimitGoalHint =>
      '৭ দিনের বেশি সময়ের জন্য এই ডিভাইসে শুধু ব্যবহারের সময় দেখা যায়। বিজ্ঞপ্তি আসবে না এবং অ্যাপও ব্লক হবে না।';

  @override
  String get appLimitMonitorError =>
      'এই সময়সীমার জন্য বিজ্ঞপ্তি চালু করা যায়নি। অন্য একটি সময়সীমা বন্ধ করে বা সময়কাল বদলে আবার চেষ্টা করুন।';

  @override
  String get settings => 'সেটিংস';

  @override
  String get settingsJournal => 'আমার ডায়েরি';

  @override
  String get settingsData => 'আমার তথ্য';

  @override
  String get settingsOffline => 'ইন্টারনেট ছাড়াই চলে';

  @override
  String get settingsOn => 'চালু';

  @override
  String get settingsOff => 'বন্ধ';

  @override
  String get settingsVisibleAreas => 'ডায়েরিতে';

  @override
  String get settingsCustomSounds => 'পরিবর্তিত শব্দ';

  @override
  String get settingsSystemSounds => 'সিস্টেমের শব্দ';

  @override
  String get settingsSync => 'সিঙ্ক';

  @override
  String get settingsSoon => 'শিগগিরই';

  @override
  String get settingsFree => 'বিনামূল্যে';

  @override
  String get settingsNow => 'এখন';

  @override
  String get settingsPrice => 'মাসে ৫ মার্কিন ডলার';

  @override
  String get settingsPhone => 'আপনার ফোনে';

  @override
  String get settingsMac => 'আপনার Mac-এ';

  @override
  String get settingsSyncInfo =>
      'অন্য ডিভাইস অফলাইনে থাকলেও Denoti খুললে পরিবর্তনগুলো স্বয়ংক্রিয়ভাবে চলে আসে।';

  @override
  String get protectTitle => 'অ্যাপের সুরক্ষা';

  @override
  String get protectEnabled => 'ডায়েরি সুরক্ষিত';

  @override
  String get protectDisabled => 'পাসওয়ার্ড ছাড়া খুলুন';

  @override
  String get protectIntro =>
      'পাসওয়ার্ড তৈরি করুন যাতে এই ডিভাইসে শুধু আপনিই ডায়েরি খুলতে পারেন।';

  @override
  String get protectLocal => 'এই পাসওয়ার্ড শুধু এই ডিভাইসে কার্যকর।';

  @override
  String get protectUnlocking => 'লক খোলা';

  @override
  String get protectAppPassword => 'অ্যাপের পাসওয়ার্ড';

  @override
  String get protectPassword => 'পাসওয়ার্ড';

  @override
  String get protectCreate => 'পাসওয়ার্ড তৈরি করুন';

  @override
  String get protectChange => 'পাসওয়ার্ড বদলান';

  @override
  String get protectDisable => 'সুরক্ষা বন্ধ করুন';

  @override
  String get protectDisableHint =>
      'সুরক্ষা বন্ধ করলে পাসওয়ার্ড ছাড়াই ডায়েরি খোলা যাবে।';

  @override
  String get protectBioHint => 'পাসওয়ার্ড দেওয়ার পরিবর্তে ব্যবহার করুন';

  @override
  String get protectBioUnavailable =>
      'বায়োমেট্রিক যাচাই করা যাচ্ছে না। পাসওয়ার্ড ব্যবহার করুন।';

  @override
  String get protectBioReason =>
      'Denoti ডায়েরি খুলতে আপনার পরিচয় নিশ্চিত করুন।';

  @override
  String get protectConfirm => 'পরিচয় নিশ্চিত করুন';

  @override
  String get protectAuto => 'স্বয়ংক্রিয় লক';

  @override
  String get protectWhen => 'অ্যাপ থেকে বের হলে কতক্ষণ পর লক হবে?';

  @override
  String get protectNow => 'সঙ্গে সঙ্গে';

  @override
  String get protectOne => '১ মিনিট পর';

  @override
  String get protectFive => '৫ মিনিট পর';

  @override
  String get protectLock => 'এখনই লক করুন';

  @override
  String get protectNew => 'নতুন পাসওয়ার্ড';

  @override
  String get protectHeading => 'ডায়েরির পাসওয়ার্ড';

  @override
  String get protectCurrent => 'বর্তমান পাসওয়ার্ড';

  @override
  String get protectRepeat => 'আবার পাসওয়ার্ড দিন';

  @override
  String get protectMinimum => 'অন্তত ৮টি অক্ষর';

  @override
  String get protectMatches => 'পাসওয়ার্ড মিলেছে';

  @override
  String get protectMismatch => 'পাসওয়ার্ড মেলেনি';

  @override
  String get protectSave => 'পাসওয়ার্ড সেভ করুন';

  @override
  String get protectSaved => 'পাসওয়ার্ড সেভ হয়েছে';

  @override
  String get protectChanged => 'পাসওয়ার্ড বদলানো হয়েছে';

  @override
  String get protectNext => 'পরের বার ডায়েরি খোলার সময় নতুন পাসওয়ার্ড দিন।';

  @override
  String get protectCheck => 'লক পরীক্ষা করুন';

  @override
  String get protectCheckHint =>
      'সাইন ইন করার স্ক্রিন দেখতে এখনই ডায়েরি লক করুন।';

  @override
  String get protectLocked => 'ডায়েরি লক করা আছে';

  @override
  String get protectEnter => 'অ্যাপের পাসওয়ার্ড দিন।';

  @override
  String get protectOpen => 'ডায়েরি খুলুন';

  @override
  String get protectInvalid => 'ভুল পাসওয়ার্ড। আবার চেষ্টা করুন।';

  @override
  String get protectWait =>
      'অনেকবার চেষ্টা করা হয়েছে। কয়েক মিনিট অপেক্ষা করুন বা অ্যাক্সেস ফিরে পান।';

  @override
  String get protectForgot => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get protectRecover => 'অ্যাক্সেস ফিরে পান';

  @override
  String get protectRecoveryHint =>
      'সিস্টেমে পরিচয় যাচাই করে পাসওয়ার্ড রিসেট করা যায়। ডিভাইসের পাসকোড বা পাসওয়ার্ড জানা থাকলে যে কেউ এটি করতে পারবেন।';

  @override
  String get protectRecoveryReason =>
      'Denoti পাসওয়ার্ড রিসেট করতে পরিচয় নিশ্চিত করুন।';

  @override
  String get protectRecoveryFailed =>
      'পরিচয় যাচাই করা যায়নি। ডিভাইসের সুরক্ষা সেটিংস দেখুন।';

  @override
  String get protectError => 'সুরক্ষা যাচাই করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get protectShow => 'পাসওয়ার্ড দেখান';

  @override
  String get protectHide => 'পাসওয়ার্ড লুকান';

  @override
  String get protectBiometrics => 'বায়োমেট্রিক যাচাই';

  @override
  String protectBiometricLogin(String method) {
    return '$method দিয়ে সাইন ইন করুন';
  }

  @override
  String protectEnterBio(String method) {
    return 'অ্যাপের পাসওয়ার্ড দিন বা $method ব্যবহার করুন।';
  }

  @override
  String protectNextBio(String method) {
    return 'পরের বার ডায়েরি খোলার সময় নতুন পাসওয়ার্ড দিন বা $method ব্যবহার করুন।';
  }

  @override
  String get myDay => 'আমার দিন';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get moodTitle => 'আপনার দিনটা কেমন কাটল?';

  @override
  String get mood1 => 'খুব খারাপ';

  @override
  String get mood2 => 'খারাপ';

  @override
  String get mood3 => 'মোটামুটি';

  @override
  String get mood4 => 'ভালো';

  @override
  String get mood5 => 'দারুণ';

  @override
  String get note => 'আমার নোট';

  @override
  String get noteHint => 'আজকের কোন কথাটা মনে রয়ে গেল?';

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get saveError => 'সংরক্ষণ করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get readError =>
      'আপনার লেখাগুলো পড়া যায়নি। সেগুলো এখনও এই ডিভাইসে আছে।';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get themeTitle => 'অ্যাপের থিম';

  @override
  String get themeLocalOnly => 'শুধু এই ডিভাইসের থিম';

  @override
  String get themeLocalHint =>
      'অ্যাকাউন্টের সর্বশেষ থিম ফিরিয়ে আনতে বন্ধ করুন।';

  @override
  String get themeSharedHint =>
      'এখন থিমটি সব ডিভাইসে একই। বর্তমান থিমটি এখানে রাখতে চালু করুন।';

  @override
  String get themeOrbit => 'কক্ষপথ';

  @override
  String get themePorcelain => 'চীনামাটি';

  @override
  String get themeShchedryk => 'শ্চেদ্রিক';

  @override
  String get themeAfterglow => 'সন্ধ্যার আভা';

  @override
  String get themeMatcha => 'মাচা';

  @override
  String get themeStandard => 'সাধারণ';

  @override
  String get themeHoliday => 'উৎসব';

  @override
  String themeBase(String name) {
    return 'মূল থিম · $name';
  }

  @override
  String themeActive(String name) {
    return 'এখন · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date থেকে আবার “$name” থিম দেখা যাবে';
  }

  @override
  String themeUntil(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get holidayEnabled => 'উৎসবের সময় থিম বদলান';

  @override
  String get holidayHint => 'উৎসবের ৭ দিন আগে থেকে ৭ দিন পর পর্যন্ত';

  @override
  String get holidayCalendar => 'উৎসবের ক্যালেন্ডার';

  @override
  String get holidayAutomatic => 'স্বয়ংক্রিয়';

  @override
  String get holidayInternational => 'আন্তর্জাতিক দিবস';

  @override
  String holidayDeviceRegion(String name) {
    return 'ডিভাইসের অঞ্চল · $name';
  }

  @override
  String get holidayLanguageHint => 'অ্যাপের ভাষা বদলাবে না';

  @override
  String get holidayRegionSearch => 'দেশ বা অঞ্চল';

  @override
  String get holidayRegions => 'দেশ ও অঞ্চল';

  @override
  String get holidayNow => 'এখন';

  @override
  String get holidayUpNext => 'পরবর্তী থিম';

  @override
  String holidayFrom(String date, String name) {
    return '$date থেকে — $name';
  }

  @override
  String get holidayPreview => 'প্রিভিউ';

  @override
  String get holidayPreviewAction => 'থিমের প্রিভিউ দেখুন';

  @override
  String get holidayPreviewTitle => 'থিমের প্রিভিউ';

  @override
  String get holidayBrowse => 'সব উৎসব';

  @override
  String get holidayCatalog => 'উৎসবের থিম';

  @override
  String get holidayPreviewHint => 'প্রিভিউ দেখলে মূল থিম বদলাবে না';

  @override
  String get holidaySearch => 'উৎসবের নাম';

  @override
  String get holidayEndPreview => 'প্রিভিউ বন্ধ করুন';

  @override
  String get holidayDisable => 'উৎসবের থিম বন্ধ করুন';

  @override
  String get holidayEmpty => 'উৎসবের থিম এখনও নেই';

  @override
  String get holidayEmptyHint =>
      'প্রথম থিমগুলো এলে এখান থেকে স্বয়ংক্রিয়ভাবে থিম বদলানো চালু করতে পারবেন।';

  @override
  String get holidayBackToStandard => 'সাধারণ থিমে ফিরুন';

  @override
  String get holidayNoResults => 'কিছু পাওয়া যায়নি';

  @override
  String get holidayNoUpcoming => 'থিম বদলানোর কোনো সময় নির্ধারিত নেই';

  @override
  String get holidayLocalHint => 'থিম ও ক্যালেন্ডার এই ডিভাইসে রাখা হয়েছে';

  @override
  String get holidaySharedHint =>
      'থিম ও ছুটির ক্যালেন্ডার সামঞ্জস্যপূর্ণ ডিভাইসগুলোর মধ্যে সিঙ্ক হয়';

  @override
  String get holidayNewYear => 'ইংরেজি নববর্ষ';

  @override
  String get holidayChristmas => 'বড়দিন';

  @override
  String get holidayEaster => 'ইস্টার';

  @override
  String get holidayValentinesDay => 'ভালোবাসা দিবস';

  @override
  String get holidayHalloween => 'হ্যালোইন';

  @override
  String get holidayLabourDay => 'শ্রমিক দিবস';

  @override
  String get holidayPolandConstitution => 'পোল্যান্ডের সংবিধান দিবস';

  @override
  String get holidayVyshyvanka => 'ইউক্রেনীয় সূচিকর্মের শার্ট দিবস';

  @override
  String get holidayUkraineConstitution => 'ইউক্রেনের সংবিধান দিবস';

  @override
  String get holidayUkraineIndependence => 'ইউক্রেনের স্বাধীনতা দিবস';

  @override
  String get holidaySaintNicholas => 'সেন্ট নিকোলাস দিবস';

  @override
  String get holidaySpringFestival => 'বসন্ত উৎসব';

  @override
  String get holidaySeollal => 'সোল্লাল';

  @override
  String get holidayTet => 'তেত';

  @override
  String get holidaySongkran => 'সংক্রান';

  @override
  String get holidayEidAlFitr => 'ঈদুল ফিতর';

  @override
  String get holidayEidAlAdha => 'ঈদুল আজহা';

  @override
  String get holidayDiwali => 'দীপাবলি';

  @override
  String get holidayHoli => 'হোলি';

  @override
  String get holidayThanksgiving => 'থ্যাঙ্কসগিভিং';

  @override
  String get holidayCanadaDay => 'কানাডা দিবস';

  @override
  String get holidayUsIndependence => 'যুক্তরাষ্ট্রের স্বাধীনতা দিবস';

  @override
  String get holidayQuebecNationalDay => 'ক্যুবেকের জাতীয় দিবস';

  @override
  String get holidayBastilleDay => 'ফ্রান্সের জাতীয় দিবস';

  @override
  String get holidayKingsDay => 'রাজার দিবস';

  @override
  String get holidayBelgiumNationalDay => 'বেলজিয়ামের জাতীয় দিবস';

  @override
  String get holidayGermanUnity => 'জার্মান ঐক্য দিবস';

  @override
  String get holidayPolandIndependence => 'পোল্যান্ডের স্বাধীনতা দিবস';

  @override
  String get holidayItalyRepublic => 'ইতালির প্রজাতন্ত্র দিবস';

  @override
  String get holidayFerragosto => 'ফেররাগোস্তো';

  @override
  String get holidayThreeKings => 'তিন রাজার উৎসব';

  @override
  String get holidaySpainNationalDay => 'স্পেনের জাতীয় দিবস';

  @override
  String get holidayPortugalFreedom => 'মুক্তি দিবস';

  @override
  String get holidayPortugalDay => 'পর্তুগাল দিবস';

  @override
  String get holidayBrazilCarnival => 'ব্রাজিলের কার্নিভাল';

  @override
  String get holidayBrazilIndependence => 'ব্রাজিলের স্বাধীনতা দিবস';

  @override
  String get holidayMexicoIndependence => 'মেক্সিকোর স্বাধীনতা দিবস';

  @override
  String get holidayDayOfTheDead => 'মৃতদের দিবস';

  @override
  String get holidayLanternFestival => 'লণ্ঠন উৎসব';

  @override
  String get holidayDragonBoat => 'ড্রাগন নৌকা উৎসব';

  @override
  String get holidayMidAutumn => 'মধ্য-শরৎ উৎসব';

  @override
  String get holidayChuseok => 'চুসক';

  @override
  String get holidayGreeneryDay => 'সবুজ দিবস';

  @override
  String get holidayChildrensDay => 'শিশু দিবস';

  @override
  String get holidayMarineDay => 'সমুদ্র দিবস';

  @override
  String get holidayMountainDay => 'পর্বত দিবস';

  @override
  String get holidayHangulDay => 'হাঙ্গুল দিবস';

  @override
  String get holidayTetTrungThu => 'ভিয়েতনামের মধ্য-শরৎ উৎসব';

  @override
  String get holidayVietnamIndependence => 'ভিয়েতনামের স্বাধীনতা দিবস';

  @override
  String get holidayLoyKrathong => 'লয় ক্রাথং';

  @override
  String get holidayIndiaRepublic => 'ভারতের প্রজাতন্ত্র দিবস';

  @override
  String get holidayIndiaIndependence => 'ভারতের স্বাধীনতা দিবস';

  @override
  String get holidayDurgaPuja => 'দুর্গাপূজা';

  @override
  String get holidayBengaliNewYear => 'বাংলা নববর্ষ';

  @override
  String get holidayNyepi => 'ন্যেপি';

  @override
  String get holidayWaisak => 'বুদ্ধ পূর্ণিমা';

  @override
  String get holidayIndonesiaIndependence => 'ইন্দোনেশিয়ার স্বাধীনতা দিবস';

  @override
  String get holidayBangladeshIndependence => 'বাংলাদেশের স্বাধীনতা দিবস';

  @override
  String get holidayUaeUnion => 'সংযুক্ত আরব আমিরাতের ইউনিয়ন দিবস';

  @override
  String get holidayShamElNessim => 'শাম এল-নেসিম';

  @override
  String get holidayTurkeyChildren => 'জাতীয় সার্বভৌমত্ব ও শিশু দিবস';

  @override
  String get holidayTurkeyRepublic => 'তুরস্কের প্রজাতন্ত্র দিবস';

  @override
  String get holidaySaintDavid => 'সেন্ট ডেভিড দিবস';

  @override
  String get holidaySaintGeorge => 'সেন্ট জর্জ দিবস';

  @override
  String get holidayWomensDay => 'আন্তর্জাতিক নারী দিবস';

  @override
  String get holidaySaintPatrick => 'সেন্ট প্যাট্রিক দিবস';

  @override
  String get holidayAprilFools => 'এপ্রিল ফুল দিবস';

  @override
  String get holidayInternationalCatDay => 'আন্তর্জাতিক বিড়াল দিবস';

  @override
  String get holidayInternationalDogDay => 'আন্তর্জাতিক কুকুর দিবস';

  @override
  String get holidayWorldTourismDay => 'বিশ্ব পর্যটন দিবস';

  @override
  String get holidayInternationalCoffeeDay => 'আন্তর্জাতিক কফি দিবস';

  @override
  String get holidayInternationalMusicDay => 'আন্তর্জাতিক সংগীত দিবস';

  @override
  String get holidayWorldSmileDay => 'বিশ্ব হাসি দিবস';

  @override
  String get holidayWorldAnimalDay => 'বিশ্ব প্রাণী দিবস';

  @override
  String get holidayWorldKindnessDay => 'বিশ্ব দয়া দিবস';

  @override
  String get holidayInternationalMensDay => 'আন্তর্জাতিক পুরুষ দিবস';

  @override
  String get holidayInternationalHappinessDay => 'আন্তর্জাতিক সুখ দিবস';

  @override
  String get holidayWorldHealthDay => 'বিশ্ব স্বাস্থ্য দিবস';

  @override
  String get holidayEarthDay => 'ধরিত্রী দিবস';

  @override
  String get holidayWorldBookDay => 'বিশ্ব বই দিবস';

  @override
  String get holidayMothersDay => 'মা দিবস';

  @override
  String get holidayInternationalFamilyDay => 'আন্তর্জাতিক পরিবার দিবস';

  @override
  String get holidayWorldOceansDay => 'বিশ্ব মহাসাগর দিবস';

  @override
  String get holidayFathersDay => 'বাবা দিবস';

  @override
  String get holidayInternationalYogaDay => 'আন্তর্জাতিক যোগ দিবস';

  @override
  String get holidayInternationalFriendshipDay => 'আন্তর্জাতিক বন্ধুত্ব দিবস';

  @override
  String get holidayInternationalPeaceDay => 'আন্তর্জাতিক শান্তি দিবস';

  @override
  String get holidayWorldMentalHealthDay => 'বিশ্ব মানসিক স্বাস্থ্য দিবস';

  @override
  String get holidayWorldChildrensDay => 'বিশ্ব শিশু দিবস';

  @override
  String get holidayWorldMeditationDay => 'বিশ্ব ধ্যান দিবস';

  @override
  String get holidayUkraineUnity => 'ইউক্রেনের ঐক্য দিবস';

  @override
  String get holidayUkraineTrinity => 'পেন্টেকস্ট';

  @override
  String get holidayIvanKupala => 'ইভান কুপালা';

  @override
  String get holidayUkraineStatehood => 'ইউক্রেনের রাষ্ট্রীয় সত্তা দিবস';

  @override
  String get holidayUkraineFlag => 'ইউক্রেনের জাতীয় পতাকা দিবস';

  @override
  String get holidayUkraineDefenders => 'ইউক্রেনের রক্ষকদের দিবস';

  @override
  String get holidayUkraineArmedForces => 'ইউক্রেনের সশস্ত্র বাহিনী দিবস';

  @override
  String get holidayBirthday => 'জন্মদিন';

  @override
  String get holidayBirthdaySet => 'তারিখ বেছে নিন';

  @override
  String get holidayBirthdayHint =>
      'শুধু দিন ও মাস সংরক্ষণ করা হয়। থিমটি শুধু আপনার জন্মদিনে এই ডিভাইসে দেখা যাবে।';

  @override
  String get holidayBirthdayRemove => 'তারিখ মুছুন';

  @override
  String get language => 'ভাষা';

  @override
  String get systemLanguage => 'সিস্টেমের ভাষা';

  @override
  String get languageSyncHint =>
      'আপনার অ্যাকাউন্টে ভাষা সিঙ্ক হয়। “সিস্টেমের ভাষা” বেছে নিলে প্রতিটি ডিভাইস নিজের ভাষা ব্যবহার করে।';

  @override
  String get searchLanguage => 'ভাষা খুঁজুন';

  @override
  String get noResults => 'কোনো ভাষা পাওয়া যায়নি';

  @override
  String get preferences => 'পছন্দসমূহ';

  @override
  String get localOnly => 'শুধু এই ডিভাইসে';

  @override
  String get monthEmpty => 'এই মাসে কোনো লেখা নেই';

  @override
  String get weekEmpty => 'পরিসংখ্যান দেখতে প্রথম লেখাটি যোগ করুন।';

  @override
  String get entries => 'লেখা';

  @override
  String get lastWeek => 'গত ৭ দিন';

  @override
  String get averageMood => 'গড় মেজাজ';

  @override
  String get mood => 'মেজাজ';

  @override
  String get notes => 'নোট';

  @override
  String get noEntry => 'এই দিনের কোনো লেখা নেই';

  @override
  String get editDay => '‘দিন’ ট্যাবে খুলুন';

  @override
  String get statsAllTime => 'সব সময়';

  @override
  String get statsCustomDates => 'নিজস্ব তারিখ';

  @override
  String get statsEmptyRange => 'এই তারিখগুলোর তথ্য নেই';

  @override
  String get statsCompare => 'আগের সময়ের সাথে তুলনা করুন';

  @override
  String get statsReset => 'রিসেট';

  @override
  String get statsAreas => 'ক্ষেত্র';

  @override
  String get statsMyAi => 'আমার এআই';

  @override
  String get statsCards => 'সূচক সাজান';

  @override
  String get statsByArea => 'ক্ষেত্র অনুযায়ী সূচক';

  @override
  String get statsCompletedDaily => 'দৈনিক সম্পন্ন';

  @override
  String get statsRemaining => 'বাকি';

  @override
  String get statsMultiHint =>
      'একটির জন্য নাম চাপুন বা একাধিক ক্ষেত্র টিক দিন।';

  @override
  String get statsSeparate => 'ফোকাস ও টাইমারের সময় আলাদা গণনা হয়।';

  @override
  String get statsLow => 'সর্বনিম্ন';

  @override
  String get statsHigh => 'সর্বোচ্চ';

  @override
  String get statsDaily => 'দিন অনুযায়ী';

  @override
  String get statsSavedTimers => 'সংরক্ষিত টাইমারের সময়';

  @override
  String get statsTimerHint =>
      'কাজ শেষ করলে টাইমার বিরতিতে যায় এবং রেকর্ড করা সময় সংরক্ষিত থাকে।';

  @override
  String get statsShortGoals => 'লক্ষ্য';

  @override
  String get statsShortFocus => 'মনোযোগ';

  @override
  String get statsShortMeetings => 'মিটিং';

  @override
  String get statsAiIntro =>
      'সময়কাল, ক্ষেত্র ও সূচক বেছে নিন। রিপোর্টটি দেখে নিন, তারপর নির্দেশনাসহ কপি করে আপনার এআই চ্যাটে পেস্ট করুন।';

  @override
  String get statsAiPrompt =>
      'এটি আমার Denoti ডায়েরির রিপোর্ট। বাংলায় উত্তর দাও। শুধু এখানে দেওয়া তথ্য ব্যবহার করো। আমার কোনো প্রশ্ন থাকলে আগে তার উত্তর দাও। কী কী ধারা দেখা যাচ্ছে তা জানাও, সম্ভব হলে বিভিন্ন সময়কালের তুলনা করো এবং পরবর্তী দুটি বাস্তবসম্মত পদক্ষেপের পরামর্শ দাও। কোথায় তথ্যের ঘাটতি আছে তা জানাও। কোনো মান দেওয়া না থাকলে তা শূন্য ধরে নিয়ো না।';

  @override
  String get statsAiNoteCount => 'নোটের সংখ্যা';

  @override
  String get statsAiDaysWithData => 'শুধু যেসব দিনে তথ্য আছে';

  @override
  String get statsAiWeeklyGoals => 'সাপ্তাহিক লক্ষ্য';

  @override
  String get statsAiSummary => 'সারাংশ';

  @override
  String get statsAiMetrics => 'রিপোর্টে যা থাকবে';

  @override
  String get statsAiQuestion => 'এআই-এর জন্য প্রশ্ন';

  @override
  String get statsAiTemplates => 'প্রশ্নের নমুনা';

  @override
  String get statsAiPatterns => 'ধরন খুঁজে বের করো';

  @override
  String get statsAiCompare => 'সময়কাল তুলনা করো';

  @override
  String get statsAiPlan => 'একটি পরিকল্পনা প্রস্তাব করো';

  @override
  String get statsAiNoQuestion => 'প্রশ্ন ছাড়া';

  @override
  String get statsAiExcluded => 'রিপোর্টে যা থাকবে না';

  @override
  String get statsAiPrivate =>
      'ডায়েরি ও নোটের লেখা, সংযুক্তি, কাজ ও নিজের তৈরি ক্ষেত্রের নাম, ব্যক্তিগত ট্র্যাকার, Apple Health-এর তথ্য, স্ক্রিন টাইম ও ক্যালেন্ডারের ইভেন্ট। ‘সম্পর্ক’ থেকে শুধু হৃদয় চিহ্ন দিয়ে দেওয়া রেটিং অন্তর্ভুক্ত হয়।';

  @override
  String get statsAiOpen => 'রিপোর্ট দেখুন';

  @override
  String get statsAiPreview => 'প্রাকদর্শন';

  @override
  String get statsAiMissing => '—  এই দিনের কোনো মান নেই';

  @override
  String get statsAiSelect => 'অন্তত একটি সূচক বেছে নিন';

  @override
  String get statsAiNoData => 'রিপোর্টের জন্য কোনো তথ্য নেই';

  @override
  String get statsAiCopied => 'রিপোর্ট কপি করা হয়েছে';

  @override
  String get statsAiFailed =>
      'রিপোর্ট শেয়ার করা যায়নি। অন্য পদ্ধতি চেষ্টা করুন।';

  @override
  String get statsOverview => 'সারাংশ';

  @override
  String get calendarAll => 'সব বিষয়';

  @override
  String get calendarDots => 'বিন্দু';

  @override
  String get calendarScores => 'স্কোর';

  @override
  String get calendarFaces => 'মুখভঙ্গি';

  @override
  String get calendarFilter => 'বিষয়';

  @override
  String get calendarFilterHint => 'তারিখের নিচে কী দেখাবেন?';

  @override
  String get calendarMood => 'দিনের মেজাজ';

  @override
  String get calendarUnrated => 'মূল্যায়ন নেই';

  @override
  String get calendarAreaEmpty => 'এই দিনে এই বিষয়ে কোনো লেখা নেই';

  @override
  String get calendarDotsHint =>
      'যেদিন কিছু লিখেছেন, সেদিন একটি বিন্দু দেখা যায়।';

  @override
  String get calendarHeartHint => 'হৃদয় চিহ্নটি দিনের মূল্যায়ন দেখায়।';

  @override
  String get calendarAreaScore => 'বিষয়ের মূল্যায়ন';

  @override
  String get calendarDayDetails => 'দিনের লেখা';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get dataInfo => 'আপনার ডায়েরি';

  @override
  String get recentEntries => 'সাম্প্রতিক লেখা';

  @override
  String get back => 'ফিরে যান';

  @override
  String get noMood => 'মেজাজ উল্লেখ করা হয়নি';

  @override
  String get editLanguage => 'ভাষা পরিবর্তন করুন';

  @override
  String get migrationWarning =>
      'কিছু পুরোনো লেখা ইমপোর্ট করা যায়নি। মূল লেখাগুলো এখনও এই ডিভাইসে আছে।';

  @override
  String get done => 'হয়েছে';

  @override
  String get areas => 'জীবনের নানা দিক';

  @override
  String get manageAreas => 'বিষয়গুলো সাজান';

  @override
  String get manage => 'সাজান';

  @override
  String get addArea => 'বিষয় যোগ করুন';

  @override
  String get editArea => 'বিষয় সম্পাদনা করুন';

  @override
  String get areaName => 'নাম';

  @override
  String get areaExample => 'যেমন, বই পড়া';

  @override
  String get areaScale => 'রেটিং স্কেল';

  @override
  String get faces => 'মুখভঙ্গি';

  @override
  String get points => '১–৫ পয়েন্ট';

  @override
  String get hearts => 'হৃদয়';

  @override
  String get heartLow => 'কঠিন';

  @override
  String get heartHigh => 'একসঙ্গে';

  @override
  String get scaleHint =>
      'নতুন রেটিংয়ের জন্য এই স্কেল ব্যবহার করা হবে। আগের রেটিংগুলোর স্কেল বদলাবে না।';

  @override
  String get metricName => 'সংখ্যার জন্য বাড়তি ঘর';

  @override
  String get metricExample => 'যেমন, পৃষ্ঠার সংখ্যা';

  @override
  String get unit => 'একক';

  @override
  String get showInJournal => 'ডায়েরিতে দেখান';

  @override
  String get saveArea => 'বিষয় সংরক্ষণ করুন';

  @override
  String get emptyName => 'নাম লিখুন';

  @override
  String get duplicateName => 'এই নামে একটি বিষয় আগেই আছে';

  @override
  String get hidden => 'লুকানো';

  @override
  String get moveUp => 'ওপরে নিন';

  @override
  String get moveDown => 'নিচে নিন';

  @override
  String get work => 'কাজ';

  @override
  String get sport => 'ব্যায়াম';

  @override
  String get love => 'সম্পর্ক';

  @override
  String get sleep => 'ঘুম';

  @override
  String get duration => 'সময়কাল';

  @override
  String get minutes => 'মিনিট';

  @override
  String get hours => 'ঘণ্টা';

  @override
  String get walk => 'হাঁটা';

  @override
  String get draft => 'খসড়া';

  @override
  String get savedState => 'সংরক্ষিত';

  @override
  String get dayEdit => 'সম্পাদনা করুন';

  @override
  String get dayDiscard => 'পরিবর্তন বাতিল করুন';

  @override
  String get dayDiscardTitle => 'খসড়া বাতিল করবেন?';

  @override
  String get dayDiscardHint =>
      'এই দিনের অসংরক্ষিত পরিবর্তনগুলো হারিয়ে যাবে। সংরক্ষিত লেখাটি থেকে যাবে।';

  @override
  String get dayDelete => 'লেখা মুছুন';

  @override
  String dayDeleteTitle(String date) {
    return '$date তারিখের লেখাটি মুছবেন?';
  }

  @override
  String get dayDeleteHint =>
      'এই দিনের মনের অবস্থা, ডায়েরির লেখা, জীবনের বিভিন্ন দিকের মূল্যায়ন ও মন্তব্য এবং খসড়া মুছে যাবে। যুক্ত নোট ও ট্র্যাকারের ইতিহাস থেকে যাবে। এই কাজটি আর ফিরিয়ে নেওয়া যাবে না।';

  @override
  String get dayDeleted => 'লেখাটি মুছে ফেলা হয়েছে';

  @override
  String get dayDraftError => 'ডিভাইসে খসড়া সংরক্ষণ করা যায়নি।';

  @override
  String get dayInvalidFields =>
      'জীবনের বিভিন্ন দিকের ঘরগুলোতে দেওয়া মান যাচাই করুন';

  @override
  String get dayDeleteError => 'লেখাটি মোছা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get dayActions => 'লেখার বিকল্প';

  @override
  String get dayReadOnly => 'শুধু দেখা যাবে';

  @override
  String get dayOlderDrafts => 'আগের খসড়া';

  @override
  String get dayReadOnlyHint =>
      'শুধু আজ এবং আগের পাঁচ দিনের লেখা সম্পাদনা করতে পারবেন।';

  @override
  String get dayGoalAdd => 'লক্ষ্য যোগ করুন';

  @override
  String get dayGoalHint => 'যেমন, সপ্তাহে তিনবার হাঁটা।';

  @override
  String get dayGoalWalk => 'আরও হাঁটা';

  @override
  String get dayGoalWork => 'কাজের বিষয়ে নোট';

  @override
  String get dayGoalFrequency => 'সপ্তাহে কত দিন';

  @override
  String get dayGoalMinutes => 'প্রতিবার হাঁটার ন্যূনতম সময়';

  @override
  String get dayGoalSave => 'লক্ষ্য সংরক্ষণ করুন';

  @override
  String get dayGoalEdit => 'লক্ষ্য সম্পাদনা করুন';

  @override
  String get dayGoalRemove => 'লক্ষ্য মুছুন';

  @override
  String get dayGoalRule => 'শুধু এই সপ্তাহের সংরক্ষিত লেখাগুলো গণনা করা হয়।';

  @override
  String get dayGoalError => 'লক্ষ্য আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => 'সপ্তাহের লক্ষ্য';

  @override
  String get areaNote => 'নোট';

  @override
  String get invalidNumber => 'একটি পূর্ণসংখ্যা লিখুন';

  @override
  String get manageHint =>
      'কোনো বিষয় সম্পাদনা করতে সেটিতে ট্যাপ করুন। ক্রম বদলাতে হাতলটি টেনে সরান।';

  @override
  String get removeArea => 'বিষয় সরান';

  @override
  String get removeAreaHint =>
      'আগের লেখাগুলো থেকে যাবে। “বিষয় যোগ করুন” থেকে এই বিষয়টি ফিরিয়ে আনতে পারবেন।';

  @override
  String get removeCycleHint => 'মাসিক চক্রের রিমাইন্ডারও বন্ধ হয়ে যাবে।';

  @override
  String get removeLoveHint => 'ইমোজি কাউন্টার বন্ধ হয়ে যাবে।';

  @override
  String get dragArea => 'ক্রম বদলাতে টেনে সরান';

  @override
  String get areaTemplates => 'পূর্বনির্ধারিত বিষয়';

  @override
  String get restoreArea => 'বিষয় ফিরিয়ে আনুন';

  @override
  String get customArea => 'নিজস্ব বিষয়';

  @override
  String get removedAreas => 'সরানো বিষয়';

  @override
  String get activeArea => 'ইতিমধ্যে যোগ করা হয়েছে';

  @override
  String get enableArea => 'ডায়েরিতে যোগ করুন';

  @override
  String get privateTrackers => 'ট্র্যাকার';

  @override
  String get privacyHint =>
      'সিঙ্ক চালু থাকলে যাচাই করা ডিভাইসগুলোর মধ্যে কাউন্টারের সেটিংস ও প্রতিদিনের মান সিঙ্ক হয়। মাসিক চক্রের তথ্য এই ডিভাইসেই থাকে।';

  @override
  String get emojiCounter => 'কাউন্টার';

  @override
  String get counterHint =>
      '‘সম্পর্ক’ বিভাগে দেখা যাবে। এমন একটি চিহ্ন বেছে নিন যার অর্থ শুধু আপনিই জানেন।';

  @override
  String get counterStats => 'কাউন্টারের ইতিহাস';

  @override
  String get counterUp => 'এক বাড়ান';

  @override
  String get counterDown => 'এক কমান';

  @override
  String get activeDays => 'সক্রিয় দিন';

  @override
  String get totalCount => 'মোট';

  @override
  String get week => 'সপ্তাহ';

  @override
  String get month => 'মাস';

  @override
  String get year => 'বছর';

  @override
  String get withEvents => 'যেসব দিনে ঘটনা আছে';

  @override
  String get withoutEvents => 'অন্য যে দিনগুলোর তথ্য আছে';

  @override
  String get noEvents => 'এই সময়ে কোনো ঘটনা সংরক্ষণ করা হয়নি';

  @override
  String get cycle => 'মাসিক চক্র';

  @override
  String get cycleDay => 'চক্রের দিন';

  @override
  String get periodDay => 'মাসিকের দিন';

  @override
  String get estimatedStart => 'পরবর্তী মাসিক শুরুর সম্ভাব্য তারিখ';

  @override
  String get estimateHint =>
      'তারিখগুলো আনুমানিক। গর্ভনিরোধের জন্য এগুলোর ওপর নির্ভর করবেন না।';

  @override
  String get periodStart => 'মাসিক শুরু হয়েছে';

  @override
  String get periodEnd => 'মাসিক শেষ হয়েছে';

  @override
  String get periodHistory => 'মাসিকের ক্যালেন্ডার';

  @override
  String get periodOverlap =>
      'তারিখগুলো যাচাই করুন। একই দিন দুটি মাসিকের মধ্যে পড়তে পারে না। শুরুর তারিখ ভবিষ্যতের হতে পারে না।';

  @override
  String get flow => 'রক্তপাতের মাত্রা';

  @override
  String get lightFlow => 'অল্প';

  @override
  String get mediumFlow => 'মাঝারি';

  @override
  String get heavyFlow => 'বেশি';

  @override
  String get feeling => 'কেমন লাগছে?';

  @override
  String get symptoms => 'উপসর্গ';

  @override
  String get pain => 'ব্যথা';

  @override
  String get tired => 'ক্লান্তি';

  @override
  String get bloating => 'পেট ফাঁপা';

  @override
  String get confirm => 'নিশ্চিত করুন';

  @override
  String get cancel => 'বাতিল';

  @override
  String get cycleDayHint =>
      'দিনের লেখার সঙ্গে তথ্যগুলো স্বয়ংক্রিয়ভাবে সংরক্ষিত হয়।';

  @override
  String get addPeriod => 'মাসিক যোগ করুন';

  @override
  String get editPeriod => 'তারিখ বদলান';

  @override
  String get startDate => 'শুরুর তারিখ';

  @override
  String get endDate => 'শেষ দিন';

  @override
  String get ongoing => 'চলছে';

  @override
  String get removePeriod => 'তারিখ মুছুন';

  @override
  String get removePeriodHint =>
      'শুধু তারিখগুলো মুছে যাবে। প্রতিদিনের তথ্য থেকে যাবে।';

  @override
  String get noPeriods => 'শুরু করতে আপনার শেষ মাসিকের তারিখগুলো যোগ করুন।';

  @override
  String get cycleLength => 'চক্রের দৈর্ঘ্য';

  @override
  String get periodLength => 'মাসিকের সময়কাল';

  @override
  String get daysUnit => 'দিন';

  @override
  String get optional => 'ঐচ্ছিক';

  @override
  String get cycleHint =>
      'জানা থাকলে সাধারণত কত দিন চলে তা লিখুন। তিনটি পূর্ণ চক্রের পর সাম্প্রতিক তথ্যের ভিত্তিতে তারিখ অনুমান করা হবে।';

  @override
  String get reminder => 'ব্যক্তিগত রিমাইন্ডার';

  @override
  String get reminderHint => 'শুরুর সম্ভাব্য তারিখে, ব্যক্তিগত তথ্য ছাড়া।';

  @override
  String get reminderBody => 'নিজের জন্য একটু সময় নিন।';

  @override
  String get reminderError =>
      'রিমাইন্ডার সেট করা যায়নি। বিজ্ঞপ্তির অনুমতি আছে কি না দেখুন।';

  @override
  String get reminderTime => 'মনে করানোর সময়';

  @override
  String get lengthError =>
      'দিন পূর্ণসংখ্যায় লিখুন। মাসিকের সময়কাল চক্রের দৈর্ঘ্যের চেয়ে বেশি হতে পারে না।';

  @override
  String get cycleDetails => 'দৈনিক তথ্য';

  @override
  String get areaIconTitle => 'বিষয়ের আইকন';

  @override
  String get areaQuestionLabel => 'নোট লেখার জন্য প্রশ্ন';

  @override
  String get areaQuestionHint => 'কোন কথাটা মনে রয়ে গেল?';

  @override
  String get areaWorkPrompt => 'আজ কোন কাজটা ভালো হয়েছে?';

  @override
  String get areaSportPrompt => 'ব্যায়াম কেমন হলো?';

  @override
  String get areaLovePrompt => 'আজ কী আমাদের আরও কাছাকাছি এনেছে?';

  @override
  String get areaSleepPrompt => 'ঘুম কেমন হয়েছে?';

  @override
  String get areaPreviewTitle => 'ডায়েরির কার্ডের নমুনা';

  @override
  String get areaCreate => 'বিষয় তৈরি করুন';

  @override
  String get areaCreated => 'বিষয় যোগ করা হয়েছে';

  @override
  String get areaFieldsTitle => 'প্রতিদিনের ঘরগুলো';

  @override
  String get areaAddField => 'ঘর যোগ করুন';

  @override
  String get areaEditField => 'ঘর সম্পাদনা করুন';

  @override
  String get areaRemoveField => 'ঘর সরান';

  @override
  String get areaRemoveFieldHint =>
      'নতুন লেখায় এই ঘরটি আর দেখা যাবে না। আগের উত্তরগুলো সংরক্ষিত থাকবে।';

  @override
  String get areaFieldName => 'ঘরের নাম';

  @override
  String get areaFieldDuplicate => 'এই নামে একটি ঘর আগে থেকেই আছে';

  @override
  String get areaFieldKind => 'উত্তরের ধরন';

  @override
  String get areaFieldNumber => 'সংখ্যা';

  @override
  String get areaFieldText => 'লেখা';

  @override
  String get areaFieldYesNo => 'হ্যাঁ বা না';

  @override
  String get areaYes => 'হ্যাঁ';

  @override
  String get areaNo => 'না';

  @override
  String get areaFocus => 'মনোযোগ দিয়ে কাজের সময়';

  @override
  String get areaMeetings => 'মিটিংয়ের সংখ্যা';

  @override
  String get areaDistance => 'দূরত্ব';

  @override
  String get areaTogether => 'একসঙ্গে কাটানো সময়';

  @override
  String get areaKm => 'কিমি';

  @override
  String get areaExpandNote => 'নোট বড় করে দেখুন';

  @override
  String get areaApplyNote => 'দিনের লেখায় ফিরুন';

  @override
  String get areaDecimalHint =>
      '০ থেকে ৯৯৯৯৯৯ পর্যন্ত একটি সংখ্যা লিখুন। দশমিকের পর সর্বোচ্চ তিনটি অঙ্ক রাখা যাবে।';

  @override
  String get areaNoteLimit => 'সর্বোচ্চ ২,০০০ অক্ষর';

  @override
  String get areaPreviousField => 'আগের লেখার ঘর';

  @override
  String get areaAnswerHint => 'আপনার উত্তর';

  @override
  String get areaFieldSample => 'ডায়েরির নমুনা';

  @override
  String get areaFieldOptional => 'যেকোনো ঘর খালি রাখতে পারেন।';

  @override
  String get areaFieldAdded => 'ঘর যোগ করা হয়েছে';

  @override
  String get areaGood => 'ভালো';

  @override
  String get cycleNoEstimate =>
      'সম্ভাব্য তারিখ জানতে মাসিক শুরুর তারিখ ও চক্রের স্বাভাবিক দৈর্ঘ্য লিখুন অথবা চারবার মাসিক শুরুর তারিখ লিখুন।';

  @override
  String get cycleMissed =>
      'সম্ভাব্য তারিখ পেরিয়ে গেছে। নতুন হিসাব পেতে বাদ পড়া তারিখগুলো যোগ করুন।';

  @override
  String get cycleOpen => 'মাসিক শেষ হলে শেষ দিনের তারিখ লিখুন।';

  @override
  String get privateOnly =>
      'ডায়েরি থেকে আলাদাভাবে সংরক্ষিত হয়। ওই দিনের অন্য লেখাগুলো বদলাবে না।';

  @override
  String get editCheckIn => 'দিনের তথ্য বদলান';

  @override
  String get privateDraft =>
      'এই তারিখের যে পরিবর্তনগুলো এখনও সংরক্ষণ করেননি, সেগুলোও ধরা হয়েছে।';

  @override
  String get privateNoData => 'এই তারিখে কোনো চিহ্ন নেই';

  @override
  String get editCounter => 'সংখ্যা বদলান';

  @override
  String get privateCounterHint =>
      'ঘটনা যোগ করতে বা সংখ্যা বদলাতে একটি তারিখ বেছে নিন। চিহ্ন সরাতে সংখ্যা শূন্য করুন।';

  @override
  String get privateRestore =>
      'ইতিহাস দেখতে ট্র্যাকার আবার চালু করুন। রিমাইন্ডার আলাদাভাবে চালু করতে হবে।';

  @override
  String get privateCounterHidden =>
      '‘আমার দিন’-এ কাউন্টার দেখতে ‘সম্পর্ক’ বিভাগটি দেখানোর বিকল্প চালু করুন।';

  @override
  String get voiceTitle => 'ভয়েস নোট';

  @override
  String get voiceStart => 'রেকর্ড শুরু করুন';

  @override
  String get voiceRecording => 'রেকর্ড হচ্ছে';

  @override
  String get voicePaused => 'রেকর্ডিং সাময়িকভাবে থামানো হয়েছে';

  @override
  String get voiceResume => 'আবার রেকর্ড শুরু করুন';

  @override
  String get voicePause => 'রেকর্ডিং কিছুক্ষণ থামান';

  @override
  String get voiceFinish => 'রেকর্ড শেষ করুন';

  @override
  String get voicePlay => 'রেকর্ডিং শুনুন';

  @override
  String get voicePausePlay => 'শোনা কিছুক্ষণ থামান';

  @override
  String get voiceRedo => 'নতুন করে রেকর্ড করুন';

  @override
  String get voiceHint =>
      'অডিও সিঙ্ক করতে আলাদা সম্মতি প্রয়োজন। ডায়েরিতে এর সঙ্গে লিখতেও পারবেন।';

  @override
  String get voicePermission =>
      'ভয়েস নোট রেকর্ড করতে ডিভাইসের সেটিংসে Denoti-কে মাইক্রোফোন ব্যবহারের অনুমতি দিন।';

  @override
  String get voiceInterrupted =>
      'রেকর্ডিংয়ে বাধা পড়েছে। চালিয়ে যাওয়ার আগে অডিও শুনে নিন।';

  @override
  String get voiceTooShort => 'রেকর্ডিংটি খুব ছোট। আবার চেষ্টা করুন।';

  @override
  String get voiceLimit => 'রেকর্ডিংয়ের সর্বোচ্চ সময় ১০ মিনিট হয়ে গেছে।';

  @override
  String get voiceUnavailable =>
      'মাইক্রোফোন পাওয়া যাচ্ছে না। ইনপুট ডিভাইস পরীক্ষা করুন।';

  @override
  String get voiceError => 'অডিও পাওয়া যাচ্ছে না। আবার চেষ্টা করুন।';

  @override
  String get voiceDraftSaved => 'দিনের খসড়ায় ভয়েস রেকর্ডিং সংরক্ষিত হয়েছে';

  @override
  String get mediaNoSpace =>
      'যথেষ্ট জায়গা নেই। কিছু জায়গা খালি করে আবার চেষ্টা করুন।';

  @override
  String get mediaAttach => 'লেখার সঙ্গে যুক্ত করুন';

  @override
  String get mediaDiscardTitle => 'পরিবর্তন বাতিল করবেন?';

  @override
  String get mediaDiscardHint =>
      'এই সংযুক্তির অসংরক্ষিত পরিবর্তনগুলো হারিয়ে যাবে। আপনার লেখা আগের মতোই থাকবে।';

  @override
  String get mediaDiscard => 'পরিবর্তন বাতিল করুন';

  @override
  String get inkTitle => 'হাতে লেখা নোট';

  @override
  String get inkPen => 'কলম';

  @override
  String get inkEraser => 'রাবার';

  @override
  String get inkUndo => 'আগের অবস্থায় ফিরুন';

  @override
  String get inkRedo => 'আবার প্রয়োগ করুন';

  @override
  String get inkClear => 'ক্যানভাস মুছুন';

  @override
  String get inkPreview => 'প্রিভিউ';

  @override
  String get inkEdit => 'ছবি সম্পাদনা করুন';

  @override
  String get inkHint =>
      'স্টাইলাস, আঙুল বা মাউস দিয়ে লিখুন। নোটটি ছবি হিসেবে সংরক্ষিত হবে।';

  @override
  String get inkError => 'ছবি খোলা যায়নি।';

  @override
  String get inkColor => 'কলমের রং';

  @override
  String get inkSize => 'রেখার পুরুত্ব';

  @override
  String get inkLimit =>
      'আঁকার সীমায় পৌঁছেছেন। শেষ রেখাটি সরান বা ক্যানভাস মুছুন।';

  @override
  String get mediaVoice => 'ভয়েস';

  @override
  String get mediaInk => 'হাতের লেখা';

  @override
  String get mediaRemove => 'সংযুক্তি সরান';

  @override
  String get mediaRemoveHint => 'অন্য নোটগুলো থেকে যাবে।';

  @override
  String get mediaOpenError => 'সংযুক্তি খোলা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get mediaMicUsage =>
      'দিনের লেখার সঙ্গে ভয়েস নোট যুক্ত করতে Denoti-এর মাইক্রোফোন প্রয়োজন। অডিও সিঙ্ক করতে আলাদা সম্মতি প্রয়োজন।';

  @override
  String get voicePlaying => 'অডিও চলছে';

  @override
  String get journalPromptTitle => 'ডায়েরি লেখার রিমাইন্ডার';

  @override
  String get journalPromptQuestion => 'কখন ডায়েরি লেখার কথা মনে করিয়ে দেব?';

  @override
  String get journalPromptBody => 'দিনটা কেমন কাটল? এবার একটু লিখে রাখুন।';

  @override
  String get journalMorning => 'সকাল';

  @override
  String get journalNoon => 'দুপুর';

  @override
  String get journalEvening => 'সন্ধ্যা';

  @override
  String get journalCustomTime => 'নিজের পছন্দের সময়';

  @override
  String get journalWeekdays => 'সপ্তাহের দিন';

  @override
  String get journalChooseDay => 'সপ্তাহের অন্তত একটি দিন বেছে নিন।';

  @override
  String get journalSkipSaved => 'আজকের লেখা সংরক্ষণের পর আর মনে করাবেন না';

  @override
  String get journalSameTime => 'সময় মিলে গেলে একটিই বিজ্ঞপ্তি পাবেন।';

  @override
  String get journalCustomHint =>
      'অন্যান্য রিমাইন্ডারের পাশাপাশি নিজের পছন্দের সময়ও যোগ করতে পারেন।';

  @override
  String get journalChooseTime => 'ঘণ্টা ও মিনিট বেছে নিন।';

  @override
  String get journalPermissionHint =>
      'রিমাইন্ডার পেতে Denoti-কে বিজ্ঞপ্তি পাঠানোর অনুমতি দিন।';

  @override
  String get journalTimeHint => 'একাধিক সময় বেছে নিতে পারেন।';

  @override
  String get journalChooseSlot => 'রিমাইন্ডারের জন্য সময় বেছে নিন।';

  @override
  String get journalSavedToday => 'আজকের লেখা ইতিমধ্যে সংরক্ষিত হয়েছে।';

  @override
  String get journalOtherReminders => 'অন্যান্য রিমাইন্ডার';

  @override
  String get goalsTitle => 'আমার লক্ষ্য';

  @override
  String get goalNew => 'নতুন লক্ষ্য';

  @override
  String get goalCreate => 'লক্ষ্য তৈরি করুন';

  @override
  String get goalName => 'লক্ষ্যের নাম';

  @override
  String get goalArea => 'বিষয়';

  @override
  String get goalRuleTitle => 'কীভাবে দিন গোনা হয়';

  @override
  String get goalNoteRule =>
      'বেছে নেওয়া বিষয়ে একটি নোট লিখুন। দিনে একটিই লেখা গোনা হয়।';

  @override
  String get goalWalkRule =>
      '“ব্যায়াম” বিষয়ে “হাঁটা” বেছে নিয়ে কতক্ষণ হেঁটেছেন লিখুন।';

  @override
  String get goalNoteDays => 'নোট লেখার দিন';

  @override
  String get goalWalkFrom => 'হাঁটার ন্যূনতম সময়';

  @override
  String get goalPrefs => 'আপনার কী ভালো লাগে?';

  @override
  String get goalPark => 'পার্ক';

  @override
  String get goalMusic => 'গান';

  @override
  String get goalFriends => 'বন্ধুবান্ধব';

  @override
  String get goalPrefsHint => 'আপনার পছন্দ অনুযায়ী পরামর্শ দেওয়া হবে।';

  @override
  String get goalRemindDays => 'রিমাইন্ডারের দিন';

  @override
  String get goalRemindHint => 'সপ্তাহের যেকোনো দিনের অগ্রগতি গণনা করা হয়।';

  @override
  String get goalAlertBody => 'লক্ষ্যের দিকে আরেক ধাপ এগোনোর সময় হয়েছে।';

  @override
  String get goalEnd => 'লক্ষ্য শেষ করুন';

  @override
  String get goalEndHint =>
      'রিমাইন্ডার বন্ধ হবে। এই সপ্তাহ ও আগের সপ্তাহগুলোর অগ্রগতি ইতিহাসে থেকে যাবে।';

  @override
  String get goalEnded => 'লক্ষ্য শেষ হয়েছে';

  @override
  String get goalAdded => 'লক্ষ্য যোগ করা হয়েছে';

  @override
  String get goalThisWeek => 'এই সপ্তাহ';

  @override
  String get goalLastWeek => 'গত সপ্তাহ';

  @override
  String get goalEmpty => 'এখনো কোনো সক্রিয় লক্ষ্য নেই';

  @override
  String get goalEmptyHint =>
      'একটি বিষয় বেছে নিয়ে ঠিক করুন সপ্তাহে কত দিন এর জন্য সময় দেবেন।';

  @override
  String get goalNoAreas =>
      'লক্ষ্য তৈরি করতে সেটিংসে একটি বিষয় যোগ করুন বা চালু করুন।';

  @override
  String get goalIdea => 'নতুন লক্ষ্যের পরামর্শ';

  @override
  String get goalWorkHint => 'আজ কী কী করতে পেরেছেন লিখে রাখুন।';

  @override
  String get goalParkHint => 'পার্কের চেনা কোনো পথে একটু হাঁটুন।';

  @override
  String get goalMusicHint => 'হাঁটার সময় পছন্দের গান চালান।';

  @override
  String get goalFriendsHint => 'বন্ধুদেরও সঙ্গে হাঁটতে ডাকুন।';

  @override
  String get goalCounted => 'যে লেখাগুলো গণনায় এসেছে';

  @override
  String get goalNoEntries => 'এখনো কোনো লেখা গণনায় আসেনি';

  @override
  String get goalReward => 'আপনার পুরস্কার';

  @override
  String get goalRewardItems => '“ভোর” থিম ও “ঢেউ” শব্দ';

  @override
  String get goalRewardHint =>
      'লক্ষ্য পূরণের পুরস্কার সংরক্ষিত হয়েছে। অ্যাপের সাজ বেছে নেওয়ার সুবিধা পরে আসবে।';

  @override
  String get goalArchived => 'আগের সপ্তাহগুলোর তথ্য শুধু দেখা যাবে।';

  @override
  String get goalHistoryEmpty => 'গত সপ্তাহে কোনো লক্ষ্য ছিল না';

  @override
  String get goalInactive => 'বিষয়টি লুকানো আছে। রিমাইন্ডার আপাতত বন্ধ।';

  @override
  String get goalProgressTitle => 'লক্ষ্যের অগ্রগতি';

  @override
  String get goalOpenEntry => 'লেখা খুলুন';

  @override
  String get goalCountedToday => 'আজকের দিনটি ইতিমধ্যে গোনা হয়েছে';

  @override
  String get calendarFirstTitle => 'আপনার লেখাগুলো এখানে দেখা যাবে';

  @override
  String get calendarFirstHint =>
      'প্রথম লেখাটি যোগ করুন। পরে তারিখ দিয়ে খুঁজে পাবেন।';

  @override
  String get calendarFirstAction => 'প্রথম লেখা যোগ করুন';

  @override
  String get calendarNoMatches => 'এই মাসে নির্বাচিত বিষয়ে কোনো লেখা নেই।';

  @override
  String get calendarClearFilter => 'সব বিষয় দেখান';

  @override
  String get calendarToday => 'আজকের তারিখে যান';

  @override
  String get archiveWeek => 'সপ্তাহের পরিসংখ্যান';

  @override
  String get archiveWeekEmpty => 'এই সপ্তাহে কোনো লেখা নেই।';

  @override
  String statsRatedOf(String count, String total) {
    return 'মূল্যায়ন করা দিন · $total দিনের মধ্যে $count দিন';
  }

  @override
  String statsHighDays(String count, String total) {
    return '$total দিনের মধ্যে $count দিন আপনি ৪ বা ৫ দিয়েছেন।';
  }

  @override
  String get statsViewEntries => 'সব লেখা দেখুন';

  @override
  String get statsBestMonth => 'সেরা মাস';

  @override
  String get statsStreak => 'টানা লেখার সর্বোচ্চ সময় (দিন)';

  @override
  String get statsUnrated => 'মূল্যায়ন ছাড়া লেখা';

  @override
  String get statsRatings => 'মূল্যায়ন';

  @override
  String get statsPrevious => 'আগের সময়কাল';

  @override
  String get statsNext => 'পরের সময়কাল';

  @override
  String get statsCurrent => 'বর্তমান সময়কাল';

  @override
  String get statsPeriod => 'সারাংশের সময়কাল';

  @override
  String statsThrough(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get statsYearEmpty => 'এই বছরে কোনো লেখা নেই';

  @override
  String get statsSample => 'উদাহরণ · সপ্তাহের সারাংশ';

  @override
  String get statsStart => 'কী করলে আপনার মন ভালো হয়?';

  @override
  String get statsHint =>
      'দিনটি কেমন কাটল তার মূল্যায়ন করুন আর কী করলেন লিখে রাখুন। কয়েক দিন পর বুঝতে পারবেন কখন আপনার মন বেশি ভালো ছিল।';

  @override
  String get statsChange => 'আগের সপ্তাহের একই দিনগুলোর তুলনায়';

  @override
  String get statsInsight => 'এক নজরে এই সপ্তাহ';

  @override
  String statsPeak(String score) {
    return 'সেরা মেজাজ · ৫-এর মধ্যে $score';
  }

  @override
  String get statsNoRatings => 'গড় দেখতে আপনার মেজাজের মূল্যায়ন করুন।';

  @override
  String get statsFieldSummary => 'অতিরিক্ত ঘর';

  @override
  String get statsAverage => 'গড়';

  @override
  String get statsWalks => 'হাঁটার সংখ্যা';

  @override
  String get statsWalkTime => 'হাঁটার মোট সময়';

  @override
  String get statsTimedWalks => 'সময়সহ নথিভুক্ত হাঁটার সংখ্যা';

  @override
  String get statsScaleNote =>
      'শুধু একই স্কেলে দেওয়া মূল্যায়নের তুলনা করা হয়।';

  @override
  String get statsNoAreaScore => 'এই সময়ে এই বিষয়ের কোনো মূল্যায়ন নেই।';

  @override
  String get statsRelated => 'সংশ্লিষ্ট লেখা';

  @override
  String get statsWalkMood => 'হাঁটা ও মেজাজ';

  @override
  String get statsWithWalk => 'হাঁটা চিহ্নিত';

  @override
  String get statsNoWalkMark => 'হাঁটা চিহ্নিত নয়';

  @override
  String get statsWalkMissing =>
      'তুলনার জন্য হাঁটা চিহ্নিত করা আর না করা দুই ধরনের দিনেই মেজাজের মূল্যায়ন করুন।';

  @override
  String get statsWalkCaution =>
      'এক সপ্তাহের তথ্য থেকে সিদ্ধান্তে আসা যায় না। যেসব দিনে হাঁটা চিহ্নিত করেননি, সেসব দিনেও হয়তো হেঁটেছেন।';

  @override
  String get statsLocalTip => 'আপনার ডায়েরির ভিত্তিতে · এই ডিভাইসে';

  @override
  String statsWalkIdea(String minutes) {
    return '$minutes মিনিট হাঁটলে কেমন হয়? ফিরে এসে আপনার মেজাজের মূল্যায়ন করুন।';
  }

  @override
  String get statsWalkPlan => 'হাঁটার পরিকল্পনা দেখুন';

  @override
  String get statsCreateWalk => 'হাঁটার পরিকল্পনা করুন';

  @override
  String get statsEnableSport =>
      'হাঁটার পরিকল্পনা করতে “ব্যায়াম” বিষয়টি চালু করুন।';

  @override
  String get statsWalkDiff => 'মেজাজের গড় মূল্যায়নের পার্থক্য';

  @override
  String get statsRatedDays => 'মূল্যায়ন করা দিন';

  @override
  String get statsWalkDays => 'হাঁটা চিহ্নিত করা দিন';

  @override
  String get statsLowest => 'মেজাজের সর্বনিম্ন মূল্যায়ন';

  @override
  String get planWhenAlert => 'কখন মনে করিয়ে দেব?';

  @override
  String get planAlertPast => 'রিমাইন্ডারের সময় পেরিয়ে গেছে।';

  @override
  String get planAlertMissing =>
      'ঘড়ির কাঁটা এগিয়ে যাওয়ায় ওই দিন এই সময়টি নেই।';

  @override
  String get planAlertNone => 'এই কাজের জন্য আর কোনো বিজ্ঞপ্তি নির্ধারিত নেই।';

  @override
  String get planAlertSkip => 'বিজ্ঞপ্তি ছাড়াই সংরক্ষণ করবেন?';

  @override
  String get planAlertLater => 'শুধু ভবিষ্যতের জন্য রিমাইন্ডার সেট করা হবে।';

  @override
  String get planAlertFull =>
      'বিজ্ঞপ্তির তালিকা পূর্ণ। কাজের তারিখ কাছাকাছি এলে সময়সূচি আপডেট করতে Denoti খুলুন।';

  @override
  String get planSaved => 'কাজটি সংরক্ষিত হয়েছে';

  @override
  String get planAlertScheduled => 'বিজ্ঞপ্তির সময় নির্ধারিত হয়েছে';

  @override
  String get planAlertNotSet => 'বিজ্ঞপ্তির সময় নির্ধারিত হয়নি';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes মিনিট আগে';
  }

  @override
  String get planHourBefore => '১ ঘণ্টা আগে';

  @override
  String get repeatReminderMonth =>
      'কোনো মাসে বেছে নেওয়া তারিখটি না থাকলে সেই মাসের শেষ দিনে রিমাইন্ডার আসবে। এরপর মূল সময়সূচি অনুযায়ী রিমাইন্ডার আসবে।';

  @override
  String get repeatAlarmMonth =>
      'কোনো মাসে বেছে নেওয়া তারিখটি না থাকলে সেই মাসের শেষ দিনে অ্যালার্ম বাজবে। এরপর মূল সময়সূচি অনুযায়ী অ্যালার্ম বাজবে।';

  @override
  String get repeatTaskCount =>
      'নির্ধারিত প্রতিটি কাজ একবার করে গণনা করা হয়, এমনকি আপনি তা এড়িয়ে গেলেও।';

  @override
  String get repeatReminderCount =>
      'রিমাইন্ডারের প্রতিটি সময় আলাদাভাবে গণনা করা হয়। বিরতি দিলে সময়সূচির মেয়াদ বাড়ে না।';

  @override
  String get repeatAlarmCount =>
      'নির্ধারিত প্রতিটি অ্যালার্ম একবার করে গণনা করা হয়। স্নুজ করলে পুনরাবৃত্তির সংখ্যা বাড়ে না।';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'দিনে $times বার · মোট $days দিন';
  }

  @override
  String get repeatLastAlert => 'শেষ বিজ্ঞপ্তি';

  @override
  String get repeatLastAlarm => 'শেষ অ্যালার্ম';

  @override
  String get soundRemoveFailed => 'শব্দটি মোছা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get soundFromArea => 'বিষয়ের শব্দ';

  @override
  String get soundFromGroup => 'গ্রুপের শব্দ';

  @override
  String get soundForReminder => 'এই রিমাইন্ডার';

  @override
  String get scheduleStartHint => 'এই দিন থেকে সময়সূচি শুরু হবে।';

  @override
  String get scheduleEndTitle => 'শেষের তারিখ';

  @override
  String get scheduleEndHint => 'এই দিনটিও সময়সূচির অন্তর্ভুক্ত।';

  @override
  String get scheduleChooseEnd => 'একটি তারিখ বেছে নিন';

  @override
  String scheduleTaskAt(String time) {
    return 'কাজের সময় $time';
  }

  @override
  String get scheduleStartInvalid =>
      'শুরুর তারিখ হিসেবে শেষ দিন বা তার আগের কোনো দিন বেছে নিন।';

  @override
  String get notesAllTab => 'সব';

  @override
  String get notesFolders => 'ফোল্ডার';

  @override
  String get notesFolder => 'ফোল্ডার';

  @override
  String get notesFolderName => 'ফোল্ডারের নাম';

  @override
  String get notesUnfiled => 'ফোল্ডারহীন';

  @override
  String get notesMyFolders => 'আমার ফোল্ডার';

  @override
  String get notesByDate => 'তারিখ অনুযায়ী';

  @override
  String get notesNewFolder => 'নতুন ফোল্ডার';

  @override
  String get notesEditFolder => 'ফোল্ডার সম্পাদনা করুন';

  @override
  String get notesFolderColor => 'ফোল্ডারের রং';

  @override
  String get notesMoveFolder => 'ফোল্ডার সরান';

  @override
  String get notesMove => 'ফোল্ডারে সরান';

  @override
  String get notesDeleteFolder => 'ফোল্ডার মুছবেন?';

  @override
  String get notesDeleteFolderHint =>
      'নোটগুলো ফোল্ডারহীন বিভাগে যাবে। সাবফোল্ডারগুলো এক ধাপ উপরে যাবে।';

  @override
  String get notesSorting => 'সাজানোর ধরন';

  @override
  String get notesSortName => 'নাম অনুযায়ী';

  @override
  String get notesSortChanged => 'শেষ পরিবর্তন';

  @override
  String get notesSortNew => 'নতুন আগে';

  @override
  String get notesSortOld => 'পুরোনো আগে';

  @override
  String get notesSortManual => 'নিজস্ব ক্রম';

  @override
  String get notesFolderSearch => 'ফোল্ডার খুঁজুন';

  @override
  String get notesEmptyFolder => 'খালি ফোল্ডার';

  @override
  String get notesSubfolders => 'সাবফোল্ডার';

  @override
  String get notesLinkDay => 'দিনের সাথে যুক্ত করুন';

  @override
  String get notesCreate => 'নোট তৈরি করুন';

  @override
  String get notesEmptyTitle => 'প্রথম ভাবনাটি লিখে রাখুন';

  @override
  String get notesEmptyBody => 'কয়েকটি শব্দ দিয়ে শুরু করুন।';

  @override
  String get notesSearch => 'নোট খুঁজুন';

  @override
  String get notesPinned => 'পিন করা';

  @override
  String get notesRecent => 'সাম্প্রতিক';

  @override
  String get notesResults => 'অনুসন্ধানের ফলাফল';

  @override
  String get notesNoResults => 'কোনো নোট পাওয়া যায়নি';

  @override
  String get notesClearSearch => 'অনুসন্ধান মুছুন';

  @override
  String get notesTitle => 'শিরোনাম';

  @override
  String get notesBody => 'আপনার ভাবনা লিখুন…';

  @override
  String get notesSaving => 'সংরক্ষণ করা হচ্ছে…';

  @override
  String get notesSaveError =>
      'নোটটি সংরক্ষণ করা যায়নি। লেখাটি এখনও এডিটরে আছে।';

  @override
  String get notesPin => 'নোট পিন করুন';

  @override
  String get notesUnpin => 'নোটের পিন খুলুন';

  @override
  String get notesDelete => 'নোট মুছুন';

  @override
  String get notesDeleteTitle => 'এই নোটটি মুছবেন?';

  @override
  String get notesDeleteBody =>
      'নোটটি ও এর লিঙ্কগুলো মুছে যাবে। ডায়েরি ও কাজগুলো অপরিবর্তিত থাকবে।';

  @override
  String get notesActionError => 'নোট আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get notesEmptyError =>
      'নোট সংরক্ষণ করতে শিরোনাম বা কিছু লেখা যোগ করুন।';

  @override
  String get notesEdit => 'নোট সম্পাদনা করুন';

  @override
  String get noteLink => 'যুক্ত করুন';

  @override
  String get noteLinkTitle => 'নোট যুক্ত করুন';

  @override
  String get noteLinkHint => 'একাধিক লিঙ্ক যোগ করতে পারেন।';

  @override
  String get noteUnlink => 'লিঙ্ক সরান';

  @override
  String get noteLinkTask => 'কাজ বেছে নিন';

  @override
  String get noteLinkArea => 'জীবনের দিক বেছে নিন';

  @override
  String get noteLinkDay => 'দিন বেছে নিন';

  @override
  String get noteLinkSeries => 'পুরো সিরিজ';

  @override
  String get noteLinkOnce => 'শুধু এবার';

  @override
  String get noteLinkDayHint =>
      'কোনো দিনের সঙ্গে যুক্ত করলে সেই দিনের রেটিং বা পরিসংখ্যান বদলাবে না।';

  @override
  String get noteLinkNoResults => 'কিছু পাওয়া যায়নি';

  @override
  String get notesForDay => 'এই দিনের নোট';

  @override
  String get notesAll => 'সব নোট';

  @override
  String get notesLinkExisting => 'আগের নোট যুক্ত করুন';

  @override
  String get notesNoneForDay => 'এই দিনের জন্য এখনও কোনো নোট নেই';

  @override
  String get notesLinkEmpty => 'যুক্ত করার মতো অন্য কোনো নোট নেই';

  @override
  String get notesUnlinkDayHint =>
      'নোটটি তালিকায় থাকবে। অন্য সংযোগগুলোও বজায় থাকবে।';

  @override
  String get notesForDayFilter => 'এই দিন';

  @override
  String get notesForArea => 'এই বিষয়ের নোট';

  @override
  String get notesAllInArea => 'বিষয়ের সব নোট';

  @override
  String notesOnDate(String date) {
    return '$date তারিখে';
  }

  @override
  String get notesNoneForArea => 'এই বিষয়ে এখনও কোনো নোট নেই';

  @override
  String get notesNoneForAreaDay => 'নির্বাচিত দিনে এই বিষয়ে কোনো নোট নেই';

  @override
  String get notesUnlinkAreaHint => 'নোট ও তার অন্য লিঙ্কগুলো থেকে যাবে।';

  @override
  String get notesInactiveArea =>
      'এই বিষয়টি লুকানো বা মুছে ফেলা হয়েছে। নোট যুক্ত করতে এটিকে ‘আমার দিন’-এ ফিরিয়ে আনুন।';

  @override
  String get notesCreateHere => 'এখানে তৈরি করুন';

  @override
  String get notesNoActiveAreas =>
      'নোট যুক্ত করতে ‘দিন’ বিভাগে একটি বিষয় যোগ করুন।';

  @override
  String get notesLinkAreaDay =>
      'নোটটি বিষয় ও নির্বাচিত দিন দুটির সঙ্গেই যুক্ত হবে।';

  @override
  String get notesForTask => 'কাজের নোট';

  @override
  String get notesThisOccurrence => 'এবার';

  @override
  String get notesNoneForTask => 'এই কাজের জন্য এখনও কোনো নোট নেই';

  @override
  String get notesNoneForOccurrence => 'এবারের জন্য এখনও কোনো নোট নেই';

  @override
  String get notesNoneForSeries => 'পুরো সিরিজের জন্য এখনও কোনো নোট নেই';

  @override
  String get notesUnlinkTaskHint => 'নোট ও তার অন্য লিঙ্কগুলো থেকে যাবে।';

  @override
  String get notesUnlinkSeriesHint =>
      'নোটটি আর পুরো সিরিজে দেখা যাবে না। আলাদা পুনরাবৃত্তির সঙ্গে লিঙ্কগুলো থেকে যাবে।';

  @override
  String get notesAttachSeriesHint =>
      'এই কাজটি যতবার হবে, ততবারই নোটটি দেখা যাবে।';

  @override
  String get notesAttachOccurrenceHint => 'নোটটি শুধু এবারের জন্য যুক্ত হবে।';

  @override
  String get notesTaskUnavailable => 'এই পুনরাবৃত্তি আর উপলভ্য নেই।';

  @override
  String get notesTaskCalendarHint =>
      'যে দিন কাজটি করার কথা, সেই দিন বেছে নিন।';

  @override
  String get notesTextMode => 'লেখা';

  @override
  String get notesReadMode => 'পড়ুন';

  @override
  String get notesFormatting => 'ফরম্যাটিং';

  @override
  String get notesPlain => 'ফরম্যাট ছাড়া';

  @override
  String get notesHeading => 'শিরোনাম';

  @override
  String get notesBold => 'গাঢ়';

  @override
  String get notesItalic => 'তির্যক';

  @override
  String get notesBullets => 'বুলেটযুক্ত তালিকা';

  @override
  String get notesNumbered => 'সংখ্যাযুক্ত তালিকা';

  @override
  String get notesChecklist => 'চেকলিস্ট';

  @override
  String get notesQuote => 'উদ্ধৃতি';

  @override
  String get notesCode => 'কোড';

  @override
  String get notesStrike => 'মাঝে দাগ';

  @override
  String get notesLargerText => 'লেখা বড় করুন';

  @override
  String get notesNormalText => 'লেখার স্বাভাবিক আকার';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => 'আগের অবস্থায় ফিরুন';

  @override
  String get notesRedo => 'আবার প্রয়োগ করুন';

  @override
  String get notesImportFile => '.md আমদানি করুন';

  @override
  String get notesExportFile => '.md সংরক্ষণ করুন';

  @override
  String get notesFilePreview => 'শুধু পড়ার জন্য';

  @override
  String get notesFileCopyHint =>
      'Denoti একটি কপি যোগ করবে। মূল ফাইলটি অপরিবর্তিত থাকবে।';

  @override
  String get notesFileAdd => 'নোটে যোগ করুন';

  @override
  String get notesFileInvalid =>
      'UTF-8 এনকোডিংয়ের একটি .md বা .markdown টেক্সট ফাইল বেছে নিন।';

  @override
  String get notesFileTooLarge => 'সর্বোচ্চ ২ এমবি আকারের ফাইল বেছে নিন।';

  @override
  String get notesFileEmpty => 'ফাইলে কোনো লেখা নেই।';

  @override
  String get notesFileReadError => 'ফাইলটি পড়া যায়নি।';

  @override
  String get notesFileChooseAnother => 'অন্য ফাইল বেছে নিন';

  @override
  String get notesFileWriteError =>
      'ফাইলটি সংরক্ষণ করা যায়নি। অন্য জায়গা বেছে নিন বা আবার চেষ্টা করুন।';

  @override
  String get notesFileSaved => 'ফাইল সংরক্ষিত হয়েছে';

  @override
  String get notesFileExportTitle => 'ফাইল হিসেবে সংরক্ষণ করুন';

  @override
  String get notesFileExportHint =>
      'ফাইলে শুধু শিরোনাম ও লেখা থাকবে। লিঙ্কগুলো Denoti-তে থাকবে। অ্যাপের পাসওয়ার্ড ফাইলটিকে সুরক্ষা দেবে না।';

  @override
  String get notesFileBack => 'নোটে ফিরুন';

  @override
  String get notesFileName => 'ফাইলের নাম';

  @override
  String get notesFileDuplicate =>
      'এই নোটটি আগে থেকেই আছে। এগিয়ে গেলে আরেকটি কপি তৈরি হবে।';

  @override
  String get notesFileUnsupported => 'এই ডিভাইসে ফাইল বেছে নেওয়া যায় না।';

  @override
  String get hideKeyboard => 'কীবোর্ড লুকান';

  @override
  String get localDevice => 'আপনার লেখা শুধু এই ডিভাইসে';

  @override
  String get settingsDevice => 'এই ডিভাইসে';

  @override
  String get storagePrivacy =>
      'এন্ট্রিগুলো এই ডিভাইসে সংরক্ষিত থাকে। আপনার অনুমতি নিয়ে Denoti এন্ড-টু-এন্ড এনক্রিপশনের মাধ্যমে যাচাই করা ডিভাইসগুলোর মধ্যে পরিবর্তন সিঙ্ক করে। সংরক্ষণ নিশ্চিত হলে বা সর্বোচ্চ ৩০ দিন পর সার্ভার পরিবর্তনগুলো মুছে দেয়।';

  @override
  String get welcomeTasksDetail => 'একবারের কাজ ও নিয়মিত কাজ।';

  @override
  String get subtaskList => 'উপকাজ';

  @override
  String get subtaskAdd => 'উপকাজ যোগ করুন';

  @override
  String get subtaskEdit => 'উপকাজ সম্পাদনা করুন';

  @override
  String get subtaskDetails => 'বিবরণ';

  @override
  String get subtaskClose => 'উপকাজ শেষ করুন';

  @override
  String get subtaskRemoved => 'উপকাজ শেষ হয়েছে';

  @override
  String get areaCloseToday => 'এই দিনের জন্য সম্পন্ন করুন';

  @override
  String get areaReopenToday => 'সম্পন্ন চিহ্ন সরান';

  @override
  String get areaClosedToday => 'এই দিনের কাজ সম্পন্ন';

  @override
  String get areaUndo => 'আগের অবস্থায় ফিরুন';

  @override
  String get timerNotifications => 'টাইমারের বিজ্ঞপ্তি';

  @override
  String get timerLockScreen => 'লক স্ক্রিনে দেখান';

  @override
  String get timerLockDenied =>
      'iPhone-এর সেটিংসে Denoti-কে লাইভ অ্যাক্টিভিটি দেখানোর অনুমতি দিন।';

  @override
  String get timerLockFailed => 'লক স্ক্রিনে টাইমার দেখানো যায়নি।';

  @override
  String get timerNextTask => 'পরের কাজ';

  @override
  String get timerPause => 'বিরতি';

  @override
  String get timerResume => 'আবার চালান';

  @override
  String get timerEndedBody => 'সময় শেষ। Denoti-তে টাইমার দেখুন।';

  @override
  String get buildLabel => 'বিল্ড';

  @override
  String get workTimer => 'টাইমার';

  @override
  String get workEndTime => 'শেষের সময়';

  @override
  String get workTimerReset => 'টাইমার রিসেট করুন';

  @override
  String get workTimerResetHint =>
      'টাইমার রিসেট হবে এবং জমা হওয়া সময় শূন্য হয়ে যাবে।';

  @override
  String get workTimerExpired => 'সময় শেষ';

  @override
  String get workTimerAlert => 'সময় শেষ হলে জানান';

  @override
  String get workTimerRunning => 'চলছে';

  @override
  String get subtaskClearConfirm => 'উপকাজগুলো রেখে কাজটি শেষ করবেন?';

  @override
  String get workScheduleConfirm =>
      'সময়সূচি বদলালে কয়েকটি পুনরাবৃত্তি এবং সেগুলোর টাইমার ও উপকাজ মুছে যাবে। পরিবর্তনগুলো সংরক্ষণ করবেন?';

  @override
  String get healthIntegrations => 'ইন্টিগ্রেশন';

  @override
  String get healthAutoImport => 'ডায়েরিতে স্বয়ংক্রিয়ভাবে যোগ করুন';

  @override
  String get healthAutoHint =>
      'ঘুমের সময়কাল এবং প্রতিটি ব্যায়ামের ধরন ও সময়কাল স্বয়ংক্রিয়ভাবে আপডেট হবে, আগের দিনগুলোর জন্যও। সিঙ্ক চালু থাকলে এই তথ্য আপনার বিশ্বস্ত ডিভাইসগুলোতে পাঠানো হবে।';

  @override
  String get healthAutoRemove =>
      'বন্ধ করা বিভাগগুলোর স্বয়ংক্রিয় সারাংশ ডায়েরি ও সিঙ্ক করা ডিভাইস থেকে মুছে ফেলবেন? হাতে যোগ করা তথ্য থেকে যাবে।';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'ব্যায়াম';

  @override
  String get healthHint =>
      'এই iPhone-এ বেছে নেওয়া ডেটার প্রিভিউ দেখুন। Denoti এই ডেটা আপনার জার্নালে সংরক্ষণ করবে না বা কোনো সার্ভারে পাঠাবে না।';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Health-এ প্রোফাইল → অ্যাপ ও পরিষেবা → Connect খুলুন। ঘুম ও ব্যায়ামের তথ্য রেকর্ড করার অনুমতি দিন। Garmin Connect খোলা রেখে ঘড়ি সিঙ্ক করুন। Denoti-তে বেছে নেওয়া ডেটা পড়ার অনুমতি দিন।';

  @override
  String get healthSourceReview =>
      'Denoti-তে ফিরে আসুন। খোলা প্রিভিউ নিজে থেকেই আপডেট হবে। দুটি উৎসে একই ব্যায়াম দেখালে সেটি একবারই যোগ করুন।';

  @override
  String get healthSources => 'ডেটার উৎস';

  @override
  String get healthSourceSetup => 'অ্যাপ কীভাবে সংযুক্ত করবেন';

  @override
  String get healthStravaGuide =>
      'Strava-তে আপনি → সেটিংস → অ্যাপ ও ডিভাইস পরিচালনা → Health খুলুন। প্রথমে “+” এবং তারপর “Connect”-এ ট্যাপ করুন। ব্যায়ামের তথ্য রেকর্ড করার অনুমতি দিন এবং “Send to Health” চালু করুন।';

  @override
  String get healthPolarGuide =>
      'Polar Flow-তে আরও → সাধারণ সেটিংস খুলুন এবং Apple Health চালু করুন। ঘুম ও ব্যায়ামের তথ্য রেকর্ড করার অনুমতি দিন। ডেটা দেখা না গেলে “এখনই সিঙ্ক করুন”-এ ট্যাপ করুন।';

  @override
  String get healthOuraGuide =>
      'Oura মেনুতে সেটিংস → ডেটা শেয়ারিং → Apple Health খুলুন এবং “Connect to Health” চালু করুন। ব্যায়ামের তথ্য এবং ঘুমের বিভিন্ন পর্যায়সহ ঘুমের তথ্য রেকর্ড করার অনুমতি দিন। Gen3 ও পরবর্তী মডেলের জন্য সক্রিয় Oura সদস্যতা প্রয়োজন।';

  @override
  String get healthSleepStages => 'ঘুমের পর্যায়';

  @override
  String get healthSleepCore => 'হালকা ঘুম';

  @override
  String get healthSleepDeep => 'গভীর ঘুম';

  @override
  String get healthSleepREM => 'REM ঘুম';

  @override
  String get healthSleepUnspecified => 'পর্যায় উল্লেখ করা হয়নি';

  @override
  String get healthAllSources => 'সব উৎস';

  @override
  String get healthWorkoutDuplicate =>
      'একই ব্যায়াম একাধিক উৎসে রেকর্ড হয়ে থাকতে পারে। যে রেকর্ডটি যোগ করতে চান, সেটি বেছে নিন।';

  @override
  String get healthRead => 'অ্যাক্সেস চেয়ে প্রিভিউ দেখুন';

  @override
  String get healthUnavailable => 'এই ডিভাইসে Apple Health উপলভ্য নয়।';

  @override
  String get healthEmpty => 'কোনো রেকর্ড পাওয়া যায়নি';

  @override
  String get healthHelp =>
      'Health → প্রোফাইল → অ্যাপস-এ Denoti-এর অ্যাক্সেস পরীক্ষা করুন। আপনি এখনও নিজে ডেটা লিখতে পারবেন।';

  @override
  String get healthError => 'ডেটা পড়া যায়নি। আবার চেষ্টা করুন।';

  @override
  String get healthCancelled => 'অনুরোধ বাতিল করা হয়েছে।';

  @override
  String get healthSleepWindow =>
      'রাতের ঘুমের হিসাব রাখা হয় ঘুম ভাঙার তারিখ অনুযায়ী। দিনের ঘুম আলাদা করে যোগ করতে পারেন।';

  @override
  String get healthOverlap =>
      'যেসব ব্যায়ামের সময় একে অপরের সঙ্গে মিলে যায়, সেগুলো মোট হিসাবে ধরা হয় না।';

  @override
  String get healthWalking => 'হাঁটা';

  @override
  String get healthRunning => 'দৌড়';

  @override
  String get healthCycling => 'সাইক্লিং';

  @override
  String get healthSwimming => 'সাঁতার';

  @override
  String get healthOtherWorkout => 'অন্যান্য ব্যায়াম';

  @override
  String get healthTotal => 'মোট';

  @override
  String get healthPreview => 'প্রিভিউ';

  @override
  String get healthKm => 'কিমি';

  @override
  String get healthStrength => 'শক্তিবর্ধক ব্যায়াম';

  @override
  String get healthHiking => 'হাইকিং';

  @override
  String get healthYoga => 'যোগব্যায়াম';

  @override
  String get healthHiit => 'উচ্চ তীব্রতার বিরতিভিত্তিক ব্যায়াম';

  @override
  String get healthElliptical => 'এলিপটিক্যাল';

  @override
  String get healthRowing => 'রোয়িং';

  @override
  String get healthPilates => 'পিলাটিস';

  @override
  String get healthAdd => 'দিনে যোগ করুন';

  @override
  String get healthSkip => 'এড়িয়ে যান';

  @override
  String get healthAdded => 'দিনে যোগ করা হয়েছে';

  @override
  String get healthSkipped => 'এড়িয়ে যাওয়া হয়েছে';

  @override
  String get healthKeep => 'হাতে লেখা এন্ট্রি রাখুন';

  @override
  String get healthSeparate => 'আলাদাভাবে গণনা করুন';

  @override
  String get healthConflict => 'আগেই গণনা করা হয়েছে কি?';

  @override
  String get healthConflictHint =>
      'এটি অন্য কোনো ব্যায়াম হলে আলাদাভাবে গণনা করুন। আপনার এন্ট্রি ও টাইমার অপরিবর্তিত থাকবে।';

  @override
  String get healthManual => 'হাতে লেখা এন্ট্রি';

  @override
  String get healthReplace => 'একই সময়ের ব্যায়ামটি বদলাবেন?';

  @override
  String get healthReplaceHint =>
      'মোট হিসাবে শুধু নির্বাচিত ব্যায়ামটি ধরা হবে।';

  @override
  String get healthShowSport => '‘আমার দিন’-এ ‘ব্যায়াম’ দেখান';

  @override
  String get healthClear => 'ব্যায়ামের পছন্দ মুছুন';

  @override
  String get healthClearHint =>
      'এই iPhone-এ এই ডায়েরির জন্য সংরক্ষিত সব পছন্দ মুছবেন? Health-এর রেকর্ড ও হাতে লেখা এন্ট্রিগুলো অপরিবর্তিত থাকবে।';

  @override
  String get healthMissing =>
      'নিশ্চিত করা কয়েকটি ব্যায়াম পাওয়া যাচ্ছে না। Apple Health-এ রেকর্ড ও অনুমতি পরীক্ষা করুন।';

  @override
  String get healthClearDay => 'এই দিনের পছন্দ মুছুন';

  @override
  String get healthClearDayHint =>
      'এই iPhone-এ এই দিনের ব্যায়ামের পছন্দ মুছবেন? হাতে লেখা এন্ট্রি ও Health-এর তথ্য অপরিবর্তিত থাকবে।';

  @override
  String get healthWorkoutHint =>
      'এই iPhone-এ ‘ব্যায়াম’ বিভাগে শুধু নিশ্চিত করা ব্যায়ামগুলো দেখা যায়। আপনার স্বাস্থ্য সংক্রান্ত তথ্য কখনোই সার্ভারে পাঠানো হয় না।';

  @override
  String get healthFrom => 'Apple Health থেকে';

  @override
  String get healthReview => 'ব্যায়ামগুলো পর্যালোচনা করুন';

  @override
  String get healthNight => 'রাতের ঘুম';

  @override
  String get healthNap => 'দিনের ঘুম';

  @override
  String get healthReviewSleep => 'ঘুমের রেকর্ড দেখুন';

  @override
  String get healthSleepHint =>
      'এই iPhone-এ ‘ঘুম’ বিভাগে শুধু নিশ্চিত করা রেকর্ডগুলো দেখা যায়। তথ্য এই ডিভাইসেই থাকে।';

  @override
  String get healthSleepManual =>
      'হাতে লেখা একটি এন্ট্রি আছে। সেটি রাখতে পারেন অথবা Apple Health-এর ঘুমের রেকর্ড আলাদা করে দেখতে পারেন। সময় দুবার গণনা করা হবে না।';

  @override
  String get healthSleepSeparate => 'আলাদা করে দেখান';

  @override
  String get healthSleepOverlap =>
      'প্রতিবারের ঘুমের জন্য একটি মাত্র উৎস বেছে নিন।';

  @override
  String get healthSleepReplace => 'এই ঘুমের জন্য বেছে নেওয়া উৎসটি বদলাবেন?';

  @override
  String get healthShowSleep => '‘আমার দিন’-এ ‘ঘুম’ দেখান';

  @override
  String get healthSleepMissing =>
      'ঘুমের কিছু রেকর্ড পাওয়া যাচ্ছে না। Apple Health-এ রেকর্ড ও অনুমতি পরীক্ষা করুন।';

  @override
  String get healthClearSleep => 'ঘুমের পছন্দ মুছুন';

  @override
  String get healthClearSleepDay => 'এই দিনের ঘুমের পছন্দ মুছুন';

  @override
  String get healthClearSleepHint =>
      'এই iPhone-এ এই ডায়েরির জন্য ঘুমের পছন্দ মুছবেন? হাতে লেখা এন্ট্রি ও Health-এর তথ্য অপরিবর্তিত থাকবে।';

  @override
  String get healthClearSleepDayHint =>
      'এই দিনের ঘুমের পছন্দ মুছবেন? হাতে লেখা এন্ট্রি ও Health-এর তথ্য অপরিবর্তিত থাকবে।';

  @override
  String get healthAsNap => 'দিনের ঘুম হিসেবে চিহ্নিত করুন';

  @override
  String get healthAsNight => 'রাতের ঘুম হিসেবে চিহ্নিত করুন';
}
