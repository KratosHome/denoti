// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class StringsAr extends Strings {
  StringsAr([String locale = 'ar']) : super(locale);

  @override
  String get welcomeTitle => 'ما الذي يجعل\nيومك أفضل؟';

  @override
  String get welcomeJournal => 'المزاج والملاحظات';

  @override
  String get welcomeJournalDetail =>
      'قيّم العمل والرياضة والعلاقات كلًّا على حدة.';

  @override
  String get welcomePlans => 'خطط متكررة';

  @override
  String get welcomePlansDetail => 'مهام وتذكيرات ومنبّهات.';

  @override
  String get welcomeStats => 'الإحصاءات والتقويم';

  @override
  String get welcomeStatsDetail => 'اكتشف في أي أيام كان مزاجك أفضل.';

  @override
  String get localPhone => 'تدويناتك تبقى على هاتفك';

  @override
  String get localMac => 'تدويناتك تبقى على جهاز Mac';

  @override
  String get localDetail => 'مجانًا وبدون تسجيل.';

  @override
  String get sync => 'المزامنة بين الأجهزة';

  @override
  String get syncDetail => 'قريبًا · 5 دولارات أمريكية شهريًا';

  @override
  String get syncPrivacy =>
      'يحتفظ الخادم بالتغييرات المشفّرة حتى تسليمها، لمدة أقصاها 30 يومًا.';

  @override
  String get syncOnlineOnly =>
      'يجب أن يكون الجهازان متصلين بالإنترنت في الوقت نفسه. ستبقى التغييرات على الجهاز الذي أُجريت عليه حتى يتأكد وصولها إلى الجهاز الآخر.';

  @override
  String get syncConsentRequired =>
      'تحتاج إلى تجديد موافقتك لتسليم التغييرات لاحقًا.';

  @override
  String get syncQueueConsent => 'تفعيل التسليم المؤجّل';

  @override
  String get syncQueueTerms =>
      'يتلقّى Denoti التغييرات تلقائيًا عند فتحه حتى لو كان الجهاز الآخر غير متصل بالإنترنت. تستخدم المزامنة التشفير التام بين الطرفين. يؤدي إيقافها إلى وقف تبادل البيانات. يحذف الخادم التغييرات التي تلقّاها بالفعل عند تأكيد الجهاز المستلِم حفظها أو بعد 30 يومًا كحد أقصى.';

  @override
  String get authTitle => 'الحساب';

  @override
  String get authLocal => 'الوضع المحلي';

  @override
  String get authLocalInfo =>
      'عند تسجيل الدخول، يزامن Denoti السجل والتعديلات وعمليات الحذف تلقائيًا بين أجهزة الحساب نفسه للفئات المحددة على كلا الجهازين فقط. عند تفعيل الفئات المعنية، يشمل ذلك قيم العدّاد اليومية وروابط المهام بمجال «العلاقات».';

  @override
  String get authUnavailable => 'لم يُضبط تسجيل الدخول بعد في هذا الإصدار.';

  @override
  String get authSignIn => 'تسجيل الدخول دون كلمة مرور خاصة بـ Denoti';

  @override
  String get authEnter => 'تسجيل الدخول إلى Denoti';

  @override
  String authContinueWith(String provider) {
    return 'تسجيل الدخول باستخدام $provider';
  }

  @override
  String get authConnected => 'تم تسجيل الدخول';

  @override
  String get authMethods => 'طرق تسجيل الدخول';

  @override
  String get authCode => 'رمز لمرة واحدة';

  @override
  String get authCodeHint =>
      'انسخ الرمز المكوّن من 12 حرفًا ورقمًا من صفحة Denoti في المتصفح وألصقه هنا خلال دقيقتين.';

  @override
  String get authCodeInvalid =>
      'الرمز غير صالح أو انتهت صلاحيته. ابدأ تسجيل الدخول من جديد.';

  @override
  String get authLink => 'إضافة طريقة لتسجيل الدخول';

  @override
  String get authConfirmLink =>
      'هل تريد إضافة طريقة تسجيل الدخول هذه إلى الملف الشخصي الحالي؟ استخدم حسابك فقط.';

  @override
  String get authConflict =>
      'طريقة تسجيل الدخول هذه مرتبطة بملف شخصي آخر أو تمت إضافتها من قبل.';

  @override
  String get authError => 'تعذّر تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get authSignOut => 'تسجيل الخروج';

  @override
  String get authSessionEnded => 'انتهت الجلسة. سجّل الدخول مجددًا.';

  @override
  String get authSignOutError =>
      'تعذّر إنهاء الجلسة على الخادم. تحقّق من الاتصال وحاول مرة أخرى.';

  @override
  String get trustTitle => 'الأجهزة الموثوقة';

  @override
  String get trustStart => 'إعادة محاولة الاتصال';

  @override
  String get trustHere => 'هذا الجهاز';

  @override
  String get trustReady => 'موثوق';

  @override
  String get trustRefresh => 'تحديث القائمة';

  @override
  String get trustRevoke => 'إلغاء الوصول';

  @override
  String get trustRevokeHint =>
      'سيتم تسجيل الخروج من هذا الجهاز. ستبقى التدوينات المحلية عليه. لإعادة الاتصال، سجّل الدخول مجددًا على ذلك الجهاز.';

  @override
  String get trustReset => 'تغيير مفتاح الجهاز';

  @override
  String get trustResetHint =>
      'سيُحذف المفتاح الحالي وستنتهي الجلسة. سجّل الدخول مجددًا لإنشاء مفتاح جديد.';

  @override
  String get trustDelete => 'حذف الملف الشخصي';

  @override
  String get trustDeleteHint =>
      'سيُحذف ملفك الشخصي وطرق تسجيل دخولك وجلساتك على جميع الأجهزة نهائيًا. ستبقى تدويناتك المحلية محفوظة.';

  @override
  String get trustError => 'تعذّر تأكيد الوصول. حدّث القائمة وحاول مجددًا.';

  @override
  String get trustUnlock => 'السماح بالوصول إلى سلسلة المفاتيح';

  @override
  String get trustUnlockHint =>
      'لاستعادة تسجيل الدخول، اسمح لـ Denoti بقراءة جلستك المحفوظة في سلسلة مفاتيح macOS. أدخل كلمة السر في نافذة النظام فقط.';

  @override
  String get syncAwaitingPair =>
      'سجّل الدخول إلى الحساب نفسه على جهاز آخر. ستبدأ المزامنة تلقائيًا.';

  @override
  String get syncUpdateDevice => 'حدّث Denoti وافتحه على الجهاز الآخر.';

  @override
  String get trustVaultError =>
      'التخزين الآمن غير متاح. افتح قفل جهازك وحاول مجددًا.';

  @override
  String get trustSignOutHint =>
      'سيُحذف مفتاح هذا الجهاز عند تسجيل الخروج. ستبقى تدويناتك المحلية محفوظة.';

  @override
  String get syncConflicts => 'تغييرات متعارضة';

  @override
  String get syncConflictHint =>
      'اختر النسخة التي تريد الاحتفاظ بها. لن تتغيّر الحقول الأخرى.';

  @override
  String get syncNoConflicts => 'حُلّت جميع التعارضات.';

  @override
  String get syncQueue => 'بانتظار التسليم';

  @override
  String get syncToSend => 'بانتظار الإرسال';

  @override
  String get syncOnServer => 'على الخادم';

  @override
  String get syncNeedsChoice => 'يتطلب اختيارًا';

  @override
  String get syncCompare => 'مقارنة النسخ';

  @override
  String get syncDecideLater => 'اتخاذ القرار لاحقًا';

  @override
  String get syncOtherDevice => 'جهاز آخر';

  @override
  String get syncMergeManually => 'دمج يدوي';

  @override
  String get syncKeepBoth => 'الاحتفاظ بالنسختين';

  @override
  String get syncPreview => 'معاينة';

  @override
  String get syncOriginal => 'الأصل';

  @override
  String get syncCopy => 'نسخة';

  @override
  String get syncLinks => 'الروابط';

  @override
  String get syncNoLinks => 'بلا روابط';

  @override
  String get syncChoose => 'الاحتفاظ بهذه النسخة';

  @override
  String get syncRemoved => 'حذف التدوينة';

  @override
  String get syncKeep => 'الاحتفاظ بالتدوينة';

  @override
  String get syncCleared => 'إفراغ الحقل';

  @override
  String get syncLocalVersion => 'على هذا الجهاز';

  @override
  String get syncStale => 'تغيّرت التدوينة. راجع النسخ مجددًا.';

  @override
  String get syncAreaName => 'اسم الجانب';

  @override
  String get syncAreaIcon => 'أيقونة الجانب';

  @override
  String get syncAreaQuestion => 'سؤال الجانب';

  @override
  String get syncCounterValue => 'قيمة العدّاد اليومية';

  @override
  String get syncRelationshipLink => 'ربط المهمة بمجال «العلاقات»';

  @override
  String get syncEntry => 'تدوينة';

  @override
  String get syncQueueHint =>
      'تبقى التغييرات في قائمة الانتظار على هذا الجهاز حتى يؤكّد كل جهاز مستلِم حفظها. عند تفعيل التسليم المؤجّل، يحتفظ الخادم بالتغييرات المشفّرة لمدة أقصاها 30 يومًا.';

  @override
  String get syncStart => 'تفعيل المزامنة';

  @override
  String get syncScope =>
      'تتزامن السجلات المحفوظة والتدوينات الجديدة والتعديلات وعمليات الحذف بين الجهازين اللذين تم التحقق منهما للفئات المفعّلة على كليهما فقط. قد يشمل ذلك إعدادات العدّاد وقيمه اليومية وروابط المهام بمجال «العلاقات».';

  @override
  String get syncCategories => 'فئات المزامنة';

  @override
  String get syncCategoriesHint =>
      'ينطبق اختيارك على هذا الجهاز. تتم مزامنة السجل المحفوظ والتدوينات الجديدة والتعديلات وعمليات الحذف للفئات المفعّلة على كلا الجهازين فقط. عند إيقاف فئة، تتوقف أيضًا الفئات التي تعتمد عليها. تبقى البيانات المحلية محفوظة. تُفعّل مزامنة المرفقات بشكل منفصل.';

  @override
  String syncRequires(String categories) {
    return 'فعّل $categories أولًا';
  }

  @override
  String get syncCatDay => 'المزاج ونص اليوم';

  @override
  String get syncCatAreas => 'المجالات والحقول وترتيبها';

  @override
  String get syncCatEntries => 'تدوينات المجالات وتقييماتها';

  @override
  String get syncCatPlans => 'المهام وتكراراتها والمهام الفرعية';

  @override
  String get syncCatNotes => 'الملاحظات والروابط';

  @override
  String get syncCatTimers => 'المؤقّتات';

  @override
  String get syncCatGoals => 'الأهداف والمكافآت';

  @override
  String get syncCatReminders => 'التذكيرات والتنبيهات';

  @override
  String get syncCatAlarms => 'المنبّهات';

  @override
  String get syncCatCounter => 'العدّاد وقيمه اليومية';

  @override
  String get syncCatRelationships => 'روابط المهام بمجال «العلاقات»';

  @override
  String get syncCatRules => 'قواعد حدود وقت التطبيقات';

  @override
  String get syncCatPreferences => 'اللغة والمظهر وبطاقات الإحصاءات';

  @override
  String get syncAttachments => 'الملاحظات الصوتية والرسومات';

  @override
  String get syncAttachmentsHint =>
      'فعّل هذا الخيار على كل جهاز من الجهازين المتوافقين على حدة.';

  @override
  String get syncAttachmentsConsent =>
      'ستتم مزامنة الملاحظات الصوتية والرسومات لجميع الأيام المحفوظة، بما فيها الأيام السابقة، مع التعديلات وعمليات الحذف بين الأجهزة التي تم التحقق منها. تبقى المسودات والملفات الأكبر من 5 MiB هنا. لن يؤدي إيقاف المزامنة إلى حذف النسخ المحفوظة.';

  @override
  String get syncAttachmentsLarge => 'ملفات محلية أكبر من 5 MiB';

  @override
  String get syncAttachmentKeep => 'الاحتفاظ بالمرفق';

  @override
  String get syncExcluded =>
      'تبقى الملاحظات والإدخالات الأخرى في مجال «العلاقات» وبيانات الدورة والمسودات والبيانات الصحية وإعدادات الأمان على هذا الجهاز. تتطلب الملاحظات الصوتية والرسومات موافقة منفصلة.';

  @override
  String get syncWaiting => 'بانتظار المزامنة';

  @override
  String get syncSending => 'جارٍ إرسال التغييرات…';

  @override
  String get syncOnline => 'متصل';

  @override
  String get syncRetrying => 'ستُعاد المحاولة تلقائيًا';

  @override
  String get syncLastExchange => 'آخر مزامنة ناجحة';

  @override
  String get syncNever => 'لم تتم أي مزامنة بعد';

  @override
  String get syncQueued => 'منها على الخادم';

  @override
  String get syncExpires => 'أقرب موعد لانتهاء الاحتفاظ';

  @override
  String get syncNoPackets => 'قائمة الانتظار فارغة';

  @override
  String get syncRecovering => 'إعادة التحقق';

  @override
  String get syncFailed => 'تعذّرت المزامنة';

  @override
  String get syncConnectionError =>
      'تحقّق من اتصالك بالإنترنت وإمكانية الوصول إلى الخادم.';

  @override
  String get syncLocalError => 'تعذّر تجهيز التغييرات على هذا الجهاز.';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncServerMissing => 'لم يتم إعداد خادم المزامنة في هذا الإصدار.';

  @override
  String get syncNeedsPeer => 'في انتظار جهاز آخر';

  @override
  String get syncWaitingDelivery => 'بانتظار تأكيد التسليم';

  @override
  String get syncReconcileHint =>
      'انتهت مدة الاحتفاظ. سيعيد Denoti إرسال أحدث التغييرات.';

  @override
  String get supportTitle => 'الدعم';

  @override
  String get supportWrite => 'راسلنا';

  @override
  String get supportIntro =>
      'سيتلقى فريق Denoti رسالتك في محادثة خاصة على Telegram.';

  @override
  String get supportTopic => 'الموضوع';

  @override
  String get supportBug => 'خلل';

  @override
  String get supportIdea => 'فكرة';

  @override
  String get supportQuestion => 'سؤال';

  @override
  String get supportMessage => 'الرسالة';

  @override
  String get supportHint => 'ماذا حدث أو ما الذي يمكننا تحسينه؟';

  @override
  String get supportContact => 'وسيلة التواصل للرد';

  @override
  String get supportContactHint => 'البريد الإلكتروني أو Telegram @username';

  @override
  String get supportNoContact => 'لا يمكننا الرد من دون وسيلة تواصل.';

  @override
  String get supportInvalidContact =>
      'أدخل بريدًا إلكترونيًا صالحًا أو اسم مستخدم بصيغة Telegram @username.';

  @override
  String get supportDevice => 'إرفاق المنصة وإصدار التطبيق';

  @override
  String get supportPrivacyTitle => 'ما نرسله';

  @override
  String get supportScreenshotAdd => 'إضافة لقطة شاشة';

  @override
  String get supportScreenshot => 'لقطة الشاشة';

  @override
  String get supportScreenshotPreview => 'عرض لقطة الشاشة';

  @override
  String get supportScreenshotRemove => 'إزالة لقطة الشاشة';

  @override
  String get supportScreenshotError => 'تعذّر فتح الصورة. اختر صورة أخرى.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'الحد الأقصى للرسالة مع لقطة شاشة هو $limit حرفًا. اختصر النص أو أزل اللقطة.';
  }

  @override
  String get supportPrivacy =>
      'نرفق لقطة الشاشة التي تختارها فقط. أخفِ كلمات المرور ورموز الدخول. لا تُضاف تدويناتك وسجلات الأخطاء تلقائيًا.';

  @override
  String get supportSend => 'إرسال';

  @override
  String get supportSending => 'جارٍ الإرسال…';

  @override
  String get supportSent => 'تم تسليم الرسالة';

  @override
  String get supportThanks => 'شكرًا لمساعدتنا على تحسين Denoti!';

  @override
  String get supportNew => 'رسالة جديدة';

  @override
  String get supportOffline => 'لا يوجد اتصال';

  @override
  String get supportDraftSaved => 'حُفظت المسودة على هذا الجهاز.';

  @override
  String get supportDraftError => 'تعذّر حفظ المسودة على هذا الجهاز.';

  @override
  String get supportUnknown => 'بانتظار التأكيد';

  @override
  String get supportUnknownDetail =>
      'لم نتأكد بعد من وصول الرسالة. تحقّق من حالتها لتجنّب إرسالها مرتين.';

  @override
  String get supportCheck => 'تحقّق من الحالة';

  @override
  String get supportLimited => 'طلبات كثيرة جدًا. حاول مجددًا بعد دقيقة.';

  @override
  String get supportDailyLimit =>
      'يمكنك إرسال 5 طلبات كحد أقصى من هذه الشبكة خلال 24 ساعة. حاول مجددًا لاحقًا.';

  @override
  String get supportUnavailable => 'تعذّر الإرسال. حاول لاحقًا.';

  @override
  String get supportInvalid => 'راجع الرسالة وبيانات التواصل.';

  @override
  String get supportRetry => 'إعادة الإرسال';

  @override
  String get supportNumber => 'رقم الطلب';

  @override
  String get supportReply => 'سنرد عبر وسيلة التواصل التي أدخلتها.';

  @override
  String get supportTeam => 'فريق Denoti';

  @override
  String get supportExplain =>
      'صِف المشكلة أو شاركنا فكرتك. لا تحتاج إلى اشتراك.';

  @override
  String get supportRequired => 'مطلوب';

  @override
  String get supportSyncTitle => 'إذا لم تظهر التغييرات';

  @override
  String get supportSyncOnline =>
      'وصّل الجهازين بالإنترنت وافتح Denoti على كليهما.';

  @override
  String get supportSyncAccount =>
      'تأكد من اختيار ملف Denoti الشخصي نفسه على الجهازين.';

  @override
  String get supportSyncTrust =>
      'تحقّق من أن الجهازين موثوقان وأن مزامنة البيانات المطلوبة مفعّلة.';

  @override
  String get supportMine => 'طلبي';

  @override
  String get supportNotProvided => 'غير محدد';

  @override
  String get supportCheckInfo =>
      'لن يؤدي التحقّق من الحالة إلى إنشاء طلب جديد.';

  @override
  String get supportChecking => 'جارٍ التحقّق…';

  @override
  String get analyticsTitle => 'التحليلات التقنية';

  @override
  String get analyticsLocal => 'يحسب Denoti إحصاءات اليوميات على هذا الجهاز.';

  @override
  String get analyticsReport =>
      'بموافقتك، يتلقى خادم مزامنة Denoti إصدار التطبيق والمنصة وفئة نتيجة المزامنة فقط. لا تشمل التقارير أي تدوينات أو معرّفات.';

  @override
  String get analyticsRetention =>
      'يحتفظ الخادم في الذاكرة بالأعداد الإجمالية فقط ويصفّرها يوميًا عند الساعة 00:00 UTC.';

  @override
  String get analyticsToggle => 'إرسال تقارير تقنية';

  @override
  String get analyticsChoice =>
      'يمكنك إيقاف التقارير من هنا في أي وقت. ستستمر المزامنة في العمل.';

  @override
  String get analyticsUnavailable =>
      'لم يُضبط خادم المزامنة لهذا الإصدار. لا تُرسل أي تقارير.';

  @override
  String get planColor => 'لون المهمة';

  @override
  String get colorAuto => 'تلقائي';

  @override
  String get colorAccent => 'لون التمييز';

  @override
  String get colorLavender => 'لافندر';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorMint => 'نعناعي';

  @override
  String get colorGold => 'ذهبي';

  @override
  String get colorPink => 'وردي';

  @override
  String get backupTitle => 'نسخة احتياطية مشفّرة';

  @override
  String get backupAutomatic => 'النسخ الاحتياطي التلقائي';

  @override
  String get backupAutomaticHint =>
      'يحفظ Denoti نسخة احتياطية منفصلة على هذا الجهاز بعد ٥ دقائق من آخر تغيير.';

  @override
  String get backupAutomaticUnlock =>
      'أنشئ نسخة احتياطية يدوية أو تحقّق منها ليحفظ Denoti المفتاح في سلسلة مفاتيح هذا الجهاز.';

  @override
  String get backupAutomaticActive =>
      'يُستأنف النسخ الاحتياطي تلقائيًا بعد فتح قفل التطبيق أو إعادة تشغيله.';

  @override
  String get backupAutomaticKeyError =>
      'تعذّر الوصول إلى مفتاح النسخة الاحتياطية في سلسلة المفاتيح. تحقّق من النسخة اليدوية مجددًا.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'أُوقف النسخ الاحتياطي التلقائي. افتح قفل سلسلة المفاتيح لإزالة المفتاح المحفوظ.';

  @override
  String get backupAutomaticKeyPending => 'جارٍ التحقّق من سلسلة المفاتيح…';

  @override
  String get backupAutomaticFailed =>
      'تعذّر تحديث النسخة الاحتياطية التلقائية.';

  @override
  String get backupAutomaticExport => 'حفظ النسخة الاحتياطية التلقائية…';

  @override
  String get backupAutomaticLatest => 'آخر نسخة احتياطية على هذا الجهاز';

  @override
  String get backupFolderLatest => 'آخر حفظ في المجلد';

  @override
  String get backupTimeUnknown => 'لا توجد بيانات بعد';

  @override
  String get backupFolder => 'مجلد النسخة الاحتياطية الإضافية';

  @override
  String get backupFolderHint =>
      'يحتفظ Denoti بآخر 7 نسخ احتياطية مشفّرة من هذا الجهاز في المجلد الذي تختاره على الجهاز أو في iCloud Drive.';

  @override
  String get backupFolderChoose => 'اختيار مجلد…';

  @override
  String get backupFolderChange => 'تغيير المجلد…';

  @override
  String get backupFolderRemove => 'إيقاف استخدام المجلد';

  @override
  String get backupFolderError =>
      'تعذر استخدام المجلد. تحقق من الأذونات أو اختر مجلدًا آخر.';

  @override
  String get backupFolderWriteError =>
      'النسخة المحلية آمنة. تعذر حفظ النسخة الإضافية.';

  @override
  String get backupFolderLocal => 'على هذا الجهاز فقط';

  @override
  String get backupAutomaticReadError => 'تعذّر تحميل هذا الإعداد.';

  @override
  String get backupAutomaticError => 'تعذّر حفظ اختيارك. حاول مرة أخرى.';

  @override
  String get backupIntro =>
      'تشمل النسخة الاحتياطية تدويناتك وملاحظاتك الصوتية ورسوماتك. يمكنك إنشاؤها والتحقق منها دون تسجيل الدخول.';

  @override
  String get backupPasswordHint =>
      'استخدم كلمة سر منفصلة من ١٢ حرفًا على الأقل. احتفظ بها في مكان آمن، فلن يتمكن Denoti من استعادتها.';

  @override
  String get backupCreate => 'إنشاء النسخة والتحقق منها';

  @override
  String get backupReplace => 'استبدال النسخة الاحتياطية';

  @override
  String get backupReplacePrompt =>
      'هل تريد استبدال النسخة الاحتياطية السابقة بعد نجاح التحقق من النسخة الجديدة؟';

  @override
  String get backupVerify => 'التحقق من إمكانية الاستعادة';

  @override
  String get backupSuccess =>
      'تم التحقق من إمكانية الاستعادة. لم تتغير تدويناتك.';

  @override
  String get backupCreateError =>
      'تعذّر إنشاء النسخة الاحتياطية والتحقق منها. تحقّق من المساحة المتاحة وحاول مرة أخرى.';

  @override
  String get backupVerifyError =>
      'تحقّق من كلمة السر. قد تكون النسخة الاحتياطية تالفة أو غير متاحة.';

  @override
  String get backupReadError => 'تعذّر التحقق من وجود نسخة احتياطية.';

  @override
  String get backupTooLarge =>
      'حجم يومياتك أكبر من أن يسمح بإنشاء نسخة احتياطية على هذا الجهاز.';

  @override
  String get backupExport => 'حفظ الملف…';

  @override
  String get backupExportHint =>
      'سيحتوي الملف على بياناتك كما كانت عند إنشاء النسخة الاحتياطية. ستحتاج إلى كلمة سر النسخة الاحتياطية لفتحه.';

  @override
  String get backupExportSuccess => 'تم حفظ الملف المشفّر.';

  @override
  String get backupExportError =>
      'تعذّر حفظ الملف. تحقّق من مساحة التخزين المتاحة أو اختر مجلدًا آخر.';

  @override
  String get backupExportStale =>
      'تغيّرت النسخة الاحتياطية المحلية أو لم تعد متاحة. حدّث البيانات وحاول مجددًا.';

  @override
  String get backupImport => 'استعادة من ملف…';

  @override
  String get backupImportHint =>
      'أدخل كلمة سر النسخة الاحتياطية المحددة للتحقق منها دون تغيير يومياتك.';

  @override
  String get backupImportCheck => 'التحقق من الملف';

  @override
  String get backupImportPreview => 'معاينة';

  @override
  String get backupImportDate => 'تاريخ تعديل الملف';

  @override
  String get backupImportAttachments => 'المرفقات';

  @override
  String get backupImportWarning =>
      'ستحلّ بيانات النسخة الاحتياطية محلّ يومياتك الحالية عند الاستعادة. ستفقد أي تغييرات لا تتضمنها النسخة الاحتياطية.';

  @override
  String get backupImportReadError =>
      'تعذّر فتح الملف. اختر نسخة احتياطية بتنسيق .denoti يمكنك الوصول إليها.';

  @override
  String get backupImportIncompatible =>
      'لا يدعم هذا الإصدار من Denoti تنسيق هذه النسخة الاحتياطية أو بنية بياناتها.';

  @override
  String get backupImportTooLarge =>
      'يتجاوز حجم الملف الحد الأقصى المسموح به للنسخة الاحتياطية.';

  @override
  String get backupRestore => 'استعادة اليوميات…';

  @override
  String get backupRestoreConfirm => 'استبدال اليوميات';

  @override
  String get backupRestoreHint =>
      'أدخل كلمة سر هذه النسخة الاحتياطية مرة أخرى لتأكيد الاستبدال. ستتوقف المزامنة على هذا الجهاز. إذا حدث خطأ، ستبقى بياناتك الحالية محفوظة.';

  @override
  String get backupRestoreProgress => 'جارٍ استعادة اليوميات…';

  @override
  String get backupRestoreSuccess =>
      'تمت استعادة اليوميات. المزامنة متوقفة على هذا الجهاز.';

  @override
  String get backupRestoreError =>
      'تعذرت استعادة اليوميات. بقيت بياناتك الحالية محفوظة.';

  @override
  String get backupRestorePasswordError =>
      'كلمة سر النسخة الاحتياطية غير صحيحة. حاول مرة أخرى.';

  @override
  String get backupRestoreWarning =>
      'ستُحذف التغييرات التي لم تُرسل من قائمة الانتظار. ستبقى التدوينات المستعادة على هذا الجهاز حتى تُعيد تفعيل المزامنة.';

  @override
  String get backupRestoreAlarms => 'سيتم إيقاف المنبّهات المستعادة مؤقتًا.';

  @override
  String get start => 'ابدأ';

  @override
  String get storage => 'تخزين البيانات';

  @override
  String get close => 'إغلاق';

  @override
  String get macFree => 'على جهاز Mac · مجانًا';

  @override
  String get phoneFree => 'على هاتفك · مجانًا';

  @override
  String get offline =>
      'اكتب دون اتصال بالإنترنت. تُحفظ تدويناتك على هذا الجهاز.';

  @override
  String get comingPrice => 'قريبًا · 5 دولارات أمريكية شهريًا';

  @override
  String get planDetails => 'ستحتاج إلى اشتراك فقط لمزامنة يومياتك بين أجهزتك.';

  @override
  String get goJournal => 'فتح اليوميات';

  @override
  String get day => 'اليوم';

  @override
  String get calendar => 'التقويم';

  @override
  String get plans => 'الخطط';

  @override
  String get tasks => 'المهام';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get alarms => 'المنبّهات';

  @override
  String get alarm => 'منبّه';

  @override
  String get alarmAdd => 'إضافة منبّه';

  @override
  String get alarmNew => 'منبّه جديد';

  @override
  String get alarmEdit => 'تعديل المنبّه';

  @override
  String get alarmDelete => 'حذف المنبّه';

  @override
  String get alarmRemoveHint => 'سيُحذف هذا المنبّه ويُلغى أي رنين مؤجّل له.';

  @override
  String get alarmName => 'اسم المنبّه';

  @override
  String get alarmWake => 'الاستيقاظ';

  @override
  String get alarmNext => 'الرنين التالي';

  @override
  String get alarmEmpty => 'لا توجد منبّهات بعد';

  @override
  String get alarmNoNext => 'لا توجد منبّهات مجدولة';

  @override
  String get alarmSnooze => 'غفوة لمدة ١٠ دقائق';

  @override
  String get alarmStop => 'إيقاف';

  @override
  String get alarmSnoozed => 'غفوة';

  @override
  String get alarmRinging => 'حان الوقت';

  @override
  String get alarmTest => 'اختبار الصوت';

  @override
  String get alarmPermission => 'السماح بالمنبّهات';

  @override
  String get alarmDenied =>
      'المنبّهات متوقفة في إعدادات النظام. تم حفظ الجدول.';

  @override
  String get alarmFallback =>
      'لا يدعم هذا الجهاز سوى التذكيرات العادية. يعتمد الصوت على إعدادات الإشعارات ونمط التركيز.';

  @override
  String get alarmLimit =>
      'تعذّرت جدولة بعض المنبّهات. أوقف المنبّهات غير المستخدمة أو قلّص مدة الجدول.';

  @override
  String get alarmPast => 'اختر وقتًا لاحقًا أو غيّر إعدادات التكرار.';

  @override
  String get alarmDevice => 'جهاز المنبّه';

  @override
  String get alarmDeviceHint =>
      'افتح Denoti على الجهاز المحدد لتلقّي الجدول والسماح بالمنبّهات.';

  @override
  String get alarmSignal => 'وقت الرنين';

  @override
  String get alarmEnabled => 'مفعّل';

  @override
  String get alarmDisabled => 'متوقف';

  @override
  String get alarmUnavailable =>
      'تعذّر ضبط المنبّه. تحقّق من الأذونات وحاول مجددًا.';

  @override
  String get alarmHorizon =>
      'للجداول المعقدة، يضبط Denoti المنبّهات الأقرب مسبقًا. افتح التطبيق بانتظام لجدولة المنبّهات التالية.';

  @override
  String get alarmUsage =>
      'يستخدم Denoti المنبّهات لتنبيهك في الوقت الذي تختاره، حتى عندما تكون الشاشة مقفلة.';

  @override
  String get alarmPreview => 'معاينة';

  @override
  String get alarmCancelSnooze => 'إلغاء الغفوة';

  @override
  String get alarmCheck => 'معاينة المنبّه';

  @override
  String get alarmMacNotice =>
      'يستخدم Mac الإشعارات. يعتمد الصوت على إعدادات الإشعارات ونمط التركيز. قد لا يصدر صوت في وضع السكون.';

  @override
  String get alarmHaptics => 'الاهتزاز';

  @override
  String get alarmHapticsSystem => 'يتحكم فيه iOS';

  @override
  String get alarmTrial => 'تنبيه تجريبي';

  @override
  String get alarmTrialAction => 'جدولة تنبيه تجريبي';

  @override
  String get alarmTrialHint =>
      'احفظ لجدولة تنبيه فعلي لمرة واحدة. قد يرنّ حتى في النمط الصامت.';

  @override
  String get alarmTrialFallback => 'احفظ لجدولة إشعار تجريبي واحد.';

  @override
  String get alarmSoundFallback =>
      'الصوت غير متاح. سيُستخدم صوت النظام بدلاً منه.';

  @override
  String get newReminder => 'تذكير جديد';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get addReminder => 'إضافة تذكير';

  @override
  String get createReminder => 'إنشاء تذكير';

  @override
  String get deleteReminder => 'حذف التذكير';

  @override
  String get deleteReminderHint => 'سيُحذف هذا التذكير وجميع إشعاراته القادمة.';

  @override
  String get reminderText => 'نص التذكير';

  @override
  String get reminderPlaceholder => 'مثلًا، ريّ النباتات';

  @override
  String get reminderTimes => 'أوقات الإشعارات';

  @override
  String get reminderTimeHint =>
      'حتى ثلاث مرات يوميًا. يُحتسب كل إشعار على حدة.';

  @override
  String get addTime => 'إضافة وقت';

  @override
  String get removeTime => 'إزالة الوقت';

  @override
  String get duplicateTime => 'سبق اختيار هذا الوقت';

  @override
  String get noReminderTimes =>
      'مضت كل أوقات الإشعارات. غيّر الوقت أو التاريخ.';

  @override
  String get activeReminders => 'النشطة';

  @override
  String get taskReminders => 'تذكيرات المهام';

  @override
  String get noReminders => 'لا توجد تذكيرات بعد';

  @override
  String get noRemindersHint =>
      'اختر الأيام والأوقات التي تريد تلقّي الإشعارات فيها.';

  @override
  String get pauseReminder => 'إيقاف مؤقت';

  @override
  String get resumeReminder => 'استئناف';

  @override
  String get paused => 'متوقف مؤقتًا';

  @override
  String get active => 'نشط';

  @override
  String get ended => 'انتهى';

  @override
  String get nextAlert => 'الإشعار التالي';

  @override
  String get alertSound => 'الصوت';

  @override
  String get alertSounds => 'أصوات الإشعارات';

  @override
  String get alerts => 'الإشعارات';

  @override
  String get alertOff => 'بلا إشعار';

  @override
  String get alertAtStart => 'عند البدء';

  @override
  String get alertBefore => 'قبل البدء';

  @override
  String get alertDenied => 'الإشعارات معطّلة. اسمح بها في إعدادات النظام.';

  @override
  String get alertFailed => 'تعذّر تحديث الإشعارات. حاول مرة أخرى.';

  @override
  String get enableAlerts => 'تفعيل الإشعارات';

  @override
  String get alertEnabled => 'الإشعارات مسموح بها';

  @override
  String get alertHorizon =>
      'يجدول Denoti ما يصل إلى ٦٠ إشعارًا قادمًا. افتح التطبيق لتحديث الجدول.';

  @override
  String get soundSystem => 'صوت النظام';

  @override
  String get soundSilent => 'صامت';

  @override
  String get soundInherit => 'افتراضي';

  @override
  String get soundDew => 'قطرة';

  @override
  String get soundOrbit => 'نغمات هادئة';

  @override
  String get soundChime => 'الرنين';

  @override
  String get soundTide => 'المدّ';

  @override
  String get soundAdd => 'استيراد صوت';

  @override
  String get soundBuiltIn => 'أصوات مدمجة';

  @override
  String get soundCustom => 'أصواتي';

  @override
  String get soundPreview => 'استماع';

  @override
  String get soundRemove => 'حذف الصوت';

  @override
  String get soundRemoveHint =>
      'ستعود العناصر التي تستخدم هذا الصوت إلى إعداداتها الافتراضية.';

  @override
  String get soundInvalid => 'تعذّر فتح الصوت. اختر ملفًا صوتيًا آخر.';

  @override
  String get soundLimit => 'اختر ملفًا صوتيًا تقلّ مدته عن ٣٠ ثانية.';

  @override
  String get soundGroups => 'أنواع الإشعارات';

  @override
  String get soundAreaHint =>
      'لصوت الجانب أولوية على صوت المجموعة. يمكنك أيضًا اختيار صوت خاص لكل تذكير.';

  @override
  String get soundImportHint =>
      'يجب أن تقلّ مدة الصوت عن ٣٠ ثانية. يُحفظ الملف على هذا الجهاز.';

  @override
  String get reminderLabel => 'تذكير';

  @override
  String get planAdd => 'إضافة مهمة';

  @override
  String get planNew => 'مهمة جديدة';

  @override
  String get planCreate => 'إنشاء مهمة';

  @override
  String get planNameHint => 'مثلًا، المشي على ضفة النهر';

  @override
  String get planEdit => 'تعديل المهمة';

  @override
  String get planRemove => 'حذف المهمة';

  @override
  String get planRemoveConfirm => 'هل تريد حذف المهمة؟';

  @override
  String get planOnlyThis => 'هذه المرة فقط';

  @override
  String get planFollowing => 'هذه المرة وكل ما يليها';

  @override
  String get planOnce => 'مرة واحدة';

  @override
  String get planDaily => 'يوميًا';

  @override
  String get planWeekly => 'أيام محددة';

  @override
  String get planWeekdays => 'أيام العمل';

  @override
  String get planRepeat => 'التكرار';

  @override
  String get planChooseDays => 'اختر يومًا واحدًا على الأقل من أيام الأسبوع';

  @override
  String get planNoArea => 'بلا جانب محدد';

  @override
  String get planDate => 'التاريخ';

  @override
  String get planTime => 'الوقت';

  @override
  String get planPending => 'مجدولة';

  @override
  String get planCompleted => 'مكتملة';

  @override
  String get planEmpty => 'لا توجد مهام لهذا اليوم';

  @override
  String get planNext => 'التكرار التالي';

  @override
  String get planPrevWeek => 'الأسبوع السابق';

  @override
  String get planNextWeek => 'الأسبوع التالي';

  @override
  String get planError => 'تعذّر حفظ التغييرات. حاول مرة أخرى.';

  @override
  String get planUndo => 'التراجع عن إكمال المهمة';

  @override
  String get planCheck => 'وضع علامة على المهمة كمكتملة';

  @override
  String get planAllDone => 'اكتملت جميع المهام';

  @override
  String get planOnceHint => 'لن تتكرر المهمة بعد إكمالها.';

  @override
  String get planDailyHint => 'ستظهر المهمة كل يوم.';

  @override
  String get planScope => 'ما الذي تريد تعديله؟';

  @override
  String get planSeriesHint => 'لن تتغير الأيام السابقة.';

  @override
  String get repeatNone => 'بلا تكرار';

  @override
  String get repeatWeekends => 'عطلة نهاية الأسبوع';

  @override
  String get repeatWeekly => 'أسبوعيًا';

  @override
  String get repeatMonthly => 'شهريًا';

  @override
  String get repeatYearly => 'سنويًا';

  @override
  String get repeatCustom => 'جدول مخصص';

  @override
  String get repeatCustomHint => 'الفاصل الزمني وأيام الأسبوع أو الشهر';

  @override
  String get repeatApply => 'تطبيق';

  @override
  String get repeatEnd => 'انتهاء التكرار';

  @override
  String get repeatNever => 'أبدًا';

  @override
  String get repeatUnlimited => 'بلا تاريخ انتهاء';

  @override
  String get repeatUntil => 'في تاريخ محدد';

  @override
  String get repeatCount => 'بعد عدد محدد من المرات';

  @override
  String get repeatCountHint => 'يُحتسب كل تكرار على حدة.';

  @override
  String get repeatInclusive => 'يشمل هذا التاريخ';

  @override
  String get repeatEndTitle => 'متى يتوقف التكرار؟';

  @override
  String get repeatDays => 'أيام';

  @override
  String get repeatWeeks => 'أسابيع';

  @override
  String get repeatMonths => 'أشهر';

  @override
  String get repeatYears => 'سنوات';

  @override
  String get repeatDayUnit => 'يوم';

  @override
  String get repeatWeekUnit => 'أسبوع';

  @override
  String get repeatMonthUnit => 'شهر';

  @override
  String get repeatYearUnit => 'سنة';

  @override
  String get repeatEvery => 'تكرار كل';

  @override
  String get repeatOnDays => 'أيام الأسبوع';

  @override
  String get repeatByDate => 'حسب التاريخ';

  @override
  String get repeatByWeekday => 'حسب يوم الأسبوع';

  @override
  String get repeatOrdinal => 'الأسبوع من الشهر';

  @override
  String get repeatFirst => 'الأول';

  @override
  String get repeatSecond => 'الثاني';

  @override
  String get repeatThird => 'الثالث';

  @override
  String get repeatFourth => 'الرابع';

  @override
  String get repeatLast => 'الأخير';

  @override
  String get repeatDayOfMonth => 'اليوم من الشهر';

  @override
  String get repeatSchedule => 'الجدول';

  @override
  String get repeatNoDates =>
      'لا توجد تواريخ تطابق هذا الجدول. غيّر نمط التكرار أو تاريخ الانتهاء.';

  @override
  String get repeatMonday => 'يبدأ الأسبوع يوم الاثنين.';

  @override
  String get repeatUpcoming => 'التواريخ القادمة';

  @override
  String get repeatShortMonth =>
      'إذا لم يكن اليوم المحدد موجودًا في أحد الأشهر، فستقع المهمة في آخر يوم من الشهر. وتظل التكرارات التالية مرتبطة باليوم الأصلي.';

  @override
  String repeatEveryDays(String value) {
    return 'كل $value أيام';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'كل $value أسابيع';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'كل $value أشهر';
  }

  @override
  String repeatEveryYears(String value) {
    return 'كل $value سنوات';
  }

  @override
  String repeatOnDate(String value) {
    return 'اليوم $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'حتى $value شاملًا';
  }

  @override
  String repeatAfter(String value) {
    return 'عدد التكرارات $value';
  }

  @override
  String get stats => 'الإحصاءات';

  @override
  String get apps => 'التطبيقات';

  @override
  String get usageDevices => 'حسب الجهاز';

  @override
  String get usagePhone => 'الهاتف';

  @override
  String get usageComputer => 'الكمبيوتر';

  @override
  String get usageSum => 'إجمالي الوقت على الأجهزة';

  @override
  String get usageSumHint =>
      'عند استخدام أكثر من جهاز في الوقت نفسه، يُحسب وقت كل جهاز على حدة. لكل جهاز حدوده الخاصة.';

  @override
  String get usageShare => 'مشاركة الإجماليات اليومية';

  @override
  String get usageShareHint =>
      'تقتصر المشاركة على إجمالي الوقت اليومي ونوع الجهاز دون أسماء التطبيقات. عند إيقاف المشاركة، تُزال الإجماليات في المزامنة التالية.';

  @override
  String get usageManual => 'إدخال إجمالي وقت اليوم';

  @override
  String get usageManualSource => 'أُدخل يدويًا';

  @override
  String get usageAppleHint =>
      'تعرض Apple مدة استخدام الجهاز في تقرير النظام فقط. لعرض وقت استخدام iPhone على الكمبيوتر، أدخل الإجمالي اليومي يدويًا.';

  @override
  String get usageWaiting => 'فعّل مشاركة الإجماليات على كلا الجهازين.';

  @override
  String get usageNoSource => 'لم يرسل الجهاز بيانات لهذه الفترة.';

  @override
  String get usageUpdated => 'آخر تحديث';

  @override
  String get usageInvalid => 'أدخل مدة بين 0 و24 ساعة.';

  @override
  String get usageNotConnected =>
      'لمشاركة الإجماليات، فعّل مزامنة Denoti على كلا الجهازين.';

  @override
  String get usageUpgrade =>
      'يجب أن يدعم الخادم وكلا الجهازين مشاركة الإجماليات.';

  @override
  String get usagePartial => 'تُحتسب فقط الأيام التي تتوفر لها بيانات.';

  @override
  String get usageClear => 'إزالة إجمالي اليوم';

  @override
  String get usageDeviceLocal => 'هذا الجهاز';

  @override
  String get usageAutomatic => 'تلقائي';

  @override
  String get usageOff => 'تتبّع الوقت متوقف';

  @override
  String get appTimeTitle => 'وقت استخدام التطبيقات';

  @override
  String get appTimeEmpty => 'لا توجد بيانات لهذه الفترة بعد';

  @override
  String get appTimeUnavailable => 'التتبع التلقائي غير متاح في هذا الإصدار.';

  @override
  String get appTimePermission => 'هل تسمح بتتبع الوقت؟';

  @override
  String get appTimeConsent =>
      'اسمح لتطبيق Denoti بالوصول إلى «مدة استخدام الجهاز». يمكنك إلغاء الإذن في إعدادات النظام.';

  @override
  String get appTimeAndroidConsent =>
      'اسمح لتطبيق Denoti بالوصول إلى إحصاءات الاستخدام في إعدادات Android. تبقى بيانات كل تطبيق على هذا الجهاز. لا يُشارك إجمالي الوقت اليومي إلا بموافقتك.';

  @override
  String get appTimeAndroidSettings => 'فتح الإعدادات';

  @override
  String get appTimeAndroidAlerts =>
      'سيظلّ التطبيق متاحًا. قد يتأخّر Android في إرسال الإشعارات.';

  @override
  String get appTimeAndroidTask =>
      'يشمل التقرير كل الوقت الذي تقضيه في التطبيق. يعمل مؤقّت المهمة بشكل مستقلّ.';

  @override
  String get appTimeAllow => 'السماح بالوصول';

  @override
  String get appTimeDenied =>
      'الوصول إلى «مدة استخدام الجهاز» معطّل. راجع إعدادات النظام.';

  @override
  String get appTimeCheck => 'تحقق من الوصول';

  @override
  String get appTimeAppleGuide =>
      'افتح «مدة استخدام الجهاز» في الإعدادات وفعّل «نشاط التطبيقات والمواقع الإلكترونية». يسجل النظام الوقت حتى عندما يكون Denoti مغلقًا.';

  @override
  String get appTimePrivacy => 'لا يقرأ Denoti محتوى الشاشة.';

  @override
  String get appTimeTracking => 'تتبّع الوقت';

  @override
  String get appTimeTrackingHint =>
      'عند تفعيل التتبّع، يحسب Denoti الوقت الذي تقضيه في التطبيق النشط ما دام Denoti قيد التشغيل. تبقى بيانات كل تطبيق على هذا الجهاز. لا يُشارك إجمالي الوقت اليومي إلا بموافقتك.';

  @override
  String get appTimeDesktopHint =>
      'يحسب Denoti أثناء تشغيله الوقت الذي تقضيه في التطبيق النشط. تبقى بيانات كل تطبيق على هذا الجهاز. لا يُشارك إجمالي الوقت اليومي إلا بموافقتك.';

  @override
  String get appTimeWayland =>
      'لا يستطيع Denoti تحديد التطبيق النشط في جلسة Wayland هذه. يمكنك استخدام مؤقّت المهام أو الانتقال إلى جلسة X11.';

  @override
  String get appTimeIdle => 'يتوقف التتبّع مؤقتًا بعد 5 دقائق من عدم النشاط.';

  @override
  String get appTimeWaiting => 'استخدم تطبيقًا آخر لبضع ثوانٍ، ثم عُد إلى هنا.';

  @override
  String get appTimeError => 'تعذّر تحديث تتبّع الوقت. حاول مرة أخرى.';

  @override
  String get appTimeManual =>
      'لتتبع الوقت يدويًا، شغّل المؤقّت في إحدى المهام.';

  @override
  String get appTimeTasks => 'الانتقال إلى المهام';

  @override
  String get appTimeLink => 'الربط باليوميات';

  @override
  String get appTimeByArea => 'حسب الجانب';

  @override
  String get appTimeUnlinked => 'بلا ارتباط';

  @override
  String get appTimeAutomatic =>
      'يُحتسب وقت استخدام التطبيق بالكامل ضمن الجانب المختار.';

  @override
  String get appTimeDuringTask =>
      'يُحتسب وقت استخدام التطبيق فقط أثناء تشغيل مؤقّت المهمة المختارة أو إحدى مهامها الفرعية. لا يؤثّر ذلك في المؤقّت نفسه.';

  @override
  String get appTimeSelectApps => 'اختيار التطبيقات';

  @override
  String get appTimeFilterHint =>
      'اختر تطبيقات منفردة من دون فئات أو مواقع ويب. يعرض التقرير إجمالي وقت استخدامها بشكل منفصل عن المؤقّت.';

  @override
  String get appTimeNoTask => 'بلا مهمة';

  @override
  String get appTimeLinkError => 'تعذّر تعديل الربط. حاول مرة أخرى.';

  @override
  String get appTimeAllApps => 'كل التطبيقات';

  @override
  String get appRules => 'القواعد المشتركة';

  @override
  String get appRuleName => 'اسم القاعدة';

  @override
  String get appRuleCreate => 'إنشاء قاعدة مشتركة';

  @override
  String get appRuleUse => 'تطبيق القاعدة';

  @override
  String get appRulesHint =>
      'تتم مزامنة اسم القاعدة والحد الزمني والتذكيرات والربط باليوميات بين الأجهزة التي تم التحقق منها. اختر التطبيق على كل جهاز على حدة. يبقى وقت الاستخدام وإعدادات الحظر على الجهاز نفسه.';

  @override
  String get appRuleStop => 'إلغاء ربط التطبيق';

  @override
  String get appRuleStopHint => 'ستبقى الإعدادات الحالية على هذا الجهاز.';

  @override
  String get appRuleDelete => 'هل تريد حذف القاعدة من جميع الأجهزة؟';

  @override
  String get appRulePending => 'مراجعة التغييرات';

  @override
  String get appRulesUpdate =>
      'لمشاركة القواعد، حدّث Denoti على كلا الجهازين وعلى الخادم.';

  @override
  String get appRulesOffline => 'فعّل مزامنة اليوميات لمشاركة القواعد.';

  @override
  String get appRulePrivate => 'لا يمكن مشاركة هذا الربط مع الأجهزة الأخرى.';

  @override
  String get appLimits => 'حدود الوقت';

  @override
  String get appLimit => 'حدّ الوقت';

  @override
  String get appLimitAdd => 'إضافة حدّ';

  @override
  String get appLimitRemove => 'إزالة الحدّ';

  @override
  String get appLimitDaily => 'يوميًا';

  @override
  String get appLimitWeekly => 'أسبوعيًا';

  @override
  String get appLimitMonthly => 'شهريًا';

  @override
  String get appLimitCustom => 'فترة مخصّصة';

  @override
  String get appLimitGoal => 'هدف الفترة';

  @override
  String get appLimitLeft => 'الوقت المتبقي';

  @override
  String get appLimitReached => 'بلغت الحدّ';

  @override
  String get appLimitOver => 'الوقت الزائد';

  @override
  String get appLimitUpcoming => 'لم تبدأ بعد';

  @override
  String get appLimitEnded => 'انتهت الفترة';

  @override
  String get appLimitUsed => 'الوقت المستهلك';

  @override
  String get appLimitHint =>
      'يوضّح الحدّ مدّة استخدامك للتطبيق خلال الفترة المحدّدة. سيظلّ التطبيق متاحًا.';

  @override
  String get appLimitSelect =>
      'اختر تطبيقًا واحدًا من دون تحديد فئات أو مواقع ويب.';

  @override
  String get appLimitError => 'تعذّر تحديث الحدود. حاول مرة أخرى.';

  @override
  String get appLimitMax => 'الحدّ الأقصى';

  @override
  String get appLimitAtEnd => 'عند بلوغ الحدّ';

  @override
  String get appLimitNotifyHint =>
      'سنُعلمك عند انتهاء الوقت. يمكنك أيضًا تلقّي تنبيه مسبق.';

  @override
  String appLimitWarning(int minutes) {
    return 'الوقت المتبقي حتى بلوغ الحدّ هو $minutes د.';
  }

  @override
  String get appLimitRestrict => 'تقييد الوصول';

  @override
  String get appLimitRestricted => 'الوصول مقيّد';

  @override
  String appLimitRestore(String date) {
    return 'سيتاح الوصول مجددًا يوم $date عند منتصف الليل.';
  }

  @override
  String get appLimitRestrictHint =>
      'عند نفاد الوقت، ستقيّد ميزة «مدة استخدام الجهاز» الوصول إلى التطبيق.';

  @override
  String get appLimitAlertsOnly => 'إشعارات فقط';

  @override
  String get appLimitRestrictError =>
      'تعذّر إعداد التقييد. تحقّق من الإذن بالوصول إلى «مدة استخدام الجهاز» وحاول مرة أخرى.';

  @override
  String get appLimitGoalHint =>
      'للفترات التي تتجاوز 7 أيام، يتيح هذا الجهاز عرض وقت الاستخدام فقط من دون إشعارات أو حظر للتطبيق.';

  @override
  String get appLimitMonitorError =>
      'تعذّر تفعيل الإشعارات لهذا الحدّ. حاول إيقاف حدّ آخر أو تغيير الفترة.';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsJournal => 'يومياتي';

  @override
  String get settingsData => 'بياناتي';

  @override
  String get settingsOffline => 'يعمل دون إنترنت';

  @override
  String get settingsOn => 'مفعّل';

  @override
  String get settingsOff => 'متوقف';

  @override
  String get settingsVisibleAreas => 'في اليوميات';

  @override
  String get settingsCustomSounds => 'الأصوات المعدّلة';

  @override
  String get settingsSystemSounds => 'أصوات النظام';

  @override
  String get settingsSync => 'المزامنة';

  @override
  String get settingsSoon => 'قريبًا';

  @override
  String get settingsFree => 'مجانًا';

  @override
  String get settingsNow => 'الآن';

  @override
  String get settingsPrice => '5 دولارات أمريكية شهريًا';

  @override
  String get settingsPhone => 'على هاتفك';

  @override
  String get settingsMac => 'على جهاز Mac';

  @override
  String get settingsSyncInfo =>
      'يتلقّى Denoti التغييرات تلقائيًا عند فتحه حتى لو كان الجهاز الآخر غير متصل بالإنترنت.';

  @override
  String get protectTitle => 'حماية التطبيق';

  @override
  String get protectEnabled => 'اليوميات محمية';

  @override
  String get protectDisabled => 'الدخول دون كلمة سر';

  @override
  String get protectIntro =>
      'أنشئ كلمة سر لتتمكّن وحدك من فتح يومياتك على هذا الجهاز.';

  @override
  String get protectLocal => 'كلمة السر خاصة بهذا الجهاز.';

  @override
  String get protectUnlocking => 'فتح القفل';

  @override
  String get protectAppPassword => 'كلمة سر التطبيق';

  @override
  String get protectPassword => 'كلمة السر';

  @override
  String get protectCreate => 'إنشاء كلمة سر';

  @override
  String get protectChange => 'تغيير كلمة السر';

  @override
  String get protectDisable => 'إيقاف الحماية';

  @override
  String get protectDisableHint =>
      'بعد إيقاف الحماية، يمكن فتح اليوميات دون كلمة سر.';

  @override
  String get protectBioHint => 'بدلًا من إدخال كلمة السر';

  @override
  String get protectBioUnavailable =>
      'المصادقة البيومترية غير متاحة. استخدم كلمة السر.';

  @override
  String get protectBioReason => 'أكّد هويتك لفتح يومياتك في Denoti.';

  @override
  String get protectConfirm => 'تأكيد الهوية';

  @override
  String get protectAuto => 'القفل التلقائي';

  @override
  String get protectWhen => 'متى تُقفل اليوميات بعد مغادرة التطبيق؟';

  @override
  String get protectNow => 'فورًا';

  @override
  String get protectOne => 'بعد دقيقة';

  @override
  String get protectFive => 'بعد ٥ دقائق';

  @override
  String get protectLock => 'القفل الآن';

  @override
  String get protectNew => 'كلمة سر جديدة';

  @override
  String get protectHeading => 'كلمة سر اليوميات';

  @override
  String get protectCurrent => 'كلمة السر الحالية';

  @override
  String get protectRepeat => 'أعد إدخال كلمة السر';

  @override
  String get protectMinimum => '٨ أحرف على الأقل';

  @override
  String get protectMatches => 'كلمتا السر متطابقتان';

  @override
  String get protectMismatch => 'كلمتا السر غير متطابقتين';

  @override
  String get protectSave => 'حفظ كلمة السر';

  @override
  String get protectSaved => 'تم حفظ كلمة السر';

  @override
  String get protectChanged => 'تم تغيير كلمة السر';

  @override
  String get protectNext =>
      'أدخل كلمة السر الجديدة عند الدخول في المرة القادمة.';

  @override
  String get protectCheck => 'تجربة القفل';

  @override
  String get protectCheckHint => 'اقفل يومياتك الآن لرؤية شاشة الدخول.';

  @override
  String get protectLocked => 'اليوميات مقفلة';

  @override
  String get protectEnter => 'أدخل كلمة سر التطبيق.';

  @override
  String get protectOpen => 'فتح اليوميات';

  @override
  String get protectInvalid => 'كلمة السر غير صحيحة. حاول مرة أخرى.';

  @override
  String get protectWait =>
      'محاولات كثيرة جدًا. انتظر بضع دقائق أو استعد إمكانية الدخول.';

  @override
  String get protectForgot => 'نسيت كلمة السر؟';

  @override
  String get protectRecover => 'استعادة إمكانية الدخول';

  @override
  String get protectRecoveryHint =>
      'يمكن إعادة تعيين كلمة السر عبر التحقق من الهوية في النظام. يستطيع أي شخص يعرف رمز دخول الجهاز أو كلمة سره إجراء ذلك.';

  @override
  String get protectRecoveryReason => 'أكّد هويتك لإعادة تعيين كلمة سر Denoti.';

  @override
  String get protectRecoveryFailed =>
      'تعذّر التحقق من هويتك. راجع إعدادات أمان الجهاز.';

  @override
  String get protectError => 'تعذّر التحقق من حالة الحماية. حاول مرة أخرى.';

  @override
  String get protectShow => 'إظهار كلمة السر';

  @override
  String get protectHide => 'إخفاء كلمة السر';

  @override
  String get protectBiometrics => 'المصادقة البيومترية';

  @override
  String protectBiometricLogin(String method) {
    return 'الدخول باستخدام $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'أدخل كلمة سر التطبيق أو استخدم $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'عند الدخول في المرة القادمة، أدخل كلمة السر الجديدة أو استخدم $method.';
  }

  @override
  String get myDay => 'يومي';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get moodTitle => 'كيف كان يومك؟';

  @override
  String get mood1 => 'سيئ جدًا';

  @override
  String get mood2 => 'سيئ';

  @override
  String get mood3 => 'عادي';

  @override
  String get mood4 => 'جيد';

  @override
  String get mood5 => 'رائع';

  @override
  String get note => 'ملاحظتي';

  @override
  String get noteHint => 'ما الذي لفت انتباهك اليوم؟';

  @override
  String get save => 'حفظ';

  @override
  String get saveError => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get readError =>
      'تعذّرت قراءة تدويناتك. لا تزال محفوظة على هذا الجهاز.';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get themeTitle => 'مظهر التطبيق';

  @override
  String get themeLocalOnly => 'السمة على هذا الجهاز فقط';

  @override
  String get themeLocalHint => 'أوقف هذا الخيار لاستعادة أحدث سمة للحساب.';

  @override
  String get themeSharedHint =>
      'السمة مشتركة حاليًا. فعّل هذا الخيار للاحتفاظ بالسمة الحالية هنا.';

  @override
  String get themeOrbit => 'المدار';

  @override
  String get themePorcelain => 'الخزف';

  @override
  String get themeShchedryk => 'شتشيدريك';

  @override
  String get themeAfterglow => 'وهج الغروب';

  @override
  String get themeMatcha => 'ماتشا';

  @override
  String get themeStandard => 'أساسية';

  @override
  String get themeHoliday => 'الأعياد';

  @override
  String themeBase(String name) {
    return 'السمة الأساسية · $name';
  }

  @override
  String themeActive(String name) {
    return 'الآن · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'تعود سمة «$name» في $date';
  }

  @override
  String themeUntil(String date) {
    return 'حتى نهاية $date';
  }

  @override
  String get holidayEnabled => 'تغيير السمة في الأعياد';

  @override
  String get holidayHint => 'من 7 أيام قبل العيد حتى 7 أيام بعده';

  @override
  String get holidayCalendar => 'تقويم الأعياد';

  @override
  String get holidayAutomatic => 'تلقائي';

  @override
  String get holidayInternational => 'الأعياد الدولية';

  @override
  String holidayDeviceRegion(String name) {
    return 'منطقة الجهاز · $name';
  }

  @override
  String get holidayLanguageHint => 'لن تتغير لغة التطبيق';

  @override
  String get holidayRegionSearch => 'البلد أو المنطقة';

  @override
  String get holidayRegions => 'البلدان والمناطق';

  @override
  String get holidayNow => 'الآن';

  @override
  String get holidayUpNext => 'السمة التالية';

  @override
  String holidayFrom(String date, String name) {
    return 'بدءًا من $date — $name';
  }

  @override
  String get holidayPreview => 'معاينة';

  @override
  String get holidayPreviewAction => 'معاينة السمة';

  @override
  String get holidayPreviewTitle => 'معاينة السمات';

  @override
  String get holidayBrowse => 'كل الأعياد';

  @override
  String get holidayCatalog => 'سمات الأعياد';

  @override
  String get holidayPreviewHint => 'المعاينة لا تغيّر السمة الأساسية';

  @override
  String get holidaySearch => 'اسم العيد';

  @override
  String get holidayEndPreview => 'إنهاء المعاينة';

  @override
  String get holidayDisable => 'إيقاف سمات الأعياد';

  @override
  String get holidayEmpty => 'لا توجد سمات للأعياد بعد';

  @override
  String get holidayEmptyHint =>
      'عند توفّر أولى السمات، ستتمكن من تفعيل التغيير التلقائي هنا.';

  @override
  String get holidayBackToStandard => 'العودة إلى السمات الأساسية';

  @override
  String get holidayNoResults => 'لا توجد نتائج';

  @override
  String get holidayNoUpcoming => 'لا توجد تغييرات مجدولة';

  @override
  String get holidayLocalHint => 'السمات والتقويم محفوظان على هذا الجهاز';

  @override
  String get holidaySharedHint =>
      'تتم مزامنة السمات وتقويم العطلات بين الأجهزة المتوافقة';

  @override
  String get holidayNewYear => 'رأس السنة الميلادية';

  @override
  String get holidayChristmas => 'عيد الميلاد';

  @override
  String get holidayEaster => 'عيد الفصح';

  @override
  String get holidayValentinesDay => 'عيد الحب';

  @override
  String get holidayHalloween => 'الهالوين';

  @override
  String get holidayLabourDay => 'عيد العمال';

  @override
  String get holidayPolandConstitution => 'يوم الدستور البولندي';

  @override
  String get holidayVyshyvanka => 'يوم القميص الأوكراني المطرّز';

  @override
  String get holidayUkraineConstitution => 'يوم الدستور الأوكراني';

  @override
  String get holidayUkraineIndependence => 'عيد استقلال أوكرانيا';

  @override
  String get holidaySaintNicholas => 'عيد القديس نيقولاوس';

  @override
  String get holidaySpringFestival => 'عيد الربيع';

  @override
  String get holidaySeollal => 'سولّال';

  @override
  String get holidayTet => 'تيت';

  @override
  String get holidaySongkran => 'سونغكران';

  @override
  String get holidayEidAlFitr => 'عيد الفطر';

  @override
  String get holidayEidAlAdha => 'عيد الأضحى';

  @override
  String get holidayDiwali => 'ديوالي';

  @override
  String get holidayHoli => 'هولي';

  @override
  String get holidayThanksgiving => 'عيد الشكر';

  @override
  String get holidayCanadaDay => 'يوم كندا';

  @override
  String get holidayUsIndependence => 'عيد استقلال الولايات المتحدة';

  @override
  String get holidayQuebecNationalDay => 'العيد الوطني لكيبيك';

  @override
  String get holidayBastilleDay => 'العيد الوطني الفرنسي';

  @override
  String get holidayKingsDay => 'يوم الملك';

  @override
  String get holidayBelgiumNationalDay => 'العيد الوطني البلجيكي';

  @override
  String get holidayGermanUnity => 'يوم الوحدة الألمانية';

  @override
  String get holidayPolandIndependence => 'عيد استقلال بولندا';

  @override
  String get holidayItalyRepublic => 'عيد الجمهورية الإيطالية';

  @override
  String get holidayFerragosto => 'فيراغوستو';

  @override
  String get holidayThreeKings => 'عيد الملوك الثلاثة';

  @override
  String get holidaySpainNationalDay => 'العيد الوطني الإسباني';

  @override
  String get holidayPortugalFreedom => 'يوم الحرية';

  @override
  String get holidayPortugalDay => 'يوم البرتغال';

  @override
  String get holidayBrazilCarnival => 'كرنفال البرازيل';

  @override
  String get holidayBrazilIndependence => 'عيد استقلال البرازيل';

  @override
  String get holidayMexicoIndependence => 'عيد استقلال المكسيك';

  @override
  String get holidayDayOfTheDead => 'يوم الموتى';

  @override
  String get holidayLanternFestival => 'مهرجان الفوانيس';

  @override
  String get holidayDragonBoat => 'مهرجان قوارب التنين';

  @override
  String get holidayMidAutumn => 'مهرجان منتصف الخريف';

  @override
  String get holidayChuseok => 'تشوسوك';

  @override
  String get holidayGreeneryDay => 'يوم الخضرة';

  @override
  String get holidayChildrensDay => 'يوم الأطفال';

  @override
  String get holidayMarineDay => 'يوم البحر';

  @override
  String get holidayMountainDay => 'يوم الجبال';

  @override
  String get holidayHangulDay => 'يوم الهانغول';

  @override
  String get holidayTetTrungThu => 'مهرجان منتصف الخريف الفيتنامي';

  @override
  String get holidayVietnamIndependence => 'عيد استقلال فيتنام';

  @override
  String get holidayLoyKrathong => 'لوي كراثونغ';

  @override
  String get holidayIndiaRepublic => 'يوم الجمهورية الهندية';

  @override
  String get holidayIndiaIndependence => 'عيد استقلال الهند';

  @override
  String get holidayDurgaPuja => 'دورغا بوجا';

  @override
  String get holidayBengaliNewYear => 'رأس السنة البنغالية';

  @override
  String get holidayNyepi => 'نيبي';

  @override
  String get holidayWaisak => 'فيساك';

  @override
  String get holidayIndonesiaIndependence => 'عيد استقلال إندونيسيا';

  @override
  String get holidayBangladeshIndependence => 'عيد استقلال بنغلاديش';

  @override
  String get holidayUaeUnion => 'عيد الاتحاد الإماراتي';

  @override
  String get holidayShamElNessim => 'شم النسيم';

  @override
  String get holidayTurkeyChildren => 'عيد السيادة الوطنية والطفل';

  @override
  String get holidayTurkeyRepublic => 'عيد الجمهورية التركية';

  @override
  String get holidaySaintDavid => 'عيد القديس ديفيد';

  @override
  String get holidaySaintGeorge => 'عيد القديس جورج';

  @override
  String get holidayWomensDay => 'اليوم العالمي للمرأة';

  @override
  String get holidaySaintPatrick => 'عيد القديس باتريك';

  @override
  String get holidayAprilFools => 'كذبة أبريل';

  @override
  String get holidayInternationalCatDay => 'اليوم العالمي للقطط';

  @override
  String get holidayInternationalDogDay => 'اليوم العالمي للكلاب';

  @override
  String get holidayWorldTourismDay => 'يوم السياحة العالمي';

  @override
  String get holidayInternationalCoffeeDay => 'اليوم العالمي للقهوة';

  @override
  String get holidayInternationalMusicDay => 'اليوم العالمي للموسيقى';

  @override
  String get holidayWorldSmileDay => 'اليوم العالمي للابتسامة';

  @override
  String get holidayWorldAnimalDay => 'اليوم العالمي للحيوان';

  @override
  String get holidayWorldKindnessDay => 'اليوم العالمي للطف';

  @override
  String get holidayInternationalMensDay => 'اليوم العالمي للرجل';

  @override
  String get holidayInternationalHappinessDay => 'اليوم الدولي للسعادة';

  @override
  String get holidayWorldHealthDay => 'يوم الصحة العالمي';

  @override
  String get holidayEarthDay => 'يوم الأرض';

  @override
  String get holidayWorldBookDay => 'اليوم العالمي للكتاب';

  @override
  String get holidayMothersDay => 'عيد الأم';

  @override
  String get holidayInternationalFamilyDay => 'اليوم الدولي للأسر';

  @override
  String get holidayWorldOceansDay => 'اليوم العالمي للمحيطات';

  @override
  String get holidayFathersDay => 'عيد الأب';

  @override
  String get holidayInternationalYogaDay => 'اليوم الدولي لليوغا';

  @override
  String get holidayInternationalFriendshipDay => 'اليوم الدولي للصداقة';

  @override
  String get holidayInternationalPeaceDay => 'اليوم الدولي للسلام';

  @override
  String get holidayWorldMentalHealthDay => 'اليوم العالمي للصحة النفسية';

  @override
  String get holidayWorldChildrensDay => 'اليوم العالمي للطفل';

  @override
  String get holidayWorldMeditationDay => 'اليوم العالمي للتأمل';

  @override
  String get holidayUkraineUnity => 'يوم وحدة أوكرانيا';

  @override
  String get holidayUkraineTrinity => 'عيد العنصرة';

  @override
  String get holidayIvanKupala => 'إيفان كوبالا';

  @override
  String get holidayUkraineStatehood => 'يوم الدولة الأوكرانية';

  @override
  String get holidayUkraineFlag => 'يوم العلم الوطني الأوكراني';

  @override
  String get holidayUkraineDefenders => 'يوم المدافعين والمدافعات عن أوكرانيا';

  @override
  String get holidayUkraineArmedForces => 'يوم القوات المسلحة الأوكرانية';

  @override
  String get holidayBirthday => 'عيد ميلادك';

  @override
  String get holidayBirthdaySet => 'تحديد التاريخ';

  @override
  String get holidayBirthdayHint =>
      'نحفظ اليوم والشهر فقط. يظهر المظهر على هذا الجهاز في يوم ميلادك فقط.';

  @override
  String get holidayBirthdayRemove => 'إزالة التاريخ';

  @override
  String get language => 'اللغة';

  @override
  String get systemLanguage => 'لغة النظام';

  @override
  String get languageSyncHint =>
      'تتم مزامنة اللغة عبر حسابك. عند اختيار «لغة النظام»، يستخدم كل جهاز لغته الخاصة.';

  @override
  String get searchLanguage => 'ابحث عن لغة';

  @override
  String get noResults => 'لم يتم العثور على أي لغة';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get localOnly => 'على هذا الجهاز فقط';

  @override
  String get monthEmpty => 'لا توجد تدوينات هذا الشهر';

  @override
  String get weekEmpty => 'أضف أول تدوينة لك لعرض إحصاءاتك.';

  @override
  String get entries => 'التدوينات';

  @override
  String get lastWeek => 'آخر 7 أيام';

  @override
  String get averageMood => 'متوسط المزاج';

  @override
  String get mood => 'المزاج';

  @override
  String get notes => 'الملاحظات';

  @override
  String get noEntry => 'لا توجد تدوينة لهذا اليوم';

  @override
  String get editDay => 'فتح في تبويب «اليوم»';

  @override
  String get statsAllTime => 'كل الوقت';

  @override
  String get statsCustomDates => 'تواريخ مخصصة';

  @override
  String get statsEmptyRange => 'لا توجد بيانات لهذه التواريخ';

  @override
  String get statsCompare => 'مقارنة بالفترة السابقة';

  @override
  String get statsReset => 'إعادة ضبط';

  @override
  String get statsAreas => 'المجالات';

  @override
  String get statsMyAi => 'ذكائي الاصطناعي';

  @override
  String get statsCards => 'تخصيص المؤشرات';

  @override
  String get statsByArea => 'المؤشرات حسب المجال';

  @override
  String get statsCompletedDaily => 'المنجز يوميًا';

  @override
  String get statsRemaining => 'المتبقي';

  @override
  String get statsMultiHint =>
      'اضغط على الاسم لاختيار مجال واحد أو حدد عدة مجالات.';

  @override
  String get statsSeparate => 'يُحسب وقت التركيز ووقت المؤقت بشكل منفصل.';

  @override
  String get statsLow => 'الأدنى';

  @override
  String get statsHigh => 'الأعلى';

  @override
  String get statsDaily => 'يوميًا';

  @override
  String get statsSavedTimers => 'وقت المؤقتات المحفوظة';

  @override
  String get statsTimerHint =>
      'تتوقف المؤقتات مؤقتًا عند إكمال المهمة ويُحفظ الوقت المسجّل.';

  @override
  String get statsShortGoals => 'الأهداف';

  @override
  String get statsShortFocus => 'التركيز';

  @override
  String get statsShortMeetings => 'الاجتماعات';

  @override
  String get statsAiIntro =>
      'اختر الفترة والمجالات والمؤشرات. عاين التقرير، ثم انسخه مع التعليمات والصقه في محادثتك مع الذكاء الاصطناعي.';

  @override
  String get statsAiPrompt =>
      'هذا تقرير من يومياتي في Denoti. أجب بالعربية واعتمد فقط على البيانات المعروضة. إذا أرفقتُ سؤالًا، فأجب عنه أولًا. وضّح الأنماط وقارن بين الفترات إن أمكن، ثم اقترح خطوتين عمليتين. أشر إلى البيانات الناقصة ولا تعتبر القيم المفقودة أصفارًا.';

  @override
  String get statsAiNoteCount => 'عدد الملاحظات';

  @override
  String get statsAiDaysWithData => 'الأيام التي فيها بيانات فقط';

  @override
  String get statsAiWeeklyGoals => 'الأهداف الأسبوعية';

  @override
  String get statsAiSummary => 'ملخّص';

  @override
  String get statsAiMetrics => 'ما يُضاف إلى التقرير';

  @override
  String get statsAiQuestion => 'سؤال للذكاء الاصطناعي';

  @override
  String get statsAiTemplates => 'نماذج الأسئلة';

  @override
  String get statsAiPatterns => 'ابحث عن الأنماط';

  @override
  String get statsAiCompare => 'قارن بين الفترات';

  @override
  String get statsAiPlan => 'اقترح خطة';

  @override
  String get statsAiNoQuestion => 'بدون سؤال';

  @override
  String get statsAiExcluded => 'لا يشمل التقرير';

  @override
  String get statsAiPrivate =>
      'نصوص اليوميات والملاحظات والمرفقات وأسماء المهام والمجالات المخصصة والمتتبعات الخاصة وبيانات Apple Health ومدة استخدام الجهاز وأحداث التقويم. من مجال «العلاقات»، لا يشمل التقرير سوى التقييمات بالقلوب.';

  @override
  String get statsAiOpen => 'معاينة التقرير';

  @override
  String get statsAiPreview => 'معاينة';

  @override
  String get statsAiMissing => '—  لا توجد قيمة لهذا اليوم';

  @override
  String get statsAiSelect => 'اختر مؤشرًا واحدًا على الأقل';

  @override
  String get statsAiNoData => 'لا توجد بيانات للتقرير';

  @override
  String get statsAiCopied => 'تم نسخ التقرير';

  @override
  String get statsAiFailed => 'تعذّرت مشاركة التقرير. جرّب طريقة أخرى.';

  @override
  String get statsOverview => 'نظرة عامة';

  @override
  String get calendarAll => 'كل الجوانب';

  @override
  String get calendarDots => 'نقاط';

  @override
  String get calendarScores => 'درجات';

  @override
  String get calendarFaces => 'وجوه';

  @override
  String get calendarFilter => 'الجانب';

  @override
  String get calendarFilterHint => 'ماذا تريد أن يظهر تحت كل تاريخ؟';

  @override
  String get calendarMood => 'مزاج اليوم';

  @override
  String get calendarUnrated => 'بلا تقييم';

  @override
  String get calendarAreaEmpty => 'لا توجد تدوينة لهذا الجانب في هذا اليوم';

  @override
  String get calendarDotsHint => 'تشير النقطة إلى يوم فيه تدوينة.';

  @override
  String get calendarHeartHint => 'يُظهر القلب تقييم اليوم.';

  @override
  String get calendarAreaScore => 'تقييم الجانب';

  @override
  String get calendarDayDetails => 'تدوينة اليوم';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get dataInfo => 'يومياتك';

  @override
  String get recentEntries => 'أحدث التدوينات';

  @override
  String get back => 'رجوع';

  @override
  String get noMood => 'لم يُحدّد المزاج';

  @override
  String get editLanguage => 'تغيير اللغة';

  @override
  String get migrationWarning =>
      'تعذّر استيراد بعض التدوينات القديمة. لا تزال النسخ الأصلية محفوظة على هذا الجهاز.';

  @override
  String get done => 'تم';

  @override
  String get areas => 'جوانب حياتي';

  @override
  String get manageAreas => 'إدارة الجوانب';

  @override
  String get manage => 'إدارة';

  @override
  String get addArea => 'إضافة جانب';

  @override
  String get editArea => 'تعديل الجانب';

  @override
  String get areaName => 'الاسم';

  @override
  String get areaExample => 'مثلًا، القراءة';

  @override
  String get areaScale => 'مقياس التقييم';

  @override
  String get faces => 'وجوه تعبيرية';

  @override
  String get points => 'نقاط من 1 إلى 5';

  @override
  String get hearts => 'قلوب';

  @override
  String get heartLow => 'صعب';

  @override
  String get heartHigh => 'معًا';

  @override
  String get scaleHint =>
      'سيُطبّق هذا المقياس على التقييمات الجديدة. وستحتفظ التقييمات السابقة بمقياسها الأصلي.';

  @override
  String get metricName => 'حقل رقمي إضافي';

  @override
  String get metricExample => 'مثلًا، عدد الصفحات';

  @override
  String get unit => 'وحدة القياس';

  @override
  String get showInJournal => 'إظهار في اليوميات';

  @override
  String get saveArea => 'حفظ الجانب';

  @override
  String get emptyName => 'أدخل اسمًا';

  @override
  String get duplicateName => 'يوجد جانب بهذا الاسم بالفعل';

  @override
  String get hidden => 'مخفي';

  @override
  String get moveUp => 'نقل لأعلى';

  @override
  String get moveDown => 'نقل لأسفل';

  @override
  String get work => 'العمل';

  @override
  String get sport => 'الرياضة';

  @override
  String get love => 'العلاقات';

  @override
  String get sleep => 'النوم';

  @override
  String get duration => 'المدة';

  @override
  String get minutes => 'د';

  @override
  String get hours => 'س';

  @override
  String get walk => 'المشي';

  @override
  String get draft => 'مسودة';

  @override
  String get savedState => 'تم الحفظ';

  @override
  String get dayEdit => 'تعديل';

  @override
  String get dayDiscard => 'تجاهل التغييرات';

  @override
  String get dayDiscardTitle => 'هل تريد تجاهل المسودة؟';

  @override
  String get dayDiscardHint =>
      'ستفقد التغييرات غير المحفوظة لهذا اليوم. ستبقى التدوينة المحفوظة كما هي.';

  @override
  String get dayDelete => 'حذف التدوينة';

  @override
  String dayDeleteTitle(String date) {
    return 'هل تريد حذف تدوينة $date؟';
  }

  @override
  String get dayDeleteHint =>
      'سيُحذف المزاج ونص التدوينة وتقييمات جوانب الحياة وتعليقاتها ومسودة هذا اليوم. ستبقى الملاحظات المرتبطة وسجل التتبع محفوظة. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get dayDeleted => 'تم حذف التدوينة';

  @override
  String get dayDraftError => 'تعذّر حفظ المسودة على الجهاز.';

  @override
  String get dayInvalidFields => 'تحقق من القيم في حقول جوانب الحياة';

  @override
  String get dayDeleteError => 'تعذّر حذف التدوينة. حاول مرة أخرى.';

  @override
  String get dayActions => 'خيارات التدوينة';

  @override
  String get dayReadOnly => 'للعرض فقط';

  @override
  String get dayOlderDrafts => 'المسودات السابقة';

  @override
  String get dayReadOnlyHint =>
      'يمكنك تعديل تدوينات اليوم والأيام الخمسة السابقة فقط.';

  @override
  String get dayGoalAdd => 'إضافة هدف';

  @override
  String get dayGoalHint => 'مثلًا، المشي ثلاث مرات في الأسبوع.';

  @override
  String get dayGoalWalk => 'المشي أكثر';

  @override
  String get dayGoalWork => 'ملاحظة عن العمل';

  @override
  String get dayGoalFrequency => 'عدد الأيام في الأسبوع';

  @override
  String get dayGoalMinutes => 'أقل مدة للمشي في كل مرة';

  @override
  String get dayGoalSave => 'حفظ الهدف';

  @override
  String get dayGoalEdit => 'تعديل الهدف';

  @override
  String get dayGoalRemove => 'حذف الهدف';

  @override
  String get dayGoalRule => 'تُحتسب فقط التدوينات المحفوظة لهذا الأسبوع.';

  @override
  String get dayGoalError => 'تعذّر تحديث الهدف. حاول مرة أخرى.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count من $target';
  }

  @override
  String get dayGoalWeek => 'هدف الأسبوع';

  @override
  String get areaNote => 'ملاحظة';

  @override
  String get invalidNumber => 'أدخل عددًا صحيحًا';

  @override
  String get manageHint =>
      'اضغط على أحد الجوانب لتعديله. اسحب المقبض لتغيير الترتيب.';

  @override
  String get removeArea => 'إزالة الجانب';

  @override
  String get removeAreaHint =>
      'ستبقى تدويناتك السابقة محفوظة. يمكنك استعادة هذا الجانب من «إضافة جانب».';

  @override
  String get removeCycleHint => 'سيتم أيضًا إيقاف تذكيرات الدورة الشهرية.';

  @override
  String get removeLoveHint => 'سيتم إيقاف عدّاد الرموز التعبيرية.';

  @override
  String get dragArea => 'اسحب لتغيير الترتيب';

  @override
  String get areaTemplates => 'جوانب جاهزة';

  @override
  String get restoreArea => 'استعادة الجانب';

  @override
  String get customArea => 'جانب مخصص';

  @override
  String get removedAreas => 'الجوانب المُزالة';

  @override
  String get activeArea => 'تمت الإضافة مسبقًا';

  @override
  String get enableArea => 'إضافة إلى اليوميات';

  @override
  String get privateTrackers => 'أدوات التتبع';

  @override
  String get privacyHint =>
      'عند تشغيل المزامنة، تتشارك الأجهزة التي تم التحقق منها إعدادات العدّاد وقيمه اليومية. تبقى بيانات الدورة على هذا الجهاز.';

  @override
  String get emojiCounter => 'العدّاد';

  @override
  String get counterHint =>
      'يظهر في قسم «العلاقات». اختر رمزًا لا يعرف معناه سواك.';

  @override
  String get counterStats => 'سجل العدّاد';

  @override
  String get counterUp => 'زيادة واحد';

  @override
  String get counterDown => 'إنقاص واحد';

  @override
  String get activeDays => 'الأيام النشطة';

  @override
  String get totalCount => 'المجموع';

  @override
  String get week => 'أسبوع';

  @override
  String get month => 'شهر';

  @override
  String get year => 'سنة';

  @override
  String get withEvents => 'أيام فيها أحداث';

  @override
  String get withoutEvents => 'بقية الأيام المسجّلة';

  @override
  String get noEvents => 'لا توجد أحداث محفوظة خلال هذه الفترة';

  @override
  String get cycle => 'الدورة الشهرية';

  @override
  String get cycleDay => 'يوم الدورة';

  @override
  String get periodDay => 'يوم الحيض';

  @override
  String get estimatedStart => 'موعد الحيض القادم المتوقع';

  @override
  String get estimateHint => 'التواريخ تقريبية. لا تعتمدي عليها لمنع الحمل.';

  @override
  String get periodStart => 'بدأ الحيض';

  @override
  String get periodEnd => 'تسجيل انتهاء الحيض';

  @override
  String get periodHistory => 'تقويم الحيض';

  @override
  String get periodOverlap =>
      'راجعي التواريخ. لا يمكن أن تتداخل فترات الحيض أو أن تبدأ في المستقبل.';

  @override
  String get flow => 'كمية دم الحيض';

  @override
  String get lightFlow => 'قليلة';

  @override
  String get mediumFlow => 'متوسطة';

  @override
  String get heavyFlow => 'غزيرة';

  @override
  String get feeling => 'كيف تشعرين؟';

  @override
  String get symptoms => 'الأعراض';

  @override
  String get pain => 'ألم';

  @override
  String get tired => 'إرهاق';

  @override
  String get bloating => 'انتفاخ';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get cycleDayHint => 'تُحفظ التفاصيل تلقائيًا مع تدوينة اليوم.';

  @override
  String get addPeriod => 'إضافة فترة حيض';

  @override
  String get editPeriod => 'تعديل التواريخ';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get endDate => 'آخر يوم';

  @override
  String get ongoing => 'الحيض مستمر';

  @override
  String get removePeriod => 'حذف التواريخ';

  @override
  String get removePeriodHint =>
      'ستُحذف التواريخ فقط. ستبقى التفاصيل اليومية محفوظة.';

  @override
  String get noPeriods => 'أضيفي تواريخ آخر حيض لبدء التتبّع.';

  @override
  String get cycleLength => 'طول الدورة';

  @override
  String get periodLength => 'مدة الحيض';

  @override
  String get daysUnit => 'أيام';

  @override
  String get optional => 'اختياري';

  @override
  String get cycleHint =>
      'أدخلي المدة المعتادة بالأيام إن كنتِ تعرفينها. بعد ثلاث دورات كاملة، ستعتمد التقديرات على سجلك الأخير.';

  @override
  String get reminder => 'تذكير خاص';

  @override
  String get reminderHint => 'يوم البدء المتوقع، من دون تفاصيل شخصية.';

  @override
  String get reminderBody => 'لحظة من الوقت لنفسك.';

  @override
  String get reminderError =>
      'تعذّر ضبط التذكير. يُرجى التحقق من أذونات الإشعارات.';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get lengthError =>
      'أدخلي عدد الأيام بالأعداد الصحيحة. لا يمكن أن تتجاوز مدة الحيض طول الدورة.';

  @override
  String get cycleDetails => 'المتابعة اليومية';

  @override
  String get areaIconTitle => 'أيقونة الجانب';

  @override
  String get areaQuestionLabel => 'سؤال لكتابة الملاحظة';

  @override
  String get areaQuestionHint => 'ما الذي علق في ذهنك؟';

  @override
  String get areaWorkPrompt => 'ما الذي سار على ما يرام اليوم؟';

  @override
  String get areaSportPrompt => 'كيف كان تمرينك؟';

  @override
  String get areaLovePrompt => 'ما الذي قرّبنا من بعضنا اليوم؟';

  @override
  String get areaSleepPrompt => 'كيف كان نومك؟';

  @override
  String get areaPreviewTitle => 'معاينة بطاقة اليوميات';

  @override
  String get areaCreate => 'إنشاء جانب';

  @override
  String get areaCreated => 'تمت إضافة الجانب';

  @override
  String get areaFieldsTitle => 'الحقول اليومية';

  @override
  String get areaAddField => 'إضافة حقل';

  @override
  String get areaEditField => 'تعديل الحقل';

  @override
  String get areaRemoveField => 'إزالة الحقل';

  @override
  String get areaRemoveFieldHint =>
      'لن يظهر هذا الحقل في التدوينات الجديدة. ستبقى الإجابات السابقة محفوظة.';

  @override
  String get areaFieldName => 'اسم الحقل';

  @override
  String get areaFieldDuplicate => 'يوجد حقل بهذا الاسم بالفعل';

  @override
  String get areaFieldKind => 'نوع الإجابة';

  @override
  String get areaFieldNumber => 'رقم';

  @override
  String get areaFieldText => 'نص';

  @override
  String get areaFieldYesNo => 'نعم أو لا';

  @override
  String get areaYes => 'نعم';

  @override
  String get areaNo => 'لا';

  @override
  String get areaFocus => 'وقت التركيز';

  @override
  String get areaMeetings => 'عدد الاجتماعات';

  @override
  String get areaDistance => 'المسافة';

  @override
  String get areaTogether => 'الوقت معًا';

  @override
  String get areaKm => 'كم';

  @override
  String get areaExpandNote => 'توسيع الملاحظة';

  @override
  String get areaApplyNote => 'العودة إلى تدوينة اليوم';

  @override
  String get areaDecimalHint =>
      'أدخل عددًا من ٠ إلى ٩٩٩٩٩٩ بما لا يزيد على ثلاث منازل عشرية.';

  @override
  String get areaNoteLimit => 'حتى ٢٬٠٠٠ حرف';

  @override
  String get areaPreviousField => 'حقل من تدوينة سابقة';

  @override
  String get areaAnswerHint => 'إجابتك';

  @override
  String get areaFieldSample => 'معاينة اليوميات';

  @override
  String get areaFieldOptional => 'جميع الحقول اختيارية.';

  @override
  String get areaFieldAdded => 'تمت إضافة الحقل';

  @override
  String get areaGood => 'جيد';

  @override
  String get cycleNoEstimate =>
      'لتقدير الموعد، أدخلي تاريخ بداية الحيض ومدة دورتك المعتادة، أو سجّلي تواريخ بداية الحيض أربع مرات.';

  @override
  String get cycleMissed =>
      'مرّ الموعد المتوقع. أضيفي التواريخ الناقصة لتحديث التقدير.';

  @override
  String get cycleOpen => 'عند انتهاء الحيض، سجّلي تاريخ آخر يوم.';

  @override
  String get privateOnly =>
      'تُحفظ البيانات بشكل منفصل عن اليوميات. تبقى تدوينات اليوم الأخرى كما هي.';

  @override
  String get editCheckIn => 'تعديل تفاصيل اليوم';

  @override
  String get privateDraft => 'يشمل التغييرات غير المحفوظة لهذا التاريخ.';

  @override
  String get privateNoData => 'لا توجد علامات في هذا التاريخ';

  @override
  String get editCounter => 'تعديل العدد';

  @override
  String get privateCounterHint =>
      'اختر تاريخًا لإضافة أحداث أو تعديل عددها. اضبط العدد على صفر لإزالة العلامة.';

  @override
  String get privateRestore =>
      'أعد تشغيل المتتبّع لعرض سجلك. تبقى التذكيرات متوقفة حتى تعيد تشغيلها.';

  @override
  String get privateCounterHidden =>
      'أظهر قسم «العلاقات» ليظهر العدّاد في «يومي».';

  @override
  String get voiceTitle => 'ملاحظة صوتية';

  @override
  String get voiceStart => 'بدء التسجيل';

  @override
  String get voiceRecording => 'جارٍ التسجيل';

  @override
  String get voicePaused => 'التسجيل متوقف مؤقتًا';

  @override
  String get voiceResume => 'استئناف التسجيل';

  @override
  String get voicePause => 'إيقاف التسجيل مؤقتًا';

  @override
  String get voiceFinish => 'إنهاء التسجيل';

  @override
  String get voicePlay => 'الاستماع إلى التسجيل';

  @override
  String get voicePausePlay => 'إيقاف التشغيل مؤقتًا';

  @override
  String get voiceRedo => 'إعادة التسجيل';

  @override
  String get voiceHint =>
      'تتطلب مزامنة الصوت موافقة منفصلة. يمكنك إضافة نص إلى تدوينتك.';

  @override
  String get voicePermission =>
      'لتسجيل ملاحظة صوتية، اسمح لتطبيق Denoti باستخدام الميكروفون في إعدادات الجهاز.';

  @override
  String get voiceInterrupted => 'انقطع التسجيل. تحقّق من الصوت قبل المتابعة.';

  @override
  String get voiceTooShort => 'التسجيل قصير جدًا. حاول مرة أخرى.';

  @override
  String get voiceLimit => 'بلغ التسجيل الحد الأقصى وهو 10 دقائق.';

  @override
  String get voiceUnavailable => 'الميكروفون غير متاح. تحقّق من جهاز الإدخال.';

  @override
  String get voiceError => 'الصوت غير متاح. حاول مرة أخرى.';

  @override
  String get voiceDraftSaved => 'حُفظ التسجيل الصوتي في مسودة هذا اليوم';

  @override
  String get mediaNoSpace =>
      'مساحة التخزين غير كافية. أفرغ بعض المساحة وحاول مرة أخرى.';

  @override
  String get mediaAttach => 'إرفاق بالتدوينة';

  @override
  String get mediaDiscardTitle => 'هل تريد تجاهل التغييرات؟';

  @override
  String get mediaDiscardHint =>
      'ستفقد التغييرات غير المحفوظة على هذا المرفق. ستبقى تدوينتك كما هي.';

  @override
  String get mediaDiscard => 'تجاهل التغييرات';

  @override
  String get inkTitle => 'ملاحظة بخط اليد';

  @override
  String get inkPen => 'قلم';

  @override
  String get inkEraser => 'ممحاة';

  @override
  String get inkUndo => 'تراجع';

  @override
  String get inkRedo => 'إعادة';

  @override
  String get inkClear => 'مسح اللوحة';

  @override
  String get inkPreview => 'معاينة';

  @override
  String get inkEdit => 'تعديل الرسم';

  @override
  String get inkHint =>
      'اكتب بقلم رقمي أو بإصبعك أو بالماوس. تُحفظ الملاحظة كرسم.';

  @override
  String get inkError => 'تعذّر فتح الرسم.';

  @override
  String get inkColor => 'لون القلم';

  @override
  String get inkSize => 'سُمك الخط';

  @override
  String get inkLimit => 'بلغت حد الرسم. تراجع عن آخر خط أو امسح اللوحة.';

  @override
  String get mediaVoice => 'صوت';

  @override
  String get mediaInk => 'خط اليد';

  @override
  String get mediaRemove => 'إزالة المرفق';

  @override
  String get mediaRemoveHint => 'ستبقى الملاحظات الأخرى.';

  @override
  String get mediaOpenError => 'تعذّر فتح المرفق. حاول مرة أخرى.';

  @override
  String get mediaMicUsage =>
      'يحتاج Denoti إلى الميكروفون لتسجيل ملاحظة صوتية وإرفاقها بتدوينة يومك. تتطلب مزامنة الصوت موافقة منفصلة.';

  @override
  String get voicePlaying => 'جارٍ التشغيل';

  @override
  String get journalPromptTitle => 'تذكير بكتابة اليوميات';

  @override
  String get journalPromptQuestion => 'متى تريد تذكيرًا بكتابة يومياتك؟';

  @override
  String get journalPromptBody => 'كيف كان يومك؟ حان وقت تدوين ملاحظة.';

  @override
  String get journalMorning => 'الصباح';

  @override
  String get journalNoon => 'الظهر';

  @override
  String get journalEvening => 'المساء';

  @override
  String get journalCustomTime => 'وقت مخصّص';

  @override
  String get journalWeekdays => 'أيام الأسبوع';

  @override
  String get journalChooseDay => 'اختر يومًا واحدًا على الأقل من أيام الأسبوع.';

  @override
  String get journalSkipSaved => 'إيقاف التذكيرات بعد حفظ تدوينة اليوم';

  @override
  String get journalSameTime => 'إذا تطابقت الأوقات، سيصلك إشعار واحد فقط.';

  @override
  String get journalCustomHint =>
      'يمكنك إضافة وقت مخصّص إلى أوقات التذكير الأخرى.';

  @override
  String get journalChooseTime => 'اختر الساعة والدقائق.';

  @override
  String get journalPermissionHint =>
      'لتلقّي التذكيرات، اسمح لتطبيق Denoti بإرسال الإشعارات.';

  @override
  String get journalTimeHint => 'يمكنك اختيار أكثر من وقت.';

  @override
  String get journalChooseSlot => 'اختر وقتًا للتذكير.';

  @override
  String get journalSavedToday => 'تم حفظ تدوينة اليوم بالفعل.';

  @override
  String get journalOtherReminders => 'تذكيرات أخرى';

  @override
  String get goalsTitle => 'أهدافي';

  @override
  String get goalNew => 'هدف جديد';

  @override
  String get goalCreate => 'إنشاء هدف';

  @override
  String get goalName => 'اسم الهدف';

  @override
  String get goalArea => 'الجانب';

  @override
  String get goalRuleTitle => 'متى يُحتسب اليوم؟';

  @override
  String get goalNoteRule =>
      'أضف ملاحظة في الجانب المختار. تُحتسب تدوينة واحدة في اليوم.';

  @override
  String get goalWalkRule => 'اختر «المشي» في جانب «الرياضة»، ثم أدخل المدة.';

  @override
  String get goalNoteDays => 'أيام تدوين الملاحظات';

  @override
  String get goalWalkFrom => 'أقل مدة للمشي';

  @override
  String get goalPrefs => 'ما الذي تحبه؟';

  @override
  String get goalPark => 'الحديقة';

  @override
  String get goalMusic => 'الموسيقى';

  @override
  String get goalFriends => 'الأصدقاء';

  @override
  String get goalPrefsHint => 'تستند الاقتراحات إلى تفضيلاتك.';

  @override
  String get goalRemindDays => 'أيام التذكير';

  @override
  String get goalRemindHint => 'يُحتسب تقدّمك في أي يوم من أيام الأسبوع.';

  @override
  String get goalAlertBody => 'حان وقت اتخاذ خطوة نحو هدفك.';

  @override
  String get goalEnd => 'إنهاء الهدف';

  @override
  String get goalEndHint =>
      'ستتوقف التذكيرات. سيبقى تقدّمك لهذا الأسبوع والأسابيع السابقة في السجل.';

  @override
  String get goalEnded => 'تم إنهاء الهدف';

  @override
  String get goalAdded => 'تمت إضافة الهدف';

  @override
  String get goalThisWeek => 'هذا الأسبوع';

  @override
  String get goalLastWeek => 'الأسبوع الماضي';

  @override
  String get goalEmpty => 'لا توجد أهداف نشطة بعد';

  @override
  String get goalEmptyHint =>
      'اختر جانبًا وحدّد عدد الأيام التي تود تخصيصها له كل أسبوع.';

  @override
  String get goalNoAreas => 'لإنشاء هدف، أضف جانبًا أو فعّله في الإعدادات.';

  @override
  String get goalIdea => 'فكرة لهدف جديد';

  @override
  String get goalWorkHint => 'دوّن ما أنجزته اليوم.';

  @override
  String get goalParkHint => 'تمشَّ في مسار مألوف في الحديقة.';

  @override
  String get goalMusicHint => 'شغّل موسيقاك المفضّلة أثناء المشي.';

  @override
  String get goalFriendsHint => 'ادعُ أصدقاءك للمشي معك.';

  @override
  String get goalCounted => 'التدوينات المحتسبة';

  @override
  String get goalNoEntries => 'لم تُحتسب أي تدوينة بعد';

  @override
  String get goalReward => 'مكافأتك';

  @override
  String get goalRewardItems => 'سمة «الفجر» وصوت «الأمواج»';

  @override
  String get goalRewardHint =>
      'حُفظت مكافأة تحقيق هدفك. سيتاح اختيار المظهر لاحقًا.';

  @override
  String get goalArchived => 'الأسابيع السابقة متاحة للعرض فقط.';

  @override
  String get goalHistoryEmpty => 'لم تكن هناك أهداف الأسبوع الماضي';

  @override
  String get goalInactive => 'الجانب مخفي. توقفت التذكيرات مؤقتًا.';

  @override
  String get goalProgressTitle => 'التقدّم نحو الهدف';

  @override
  String get goalOpenEntry => 'فتح التدوينة';

  @override
  String get goalCountedToday => 'تم احتساب اليوم بالفعل';

  @override
  String get calendarFirstTitle => 'ستظهر تدويناتك هنا';

  @override
  String get calendarFirstHint =>
      'اكتب تدوينتك الأولى لتجدها لاحقًا حسب التاريخ.';

  @override
  String get calendarFirstAction => 'اكتب تدوينتك الأولى';

  @override
  String get calendarNoMatches => 'لا توجد تدوينات للجانب المحدد في هذا الشهر.';

  @override
  String get calendarClearFilter => 'عرض كل الجوانب';

  @override
  String get calendarToday => 'الانتقال إلى اليوم';

  @override
  String get archiveWeek => 'إحصاءات الأسبوع';

  @override
  String get archiveWeekEmpty => 'لا توجد تدوينات لهذا الأسبوع.';

  @override
  String statsRatedOf(String count, String total) {
    return 'الأيام المقيّمة · $count من $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'عدد الأيام التي قيّمتها بـ٤ أو ٥ هو $count من أصل $total.';
  }

  @override
  String get statsViewEntries => 'عرض كل التدوينات';

  @override
  String get statsBestMonth => 'أفضل شهر';

  @override
  String get statsStreak => 'أطول سلسلة (بالأيام)';

  @override
  String get statsUnrated => 'تدوينات بلا تقييم';

  @override
  String get statsRatings => 'التقييمات';

  @override
  String get statsPrevious => 'الفترة السابقة';

  @override
  String get statsNext => 'الفترة التالية';

  @override
  String get statsCurrent => 'الفترة الحالية';

  @override
  String get statsPeriod => 'فترة العرض';

  @override
  String statsThrough(String date) {
    return 'حتى $date شاملًا';
  }

  @override
  String get statsYearEmpty => 'لا توجد تدوينات لهذا العام';

  @override
  String get statsSample => 'مثال · ملخص الأسبوع';

  @override
  String get statsStart => 'ما الذي يحسّن مزاجك؟';

  @override
  String get statsHint =>
      'قيّم يومك ودوّن ما فعلته. بعد بضعة أيام ستعرف متى كان مزاجك أفضل.';

  @override
  String get statsChange => 'مقارنةً بالأيام نفسها من الأسبوع السابق';

  @override
  String get statsInsight => 'لمحة عن الأسبوع';

  @override
  String statsPeak(String score) {
    return 'أفضل مزاج · $score من ٥';
  }

  @override
  String get statsNoRatings => 'أضف تقييمًا لمزاجك لعرض المتوسط.';

  @override
  String get statsFieldSummary => 'حقول إضافية';

  @override
  String get statsAverage => 'المتوسط';

  @override
  String get statsWalks => 'مرات المشي';

  @override
  String get statsWalkTime => 'إجمالي وقت المشي';

  @override
  String get statsTimedWalks => 'مرات المشي المسجّلة بمدة';

  @override
  String get statsScaleNote => 'تُقارن التقييمات التي تستخدم المقياس نفسه فقط.';

  @override
  String get statsNoAreaScore => 'لا توجد تقييمات لهذا الجانب خلال هذه الفترة.';

  @override
  String get statsRelated => 'تدوينات ذات صلة';

  @override
  String get statsWalkMood => 'المشي والمزاج';

  @override
  String get statsWithWalk => 'مع علامة المشي';

  @override
  String get statsNoWalkMark => 'بلا علامة المشي';

  @override
  String get statsWalkMissing =>
      'للمقارنة، قيّم مزاجك في أيام وضعت فيها علامة المشي وأيام لم تضع فيها العلامة.';

  @override
  String get statsWalkCaution =>
      'أسبوع واحد لا يكفي لاستخلاص النتائج. ربما مشيت أيضًا في أيام لم تضع فيها العلامة.';

  @override
  String get statsLocalTip => 'استنادًا إلى تدويناتك · على هذا الجهاز';

  @override
  String statsWalkIdea(String minutes) {
    return 'ما رأيك بالمشي لمدة $minutes د؟ قيّم مزاجك بعدها.';
  }

  @override
  String get statsWalkPlan => 'عرض خطة المشي';

  @override
  String get statsCreateWalk => 'التخطيط للمشي';

  @override
  String get statsEnableSport => 'فعّل جانب «الرياضة» للتخطيط للمشي.';

  @override
  String get statsWalkDiff => 'الفرق بين متوسطَي المزاج';

  @override
  String get statsRatedDays => 'الأيام المقيّمة';

  @override
  String get statsWalkDays => 'الأيام التي تحمل علامة المشي';

  @override
  String get statsLowest => 'أدنى تقييم للمزاج';

  @override
  String get planWhenAlert => 'وقت التذكير';

  @override
  String get planAlertPast => 'انقضى وقت التذكير.';

  @override
  String get planAlertMissing =>
      'هذا الوقت غير موجود في ذلك اليوم بسبب تغيير الساعة.';

  @override
  String get planAlertNone => 'لا توجد إشعارات قادمة لهذه المهمة.';

  @override
  String get planAlertSkip => 'هل تريد الحفظ بلا إشعار؟';

  @override
  String get planAlertLater => 'ستُجدول التذكيرات للأوقات القادمة فقط.';

  @override
  String get planAlertFull =>
      'قائمة الإشعارات ممتلئة. افتح Denoti عند اقتراب موعد المهمة لتحديث الجدول.';

  @override
  String get planSaved => 'تم حفظ المهمة';

  @override
  String get planAlertScheduled => 'تمت جدولة الإشعار';

  @override
  String get planAlertNotSet => 'لم تتم جدولة الإشعار';

  @override
  String planMinutesBefore(String minutes) {
    return 'قبل $minutes د';
  }

  @override
  String get planHourBefore => 'قبل ساعة';

  @override
  String get repeatReminderMonth =>
      'إذا لم يتوفر التاريخ المحدد في أحد الأشهر، فسيأتي التذكير في آخر يوم من ذلك الشهر. تتبع التذكيرات اللاحقة الجدول الأصلي.';

  @override
  String get repeatAlarmMonth =>
      'إذا لم يتوفر التاريخ المحدد في أحد الأشهر، فسيرنّ المنبّه في آخر يوم من ذلك الشهر. تتبع التنبيهات اللاحقة الجدول الأصلي.';

  @override
  String get repeatTaskCount =>
      'تُحتسب كل مهمة مجدولة مرة واحدة حتى إذا تخطّيتها.';

  @override
  String get repeatReminderCount =>
      'يُحتسب كل موعد تذكير على حدة. لا يمدد الإيقاف المؤقت مدة الجدول.';

  @override
  String get repeatAlarmCount =>
      'تُحتسب كل رنّة مجدولة للمنبّه مرة واحدة. لا تُحتسب الغفوة كتكرار إضافي.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'عدد المرات يوميًا — $times · عدد الأيام المجدولة — $days';
  }

  @override
  String get repeatLastAlert => 'آخر إشعار';

  @override
  String get repeatLastAlarm => 'آخر رنّة للمنبّه';

  @override
  String get soundRemoveFailed => 'تعذّر حذف الصوت. حاول مرة أخرى.';

  @override
  String get soundFromArea => 'صوت الجانب';

  @override
  String get soundFromGroup => 'صوت المجموعة';

  @override
  String get soundForReminder => 'هذا التذكير';

  @override
  String get scheduleStartHint => 'يبدأ الجدول في هذا اليوم.';

  @override
  String get scheduleEndTitle => 'تاريخ الانتهاء';

  @override
  String get scheduleEndHint => 'يشمل الجدول هذا اليوم.';

  @override
  String get scheduleChooseEnd => 'اختر تاريخًا';

  @override
  String scheduleTaskAt(String time) {
    return 'المهمة الساعة $time';
  }

  @override
  String get scheduleStartInvalid => 'اختر تاريخ بدء يوافق آخر يوم أو يسبقه.';

  @override
  String get notesAllTab => 'الكل';

  @override
  String get notesFolders => 'المجلدات';

  @override
  String get notesFolder => 'مجلد';

  @override
  String get notesFolderName => 'اسم المجلد';

  @override
  String get notesUnfiled => 'بلا مجلد';

  @override
  String get notesMyFolders => 'مجلداتي';

  @override
  String get notesByDate => 'حسب التاريخ';

  @override
  String get notesNewFolder => 'مجلد جديد';

  @override
  String get notesEditFolder => 'تعديل المجلد';

  @override
  String get notesFolderColor => 'لون المجلد';

  @override
  String get notesMoveFolder => 'نقل المجلد';

  @override
  String get notesMove => 'نقل إلى مجلد';

  @override
  String get notesDeleteFolder => 'حذف المجلد؟';

  @override
  String get notesDeleteFolderHint =>
      'ستنتقل الملاحظات إلى «بلا مجلد» وسترتفع المجلدات الفرعية مستوى واحدًا.';

  @override
  String get notesSorting => 'الترتيب';

  @override
  String get notesSortName => 'حسب الاسم';

  @override
  String get notesSortChanged => 'آخر تعديل';

  @override
  String get notesSortNew => 'الأحدث أولًا';

  @override
  String get notesSortOld => 'الأقدم أولًا';

  @override
  String get notesSortManual => 'ترتيب مخصص';

  @override
  String get notesFolderSearch => 'البحث في المجلدات';

  @override
  String get notesEmptyFolder => 'مجلد فارغ';

  @override
  String get notesSubfolders => 'المجلدات الفرعية';

  @override
  String get notesLinkDay => 'ربط بيوم';

  @override
  String get notesCreate => 'إنشاء ملاحظة';

  @override
  String get notesEmptyTitle => 'دوّن أول فكرة تخطر ببالك';

  @override
  String get notesEmptyBody => 'ابدأ ببضع كلمات.';

  @override
  String get notesSearch => 'البحث في الملاحظات';

  @override
  String get notesPinned => 'المثبّتة';

  @override
  String get notesRecent => 'الأخيرة';

  @override
  String get notesResults => 'نتائج البحث';

  @override
  String get notesNoResults => 'لم يتم العثور على ملاحظات';

  @override
  String get notesClearSearch => 'مسح البحث';

  @override
  String get notesTitle => 'العنوان';

  @override
  String get notesBody => 'دوّن ما يدور في بالك…';

  @override
  String get notesSaving => 'جارٍ الحفظ…';

  @override
  String get notesSaveError => 'تعذّر حفظ الملاحظة. لا يزال نصك في المحرر.';

  @override
  String get notesPin => 'تثبيت الملاحظة';

  @override
  String get notesUnpin => 'إلغاء تثبيت الملاحظة';

  @override
  String get notesDelete => 'حذف الملاحظة';

  @override
  String get notesDeleteTitle => 'هل تريد حذف هذه الملاحظة؟';

  @override
  String get notesDeleteBody =>
      'سيتم حذف الملاحظة وارتباطاتها. لن يتغيّر شيء في يومياتك أو مهامك.';

  @override
  String get notesActionError => 'تعذّر تحديث الملاحظات. حاول مرة أخرى.';

  @override
  String get notesEmptyError => 'أضف عنوانًا أو نصًا لحفظ الملاحظة.';

  @override
  String get notesEdit => 'تعديل الملاحظة';

  @override
  String get noteLink => 'ربط';

  @override
  String get noteLinkTitle => 'ربط الملاحظة';

  @override
  String get noteLinkHint => 'يمكنك إضافة أكثر من ارتباط.';

  @override
  String get noteUnlink => 'إلغاء الربط';

  @override
  String get noteLinkTask => 'اختر مهمة';

  @override
  String get noteLinkArea => 'اختر جانبًا';

  @override
  String get noteLinkDay => 'اختر يومًا';

  @override
  String get noteLinkSeries => 'السلسلة بأكملها';

  @override
  String get noteLinkOnce => 'هذه المرة فقط';

  @override
  String get noteLinkDayHint =>
      'لن يؤثر الربط بيوم معيّن في تقييمه أو إحصاءاته.';

  @override
  String get noteLinkNoResults => 'لا توجد نتائج';

  @override
  String get notesForDay => 'ملاحظات اليوم المحدد';

  @override
  String get notesAll => 'كل الملاحظات';

  @override
  String get notesLinkExisting => 'ربط ملاحظة موجودة';

  @override
  String get notesNoneForDay => 'لا توجد ملاحظات لهذا اليوم بعد';

  @override
  String get notesLinkEmpty => 'لا توجد ملاحظات أخرى لربطها';

  @override
  String get notesUnlinkDayHint =>
      'ستبقى الملاحظة في القائمة مع روابطها الأخرى.';

  @override
  String get notesForDayFilter => 'هذا اليوم';

  @override
  String get notesForArea => 'ملاحظات الجانب';

  @override
  String get notesAllInArea => 'كل ملاحظات الجانب';

  @override
  String notesOnDate(String date) {
    return 'ليوم $date';
  }

  @override
  String get notesNoneForArea => 'لا توجد ملاحظات لهذا الجانب بعد';

  @override
  String get notesNoneForAreaDay =>
      'لا توجد ملاحظات لهذا الجانب في اليوم المحدد';

  @override
  String get notesUnlinkAreaHint => 'ستبقى الملاحظة وروابطها الأخرى محفوظة.';

  @override
  String get notesInactiveArea =>
      'هذا الجانب مخفي أو محذوف. أعِده إلى «يومي» لربط الملاحظات به.';

  @override
  String get notesCreateHere => 'إنشاء هنا';

  @override
  String get notesNoActiveAreas =>
      'أضف جانبًا في قسم «اليوم» لربط الملاحظات به.';

  @override
  String get notesLinkAreaDay =>
      'سيتم ربط الملاحظة بالجانب واليوم المحدد معًا.';

  @override
  String get notesForTask => 'ملاحظات المهمة';

  @override
  String get notesThisOccurrence => 'هذه المرة';

  @override
  String get notesNoneForTask => 'لا توجد ملاحظات لهذه المهمة بعد';

  @override
  String get notesNoneForOccurrence => 'لا توجد ملاحظات لهذه المرة بعد';

  @override
  String get notesNoneForSeries =>
      'لا توجد ملاحظات مرتبطة بالسلسلة بأكملها بعد';

  @override
  String get notesUnlinkTaskHint => 'ستبقى الملاحظة وروابطها الأخرى محفوظة.';

  @override
  String get notesUnlinkSeriesHint =>
      'لن تعود الملاحظة مشتركة بين جميع مرات تكرار المهمة. ستبقى الروابط الخاصة بكل مرة محفوظة.';

  @override
  String get notesAttachSeriesHint =>
      'ستتوفر الملاحظة في كل مرة تتكرر فيها هذه المهمة.';

  @override
  String get notesAttachOccurrenceHint => 'سترتبط الملاحظة بهذه المرة فقط.';

  @override
  String get notesTaskUnavailable => 'لم يعد هذا التكرار متاحًا.';

  @override
  String get notesTaskCalendarHint => 'اختر يومًا مُجدولًا لهذه المهمة.';

  @override
  String get notesTextMode => 'نص';

  @override
  String get notesReadMode => 'قراءة';

  @override
  String get notesFormatting => 'التنسيق';

  @override
  String get notesPlain => 'بدون تنسيق';

  @override
  String get notesHeading => 'عنوان';

  @override
  String get notesBold => 'غامق';

  @override
  String get notesItalic => 'مائل';

  @override
  String get notesBullets => 'قائمة نقطية';

  @override
  String get notesNumbered => 'قائمة مرقمة';

  @override
  String get notesChecklist => 'قائمة تحقق';

  @override
  String get notesQuote => 'اقتباس';

  @override
  String get notesCode => 'رمز برمجي';

  @override
  String get notesStrike => 'يتوسطه خط';

  @override
  String get notesLargerText => 'تكبير النص';

  @override
  String get notesNormalText => 'حجم النص العادي';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done من $total';
  }

  @override
  String get notesUndo => 'تراجع';

  @override
  String get notesRedo => 'إعادة';

  @override
  String get notesImportFile => 'استيراد ‎.md';

  @override
  String get notesExportFile => 'حفظ ‎.md';

  @override
  String get notesFilePreview => 'للقراءة فقط';

  @override
  String get notesFileCopyHint =>
      'سيضيف Denoti نسخة. سيبقى الملف الأصلي دون تغيير.';

  @override
  String get notesFileAdd => 'إضافة إلى الملاحظات';

  @override
  String get notesFileInvalid =>
      'اختر ملفًا نصيًا بامتداد ‎.md أو ‎.markdown وبترميز UTF-8.';

  @override
  String get notesFileTooLarge => 'اختر ملفًا لا يزيد حجمه على 2 ميغابايت.';

  @override
  String get notesFileEmpty => 'لا يحتوي الملف على نص.';

  @override
  String get notesFileReadError => 'تعذرت قراءة الملف.';

  @override
  String get notesFileChooseAnother => 'اختيار ملف آخر';

  @override
  String get notesFileWriteError =>
      'تعذر حفظ الملف. اختر موقعًا آخر أو حاول مرة أخرى.';

  @override
  String get notesFileSaved => 'تم حفظ الملف';

  @override
  String get notesFileExportTitle => 'حفظ كملف';

  @override
  String get notesFileExportHint =>
      'سيحتوي الملف على العنوان والنص فقط. ستبقى الارتباطات في Denoti. لن تحمي كلمة مرور التطبيق هذا الملف.';

  @override
  String get notesFileBack => 'العودة إلى الملاحظة';

  @override
  String get notesFileName => 'اسم الملف';

  @override
  String get notesFileDuplicate =>
      'هذه الملاحظة موجودة بالفعل. ستؤدي المتابعة إلى إنشاء نسخة أخرى.';

  @override
  String get notesFileUnsupported => 'اختيار الملفات غير متاح على هذا الجهاز.';

  @override
  String get hideKeyboard => 'إخفاء لوحة المفاتيح';

  @override
  String get localDevice => 'تدويناتك على هذا الجهاز فقط';

  @override
  String get settingsDevice => 'على هذا الجهاز';

  @override
  String get storagePrivacy =>
      'تُحفظ التدوينات على هذا الجهاز. بموافقتك، يزامن Denoti التغييرات بين الأجهزة التي تم التحقق منها باستخدام التشفير التام بين الطرفين. يحذف الخادم التغييرات عند تأكيد حفظها أو بعد 30 يومًا كحد أقصى.';

  @override
  String get welcomeTasksDetail => 'مهام لمرة واحدة ومهام متكررة.';

  @override
  String get subtaskList => 'المهام الفرعية';

  @override
  String get subtaskAdd => 'إضافة مهمة فرعية';

  @override
  String get subtaskEdit => 'تعديل المهمة الفرعية';

  @override
  String get subtaskDetails => 'الوصف';

  @override
  String get subtaskClose => 'إكمال المهمة الفرعية';

  @override
  String get subtaskRemoved => 'اكتملت المهمة الفرعية';

  @override
  String get areaCloseToday => 'وضع علامة اكتمال لهذا اليوم';

  @override
  String get areaReopenToday => 'إزالة علامة الاكتمال';

  @override
  String get areaClosedToday => 'تم إكمال المجال لهذا اليوم';

  @override
  String get areaUndo => 'تراجع';

  @override
  String get timerNotifications => 'إشعارات المؤقّت';

  @override
  String get timerLockScreen => 'إظهار على شاشة القفل';

  @override
  String get timerLockDenied =>
      'اسمح بالأنشطة المباشرة لتطبيق Denoti في إعدادات iPhone.';

  @override
  String get timerLockFailed => 'تعذّر عرض المؤقّت على شاشة القفل.';

  @override
  String get timerNextTask => 'التالية';

  @override
  String get timerPause => 'إيقاف مؤقت';

  @override
  String get timerResume => 'استئناف';

  @override
  String get timerEndedBody => 'انتهى الوقت. تحقّق من المؤقّت في Denoti.';

  @override
  String get buildLabel => 'رقم البناء';

  @override
  String get workTimer => 'المؤقّت';

  @override
  String get workEndTime => 'وقت الانتهاء';

  @override
  String get workTimerReset => 'إعادة ضبط المؤقّت';

  @override
  String get workTimerResetHint =>
      'ستتم إعادة ضبط المؤقّت وتصفير الوقت المنقضي.';

  @override
  String get workTimerExpired => 'انتهى الوقت';

  @override
  String get workTimerAlert => 'إشعاري عند انتهاء الوقت';

  @override
  String get workTimerRunning => 'قيد التشغيل';

  @override
  String get subtaskClearConfirm =>
      'هل تريد إكمال المهمة والاحتفاظ بالمهام الفرعية؟';

  @override
  String get workScheduleConfirm =>
      'سيؤدي تغيير الجدول إلى حذف بعض التكرارات مع مؤقّتاتها ومهامها الفرعية. هل تريد حفظ التغييرات؟';

  @override
  String get healthIntegrations => 'عمليات التكامل';

  @override
  String get healthAutoImport => 'الإضافة تلقائيًا إلى اليوميات';

  @override
  String get healthAutoHint =>
      'يتم تحديث مدة النوم ونوع كل تمرين ومدته تلقائيًا، بما في ذلك الأيام السابقة. عند تفعيل المزامنة، تُرسل هذه البيانات إلى أجهزتك الموثوقة.';

  @override
  String get healthAutoRemove =>
      'هل تريد حذف الإجماليات التلقائية للفئات التي أوقفتها من اليوميات والأجهزة المتزامنة؟ ستبقى الإدخالات اليدوية.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'التمارين';

  @override
  String get healthHint =>
      'عاين البيانات المحددة على هذا الـ iPhone. لن يحفظها Denoti في يومياتك أو يرسلها إلى أي خادم.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'في «صحتي»، افتح ملفك الشخصي ← «التطبيقات والخدمات» ← Connect. اسمح بتسجيل النوم والتمارين. أبقِ Garmin Connect مفتوحًا أثناء مزامنة ساعتك. في Denoti، اسمح بقراءة البيانات التي تختارها.';

  @override
  String get healthSourceReview =>
      'عُد إلى Denoti. ستتحدّث المعاينة المفتوحة تلقائيًا. إذا ظهر التمرين نفسه من مصدرين، فأضفه مرة واحدة فقط.';

  @override
  String get healthSources => 'مصادر البيانات';

  @override
  String get healthSourceSetup => 'كيفية ربط التطبيقات';

  @override
  String get healthStravaGuide =>
      'في Strava، انتقل إلى «أنت» ← «الإعدادات» ← «إدارة التطبيقات والأجهزة» ← Health. اضغط على «+» ثم «Connect»، واسمح بتسجيل التمارين وفعّل «Send to Health».';

  @override
  String get healthPolarGuide =>
      'في Polar Flow، انتقل إلى «المزيد» ← «الإعدادات العامة» وفعّل Apple Health. اسمح بتسجيل النوم والتمارين. إذا لم تظهر أي بيانات، فاضغط على «المزامنة الآن».';

  @override
  String get healthOuraGuide =>
      'في قائمة Oura، انتقل إلى «الإعدادات» ← «مشاركة البيانات» ← Apple Health وفعّل «Connect to Health». اسمح بتسجيل التمارين والنوم بما في ذلك مراحله. تتطلب حلقات Oura من الجيل الثالث والإصدارات الأحدث عضوية Oura سارية.';

  @override
  String get healthSleepStages => 'مراحل النوم';

  @override
  String get healthSleepCore => 'النوم الخفيف';

  @override
  String get healthSleepDeep => 'النوم العميق';

  @override
  String get healthSleepREM => 'نوم حركة العين السريعة';

  @override
  String get healthSleepUnspecified => 'مرحلة غير محددة';

  @override
  String get healthAllSources => 'كل المصادر';

  @override
  String get healthWorkoutDuplicate =>
      'ربما سجّل أكثر من مصدر التمرين نفسه. اختر السجل الذي تريد إضافته.';

  @override
  String get healthRead => 'طلب الوصول والمعاينة';

  @override
  String get healthUnavailable =>
      'تطبيق صحتي من Apple غير متاح على هذا الجهاز.';

  @override
  String get healthEmpty => 'لا توجد سجلات متاحة';

  @override
  String get healthHelp =>
      'تحقق من صلاحيات وصول Denoti في صحتي ← الملف الشخصي ← التطبيقات. لا يزال بإمكانك إدخال البيانات يدويًا.';

  @override
  String get healthError => 'تعذرت قراءة البيانات. حاول مرة أخرى.';

  @override
  String get healthCancelled => 'أُلغي الطلب.';

  @override
  String get healthSleepWindow =>
      'يُحسب النوم الليلي ضمن يوم الاستيقاظ. يمكنك إضافة القيلولة بشكل منفصل.';

  @override
  String get healthOverlap => 'تُستبعد التمارين المتداخلة من المجموع.';

  @override
  String get healthWalking => 'المشي';

  @override
  String get healthRunning => 'الجري';

  @override
  String get healthCycling => 'ركوب الدراجات';

  @override
  String get healthSwimming => 'السباحة';

  @override
  String get healthOtherWorkout => 'تمرين آخر';

  @override
  String get healthTotal => 'المجموع';

  @override
  String get healthPreview => 'معاينة';

  @override
  String get healthKm => 'كم';

  @override
  String get healthStrength => 'تمارين القوة';

  @override
  String get healthHiking => 'المشي الجبلي';

  @override
  String get healthYoga => 'اليوغا';

  @override
  String get healthHiit => 'تمارين متقطعة عالية الشدة';

  @override
  String get healthElliptical => 'الجهاز البيضاوي';

  @override
  String get healthRowing => 'التجديف';

  @override
  String get healthPilates => 'البيلاتس';

  @override
  String get healthAdd => 'إضافة إلى اليوم';

  @override
  String get healthSkip => 'تخطي';

  @override
  String get healthAdded => 'تمت الإضافة إلى اليوم';

  @override
  String get healthSkipped => 'تم التخطي';

  @override
  String get healthKeep => 'الاحتفاظ بالإدخال اليدوي';

  @override
  String get healthSeparate => 'احتساب التمرين بشكل منفصل';

  @override
  String get healthConflict => 'هل احتُسب هذا التمرين من قبل؟';

  @override
  String get healthConflictHint =>
      'إذا كان هذا تمرينًا آخر، فاحتسبه بشكل منفصل. سيبقى إدخالك والمؤقت دون تغيير.';

  @override
  String get healthManual => 'إدخال يدوي';

  @override
  String get healthReplace => 'استبدال التمرين المتداخل؟';

  @override
  String get healthReplaceHint => 'سيُحتسب التمرين المحدد فقط ضمن المجموع.';

  @override
  String get healthShowSport => 'إظهار «التمارين» في «يومي»';

  @override
  String get healthClear => 'مسح اختيارات التمارين';

  @override
  String get healthClearHint =>
      'هل تريد إزالة جميع الاختيارات المحفوظة لهذه اليوميات على جهاز iPhone هذا؟ ستبقى سجلات تطبيق «صحتي» والإدخالات اليدوية دون تغيير.';

  @override
  String get healthMissing =>
      'بعض التمارين المؤكدة غير متاحة. تحقق من السجلات والأذونات في تطبيق «صحتي».';

  @override
  String get healthClearDay => 'مسح اختيارات هذا اليوم';

  @override
  String get healthClearDayHint =>
      'هل تريد مسح اختيارات التمارين لهذا اليوم على جهاز iPhone هذا؟ ستبقى الإدخالات اليدوية وبيانات تطبيق «صحتي» دون تغيير.';

  @override
  String get healthWorkoutHint =>
      'تظهر التمارين المؤكدة فقط ضمن «التمارين» على جهاز iPhone هذا. لا تُرسل بياناتك الصحية إلى الخادم أبدًا.';

  @override
  String get healthFrom => 'من تطبيق «صحتي» من Apple';

  @override
  String get healthReview => 'مراجعة التمارين';

  @override
  String get healthNight => 'النوم الليلي';

  @override
  String get healthNap => 'قيلولة';

  @override
  String get healthReviewSleep => 'مراجعة النوم';

  @override
  String get healthSleepHint =>
      'لا تظهر في «النوم» على جهاز iPhone هذا إلا السجلات المؤكدة. تبقى بياناتك على الجهاز.';

  @override
  String get healthSleepManual =>
      'لديك إدخال يدوي بالفعل. يمكنك الاحتفاظ به أو عرض بيانات النوم من «صحتي» بشكل منفصل. لن تُحسب المدة مرتين.';

  @override
  String get healthSleepSeparate => 'عرض بشكل منفصل';

  @override
  String get healthSleepOverlap => 'اختر مصدرًا واحدًا لكل فترة نوم.';

  @override
  String get healthSleepReplace =>
      'هل تريد استبدال المصدر المحدد لفترة النوم هذه؟';

  @override
  String get healthShowSleep => 'إظهار «النوم» في «يومي»';

  @override
  String get healthSleepMissing =>
      'بعض سجلات النوم غير متاحة. تحقق من السجلات والأذونات في تطبيق «صحتي».';

  @override
  String get healthClearSleep => 'مسح اختيارات النوم';

  @override
  String get healthClearSleepDay => 'مسح اختيارات النوم لهذا اليوم';

  @override
  String get healthClearSleepHint =>
      'هل تريد مسح اختيارات النوم لهذه اليوميات على جهاز iPhone هذا؟ ستبقى الإدخالات اليدوية وبيانات تطبيق «صحتي» دون تغيير.';

  @override
  String get healthClearSleepDayHint =>
      'هل تريد مسح اختيارات النوم لهذا اليوم؟ ستبقى الإدخالات اليدوية وبيانات تطبيق «صحتي» دون تغيير.';

  @override
  String get healthAsNap => 'تحديد كقيلولة';

  @override
  String get healthAsNight => 'تحديد كنوم ليلي';
}
