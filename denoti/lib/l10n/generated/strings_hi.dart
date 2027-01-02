// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class StringsHi extends Strings {
  StringsHi([String locale = 'hi']) : super(locale);

  @override
  String get welcomeTitle => 'आपका दिन कैसे\nबेहतर बनता है?';

  @override
  String get welcomeJournal => 'मूड और नोट्स';

  @override
  String get welcomeJournalDetail =>
      'काम, व्यायाम और रिश्तों को अलग-अलग आँकें।';

  @override
  String get welcomePlans => 'दोहराए जाने वाले प्लान';

  @override
  String get welcomePlansDetail => 'काम, रिमाइंडर और अलार्म।';

  @override
  String get welcomeStats => 'आँकड़े और कैलेंडर';

  @override
  String get welcomeStatsDetail => 'देखें किन दिनों आपका मूड बेहतर था।';

  @override
  String get localPhone => 'डायरी सिर्फ़ आपके फ़ोन पर';

  @override
  String get localMac => 'डायरी सिर्फ़ आपके Mac पर';

  @override
  String get localDetail => 'मुफ़्त, बिना साइन अप के।';

  @override
  String get sync => 'डिवाइसों के बीच सिंक';

  @override
  String get syncDetail => 'जल्द ही · 5 अमेरिकी डॉलर प्रति माह';

  @override
  String get syncPrivacy =>
      'सर्वर एन्क्रिप्ट किए गए बदलाव डिलीवरी तक, ज़्यादा से ज़्यादा 30 दिन रखता है।';

  @override
  String get syncOnlineOnly =>
      'दोनों डिवाइस एक ही समय पर ऑनलाइन होने चाहिए। दूसरे डिवाइस पर बदलाव पहुँचने की पुष्टि होने तक वे उसी डिवाइस पर रहेंगे जहाँ उन्हें किया गया था।';

  @override
  String get syncConsentRequired =>
      'बदलाव बाद में पहुँचाने के लिए फिर से सहमति दें।';

  @override
  String get syncQueueConsent => 'बाद में डिलीवरी चालू करें';

  @override
  String get syncQueueTerms =>
      'Denoti खोलने पर बदलाव अपने आप मिल जाते हैं, भले ही दूसरा डिवाइस ऑफ़लाइन हो। सिंक में एंड-टू-एंड एन्क्रिप्शन का इस्तेमाल होता है। सिंक बंद करने पर बदलावों का आदान-प्रदान रुक जाता है। जब दूसरे डिवाइस से बदलाव सेव होने की पुष्टि मिलती है या 30 दिन पूरे हो जाते हैं, जो भी पहले हो, सर्वर पहले से मिले बदलाव हटा देता है।';

  @override
  String get authTitle => 'खाता';

  @override
  String get authLocal => 'लोकल मोड';

  @override
  String get authLocalInfo =>
      'साइन इन करने पर Denoti एक ही खाते वाले दोनों डिवाइसों पर चुनी गई श्रेणियों का इतिहास, बदलाव और हटाई गई प्रविष्टियों की जानकारी अपने आप सिंक करता है। संबंधित श्रेणियाँ चालू करने पर काउंटर की हर दिन की गिनती और “रिश्ते” क्षेत्र से कामों के लिंक भी सिंक होते हैं।';

  @override
  String get authUnavailable =>
      'इस संस्करण में अभी साइन इन की सुविधा सेट अप नहीं की गई है।';

  @override
  String get authSignIn => 'Denoti के पासवर्ड के बिना साइन इन करें';

  @override
  String get authEnter => 'Denoti में साइन इन करें';

  @override
  String authContinueWith(String provider) {
    return '$provider से साइन इन करें';
  }

  @override
  String get authConnected => 'साइन इन हो गया';

  @override
  String get authMethods => 'साइन इन के तरीके';

  @override
  String get authCode => 'एक बार इस्तेमाल होने वाला कोड';

  @override
  String get authCodeHint =>
      'ब्राउज़र में Denoti के पेज से 12 वर्णों का कोड कॉपी करें और 2 मिनट के अंदर यहाँ पेस्ट करें।';

  @override
  String get authCodeInvalid =>
      'कोड गलत है या उसकी समय सीमा खत्म हो गई है। फिर से साइन इन करें।';

  @override
  String get authLink => 'साइन इन का तरीका जोड़ें';

  @override
  String get authConfirmLink =>
      'साइन इन का यह तरीका मौजूदा प्रोफ़ाइल में जोड़ें? सिर्फ़ अपने खाते का इस्तेमाल करें।';

  @override
  String get authConflict =>
      'साइन इन का यह तरीका किसी दूसरी प्रोफ़ाइल से जुड़ा है या पहले ही जोड़ा जा चुका है।';

  @override
  String get authError => 'साइन इन नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get authSignOut => 'साइन आउट करें';

  @override
  String get authSessionEnded => 'सेशन खत्म हो गया है। फिर से साइन इन करें।';

  @override
  String get authSignOutError =>
      'सर्वर पर सेशन खत्म नहीं हो सका। कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get trustTitle => 'भरोसेमंद डिवाइस';

  @override
  String get trustStart => 'फिर से कनेक्ट करें';

  @override
  String get trustHere => 'यह डिवाइस';

  @override
  String get trustReady => 'भरोसेमंद';

  @override
  String get trustRefresh => 'सूची रीफ़्रेश करें';

  @override
  String get trustRevoke => 'ऐक्सेस रद्द करें';

  @override
  String get trustRevokeHint =>
      'उस डिवाइस से साइन आउट कर दिया जाएगा। स्थानीय प्रविष्टियाँ वहीं रहेंगी। दोबारा कनेक्ट करने के लिए उस डिवाइस पर फिर से साइन इन करें।';

  @override
  String get trustReset => 'डिवाइस की कुंजी बदलें';

  @override
  String get trustResetHint =>
      'मौजूदा कुंजी हटा दी जाएगी और सेशन खत्म हो जाएगा। नई कुंजी बनाने के लिए दोबारा साइन इन करें।';

  @override
  String get trustDelete => 'प्रोफ़ाइल हटाएँ';

  @override
  String get trustDeleteHint =>
      'आपकी प्रोफ़ाइल, साइन इन करने के तरीके और सभी डिवाइस के सेशन हमेशा के लिए हटा दिए जाएँगे। डिवाइस पर सहेजी गई प्रविष्टियाँ बनी रहेंगी।';

  @override
  String get trustError =>
      'ऐक्सेस की पुष्टि नहीं हो सकी। सूची रीफ़्रेश करें और फिर से कोशिश करें।';

  @override
  String get trustUnlock => 'कीचेन का ऐक्सेस दें';

  @override
  String get trustUnlockHint =>
      'फिर से साइन इन करने के लिए Denoti को macOS कीचेन में सहेजा गया सेशन पढ़ने दें। पासवर्ड केवल सिस्टम के डायलॉग में डालें।';

  @override
  String get syncAwaitingPair =>
      'दूसरे डिवाइस पर उसी खाते में साइन इन करें। सिंक अपने आप शुरू हो जाएगा।';

  @override
  String get syncUpdateDevice =>
      'दूसरे डिवाइस पर Denoti को अपडेट करें और खोलें।';

  @override
  String get trustVaultError =>
      'सुरक्षित स्टोरेज उपलब्ध नहीं है। डिवाइस अनलॉक करें और फिर से कोशिश करें।';

  @override
  String get trustSignOutHint =>
      'साइन आउट करने से इस डिवाइस की कुंजी हट जाएगी। डिवाइस पर सहेजी गई प्रविष्टियाँ बनी रहेंगी।';

  @override
  String get syncConflicts => 'आपस में टकराते बदलाव';

  @override
  String get syncConflictHint =>
      'चुनें कि कौन-सा वर्शन रखना है। दूसरे फ़ील्ड नहीं बदलेंगे।';

  @override
  String get syncNoConflicts => 'सभी बदलावों का मिलान हो गया है।';

  @override
  String get syncQueue => 'डिलीवरी का इंतज़ार है';

  @override
  String get syncToSend => 'भेजने की प्रतीक्षा में';

  @override
  String get syncOnServer => 'सर्वर पर';

  @override
  String get syncNeedsChoice => 'चुनना ज़रूरी है';

  @override
  String get syncCompare => 'संस्करणों की तुलना करें';

  @override
  String get syncDecideLater => 'बाद में तय करें';

  @override
  String get syncOtherDevice => 'दूसरा डिवाइस';

  @override
  String get syncMergeManually => 'मैन्युअल रूप से मिलाएँ';

  @override
  String get syncKeepBoth => 'दोनों रखें';

  @override
  String get syncPreview => 'पूर्वावलोकन';

  @override
  String get syncOriginal => 'मूल';

  @override
  String get syncCopy => 'कॉपी';

  @override
  String get syncLinks => 'लिंक';

  @override
  String get syncNoLinks => 'कोई लिंक नहीं';

  @override
  String get syncChoose => 'यह वर्शन रखें';

  @override
  String get syncRemoved => 'प्रविष्टि हटाएँ';

  @override
  String get syncKeep => 'प्रविष्टि रखें';

  @override
  String get syncCleared => 'फ़ील्ड खाली करें';

  @override
  String get syncLocalVersion => 'इस डिवाइस पर';

  @override
  String get syncStale => 'प्रविष्टि बदल गई है। सभी वर्शन फिर से देखें।';

  @override
  String get syncAreaName => 'पहलू का नाम';

  @override
  String get syncAreaIcon => 'पहलू का आइकॉन';

  @override
  String get syncAreaQuestion => 'पहलू से जुड़ा सवाल';

  @override
  String get syncCounterValue => 'काउंटर का दैनिक मान';

  @override
  String get syncRelationshipLink => 'काम का “रिश्ते” से लिंक';

  @override
  String get syncEntry => 'प्रविष्टि';

  @override
  String get syncQueueHint =>
      'जब तक हर डिवाइस बदलाव सेव करने की पुष्टि नहीं करता, वे इस डिवाइस की कतार में रहते हैं। बाद में डिलीवरी चालू होने पर सर्वर एन्क्रिप्ट किए गए बदलाव ज़्यादा से ज़्यादा 30 दिन रखता है।';

  @override
  String get syncStart => 'सिंक चालू करें';

  @override
  String get syncScope =>
      'सत्यापित डिवाइसों पर सिर्फ़ उन श्रेणियों का सहेजा गया इतिहास, नई प्रविष्टियाँ, बदलाव और हटाने की जानकारी सिंक होगी जो दोनों पर चालू हैं। इनमें काउंटर की सेटिंग, हर दिन की गिनती और “रिश्ते” क्षेत्र से कामों के लिंक भी शामिल हो सकते हैं।';

  @override
  String get syncCategories => 'सिंक की श्रेणियाँ';

  @override
  String get syncCategoriesHint =>
      'यह चुनाव इस डिवाइस पर लागू होता है। सिर्फ़ दोनों डिवाइसों पर चालू श्रेणियों का सहेजा गया इतिहास, नई प्रविष्टियाँ, बदलाव और हटाने की जानकारी सिंक होती है। किसी श्रेणी को बंद करने पर उस पर निर्भर श्रेणियाँ भी बंद हो जाती हैं। डिवाइस पर डेटा बना रहता है। अटैचमेंट अलग से चालू करें।';

  @override
  String syncRequires(String categories) {
    return 'पहले $categories चालू करें';
  }

  @override
  String get syncCatDay => 'दिन का मूड और टेक्स्ट';

  @override
  String get syncCatAreas => 'क्षेत्र, फ़ील्ड और क्रम';

  @override
  String get syncCatEntries => 'क्षेत्रों की प्रविष्टियाँ और रेटिंग';

  @override
  String get syncCatPlans => 'काम, दोहराव और उपकार्य';

  @override
  String get syncCatNotes => 'नोट्स और लिंक';

  @override
  String get syncCatTimers => 'टाइमर';

  @override
  String get syncCatGoals => 'लक्ष्य और इनाम';

  @override
  String get syncCatReminders => 'रिमाइंडर और अलर्ट';

  @override
  String get syncCatAlarms => 'अलार्म';

  @override
  String get syncCatCounter => 'काउंटर और हर दिन की गिनती';

  @override
  String get syncCatRelationships => '“रिश्ते” क्षेत्र से कामों के लिंक';

  @override
  String get syncCatRules => 'ऐप की समय सीमा के नियम';

  @override
  String get syncCatPreferences => 'भाषा, थीम और आँकड़ों के कार्ड';

  @override
  String get syncAttachments => 'वॉइस नोट और चित्र';

  @override
  String get syncAttachmentsHint => 'दोनों संगत डिवाइस पर अलग-अलग चालू करें।';

  @override
  String get syncAttachmentsConsent =>
      'पुष्टि किए गए डिवाइस पर पहले के दिनों समेत सभी सेव किए गए दिनों के वॉइस नोट और चित्र सिंक होंगे। बदलाव और हटाने की कार्रवाइयाँ भी सिंक होंगी। ड्राफ़्ट और 5 MiB से बड़ी फ़ाइलें यहीं रहेंगी। इसे बंद करने पर सेव की गई कॉपियाँ नहीं हटेंगी।';

  @override
  String get syncAttachmentsLarge => '5 MiB से बड़ी स्थानीय फ़ाइलें';

  @override
  String get syncAttachmentKeep => 'अटैचमेंट रखें';

  @override
  String get syncExcluded =>
      '“रिश्ते” क्षेत्र के नोट और दूसरी एंट्री, मासिक चक्र का डेटा, ड्राफ़्ट, स्वास्थ्य डेटा और सुरक्षा सेटिंग इसी डिवाइस पर रहेंगे। वॉइस नोट और चित्रों के लिए अलग से सहमति चाहिए।';

  @override
  String get syncWaiting => 'सिंक का इंतज़ार है';

  @override
  String get syncSending => 'बदलाव भेज रहे हैं…';

  @override
  String get syncOnline => 'कनेक्ट हो गया';

  @override
  String get syncRetrying => 'अपने आप फिर कोशिश होगी';

  @override
  String get syncLastExchange => 'पिछला सफल सिंक';

  @override
  String get syncNever => 'अभी तक सिंक नहीं हुआ';

  @override
  String get syncQueued => 'इनमें से सर्वर पर';

  @override
  String get syncExpires => 'अगली समाप्ति तिथि';

  @override
  String get syncNoPackets => 'कतार खाली है';

  @override
  String get syncRecovering => 'दोबारा मिलान हो रहा है';

  @override
  String get syncFailed => 'सिंक नहीं हो सका';

  @override
  String get syncConnectionError =>
      'अपना इंटरनेट कनेक्शन जाँचें और देखें कि सर्वर उपलब्ध है या नहीं।';

  @override
  String get syncLocalError => 'इस डिवाइस पर बदलाव तैयार नहीं हो सके।';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncServerMissing => 'इस संस्करण में सिंक सर्वर सेट अप नहीं है।';

  @override
  String get syncNeedsPeer => 'दूसरे डिवाइस का इंतज़ार है';

  @override
  String get syncWaitingDelivery => 'डिलीवरी की पुष्टि का इंतज़ार है';

  @override
  String get syncReconcileHint =>
      'बदलाव रखने की अवधि पूरी हो गई है। Denoti नए बदलाव दोबारा भेजेगा।';

  @override
  String get supportTitle => 'सहायता';

  @override
  String get supportWrite => 'हमें लिखें';

  @override
  String get supportIntro =>
      'Denoti की टीम को आपका संदेश Telegram की निजी चैट में मिलेगा।';

  @override
  String get supportTopic => 'विषय';

  @override
  String get supportBug => 'गड़बड़ी';

  @override
  String get supportIdea => 'सुझाव';

  @override
  String get supportQuestion => 'सवाल';

  @override
  String get supportMessage => 'संदेश';

  @override
  String get supportHint => 'क्या हुआ या हम क्या बेहतर कर सकते हैं?';

  @override
  String get supportContact => 'जवाब के लिए संपर्क';

  @override
  String get supportContactHint => 'ईमेल या @username';

  @override
  String get supportNoContact =>
      'संपर्क जानकारी के बिना हम जवाब नहीं दे पाएँगे।';

  @override
  String get supportInvalidContact =>
      'सही ईमेल पता या @username के रूप में Telegram का उपयोगकर्ता नाम डालें।';

  @override
  String get supportDevice => 'प्लैटफ़ॉर्म और ऐप का वर्शन जोड़ें';

  @override
  String get supportPrivacyTitle => 'क्या भेजा जाएगा';

  @override
  String get supportScreenshotAdd => 'स्क्रीनशॉट जोड़ें';

  @override
  String get supportScreenshot => 'स्क्रीनशॉट';

  @override
  String get supportScreenshotPreview => 'स्क्रीनशॉट देखें';

  @override
  String get supportScreenshotRemove => 'स्क्रीनशॉट हटाएँ';

  @override
  String get supportScreenshotError =>
      'यह इमेज नहीं खुल सकी। दूसरी इमेज चुनें।';

  @override
  String supportScreenshotLimit(int limit) {
    return 'स्क्रीनशॉट के साथ अधिकतम $limit अक्षर भेज सकते हैं। संदेश छोटा करें या स्क्रीनशॉट हटाएँ।';
  }

  @override
  String get supportPrivacy =>
      'सिर्फ़ आपके चुने हुए स्क्रीनशॉट को जोड़ा जाएगा। पासवर्ड और ऐक्सेस कोड छिपाएँ। डायरी की एंट्री और गड़बड़ी के लॉग अपने आप नहीं जोड़े जाते।';

  @override
  String get supportSend => 'भेजें';

  @override
  String get supportSending => 'भेज रहे हैं…';

  @override
  String get supportSent => 'संदेश पहुँच गया';

  @override
  String get supportThanks => 'Denoti को बेहतर बनाने में मदद के लिए धन्यवाद!';

  @override
  String get supportNew => 'नया संदेश';

  @override
  String get supportOffline => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get supportDraftSaved => 'ड्राफ़्ट इस डिवाइस पर सहेजा गया।';

  @override
  String get supportDraftError => 'इस डिवाइस पर ड्राफ़्ट नहीं सहेज पाए।';

  @override
  String get supportUnknown => 'पुष्टि का इंतज़ार है';

  @override
  String get supportUnknownDetail =>
      'अभी पता नहीं है कि संदेश पहुँचा या नहीं। दोबारा भेजने से बचने के लिए स्थिति जाँचें।';

  @override
  String get supportCheck => 'स्थिति जाँचें';

  @override
  String get supportLimited =>
      'बहुत ज़्यादा अनुरोध हैं। एक मिनट बाद फिर कोशिश करें।';

  @override
  String get supportDailyLimit =>
      'इस नेटवर्क से 24 घंटे में ज़्यादा से ज़्यादा 5 अनुरोध भेज सकते हैं। बाद में फिर कोशिश करें।';

  @override
  String get supportUnavailable => 'भेज नहीं पाए। बाद में फिर कोशिश करें।';

  @override
  String get supportInvalid => 'संदेश और संपर्क जानकारी जाँचें।';

  @override
  String get supportRetry => 'दोबारा भेजें';

  @override
  String get supportNumber => 'अनुरोध संख्या';

  @override
  String get supportReply => 'हम आपकी दी हुई संपर्क जानकारी पर जवाब भेजेंगे।';

  @override
  String get supportTeam => 'Denoti टीम';

  @override
  String get supportExplain =>
      'अपनी समस्या बताएँ या कोई सुझाव दें। इसके लिए सदस्यता की ज़रूरत नहीं है।';

  @override
  String get supportRequired => 'ज़रूरी';

  @override
  String get supportSyncTitle => 'अगर बदलाव न दिखें';

  @override
  String get supportSyncOnline =>
      'दोनों डिवाइस को इंटरनेट से जोड़ें और दोनों पर Denoti खोलें।';

  @override
  String get supportSyncAccount =>
      'पक्का करें कि दोनों पर एक ही Denoti प्रोफ़ाइल चुनी गई है।';

  @override
  String get supportSyncTrust =>
      'जाँचें कि दोनों डिवाइस भरोसेमंद हैं और ज़रूरी डेटा के लिए सिंक चालू है।';

  @override
  String get supportMine => 'मेरा अनुरोध';

  @override
  String get supportNotProvided => 'नहीं दिया गया';

  @override
  String get supportCheckInfo => 'स्थिति जाँचने से नया अनुरोध नहीं बनेगा।';

  @override
  String get supportChecking => 'जाँच रहे हैं…';

  @override
  String get analyticsTitle => 'तकनीकी विश्लेषण';

  @override
  String get analyticsLocal =>
      'Denoti इसी डिवाइस पर डायरी के आँकड़े तैयार करता है।';

  @override
  String get analyticsReport =>
      'आपकी अनुमति से Denoti के सिंक सर्वर को सिर्फ़ ऐप का वर्शन, प्लेटफ़ॉर्म और सिंक के नतीजे की श्रेणी मिलती है। रिपोर्ट में डायरी की एंट्री या पहचानकर्ता शामिल नहीं होते।';

  @override
  String get analyticsRetention =>
      'सर्वर मेमोरी में सिर्फ़ कुल गिनती रखता है और उसे रोज़ 00:00 UTC पर शून्य कर देता है।';

  @override
  String get analyticsToggle => 'तकनीकी रिपोर्ट भेजें';

  @override
  String get analyticsChoice =>
      'आप यहाँ कभी भी रिपोर्ट बंद कर सकते हैं। सिंक काम करता रहेगा।';

  @override
  String get analyticsUnavailable =>
      'इस वर्शन में सिंक सर्वर सेट नहीं किया गया है। रिपोर्ट नहीं भेजी जाती हैं।';

  @override
  String get planColor => 'काम का रंग';

  @override
  String get colorAuto => 'अपने आप';

  @override
  String get colorAccent => 'एक्सेंट';

  @override
  String get colorLavender => 'लैवेंडर';

  @override
  String get colorBlue => 'नीला';

  @override
  String get colorMint => 'मिंट';

  @override
  String get colorGold => 'सुनहरा';

  @override
  String get colorPink => 'गुलाबी';

  @override
  String get backupTitle => 'एन्क्रिप्ट किया गया बैकअप';

  @override
  String get backupAutomatic => 'अपने आप बैकअप';

  @override
  String get backupAutomaticHint =>
      'आखिरी बदलाव के 5 मिनट बाद Denoti इस डिवाइस पर एक अलग बैकअप सेव करता है।';

  @override
  String get backupAutomaticUnlock =>
      'मैन्युअल बैकअप बनाएँ या उसकी जाँच करें, ताकि Denoti इस डिवाइस की कीचेन में कुंजी सेव कर सके।';

  @override
  String get backupAutomaticActive =>
      'ऐप अनलॉक या रीस्टार्ट करने पर बैकअप अपने आप फिर से बनने लगेंगे।';

  @override
  String get backupAutomaticKeyError =>
      'कीचेन में बैकअप की कुंजी का ऐक्सेस नहीं मिल रहा है। मैन्युअल बैकअप की फिर से जाँच करें।';

  @override
  String get backupAutomaticKeyRemovalError =>
      'अपने आप बैकअप बनाना बंद है। सहेजी गई कुंजी हटाने के लिए कीचेन अनलॉक करें।';

  @override
  String get backupAutomaticKeyPending => 'कीचेन की जाँच हो रही है…';

  @override
  String get backupAutomaticFailed => 'अपने आप बना बैकअप अपडेट नहीं हो सका।';

  @override
  String get backupAutomaticExport => 'अपने आप बना बैकअप सेव करें…';

  @override
  String get backupAutomaticLatest => 'इस डिवाइस पर पिछला बैकअप';

  @override
  String get backupFolderLatest => 'फ़ोल्डर में आखिरी बार सेव किया गया';

  @override
  String get backupTimeUnknown => 'अभी कोई डेटा नहीं है';

  @override
  String get backupFolder => 'अतिरिक्त बैकअप फ़ोल्डर';

  @override
  String get backupFolderHint =>
      'Denoti इस डिवाइस के पिछले 7 एन्क्रिप्टेड बैकअप आपके चुने हुए फ़ोल्डर में रखता है। फ़ोल्डर इस डिवाइस पर या iCloud Drive में हो सकता है।';

  @override
  String get backupFolderChoose => 'फ़ोल्डर चुनें…';

  @override
  String get backupFolderChange => 'फ़ोल्डर बदलें…';

  @override
  String get backupFolderRemove => 'इस फ़ोल्डर का उपयोग बंद करें';

  @override
  String get backupFolderError =>
      'इस फ़ोल्डर का उपयोग नहीं हो सकता। अनुमति जाँचें या दूसरा फ़ोल्डर चुनें।';

  @override
  String get backupFolderWriteError =>
      'लोकल कॉपी सुरक्षित है। अतिरिक्त कॉपी सेव नहीं हो पाई।';

  @override
  String get backupFolderLocal => 'सिर्फ़ इस डिवाइस पर';

  @override
  String get backupAutomaticReadError => 'यह सेटिंग लोड नहीं हो सकी।';

  @override
  String get backupAutomaticError =>
      'आपकी पसंद सेव नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get backupIntro =>
      'बैकअप में आपकी डायरी की प्रविष्टियाँ, वॉइस नोट और चित्र शामिल हैं। आप साइन इन किए बिना बैकअप बना सकते हैं और उसकी जाँच कर सकते हैं।';

  @override
  String get backupPasswordHint =>
      'कम से कम 12 अक्षरों का अलग पासवर्ड इस्तेमाल करें। इसे सुरक्षित जगह पर रखें। Denoti इसे वापस नहीं ला सकेगा।';

  @override
  String get backupCreate => 'बनाएँ और जाँचें';

  @override
  String get backupReplace => 'बैकअप बदलें';

  @override
  String get backupReplacePrompt =>
      'नए बैकअप की जाँच सफल होने पर उसे पुराने बैकअप की जगह सेव करें?';

  @override
  String get backupVerify => 'डेटा वापस लाने की जाँच करें';

  @override
  String get backupSuccess =>
      'बैकअप से डेटा वापस लाने की जाँच सफल रही। डायरी की प्रविष्टियाँ नहीं बदली गईं।';

  @override
  String get backupCreateError =>
      'बैकअप बनाने और जाँचने में समस्या हुई। डिवाइस में खाली जगह जाँचें और फिर से कोशिश करें।';

  @override
  String get backupVerifyError =>
      'पासवर्ड जाँचें। हो सकता है कि बैकअप खराब हो गया हो या उपलब्ध न हो।';

  @override
  String get backupReadError =>
      'यह जाँचना संभव नहीं था कि बैकअप मौजूद है या नहीं।';

  @override
  String get backupTooLarge =>
      'डायरी का आकार इतना बड़ा है कि इस डिवाइस पर इसका बैकअप नहीं बनाया जा सकता।';

  @override
  String get backupExport => 'फ़ाइल सेव करें…';

  @override
  String get backupExportHint =>
      'फ़ाइल में आपका डेटा वैसा ही होगा जैसा बैकअप बनाते समय था। फ़ाइल खोलने के लिए उस बैकअप का पासवर्ड चाहिए।';

  @override
  String get backupExportSuccess => 'एन्क्रिप्ट की गई फ़ाइल सेव हो गई।';

  @override
  String get backupExportError =>
      'फ़ाइल सेव नहीं हो सकी। खाली जगह की जाँच करें या कोई दूसरा फ़ोल्डर चुनें।';

  @override
  String get backupExportStale =>
      'लोकल बैकअप बदल गया है या उपलब्ध नहीं है। रीफ़्रेश करके फिर कोशिश करें।';

  @override
  String get backupImport => 'फ़ाइल से डेटा वापस लाएँ…';

  @override
  String get backupImportHint =>
      'डायरी में कोई बदलाव किए बिना चुने हुए बैकअप की जाँच करने के लिए उसका पासवर्ड डालें।';

  @override
  String get backupImportCheck => 'फ़ाइल जाँचें';

  @override
  String get backupImportPreview => 'झलक';

  @override
  String get backupImportDate => 'फ़ाइल में बदलाव की तारीख';

  @override
  String get backupImportAttachments => 'अटैचमेंट';

  @override
  String get backupImportWarning =>
      'डेटा वापस लाने पर बैकअप का डेटा आपकी मौजूदा डायरी की जगह ले लेगा। जो बदलाव बैकअप में नहीं हैं, वे खो जाएँगे।';

  @override
  String get backupImportReadError =>
      'फ़ाइल नहीं खुल सकी। ऐसी .denoti बैकअप फ़ाइल चुनें जिसे आप खोल सकते हैं।';

  @override
  String get backupImportIncompatible =>
      'Denoti का यह वर्शन इस बैकअप के फ़ॉर्मैट या डेटा की संरचना का समर्थन नहीं करता।';

  @override
  String get backupImportTooLarge =>
      'फ़ाइल का आकार बैकअप के लिए तय सीमा से ज़्यादा है।';

  @override
  String get backupRestore => 'डायरी वापस लाएँ…';

  @override
  String get backupRestoreConfirm => 'डायरी बदलें';

  @override
  String get backupRestoreHint =>
      'डायरी बदलने की पुष्टि के लिए इस बैकअप का पासवर्ड फिर से डालें। इस डिवाइस पर सिंक बंद हो जाएगा। कोई गड़बड़ी होने पर आपका मौजूदा डेटा सुरक्षित रहेगा।';

  @override
  String get backupRestoreProgress => 'डायरी वापस लाई जा रही है…';

  @override
  String get backupRestoreSuccess =>
      'डायरी वापस आ गई है। इस डिवाइस पर सिंक बंद है।';

  @override
  String get backupRestoreError =>
      'डायरी वापस नहीं लाई जा सकी। आपका मौजूदा डेटा सुरक्षित है।';

  @override
  String get backupRestorePasswordError =>
      'बैकअप का पासवर्ड गलत है। फिर से कोशिश करें।';

  @override
  String get backupRestoreWarning =>
      'जो बदलाव अभी तक नहीं भेजे गए हैं, उन्हें कतार से हटा दिया जाएगा। जब तक आप दोबारा सिंक चालू नहीं करेंगे, वापस लाई गई एंट्रियाँ इसी डिवाइस पर रहेंगी।';

  @override
  String get backupRestoreAlarms => 'वापस लाए गए अलार्म रोक दिए जाएँगे।';

  @override
  String get start => 'शुरू करें';

  @override
  String get storage => 'डेटा स्टोरेज';

  @override
  String get close => 'बंद करें';

  @override
  String get macFree => 'आपके Mac पर · मुफ़्त';

  @override
  String get phoneFree => 'आपके फ़ोन पर · मुफ़्त';

  @override
  String get offline =>
      'बिना इंटरनेट के भी लिखें। आपकी प्रविष्टियाँ इसी डिवाइस पर सेव होती हैं।';

  @override
  String get comingPrice => 'जल्द ही · 5 अमेरिकी डॉलर प्रति माह';

  @override
  String get planDetails =>
      'सदस्यता सिर्फ़ अलग-अलग डिवाइस पर डायरी सिंक करने के लिए चाहिए होगी।';

  @override
  String get goJournal => 'डायरी खोलें';

  @override
  String get day => 'दिन';

  @override
  String get calendar => 'कैलेंडर';

  @override
  String get plans => 'योजनाएँ';

  @override
  String get tasks => 'काम';

  @override
  String get reminders => 'रिमाइंडर';

  @override
  String get alarms => 'अलार्म';

  @override
  String get alarm => 'अलार्म';

  @override
  String get alarmAdd => 'अलार्म जोड़ें';

  @override
  String get alarmNew => 'नया अलार्म';

  @override
  String get alarmEdit => 'अलार्म बदलें';

  @override
  String get alarmDelete => 'अलार्म हटाएँ';

  @override
  String get alarmRemoveHint =>
      'यह अलार्म हटा दिया जाएगा। अगर इसे स्नूज़ किया गया है, तो वह भी रद्द हो जाएगा।';

  @override
  String get alarmName => 'अलार्म का नाम';

  @override
  String get alarmWake => 'जागना';

  @override
  String get alarmNext => 'अगला अलार्म';

  @override
  String get alarmEmpty => 'अभी कोई अलार्म नहीं है';

  @override
  String get alarmNoNext => 'कोई अलार्म तय नहीं है';

  @override
  String get alarmSnooze => '10 मिनट के लिए स्नूज़ करें';

  @override
  String get alarmStop => 'रोकें';

  @override
  String get alarmSnoozed => 'स्नूज़ किया गया';

  @override
  String get alarmRinging => 'समय हो गया';

  @override
  String get alarmTest => 'आवाज़ जाँचें';

  @override
  String get alarmPermission => 'अलार्म की अनुमति दें';

  @override
  String get alarmDenied =>
      'सिस्टम सेटिंग्स में अलार्म बंद हैं। शेड्यूल सहेज लिया गया है।';

  @override
  String get alarmFallback =>
      'इस डिवाइस पर सिर्फ़ सामान्य रिमाइंडर उपलब्ध हैं। आवाज़ सूचनाओं और फ़ोकस मोड की सेटिंग्स पर निर्भर करती है।';

  @override
  String get alarmLimit =>
      'कुछ अलार्म सेट नहीं हो सके। ज़रूरत न होने पर कुछ अलार्म बंद करें या शेड्यूल की अवधि घटाएँ।';

  @override
  String get alarmPast => 'आगे का समय चुनें या दोहराने की सेटिंग्स बदलें।';

  @override
  String get alarmDevice => 'अलार्म का डिवाइस';

  @override
  String get alarmDeviceHint =>
      'शेड्यूल पाने और अलार्म की अनुमति देने के लिए चुने हुए डिवाइस पर Denoti खोलें।';

  @override
  String get alarmSignal => 'अलार्म का समय';

  @override
  String get alarmEnabled => 'चालू';

  @override
  String get alarmDisabled => 'बंद';

  @override
  String get alarmUnavailable =>
      'अलार्म सेट नहीं हो सका। अनुमतियाँ जाँचें और फिर कोशिश करें।';

  @override
  String get alarmHorizon =>
      'जटिल शेड्यूल के लिए Denoti अगले कुछ अलार्म पहले ही सेट कर देता है। आगे के अलार्म सेट करने के लिए नियमित रूप से ऐप खोलें।';

  @override
  String get alarmUsage =>
      'Denoti आपके चुने हुए समय पर आपको सूचित करने के लिए अलार्म का उपयोग करता है, भले ही स्क्रीन लॉक हो।';

  @override
  String get alarmPreview => 'प्रीव्यू';

  @override
  String get alarmCancelSnooze => 'स्नूज़ रद्द करें';

  @override
  String get alarmCheck => 'अलार्म का प्रीव्यू देखें';

  @override
  String get alarmMacNotice =>
      'Mac पर सूचनाएँ भेजी जाती हैं। आवाज़ सूचनाओं और फ़ोकस की सेटिंग्स पर निर्भर करती है। Mac के स्लीप मोड में होने पर आवाज़ शायद न आए।';

  @override
  String get alarmHaptics => 'कंपन';

  @override
  String get alarmHapticsSystem => 'iOS के नियंत्रण में';

  @override
  String get alarmTrial => 'टेस्ट अलार्म';

  @override
  String get alarmTrialAction => 'टेस्ट अलार्म का समय तय करें';

  @override
  String get alarmTrialHint =>
      'एक बार के लिए असली अलार्म सेट करने के लिए सेव करें। यह साइलेंट मोड में भी बज सकता है।';

  @override
  String get alarmTrialFallback =>
      'एक टेस्ट सूचना का समय तय करने के लिए सेव करें।';

  @override
  String get alarmSoundFallback =>
      'यह ध्वनि उपलब्ध नहीं है। इसकी जगह सिस्टम की ध्वनि बजेगी।';

  @override
  String get newReminder => 'नया रिमाइंडर';

  @override
  String get editReminder => 'रिमाइंडर में बदलाव करें';

  @override
  String get addReminder => 'रिमाइंडर जोड़ें';

  @override
  String get createReminder => 'रिमाइंडर बनाएँ';

  @override
  String get deleteReminder => 'रिमाइंडर हटाएँ';

  @override
  String get deleteReminderHint =>
      'यह रिमाइंडर और इसकी सभी आने वाली सूचनाएँ हटा दी जाएँगी।';

  @override
  String get reminderText => 'रिमाइंडर का संदेश';

  @override
  String get reminderPlaceholder => 'जैसे, पौधों को पानी देना';

  @override
  String get reminderTimes => 'सूचनाओं का समय';

  @override
  String get reminderTimeHint =>
      'दिन में ज़्यादा से ज़्यादा तीन बार। हर सूचना अलग से गिनी जाती है।';

  @override
  String get addTime => 'समय जोड़ें';

  @override
  String get removeTime => 'समय हटाएँ';

  @override
  String get duplicateTime => 'यह समय पहले से चुना हुआ है';

  @override
  String get noReminderTimes =>
      'सभी सूचनाओं का समय बीत चुका है। समय या तारीख बदलें।';

  @override
  String get activeReminders => 'चालू';

  @override
  String get taskReminders => 'काम के रिमाइंडर';

  @override
  String get noReminders => 'अभी कोई रिमाइंडर नहीं है';

  @override
  String get noRemindersHint =>
      'वे दिन और समय चुनें जब आप सूचनाएँ पाना चाहते हैं।';

  @override
  String get pauseReminder => 'रोकें';

  @override
  String get resumeReminder => 'फिर से चालू करें';

  @override
  String get paused => 'रुका हुआ';

  @override
  String get active => 'चालू';

  @override
  String get ended => 'समाप्त';

  @override
  String get nextAlert => 'अगली सूचना';

  @override
  String get alertSound => 'ध्वनि';

  @override
  String get alertSounds => 'सूचनाओं की ध्वनियाँ';

  @override
  String get alerts => 'सूचनाएँ';

  @override
  String get alertOff => 'कोई सूचना नहीं';

  @override
  String get alertAtStart => 'शुरू होने पर';

  @override
  String get alertBefore => 'शुरू होने से पहले';

  @override
  String get alertDenied =>
      'सूचनाएँ बंद हैं। सिस्टम सेटिंग में इन्हें अनुमति दें।';

  @override
  String get alertFailed => 'सूचनाएँ अपडेट नहीं हो पाईं। फिर कोशिश करें।';

  @override
  String get enableAlerts => 'सूचनाएँ चालू करें';

  @override
  String get alertEnabled => 'सूचनाओं की अनुमति है';

  @override
  String get alertHorizon =>
      'Denoti आने वाली 60 सूचनाओं तक का शेड्यूल बनाता है। शेड्यूल अपडेट करने के लिए ऐप खोलें।';

  @override
  String get soundSystem => 'सिस्टम की ध्वनि';

  @override
  String get soundSilent => 'मौन';

  @override
  String get soundInherit => 'डिफ़ॉल्ट';

  @override
  String get soundDew => 'बूँद';

  @override
  String get soundOrbit => 'मधुर सुर';

  @override
  String get soundChime => 'घंटी';

  @override
  String get soundTide => 'ज्वार';

  @override
  String get soundAdd => 'ध्वनि इंपोर्ट करें';

  @override
  String get soundBuiltIn => 'ऐप की ध्वनियाँ';

  @override
  String get soundCustom => 'मेरी ध्वनियाँ';

  @override
  String get soundPreview => 'सुनें';

  @override
  String get soundRemove => 'ध्वनि हटाएँ';

  @override
  String get soundRemoveHint =>
      'इस ध्वनि का इस्तेमाल करने वाली सेटिंग फिर से डिफ़ॉल्ट हो जाएँगी।';

  @override
  String get soundInvalid => 'यह ध्वनि नहीं खुल पाई। दूसरी ऑडियो फ़ाइल चुनें।';

  @override
  String get soundLimit => '30 सेकंड से छोटी ऑडियो फ़ाइल चुनें।';

  @override
  String get soundGroups => 'सूचनाओं के प्रकार';

  @override
  String get soundAreaHint =>
      'पहलू की ध्वनि को समूह की ध्वनि पर प्राथमिकता मिलती है। आप हर रिमाइंडर के लिए अलग ध्वनि भी चुन सकते हैं।';

  @override
  String get soundImportHint =>
      'ऑडियो 30 सेकंड से छोटा होना चाहिए। फ़ाइल इसी डिवाइस पर सेव होती है।';

  @override
  String get reminderLabel => 'रिमाइंडर';

  @override
  String get planAdd => 'काम जोड़ें';

  @override
  String get planNew => 'नया काम';

  @override
  String get planCreate => 'काम बनाएँ';

  @override
  String get planNameHint => 'जैसे, नदी किनारे सैर';

  @override
  String get planEdit => 'काम में बदलाव करें';

  @override
  String get planRemove => 'काम हटाएँ';

  @override
  String get planRemoveConfirm => 'यह काम हटाएँ?';

  @override
  String get planOnlyThis => 'सिर्फ़ इस बार';

  @override
  String get planFollowing => 'इस बार और आगे हर बार';

  @override
  String get planOnce => 'एक बार';

  @override
  String get planDaily => 'रोज़';

  @override
  String get planWeekly => 'चुने हुए दिन';

  @override
  String get planWeekdays => 'कामकाजी दिन';

  @override
  String get planRepeat => 'दोहराएँ';

  @override
  String get planChooseDays => 'हफ़्ते का कम से कम एक दिन चुनें';

  @override
  String get planNoArea => 'कोई पहलू नहीं';

  @override
  String get planDate => 'तारीख';

  @override
  String get planTime => 'समय';

  @override
  String get planPending => 'तय किए गए';

  @override
  String get planCompleted => 'पूरे हुए';

  @override
  String get planEmpty => 'इस दिन के लिए कोई काम नहीं है';

  @override
  String get planNext => 'अगली बार';

  @override
  String get planPrevWeek => 'पिछला हफ़्ता';

  @override
  String get planNextWeek => 'अगला हफ़्ता';

  @override
  String get planError => 'बदलाव सेव नहीं हो पाए। फिर कोशिश करें।';

  @override
  String get planUndo => '‘अधूरा’ मार्क करें';

  @override
  String get planCheck => '‘पूरा हुआ’ मार्क करें';

  @override
  String get planAllDone => 'सभी काम पूरे हो गए';

  @override
  String get planOnceHint => 'पूरा होने के बाद यह काम दोहराया नहीं जाएगा।';

  @override
  String get planDailyHint => 'यह काम रोज़ दिखेगा।';

  @override
  String get planScope => 'क्या बदलना है?';

  @override
  String get planSeriesHint => 'पिछले दिनों में कोई बदलाव नहीं होगा।';

  @override
  String get repeatNone => 'दोहराएँ नहीं';

  @override
  String get repeatWeekends => 'सप्ताहांत पर';

  @override
  String get repeatWeekly => 'हर हफ़्ते';

  @override
  String get repeatMonthly => 'हर महीने';

  @override
  String get repeatYearly => 'हर साल';

  @override
  String get repeatCustom => 'अपना शेड्यूल';

  @override
  String get repeatCustomHint => 'अंतराल, हफ़्ते के दिन या महीने की तारीखें';

  @override
  String get repeatApply => 'लागू करें';

  @override
  String get repeatEnd => 'समाप्ति';

  @override
  String get repeatNever => 'कभी नहीं';

  @override
  String get repeatUnlimited => 'समाप्ति की तारीख नहीं';

  @override
  String get repeatUntil => 'किसी तारीख को';

  @override
  String get repeatCount => 'तय संख्या में दोहराने के बाद';

  @override
  String get repeatCountHint => 'हर बार की गिनती अलग होती है।';

  @override
  String get repeatInclusive => 'इस तारीख को भी शामिल करें';

  @override
  String get repeatEndTitle => 'कब तक दोहराना है?';

  @override
  String get repeatDays => 'दिन';

  @override
  String get repeatWeeks => 'हफ़्ते';

  @override
  String get repeatMonths => 'महीने';

  @override
  String get repeatYears => 'साल';

  @override
  String get repeatDayUnit => 'दिन';

  @override
  String get repeatWeekUnit => 'सप्ताह';

  @override
  String get repeatMonthUnit => 'महीने';

  @override
  String get repeatYearUnit => 'साल';

  @override
  String get repeatEvery => 'कितने अंतराल पर दोहराएँ';

  @override
  String get repeatOnDays => 'हफ़्ते के दिन';

  @override
  String get repeatByDate => 'तारीख के हिसाब से';

  @override
  String get repeatByWeekday => 'वार के हिसाब से';

  @override
  String get repeatOrdinal => 'महीने का हफ़्ता';

  @override
  String get repeatFirst => 'पहला';

  @override
  String get repeatSecond => 'दूसरा';

  @override
  String get repeatThird => 'तीसरा';

  @override
  String get repeatFourth => 'चौथा';

  @override
  String get repeatLast => 'आखिरी';

  @override
  String get repeatDayOfMonth => 'महीने का दिन';

  @override
  String get repeatSchedule => 'शेड्यूल';

  @override
  String get repeatNoDates =>
      'इस शेड्यूल से कोई तारीख मेल नहीं खाती। दोहराने का नियम या समाप्ति की तारीख बदलें।';

  @override
  String get repeatMonday => 'हफ़्ता सोमवार से शुरू होता है।';

  @override
  String get repeatUpcoming => 'आने वाली तारीखें';

  @override
  String get repeatShortMonth =>
      'अगर किसी महीने में चुनी गई तारीख नहीं है, तो काम उस महीने के आखिरी दिन होगा। आगे भी तारीखें मूल चयन के आधार पर तय होंगी।';

  @override
  String repeatEveryDays(String value) {
    return 'हर $value दिन में';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'हर $value हफ़्ते में';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'हर $value महीने में';
  }

  @override
  String repeatEveryYears(String value) {
    return 'हर $value साल में';
  }

  @override
  String repeatOnDate(String value) {
    return '$value तारीख को';
  }

  @override
  String repeatUpTo(String value) {
    return '$value तक, उस दिन सहित';
  }

  @override
  String repeatAfter(String value) {
    return '$value बार के बाद';
  }

  @override
  String get stats => 'आँकड़े';

  @override
  String get apps => 'ऐप';

  @override
  String get usageDevices => 'डिवाइस के अनुसार';

  @override
  String get usagePhone => 'फ़ोन';

  @override
  String get usageComputer => 'कंप्यूटर';

  @override
  String get usageSum => 'सभी डिवाइस का कुल समय';

  @override
  String get usageSumHint =>
      'एक साथ इस्तेमाल करने पर हर डिवाइस का समय अलग गिना जाता है। हर डिवाइस की सीमा अलग होती है।';

  @override
  String get usageShare => 'रोज़ का कुल समय शेयर करें';

  @override
  String get usageShareHint =>
      'केवल दिन का कुल समय और डिवाइस का प्रकार शेयर होता है। ऐप के नाम शेयर नहीं होते। शेयर करना बंद करने पर अगले सिंक में कुल समय हटा दिया जाएगा।';

  @override
  String get usageManual => 'दिन का कुल समय दर्ज करें';

  @override
  String get usageManualSource => 'खुद दर्ज किया गया';

  @override
  String get usageAppleHint =>
      'Apple स्क्रीन टाइम सिर्फ़ सिस्टम रिपोर्ट में दिखाता है। कंप्यूटर पर iPhone का समय देखने के लिए दिन का कुल समय खुद दर्ज करें।';

  @override
  String get usageWaiting =>
      'दोनों डिवाइस पर कुल समय शेयर करने का विकल्प चालू करें।';

  @override
  String get usageNoSource => 'इस डिवाइस ने इस अवधि का कोई डेटा नहीं भेजा।';

  @override
  String get usageUpdated => 'अपडेट किया गया';

  @override
  String get usageInvalid => '0 से 24 घंटे के बीच का समय दर्ज करें।';

  @override
  String get usageNotConnected =>
      'कुल समय शेयर करने के लिए दोनों डिवाइस पर Denoti सिंक चालू करें।';

  @override
  String get usageUpgrade =>
      'कुल समय शेयर करने की सुविधा सर्वर और दोनों डिवाइस पर उपलब्ध होनी चाहिए।';

  @override
  String get usagePartial => 'सिर्फ़ वे दिन गिने गए हैं जिनका डेटा उपलब्ध है।';

  @override
  String get usageClear => 'दिन का कुल समय हटाएँ';

  @override
  String get usageDeviceLocal => 'यह डिवाइस';

  @override
  String get usageAutomatic => 'अपने आप';

  @override
  String get usageOff => 'समय की ट्रैकिंग बंद है';

  @override
  String get appTimeTitle => 'ऐप पर बिताया समय';

  @override
  String get appTimeEmpty => 'इस अवधि का डेटा अभी नहीं है';

  @override
  String get appTimeUnavailable =>
      'इस संस्करण में समय का हिसाब अपने आप नहीं रखा जा सकता।';

  @override
  String get appTimePermission => 'समय का हिसाब रखने की अनुमति दें?';

  @override
  String get appTimeConsent =>
      'Denoti को स्क्रीन टाइम का ऐक्सेस दें। आप सिस्टम सेटिंग में यह अनुमति वापस ले सकते हैं।';

  @override
  String get appTimeAndroidConsent =>
      'Android की सेटिंग में Denoti को ऐप्लिकेशन के इस्तेमाल के आँकड़े देखने की अनुमति दें। हर ऐप का डेटा इसी डिवाइस पर रहता है। दिन का कुल समय सिर्फ़ आपकी अनुमति से शेयर होता है।';

  @override
  String get appTimeAndroidSettings => 'सेटिंग खोलें';

  @override
  String get appTimeAndroidAlerts =>
      'आप ऐप का इस्तेमाल जारी रख सकते हैं। Android की सूचनाएँ देर से मिल सकती हैं।';

  @override
  String get appTimeAndroidTask =>
      'रिपोर्ट में ऐप में बिताया गया पूरा समय शामिल होता है। काम का टाइमर अलग से चलता है।';

  @override
  String get appTimeAllow => 'ऐक्सेस दें';

  @override
  String get appTimeDenied =>
      'स्क्रीन टाइम का ऐक्सेस बंद है। सिस्टम सेटिंग देखें।';

  @override
  String get appTimeCheck => 'ऐक्सेस जाँचें';

  @override
  String get appTimeAppleGuide =>
      'सेटिंग्ज़ में स्क्रीन टाइम खोलें और ऐप व वेबसाइट की गतिविधि चालू करें। Denoti बंद होने पर भी सिस्टम समय रिकॉर्ड करता है।';

  @override
  String get appTimePrivacy =>
      'Denoti आपकी स्क्रीन पर दिखने वाली सामग्री नहीं पढ़ता।';

  @override
  String get appTimeTracking => 'समय का हिसाब';

  @override
  String get appTimeTrackingHint =>
      'यह सुविधा चालू करने पर Denoti जब तक चल रहा है, तब तक सक्रिय ऐप में बिताए गए समय का हिसाब रखता है। हर ऐप का डेटा इसी डिवाइस पर रहता है। दिन का कुल समय सिर्फ़ आपकी अनुमति से शेयर होता है।';

  @override
  String get appTimeDesktopHint =>
      'Denoti चलते समय सक्रिय ऐप में बिताए गए समय का हिसाब रखता है। हर ऐप का डेटा इसी डिवाइस पर रहता है। दिन का कुल समय सिर्फ़ आपकी अनुमति से शेयर होता है।';

  @override
  String get appTimeWayland =>
      'इस Wayland सत्र में Denoti यह पता नहीं लगा सकता कि कौन-सा ऐप सक्रिय है। आप किसी काम का टाइमर इस्तेमाल कर सकते हैं या X11 सत्र पर स्विच कर सकते हैं।';

  @override
  String get appTimeIdle =>
      '5 मिनट तक कोई गतिविधि न होने पर समय का हिसाब रखना अस्थायी रूप से रुक जाता है।';

  @override
  String get appTimeWaiting =>
      'कुछ सेकंड के लिए किसी दूसरे ऐप का इस्तेमाल करें, फिर यहाँ लौटें।';

  @override
  String get appTimeError =>
      'समय का हिसाब अपडेट नहीं हो सका। फिर से कोशिश करें।';

  @override
  String get appTimeManual =>
      'खुद समय का हिसाब रखने के लिए किसी काम का टाइमर शुरू करें।';

  @override
  String get appTimeTasks => 'कामों की सूची पर जाएँ';

  @override
  String get appTimeLink => 'डायरी से लिंक करें';

  @override
  String get appTimeByArea => 'पहलू के अनुसार';

  @override
  String get appTimeUnlinked => 'लिंक नहीं है';

  @override
  String get appTimeAutomatic =>
      'ऐप में बिताया गया पूरा समय चुने गए पहलू में गिना जाता है।';

  @override
  String get appTimeDuringTask =>
      'सिर्फ़ वही समय गिना जाता है जो आप चुने गए काम या उसके किसी उपकार्य का टाइमर चलते समय ऐप में बिताते हैं। इससे टाइमर में कोई बदलाव नहीं होता।';

  @override
  String get appTimeSelectApps => 'ऐप चुनें';

  @override
  String get appTimeFilterHint =>
      'श्रेणियाँ और वेबसाइटें छोड़कर अलग-अलग ऐप चुनें। रिपोर्ट में इन ऐप के इस्तेमाल का कुल समय टाइमर से अलग दिखता है।';

  @override
  String get appTimeNoTask => 'कोई काम नहीं';

  @override
  String get appTimeLinkError => 'लिंक बदला नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get appTimeAllApps => 'सभी ऐप';

  @override
  String get appRules => 'साझा नियम';

  @override
  String get appRuleName => 'नियम का नाम';

  @override
  String get appRuleCreate => 'साझा नियम बनाएँ';

  @override
  String get appRuleUse => 'नियम लागू करें';

  @override
  String get appRulesHint =>
      'सत्यापित डिवाइसों के बीच नियम का नाम, समय सीमा, रिमाइंडर और डायरी का लिंक सिंक होते हैं। हर डिवाइस पर अलग से ऐप चुनें। इस्तेमाल का समय और ब्लॉक करने की सेटिंग उसी डिवाइस पर रहती हैं।';

  @override
  String get appRuleStop => 'ऐप का लिंक हटाएँ';

  @override
  String get appRuleStopHint => 'मौजूदा सेटिंग इस डिवाइस पर बनी रहेंगी।';

  @override
  String get appRuleDelete => 'सभी डिवाइसों से यह नियम मिटाएँ?';

  @override
  String get appRulePending => 'बदलाव देखें';

  @override
  String get appRulesUpdate =>
      'नियम साझा करने के लिए दोनों डिवाइसों और सर्वर पर Denoti अपडेट करें।';

  @override
  String get appRulesOffline =>
      'नियम साझा करने के लिए डायरी का सिंक चालू करें।';

  @override
  String get appRulePrivate =>
      'यह लिंक दूसरे डिवाइसों के साथ साझा नहीं किया जा सकता।';

  @override
  String get appLimits => 'समय सीमाएँ';

  @override
  String get appLimit => 'समय सीमा';

  @override
  String get appLimitAdd => 'सीमा जोड़ें';

  @override
  String get appLimitRemove => 'सीमा हटाएँ';

  @override
  String get appLimitDaily => 'हर दिन';

  @override
  String get appLimitWeekly => 'हर हफ़्ते';

  @override
  String get appLimitMonthly => 'हर महीने';

  @override
  String get appLimitCustom => 'मनचाही अवधि';

  @override
  String get appLimitGoal => 'इस अवधि का लक्ष्य';

  @override
  String get appLimitLeft => 'बाकी समय';

  @override
  String get appLimitReached => 'सीमा पूरी हुई';

  @override
  String get appLimitOver => 'अतिरिक्त समय';

  @override
  String get appLimitUpcoming => 'अभी शुरू नहीं हुई';

  @override
  String get appLimitEnded => 'अवधि समाप्त';

  @override
  String get appLimitUsed => 'इस्तेमाल का समय';

  @override
  String get appLimitHint =>
      'सीमा दिखाती है कि चुनी गई अवधि में आपने ऐप कितनी देर इस्तेमाल किया है। ऐप उपलब्ध रहेगा।';

  @override
  String get appLimitSelect =>
      'श्रेणियाँ और वेबसाइटें छोड़कर सिर्फ़ एक ऐप चुनें।';

  @override
  String get appLimitError => 'सीमाएँ अपडेट नहीं हो सकीं। फिर से कोशिश करें।';

  @override
  String get appLimitMax => 'अधिकतम';

  @override
  String get appLimitAtEnd => 'सीमा पूरी होने पर';

  @override
  String get appLimitNotifyHint =>
      'समय खत्म होने पर हम आपको बताएँगे। आप पहले भी चेतावनी पा सकते हैं।';

  @override
  String appLimitWarning(int minutes) {
    return 'सीमा पूरी होने में $minutes मिनट बाकी हैं।';
  }

  @override
  String get appLimitRestrict => 'ऐक्सेस सीमित करें';

  @override
  String get appLimitRestricted => 'ऐक्सेस सीमित है';

  @override
  String appLimitRestore(String date) {
    return '$date को रात 12 बजे से ऐप फिर से इस्तेमाल कर सकेंगे।';
  }

  @override
  String get appLimitRestrictHint =>
      'समय खत्म होने पर स्क्रीन टाइम इस ऐप का ऐक्सेस रोक देगा।';

  @override
  String get appLimitAlertsOnly => 'सिर्फ़ सूचनाएँ';

  @override
  String get appLimitRestrictError =>
      'ऐक्सेस सीमित नहीं किया जा सका। स्क्रीन टाइम की अनुमति जाँचें और फिर से कोशिश करें।';

  @override
  String get appLimitGoalHint =>
      '7 दिनों से लंबी अवधि के लिए इस डिवाइस पर सिर्फ़ इस्तेमाल का समय दिखता है। न तो सूचनाएँ मिलती हैं और न ही ऐप ब्लॉक होता है।';

  @override
  String get appLimitMonitorError =>
      'इस सीमा के लिए सूचनाएँ चालू नहीं हो सकीं। कोई दूसरी सीमा बंद करके या अवधि बदलकर देखें।';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get settingsJournal => 'मेरी डायरी';

  @override
  String get settingsData => 'मेरा डेटा';

  @override
  String get settingsOffline => 'बिना इंटरनेट के चलता है';

  @override
  String get settingsOn => 'चालू';

  @override
  String get settingsOff => 'बंद';

  @override
  String get settingsVisibleAreas => 'डायरी में';

  @override
  String get settingsCustomSounds => 'बदली गई ध्वनियाँ';

  @override
  String get settingsSystemSounds => 'सिस्टम की ध्वनियाँ';

  @override
  String get settingsSync => 'सिंक';

  @override
  String get settingsSoon => 'जल्द ही';

  @override
  String get settingsFree => 'मुफ़्त';

  @override
  String get settingsNow => 'अभी';

  @override
  String get settingsPrice => '5 अमेरिकी डॉलर प्रति माह';

  @override
  String get settingsPhone => 'आपके फ़ोन पर';

  @override
  String get settingsMac => 'आपके Mac पर';

  @override
  String get settingsSyncInfo =>
      'Denoti खोलने पर बदलाव अपने आप मिल जाते हैं, भले ही दूसरा डिवाइस ऑफ़लाइन हो।';

  @override
  String get protectTitle => 'ऐप की सुरक्षा';

  @override
  String get protectEnabled => 'डायरी सुरक्षित है';

  @override
  String get protectDisabled => 'बिना पासवर्ड के खोलें';

  @override
  String get protectIntro =>
      'पासवर्ड बनाएँ ताकि इस डिवाइस पर सिर्फ़ आप ही डायरी खोल सकें।';

  @override
  String get protectLocal => 'यह पासवर्ड सिर्फ़ इस डिवाइस पर लागू होता है।';

  @override
  String get protectUnlocking => 'लॉक खोलें';

  @override
  String get protectAppPassword => 'ऐप का पासवर्ड';

  @override
  String get protectPassword => 'पासवर्ड';

  @override
  String get protectCreate => 'पासवर्ड बनाएँ';

  @override
  String get protectChange => 'पासवर्ड बदलें';

  @override
  String get protectDisable => 'सुरक्षा बंद करें';

  @override
  String get protectDisableHint =>
      'सुरक्षा बंद करने पर डायरी बिना पासवर्ड के खुलेगी।';

  @override
  String get protectBioHint => 'पासवर्ड डालने के बजाय इस्तेमाल करें';

  @override
  String get protectBioUnavailable =>
      'बायोमेट्रिक सुविधा उपलब्ध नहीं है। पासवर्ड इस्तेमाल करें।';

  @override
  String get protectBioReason =>
      'Denoti की डायरी खोलने के लिए अपनी पहचान की पुष्टि करें।';

  @override
  String get protectConfirm => 'पहचान की पुष्टि करें';

  @override
  String get protectAuto => 'अपने आप लॉक करें';

  @override
  String get protectWhen => 'ऐप से बाहर निकलने के कितनी देर बाद लॉक करें?';

  @override
  String get protectNow => 'तुरंत';

  @override
  String get protectOne => '1 मिनट बाद';

  @override
  String get protectFive => '5 मिनट बाद';

  @override
  String get protectLock => 'अभी लॉक करें';

  @override
  String get protectNew => 'नया पासवर्ड';

  @override
  String get protectHeading => 'डायरी का पासवर्ड';

  @override
  String get protectCurrent => 'मौजूदा पासवर्ड';

  @override
  String get protectRepeat => 'पासवर्ड दोबारा डालें';

  @override
  String get protectMinimum => 'कम से कम 8 अक्षर';

  @override
  String get protectMatches => 'दोनों पासवर्ड एक जैसे हैं';

  @override
  String get protectMismatch => 'दोनों पासवर्ड अलग हैं';

  @override
  String get protectSave => 'पासवर्ड सेव करें';

  @override
  String get protectSaved => 'पासवर्ड सेव हो गया';

  @override
  String get protectChanged => 'पासवर्ड बदल गया';

  @override
  String get protectNext => 'अगली बार साइन इन करते समय नया पासवर्ड डालें।';

  @override
  String get protectCheck => 'लॉक की जाँच करें';

  @override
  String get protectCheckHint =>
      'साइन इन स्क्रीन देखने के लिए डायरी अभी लॉक करें।';

  @override
  String get protectLocked => 'डायरी लॉक है';

  @override
  String get protectEnter => 'ऐप का पासवर्ड डालें।';

  @override
  String get protectOpen => 'डायरी खोलें';

  @override
  String get protectInvalid => 'पासवर्ड गलत है। फिर से कोशिश करें।';

  @override
  String get protectWait =>
      'बहुत बार कोशिश की गई। कुछ मिनट इंतज़ार करें या ऐक्सेस वापस पाएँ।';

  @override
  String get protectForgot => 'पासवर्ड भूल गए?';

  @override
  String get protectRecover => 'ऐक्सेस वापस पाएँ';

  @override
  String get protectRecoveryHint =>
      'सिस्टम से अपनी पहचान की पुष्टि करके पासवर्ड रीसेट कर सकते हैं। डिवाइस का पासकोड या पासवर्ड जानने वाला कोई भी व्यक्ति ऐसा कर सकता है।';

  @override
  String get protectRecoveryReason =>
      'Denoti का पासवर्ड रीसेट करने के लिए अपनी पहचान की पुष्टि करें।';

  @override
  String get protectRecoveryFailed =>
      'पहचान की पुष्टि नहीं हो सकी। डिवाइस की सुरक्षा सेटिंग जाँचें।';

  @override
  String get protectError => 'सुरक्षा की जाँच नहीं हो सकी। फिर से कोशिश करें।';

  @override
  String get protectShow => 'पासवर्ड दिखाएँ';

  @override
  String get protectHide => 'पासवर्ड छिपाएँ';

  @override
  String get protectBiometrics => 'बायोमेट्रिक्स';

  @override
  String protectBiometricLogin(String method) {
    return '$method से साइन इन करें';
  }

  @override
  String protectEnterBio(String method) {
    return 'ऐप का पासवर्ड डालें या $method इस्तेमाल करें।';
  }

  @override
  String protectNextBio(String method) {
    return 'अगली बार साइन इन करते समय नया पासवर्ड डालें या $method इस्तेमाल करें।';
  }

  @override
  String get myDay => 'मेरा दिन';

  @override
  String get today => 'आज';

  @override
  String get yesterday => 'कल';

  @override
  String get moodTitle => 'आपका दिन कैसा रहा?';

  @override
  String get mood1 => 'बहुत बुरा';

  @override
  String get mood2 => 'बुरा';

  @override
  String get mood3 => 'ठीक-ठाक';

  @override
  String get mood4 => 'अच्छा';

  @override
  String get mood5 => 'शानदार';

  @override
  String get note => 'मेरा नोट';

  @override
  String get noteHint => 'आज की कौन-सी बात याद रह गई?';

  @override
  String get save => 'सेव करें';

  @override
  String get saveError => 'सेव नहीं हो पाया। फिर कोशिश करें।';

  @override
  String get readError =>
      'आपकी प्रविष्टियाँ पढ़ी नहीं जा सकीं। वे अब भी इसी डिवाइस पर हैं।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get themeTitle => 'ऐप की थीम';

  @override
  String get themeLocalOnly => 'थीम सिर्फ़ इस डिवाइस पर';

  @override
  String get themeLocalHint => 'खाते की सबसे नई थीम वापस लाने के लिए बंद करें।';

  @override
  String get themeSharedHint =>
      'अभी सभी डिवाइस पर एक ही थीम है। मौजूदा थीम यहाँ रखने के लिए चालू करें।';

  @override
  String get themeOrbit => 'कक्षा';

  @override
  String get themePorcelain => 'चीनी मिट्टी';

  @override
  String get themeShchedryk => 'श्चेद्रिक';

  @override
  String get themeAfterglow => 'सांझ की आभा';

  @override
  String get themeMatcha => 'माचा';

  @override
  String get themeStandard => 'सामान्य';

  @override
  String get themeHoliday => 'त्योहार';

  @override
  String themeBase(String name) {
    return 'मुख्य थीम · $name';
  }

  @override
  String themeActive(String name) {
    return 'अभी · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date को “$name” थीम वापस आएगी';
  }

  @override
  String themeUntil(String date) {
    return '$date के अंत तक';
  }

  @override
  String get holidayEnabled => 'त्योहारों पर थीम बदलें';

  @override
  String get holidayHint => 'त्योहार से 7 दिन पहले से 7 दिन बाद तक';

  @override
  String get holidayCalendar => 'त्योहारों का कैलेंडर';

  @override
  String get holidayAutomatic => 'अपने आप';

  @override
  String get holidayInternational => 'अंतरराष्ट्रीय त्योहार';

  @override
  String holidayDeviceRegion(String name) {
    return 'डिवाइस का क्षेत्र · $name';
  }

  @override
  String get holidayLanguageHint => 'ऐप की भाषा नहीं बदलेगी';

  @override
  String get holidayRegionSearch => 'देश या क्षेत्र';

  @override
  String get holidayRegions => 'देश और क्षेत्र';

  @override
  String get holidayNow => 'अभी';

  @override
  String get holidayUpNext => 'अगली थीम';

  @override
  String holidayFrom(String date, String name) {
    return '$date से — $name';
  }

  @override
  String get holidayPreview => 'प्रीव्यू';

  @override
  String get holidayPreviewAction => 'थीम का प्रीव्यू देखें';

  @override
  String get holidayPreviewTitle => 'थीम का प्रीव्यू';

  @override
  String get holidayBrowse => 'सभी त्योहार';

  @override
  String get holidayCatalog => 'त्योहारों की थीम';

  @override
  String get holidayPreviewHint => 'प्रीव्यू से मुख्य थीम नहीं बदलेगी';

  @override
  String get holidaySearch => 'त्योहार का नाम';

  @override
  String get holidayEndPreview => 'प्रीव्यू बंद करें';

  @override
  String get holidayDisable => 'त्योहारों की थीम बंद करें';

  @override
  String get holidayEmpty => 'अभी त्योहारों की कोई थीम नहीं है';

  @override
  String get holidayEmptyHint =>
      'पहली थीम उपलब्ध होने पर आप यहाँ से थीम अपने आप बदलने का विकल्प चालू कर सकेंगे।';

  @override
  String get holidayBackToStandard => 'सामान्य थीम पर वापस जाएँ';

  @override
  String get holidayNoResults => 'कोई नतीजा नहीं मिला';

  @override
  String get holidayNoUpcoming => 'अभी कोई बदलाव तय नहीं है';

  @override
  String get holidayLocalHint => 'थीम और कैलेंडर इस डिवाइस पर सेव हैं';

  @override
  String get holidaySharedHint =>
      'थीम और छुट्टियों का कैलेंडर संगत डिवाइसों के बीच सिंक होते हैं';

  @override
  String get holidayNewYear => 'नव वर्ष';

  @override
  String get holidayChristmas => 'क्रिसमस';

  @override
  String get holidayEaster => 'ईस्टर';

  @override
  String get holidayValentinesDay => 'वैलेंटाइन डे';

  @override
  String get holidayHalloween => 'हैलोवीन';

  @override
  String get holidayLabourDay => 'मज़दूर दिवस';

  @override
  String get holidayPolandConstitution => 'पोलैंड का संविधान दिवस';

  @override
  String get holidayVyshyvanka => 'यूक्रेनी कढ़ाईदार कमीज़ दिवस';

  @override
  String get holidayUkraineConstitution => 'यूक्रेन का संविधान दिवस';

  @override
  String get holidayUkraineIndependence => 'यूक्रेन का स्वतंत्रता दिवस';

  @override
  String get holidaySaintNicholas => 'संत निकोलस दिवस';

  @override
  String get holidaySpringFestival => 'वसंत उत्सव';

  @override
  String get holidaySeollal => 'सोल्लाल';

  @override
  String get holidayTet => 'टेट';

  @override
  String get holidaySongkran => 'सोंगक्रान';

  @override
  String get holidayEidAlFitr => 'ईद-उल-फ़ित्र';

  @override
  String get holidayEidAlAdha => 'ईद-उल-अज़हा';

  @override
  String get holidayDiwali => 'दिवाली';

  @override
  String get holidayHoli => 'होली';

  @override
  String get holidayThanksgiving => 'थैंक्सगिविंग';

  @override
  String get holidayCanadaDay => 'कनाडा दिवस';

  @override
  String get holidayUsIndependence => 'अमेरिका का स्वतंत्रता दिवस';

  @override
  String get holidayQuebecNationalDay => 'क्यूबेक का राष्ट्रीय दिवस';

  @override
  String get holidayBastilleDay => 'फ़्रांस का राष्ट्रीय दिवस';

  @override
  String get holidayKingsDay => 'राजा दिवस';

  @override
  String get holidayBelgiumNationalDay => 'बेल्जियम का राष्ट्रीय दिवस';

  @override
  String get holidayGermanUnity => 'जर्मन एकता दिवस';

  @override
  String get holidayPolandIndependence => 'पोलैंड का स्वतंत्रता दिवस';

  @override
  String get holidayItalyRepublic => 'इटली का गणतंत्र दिवस';

  @override
  String get holidayFerragosto => 'फ़ेरागोस्तो';

  @override
  String get holidayThreeKings => 'तीन राजाओं का पर्व';

  @override
  String get holidaySpainNationalDay => 'स्पेन का राष्ट्रीय दिवस';

  @override
  String get holidayPortugalFreedom => 'आज़ादी का दिन';

  @override
  String get holidayPortugalDay => 'पुर्तगाल दिवस';

  @override
  String get holidayBrazilCarnival => 'ब्राज़ील का कार्निवल';

  @override
  String get holidayBrazilIndependence => 'ब्राज़ील का स्वतंत्रता दिवस';

  @override
  String get holidayMexicoIndependence => 'मेक्सिको का स्वतंत्रता दिवस';

  @override
  String get holidayDayOfTheDead => 'मृतकों का दिवस';

  @override
  String get holidayLanternFestival => 'लालटेन महोत्सव';

  @override
  String get holidayDragonBoat => 'ड्रैगन बोट महोत्सव';

  @override
  String get holidayMidAutumn => 'मध्य शरद उत्सव';

  @override
  String get holidayChuseok => 'चुसॉक';

  @override
  String get holidayGreeneryDay => 'हरियाली दिवस';

  @override
  String get holidayChildrensDay => 'बाल दिवस';

  @override
  String get holidayMarineDay => 'समुद्र दिवस';

  @override
  String get holidayMountainDay => 'पर्वत दिवस';

  @override
  String get holidayHangulDay => 'हंगुल दिवस';

  @override
  String get holidayTetTrungThu => 'वियतनामी मध्य शरद उत्सव';

  @override
  String get holidayVietnamIndependence => 'वियतनाम का स्वतंत्रता दिवस';

  @override
  String get holidayLoyKrathong => 'लॉय क्राथोंग';

  @override
  String get holidayIndiaRepublic => 'भारत का गणतंत्र दिवस';

  @override
  String get holidayIndiaIndependence => 'भारत का स्वतंत्रता दिवस';

  @override
  String get holidayDurgaPuja => 'दुर्गा पूजा';

  @override
  String get holidayBengaliNewYear => 'बंगाली नववर्ष';

  @override
  String get holidayNyepi => 'न्येपी';

  @override
  String get holidayWaisak => 'बुद्ध पूर्णिमा';

  @override
  String get holidayIndonesiaIndependence => 'इंडोनेशिया का स्वतंत्रता दिवस';

  @override
  String get holidayBangladeshIndependence => 'बांग्लादेश का स्वतंत्रता दिवस';

  @override
  String get holidayUaeUnion => 'यूएई का संघ दिवस';

  @override
  String get holidayShamElNessim => 'शाम अल-नसीम';

  @override
  String get holidayTurkeyChildren => 'राष्ट्रीय संप्रभुता और बाल दिवस';

  @override
  String get holidayTurkeyRepublic => 'तुर्की का गणतंत्र दिवस';

  @override
  String get holidaySaintDavid => 'संत डेविड दिवस';

  @override
  String get holidaySaintGeorge => 'संत जॉर्ज दिवस';

  @override
  String get holidayWomensDay => 'अंतरराष्ट्रीय महिला दिवस';

  @override
  String get holidaySaintPatrick => 'संत पैट्रिक दिवस';

  @override
  String get holidayAprilFools => 'अप्रैल फूल दिवस';

  @override
  String get holidayInternationalCatDay => 'अंतरराष्ट्रीय बिल्ली दिवस';

  @override
  String get holidayInternationalDogDay => 'अंतरराष्ट्रीय श्वान दिवस';

  @override
  String get holidayWorldTourismDay => 'विश्व पर्यटन दिवस';

  @override
  String get holidayInternationalCoffeeDay => 'अंतरराष्ट्रीय कॉफी दिवस';

  @override
  String get holidayInternationalMusicDay => 'अंतरराष्ट्रीय संगीत दिवस';

  @override
  String get holidayWorldSmileDay => 'विश्व मुस्कान दिवस';

  @override
  String get holidayWorldAnimalDay => 'विश्व पशु दिवस';

  @override
  String get holidayWorldKindnessDay => 'विश्व दयालुता दिवस';

  @override
  String get holidayInternationalMensDay => 'अंतरराष्ट्रीय पुरुष दिवस';

  @override
  String get holidayInternationalHappinessDay => 'अंतरराष्ट्रीय खुशी दिवस';

  @override
  String get holidayWorldHealthDay => 'विश्व स्वास्थ्य दिवस';

  @override
  String get holidayEarthDay => 'पृथ्वी दिवस';

  @override
  String get holidayWorldBookDay => 'विश्व पुस्तक दिवस';

  @override
  String get holidayMothersDay => 'मातृ दिवस';

  @override
  String get holidayInternationalFamilyDay => 'अंतरराष्ट्रीय परिवार दिवस';

  @override
  String get holidayWorldOceansDay => 'विश्व महासागर दिवस';

  @override
  String get holidayFathersDay => 'पितृ दिवस';

  @override
  String get holidayInternationalYogaDay => 'अंतरराष्ट्रीय योग दिवस';

  @override
  String get holidayInternationalFriendshipDay => 'अंतरराष्ट्रीय मित्रता दिवस';

  @override
  String get holidayInternationalPeaceDay => 'अंतरराष्ट्रीय शांति दिवस';

  @override
  String get holidayWorldMentalHealthDay => 'विश्व मानसिक स्वास्थ्य दिवस';

  @override
  String get holidayWorldChildrensDay => 'विश्व बाल दिवस';

  @override
  String get holidayWorldMeditationDay => 'विश्व ध्यान दिवस';

  @override
  String get holidayUkraineUnity => 'यूक्रेन का एकता दिवस';

  @override
  String get holidayUkraineTrinity => 'पिन्तेकुस्त';

  @override
  String get holidayIvanKupala => 'इवान कुपाला';

  @override
  String get holidayUkraineStatehood => 'यूक्रेनी राज्यत्व दिवस';

  @override
  String get holidayUkraineFlag => 'यूक्रेन का राष्ट्रीय ध्वज दिवस';

  @override
  String get holidayUkraineDefenders => 'यूक्रेन के रक्षकों का दिवस';

  @override
  String get holidayUkraineArmedForces => 'यूक्रेन का सशस्त्र बल दिवस';

  @override
  String get holidayBirthday => 'जन्मदिन';

  @override
  String get holidayBirthdaySet => 'तारीख चुनें';

  @override
  String get holidayBirthdayHint =>
      'सिर्फ़ दिन और महीना सेव होते हैं। इस डिवाइस पर थीम सिर्फ़ आपके जन्मदिन पर दिखेगी।';

  @override
  String get holidayBirthdayRemove => 'तारीख हटाएँ';

  @override
  String get language => 'भाषा';

  @override
  String get systemLanguage => 'सिस्टम की भाषा';

  @override
  String get languageSyncHint =>
      'भाषा आपके खाते में सिंक होती है। “सिस्टम की भाषा” चुनने पर हर डिवाइस अपनी भाषा इस्तेमाल करता है।';

  @override
  String get searchLanguage => 'भाषा खोजें';

  @override
  String get noResults => 'कोई भाषा नहीं मिली';

  @override
  String get preferences => 'प्राथमिकताएँ';

  @override
  String get localOnly => 'सिर्फ़ इस डिवाइस पर';

  @override
  String get monthEmpty => 'इस महीने कोई प्रविष्टि नहीं है';

  @override
  String get weekEmpty => 'आँकड़े देखने के लिए अपनी पहली प्रविष्टि जोड़ें।';

  @override
  String get entries => 'प्रविष्टियाँ';

  @override
  String get lastWeek => 'पिछले 7 दिन';

  @override
  String get averageMood => 'औसत मूड';

  @override
  String get mood => 'मूड';

  @override
  String get notes => 'नोट्स';

  @override
  String get noEntry => 'इस दिन की कोई प्रविष्टि नहीं है';

  @override
  String get editDay => '‘दिन’ टैब में खोलें';

  @override
  String get statsAllTime => 'सभी समय';

  @override
  String get statsCustomDates => 'अपनी तारीखें';

  @override
  String get statsEmptyRange => 'इन तारीखों के लिए डेटा नहीं है';

  @override
  String get statsCompare => 'पिछली अवधि से तुलना करें';

  @override
  String get statsReset => 'रीसेट';

  @override
  String get statsAreas => 'क्षेत्र';

  @override
  String get statsMyAi => 'मेरा AI';

  @override
  String get statsCards => 'मापदंड बदलें';

  @override
  String get statsByArea => 'क्षेत्र के अनुसार मापदंड';

  @override
  String get statsCompletedDaily => 'हर दिन पूरे हुए';

  @override
  String get statsRemaining => 'शेष';

  @override
  String get statsMultiHint => 'एक क्षेत्र के लिए नाम पर टैप करें या कई चुनें।';

  @override
  String get statsSeparate => 'फ़ोकस और टाइमर का समय अलग गिना जाता है।';

  @override
  String get statsLow => 'न्यूनतम';

  @override
  String get statsHigh => 'अधिकतम';

  @override
  String get statsDaily => 'दिन के अनुसार';

  @override
  String get statsSavedTimers => 'सहेजे गए टाइमर का समय';

  @override
  String get statsTimerHint =>
      'काम पूरा करने पर उसके टाइमर रुक जाते हैं और दर्ज किया गया समय सुरक्षित रहता है।';

  @override
  String get statsShortGoals => 'लक्ष्य';

  @override
  String get statsShortFocus => 'फ़ोकस';

  @override
  String get statsShortMeetings => 'मीटिंग';

  @override
  String get statsAiIntro =>
      'अवधि, क्षेत्र और मापदंड चुनें। रिपोर्ट का पूर्वावलोकन देखें, फिर इसे निर्देशों के साथ कॉपी करके अपनी AI चैट में पेस्ट करें।';

  @override
  String get statsAiPrompt =>
      'यह मेरी Denoti डायरी की रिपोर्ट है। हिंदी में जवाब दें और सिर्फ़ यहाँ दिए गए डेटा का इस्तेमाल करें। अगर मैंने कोई सवाल पूछा है, तो पहले उसका जवाब दें। पैटर्न बताएँ, जहाँ संभव हो अवधियों की तुलना करें और आगे के लिए दो व्यावहारिक कदम सुझाएँ। बताएँ कि कहाँ डेटा की कमी है और जिन मानों की जानकारी नहीं है उन्हें शून्य न मानें।';

  @override
  String get statsAiNoteCount => 'नोट्स की संख्या';

  @override
  String get statsAiDaysWithData => 'सिर्फ़ वे दिन जिनका डेटा है';

  @override
  String get statsAiWeeklyGoals => 'साप्ताहिक लक्ष्य';

  @override
  String get statsAiSummary => 'सारांश';

  @override
  String get statsAiMetrics => 'रिपोर्ट में शामिल करें';

  @override
  String get statsAiQuestion => 'एआई के लिए सवाल';

  @override
  String get statsAiTemplates => 'सवालों के नमूने';

  @override
  String get statsAiPatterns => 'पैटर्न खोजो';

  @override
  String get statsAiCompare => 'अवधियों की तुलना करो';

  @override
  String get statsAiPlan => 'एक योजना सुझाओ';

  @override
  String get statsAiNoQuestion => 'बिना सवाल के';

  @override
  String get statsAiExcluded => 'रिपोर्ट में शामिल नहीं हैं';

  @override
  String get statsAiPrivate =>
      'डायरी की एंट्री और नोट्स का टेक्स्ट, अटैचमेंट, काम और कस्टम क्षेत्रों के नाम, निजी ट्रैकर, Apple Health का डेटा, स्क्रीन टाइम और कैलेंडर इवेंट। ‘रिश्ते’ से सिर्फ़ दिल के निशान से दी गई रेटिंग शामिल होती हैं।';

  @override
  String get statsAiOpen => 'रिपोर्ट का पूर्वावलोकन';

  @override
  String get statsAiPreview => 'पूर्वावलोकन';

  @override
  String get statsAiMissing => '—  इस दिन का कोई मान नहीं है';

  @override
  String get statsAiSelect => 'कम से कम एक मापदंड चुनें';

  @override
  String get statsAiNoData => 'रिपोर्ट के लिए कोई डेटा नहीं है';

  @override
  String get statsAiCopied => 'रिपोर्ट कॉपी हो गई';

  @override
  String get statsAiFailed =>
      'रिपोर्ट शेयर नहीं हो सकी। कोई दूसरा तरीका आज़माएँ।';

  @override
  String get statsOverview => 'सारांश';

  @override
  String get calendarAll => 'सभी पहलू';

  @override
  String get calendarDots => 'बिंदु';

  @override
  String get calendarScores => 'अंक';

  @override
  String get calendarFaces => 'चेहरे';

  @override
  String get calendarFilter => 'पहलू';

  @override
  String get calendarFilterHint => 'तारीखों के नीचे क्या दिखाएँ?';

  @override
  String get calendarMood => 'दिन का मूड';

  @override
  String get calendarUnrated => 'बिना रेटिंग';

  @override
  String get calendarAreaEmpty => 'इस दिन इस पहलू के लिए कोई प्रविष्टि नहीं है';

  @override
  String get calendarDotsHint => 'बिंदु का मतलब है कि उस दिन की प्रविष्टि है।';

  @override
  String get calendarHeartHint => 'दिल का निशान दिन की रेटिंग दिखाता है।';

  @override
  String get calendarAreaScore => 'पहलू की रेटिंग';

  @override
  String get calendarDayDetails => 'दिन की प्रविष्टि';

  @override
  String get previousMonth => 'पिछला महीना';

  @override
  String get nextMonth => 'अगला महीना';

  @override
  String get dataInfo => 'आपकी डायरी';

  @override
  String get recentEntries => 'हाल की प्रविष्टियाँ';

  @override
  String get back => 'वापस';

  @override
  String get noMood => 'मूड दर्ज नहीं किया गया';

  @override
  String get editLanguage => 'भाषा बदलें';

  @override
  String get migrationWarning =>
      'कुछ पुरानी प्रविष्टियाँ इंपोर्ट नहीं हो सकीं। उनकी मूल प्रतियाँ अब भी इस डिवाइस पर हैं।';

  @override
  String get done => 'हो गया';

  @override
  String get areas => 'जीवन के पहलू';

  @override
  String get manageAreas => 'पहलू मैनेज करें';

  @override
  String get manage => 'मैनेज करें';

  @override
  String get addArea => 'पहलू जोड़ें';

  @override
  String get editArea => 'पहलू में बदलाव करें';

  @override
  String get areaName => 'नाम';

  @override
  String get areaExample => 'जैसे, पढ़ना';

  @override
  String get areaScale => 'रेटिंग का पैमाना';

  @override
  String get faces => 'चेहरे';

  @override
  String get points => '1 से 5 अंक';

  @override
  String get hearts => 'दिल';

  @override
  String get heartLow => 'मुश्किल';

  @override
  String get heartHigh => 'साथ में';

  @override
  String get scaleHint =>
      'नई रेटिंग के लिए इस पैमाने का इस्तेमाल होगा। पुरानी रेटिंग का पैमाना नहीं बदलेगा।';

  @override
  String get metricName => 'संख्या के लिए अतिरिक्त फ़ील्ड';

  @override
  String get metricExample => 'जैसे, पन्नों की संख्या';

  @override
  String get unit => 'इकाई';

  @override
  String get showInJournal => 'डायरी में दिखाएँ';

  @override
  String get saveArea => 'पहलू सेव करें';

  @override
  String get emptyName => 'नाम लिखें';

  @override
  String get duplicateName => 'इस नाम का पहलू पहले से मौजूद है';

  @override
  String get hidden => 'छिपा हुआ';

  @override
  String get moveUp => 'ऊपर ले जाएँ';

  @override
  String get moveDown => 'नीचे ले जाएँ';

  @override
  String get work => 'काम';

  @override
  String get sport => 'व्यायाम';

  @override
  String get love => 'रिश्ते';

  @override
  String get sleep => 'नींद';

  @override
  String get duration => 'अवधि';

  @override
  String get minutes => 'मिनट';

  @override
  String get hours => 'घंटे';

  @override
  String get walk => 'सैर';

  @override
  String get draft => 'ड्राफ़्ट';

  @override
  String get savedState => 'सेव हो गया';

  @override
  String get dayEdit => 'संपादित करें';

  @override
  String get dayDiscard => 'बदलाव हटाएँ';

  @override
  String get dayDiscardTitle => 'ड्राफ़्ट हटाएँ?';

  @override
  String get dayDiscardHint =>
      'इस दिन के जो बदलाव सेव नहीं हुए हैं वे हट जाएँगे। सेव की गई प्रविष्टि बनी रहेगी।';

  @override
  String get dayDelete => 'प्रविष्टि मिटाएँ';

  @override
  String dayDeleteTitle(String date) {
    return '$date की प्रविष्टि मिटाएँ?';
  }

  @override
  String get dayDeleteHint =>
      'इस दिन का मूड, डायरी का टेक्स्ट, अलग-अलग पहलुओं की रेटिंग और टिप्पणियाँ और ड्राफ़्ट मिट जाएँगे। जुड़े हुए नोट्स और ट्रैकर का इतिहास बने रहेंगे। इस कार्रवाई को वापस नहीं लिया जा सकता।';

  @override
  String get dayDeleted => 'प्रविष्टि मिटा दी गई';

  @override
  String get dayDraftError => 'डिवाइस पर ड्राफ़्ट सेव नहीं हो सका।';

  @override
  String get dayInvalidFields =>
      'जीवन के अलग-अलग पहलुओं के फ़ील्ड में दर्ज मान जाँचें';

  @override
  String get dayDeleteError =>
      'प्रविष्टि मिटाई नहीं जा सकी। फिर से कोशिश करें।';

  @override
  String get dayActions => 'प्रविष्टि के विकल्प';

  @override
  String get dayReadOnly => 'सिर्फ़ देखने के लिए';

  @override
  String get dayOlderDrafts => 'पुराने ड्राफ़्ट';

  @override
  String get dayReadOnlyHint =>
      'सिर्फ़ आज और पिछले पाँच दिनों की प्रविष्टियाँ संपादित की जा सकती हैं।';

  @override
  String get dayGoalAdd => 'लक्ष्य जोड़ें';

  @override
  String get dayGoalHint => 'जैसे, हफ़्ते में तीन बार टहलना।';

  @override
  String get dayGoalWalk => 'ज़्यादा टहलना';

  @override
  String get dayGoalWork => 'काम के बारे में नोट';

  @override
  String get dayGoalFrequency => 'हफ़्ते में कितने दिन';

  @override
  String get dayGoalMinutes => 'हर बार टहलने का न्यूनतम समय';

  @override
  String get dayGoalSave => 'लक्ष्य सेव करें';

  @override
  String get dayGoalEdit => 'लक्ष्य संपादित करें';

  @override
  String get dayGoalRemove => 'लक्ष्य मिटाएँ';

  @override
  String get dayGoalRule =>
      'सिर्फ़ इस हफ़्ते की सेव की गई प्रविष्टियाँ गिनी जाती हैं।';

  @override
  String get dayGoalError => 'लक्ष्य अपडेट नहीं हो सका। फिर से कोशिश करें।';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => 'हफ़्ते का लक्ष्य';

  @override
  String get areaNote => 'नोट';

  @override
  String get invalidNumber => 'पूर्णांक दर्ज करें';

  @override
  String get manageHint =>
      'बदलाव करने के लिए किसी पहलू पर टैप करें। क्रम बदलने के लिए हैंडल खींचें।';

  @override
  String get removeArea => 'पहलू हटाएँ';

  @override
  String get removeAreaHint =>
      'पिछली एंट्रियाँ सुरक्षित रहेंगी। “पहलू जोड़ें” से इस पहलू को वापस ला सकते हैं।';

  @override
  String get removeCycleHint => 'मासिक चक्र के रिमाइंडर भी बंद हो जाएँगे।';

  @override
  String get removeLoveHint => 'इमोजी काउंटर बंद हो जाएगा।';

  @override
  String get dragArea => 'क्रम बदलने के लिए खींचें';

  @override
  String get areaTemplates => 'पहले से तय पहलू';

  @override
  String get restoreArea => 'पहलू वापस लाएँ';

  @override
  String get customArea => 'अपना पहलू';

  @override
  String get removedAreas => 'हटाए गए पहलू';

  @override
  String get activeArea => 'पहले ही जोड़ा गया';

  @override
  String get enableArea => 'डायरी में जोड़ें';

  @override
  String get privateTrackers => 'ट्रैकर';

  @override
  String get privacyHint =>
      'सिंक चालू होने पर काउंटर की सेटिंग और हर दिन की गिनती आपके सत्यापित डिवाइसों के बीच सिंक होती हैं। मासिक चक्र का डेटा इसी डिवाइस पर रहता है।';

  @override
  String get emojiCounter => 'काउंटर';

  @override
  String get counterHint =>
      'यह ‘रिश्ते’ में दिखता है। ऐसा चिह्न चुनें जिसका मतलब सिर्फ़ आप जानते हों।';

  @override
  String get counterStats => 'काउंटर का इतिहास';

  @override
  String get counterUp => 'एक जोड़ें';

  @override
  String get counterDown => 'एक घटाएँ';

  @override
  String get activeDays => 'सक्रिय दिन';

  @override
  String get totalCount => 'कुल';

  @override
  String get week => 'हफ़्ता';

  @override
  String get month => 'महीना';

  @override
  String get year => 'साल';

  @override
  String get withEvents => 'घटना वाले दिन';

  @override
  String get withoutEvents => 'रिकॉर्ड वाले अन्य दिन';

  @override
  String get noEvents => 'इस अवधि में कोई घटना सेव नहीं की गई';

  @override
  String get cycle => 'मासिक चक्र';

  @override
  String get cycleDay => 'चक्र का दिन';

  @override
  String get periodDay => 'पीरियड का दिन';

  @override
  String get estimatedStart => 'अगले पीरियड की अनुमानित तारीख';

  @override
  String get estimateHint =>
      'तारीखें अनुमानित हैं। गर्भनिरोध के लिए इन पर भरोसा न करें।';

  @override
  String get periodStart => 'पीरियड शुरू हुआ';

  @override
  String get periodEnd => 'पीरियड खत्म हुआ';

  @override
  String get periodHistory => 'पीरियड कैलेंडर';

  @override
  String get periodOverlap =>
      'तारीखें जाँचें। एक ही दिन दो पीरियड में नहीं आ सकता। शुरुआत की तारीख भविष्य की नहीं हो सकती।';

  @override
  String get flow => 'रक्तस्राव';

  @override
  String get lightFlow => 'हल्का';

  @override
  String get mediumFlow => 'मध्यम';

  @override
  String get heavyFlow => 'ज़्यादा';

  @override
  String get feeling => 'कैसा लग रहा है?';

  @override
  String get symptoms => 'लक्षण';

  @override
  String get pain => 'दर्द';

  @override
  String get tired => 'थकान';

  @override
  String get bloating => 'पेट फूलना';

  @override
  String get confirm => 'पुष्टि करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get cycleDayHint =>
      'जानकारी दिन की प्रविष्टि के साथ अपने आप सेव हो जाती है।';

  @override
  String get addPeriod => 'पीरियड जोड़ें';

  @override
  String get editPeriod => 'तारीखें बदलें';

  @override
  String get startDate => 'शुरू होने की तारीख';

  @override
  String get endDate => 'आखिरी दिन';

  @override
  String get ongoing => 'जारी है';

  @override
  String get removePeriod => 'तारीखें हटाएँ';

  @override
  String get removePeriodHint =>
      'सिर्फ़ तारीखें हटेंगी। रोज़ की जानकारी बनी रहेगी।';

  @override
  String get noPeriods =>
      'ट्रैक करना शुरू करने के लिए पिछले पीरियड की तारीखें जोड़ें।';

  @override
  String get cycleLength => 'चक्र की अवधि';

  @override
  String get periodLength => 'पीरियड की अवधि';

  @override
  String get daysUnit => 'दिन';

  @override
  String get optional => 'वैकल्पिक';

  @override
  String get cycleHint =>
      'अगर मालूम हो तो सामान्य अवधि दिनों में दर्ज करें। तीन चक्र पूरे होने के बाद, अनुमान आपके हाल के रिकॉर्ड पर आधारित होगा।';

  @override
  String get reminder => 'निजी रिमाइंडर';

  @override
  String get reminderHint =>
      'शुरुआत की अनुमानित तारीख पर, बिना किसी निजी जानकारी के।';

  @override
  String get reminderBody => 'अपने लिए थोड़ा समय निकालें।';

  @override
  String get reminderError =>
      'रिमाइंडर सेट नहीं हो सका। सूचनाओं की अनुमति जाँचें।';

  @override
  String get reminderTime => 'रिमाइंडर का समय';

  @override
  String get lengthError =>
      'दिनों की संख्या पूर्णांक में लिखें। पीरियड की अवधि चक्र से ज़्यादा नहीं हो सकती।';

  @override
  String get cycleDetails => 'रोज़ की जानकारी';

  @override
  String get areaIconTitle => 'पहलू का आइकॉन';

  @override
  String get areaQuestionLabel => 'नोट लिखने के लिए सवाल';

  @override
  String get areaQuestionHint => 'कौन-सी बात याद रह गई?';

  @override
  String get areaWorkPrompt => 'आज क्या अच्छा रहा?';

  @override
  String get areaSportPrompt => 'आज व्यायाम कैसा रहा?';

  @override
  String get areaLovePrompt => 'आज कौन-सी बात हमें और करीब लाई?';

  @override
  String get areaSleepPrompt => 'नींद कैसी रही?';

  @override
  String get areaPreviewTitle => 'डायरी कार्ड की झलक';

  @override
  String get areaCreate => 'पहलू बनाएँ';

  @override
  String get areaCreated => 'पहलू जोड़ दिया गया';

  @override
  String get areaFieldsTitle => 'रोज़ाना के फ़ील्ड';

  @override
  String get areaAddField => 'फ़ील्ड जोड़ें';

  @override
  String get areaEditField => 'फ़ील्ड संपादित करें';

  @override
  String get areaRemoveField => 'फ़ील्ड हटाएँ';

  @override
  String get areaRemoveFieldHint =>
      'यह फ़ील्ड नई प्रविष्टियों में नहीं दिखेगा। पुराने जवाब सेव रहेंगे।';

  @override
  String get areaFieldName => 'फ़ील्ड का नाम';

  @override
  String get areaFieldDuplicate => 'इस नाम का फ़ील्ड पहले से है';

  @override
  String get areaFieldKind => 'जवाब का प्रकार';

  @override
  String get areaFieldNumber => 'संख्या';

  @override
  String get areaFieldText => 'टेक्स्ट';

  @override
  String get areaFieldYesNo => 'हाँ या नहीं';

  @override
  String get areaYes => 'हाँ';

  @override
  String get areaNo => 'नहीं';

  @override
  String get areaFocus => 'एकाग्रता से काम करने का समय';

  @override
  String get areaMeetings => 'मीटिंग की संख्या';

  @override
  String get areaDistance => 'दूरी';

  @override
  String get areaTogether => 'साथ बिताया समय';

  @override
  String get areaKm => 'किमी';

  @override
  String get areaExpandNote => 'नोट बड़ा करें';

  @override
  String get areaApplyNote => 'दिन की प्रविष्टि पर लौटें';

  @override
  String get areaDecimalHint =>
      '0 से 999999 के बीच कोई संख्या दर्ज करें। दशमलव के बाद अधिकतम तीन अंक हो सकते हैं।';

  @override
  String get areaNoteLimit => 'अधिकतम 2,000 अक्षर';

  @override
  String get areaPreviousField => 'पुरानी प्रविष्टि का फ़ील्ड';

  @override
  String get areaAnswerHint => 'आपका जवाब';

  @override
  String get areaFieldSample => 'डायरी की झलक';

  @override
  String get areaFieldOptional => 'सभी फ़ील्ड वैकल्पिक हैं।';

  @override
  String get areaFieldAdded => 'फ़ील्ड जोड़ दिया गया';

  @override
  String get areaGood => 'अच्छा';

  @override
  String get cycleNoEstimate =>
      'अनुमान के लिए पीरियड शुरू होने की तारीख और चक्र की सामान्य अवधि दर्ज करें या पिछले चार पीरियड की शुरुआत की तारीखें दर्ज करें।';

  @override
  String get cycleMissed =>
      'अनुमानित तारीख बीत गई है। नया अनुमान पाने के लिए छूटी हुई तारीखें जोड़ें।';

  @override
  String get cycleOpen => 'पीरियड खत्म होने पर आखिरी दिन की तारीख दर्ज करें।';

  @override
  String get privateOnly =>
      'यह डायरी से अलग सेव होगा। उस दिन की बाकी प्रविष्टियाँ नहीं बदलेंगी।';

  @override
  String get editCheckIn => 'दिन की जानकारी बदलें';

  @override
  String get privateDraft =>
      'इस तारीख के वे बदलाव भी शामिल हैं जो आपने अभी सेव नहीं किए हैं।';

  @override
  String get privateNoData => 'इस तारीख पर कोई निशान नहीं है';

  @override
  String get editCounter => 'गिनती बदलें';

  @override
  String get privateCounterHint =>
      'घटनाएँ जोड़ने या उनकी गिनती बदलने के लिए तारीख चुनें। निशान हटाने के लिए गिनती शून्य कर दें।';

  @override
  String get privateRestore =>
      'इतिहास देखने के लिए ट्रैकर फिर से चालू करें। रिमाइंडर अलग से चालू करने होंगे।';

  @override
  String get privateCounterHidden =>
      '‘मेरा दिन’ में काउंटर देखने के लिए ‘रिश्ते’ दिखाने का विकल्प चालू करें।';

  @override
  String get voiceTitle => 'वॉइस नोट';

  @override
  String get voiceStart => 'रिकॉर्डिंग शुरू करें';

  @override
  String get voiceRecording => 'रिकॉर्डिंग जारी है';

  @override
  String get voicePaused => 'रिकॉर्डिंग रुकी हुई है';

  @override
  String get voiceResume => 'रिकॉर्डिंग जारी रखें';

  @override
  String get voicePause => 'रिकॉर्डिंग रोकें';

  @override
  String get voiceFinish => 'रिकॉर्डिंग समाप्त करें';

  @override
  String get voicePlay => 'रिकॉर्डिंग सुनें';

  @override
  String get voicePausePlay => 'प्लेबैक रोकें';

  @override
  String get voiceRedo => 'दोबारा रिकॉर्ड करें';

  @override
  String get voiceHint =>
      'ऑडियो सिंक करने के लिए अलग से सहमति चाहिए। आप प्रविष्टि में टेक्स्ट भी जोड़ सकते हैं।';

  @override
  String get voicePermission =>
      'वॉइस नोट रिकॉर्ड करने के लिए डिवाइस की सेटिंग में Denoti को माइक्रोफ़ोन इस्तेमाल करने की अनुमति दें।';

  @override
  String get voiceInterrupted =>
      'रिकॉर्डिंग बीच में रुक गई। आगे बढ़ने से पहले ऑडियो जाँच लें।';

  @override
  String get voiceTooShort => 'रिकॉर्डिंग बहुत छोटी है। फिर कोशिश करें।';

  @override
  String get voiceLimit => 'रिकॉर्डिंग की 10 मिनट की सीमा पूरी हो गई।';

  @override
  String get voiceUnavailable =>
      'माइक्रोफ़ोन उपलब्ध नहीं है। इनपुट डिवाइस जाँचें।';

  @override
  String get voiceError => 'ऑडियो उपलब्ध नहीं है। फिर कोशिश करें।';

  @override
  String get voiceDraftSaved => 'वॉइस रिकॉर्डिंग दिन के ड्राफ़्ट में सेव हो गई';

  @override
  String get mediaNoSpace =>
      'स्टोरेज में जगह कम है। कुछ जगह खाली करके फिर कोशिश करें।';

  @override
  String get mediaAttach => 'प्रविष्टि से जोड़ें';

  @override
  String get mediaDiscardTitle => 'बदलाव हटाएँ?';

  @override
  String get mediaDiscardHint =>
      'इस अटैचमेंट के जो बदलाव सेव नहीं हुए हैं वे हट जाएँगे। आपकी प्रविष्टि जैसी है वैसी ही रहेगी।';

  @override
  String get mediaDiscard => 'बदलाव हटाएँ';

  @override
  String get inkTitle => 'हाथ से लिखा नोट';

  @override
  String get inkPen => 'पेन';

  @override
  String get inkEraser => 'रबड़';

  @override
  String get inkUndo => 'पहले जैसा करें';

  @override
  String get inkRedo => 'फिर से करें';

  @override
  String get inkClear => 'कैनवस साफ़ करें';

  @override
  String get inkPreview => 'प्रीव्यू';

  @override
  String get inkEdit => 'चित्र बदलें';

  @override
  String get inkHint =>
      'स्टाइलस, उँगली या माउस से लिखें। नोट एक चित्र के रूप में सेव होगा।';

  @override
  String get inkError => 'चित्र नहीं खुल सका।';

  @override
  String get inkColor => 'पेन का रंग';

  @override
  String get inkSize => 'रेखा की मोटाई';

  @override
  String get inkLimit =>
      'चित्र की सीमा पूरी हो गई। पिछली रेखा हटाएँ या कैनवस साफ़ करें।';

  @override
  String get mediaVoice => 'आवाज़';

  @override
  String get mediaInk => 'हस्तलेख';

  @override
  String get mediaRemove => 'अटैचमेंट हटाएँ';

  @override
  String get mediaRemoveHint => 'बाकी नोट बने रहेंगे।';

  @override
  String get mediaOpenError => 'अटैचमेंट नहीं खुल सका। फिर कोशिश करें।';

  @override
  String get mediaMicUsage =>
      'दिन की प्रविष्टि के लिए वॉइस नोट रिकॉर्ड करने में Denoti को माइक्रोफ़ोन की ज़रूरत है। ऑडियो सिंक करने के लिए अलग से सहमति चाहिए।';

  @override
  String get voicePlaying => 'ऑडियो चल रहा है';

  @override
  String get journalPromptTitle => 'डायरी लिखने का रिमाइंडर';

  @override
  String get journalPromptQuestion => 'डायरी लिखने की याद कब दिलाएँ?';

  @override
  String get journalPromptBody => 'आज का दिन कैसा रहा? थोड़ा लिखने का समय है।';

  @override
  String get journalMorning => 'सुबह';

  @override
  String get journalNoon => 'दोपहर';

  @override
  String get journalEvening => 'शाम';

  @override
  String get journalCustomTime => 'अपना समय';

  @override
  String get journalWeekdays => 'हफ़्ते के दिन';

  @override
  String get journalChooseDay => 'हफ़्ते का कम से कम एक दिन चुनें।';

  @override
  String get journalSkipSaved =>
      'आज की प्रविष्टि सेव करने के बाद फिर याद न दिलाएँ';

  @override
  String get journalSameTime => 'समय एक ही होने पर सिर्फ़ एक सूचना मिलेगी।';

  @override
  String get journalCustomHint =>
      'दूसरे रिमाइंडर के साथ आप अपनी पसंद का समय भी चुन सकते हैं।';

  @override
  String get journalChooseTime => 'घंटे और मिनट चुनें।';

  @override
  String get journalPermissionHint =>
      'रिमाइंडर पाने के लिए Denoti को सूचनाएँ भेजने की अनुमति दें।';

  @override
  String get journalTimeHint => 'आप एक से ज़्यादा समय चुन सकते हैं।';

  @override
  String get journalChooseSlot => 'रिमाइंडर का समय चुनें।';

  @override
  String get journalSavedToday => 'आज की प्रविष्टि पहले ही सेव हो चुकी है।';

  @override
  String get journalOtherReminders => 'अन्य रिमाइंडर';

  @override
  String get goalsTitle => 'मेरे लक्ष्य';

  @override
  String get goalNew => 'नया लक्ष्य';

  @override
  String get goalCreate => 'लक्ष्य बनाएँ';

  @override
  String get goalName => 'लक्ष्य का नाम';

  @override
  String get goalArea => 'पहलू';

  @override
  String get goalRuleTitle => 'दिन कैसे गिना जाता है';

  @override
  String get goalNoteRule =>
      'चुने हुए पहलू में नोट लिखें। हर दिन सिर्फ़ एक प्रविष्टि गिनी जाती है।';

  @override
  String get goalWalkRule => '“व्यायाम” में “सैर” चुनें और अवधि दर्ज करें।';

  @override
  String get goalNoteDays => 'नोट लिखने के दिन';

  @override
  String get goalWalkFrom => 'सैर का न्यूनतम समय';

  @override
  String get goalPrefs => 'आपको क्या पसंद है?';

  @override
  String get goalPark => 'पार्क';

  @override
  String get goalMusic => 'संगीत';

  @override
  String get goalFriends => 'दोस्त';

  @override
  String get goalPrefsHint => 'सुझाव आपकी पसंद के आधार पर मिलेंगे।';

  @override
  String get goalRemindDays => 'रिमाइंडर के दिन';

  @override
  String get goalRemindHint => 'हफ़्ते के किसी भी दिन की प्रगति गिनी जाती है।';

  @override
  String get goalAlertBody => 'अपने लक्ष्य की ओर एक कदम बढ़ाने का समय है।';

  @override
  String get goalEnd => 'लक्ष्य समाप्त करें';

  @override
  String get goalEndHint =>
      'रिमाइंडर बंद हो जाएँगे। इस हफ़्ते और पिछले हफ़्तों की प्रगति इतिहास में बनी रहेगी।';

  @override
  String get goalEnded => 'लक्ष्य समाप्त हुआ';

  @override
  String get goalAdded => 'लक्ष्य जोड़ दिया गया';

  @override
  String get goalThisWeek => 'इस हफ़्ते';

  @override
  String get goalLastWeek => 'पिछले हफ़्ते';

  @override
  String get goalEmpty => 'अभी कोई सक्रिय लक्ष्य नहीं है';

  @override
  String get goalEmptyHint =>
      'कोई पहलू चुनें और तय करें कि आप उसे हफ़्ते में कितने दिन देना चाहते हैं।';

  @override
  String get goalNoAreas =>
      'लक्ष्य बनाने के लिए सेटिंग्स में कोई पहलू जोड़ें या चालू करें।';

  @override
  String get goalIdea => 'नए लक्ष्य का सुझाव';

  @override
  String get goalWorkHint => 'आज आपने क्या कर दिखाया, उसे लिखें।';

  @override
  String get goalParkHint => 'पार्क में किसी जाने-पहचाने रास्ते पर टहलें।';

  @override
  String get goalMusicHint => 'सैर के दौरान अपना पसंदीदा संगीत सुनें।';

  @override
  String get goalFriendsHint => 'दोस्तों को साथ टहलने के लिए बुलाएँ।';

  @override
  String get goalCounted => 'गिनी गई प्रविष्टियाँ';

  @override
  String get goalNoEntries => 'अभी तक कोई प्रविष्टि नहीं गिनी गई';

  @override
  String get goalReward => 'आपका इनाम';

  @override
  String get goalRewardItems => '“भोर” थीम और “लहरें” की आवाज़';

  @override
  String get goalRewardHint =>
      'लक्ष्य पूरा करने का इनाम सेव हो गया है। ऐप का रूप चुनने का विकल्प बाद में मिलेगा।';

  @override
  String get goalArchived => 'पिछले हफ़्तों की प्रगति सिर्फ़ देख सकते हैं।';

  @override
  String get goalHistoryEmpty => 'पिछले हफ़्ते कोई लक्ष्य नहीं था';

  @override
  String get goalInactive =>
      'पहलू छिपा हुआ है। रिमाइंडर फ़िलहाल रोक दिए गए हैं।';

  @override
  String get goalProgressTitle => 'लक्ष्य की प्रगति';

  @override
  String get goalOpenEntry => 'प्रविष्टि खोलें';

  @override
  String get goalCountedToday => 'आज का दिन गिना जा चुका है';

  @override
  String get calendarFirstTitle => 'आपकी प्रविष्टियाँ यहाँ दिखेंगी';

  @override
  String get calendarFirstHint =>
      'अपनी पहली प्रविष्टि लिखें ताकि बाद में उसे तारीख से ढूँढ सकें।';

  @override
  String get calendarFirstAction => 'पहली प्रविष्टि लिखें';

  @override
  String get calendarNoMatches =>
      'इस महीने चुने गए पहलू के लिए कोई प्रविष्टि नहीं है।';

  @override
  String get calendarClearFilter => 'सभी पहलू दिखाएँ';

  @override
  String get calendarToday => 'आज की तारीख पर जाएँ';

  @override
  String get archiveWeek => 'हफ़्ते के आँकड़े';

  @override
  String get archiveWeekEmpty => 'इस हफ़्ते कोई प्रविष्टि नहीं है।';

  @override
  String statsRatedOf(String count, String total) {
    return 'रेटिंग वाले दिन · $total में से $count';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'आपने $total में से $count दिन 4 या 5 अंक दिए।';
  }

  @override
  String get statsViewEntries => 'सभी प्रविष्टियाँ देखें';

  @override
  String get statsBestMonth => 'सबसे अच्छा महीना';

  @override
  String get statsStreak => 'सबसे लंबा सिलसिला (दिन)';

  @override
  String get statsUnrated => 'बिना रेटिंग की प्रविष्टियाँ';

  @override
  String get statsRatings => 'रेटिंग';

  @override
  String get statsPrevious => 'पिछली अवधि';

  @override
  String get statsNext => 'अगली अवधि';

  @override
  String get statsCurrent => 'मौजूदा अवधि';

  @override
  String get statsPeriod => 'सारांश की अवधि';

  @override
  String statsThrough(String date) {
    return '$date तक';
  }

  @override
  String get statsYearEmpty => 'इस साल कोई प्रविष्टि नहीं है';

  @override
  String get statsSample => 'उदाहरण · हफ़्ते का सारांश';

  @override
  String get statsStart => 'आपका मूड किससे बेहतर होता है?';

  @override
  String get statsHint =>
      'अपने दिन को रेटिंग दें और लिखें कि आपने क्या किया। कुछ दिनों बाद आप देख पाएँगे कि आपने कब बेहतर महसूस किया।';

  @override
  String get statsChange => 'पिछले हफ़्ते के उन्हीं दिनों की तुलना में';

  @override
  String get statsInsight => 'हफ़्ते पर एक नज़र';

  @override
  String statsPeak(String score) {
    return 'सबसे अच्छा मूड · 5 में से $score';
  }

  @override
  String get statsNoRatings => 'औसत देखने के लिए अपने मूड को रेटिंग दें।';

  @override
  String get statsFieldSummary => 'अतिरिक्त फ़ील्ड';

  @override
  String get statsAverage => 'औसत';

  @override
  String get statsWalks => 'सैर की संख्या';

  @override
  String get statsWalkTime => 'सैर का कुल समय';

  @override
  String get statsTimedWalks => 'अवधि के साथ दर्ज सैर';

  @override
  String get statsScaleNote =>
      'सिर्फ़ एक ही पैमाने पर दी गई रेटिंग की तुलना की जाती है।';

  @override
  String get statsNoAreaScore =>
      'इस अवधि में इस पहलू को कोई रेटिंग नहीं दी गई।';

  @override
  String get statsRelated => 'संबंधित प्रविष्टियाँ';

  @override
  String get statsWalkMood => 'सैर और मूड';

  @override
  String get statsWithWalk => 'सैर दर्ज है';

  @override
  String get statsNoWalkMark => 'सैर दर्ज नहीं है';

  @override
  String get statsWalkMissing =>
      'तुलना के लिए उन दिनों में भी अपने मूड को रेटिंग दें जब आपने सैर दर्ज की है और उन दिनों में भी जब नहीं की है।';

  @override
  String get statsWalkCaution =>
      'नतीजा निकालने के लिए एक हफ़्ता काफ़ी नहीं है। हो सकता है आप उन दिनों भी सैर पर गए हों जब आपने इसे दर्ज नहीं किया।';

  @override
  String get statsLocalTip => 'आपकी डायरी के आधार पर · इसी डिवाइस पर';

  @override
  String statsWalkIdea(String minutes) {
    return '$minutes मिनट की सैर कैसी रहेगी? बाद में अपने मूड को रेटिंग दें।';
  }

  @override
  String get statsWalkPlan => 'सैर की योजना देखें';

  @override
  String get statsCreateWalk => 'सैर की योजना बनाएँ';

  @override
  String get statsEnableSport =>
      'सैर की योजना बनाने के लिए “व्यायाम” चालू करें।';

  @override
  String get statsWalkDiff => 'मूड की औसत रेटिंग का अंतर';

  @override
  String get statsRatedDays => 'रेटिंग वाले दिन';

  @override
  String get statsWalkDays => 'सैर दर्ज किए गए दिन';

  @override
  String get statsLowest => 'मूड की सबसे कम रेटिंग';

  @override
  String get planWhenAlert => 'कब याद दिलाएँ?';

  @override
  String get planAlertPast => 'रिमाइंडर का समय बीत चुका है।';

  @override
  String get planAlertMissing =>
      'घड़ी आगे बढ़ने के कारण उस दिन यह समय नहीं आएगा।';

  @override
  String get planAlertNone => 'इस काम के लिए आगे कोई सूचना तय नहीं है।';

  @override
  String get planAlertSkip => 'बिना सूचना के सेव करें?';

  @override
  String get planAlertLater => 'सिर्फ़ आने वाले समय के लिए रिमाइंडर सेट होंगे।';

  @override
  String get planAlertFull =>
      'सूचनाओं की सूची भर गई है। काम की तारीख नज़दीक आने पर शेड्यूल अपडेट करने के लिए Denoti खोलें।';

  @override
  String get planSaved => 'काम सेव हो गया';

  @override
  String get planAlertScheduled => 'सूचना का समय तय हो गया';

  @override
  String get planAlertNotSet => 'सूचना का समय तय नहीं हुआ';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String get planHourBefore => '1 घंटा पहले';

  @override
  String get repeatReminderMonth =>
      'अगर किसी महीने में चुनी गई तारीख नहीं है, तो रिमाइंडर उस महीने के आखिरी दिन आएगा। आगे के रिमाइंडर मूल शेड्यूल के अनुसार आएँगे।';

  @override
  String get repeatAlarmMonth =>
      'अगर किसी महीने में चुनी गई तारीख नहीं है, तो अलार्म उस महीने के आखिरी दिन बजेगा। इसके बाद अलार्म मूल शेड्यूल के अनुसार बजेगा।';

  @override
  String get repeatTaskCount =>
      'हर तय काम एक बार गिना जाता है, भले ही आप उसे छोड़ दें।';

  @override
  String get repeatReminderCount =>
      'रिमाइंडर के लिए तय हर समय अलग से गिना जाता है। रिमाइंडर रोकने से शेड्यूल की अवधि नहीं बढ़ती।';

  @override
  String get repeatAlarmCount =>
      'हर तय अलार्म एक बार गिना जाता है। स्नूज़ करने से दोहराव की गिनती नहीं बढ़ती।';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'रोज़ $times बार · कुल $days दिन';
  }

  @override
  String get repeatLastAlert => 'आखिरी सूचना';

  @override
  String get repeatLastAlarm => 'आखिरी अलार्म';

  @override
  String get soundRemoveFailed => 'ध्वनि हटाई नहीं जा सकी। फिर से कोशिश करें।';

  @override
  String get soundFromArea => 'पहलू की ध्वनि';

  @override
  String get soundFromGroup => 'समूह की ध्वनि';

  @override
  String get soundForReminder => 'इस रिमाइंडर के लिए';

  @override
  String get scheduleStartHint => 'शेड्यूल इस दिन से शुरू होगा।';

  @override
  String get scheduleEndTitle => 'समाप्ति की तारीख';

  @override
  String get scheduleEndHint => 'यह दिन भी शेड्यूल में शामिल है।';

  @override
  String get scheduleChooseEnd => 'तारीख चुनें';

  @override
  String scheduleTaskAt(String time) {
    return 'काम का समय $time';
  }

  @override
  String get scheduleStartInvalid =>
      'शुरू होने की तारीख के लिए आखिरी दिन या उससे पहले का कोई दिन चुनें।';

  @override
  String get notesAllTab => 'सभी';

  @override
  String get notesFolders => 'फ़ोल्डर';

  @override
  String get notesFolder => 'फ़ोल्डर';

  @override
  String get notesFolderName => 'फ़ोल्डर का नाम';

  @override
  String get notesUnfiled => 'बिना फ़ोल्डर';

  @override
  String get notesMyFolders => 'मेरे फ़ोल्डर';

  @override
  String get notesByDate => 'तारीख के अनुसार';

  @override
  String get notesNewFolder => 'नया फ़ोल्डर';

  @override
  String get notesEditFolder => 'फ़ोल्डर संपादित करें';

  @override
  String get notesFolderColor => 'फ़ोल्डर का रंग';

  @override
  String get notesMoveFolder => 'फ़ोल्डर ले जाएँ';

  @override
  String get notesMove => 'फ़ोल्डर में ले जाएँ';

  @override
  String get notesDeleteFolder => 'फ़ोल्डर हटाएँ?';

  @override
  String get notesDeleteFolderHint =>
      'नोट बिना फ़ोल्डर में जाएँगे। सबफ़ोल्डर एक स्तर ऊपर जाएँगे।';

  @override
  String get notesSorting => 'क्रम';

  @override
  String get notesSortName => 'नाम के अनुसार';

  @override
  String get notesSortChanged => 'अंतिम बदलाव';

  @override
  String get notesSortNew => 'नए पहले';

  @override
  String get notesSortOld => 'पुराने पहले';

  @override
  String get notesSortManual => 'अपना क्रम';

  @override
  String get notesFolderSearch => 'फ़ोल्डर खोजें';

  @override
  String get notesEmptyFolder => 'खाली फ़ोल्डर';

  @override
  String get notesSubfolders => 'सबफ़ोल्डर';

  @override
  String get notesLinkDay => 'दिन से जोड़ें';

  @override
  String get notesCreate => 'नोट बनाएँ';

  @override
  String get notesEmptyTitle => 'अपना पहला विचार लिखें';

  @override
  String get notesEmptyBody => 'कुछ शब्दों से शुरुआत करें।';

  @override
  String get notesSearch => 'नोट खोजें';

  @override
  String get notesPinned => 'पिन किए गए';

  @override
  String get notesRecent => 'हाल के नोट';

  @override
  String get notesResults => 'खोज के नतीजे';

  @override
  String get notesNoResults => 'कोई नोट नहीं मिला';

  @override
  String get notesClearSearch => 'खोज साफ़ करें';

  @override
  String get notesTitle => 'शीर्षक';

  @override
  String get notesBody => 'अपने मन की बात लिखें…';

  @override
  String get notesSaving => 'सेव हो रहा है…';

  @override
  String get notesSaveError =>
      'नोट सेव नहीं हुआ। आपका लिखा हुआ टेक्स्ट अब भी एडिटर में है।';

  @override
  String get notesPin => 'नोट पिन करें';

  @override
  String get notesUnpin => 'नोट अनपिन करें';

  @override
  String get notesDelete => 'नोट हटाएँ';

  @override
  String get notesDeleteTitle => 'यह नोट हटाएँ?';

  @override
  String get notesDeleteBody =>
      'नोट और उसके लिंक हट जाएँगे। आपकी डायरी और आपके कामों में कोई बदलाव नहीं होगा।';

  @override
  String get notesActionError => 'नोट अपडेट नहीं हुए। फिर से कोशिश करें।';

  @override
  String get notesEmptyError =>
      'नोट सेव करने के लिए शीर्षक या कुछ टेक्स्ट जोड़ें।';

  @override
  String get notesEdit => 'नोट में बदलाव करें';

  @override
  String get noteLink => 'जोड़ें';

  @override
  String get noteLinkTitle => 'नोट जोड़ें';

  @override
  String get noteLinkHint => 'आप एक से ज़्यादा लिंक जोड़ सकते हैं।';

  @override
  String get noteUnlink => 'लिंक हटाएँ';

  @override
  String get noteLinkTask => 'काम चुनें';

  @override
  String get noteLinkArea => 'जीवन का पहलू चुनें';

  @override
  String get noteLinkDay => 'दिन चुनें';

  @override
  String get noteLinkSeries => 'पूरी शृंखला';

  @override
  String get noteLinkOnce => 'सिर्फ़ इस बार';

  @override
  String get noteLinkDayHint =>
      'किसी दिन से जोड़ने पर उसकी रेटिंग या आँकड़े नहीं बदलेंगे।';

  @override
  String get noteLinkNoResults => 'कोई नतीजा नहीं मिला';

  @override
  String get notesForDay => 'इस दिन के नोट्स';

  @override
  String get notesAll => 'सभी नोट्स';

  @override
  String get notesLinkExisting => 'मौजूदा नोट जोड़ें';

  @override
  String get notesNoneForDay => 'इस दिन के लिए अभी कोई नोट नहीं है';

  @override
  String get notesLinkEmpty => 'जोड़ने के लिए कोई और नोट नहीं है';

  @override
  String get notesUnlinkDayHint =>
      'नोट सूची में रहेगा। उसके बाकी लिंक भी बने रहेंगे।';

  @override
  String get notesForDayFilter => 'इस दिन के';

  @override
  String get notesForArea => 'इस पहलू के नोट्स';

  @override
  String get notesAllInArea => 'पहलू के सभी नोट्स';

  @override
  String notesOnDate(String date) {
    return '$date के';
  }

  @override
  String get notesNoneForArea => 'इस पहलू में अभी कोई नोट नहीं है';

  @override
  String get notesNoneForAreaDay =>
      'चुने गए दिन के लिए इस पहलू में कोई नोट नहीं है';

  @override
  String get notesUnlinkAreaHint => 'नोट और उसके बाकी लिंक बने रहेंगे।';

  @override
  String get notesInactiveArea =>
      'यह पहलू छिपा दिया गया है या मिटा दिया गया है। नोट जोड़ने के लिए इसे “मेरा दिन” में वापस लाएँ।';

  @override
  String get notesCreateHere => 'यहाँ बनाएँ';

  @override
  String get notesNoActiveAreas =>
      'नोट जोड़ने के लिए “दिन” में एक पहलू जोड़ें।';

  @override
  String get notesLinkAreaDay =>
      'नोट इस पहलू और चुने गए दिन, दोनों से जुड़ जाएगा।';

  @override
  String get notesForTask => 'काम के नोट्स';

  @override
  String get notesThisOccurrence => 'इस बार';

  @override
  String get notesNoneForTask => 'इस काम के लिए अभी कोई नोट नहीं है';

  @override
  String get notesNoneForOccurrence => 'इस बार के लिए अभी कोई नोट नहीं है';

  @override
  String get notesNoneForSeries => 'पूरी शृंखला के लिए अभी कोई नोट नहीं है';

  @override
  String get notesUnlinkTaskHint => 'नोट और उसके बाकी लिंक बने रहेंगे।';

  @override
  String get notesUnlinkSeriesHint =>
      'नोट अब पूरी शृंखला के लिए उपलब्ध नहीं होगा। अलग-अलग बार के लिए बनाए गए लिंक बने रहेंगे।';

  @override
  String get notesAttachSeriesHint =>
      'यह काम जितनी बार दोहराया जाएगा, हर बार नोट उपलब्ध होगा।';

  @override
  String get notesAttachOccurrenceHint =>
      'नोट सिर्फ़ इस बार के लिए जोड़ा जाएगा।';

  @override
  String get notesTaskUnavailable => 'इस बार का काम अब उपलब्ध नहीं है।';

  @override
  String get notesTaskCalendarHint => 'वह दिन चुनें जिस दिन काम तय है।';

  @override
  String get notesTextMode => 'टेक्स्ट';

  @override
  String get notesReadMode => 'पढ़ें';

  @override
  String get notesFormatting => 'फ़ॉर्मैटिंग';

  @override
  String get notesPlain => 'बिना फ़ॉर्मैटिंग के';

  @override
  String get notesHeading => 'शीर्षक';

  @override
  String get notesBold => 'बोल्ड';

  @override
  String get notesItalic => 'इटैलिक';

  @override
  String get notesBullets => 'बुलेट वाली सूची';

  @override
  String get notesNumbered => 'क्रमांकित सूची';

  @override
  String get notesChecklist => 'चेकलिस्ट';

  @override
  String get notesQuote => 'उद्धरण';

  @override
  String get notesCode => 'कोड';

  @override
  String get notesStrike => 'बीच में लाइन';

  @override
  String get notesLargerText => 'टेक्स्ट बड़ा करें';

  @override
  String get notesNormalText => 'टेक्स्ट का सामान्य आकार';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => 'पहले जैसा करें';

  @override
  String get notesRedo => 'फिर से करें';

  @override
  String get notesImportFile => '.md इंपोर्ट करें';

  @override
  String get notesExportFile => '.md सेव करें';

  @override
  String get notesFilePreview => 'सिर्फ़ पढ़ने के लिए';

  @override
  String get notesFileCopyHint =>
      'Denoti एक कॉपी जोड़ेगा। मूल फ़ाइल में कोई बदलाव नहीं होगा।';

  @override
  String get notesFileAdd => 'नोट्स में जोड़ें';

  @override
  String get notesFileInvalid =>
      'UTF-8 एन्कोडिंग वाली .md या .markdown टेक्स्ट फ़ाइल चुनें।';

  @override
  String get notesFileTooLarge => 'अधिकतम 2 एमबी की फ़ाइल चुनें।';

  @override
  String get notesFileEmpty => 'फ़ाइल में कोई टेक्स्ट नहीं है।';

  @override
  String get notesFileReadError => 'फ़ाइल पढ़ी नहीं जा सकी।';

  @override
  String get notesFileChooseAnother => 'दूसरी फ़ाइल चुनें';

  @override
  String get notesFileWriteError =>
      'फ़ाइल सेव नहीं हो सकी। दूसरी जगह चुनें या फिर से कोशिश करें।';

  @override
  String get notesFileSaved => 'फ़ाइल सेव हो गई';

  @override
  String get notesFileExportTitle => 'फ़ाइल के रूप में सेव करें';

  @override
  String get notesFileExportHint =>
      'फ़ाइल में सिर्फ़ शीर्षक और टेक्स्ट होंगे। लिंक Denoti में ही रहेंगे। ऐप का पासवर्ड इस फ़ाइल की सुरक्षा नहीं करेगा।';

  @override
  String get notesFileBack => 'नोट पर वापस जाएँ';

  @override
  String get notesFileName => 'फ़ाइल का नाम';

  @override
  String get notesFileDuplicate =>
      'यह नोट पहले से मौजूद है। आगे बढ़ने पर एक और कॉपी बन जाएगी।';

  @override
  String get notesFileUnsupported =>
      'इस डिवाइस पर फ़ाइल चुनने की सुविधा उपलब्ध नहीं है।';

  @override
  String get hideKeyboard => 'कीबोर्ड छिपाएँ';

  @override
  String get localDevice => 'प्रविष्टियाँ सिर्फ़ इस डिवाइस पर';

  @override
  String get settingsDevice => 'इस डिवाइस पर';

  @override
  String get storagePrivacy =>
      'प्रविष्टियाँ इस डिवाइस पर सेव होती हैं। आपकी अनुमति से Denoti एंड-टू-एंड एन्क्रिप्शन का इस्तेमाल करके पुष्टि किए गए डिवाइसों के बीच बदलाव सिंक करता है। सर्वर बदलाव सेव होने की पुष्टि मिलते ही या अधिकतम 30 दिन बाद उन्हें हटा देता है।';

  @override
  String get welcomeTasksDetail => 'एक बार और बार-बार किए जाने वाले काम।';

  @override
  String get subtaskList => 'उपकार्य';

  @override
  String get subtaskAdd => 'उपकार्य जोड़ें';

  @override
  String get subtaskEdit => 'उपकार्य में बदलाव करें';

  @override
  String get subtaskDetails => 'विवरण';

  @override
  String get subtaskClose => 'उपकार्य पूरा करें';

  @override
  String get subtaskRemoved => 'उपकार्य पूरा हुआ';

  @override
  String get areaCloseToday => 'इस दिन के लिए पूरा हुआ चिह्नित करें';

  @override
  String get areaReopenToday => 'पूरा होने का निशान हटाएँ';

  @override
  String get areaClosedToday => 'इस दिन के लिए क्षेत्र पूरा हुआ';

  @override
  String get areaUndo => 'पहले जैसा करें';

  @override
  String get timerNotifications => 'टाइमर की सूचनाएँ';

  @override
  String get timerLockScreen => 'लॉक स्क्रीन पर दिखाएँ';

  @override
  String get timerLockDenied =>
      'iPhone की सेटिंग में Denoti के लिए लाइव ऐक्टिविटी की अनुमति दें।';

  @override
  String get timerLockFailed => 'लॉक स्क्रीन पर टाइमर नहीं दिखाया जा सका।';

  @override
  String get timerNextTask => 'अगला काम';

  @override
  String get timerPause => 'विराम';

  @override
  String get timerResume => 'जारी रखें';

  @override
  String get timerEndedBody => 'समय पूरा हुआ। Denoti में टाइमर देखें।';

  @override
  String get buildLabel => 'बिल्ड';

  @override
  String get workTimer => 'टाइमर';

  @override
  String get workEndTime => 'समाप्ति का समय';

  @override
  String get workTimerReset => 'टाइमर रीसेट करें';

  @override
  String get workTimerResetHint =>
      'टाइमर रीसेट हो जाएगा और बीता हुआ समय शून्य हो जाएगा।';

  @override
  String get workTimerExpired => 'समय पूरा हुआ';

  @override
  String get workTimerAlert => 'समय पूरा होने पर सूचना दें';

  @override
  String get workTimerRunning => 'चल रहा है';

  @override
  String get subtaskClearConfirm => 'उपकार्य रखते हुए यह काम पूरा करें?';

  @override
  String get workScheduleConfirm =>
      'शेड्यूल बदलने पर कुछ दोहराव और उनसे जुड़े टाइमर और उपकार्य मिट जाएँगे। बदलाव सहेजें?';

  @override
  String get healthIntegrations => 'इंटीग्रेशन';

  @override
  String get healthAutoImport => 'डायरी में अपने आप जोड़ें';

  @override
  String get healthAutoHint =>
      'नींद की अवधि और हर वर्कआउट का प्रकार और अवधि अपने आप अपडेट होंगे, पिछले दिनों के लिए भी। सिंक चालू होने पर यह जानकारी आपके भरोसेमंद डिवाइस पर भेजी जाएगी।';

  @override
  String get healthAutoRemove =>
      'बंद की गई श्रेणियों के अपने आप बने सारांश डायरी और सिंक किए गए डिवाइसों से हटाएँ? मैन्युअल एंट्री बनी रहेंगी।';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'वर्कआउट';

  @override
  String get healthHint =>
      'इस iPhone पर चुने हुए डेटा का प्रीव्यू देखें। Denoti इसे आपकी डायरी में सेव नहीं करेगा या किसी सर्वर पर नहीं भेजेगा।';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Health में प्रोफ़ाइल → ऐप्स और सेवाएँ → Connect खोलें। नींद और वर्कआउट का डेटा रिकॉर्ड करने की अनुमति दें। घड़ी सिंक करते समय Garmin Connect खुला रखें। Denoti में चुना हुआ डेटा पढ़ने की अनुमति दें।';

  @override
  String get healthSourceReview =>
      'Denoti पर लौटें। खुला हुआ प्रीव्यू अपने आप अपडेट हो जाएगा। अगर दो स्रोतों में एक ही वर्कआउट दिखे, तो उसे सिर्फ़ एक बार जोड़ें।';

  @override
  String get healthSources => 'डेटा स्रोत';

  @override
  String get healthSourceSetup => 'ऐप्स कैसे कनेक्ट करें';

  @override
  String get healthStravaGuide =>
      'Strava में आप → सेटिंग्स → ऐप्स और डिवाइस मैनेज करें → Health खोलें। पहले “+” और फिर “Connect” पर टैप करें। वर्कआउट रिकॉर्ड करने की अनुमति दें और “Send to Health” चालू करें।';

  @override
  String get healthPolarGuide =>
      'Polar Flow में और → सामान्य सेटिंग्स खोलें और Apple Health चालू करें। नींद और वर्कआउट का डेटा रिकॉर्ड करने की अनुमति दें। अगर डेटा न दिखे, तो “अभी सिंक करें” पर टैप करें।';

  @override
  String get healthOuraGuide =>
      'Oura के मेन्यू में सेटिंग्स → डेटा शेयर करना → Apple Health खोलें और “Connect to Health” चालू करें। वर्कआउट और नींद का डेटा रिकॉर्ड करने की अनुमति दें, जिसमें नींद के चरण भी शामिल हैं। Gen3 और उसके बाद के मॉडल के लिए सक्रिय Oura सदस्यता ज़रूरी है।';

  @override
  String get healthSleepStages => 'नींद के चरण';

  @override
  String get healthSleepCore => 'हल्की नींद';

  @override
  String get healthSleepDeep => 'गहरी नींद';

  @override
  String get healthSleepREM => 'REM नींद';

  @override
  String get healthSleepUnspecified => 'चरण दर्ज नहीं है';

  @override
  String get healthAllSources => 'सभी स्रोत';

  @override
  String get healthWorkoutDuplicate =>
      'हो सकता है कि अलग-अलग स्रोतों ने एक ही वर्कआउट रिकॉर्ड किया हो। वह रिकॉर्ड चुनें जिसे आप जोड़ना चाहते हैं।';

  @override
  String get healthRead => 'ऐक्सेस माँगें और प्रीव्यू देखें';

  @override
  String get healthUnavailable => 'इस डिवाइस पर Apple Health उपलब्ध नहीं है।';

  @override
  String get healthEmpty => 'कोई रिकॉर्ड उपलब्ध नहीं है';

  @override
  String get healthHelp =>
      'Health → प्रोफ़ाइल → ऐप्स में Denoti का ऐक्सेस जाँचें। आप अब भी डेटा मैन्युअल रूप से दर्ज कर सकते हैं।';

  @override
  String get healthError => 'डेटा पढ़ा नहीं जा सका। फिर से कोशिश करें।';

  @override
  String get healthCancelled => 'अनुरोध रद्द कर दिया गया।';

  @override
  String get healthSleepWindow =>
      'रात की नींद उस दिन में गिनी जाती है जिस दिन आप जागते हैं। दिन की झपकी अलग से जोड़ सकते हैं।';

  @override
  String get healthOverlap =>
      'जिन वर्कआउट का समय आपस में टकराता है, उन्हें कुल समय में नहीं गिना जाता।';

  @override
  String get healthWalking => 'पैदल चलना';

  @override
  String get healthRunning => 'दौड़ना';

  @override
  String get healthCycling => 'साइकिल चलाना';

  @override
  String get healthSwimming => 'तैरना';

  @override
  String get healthOtherWorkout => 'अन्य वर्कआउट';

  @override
  String get healthTotal => 'कुल';

  @override
  String get healthPreview => 'प्रीव्यू';

  @override
  String get healthKm => 'किमी';

  @override
  String get healthStrength => 'स्ट्रेंथ ट्रेनिंग';

  @override
  String get healthHiking => 'हाइकिंग';

  @override
  String get healthYoga => 'योग';

  @override
  String get healthHiit => 'उच्च तीव्रता वाली इंटरवल ट्रेनिंग';

  @override
  String get healthElliptical => 'एलिप्टिकल';

  @override
  String get healthRowing => 'रोइंग';

  @override
  String get healthPilates => 'पिलाटेस';

  @override
  String get healthAdd => 'दिन में जोड़ें';

  @override
  String get healthSkip => 'छोड़ें';

  @override
  String get healthAdded => 'दिन में जोड़ा गया';

  @override
  String get healthSkipped => 'छोड़ा गया';

  @override
  String get healthKeep => 'मैन्युअल एंट्री रखें';

  @override
  String get healthSeparate => 'अलग से गिनें';

  @override
  String get healthConflict => 'पहले ही गिना जा चुका है?';

  @override
  String get healthConflictHint =>
      'अगर यह कोई दूसरा वर्कआउट है, तो इसे अलग से गिनें। आपकी एंट्री और टाइमर में कोई बदलाव नहीं होगा।';

  @override
  String get healthManual => 'मैन्युअल एंट्री';

  @override
  String get healthReplace => 'एक ही समय पर दर्ज वर्कआउट को बदलें?';

  @override
  String get healthReplaceHint => 'कुल में सिर्फ़ चुना गया वर्कआउट गिना जाएगा।';

  @override
  String get healthShowSport => '‘मेरा दिन’ में ‘व्यायाम’ दिखाएँ';

  @override
  String get healthClear => 'वर्कआउट के चुनाव मिटाएँ';

  @override
  String get healthClearHint =>
      'इस iPhone पर इस जर्नल के लिए सेव किए गए सभी चुनाव मिटाएँ? हेल्थ के रिकॉर्ड और मैन्युअल एंट्री में कोई बदलाव नहीं होगा।';

  @override
  String get healthMissing =>
      'कुछ पुष्टि किए गए वर्कआउट उपलब्ध नहीं हैं। Apple Health में अपने रिकॉर्ड और अनुमतियाँ जाँचें।';

  @override
  String get healthClearDay => 'इस दिन के चुनाव मिटाएँ';

  @override
  String get healthClearDayHint =>
      'इस iPhone पर इस दिन के वर्कआउट के चुनाव मिटाएँ? मैन्युअल एंट्री और हेल्थ के डेटा में कोई बदलाव नहीं होगा।';

  @override
  String get healthWorkoutHint =>
      'इस iPhone पर ‘व्यायाम’ में सिर्फ़ वे वर्कआउट दिखते हैं जिनकी आपने पुष्टि की है। आपकी सेहत से जुड़ा डेटा कभी भी सर्वर पर नहीं भेजा जाता।';

  @override
  String get healthFrom => 'Apple Health से';

  @override
  String get healthReview => 'वर्कआउट की समीक्षा करें';

  @override
  String get healthNight => 'रात की नींद';

  @override
  String get healthNap => 'दिन की झपकी';

  @override
  String get healthReviewSleep => 'नींद के रिकॉर्ड देखें';

  @override
  String get healthSleepHint =>
      'इस iPhone पर ‘नींद’ में सिर्फ़ पुष्टि किए गए रिकॉर्ड दिखते हैं। डेटा इसी डिवाइस पर रहता है।';

  @override
  String get healthSleepManual =>
      'पहले से एक मैन्युअल एंट्री है। आप इसे रख सकते हैं या Apple Health की नींद अलग से देख सकते हैं। समय दो बार नहीं गिना जाएगा।';

  @override
  String get healthSleepSeparate => 'अलग से दिखाएँ';

  @override
  String get healthSleepOverlap => 'नींद की हर अवधि के लिए एक ही स्रोत चुनें।';

  @override
  String get healthSleepReplace =>
      'नींद की इस अवधि के लिए चुना गया स्रोत बदलें?';

  @override
  String get healthShowSleep => '‘मेरा दिन’ में ‘नींद’ दिखाएँ';

  @override
  String get healthSleepMissing =>
      'नींद के कुछ रिकॉर्ड उपलब्ध नहीं हैं। Apple Health में रिकॉर्ड और अनुमतियाँ जाँचें।';

  @override
  String get healthClearSleep => 'नींद के चुनाव मिटाएँ';

  @override
  String get healthClearSleepDay => 'इस दिन के लिए नींद के चुनाव मिटाएँ';

  @override
  String get healthClearSleepHint =>
      'इस iPhone पर इस जर्नल के लिए नींद के चुनाव मिटाएँ? मैन्युअल एंट्री और हेल्थ के डेटा में कोई बदलाव नहीं होगा।';

  @override
  String get healthClearSleepDayHint =>
      'इस दिन के लिए नींद के चुनाव मिटाएँ? मैन्युअल एंट्री और हेल्थ के डेटा में कोई बदलाव नहीं होगा।';

  @override
  String get healthAsNap => 'झपकी के रूप में चिह्नित करें';

  @override
  String get healthAsNight => 'रात की नींद के रूप में चिह्नित करें';
}
