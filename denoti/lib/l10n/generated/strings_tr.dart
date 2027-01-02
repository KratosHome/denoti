// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class StringsTr extends Strings {
  StringsTr([String locale = 'tr']) : super(locale);

  @override
  String get welcomeTitle => 'Gününü ne\ngüzelleştirir?';

  @override
  String get welcomeJournal => 'Ruh hâli ve notlar';

  @override
  String get welcomeJournalDetail =>
      'İş, spor ve ilişkilerini ayrı ayrı puanla.';

  @override
  String get welcomePlans => 'Tekrarlanan planlar';

  @override
  String get welcomePlansDetail => 'Görevler, hatırlatmalar ve alarmlar.';

  @override
  String get welcomeStats => 'İstatistikler ve takvim';

  @override
  String get welcomeStatsDetail => 'Hangi günler daha iyi hissettin?';

  @override
  String get localPhone => 'Kayıtların telefonunda kalır';

  @override
  String get localMac => 'Kayıtların Mac’inde kalır';

  @override
  String get localDetail => 'Ücretsiz, kayıt gerekmez.';

  @override
  String get sync => 'Cihazlar arası eşzamanlama';

  @override
  String get syncDetail => 'Yakında · Aylık 5 ABD doları';

  @override
  String get syncPrivacy =>
      'Sunucu, şifreli değişiklikleri teslim edilene kadar en fazla 30 gün saklar.';

  @override
  String get syncOnlineOnly =>
      'İki cihaz da aynı anda çevrimiçi olmalı. Değişiklikler, diğer cihaz bunları aldığını onaylayana kadar kaynak cihazda kalır.';

  @override
  String get syncConsentRequired =>
      'Gecikmeli teslimat için yeniden onay vermen gerekiyor.';

  @override
  String get syncQueueConsent => 'Gecikmeli teslimatı etkinleştir';

  @override
  String get syncQueueTerms =>
      'Denoti’yi açtığında diğer cihaz çevrimdışı olsa bile değişiklikler otomatik olarak alınır. Eşitleme uçtan uca şifreleme kullanır. Eşitlemeyi kapatırsan aktarım durur. Sunucu, daha önce aldığı değişiklikleri alıcı cihaz kaydettiğini onayladığında veya en geç 30 gün sonra siler.';

  @override
  String get authTitle => 'Hesap';

  @override
  String get authLocal => 'Yerel mod';

  @override
  String get authLocalInfo =>
      'Oturum açtığınızda Denoti, aynı hesaptaki iki cihazda da seçilen kategorilerin geçmişini, değişikliklerini ve silme işlemlerini otomatik olarak eşitler. İlgili kategorileri açarsanız sayacın günlük değerleri ve görevlerin “İlişkiler” alanıyla bağlantıları da eşitlenir.';

  @override
  String get authUnavailable =>
      'Bu sürümde oturum açma henüz yapılandırılmadı.';

  @override
  String get authSignIn => 'Denoti parolası olmadan oturum aç';

  @override
  String get authEnter => 'Denoti’de oturum aç';

  @override
  String authContinueWith(String provider) {
    return '$provider ile oturum aç';
  }

  @override
  String get authConnected => 'Oturum açıldı';

  @override
  String get authMethods => 'Oturum açma yöntemleri';

  @override
  String get authCode => 'Tek kullanımlık kod';

  @override
  String get authCodeHint =>
      'Tarayıcıdaki Denoti sayfasından 12 karakterli kodu kopyala ve 2 dakika içinde buraya yapıştır.';

  @override
  String get authCodeInvalid =>
      'Kod geçersiz veya süresi dolmuş. Oturum açma işlemini yeniden başlat.';

  @override
  String get authLink => 'Oturum açma yöntemi ekle';

  @override
  String get authConfirmLink =>
      'Bu oturum açma yöntemi mevcut profile eklensin mi? Yalnızca kendi hesabını kullan.';

  @override
  String get authConflict =>
      'Bu oturum açma yöntemi başka bir profile bağlı veya zaten eklenmiş.';

  @override
  String get authError => 'Oturum açılamadı. Tekrar dene.';

  @override
  String get authSignOut => 'Oturumu kapat';

  @override
  String get authSessionEnded => 'Oturumun sona erdi. Tekrar oturum aç.';

  @override
  String get authSignOutError =>
      'Sunucudaki oturum sonlandırılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get trustTitle => 'Güvenilir cihazlar';

  @override
  String get trustStart => 'Yeniden bağlan';

  @override
  String get trustHere => 'Bu cihaz';

  @override
  String get trustReady => 'Güvenilir';

  @override
  String get trustRefresh => 'Listeyi yenile';

  @override
  String get trustRevoke => 'Erişimi iptal et';

  @override
  String get trustRevokeHint =>
      'Bu cihazdaki oturum kapatılır. Yerel kayıtlar korunur. Yeniden bağlanmak için cihazda tekrar oturum açın.';

  @override
  String get trustReset => 'Cihaz anahtarını değiştir';

  @override
  String get trustResetHint =>
      'Mevcut anahtar silinecek ve oturum sona erecek. Yeni bir anahtar oluşturmak için tekrar oturum aç.';

  @override
  String get trustDelete => 'Profili sil';

  @override
  String get trustDeleteHint =>
      'Profilin, oturum açma yöntemlerin ve tüm cihazlardaki oturumların kalıcı olarak silinecek. Yerel kayıtların korunacak.';

  @override
  String get trustError =>
      'Erişim doğrulanamadı. Listeyi yenileyip tekrar dene.';

  @override
  String get trustUnlock => 'Anahtar Zinciri erişimine izin ver';

  @override
  String get trustUnlockHint =>
      'Oturumunu geri yüklemek için Denoti’nin macOS Anahtar Zinciri’nde kayıtlı oturumu okumasına izin ver. Parolanı yalnızca sistem penceresine gir.';

  @override
  String get syncAwaitingPair =>
      'Başka bir cihazda aynı hesapla oturum açın. Eşitleme otomatik olarak başlar.';

  @override
  String get syncUpdateDevice => 'Diğer cihazda Denoti’yi güncelleyin ve açın.';

  @override
  String get trustVaultError =>
      'Güvenli depolama alanı kullanılamıyor. Cihazının kilidini açıp tekrar dene.';

  @override
  String get trustSignOutHint =>
      'Oturumu kapattığında bu cihazın anahtarı silinecek. Yerel kayıtların korunacak.';

  @override
  String get syncConflicts => 'Çakışan değişiklikler';

  @override
  String get syncConflictHint =>
      'Hangi sürümü tutacağını seç. Diğer alanlar değişmeyecek.';

  @override
  String get syncNoConflicts => 'Tüm çakışmalar çözüldü.';

  @override
  String get syncQueue => 'Teslimat bekleyenler';

  @override
  String get syncToSend => 'Gönderilmeyi bekliyor';

  @override
  String get syncOnServer => 'Sunucuda';

  @override
  String get syncNeedsChoice => 'Seçim gerekiyor';

  @override
  String get syncCompare => 'Sürümleri karşılaştır';

  @override
  String get syncDecideLater => 'Daha sonra karar ver';

  @override
  String get syncOtherDevice => 'Diğer cihaz';

  @override
  String get syncMergeManually => 'Elle birleştir';

  @override
  String get syncKeepBoth => 'İkisini de sakla';

  @override
  String get syncPreview => 'Önizleme';

  @override
  String get syncOriginal => 'Asıl';

  @override
  String get syncCopy => 'Kopya';

  @override
  String get syncLinks => 'Bağlantılar';

  @override
  String get syncNoLinks => 'Bağlantı yok';

  @override
  String get syncChoose => 'Bu sürümü tut';

  @override
  String get syncRemoved => 'Kaydı sil';

  @override
  String get syncKeep => 'Kaydı tut';

  @override
  String get syncCleared => 'Alanı temizle';

  @override
  String get syncLocalVersion => 'Bu cihazda';

  @override
  String get syncStale => 'Kayıt değişti. Sürümleri tekrar gözden geçir.';

  @override
  String get syncAreaName => 'Alan adı';

  @override
  String get syncAreaIcon => 'Alan simgesi';

  @override
  String get syncAreaQuestion => 'Alan sorusu';

  @override
  String get syncCounterValue => 'Günlük sayaç değeri';

  @override
  String get syncRelationshipLink => 'Görevin “İlişkiler” ile bağlantısı';

  @override
  String get syncEntry => 'Kayıt';

  @override
  String get syncQueueHint =>
      'Her alıcı değişiklikleri kaydettiğini onaylayana kadar değişiklikler bu cihazda sırada bekler. Gecikmeli teslimat açıksa sunucu şifreli değişiklikleri en fazla 30 gün saklar.';

  @override
  String get syncStart => 'Senkronizasyonu aç';

  @override
  String get syncScope =>
      'Doğrulanmış cihazlar yalnızca her iki cihazda da açık olan kategorilerin kayıtlı geçmişini, yeni kayıtlarını, değişikliklerini ve silme işlemlerini eşitler. Seçiminize göre sayacın ayarları ve günlük değerleri ile görevlerin “İlişkiler” alanıyla bağlantıları da buna dahildir.';

  @override
  String get syncCategories => 'Eşitleme kategorileri';

  @override
  String get syncCategoriesHint =>
      'Seçiminiz bu cihaz için geçerlidir. Kayıtlı geçmiş, yeni kayıtlar, değişiklikler ve silme işlemleri yalnızca iki cihazda da açık olan kategoriler için eşitlenir. Bir kategoriyi kapattığınızda ona bağlı kategoriler de kapanır. Yerel veriler korunur. Ekleri ayrıca etkinleştirin.';

  @override
  String syncRequires(String categories) {
    return 'Önce $categories seçeneğini etkinleştirin';
  }

  @override
  String get syncCatDay => 'Günün ruh hâli ve metni';

  @override
  String get syncCatAreas => 'Alanlar, bilgi alanları ve sıralama';

  @override
  String get syncCatEntries => 'Alan kayıtları ve puanları';

  @override
  String get syncCatPlans => 'Görevler, tekrarlar ve alt görevler';

  @override
  String get syncCatNotes => 'Notlar ve bağlantılar';

  @override
  String get syncCatTimers => 'Zamanlayıcılar';

  @override
  String get syncCatGoals => 'Hedefler ve ödüller';

  @override
  String get syncCatReminders => 'Hatırlatmalar ve uyarılar';

  @override
  String get syncCatAlarms => 'Alarmlar';

  @override
  String get syncCatCounter => 'Sayaç ve günlük değerleri';

  @override
  String get syncCatRelationships => 'Görevlerin “İlişkiler” ile bağlantıları';

  @override
  String get syncCatRules => 'Uygulama süre sınırı kuralları';

  @override
  String get syncCatPreferences => 'Dil, tema ve istatistik kartları';

  @override
  String get syncAttachments => 'Sesli notlar ve çizimler';

  @override
  String get syncAttachmentsHint => 'Her iki uyumlu cihazda ayrı ayrı aç.';

  @override
  String get syncAttachmentsConsent =>
      'Doğrulanmış cihazlar, geçmiş günler dâhil tüm kayıtlı günlerin sesli notlarını ve çizimlerini, değişiklikleri ve silme işlemlerini eşzamanlar. Taslaklar ve 5 MiB üzerindeki dosyalar burada kalır. Bu seçeneği kapatmak kayıtlı kopyaları silmez.';

  @override
  String get syncAttachmentsLarge => '5 MiB üzerindeki yerel dosyalar';

  @override
  String get syncAttachmentKeep => 'Eki sakla';

  @override
  String get syncExcluded =>
      '“İlişkiler” alanındaki notlar ve diğer kayıtlar, adet döngüsü verileri, taslaklar, sağlık verileri ve güvenlik ayarları bu cihazda kalır. Sesli notlar ve çizimler için ayrı onay gerekir.';

  @override
  String get syncWaiting => 'Eşitleme bekleniyor';

  @override
  String get syncSending => 'Değişiklikler gönderiliyor…';

  @override
  String get syncOnline => 'Bağlandı';

  @override
  String get syncRetrying => 'Otomatik olarak yeniden denenecek';

  @override
  String get syncLastExchange => 'Son başarılı eşitleme';

  @override
  String get syncNever => 'Henüz eşitleme yapılmadı';

  @override
  String get syncQueued => 'Bunlardan sunucuda olanlar';

  @override
  String get syncExpires => 'En yakın saklama süresi sonu';

  @override
  String get syncNoPackets => 'Kuyruk boş';

  @override
  String get syncRecovering => 'Yeniden karşılaştırılıyor';

  @override
  String get syncFailed => 'Eşitleme başarısız oldu';

  @override
  String get syncConnectionError =>
      'İnternet bağlantını ve sunucuya erişilebildiğini kontrol et.';

  @override
  String get syncLocalError => 'Bu cihazdaki değişiklikler hazırlanamadı.';

  @override
  String get syncNow => 'Şimdi eşitle';

  @override
  String get syncServerMissing => 'Bu sürümde eşitleme sunucusu ayarlanmamış.';

  @override
  String get syncNeedsPeer => 'Başka bir cihaz bekleniyor';

  @override
  String get syncWaitingDelivery => 'Teslim onayı bekleniyor';

  @override
  String get syncReconcileHint =>
      'Saklama süresi doldu. Denoti en son değişiklikleri yeniden gönderecek.';

  @override
  String get supportTitle => 'Destek';

  @override
  String get supportWrite => 'Bize yaz';

  @override
  String get supportIntro =>
      'Denoti ekibi mesajını özel bir Telegram sohbetinde alacak.';

  @override
  String get supportTopic => 'Konu';

  @override
  String get supportBug => 'Hata';

  @override
  String get supportIdea => 'Fikir';

  @override
  String get supportQuestion => 'Soru';

  @override
  String get supportMessage => 'Mesaj';

  @override
  String get supportHint => 'Ne oldu veya neyi iyileştirebiliriz?';

  @override
  String get supportContact => 'İletişim bilgileri';

  @override
  String get supportContactHint => 'E-posta veya @username';

  @override
  String get supportNoContact => 'İletişim bilgilerin olmadan yanıt veremeyiz.';

  @override
  String get supportInvalidContact =>
      'Geçerli bir e-posta adresi veya @username biçiminde Telegram kullanıcı adı gir.';

  @override
  String get supportDevice => 'Platform ve uygulama sürümünü ekle';

  @override
  String get supportPrivacyTitle => 'Gönderilen bilgiler';

  @override
  String get supportScreenshotAdd => 'Ekran görüntüsü ekle';

  @override
  String get supportScreenshot => 'Ekran görüntüsü';

  @override
  String get supportScreenshotPreview => 'Ekran görüntüsünü gör';

  @override
  String get supportScreenshotRemove => 'Ekran görüntüsünü kaldır';

  @override
  String get supportScreenshotError =>
      'Bu görsel açılamadı. Başka bir görsel seç.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Ekran görüntüsüyle en fazla $limit karakter gönderebilirsin. Metni kısalt veya ekran görüntüsünü kaldır.';
  }

  @override
  String get supportPrivacy =>
      'Yalnızca seçtiğin ekran görüntüsü eklenir. Parolaları ve erişim kodlarını gizle. Günlük kayıtların ve hata günlükleri otomatik olarak eklenmez.';

  @override
  String get supportSend => 'Gönder';

  @override
  String get supportSending => 'Gönderiliyor…';

  @override
  String get supportSent => 'Mesaj iletildi';

  @override
  String get supportThanks =>
      'Denoti’yi geliştirmemize yardımcı olduğun için teşekkürler!';

  @override
  String get supportNew => 'Yeni mesaj';

  @override
  String get supportOffline => 'Bağlantı yok';

  @override
  String get supportDraftSaved => 'Taslak bu cihaza kaydedildi.';

  @override
  String get supportDraftError => 'Taslak bu cihaza kaydedilemedi.';

  @override
  String get supportUnknown => 'Onay bekleniyor';

  @override
  String get supportUnknownDetail =>
      'Mesajın ulaşıp ulaşmadığını henüz bilmiyoruz. İki kez göndermemek için durumu kontrol et.';

  @override
  String get supportCheck => 'Durumu kontrol et';

  @override
  String get supportLimited =>
      'Çok fazla istek gönderildi. Bir dakika sonra tekrar dene.';

  @override
  String get supportDailyLimit =>
      'Bu ağdan 24 saat içinde en fazla 5 istek gönderebilirsin. Daha sonra tekrar dene.';

  @override
  String get supportUnavailable => 'Gönderilemedi. Daha sonra tekrar dene.';

  @override
  String get supportInvalid => 'Mesajını ve iletişim bilgilerini kontrol et.';

  @override
  String get supportRetry => 'Tekrar gönder';

  @override
  String get supportNumber => 'Talep numarası';

  @override
  String get supportReply =>
      'Verdiğin iletişim bilgilerini kullanarak yanıt vereceğiz.';

  @override
  String get supportTeam => 'Denoti ekibi';

  @override
  String get supportExplain =>
      'Sorununu anlat veya fikrini paylaş. Abonelik gerekmez.';

  @override
  String get supportRequired => 'Zorunlu';

  @override
  String get supportSyncTitle => 'Değişiklikleri göremiyorsan';

  @override
  String get supportSyncOnline =>
      'Her iki cihazı da internete bağla ve ikisinde de Denoti’yi aç.';

  @override
  String get supportSyncAccount =>
      'İki cihazda da aynı Denoti profilinin seçili olduğundan emin ol.';

  @override
  String get supportSyncTrust =>
      'Her iki cihazın da güvenilir olduğunu ve istediğin veriler için eşzamanlamanın açık olduğunu kontrol et.';

  @override
  String get supportMine => 'Talebim';

  @override
  String get supportNotProvided => 'Belirtilmedi';

  @override
  String get supportCheckInfo =>
      'Durumu kontrol etmek yeni bir talep oluşturmaz.';

  @override
  String get supportChecking => 'Kontrol ediliyor…';

  @override
  String get analyticsTitle => 'Teknik analiz';

  @override
  String get analyticsLocal =>
      'Denoti, günlük istatistiklerini bu cihazda hesaplar.';

  @override
  String get analyticsReport =>
      'İzin verirsen Denoti eşitleme sunucusuna yalnızca uygulama sürümü, platform ve eşitleme sonucunun kategorisi gönderilir. Raporlarda günlük kayıtları veya tanımlayıcılar bulunmaz.';

  @override
  String get analyticsRetention =>
      'Sunucu yalnızca toplam sayıları bellekte tutar ve her gün 00:00 UTC’de sıfırlar.';

  @override
  String get analyticsToggle => 'Teknik rapor gönder';

  @override
  String get analyticsChoice =>
      'Raporları istediğin zaman buradan kapatabilirsin. Eşitleme çalışmaya devam eder.';

  @override
  String get analyticsUnavailable =>
      'Bu sürümde eşitleme sunucusu ayarlanmamış. Rapor gönderilmiyor.';

  @override
  String get planColor => 'Görev rengi';

  @override
  String get colorAuto => 'Otomatik';

  @override
  String get colorAccent => 'Vurgu rengi';

  @override
  String get colorLavender => 'Lavanta';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorMint => 'Nane';

  @override
  String get colorGold => 'Altın';

  @override
  String get colorPink => 'Pembe';

  @override
  String get backupTitle => 'Şifreli yedek';

  @override
  String get backupAutomatic => 'Otomatik yedekleme';

  @override
  String get backupAutomaticHint =>
      'Denoti, son değişiklikten 5 dakika sonra bu cihaza ayrı bir yedek kaydeder.';

  @override
  String get backupAutomaticUnlock =>
      'Denoti’nin anahtarı bu cihazın Anahtar Zinciri’ne kaydetmesi için manuel bir yedek oluştur veya mevcut yedeği doğrula.';

  @override
  String get backupAutomaticActive =>
      'Uygulamanın kilidini açtığında veya uygulamayı yeniden başlattığında yedekleme otomatik olarak devam eder.';

  @override
  String get backupAutomaticKeyError =>
      'Anahtar Zinciri’ndeki yedekleme anahtarına erişilemiyor. Manuel yedeği tekrar doğrula.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Otomatik yedekleme kapalı. Kayıtlı anahtarı silmek için Anahtar Zinciri’nin kilidini aç.';

  @override
  String get backupAutomaticKeyPending => 'Anahtar Zinciri kontrol ediliyor…';

  @override
  String get backupAutomaticFailed => 'Otomatik yedek güncellenemedi.';

  @override
  String get backupAutomaticExport => 'Otomatik yedeği kaydet…';

  @override
  String get backupAutomaticLatest => 'Bu aygıttaki son yedek';

  @override
  String get backupFolderLatest => 'Klasöre son kayıt';

  @override
  String get backupTimeUnknown => 'Henüz veri yok';

  @override
  String get backupFolder => 'Ek yedekleme klasörü';

  @override
  String get backupFolderHint =>
      'Denoti, bu aygıttaki son 7 şifreli yedeği aygıtta veya iCloud Drive’da seçtiğin klasörde saklar.';

  @override
  String get backupFolderChoose => 'Klasör seç…';

  @override
  String get backupFolderChange => 'Klasörü değiştir…';

  @override
  String get backupFolderRemove => 'Bu klasörü kullanmayı bırak';

  @override
  String get backupFolderError =>
      'Klasör kullanılamıyor. Erişim izinlerini kontrol et veya başka bir klasör seç.';

  @override
  String get backupFolderWriteError =>
      'Yerel kopya güvende. Ek kopya kaydedilemedi.';

  @override
  String get backupFolderLocal => 'Yalnızca bu aygıtta';

  @override
  String get backupAutomaticReadError => 'Bu tercih yüklenemedi.';

  @override
  String get backupAutomaticError => 'Tercihin kaydedilemedi. Tekrar dene.';

  @override
  String get backupIntro =>
      'Yedek, günlük kayıtlarını, sesli notları ve çizimleri içerir. Oturum açmadan yedek oluşturabilir ve doğrulayabilirsin.';

  @override
  String get backupPasswordHint =>
      'En az 12 karakterden oluşan ayrı bir parola kullan. Parolanı güvenli bir yerde sakla. Denoti parolanı kurtaramaz.';

  @override
  String get backupCreate => 'Oluştur ve doğrula';

  @override
  String get backupReplace => 'Yedeği değiştir';

  @override
  String get backupReplacePrompt =>
      'Yeni yedek doğrulandıktan sonra önceki yedeğin yerini alsın mı?';

  @override
  String get backupVerify => 'Geri yüklemeyi test et';

  @override
  String get backupSuccess =>
      'Geri yükleme testi başarılı. Günlük kayıtların değişmedi.';

  @override
  String get backupCreateError =>
      'Yedek oluşturulup doğrulanamadı. Boş alanı kontrol edip tekrar dene.';

  @override
  String get backupVerifyError =>
      'Parolanı kontrol et. Yedek hasarlı veya erişilemez durumda olabilir.';

  @override
  String get backupReadError => 'Yedek olup olmadığı kontrol edilemedi.';

  @override
  String get backupTooLarge =>
      'Günlüğün bu cihazda yedeklenemeyecek kadar büyük.';

  @override
  String get backupExport => 'Dosyayı kaydet…';

  @override
  String get backupExportHint =>
      'Dosyada verilerin yedek oluşturulduğu andaki hâli yer alır. Dosyayı açmak için bu yedeğin parolası gerekir.';

  @override
  String get backupExportSuccess => 'Şifrelenmiş dosya kaydedildi.';

  @override
  String get backupExportError =>
      'Dosya kaydedilemedi. Boş alanı kontrol et veya başka bir klasör seç.';

  @override
  String get backupExportStale =>
      'Yerel yedek değişti veya kullanılamıyor. Bilgileri yenileyip tekrar dene.';

  @override
  String get backupImport => 'Dosyadan geri yükle…';

  @override
  String get backupImportHint =>
      'Günlüğünde değişiklik yapmadan seçili yedeği doğrulamak için yedeğin parolasını gir.';

  @override
  String get backupImportCheck => 'Dosyayı doğrula';

  @override
  String get backupImportPreview => 'Önizleme';

  @override
  String get backupImportDate => 'Dosyanın değiştirilme tarihi';

  @override
  String get backupImportAttachments => 'Ekler';

  @override
  String get backupImportWarning =>
      'Geri yükleme, mevcut günlüğünü yedekteki verilerle değiştirir. Yedekte bulunmayan tüm değişiklikler kaybolur.';

  @override
  String get backupImportReadError =>
      'Dosya açılamadı. Erişebildiğin .denoti biçiminde bir yedek seç.';

  @override
  String get backupImportIncompatible =>
      'Denoti’nin bu sürümü, bu yedeğin biçimini veya veri yapısını desteklemiyor.';

  @override
  String get backupImportTooLarge =>
      'Dosya, izin verilen en büyük yedek boyutunu aşıyor.';

  @override
  String get backupRestore => 'Günlüğü geri yükle…';

  @override
  String get backupRestoreConfirm => 'Günlüğü değiştir';

  @override
  String get backupRestoreHint =>
      'Değiştirmeyi onaylamak için bu yedeğin parolasını tekrar gir. Bu cihazda eşzamanlama kapatılacak. Hata oluşursa mevcut verilerin korunacak.';

  @override
  String get backupRestoreProgress => 'Günlük geri yükleniyor…';

  @override
  String get backupRestoreSuccess =>
      'Günlük geri yüklendi. Bu cihazda eşzamanlama kapalı.';

  @override
  String get backupRestoreError =>
      'Günlük geri yüklenemedi. Mevcut verilerin korundu.';

  @override
  String get backupRestorePasswordError =>
      'Yedek parolası yanlış. Tekrar dene.';

  @override
  String get backupRestoreWarning =>
      'Gönderilmemiş değişiklikler kuyruktan silinecek. Sen eşzamanlamayı yeniden açana kadar geri yüklenen kayıtlar yalnızca bu cihazda kalacak.';

  @override
  String get backupRestoreAlarms => 'Geri yüklenen alarmlar duraklatılacak.';

  @override
  String get start => 'Başla';

  @override
  String get storage => 'Veri saklama';

  @override
  String get close => 'Kapat';

  @override
  String get macFree => 'Mac’inde · Ücretsiz';

  @override
  String get phoneFree => 'Telefonunda · Ücretsiz';

  @override
  String get offline =>
      'İnternet olmadan da yazabilirsin. Kayıtların bu cihazda saklanır.';

  @override
  String get comingPrice => 'Yakında · Aylık 5 ABD doları';

  @override
  String get planDetails =>
      'Yalnızca günlüğünü cihazların arasında eşzamanlamak için abonelik gerekecek.';

  @override
  String get goJournal => 'Günlüğü aç';

  @override
  String get day => 'Gün';

  @override
  String get calendar => 'Takvim';

  @override
  String get plans => 'Planlar';

  @override
  String get tasks => 'Görevler';

  @override
  String get reminders => 'Hatırlatmalar';

  @override
  String get alarms => 'Alarmlar';

  @override
  String get alarm => 'Alarm';

  @override
  String get alarmAdd => 'Alarm ekle';

  @override
  String get alarmNew => 'Yeni alarm';

  @override
  String get alarmEdit => 'Alarmı düzenle';

  @override
  String get alarmDelete => 'Alarmı sil';

  @override
  String get alarmRemoveHint =>
      'Bu alarm ve varsa ertelenen uyarısı silinecek.';

  @override
  String get alarmName => 'Alarm adı';

  @override
  String get alarmWake => 'Uyan';

  @override
  String get alarmNext => 'Sonraki alarm';

  @override
  String get alarmEmpty => 'Henüz alarm yok';

  @override
  String get alarmNoNext => 'Planlanmış alarm yok';

  @override
  String get alarmSnooze => '10 dk ertele';

  @override
  String get alarmStop => 'Durdur';

  @override
  String get alarmSnoozed => 'Ertelendi';

  @override
  String get alarmRinging => 'Vakit geldi';

  @override
  String get alarmTest => 'Sesi dene';

  @override
  String get alarmPermission => 'Alarmlara izin ver';

  @override
  String get alarmDenied =>
      'Sistem ayarlarında alarmlar kapalı. Programın kaydedildi.';

  @override
  String get alarmFallback =>
      'Bu aygıtta yalnızca standart anımsatıcılar kullanılabilir. Ses, bildirim ve Odak ayarlarına bağlıdır.';

  @override
  String get alarmLimit =>
      'Bazı alarmlar planlanamadı. Kullanmadığın alarmları kapat veya programı kısalt.';

  @override
  String get alarmPast =>
      'İleri bir saat seç veya yineleme ayarlarını değiştir.';

  @override
  String get alarmDevice => 'Alarmın çalacağı cihaz';

  @override
  String get alarmDeviceHint =>
      'Programı almak ve alarmlara izin vermek için seçtiğin cihazda Denoti’yi aç.';

  @override
  String get alarmSignal => 'Alarm saati';

  @override
  String get alarmEnabled => 'Açık';

  @override
  String get alarmDisabled => 'Kapalı';

  @override
  String get alarmUnavailable =>
      'Alarm kurulamadı. İzinleri kontrol edip tekrar dene.';

  @override
  String get alarmHorizon =>
      'Karmaşık programlarda Denoti yaklaşan alarmları önceden ayarlar. Sonraki alarmları planlamak için uygulamayı düzenli olarak aç.';

  @override
  String get alarmUsage =>
      'Denoti, ekran kilitliyken bile seçtiğin saatte seni uyarmak için alarmları kullanır.';

  @override
  String get alarmPreview => 'Önizleme';

  @override
  String get alarmCancelSnooze => 'Ertelemeyi iptal et';

  @override
  String get alarmCheck => 'Alarmı önizle';

  @override
  String get alarmMacNotice =>
      'Mac bildirimleri kullanır. Ses, bildirim ve Odak ayarlarına bağlıdır. Mac uyku modundayken uyarı sesi duyulmayabilir.';

  @override
  String get alarmHaptics => 'Titreşim';

  @override
  String get alarmHapticsSystem => 'iOS tarafından yönetilir';

  @override
  String get alarmTrial => 'Deneme uyarısı';

  @override
  String get alarmTrialAction => 'Deneme uyarısı planla';

  @override
  String get alarmTrialHint =>
      'Tek seferlik gerçek bir uyarı planlamak için kaydet. Uyarı, sessiz modda bile çalabilir.';

  @override
  String get alarmTrialFallback =>
      'Tek seferlik bir deneme bildirimi planlamak için kaydet.';

  @override
  String get alarmSoundFallback =>
      'Ses kullanılamıyor. Bunun yerine sistem sesi çalacak.';

  @override
  String get newReminder => 'Yeni hatırlatma';

  @override
  String get editReminder => 'Hatırlatmayı düzenle';

  @override
  String get addReminder => 'Hatırlatma ekle';

  @override
  String get createReminder => 'Hatırlatma oluştur';

  @override
  String get deleteReminder => 'Hatırlatmayı sil';

  @override
  String get deleteReminderHint =>
      'Bu hatırlatma ve gelecekteki tüm bildirimleri silinecek.';

  @override
  String get reminderText => 'Hatırlatma metni';

  @override
  String get reminderPlaceholder => 'Örneğin, çiçekleri sula';

  @override
  String get reminderTimes => 'Bildirim saatleri';

  @override
  String get reminderTimeHint =>
      'Günde en fazla üç kez. Her bildirim ayrı sayılır.';

  @override
  String get addTime => 'Saat ekle';

  @override
  String get removeTime => 'Saati kaldır';

  @override
  String get duplicateTime => 'Bu saat zaten seçili';

  @override
  String get noReminderTimes =>
      'Tüm bildirim saatleri geçti. Saati veya tarihi değiştir.';

  @override
  String get activeReminders => 'Etkin';

  @override
  String get taskReminders => 'Görev hatırlatmaları';

  @override
  String get noReminders => 'Henüz hatırlatma yok';

  @override
  String get noRemindersHint =>
      'Bildirim almak istediğin günleri ve saatleri seç.';

  @override
  String get pauseReminder => 'Duraklat';

  @override
  String get resumeReminder => 'Sürdür';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String get active => 'Etkin';

  @override
  String get ended => 'Sona erdi';

  @override
  String get nextAlert => 'Sonraki bildirim';

  @override
  String get alertSound => 'Ses';

  @override
  String get alertSounds => 'Bildirim sesleri';

  @override
  String get alerts => 'Bildirimler';

  @override
  String get alertOff => 'Bildirim yok';

  @override
  String get alertAtStart => 'Başlangıçta';

  @override
  String get alertBefore => 'Başlangıçtan önce';

  @override
  String get alertDenied =>
      'Bildirimler kapalı. Sistem ayarlarından bildirimlere izin ver.';

  @override
  String get alertFailed => 'Bildirimler güncellenemedi. Tekrar dene.';

  @override
  String get enableAlerts => 'Bildirimleri aç';

  @override
  String get alertEnabled => 'Bildirimlere izin verildi';

  @override
  String get alertHorizon =>
      'Denoti sıradaki en fazla 60 bildirimi planlar. Programı güncellemek için uygulamayı aç.';

  @override
  String get soundSystem => 'Sistem sesi';

  @override
  String get soundSilent => 'Sessiz';

  @override
  String get soundInherit => 'Varsayılan';

  @override
  String get soundDew => 'Damla';

  @override
  String get soundOrbit => 'Yumuşak notalar';

  @override
  String get soundChime => 'Çan';

  @override
  String get soundTide => 'Gelgit';

  @override
  String get soundAdd => 'Sesi içe aktar';

  @override
  String get soundBuiltIn => 'Yerleşik sesler';

  @override
  String get soundCustom => 'Seslerim';

  @override
  String get soundPreview => 'Dinle';

  @override
  String get soundRemove => 'Sesi sil';

  @override
  String get soundRemoveHint => 'Bu sesi kullanan ayarlar varsayılana dönecek.';

  @override
  String get soundInvalid => 'Ses açılamadı. Başka bir ses dosyası seç.';

  @override
  String get soundLimit => '30 saniyeden kısa bir ses dosyası seç.';

  @override
  String get soundGroups => 'Bildirim türleri';

  @override
  String get soundAreaHint =>
      'Alan sesi grup sesinden önceliklidir. Her hatırlatma için ayrı bir ses de seçebilirsin.';

  @override
  String get soundImportHint =>
      'Ses 30 saniyeden kısa olmalıdır. Dosya bu cihazda saklanır.';

  @override
  String get reminderLabel => 'Hatırlatma';

  @override
  String get planAdd => 'Görev ekle';

  @override
  String get planNew => 'Yeni görev';

  @override
  String get planCreate => 'Görev oluştur';

  @override
  String get planNameHint => 'Örneğin, nehir kenarında yürüyüş';

  @override
  String get planEdit => 'Görevi düzenle';

  @override
  String get planRemove => 'Görevi sil';

  @override
  String get planRemoveConfirm => 'Görev silinsin mi?';

  @override
  String get planOnlyThis => 'Yalnızca bu görev';

  @override
  String get planFollowing => 'Bu ve sonraki görevler';

  @override
  String get planOnce => 'Bir kez';

  @override
  String get planDaily => 'Her gün';

  @override
  String get planWeekly => 'Gün seç';

  @override
  String get planWeekdays => 'Hafta içi';

  @override
  String get planRepeat => 'Tekrar';

  @override
  String get planChooseDays => 'Haftanın en az bir gününü seç';

  @override
  String get planNoArea => 'Alan yok';

  @override
  String get planDate => 'Tarih';

  @override
  String get planTime => 'Saat';

  @override
  String get planPending => 'Planlananlar';

  @override
  String get planCompleted => 'Tamamlananlar';

  @override
  String get planEmpty => 'Bu gün için görev yok';

  @override
  String get planNext => 'Sonraki tekrar';

  @override
  String get planPrevWeek => 'Önceki hafta';

  @override
  String get planNextWeek => 'Sonraki hafta';

  @override
  String get planError => 'Değişiklikler kaydedilemedi. Tekrar dene.';

  @override
  String get planUndo => 'Tamamlanmadı olarak işaretle';

  @override
  String get planCheck => 'Tamamlandı olarak işaretle';

  @override
  String get planAllDone => 'Tüm görevler tamamlandı';

  @override
  String get planOnceHint => 'Bu görev tamamlandıktan sonra tekrarlanmaz.';

  @override
  String get planDailyHint => 'Bu görev her gün görünecek.';

  @override
  String get planScope => 'Neyi değiştirmek istiyorsun?';

  @override
  String get planSeriesHint => 'Önceki günler değişmeyecek.';

  @override
  String get repeatNone => 'Tekrarlama';

  @override
  String get repeatWeekends => 'Hafta sonu';

  @override
  String get repeatWeekly => 'Her hafta';

  @override
  String get repeatMonthly => 'Her ay';

  @override
  String get repeatYearly => 'Her yıl';

  @override
  String get repeatCustom => 'Özel program';

  @override
  String get repeatCustomHint => 'Aralık, haftanın veya ayın günleri';

  @override
  String get repeatApply => 'Uygula';

  @override
  String get repeatEnd => 'Bitiş';

  @override
  String get repeatNever => 'Hiçbir zaman';

  @override
  String get repeatUnlimited => 'Bitiş tarihi yok';

  @override
  String get repeatUntil => 'Belirli bir tarihte';

  @override
  String get repeatCount => 'Belirli sayıda tekrardan sonra';

  @override
  String get repeatCountHint => 'Her tekrar ayrı sayılır.';

  @override
  String get repeatInclusive => 'Bu tarih dahil';

  @override
  String get repeatEndTitle => 'Tekrarlar ne zaman bitsin?';

  @override
  String get repeatDays => 'Gün';

  @override
  String get repeatWeeks => 'Hafta';

  @override
  String get repeatMonths => 'Ay';

  @override
  String get repeatYears => 'Yıl';

  @override
  String get repeatDayUnit => 'gün';

  @override
  String get repeatWeekUnit => 'hafta';

  @override
  String get repeatMonthUnit => 'ay';

  @override
  String get repeatYearUnit => 'yıl';

  @override
  String get repeatEvery => 'Tekrar aralığı';

  @override
  String get repeatOnDays => 'Haftanın günleri';

  @override
  String get repeatByDate => 'Tarihe göre';

  @override
  String get repeatByWeekday => 'Haftanın gününe göre';

  @override
  String get repeatOrdinal => 'Ayın haftası';

  @override
  String get repeatFirst => 'Birinci';

  @override
  String get repeatSecond => 'İkinci';

  @override
  String get repeatThird => 'Üçüncü';

  @override
  String get repeatFourth => 'Dördüncü';

  @override
  String get repeatLast => 'Son';

  @override
  String get repeatDayOfMonth => 'Ayın günü';

  @override
  String get repeatSchedule => 'Program';

  @override
  String get repeatNoDates =>
      'Bu programa uyan tarih yok. Tekrar kuralını veya bitiş tarihini değiştir.';

  @override
  String get repeatMonday => 'Hafta pazartesi günü başlar.';

  @override
  String get repeatUpcoming => 'Yaklaşan tarihler';

  @override
  String get repeatShortMonth =>
      'Seçilen gün o ayda yoksa görev ayın son gününe denk gelir. Sonraki tekrarlar yine seçilen güne göre hesaplanır.';

  @override
  String repeatEveryDays(String value) {
    return '$value günde bir';
  }

  @override
  String repeatEveryWeeks(String value) {
    return '$value haftada bir';
  }

  @override
  String repeatEveryMonths(String value) {
    return '$value ayda bir';
  }

  @override
  String repeatEveryYears(String value) {
    return '$value yılda bir';
  }

  @override
  String repeatOnDate(String value) {
    return 'Ayın $value. günü';
  }

  @override
  String repeatUpTo(String value) {
    return '$value dahil';
  }

  @override
  String repeatAfter(String value) {
    return '$value tekrardan sonra';
  }

  @override
  String get stats => 'İstatistikler';

  @override
  String get apps => 'Uygulamalar';

  @override
  String get usageDevices => 'Cihaza göre';

  @override
  String get usagePhone => 'Telefon';

  @override
  String get usageComputer => 'Bilgisayar';

  @override
  String get usageSum => 'Cihazların toplam süresi';

  @override
  String get usageSumHint =>
      'Cihazları aynı anda kullandığında her birinin süresi ayrı sayılır. Sınırlar her cihazda bağımsız uygulanır.';

  @override
  String get usageShare => 'Günlük toplamları paylaş';

  @override
  String get usageShareHint =>
      'Yalnızca günlük süre ve cihaz türü paylaşılır. Uygulama adları paylaşılmaz. Paylaşımı kapatırsan toplamlar sonraki eşitlemede kaldırılır.';

  @override
  String get usageManual => 'Günlük süreyi gir';

  @override
  String get usageManualSource => 'Elle girildi';

  @override
  String get usageAppleHint =>
      'Apple, ekran süresini yalnızca sistem raporunda gösterir. iPhone kullanımını bilgisayarında görmek için günlük toplamı elle gir.';

  @override
  String get usageWaiting => 'İki cihazda da günlük toplam paylaşımını aç.';

  @override
  String get usageNoSource => 'Cihaz bu dönem için veri göndermedi.';

  @override
  String get usageUpdated => 'Güncellendi';

  @override
  String get usageInvalid => '0 ile 24 saat arasında bir süre gir.';

  @override
  String get usageNotConnected =>
      'Toplamları paylaşmak için iki cihazda da Denoti eşitlemesini aç.';

  @override
  String get usageUpgrade =>
      'Sunucunun ve iki cihazın da toplam paylaşımını desteklemesi gerekir.';

  @override
  String get usagePartial => 'Yalnızca veri olan günler hesaba katılır.';

  @override
  String get usageClear => 'Günlük toplamı kaldır';

  @override
  String get usageDeviceLocal => 'Bu cihaz';

  @override
  String get usageAutomatic => 'Otomatik';

  @override
  String get usageOff => 'Süre takibi kapalı';

  @override
  String get appTimeTitle => 'Uygulama kullanım süresi';

  @override
  String get appTimeEmpty => 'Bu dönem için henüz veri yok';

  @override
  String get appTimeUnavailable => 'Bu sürümde otomatik takip kullanılamıyor.';

  @override
  String get appTimePermission => 'Süre takibine izin verilsin mi?';

  @override
  String get appTimeConsent =>
      'Denoti’ye Ekran Süresi erişimi ver. Bu izni sistem ayarlarından geri alabilirsin.';

  @override
  String get appTimeAndroidConsent =>
      'Android ayarlarında Denoti’ye kullanım istatistiklerine erişim izni ver. Uygulama bazındaki veriler bu cihazda kalır. Günlük toplam yalnızca izninle paylaşılır.';

  @override
  String get appTimeAndroidSettings => 'Ayarları aç';

  @override
  String get appTimeAndroidAlerts =>
      'Uygulamayı kullanmaya devam edebilirsin. Android bildirimleri gecikmeli iletebilir.';

  @override
  String get appTimeAndroidTask =>
      'Rapor, uygulamada geçirdiğin sürenin tamamını içerir. Görev zamanlayıcısı bağımsız çalışır.';

  @override
  String get appTimeAllow => 'Erişime izin ver';

  @override
  String get appTimeDenied =>
      'Ekran Süresi erişimi kapalı. Sistem ayarlarını kontrol et.';

  @override
  String get appTimeCheck => 'Erişimi kontrol et';

  @override
  String get appTimeAppleGuide =>
      'Ayarlar’da Ekran Süresi’ni aç ve Uygulama ve Web Sitesi Etkinliği’ni etkinleştir. Sistem, Denoti kapalıyken de süreyi kaydeder.';

  @override
  String get appTimePrivacy => 'Denoti ekran içeriğini okumaz.';

  @override
  String get appTimeTracking => 'Süre takibi';

  @override
  String get appTimeTrackingHint =>
      'Bu özelliği açtığında Denoti çalıştığı sürece etkin uygulamada geçirdiğin süreyi kaydeder. Uygulama bazındaki veriler bu cihazda kalır. Günlük toplam yalnızca izninle paylaşılır.';

  @override
  String get appTimeDesktopHint =>
      'Denoti çalıştığı sürece etkin uygulamada geçirdiğin süreyi kaydeder. Uygulama bazındaki veriler bu cihazda kalır. Günlük toplam yalnızca izninle paylaşılır.';

  @override
  String get appTimeWayland =>
      'Denoti bu Wayland oturumunda etkin uygulamayı belirleyemiyor. Görev zamanlayıcısını kullanabilir veya bir X11 oturumuna geçebilirsin.';

  @override
  String get appTimeIdle =>
      '5 dakika boyunca işlem yapılmazsa süre takibi duraklatılır.';

  @override
  String get appTimeWaiting =>
      'Birkaç saniye başka bir uygulama kullan, sonra buraya dön.';

  @override
  String get appTimeError => 'Süre takibi güncellenemedi. Tekrar dene.';

  @override
  String get appTimeManual =>
      'Süreyi elle takip etmek için görevdeki zamanlayıcıyı başlat.';

  @override
  String get appTimeTasks => 'Görevlere git';

  @override
  String get appTimeLink => 'Günlüğe bağla';

  @override
  String get appTimeByArea => 'Alana göre';

  @override
  String get appTimeUnlinked => 'Bağlantı yok';

  @override
  String get appTimeAutomatic =>
      'Uygulamada geçirdiğin sürenin tamamı seçilen alana dahil edilir.';

  @override
  String get appTimeDuringTask =>
      'Yalnızca seçilen görevin veya alt görevlerinden birinin zamanlayıcısı çalışırken uygulamada geçirdiğin süre sayılır. Zamanlayıcı bundan etkilenmez.';

  @override
  String get appTimeSelectApps => 'Uygulamaları seç';

  @override
  String get appTimeFilterHint =>
      'Kategorileri ve web sitelerini dahil etmeden uygulamaları tek tek seç. Rapor, uygulamaların toplam kullanım süresini zamanlayıcıdan ayrı gösterir.';

  @override
  String get appTimeNoTask => 'Görev yok';

  @override
  String get appTimeLinkError => 'Bağlantı değiştirilemedi. Tekrar dene.';

  @override
  String get appTimeAllApps => 'Tüm uygulamalar';

  @override
  String get appRules => 'Ortak kurallar';

  @override
  String get appRuleName => 'Kural adı';

  @override
  String get appRuleCreate => 'Ortak kural oluştur';

  @override
  String get appRuleUse => 'Kuralı uygula';

  @override
  String get appRulesHint =>
      'Kural adı, süre sınırı, hatırlatıcılar ve günlük bağlantısı doğrulanmış cihazlar arasında eşitlenir. Uygulamayı her cihazda ayrı ayrı seç. Kullanım süresi ve engelleme ayarları yalnızca ilgili cihazda kalır.';

  @override
  String get appRuleStop => 'Uygulama bağlantısını kaldır';

  @override
  String get appRuleStopHint => 'Mevcut ayarlar bu cihazda kalır.';

  @override
  String get appRuleDelete => 'Kural tüm cihazlardan silinsin mi?';

  @override
  String get appRulePending => 'Değişiklikleri incele';

  @override
  String get appRulesUpdate =>
      'Kuralları paylaşmak için her iki cihazda ve sunucuda Denoti’yi güncelle.';

  @override
  String get appRulesOffline =>
      'Kuralları paylaşmak için günlük eşitlemesini aç.';

  @override
  String get appRulePrivate => 'Bu bağlantı diğer cihazlarla paylaşılamaz.';

  @override
  String get appLimits => 'Süre sınırları';

  @override
  String get appLimit => 'Süre sınırı';

  @override
  String get appLimitAdd => 'Sınır ekle';

  @override
  String get appLimitRemove => 'Sınırı kaldır';

  @override
  String get appLimitDaily => 'Günlük';

  @override
  String get appLimitWeekly => 'Haftalık';

  @override
  String get appLimitMonthly => 'Aylık';

  @override
  String get appLimitCustom => 'Özel dönem';

  @override
  String get appLimitGoal => 'Dönem hedefi';

  @override
  String get appLimitLeft => 'Kalan süre';

  @override
  String get appLimitReached => 'Sınıra ulaşıldı';

  @override
  String get appLimitOver => 'Aşılan süre';

  @override
  String get appLimitUpcoming => 'Henüz başlamadı';

  @override
  String get appLimitEnded => 'Dönem sona erdi';

  @override
  String get appLimitUsed => 'Kullanılan süre';

  @override
  String get appLimitHint =>
      'Sınır, seçilen dönemde uygulamayı ne kadar kullandığını gösterir. Uygulamayı kullanmaya devam edebilirsin.';

  @override
  String get appLimitSelect =>
      'Kategori veya web sitesi seçmeden tek bir uygulama seç.';

  @override
  String get appLimitError => 'Sınırlar güncellenemedi. Tekrar dene.';

  @override
  String get appLimitMax => 'En fazla';

  @override
  String get appLimitAtEnd => 'Sınıra ulaşıldığında';

  @override
  String get appLimitNotifyHint =>
      'Süre dolduğunda bildirim alırsın. İstersen önceden de uyarı alabilirsin.';

  @override
  String appLimitWarning(int minutes) {
    return 'Sınıra ulaşmana $minutes dakika kaldı.';
  }

  @override
  String get appLimitRestrict => 'Erişimi kısıtla';

  @override
  String get appLimitRestricted => 'Erişim kısıtlandı';

  @override
  String appLimitRestore(String date) {
    return '$date günü saat 00.00’da uygulamayı tekrar kullanabilirsin.';
  }

  @override
  String get appLimitRestrictHint =>
      'Süre dolduğunda Ekran Süresi uygulamaya erişimi engeller.';

  @override
  String get appLimitAlertsOnly => 'Yalnızca bildirimler';

  @override
  String get appLimitRestrictError =>
      'Kısıtlama ayarlanamadı. Ekran Süresi erişimini kontrol edip tekrar dene.';

  @override
  String get appLimitGoalHint =>
      '7 günden uzun dönemlerde bu cihaz yalnızca kullanım süresini gösterir. Bildirim göndermez ve uygulamayı engellemez.';

  @override
  String get appLimitMonitorError =>
      'Bu sınır için bildirimler açılamadı. Başka bir sınırı kapatmayı veya dönemi değiştirmeyi dene.';

  @override
  String get settings => 'Ayarlar';

  @override
  String get settingsJournal => 'Günlüğüm';

  @override
  String get settingsData => 'Verilerim';

  @override
  String get settingsOffline => 'İnternetsiz çalışır';

  @override
  String get settingsOn => 'Açık';

  @override
  String get settingsOff => 'Kapalı';

  @override
  String get settingsVisibleAreas => 'Günlükte';

  @override
  String get settingsCustomSounds => 'Değiştirilen sesler';

  @override
  String get settingsSystemSounds => 'Sistem sesleri';

  @override
  String get settingsSync => 'Eşzamanlama';

  @override
  String get settingsSoon => 'Yakında';

  @override
  String get settingsFree => 'Ücretsiz';

  @override
  String get settingsNow => 'Şimdi';

  @override
  String get settingsPrice => 'Aylık 5 ABD doları';

  @override
  String get settingsPhone => 'Telefonunda';

  @override
  String get settingsMac => 'Mac’inde';

  @override
  String get settingsSyncInfo =>
      'Denoti’yi açtığında diğer cihaz çevrimdışı olsa bile değişiklikler otomatik olarak alınır.';

  @override
  String get protectTitle => 'Uygulama koruması';

  @override
  String get protectEnabled => 'Günlük korunuyor';

  @override
  String get protectDisabled => 'Parolasız erişim';

  @override
  String get protectIntro =>
      'Bu cihazda günlüğünü yalnızca senin açabilmen için bir parola oluştur.';

  @override
  String get protectLocal => 'Parola yalnızca bu cihazda geçerlidir.';

  @override
  String get protectUnlocking => 'Kilit açma';

  @override
  String get protectAppPassword => 'Uygulama parolası';

  @override
  String get protectPassword => 'Parola';

  @override
  String get protectCreate => 'Parola oluştur';

  @override
  String get protectChange => 'Parolayı değiştir';

  @override
  String get protectDisable => 'Korumayı kapat';

  @override
  String get protectDisableHint =>
      'Korumayı kapattığında günlük parolasız açılır.';

  @override
  String get protectBioHint => 'Parola girmek yerine kullan';

  @override
  String get protectBioUnavailable =>
      'Biyometrik doğrulama kullanılamıyor. Parolanı kullan.';

  @override
  String get protectBioReason =>
      'Denoti günlüğünü açmak için kimliğini doğrula.';

  @override
  String get protectConfirm => 'Kimliğini doğrula';

  @override
  String get protectAuto => 'Otomatik kilit';

  @override
  String get protectWhen => 'Uygulamadan çıkınca günlük ne zaman kilitlensin?';

  @override
  String get protectNow => 'Hemen';

  @override
  String get protectOne => '1 dakika sonra';

  @override
  String get protectFive => '5 dakika sonra';

  @override
  String get protectLock => 'Şimdi kilitle';

  @override
  String get protectNew => 'Yeni parola';

  @override
  String get protectHeading => 'Günlük parolası';

  @override
  String get protectCurrent => 'Mevcut parola';

  @override
  String get protectRepeat => 'Parolayı tekrar gir';

  @override
  String get protectMinimum => 'En az 8 karakter';

  @override
  String get protectMatches => 'Parolalar eşleşiyor';

  @override
  String get protectMismatch => 'Parolalar eşleşmiyor';

  @override
  String get protectSave => 'Parolayı kaydet';

  @override
  String get protectSaved => 'Parola kaydedildi';

  @override
  String get protectChanged => 'Parola değiştirildi';

  @override
  String get protectNext => 'Bir sonraki girişinde yeni parolanı gir.';

  @override
  String get protectCheck => 'Kilidi dene';

  @override
  String get protectCheckHint =>
      'Giriş ekranını görmek için günlüğünü şimdi kilitle.';

  @override
  String get protectLocked => 'Günlük kilitli';

  @override
  String get protectEnter => 'Uygulama parolanı gir.';

  @override
  String get protectOpen => 'Günlüğü aç';

  @override
  String get protectInvalid => 'Parola yanlış. Tekrar dene.';

  @override
  String get protectWait =>
      'Çok fazla deneme yaptın. Birkaç dakika bekle veya erişimini geri al.';

  @override
  String get protectForgot => 'Parolanı mı unuttun?';

  @override
  String get protectRecover => 'Erişimi geri al';

  @override
  String get protectRecoveryHint =>
      'Sistemin kimlik doğrulamasıyla parolanı sıfırlayabilirsin. Cihazın kilit kodunu veya parolasını bilen herkes bunu yapabilir.';

  @override
  String get protectRecoveryReason =>
      'Denoti parolanı sıfırlamak için kimliğini doğrula.';

  @override
  String get protectRecoveryFailed =>
      'Kimliğin doğrulanamadı. Cihazın güvenlik ayarlarını kontrol et.';

  @override
  String get protectError => 'Koruma durumu kontrol edilemedi. Tekrar dene.';

  @override
  String get protectShow => 'Parolayı göster';

  @override
  String get protectHide => 'Parolayı gizle';

  @override
  String get protectBiometrics => 'Biyometrik doğrulama';

  @override
  String protectBiometricLogin(String method) {
    return '$method ile giriş yap';
  }

  @override
  String protectEnterBio(String method) {
    return 'Uygulama parolanı gir veya $method kullan.';
  }

  @override
  String protectNextBio(String method) {
    return 'Bir sonraki girişinde yeni parolanı gir veya $method kullan.';
  }

  @override
  String get myDay => 'Günüm';

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String get moodTitle => 'Günün nasıl geçti?';

  @override
  String get mood1 => 'Çok kötü';

  @override
  String get mood2 => 'Kötü';

  @override
  String get mood3 => 'İdare eder';

  @override
  String get mood4 => 'İyi';

  @override
  String get mood5 => 'Harika';

  @override
  String get note => 'Notum';

  @override
  String get noteHint => 'Bugün aklında ne kaldı?';

  @override
  String get save => 'Kaydet';

  @override
  String get saveError => 'Kaydedilemedi. Tekrar dene.';

  @override
  String get readError =>
      'Kayıtların okunamadı. Hâlâ bu cihazda saklanıyorlar.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLocalOnly => 'Tema yalnızca bu cihazda';

  @override
  String get themeLocalHint => 'Hesabın en son temasına dönmek için kapat.';

  @override
  String get themeSharedHint =>
      'Tema şu anda ortak. Geçerli temayı burada tutmak için aç.';

  @override
  String get themeOrbit => 'Yörünge';

  @override
  String get themePorcelain => 'Porselen';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Akşam kızıllığı';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Standart';

  @override
  String get themeHoliday => 'Bayramlar';

  @override
  String themeBase(String name) {
    return 'Ana tema · $name';
  }

  @override
  String themeActive(String name) {
    return 'Şimdi · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date tarihinde “$name” geri dönecek';
  }

  @override
  String themeUntil(String date) {
    return 'Son gün · $date';
  }

  @override
  String get holidayEnabled => 'Bayramlarda temayı değiştir';

  @override
  String get holidayHint => 'Bayramdan 7 gün önce ve 7 gün sonra';

  @override
  String get holidayCalendar => 'Bayram takvimi';

  @override
  String get holidayAutomatic => 'Otomatik';

  @override
  String get holidayInternational => 'Uluslararası günler';

  @override
  String holidayDeviceRegion(String name) {
    return 'Cihaz bölgesi · $name';
  }

  @override
  String get holidayLanguageHint => 'Uygulamanın dili değişmez';

  @override
  String get holidayRegionSearch => 'Ülke veya bölge';

  @override
  String get holidayRegions => 'Ülkeler ve bölgeler';

  @override
  String get holidayNow => 'Şimdi';

  @override
  String get holidayUpNext => 'Sonraki tema';

  @override
  String holidayFrom(String date, String name) {
    return '$date itibarıyla — $name';
  }

  @override
  String get holidayPreview => 'Önizleme';

  @override
  String get holidayPreviewAction => 'Temayı önizle';

  @override
  String get holidayPreviewTitle => 'Tema önizlemeleri';

  @override
  String get holidayBrowse => 'Tüm bayramlar';

  @override
  String get holidayCatalog => 'Bayram temaları';

  @override
  String get holidayPreviewHint => 'Önizleme ana temayı değiştirmez';

  @override
  String get holidaySearch => 'Bayram adı';

  @override
  String get holidayEndPreview => 'Önizlemeyi bitir';

  @override
  String get holidayDisable => 'Bayram temalarını kapat';

  @override
  String get holidayEmpty => 'Henüz bayram teması yok';

  @override
  String get holidayEmptyHint =>
      'İlk temalar kullanıma sunulduğunda otomatik geçişi buradan açabilirsin.';

  @override
  String get holidayBackToStandard => 'Standart temalara dön';

  @override
  String get holidayNoResults => 'Sonuç bulunamadı';

  @override
  String get holidayNoUpcoming => 'Planlanmış değişiklik yok';

  @override
  String get holidayLocalHint => 'Temalar ve takvim bu cihazda kayıtlı';

  @override
  String get holidaySharedHint =>
      'Temalar ve tatil takvimi uyumlu cihazlar arasında eşitlenir';

  @override
  String get holidayNewYear => 'Yılbaşı';

  @override
  String get holidayChristmas => 'Noel';

  @override
  String get holidayEaster => 'Paskalya';

  @override
  String get holidayValentinesDay => 'Sevgililer Günü';

  @override
  String get holidayHalloween => 'Cadılar Bayramı';

  @override
  String get holidayLabourDay => 'Emek ve Dayanışma Günü';

  @override
  String get holidayPolandConstitution => 'Polonya Anayasa Günü';

  @override
  String get holidayVyshyvanka => 'Ukrayna İşlemeli Gömlek Günü';

  @override
  String get holidayUkraineConstitution => 'Ukrayna Anayasa Günü';

  @override
  String get holidayUkraineIndependence => 'Ukrayna Bağımsızlık Günü';

  @override
  String get holidaySaintNicholas => 'Aziz Nikola Günü';

  @override
  String get holidaySpringFestival => 'Bahar Bayramı';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Ramazan Bayramı';

  @override
  String get holidayEidAlAdha => 'Kurban Bayramı';

  @override
  String get holidayDiwali => 'Divali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Şükran Günü';

  @override
  String get holidayCanadaDay => 'Kanada Günü';

  @override
  String get holidayUsIndependence => 'ABD Bağımsızlık Günü';

  @override
  String get holidayQuebecNationalDay => 'Québec Ulusal Günü';

  @override
  String get holidayBastilleDay => 'Fransa Ulusal Bayramı';

  @override
  String get holidayKingsDay => 'Kral Günü';

  @override
  String get holidayBelgiumNationalDay => 'Belçika Ulusal Bayramı';

  @override
  String get holidayGermanUnity => 'Alman Birliği Günü';

  @override
  String get holidayPolandIndependence => 'Polonya Bağımsızlık Günü';

  @override
  String get holidayItalyRepublic => 'İtalya Cumhuriyet Bayramı';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Üç Kral Günü';

  @override
  String get holidaySpainNationalDay => 'İspanya Ulusal Bayramı';

  @override
  String get holidayPortugalFreedom => 'Özgürlük Günü';

  @override
  String get holidayPortugalDay => 'Portekiz Günü';

  @override
  String get holidayBrazilCarnival => 'Brezilya Karnavalı';

  @override
  String get holidayBrazilIndependence => 'Brezilya Bağımsızlık Günü';

  @override
  String get holidayMexicoIndependence => 'Meksika Bağımsızlık Günü';

  @override
  String get holidayDayOfTheDead => 'Ölüler Günü';

  @override
  String get holidayLanternFestival => 'Fener Festivali';

  @override
  String get holidayDragonBoat => 'Ejderha Teknesi Festivali';

  @override
  String get holidayMidAutumn => 'Sonbahar Ortası Festivali';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Yeşillik Günü';

  @override
  String get holidayChildrensDay => 'Çocuk Günü';

  @override
  String get holidayMarineDay => 'Deniz Günü';

  @override
  String get holidayMountainDay => 'Dağ Günü';

  @override
  String get holidayHangulDay => 'Hangıl Günü';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Vietnam Bağımsızlık Günü';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Hindistan Cumhuriyet Bayramı';

  @override
  String get holidayIndiaIndependence => 'Hindistan Bağımsızlık Günü';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Bengal Yeni Yılı';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence => 'Endonezya Bağımsızlık Günü';

  @override
  String get holidayBangladeshIndependence => 'Bangladeş Bağımsızlık Günü';

  @override
  String get holidayUaeUnion => 'BAE Birlik Günü';

  @override
  String get holidayShamElNessim => 'Şem en-Nesim';

  @override
  String get holidayTurkeyChildren => 'Ulusal Egemenlik ve Çocuk Bayramı';

  @override
  String get holidayTurkeyRepublic => 'Cumhuriyet Bayramı';

  @override
  String get holidaySaintDavid => 'Aziz David Günü';

  @override
  String get holidaySaintGeorge => 'Aziz George Günü';

  @override
  String get holidayWomensDay => 'Dünya Kadınlar Günü';

  @override
  String get holidaySaintPatrick => 'Aziz Patrick Günü';

  @override
  String get holidayAprilFools => '1 Nisan Şaka Günü';

  @override
  String get holidayInternationalCatDay => 'Dünya Kediler Günü';

  @override
  String get holidayInternationalDogDay => 'Dünya Köpekler Günü';

  @override
  String get holidayWorldTourismDay => 'Dünya Turizm Günü';

  @override
  String get holidayInternationalCoffeeDay => 'Uluslararası Kahve Günü';

  @override
  String get holidayInternationalMusicDay => 'Uluslararası Müzik Günü';

  @override
  String get holidayWorldSmileDay => 'Dünya Gülümseme Günü';

  @override
  String get holidayWorldAnimalDay => 'Dünya Hayvanları Koruma Günü';

  @override
  String get holidayWorldKindnessDay => 'Dünya İyilik Günü';

  @override
  String get holidayInternationalMensDay => 'Dünya Erkekler Günü';

  @override
  String get holidayInternationalHappinessDay => 'Uluslararası Mutluluk Günü';

  @override
  String get holidayWorldHealthDay => 'Dünya Sağlık Günü';

  @override
  String get holidayEarthDay => 'Dünya Günü';

  @override
  String get holidayWorldBookDay => 'Dünya Kitap Günü';

  @override
  String get holidayMothersDay => 'Anneler Günü';

  @override
  String get holidayInternationalFamilyDay => 'Uluslararası Aile Günü';

  @override
  String get holidayWorldOceansDay => 'Dünya Okyanuslar Günü';

  @override
  String get holidayFathersDay => 'Babalar Günü';

  @override
  String get holidayInternationalYogaDay => 'Uluslararası Yoga Günü';

  @override
  String get holidayInternationalFriendshipDay => 'Uluslararası Dostluk Günü';

  @override
  String get holidayInternationalPeaceDay => 'Uluslararası Barış Günü';

  @override
  String get holidayWorldMentalHealthDay => 'Dünya Ruh Sağlığı Günü';

  @override
  String get holidayWorldChildrensDay => 'Dünya Çocuk Günü';

  @override
  String get holidayWorldMeditationDay => 'Dünya Meditasyon Günü';

  @override
  String get holidayUkraineUnity => 'Ukrayna Birlik Günü';

  @override
  String get holidayUkraineTrinity => 'Pentekost';

  @override
  String get holidayIvanKupala => 'İvan Kupala';

  @override
  String get holidayUkraineStatehood => 'Ukrayna Devlet Günü';

  @override
  String get holidayUkraineFlag => 'Ukrayna Ulusal Bayrak Günü';

  @override
  String get holidayUkraineDefenders => 'Ukrayna Savunucuları Günü';

  @override
  String get holidayUkraineArmedForces => 'Ukrayna Silahlı Kuvvetler Günü';

  @override
  String get holidayBirthday => 'Doğum günü';

  @override
  String get holidayBirthdaySet => 'Tarih belirle';

  @override
  String get holidayBirthdayHint =>
      'Yalnızca gün ve ay kaydedilir. Tema bu cihazda sadece doğum gününüzde görünür.';

  @override
  String get holidayBirthdayRemove => 'Tarihi kaldır';

  @override
  String get language => 'Dil';

  @override
  String get systemLanguage => 'Sistem dili';

  @override
  String get languageSyncHint =>
      'Dil tercihi hesabında eşzamanlanır. “Sistem dili” seçildiğinde her cihaz kendi dilini kullanır.';

  @override
  String get searchLanguage => 'Dil ara';

  @override
  String get noResults => 'Dil bulunamadı';

  @override
  String get preferences => 'Tercihler';

  @override
  String get localOnly => 'Yalnızca bu cihazda';

  @override
  String get monthEmpty => 'Bu ay henüz kayıt yok';

  @override
  String get weekEmpty =>
      'İstatistiklerini görmek için günlüğüne ilk kaydını ekle.';

  @override
  String get entries => 'Kayıtlar';

  @override
  String get lastWeek => 'Son 7 gün';

  @override
  String get averageMood => 'Ortalama ruh hâli';

  @override
  String get mood => 'Ruh hâli';

  @override
  String get notes => 'Notlar';

  @override
  String get noEntry => 'Bu gün için kayıt yok';

  @override
  String get editDay => 'Gün sekmesinde aç';

  @override
  String get statsAllTime => 'Tüm zamanlar';

  @override
  String get statsCustomDates => 'Özel tarihler';

  @override
  String get statsEmptyRange => 'Bu tarihlerde veri yok';

  @override
  String get statsCompare => 'Önceki dönemle karşılaştır';

  @override
  String get statsReset => 'Sıfırla';

  @override
  String get statsAreas => 'Alanlar';

  @override
  String get statsMyAi => 'Yapay zekâm';

  @override
  String get statsCards => 'Ölçümleri özelleştir';

  @override
  String get statsByArea => 'Alana göre ölçümler';

  @override
  String get statsCompletedDaily => 'Günlük tamamlanan';

  @override
  String get statsRemaining => 'Kalan';

  @override
  String get statsMultiHint =>
      'Tek alan için adına dokun veya birkaç alanı işaretle.';

  @override
  String get statsSeparate => 'Odak ve sayaç süreleri ayrı hesaplanır.';

  @override
  String get statsLow => 'En az';

  @override
  String get statsHigh => 'En çok';

  @override
  String get statsDaily => 'Günlük';

  @override
  String get statsSavedTimers => 'Kayıtlı zamanlayıcı süresi';

  @override
  String get statsTimerHint =>
      'Görev tamamlandığında zamanlayıcılar duraklatılır ve kaydedilen süre korunur.';

  @override
  String get statsShortGoals => 'Hedefler';

  @override
  String get statsShortFocus => 'Odak';

  @override
  String get statsShortMeetings => 'Toplantılar';

  @override
  String get statsAiIntro =>
      'Dönemi, alanları ve ölçütleri seç. Raporu gözden geçir, talimatlarla birlikte kopyala ve yapay zekâ sohbetine yapıştır.';

  @override
  String get statsAiPrompt =>
      'Bu rapor Denoti günlüğümden alındı. Türkçe yanıt ver ve yalnızca burada gösterilen verileri kullan. Bir soru eklediysem önce onu yanıtla. Tekrarlanan örüntüleri belirt, mümkünse dönemleri karşılaştır ve atabileceğim iki somut adım öner. Hangi verilerin eksik olduğunu belirt ve eksik değerleri sıfır sayma.';

  @override
  String get statsAiNoteCount => 'Not sayısı';

  @override
  String get statsAiDaysWithData => 'Yalnızca veri olan günler';

  @override
  String get statsAiWeeklyGoals => 'Haftalık hedefler';

  @override
  String get statsAiSummary => 'Özet';

  @override
  String get statsAiMetrics => 'Rapora eklenecekler';

  @override
  String get statsAiQuestion => 'Yapay zekâya soru';

  @override
  String get statsAiTemplates => 'Soru şablonları';

  @override
  String get statsAiPatterns => 'Örüntüleri bul';

  @override
  String get statsAiCompare => 'Dönemleri karşılaştır';

  @override
  String get statsAiPlan => 'Bir plan öner';

  @override
  String get statsAiNoQuestion => 'Soru yok';

  @override
  String get statsAiExcluded => 'Rapora dahil edilmeyenler';

  @override
  String get statsAiPrivate =>
      'Günlük kayıtlarının ve notların metinleri, ekler, görev ve özel alan adları, gizli takipler, Apple Health verileri, ekran süresi ve takvim etkinlikleri. “İlişkiler” alanından yalnızca kalple yapılan değerlendirmeler rapora eklenir.';

  @override
  String get statsAiOpen => 'Raporu önizle';

  @override
  String get statsAiPreview => 'Önizleme';

  @override
  String get statsAiMissing => '—  Bu gün için değer yok';

  @override
  String get statsAiSelect => 'En az bir ölçüt seç';

  @override
  String get statsAiNoData => 'Rapor için veri yok';

  @override
  String get statsAiCopied => 'Rapor kopyalandı';

  @override
  String get statsAiFailed => 'Rapor paylaşılamadı. Başka bir yol dene.';

  @override
  String get statsOverview => 'Genel bakış';

  @override
  String get calendarAll => 'Tüm alanlar';

  @override
  String get calendarDots => 'Noktalar';

  @override
  String get calendarScores => 'Puanlar';

  @override
  String get calendarFaces => 'İfadeler';

  @override
  String get calendarFilter => 'Alan';

  @override
  String get calendarFilterHint => 'Tarihlerin altında ne gösterilsin?';

  @override
  String get calendarMood => 'Günün ruh hâli';

  @override
  String get calendarUnrated => 'Puansız';

  @override
  String get calendarAreaEmpty => 'O gün bu alanda kayıt yok';

  @override
  String get calendarDotsHint => 'Nokta, kayıt olan günü gösterir.';

  @override
  String get calendarHeartHint => 'Kalp, o günün puanını gösterir.';

  @override
  String get calendarAreaScore => 'Alan puanı';

  @override
  String get calendarDayDetails => 'Günün kaydı';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get dataInfo => 'Günlüğün';

  @override
  String get recentEntries => 'Son kayıtlar';

  @override
  String get back => 'Geri';

  @override
  String get noMood => 'Ruh hâli seçilmedi';

  @override
  String get editLanguage => 'Dili değiştir';

  @override
  String get migrationWarning =>
      'Bazı eski kayıtlar içe aktarılamadı. Orijinalleri hâlâ bu cihazda.';

  @override
  String get done => 'Bitti';

  @override
  String get areas => 'Hayatımın alanları';

  @override
  String get manageAreas => 'Alanları yönet';

  @override
  String get manage => 'Yönet';

  @override
  String get addArea => 'Alan ekle';

  @override
  String get editArea => 'Alanı düzenle';

  @override
  String get areaName => 'Ad';

  @override
  String get areaExample => 'Örneğin, kitap okuma';

  @override
  String get areaScale => 'Değerlendirme ölçeği';

  @override
  String get faces => 'Yüz ifadeleri';

  @override
  String get points => '1–5 puan';

  @override
  String get hearts => 'Kalpler';

  @override
  String get heartLow => 'Zor';

  @override
  String get heartHigh => 'Birlikte';

  @override
  String get scaleHint =>
      'Yeni değerlendirmelerde bu ölçek kullanılır. Önceki değerlendirmelerin ölçeği değişmez.';

  @override
  String get metricName => 'Ek sayı alanı';

  @override
  String get metricExample => 'Örneğin, sayfa sayısı';

  @override
  String get unit => 'Birim';

  @override
  String get showInJournal => 'Günlükte göster';

  @override
  String get saveArea => 'Alanı kaydet';

  @override
  String get emptyName => 'Bir ad gir';

  @override
  String get duplicateName => 'Bu adda bir alan zaten var';

  @override
  String get hidden => 'Gizli';

  @override
  String get moveUp => 'Yukarı taşı';

  @override
  String get moveDown => 'Aşağı taşı';

  @override
  String get work => 'İş';

  @override
  String get sport => 'Spor';

  @override
  String get love => 'İlişkiler';

  @override
  String get sleep => 'Uyku';

  @override
  String get duration => 'Süre';

  @override
  String get minutes => 'dk';

  @override
  String get hours => 'sa';

  @override
  String get walk => 'Yürüyüş';

  @override
  String get draft => 'Taslak';

  @override
  String get savedState => 'Kaydedildi';

  @override
  String get dayEdit => 'Düzenle';

  @override
  String get dayDiscard => 'Değişiklikleri sil';

  @override
  String get dayDiscardTitle => 'Taslak silinsin mi?';

  @override
  String get dayDiscardHint =>
      'Bu güne ait kaydedilmemiş değişiklikler kaybolacak. Kaydettiğin günlük kaydı korunacak.';

  @override
  String get dayDelete => 'Kaydı sil';

  @override
  String dayDeleteTitle(String date) {
    return '$date tarihli kayıt silinsin mi?';
  }

  @override
  String get dayDeleteHint =>
      'O güne ait ruh hâli, günlük metni, alan puanları ve yorumları ile taslak silinecek. Bağlı notlar ve takip geçmişin korunacak. Bu işlem geri alınamaz.';

  @override
  String get dayDeleted => 'Kayıt silindi';

  @override
  String get dayDraftError => 'Taslak cihaza kaydedilemedi.';

  @override
  String get dayInvalidFields =>
      'Yaşam alanları için girdiğin değerleri kontrol et';

  @override
  String get dayDeleteError => 'Kayıt silinemedi. Tekrar dene.';

  @override
  String get dayActions => 'Kayıt işlemleri';

  @override
  String get dayReadOnly => 'Salt okunur';

  @override
  String get dayOlderDrafts => 'Önceki taslaklar';

  @override
  String get dayReadOnlyHint =>
      'Yalnızca bugünü ve önceki beş günü düzenleyebilirsin.';

  @override
  String get dayGoalAdd => 'Hedef ekle';

  @override
  String get dayGoalHint => 'Örneğin haftada üç kez yürüyüşe çıkmak.';

  @override
  String get dayGoalWalk => 'Daha çok yürümek';

  @override
  String get dayGoalWork => 'İş notu';

  @override
  String get dayGoalFrequency => 'Haftada kaç gün';

  @override
  String get dayGoalMinutes => 'Yürüyüş başına en az süre';

  @override
  String get dayGoalSave => 'Hedefi kaydet';

  @override
  String get dayGoalEdit => 'Hedefi düzenle';

  @override
  String get dayGoalRemove => 'Hedefi sil';

  @override
  String get dayGoalRule =>
      'Yalnızca bu hafta için kaydettiğin günlük girdileri sayılır.';

  @override
  String get dayGoalError => 'Hedef güncellenemedi. Tekrar dene.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count / $target';
  }

  @override
  String get dayGoalWeek => 'Haftalık hedef';

  @override
  String get areaNote => 'Not';

  @override
  String get invalidNumber => 'Tam sayı gir';

  @override
  String get manageHint =>
      'Düzenlemek için bir alana dokun. Sıralamayı değiştirmek için tutamacı sürükle.';

  @override
  String get removeArea => 'Alanı kaldır';

  @override
  String get removeAreaHint =>
      'Önceki kayıtların saklanır. Bu alanı “Alan ekle” seçeneğiyle geri yükleyebilirsin.';

  @override
  String get removeCycleHint => 'Döngü hatırlatıcıları da kapatılacak.';

  @override
  String get removeLoveHint => 'Emojili sayaç kapatılacak.';

  @override
  String get dragArea => 'Sıralamak için sürükle';

  @override
  String get areaTemplates => 'Hazır alanlar';

  @override
  String get restoreArea => 'Alanı geri yükle';

  @override
  String get customArea => 'Özel alan';

  @override
  String get removedAreas => 'Kaldırılan alanlar';

  @override
  String get activeArea => 'Zaten eklendi';

  @override
  String get enableArea => 'Günlüğe ekle';

  @override
  String get privateTrackers => 'Takip araçları';

  @override
  String get privacyHint =>
      'Eşzamanlama açıkken sayacın ayarları ve günlük değerleri doğrulanmış cihazlar arasında paylaşılır. Adet döngüsü verileri bu cihazda kalır.';

  @override
  String get emojiCounter => 'Sayaç';

  @override
  String get counterHint =>
      '“İlişkiler” alanında görünür. Anlamını yalnızca senin bildiğin bir simge seç.';

  @override
  String get counterStats => 'Sayaç geçmişi';

  @override
  String get counterUp => 'Bir ekle';

  @override
  String get counterDown => 'Bir çıkar';

  @override
  String get activeDays => 'Aktif günler';

  @override
  String get totalCount => 'Toplam';

  @override
  String get week => 'Hafta';

  @override
  String get month => 'Ay';

  @override
  String get year => 'Yıl';

  @override
  String get withEvents => 'Etkinlik olan günler';

  @override
  String get withoutEvents => 'Kayıtlı diğer günler';

  @override
  String get noEvents => 'Bu dönemde kayıtlı etkinlik yok';

  @override
  String get cycle => 'Döngü';

  @override
  String get cycleDay => 'Döngü günü';

  @override
  String get periodDay => 'Adet günü';

  @override
  String get estimatedStart => 'Tahmini başlangıç';

  @override
  String get estimateHint =>
      'Tarihler yaklaşık değerlerdir. Doğum kontrolü için bu tahminlere güvenme.';

  @override
  String get periodStart => 'Adet başladı';

  @override
  String get periodEnd => 'Adet bitti';

  @override
  String get periodHistory => 'Adet takvimi';

  @override
  String get periodOverlap =>
      'Tarihleri kontrol et. Adet dönemleri çakışamaz veya ileri bir tarihte başlayamaz.';

  @override
  String get flow => 'Kanama miktarı';

  @override
  String get lightFlow => 'Az';

  @override
  String get mediumFlow => 'Orta';

  @override
  String get heavyFlow => 'Yoğun';

  @override
  String get feeling => 'Nasıl hissediyorsun?';

  @override
  String get symptoms => 'Belirtiler';

  @override
  String get pain => 'Ağrı';

  @override
  String get tired => 'Yorgunluk';

  @override
  String get bloating => 'Şişkinlik';

  @override
  String get confirm => 'Onayla';

  @override
  String get cancel => 'İptal';

  @override
  String get cycleDayHint =>
      'Ayrıntılar günlük kaydıyla birlikte otomatik olarak kaydedilir.';

  @override
  String get addPeriod => 'Adet ekle';

  @override
  String get editPeriod => 'Tarihleri düzenle';

  @override
  String get startDate => 'Başlangıç tarihi';

  @override
  String get endDate => 'Son gün';

  @override
  String get ongoing => 'Devam ediyor';

  @override
  String get removePeriod => 'Tarihleri sil';

  @override
  String get removePeriodHint =>
      'Yalnızca tarihler silinecek. Günlük kayıtların korunacak.';

  @override
  String get noPeriods => 'Takibe başlamak için son adetinin tarihlerini ekle.';

  @override
  String get cycleLength => 'Döngü süresi';

  @override
  String get periodLength => 'Adet süresi';

  @override
  String get daysUnit => 'gün';

  @override
  String get optional => 'İsteğe bağlı';

  @override
  String get cycleHint =>
      'Biliyorsan normal süreleri gün olarak gir. Üç tam döngüden sonra tahminler son kayıtlarına göre yapılır.';

  @override
  String get reminder => 'Özel hatırlatıcı';

  @override
  String get reminderHint =>
      'Tahmini başlangıç gününde, kişisel ayrıntı vermeden.';

  @override
  String get reminderBody => 'Kendine bir an ayır.';

  @override
  String get reminderError =>
      'Hatırlatıcı ayarlanamadı. Bildirim izinlerini kontrol et.';

  @override
  String get reminderTime => 'Hatırlatma saati';

  @override
  String get lengthError =>
      'Gün sayısını tam sayı olarak gir. Adet süresi döngü süresini aşamaz.';

  @override
  String get cycleDetails => 'Günlük kayıtlar';

  @override
  String get areaIconTitle => 'Alan simgesi';

  @override
  String get areaQuestionLabel => 'Not için soru';

  @override
  String get areaQuestionHint => 'Aklında ne kaldı?';

  @override
  String get areaWorkPrompt => 'Bugün neler yolunda gitti?';

  @override
  String get areaSportPrompt => 'Antrenmanın nasıl geçti?';

  @override
  String get areaLovePrompt => 'Bugün bizi ne yakınlaştırdı?';

  @override
  String get areaSleepPrompt => 'Nasıl uyudun?';

  @override
  String get areaPreviewTitle => 'Günlük kartı önizlemesi';

  @override
  String get areaCreate => 'Alan oluştur';

  @override
  String get areaCreated => 'Alan eklendi';

  @override
  String get areaFieldsTitle => 'Günlük bilgi alanları';

  @override
  String get areaAddField => 'Bilgi alanı ekle';

  @override
  String get areaEditField => 'Bilgi alanını düzenle';

  @override
  String get areaRemoveField => 'Bilgi alanını kaldır';

  @override
  String get areaRemoveFieldHint =>
      'Bu bilgi alanı yeni kayıtlarda görünmeyecek. Önceki yanıtların korunacak.';

  @override
  String get areaFieldName => 'Bilgi alanının adı';

  @override
  String get areaFieldDuplicate => 'Bu adla bir bilgi alanı zaten var';

  @override
  String get areaFieldKind => 'Yanıt türü';

  @override
  String get areaFieldNumber => 'Sayı';

  @override
  String get areaFieldText => 'Metin';

  @override
  String get areaFieldYesNo => 'Evet veya hayır';

  @override
  String get areaYes => 'Evet';

  @override
  String get areaNo => 'Hayır';

  @override
  String get areaFocus => 'Odaklanma süresi';

  @override
  String get areaMeetings => 'Toplantı sayısı';

  @override
  String get areaDistance => 'Mesafe';

  @override
  String get areaTogether => 'Birlikte geçirilen süre';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Notu genişlet';

  @override
  String get areaApplyNote => 'Günün kaydına dön';

  @override
  String get areaDecimalHint =>
      '0 ile 999999 arasında, virgülden sonra en fazla üç basamaklı bir sayı gir.';

  @override
  String get areaNoteLimit => 'En fazla 2.000 karakter';

  @override
  String get areaPreviousField => 'Önceki kayıttan kalan bilgi alanı';

  @override
  String get areaAnswerHint => 'Yanıtın';

  @override
  String get areaFieldSample => 'Günlük önizlemesi';

  @override
  String get areaFieldOptional => 'Tüm bilgi alanlarını boş bırakabilirsin.';

  @override
  String get areaFieldAdded => 'Bilgi alanı eklendi';

  @override
  String get areaGood => 'İyi';

  @override
  String get cycleNoEstimate =>
      'Tahmin için başlangıç tarihini ve normal döngü süreni gir veya dört başlangıç tarihi kaydet.';

  @override
  String get cycleMissed =>
      'Tahmini tarih geçti. Tahmini güncellemek için eksik tarihleri ekle.';

  @override
  String get cycleOpen => 'Adetin bittiğinde son günü işaretle.';

  @override
  String get privateOnly =>
      'Günlükten ayrı kaydedilir. O güne ait diğer kayıtlar değişmez.';

  @override
  String get editCheckIn => 'Günlük kayıtları düzenle';

  @override
  String get privateDraft =>
      'Bu tarih için henüz kaydetmediğin değişiklikler de dahil.';

  @override
  String get privateNoData => 'Bu tarihte kayıt yok';

  @override
  String get editCounter => 'Sayıyı değiştir';

  @override
  String get privateCounterHint =>
      'Etkinlik eklemek veya sayısını değiştirmek için bir tarih seç. İşareti kaldırmak için sayacı sıfırla.';

  @override
  String get privateRestore =>
      'Geçmişini görmek için takibi yeniden aç. Hatırlatmaları ayrıca açman gerekir.';

  @override
  String get privateCounterHidden =>
      'Sayacı “Günüm” bölümünde görmek için “İlişkiler” alanını görünür yap.';

  @override
  String get voiceTitle => 'Sesli not';

  @override
  String get voiceStart => 'Kaydı başlat';

  @override
  String get voiceRecording => 'Kaydediliyor';

  @override
  String get voicePaused => 'Kayıt duraklatıldı';

  @override
  String get voiceResume => 'Kayda devam et';

  @override
  String get voicePause => 'Kaydı duraklat';

  @override
  String get voiceFinish => 'Kaydı bitir';

  @override
  String get voicePlay => 'Kaydı dinle';

  @override
  String get voicePausePlay => 'Oynatmayı duraklat';

  @override
  String get voiceRedo => 'Yeniden kaydet';

  @override
  String get voiceHint =>
      'Ses kayıtlarını eşzamanlamak için ayrı onay gerekir. Günlük kaydına metin ekleyebilirsin.';

  @override
  String get voicePermission =>
      'Sesli not kaydetmek için sistem ayarlarından Denoti’ye mikrofon erişimi ver.';

  @override
  String get voiceInterrupted =>
      'Kayıt kesildi. Devam etmeden önce kaydı dinle.';

  @override
  String get voiceTooShort => 'Kayıt çok kısa. Tekrar dene.';

  @override
  String get voiceLimit => '10 dakikalık kayıt sınırına ulaştın.';

  @override
  String get voiceUnavailable =>
      'Mikrofon kullanılamıyor. Giriş aygıtını kontrol et.';

  @override
  String get voiceError => 'Ses kullanılamıyor. Tekrar dene.';

  @override
  String get voiceDraftSaved => 'Ses kaydı günün taslağına kaydedildi';

  @override
  String get mediaNoSpace => 'Yeterli alan yok. Yer açıp tekrar dene.';

  @override
  String get mediaAttach => 'Günlük kaydına ekle';

  @override
  String get mediaDiscardTitle => 'Değişiklikler silinsin mi?';

  @override
  String get mediaDiscardHint =>
      'Bu ekteki kaydedilmemiş değişiklikler kaybolacak. Günlük kaydın olduğu gibi kalacak.';

  @override
  String get mediaDiscard => 'Değişiklikleri sil';

  @override
  String get inkTitle => 'El yazısıyla not';

  @override
  String get inkPen => 'Kalem';

  @override
  String get inkEraser => 'Silgi';

  @override
  String get inkUndo => 'Geri al';

  @override
  String get inkRedo => 'Yinele';

  @override
  String get inkClear => 'Tuvali temizle';

  @override
  String get inkPreview => 'Önizleme';

  @override
  String get inkEdit => 'Çizimi düzenle';

  @override
  String get inkHint =>
      'Kalem, parmak veya fareyle yaz. Notun çizim olarak kaydedilir.';

  @override
  String get inkError => 'Çizim açılamadı.';

  @override
  String get inkColor => 'Kalem rengi';

  @override
  String get inkSize => 'Çizgi kalınlığı';

  @override
  String get inkLimit =>
      'Çizgi sınırına ulaştın. Bir çizgiyi geri al veya tuvali temizle.';

  @override
  String get mediaVoice => 'Ses';

  @override
  String get mediaInk => 'El yazısı';

  @override
  String get mediaRemove => 'Eki kaldır';

  @override
  String get mediaRemoveHint => 'Diğer notların korunacak.';

  @override
  String get mediaOpenError => 'Ek açılamadı. Tekrar dene.';

  @override
  String get mediaMicUsage =>
      'Denoti, gününe ekleyeceğin sesli notları kaydetmek için mikrofonu kullanır. Ses kayıtlarını eşzamanlamak için ayrı onay gerekir.';

  @override
  String get voicePlaying => 'Oynatılıyor';

  @override
  String get journalPromptTitle => 'Günlük yazma hatırlatması';

  @override
  String get journalPromptQuestion => 'Günlük yazmayı ne zaman hatırlatalım?';

  @override
  String get journalPromptBody => 'Günün nasıl geçti? Bir not alma zamanı.';

  @override
  String get journalMorning => 'Sabah';

  @override
  String get journalNoon => 'Öğle';

  @override
  String get journalEvening => 'Akşam';

  @override
  String get journalCustomTime => 'Özel saat';

  @override
  String get journalWeekdays => 'Haftanın günleri';

  @override
  String get journalChooseDay => 'Haftanın en az bir gününü seç.';

  @override
  String get journalSkipSaved =>
      'Günlüğü kaydettikten sonra o gün tekrar hatırlatma';

  @override
  String get journalSameTime =>
      'Saatler çakışırsa yalnızca bir bildirim alırsın.';

  @override
  String get journalCustomHint =>
      'Diğer hatırlatmalara ek olarak özel bir saat seçebilirsin.';

  @override
  String get journalChooseTime => 'Saati ve dakikayı seç.';

  @override
  String get journalPermissionHint =>
      'Hatırlatmaları almak için Denoti’nin bildirim göndermesine izin ver.';

  @override
  String get journalTimeHint => 'Birden fazla saat seçebilirsin.';

  @override
  String get journalChooseSlot => 'Hatırlatma için bir saat seç.';

  @override
  String get journalSavedToday => 'Bugünün günlüğü zaten kaydedildi.';

  @override
  String get journalOtherReminders => 'Diğer hatırlatmalar';

  @override
  String get goalsTitle => 'Hedeflerim';

  @override
  String get goalNew => 'Yeni hedef';

  @override
  String get goalCreate => 'Hedef oluştur';

  @override
  String get goalName => 'Hedef adı';

  @override
  String get goalArea => 'Alan';

  @override
  String get goalRuleTitle => 'Hangi günler sayılır?';

  @override
  String get goalNoteRule =>
      'Seçtiğin alana bir not yaz. Günde bir kayıt sayılır.';

  @override
  String get goalWalkRule => 'Spor alanında Yürüyüş’ü seç ve süreyi gir.';

  @override
  String get goalNoteDays => 'Not alınan günler';

  @override
  String get goalWalkFrom => 'En kısa yürüyüş';

  @override
  String get goalPrefs => 'Nelerden hoşlanırsın?';

  @override
  String get goalPark => 'Park';

  @override
  String get goalMusic => 'Müzik';

  @override
  String get goalFriends => 'Arkadaşlar';

  @override
  String get goalPrefsHint => 'İpuçları tercihlerine göre belirlenir.';

  @override
  String get goalRemindDays => 'Hatırlatma günleri';

  @override
  String get goalRemindHint => 'Haftanın her günü ilerleme kaydedebilirsin.';

  @override
  String get goalAlertBody => 'Hedefine doğru bir adım atma zamanı.';

  @override
  String get goalEnd => 'Hedefi sonlandır';

  @override
  String get goalEndHint =>
      'Hatırlatmalar duracak. Bu hafta ve önceki haftalara ait ilerlemen geçmişte saklanacak.';

  @override
  String get goalEnded => 'Hedef sonlandırıldı';

  @override
  String get goalAdded => 'Hedef eklendi';

  @override
  String get goalThisWeek => 'Bu hafta';

  @override
  String get goalLastWeek => 'Geçen hafta';

  @override
  String get goalEmpty => 'Henüz aktif hedefin yok';

  @override
  String get goalEmptyHint =>
      'Bir alan seç ve haftada kaç gün zaman ayırmak istediğine karar ver.';

  @override
  String get goalNoAreas =>
      'Hedef oluşturmak için Ayarlar’dan bir alan ekle veya etkinleştir.';

  @override
  String get goalIdea => 'Yeni hedef fikri';

  @override
  String get goalWorkHint => 'Bugün neler başardığını yaz.';

  @override
  String get goalParkHint => 'Parkta bildiğin bir yolda yürü.';

  @override
  String get goalMusicHint => 'Yürüyüşe çıkarken sevdiğin müziği aç.';

  @override
  String get goalFriendsHint => 'Arkadaşlarını yürüyüşe davet et.';

  @override
  String get goalCounted => 'Sayılan kayıtlar';

  @override
  String get goalNoEntries => 'Henüz sayılan kayıt yok';

  @override
  String get goalReward => 'Ödülün';

  @override
  String get goalRewardItems => '“Şafak” teması ve “Dalgalar” sesi';

  @override
  String get goalRewardHint =>
      'Hedefine ulaştığın için kazandığın ödül kaydedildi. Görünümünü daha sonra seçebileceksin.';

  @override
  String get goalArchived => 'Geçmiş haftaları yalnızca görüntüleyebilirsin.';

  @override
  String get goalHistoryEmpty => 'Geçen hafta hedef yoktu';

  @override
  String get goalInactive => 'Alan gizli. Hatırlatmalar duraklatıldı.';

  @override
  String get goalProgressTitle => 'Hedef ilerlemesi';

  @override
  String get goalOpenEntry => 'Kaydı aç';

  @override
  String get goalCountedToday => 'Bugün zaten sayıldı';

  @override
  String get calendarFirstTitle => 'Kayıtların burada görünecek';

  @override
  String get calendarFirstHint =>
      'İlk kaydını oluştur. Daha sonra tarihe göre bulabilirsin.';

  @override
  String get calendarFirstAction => 'İlk kaydı oluştur';

  @override
  String get calendarNoMatches => 'Bu ay seçili alanda kayıt yok.';

  @override
  String get calendarClearFilter => 'Tüm alanları göster';

  @override
  String get calendarToday => 'Bugüne git';

  @override
  String get archiveWeek => 'Haftalık istatistikler';

  @override
  String get archiveWeekEmpty => 'Bu haftaya ait kayıt yok.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Puanlanan günler · $count / $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return '4 veya 5 puan verdiğin günler · $count / $total';
  }

  @override
  String get statsViewEntries => 'Tüm kayıtları gör';

  @override
  String get statsBestMonth => 'En iyi ay';

  @override
  String get statsStreak => 'En uzun seri (gün)';

  @override
  String get statsUnrated => 'Puansız kayıtlar';

  @override
  String get statsRatings => 'Puanlar';

  @override
  String get statsPrevious => 'Önceki dönem';

  @override
  String get statsNext => 'Sonraki dönem';

  @override
  String get statsCurrent => 'Geçerli dönem';

  @override
  String get statsPeriod => 'Özet dönemi';

  @override
  String statsThrough(String date) {
    return '$date dâhil';
  }

  @override
  String get statsYearEmpty => 'Bu yıl kayıt yok';

  @override
  String get statsSample => 'Örnek · Haftalık özet';

  @override
  String get statsStart => 'Seni ne neşelendiriyor?';

  @override
  String get statsHint =>
      'Gününe puan ver ve neler yaptığını yaz. Birkaç gün sonra ne zaman daha iyi hissettiğini göreceksin.';

  @override
  String get statsChange => 'Önceki haftanın aynı günlerine kıyasla';

  @override
  String get statsInsight => 'Haftaya genel bakış';

  @override
  String statsPeak(String score) {
    return 'En iyi ruh hâli · 5 üzerinden $score';
  }

  @override
  String get statsNoRatings => 'Ortalamayı görmek için ruh hâline puan ver.';

  @override
  String get statsFieldSummary => 'Ek alanlar';

  @override
  String get statsAverage => 'Ortalama';

  @override
  String get statsWalks => 'Yürüyüşler';

  @override
  String get statsWalkTime => 'Yürüyüş süresi';

  @override
  String get statsTimedWalks => 'Süresi belirtilen yürüyüşler';

  @override
  String get statsScaleNote =>
      'Yalnızca aynı ölçekteki puanlar karşılaştırılır.';

  @override
  String get statsNoAreaScore => 'Bu dönemde bu alana puan verilmemiş.';

  @override
  String get statsRelated => 'İlgili kayıtlar';

  @override
  String get statsWalkMood => 'Yürüyüşler ve ruh hâli';

  @override
  String get statsWithWalk => 'Yürüyüş işaretli';

  @override
  String get statsNoWalkMark => 'Yürüyüş işaretli değil';

  @override
  String get statsWalkMissing =>
      'Karşılaştırma için hem yürüyüşü işaretlediğin hem de işaretlemediğin günlerde ruh hâline puan ver.';

  @override
  String get statsWalkCaution =>
      'Bir hafta sonuç çıkarmak için çok kısa. Başka günlerde de yürüyüş yapmış ama işaretlememiş olabilirsin.';

  @override
  String get statsLocalTip => 'Kayıtlarına göre · Bu cihazda';

  @override
  String statsWalkIdea(String minutes) {
    return '$minutes dakikalık bir yürüyüşe ne dersin? Sonrasında ruh hâline puan ver.';
  }

  @override
  String get statsWalkPlan => 'Yürüyüş planını gör';

  @override
  String get statsCreateWalk => 'Yürüyüş planla';

  @override
  String get statsEnableSport =>
      'Yürüyüş planlamak için Spor alanını etkinleştir.';

  @override
  String get statsWalkDiff => 'Ortalama ruh hâli puanı farkı';

  @override
  String get statsRatedDays => 'Puan verilen günler';

  @override
  String get statsWalkDays => 'Yürüyüş işaretlenen günler';

  @override
  String get statsLowest => 'En düşük ruh hâli puanı';

  @override
  String get planWhenAlert => 'Ne zaman hatırlatılsın?';

  @override
  String get planAlertPast => 'Hatırlatma saati geçti.';

  @override
  String get planAlertMissing =>
      'Saatler ileri alındığı için o gün bu saat yok.';

  @override
  String get planAlertNone => 'Bu görev için yaklaşan bildirim yok.';

  @override
  String get planAlertSkip => 'Bildirim olmadan kaydedilsin mi?';

  @override
  String get planAlertLater =>
      'Yalnızca gelecekteki hatırlatmalar planlanacak.';

  @override
  String get planAlertFull =>
      'Bildirim kuyruğu dolu. Programı güncellemek için görev tarihi yaklaştığında Denoti’yi aç.';

  @override
  String get planSaved => 'Görev kaydedildi';

  @override
  String get planAlertScheduled => 'Bildirim planlandı';

  @override
  String get planAlertNotSet => 'Bildirim planlanmadı';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes dakika önce';
  }

  @override
  String get planHourBefore => '1 saat önce';

  @override
  String get repeatReminderMonth =>
      'Seçilen gün o ayda yoksa hatırlatma ayın son gününe denk gelir. Sonraki tarihler değişmez.';

  @override
  String get repeatAlarmMonth =>
      'Seçilen gün o ayda yoksa alarm ayın son günü çalar. Sonraki tarihler değişmez.';

  @override
  String get repeatTaskCount =>
      'Her planlı görev, atlasan bile bir kez sayılır.';

  @override
  String get repeatReminderCount =>
      'Her hatırlatma saati ayrı sayılır. Duraklatmak programın süresini uzatmaz.';

  @override
  String get repeatAlarmCount =>
      'Planlanan her alarm bir kez sayılır. Ertelemek yeni bir tekrar eklemez.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Günlük bildirim sayısı – $times · Gün sayısı – $days';
  }

  @override
  String get repeatLastAlert => 'Son bildirim';

  @override
  String get repeatLastAlarm => 'Son alarm';

  @override
  String get soundRemoveFailed => 'Ses silinemedi. Tekrar dene.';

  @override
  String get soundFromArea => 'Alan sesi';

  @override
  String get soundFromGroup => 'Grup sesi';

  @override
  String get soundForReminder => 'Bu hatırlatma için';

  @override
  String get scheduleStartHint => 'Program seçilen tarihte başlar.';

  @override
  String get scheduleEndTitle => 'Bitiş tarihi';

  @override
  String get scheduleEndHint => 'Bu gün de programa dahildir.';

  @override
  String get scheduleChooseEnd => 'Tarih seç';

  @override
  String scheduleTaskAt(String time) {
    return 'Görev saati $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Başlangıç tarihi olarak son günü veya daha önceki bir günü seç.';

  @override
  String get notesAllTab => 'Tümü';

  @override
  String get notesFolders => 'Klasörler';

  @override
  String get notesFolder => 'Klasör';

  @override
  String get notesFolderName => 'Klasör adı';

  @override
  String get notesUnfiled => 'Klasörsüz';

  @override
  String get notesMyFolders => 'Klasörlerim';

  @override
  String get notesByDate => 'Tarihe göre';

  @override
  String get notesNewFolder => 'Yeni klasör';

  @override
  String get notesEditFolder => 'Klasörü düzenle';

  @override
  String get notesFolderColor => 'Klasör rengi';

  @override
  String get notesMoveFolder => 'Klasörü taşı';

  @override
  String get notesMove => 'Klasöre taşı';

  @override
  String get notesDeleteFolder => 'Klasör silinsin mi?';

  @override
  String get notesDeleteFolderHint =>
      'Notlar Klasörsüz bölümüne taşınır. Alt klasörler bir üst düzeye çıkar.';

  @override
  String get notesSorting => 'Sıralama';

  @override
  String get notesSortName => 'Ada göre';

  @override
  String get notesSortChanged => 'Son değişiklik';

  @override
  String get notesSortNew => 'Önce en yeni';

  @override
  String get notesSortOld => 'Önce en eski';

  @override
  String get notesSortManual => 'Özel sıra';

  @override
  String get notesFolderSearch => 'Klasör ara';

  @override
  String get notesEmptyFolder => 'Boş klasör';

  @override
  String get notesSubfolders => 'Alt klasörler';

  @override
  String get notesLinkDay => 'Güne bağla';

  @override
  String get notesCreate => 'Not oluştur';

  @override
  String get notesEmptyTitle => 'İlk düşünceni yaz';

  @override
  String get notesEmptyBody => 'Birkaç kelimeyle başla.';

  @override
  String get notesSearch => 'Notlarda ara';

  @override
  String get notesPinned => 'Sabitlenenler';

  @override
  String get notesRecent => 'Son notlar';

  @override
  String get notesResults => 'Arama sonuçları';

  @override
  String get notesNoResults => 'Not bulunamadı';

  @override
  String get notesClearSearch => 'Aramayı temizle';

  @override
  String get notesTitle => 'Başlık';

  @override
  String get notesBody => 'Aklındakini yaz…';

  @override
  String get notesSaving => 'Kaydediliyor…';

  @override
  String get notesSaveError =>
      'Not kaydedilemedi. Yazdıkların hâlâ düzenleyicide.';

  @override
  String get notesPin => 'Notu sabitle';

  @override
  String get notesUnpin => 'Sabitlemeyi kaldır';

  @override
  String get notesDelete => 'Notu sil';

  @override
  String get notesDeleteTitle => 'Bu not silinsin mi?';

  @override
  String get notesDeleteBody =>
      'Not ve bağlantıları silinecek. Günlüğün ve görevlerin değişmeyecek.';

  @override
  String get notesActionError => 'Notlar güncellenemedi. Tekrar dene.';

  @override
  String get notesEmptyError => 'Notu kaydetmek için başlık veya metin ekle.';

  @override
  String get notesEdit => 'Notu düzenle';

  @override
  String get noteLink => 'Bağla';

  @override
  String get noteLinkTitle => 'Notu bağla';

  @override
  String get noteLinkHint => 'Birden fazla bağlantı ekleyebilirsin.';

  @override
  String get noteUnlink => 'Bağlantıyı kaldır';

  @override
  String get noteLinkTask => 'Görev seç';

  @override
  String get noteLinkArea => 'Alan seç';

  @override
  String get noteLinkDay => 'Gün seç';

  @override
  String get noteLinkSeries => 'Tüm seri';

  @override
  String get noteLinkOnce => 'Yalnızca bu sefer';

  @override
  String get noteLinkDayHint =>
      'Bir güne bağlantı eklemek o günün puanını veya istatistiklerini değiştirmez.';

  @override
  String get noteLinkNoResults => 'Sonuç bulunamadı';

  @override
  String get notesForDay => 'Günün notları';

  @override
  String get notesAll => 'Tüm notlar';

  @override
  String get notesLinkExisting => 'Mevcut notu bağla';

  @override
  String get notesNoneForDay => 'Bu güne ait henüz not yok';

  @override
  String get notesLinkEmpty => 'Bağlanabilecek başka not yok';

  @override
  String get notesUnlinkDayHint =>
      'Not listede kalacak. Diğer bağlantılar korunacak.';

  @override
  String get notesForDayFilter => 'Bu gün';

  @override
  String get notesForArea => 'Alan notları';

  @override
  String get notesAllInArea => 'Alandaki tümü';

  @override
  String notesOnDate(String date) {
    return '$date için';
  }

  @override
  String get notesNoneForArea => 'Bu alanda henüz not yok';

  @override
  String get notesNoneForAreaDay => 'Bu alanda seçilen güne ait not yok';

  @override
  String get notesUnlinkAreaHint => 'Not ve diğer bağlantıları korunacak.';

  @override
  String get notesInactiveArea =>
      'Bu alan gizlenmiş veya silinmiş. Not bağlamak için alanı “Günüm” bölümüne geri ekle.';

  @override
  String get notesCreateHere => 'Burada oluştur';

  @override
  String get notesNoActiveAreas =>
      'Not bağlamak için “Gün” bölümünde bir alan ekle.';

  @override
  String get notesLinkAreaDay =>
      'Not hem alana hem de seçilen güne bağlanacak.';

  @override
  String get notesForTask => 'Görev notları';

  @override
  String get notesThisOccurrence => 'Bu tekrar';

  @override
  String get notesNoneForTask => 'Bu göreve ait henüz not yok';

  @override
  String get notesNoneForOccurrence => 'Bu tekrara ait henüz not yok';

  @override
  String get notesNoneForSeries => 'Tüm seriye bağlı henüz not yok';

  @override
  String get notesUnlinkTaskHint => 'Not ve diğer bağlantıları korunacak.';

  @override
  String get notesUnlinkSeriesHint =>
      'Not artık tüm seri için geçerli olmayacak. Tek tek tekrarlara verilen bağlantılar korunacak.';

  @override
  String get notesAttachSeriesHint =>
      'Not bu görevin her tekrarında kullanılabilecek.';

  @override
  String get notesAttachOccurrenceHint => 'Not yalnızca bu tekrara bağlanacak.';

  @override
  String get notesTaskUnavailable => 'Bu tekrar artık kullanılamıyor.';

  @override
  String get notesTaskCalendarHint => 'Görevin planlandığı bir gün seç.';

  @override
  String get notesTextMode => 'Metin';

  @override
  String get notesReadMode => 'Oku';

  @override
  String get notesFormatting => 'Biçimlendirme';

  @override
  String get notesPlain => 'Biçimlendirmesiz';

  @override
  String get notesHeading => 'Başlık';

  @override
  String get notesBold => 'Kalın';

  @override
  String get notesItalic => 'İtalik';

  @override
  String get notesBullets => 'Madde işaretli liste';

  @override
  String get notesNumbered => 'Numaralı liste';

  @override
  String get notesChecklist => 'Kontrol listesi';

  @override
  String get notesQuote => 'Alıntı';

  @override
  String get notesCode => 'Kod';

  @override
  String get notesStrike => 'Üstü çizili';

  @override
  String get notesLargerText => 'Metni büyüt';

  @override
  String get notesNormalText => 'Normal metin boyutu';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done / $total';
  }

  @override
  String get notesUndo => 'Geri al';

  @override
  String get notesRedo => 'Yinele';

  @override
  String get notesImportFile => '.md içe aktar';

  @override
  String get notesExportFile => '.md olarak kaydet';

  @override
  String get notesFilePreview => 'Salt okunur';

  @override
  String get notesFileCopyHint =>
      'Denoti bir kopya ekleyecek. Özgün dosya değişmeyecek.';

  @override
  String get notesFileAdd => 'Notlara ekle';

  @override
  String get notesFileInvalid =>
      'UTF-8 kodlamalı bir .md veya .markdown metin dosyası seç.';

  @override
  String get notesFileTooLarge => 'En fazla 2 MB boyutunda bir dosya seç.';

  @override
  String get notesFileEmpty => 'Dosyada metin yok.';

  @override
  String get notesFileReadError => 'Dosya okunamadı.';

  @override
  String get notesFileChooseAnother => 'Başka dosya seç';

  @override
  String get notesFileWriteError =>
      'Dosya kaydedilemedi. Başka bir konum seç veya yeniden dene.';

  @override
  String get notesFileSaved => 'Dosya kaydedildi';

  @override
  String get notesFileExportTitle => 'Dosya olarak kaydet';

  @override
  String get notesFileExportHint =>
      'Dosyada yalnızca başlık ve metin yer alacak. Bağlantılar Denoti’de kalacak. Uygulama parolan dosyayı korumayacak.';

  @override
  String get notesFileBack => 'Nota dön';

  @override
  String get notesFileName => 'Dosya adı';

  @override
  String get notesFileDuplicate =>
      'Bu not zaten var. Devam edersen bir kopya daha oluşturulacak.';

  @override
  String get notesFileUnsupported => 'Bu cihazda dosya seçilemiyor.';

  @override
  String get hideKeyboard => 'Klavyeyi gizle';

  @override
  String get localDevice => 'Kayıtların yalnızca bu cihazda';

  @override
  String get settingsDevice => 'Bu cihazda';

  @override
  String get storagePrivacy =>
      'Kayıtların bu cihazda saklanır. Denoti, izninle değişiklikleri doğrulanmış cihazlar arasında uçtan uca şifrelemeyle eşitler. Sunucu, kayıt onaylandığında veya en geç 30 gün sonra değişiklikleri siler.';

  @override
  String get welcomeTasksDetail => 'Tek seferlik ve tekrarlanan görevler.';

  @override
  String get subtaskList => 'Alt görevler';

  @override
  String get subtaskAdd => 'Alt görev ekle';

  @override
  String get subtaskEdit => 'Alt görevi düzenle';

  @override
  String get subtaskDetails => 'Açıklama';

  @override
  String get subtaskClose => 'Alt görevi tamamla';

  @override
  String get subtaskRemoved => 'Alt görev tamamlandı';

  @override
  String get areaCloseToday => 'Bu gün için tamamlandı olarak işaretle';

  @override
  String get areaReopenToday => 'Tamamlandı işaretini kaldır';

  @override
  String get areaClosedToday => 'Alan bu gün için tamamlandı';

  @override
  String get areaUndo => 'Geri al';

  @override
  String get timerNotifications => 'Zamanlayıcı bildirimleri';

  @override
  String get timerLockScreen => 'Kilitli ekranda göster';

  @override
  String get timerLockDenied =>
      'iPhone ayarlarında Denoti için Canlı Etkinlikler’e izin ver.';

  @override
  String get timerLockFailed => 'Zamanlayıcı kilitli ekranda gösterilemedi.';

  @override
  String get timerNextTask => 'Sonraki';

  @override
  String get timerPause => 'Duraklat';

  @override
  String get timerResume => 'Devam et';

  @override
  String get timerEndedBody =>
      'Süre doldu. Denoti’de zamanlayıcıyı kontrol et.';

  @override
  String get buildLabel => 'Derleme';

  @override
  String get workTimer => 'Zamanlayıcı';

  @override
  String get workEndTime => 'Bitiş saati';

  @override
  String get workTimerReset => 'Zamanlayıcıyı sıfırla';

  @override
  String get workTimerResetHint => 'Zamanlayıcı ve geçen süre sıfırlanacak.';

  @override
  String get workTimerExpired => 'Süre doldu';

  @override
  String get workTimerAlert => 'Süre dolduğunda bildir';

  @override
  String get workTimerRunning => 'Çalışıyor';

  @override
  String get subtaskClearConfirm =>
      'Görev tamamlansın ve alt görevleri korunsun mu?';

  @override
  String get workScheduleConfirm =>
      'Programı değiştirdiğinde bazı tekrarlar, zamanlayıcıları ve alt görevleriyle birlikte silinecek. Değişiklikler kaydedilsin mi?';

  @override
  String get healthIntegrations => 'Entegrasyonlar';

  @override
  String get healthAutoImport => 'Günlüğe otomatik ekle';

  @override
  String get healthAutoHint =>
      'Uyku süresi ile her antrenmanın türü ve süresi önceki günler için de otomatik olarak güncellenir. Eşzamanlama açıksa bu bilgiler güvenilir aygıtlarınıza gönderilir.';

  @override
  String get healthAutoRemove =>
      'Kapattığın kategorilerin otomatik toplamları günlükten ve eşzamanlanan aygıtlardan silinsin mi? Elle girdiğin kayıtlar korunur.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Antrenmanlar';

  @override
  String get healthHint =>
      'Seçtiğin verileri bu iPhone’da önizle. Denoti bu verileri günlüğüne kaydetmez veya sunucuya göndermez.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'Sağlık’ta profilini aç ve Uygulamalar ve Servisler → Connect’e git. Uyku ve antrenman verilerinin kaydedilmesine izin ver. Saatini eşzamanlarken Garmin Connect’i açık tut. Denoti’de seçtiğin verilerin okunmasına izin ver.';

  @override
  String get healthSourceReview =>
      'Denoti’ye dön. Açık önizleme otomatik olarak güncellenir. Aynı antrenman iki kaynakta görünüyorsa yalnızca bir kez ekle.';

  @override
  String get healthSources => 'Veri kaynakları';

  @override
  String get healthSourceSetup => 'Uygulamalar nasıl bağlanır?';

  @override
  String get healthStravaGuide =>
      'Strava’da Sen → Ayarlar → Uygulamaları ve cihazları yönet → Health yolunu izle. Önce “+” simgesine, ardından “Connect” seçeneğine dokun. Antrenmanların kaydedilmesine izin ver ve “Send to Health” seçeneğini aç.';

  @override
  String get healthPolarGuide =>
      'Polar Flow’da Daha fazla → Genel ayarlar bölümüne git ve Apple Health’i aç. Uyku ve antrenman verilerinin kaydedilmesine izin ver. Veri görünmüyorsa “Şimdi eşzamanla” seçeneğine dokun.';

  @override
  String get healthOuraGuide =>
      'Oura menüsünde Ayarlar → Veri paylaşımı → Apple Health yolunu izle ve “Connect to Health” seçeneğini aç. Antrenmanların ve uyku evreleri dâhil uyku verilerinin kaydedilmesine izin ver. Gen3 ve daha yeni modeller için etkin bir Oura üyeliği gerekir.';

  @override
  String get healthSleepStages => 'Uyku evreleri';

  @override
  String get healthSleepCore => 'Hafif uyku';

  @override
  String get healthSleepDeep => 'Derin uyku';

  @override
  String get healthSleepREM => 'REM uykusu';

  @override
  String get healthSleepUnspecified => 'Evre belirtilmemiş';

  @override
  String get healthAllSources => 'Tüm kaynaklar';

  @override
  String get healthWorkoutDuplicate =>
      'Farklı kaynaklar aynı antrenmanı kaydetmiş olabilir. Eklemek istediğin kaydı seç.';

  @override
  String get healthRead => 'Erişim iste ve önizle';

  @override
  String get healthUnavailable => 'Apple Sağlık bu aygıtta kullanılamıyor.';

  @override
  String get healthEmpty => 'Kullanılabilir kayıt yok';

  @override
  String get healthHelp =>
      'Sağlık → Profil → Uygulamalar bölümünden Denoti’nin erişimini kontrol et. Verileri elle girmeye devam edebilirsin.';

  @override
  String get healthError => 'Veriler okunamadı. Yeniden dene.';

  @override
  String get healthCancelled => 'İstek iptal edildi.';

  @override
  String get healthSleepWindow =>
      'Gece uykusu uyandığın güne kaydedilir. Gündüz uykusunu ayrı ekleyebilirsin.';

  @override
  String get healthOverlap =>
      'Zamanları çakışan antrenmanlar toplama dahil edilmez.';

  @override
  String get healthWalking => 'Yürüyüş';

  @override
  String get healthRunning => 'Koşu';

  @override
  String get healthCycling => 'Bisiklet';

  @override
  String get healthSwimming => 'Yüzme';

  @override
  String get healthOtherWorkout => 'Diğer antrenman';

  @override
  String get healthTotal => 'Toplam';

  @override
  String get healthPreview => 'Önizle';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Kuvvet antrenmanı';

  @override
  String get healthHiking => 'Doğa yürüyüşü';

  @override
  String get healthYoga => 'Yoga';

  @override
  String get healthHiit => 'Yüksek yoğunluklu aralıklı antrenman';

  @override
  String get healthElliptical => 'Eliptik bisiklet';

  @override
  String get healthRowing => 'Kürek';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Güne ekle';

  @override
  String get healthSkip => 'Atla';

  @override
  String get healthAdded => 'Güne eklendi';

  @override
  String get healthSkipped => 'Atlandı';

  @override
  String get healthKeep => 'Elle girilen kaydı koru';

  @override
  String get healthSeparate => 'Ayrı say';

  @override
  String get healthConflict => 'Zaten sayıldı mı?';

  @override
  String get healthConflictHint =>
      'Bu farklı bir antrenmansa ayrı sayın. Kaydınız ve zamanlayıcınız değişmez.';

  @override
  String get healthManual => 'Elle girilen kayıt';

  @override
  String get healthReplace => 'Zamanı çakışan antrenman değiştirilsin mi?';

  @override
  String get healthReplaceHint =>
      'Yalnızca seçilen antrenman toplama dahil edilir.';

  @override
  String get healthShowSport => 'Günüm’de Egzersiz’i göster';

  @override
  String get healthClear => 'Antrenman seçimlerini temizle';

  @override
  String get healthClearHint =>
      'Bu iPhone’da bu günlük için kaydedilen tüm seçimler silinsin mi? Sağlık kayıtları ve elle girilen kayıtlar değişmez.';

  @override
  String get healthMissing =>
      'Onaylanan bazı antrenmanlara erişilemiyor. Sağlık uygulamasındaki kayıtlarını ve erişim izinlerini kontrol et.';

  @override
  String get healthClearDay => 'Seçili günün seçimlerini temizle';

  @override
  String get healthClearDayHint =>
      'Bu iPhone’da seçili güne ait antrenman seçimleri temizlensin mi? Elle girilen kayıtlar ve Sağlık verileri değişmez.';

  @override
  String get healthWorkoutHint =>
      'Bu iPhone’da Egzersiz bölümünde yalnızca onaylanan antrenmanlar görünür. Sağlık verileriniz hiçbir zaman sunucuya gönderilmez.';

  @override
  String get healthFrom => 'Apple Sağlık’tan';

  @override
  String get healthReview => 'Antrenmanları gözden geçir';

  @override
  String get healthNight => 'Gece uykusu';

  @override
  String get healthNap => 'Gündüz uykusu';

  @override
  String get healthReviewSleep => 'Uykuyu gözden geçir';

  @override
  String get healthSleepHint =>
      'Bu iPhone’da Uyku bölümünde yalnızca onayladığın kayıtlar görünür. Verilerin bu cihazda kalır.';

  @override
  String get healthSleepManual =>
      'Elle girdiğin bir kayıt var. Bu kaydı koruyabilir veya Sağlık uygulamasındaki uyku verilerini ayrı gösterebilirsin. Süre iki kez sayılmaz.';

  @override
  String get healthSleepSeparate => 'Ayrı göster';

  @override
  String get healthSleepOverlap => 'Her uyku dönemi için tek bir kaynak seç.';

  @override
  String get healthSleepReplace =>
      'Bu uyku dönemi için seçilen kaynak değiştirilsin mi?';

  @override
  String get healthShowSleep => 'Günüm’de Uyku’yu göster';

  @override
  String get healthSleepMissing =>
      'Bazı uyku kayıtlarına erişilemiyor. Sağlık uygulamasındaki kayıtları ve erişim izinlerini kontrol et.';

  @override
  String get healthClearSleep => 'Uyku seçimlerini temizle';

  @override
  String get healthClearSleepDay => 'Seçili günün uyku seçimlerini temizle';

  @override
  String get healthClearSleepHint =>
      'Bu iPhone’da bu günlüğün uyku seçimleri temizlensin mi? Elle girilen kayıtlar ve Sağlık verileri değişmez.';

  @override
  String get healthClearSleepDayHint =>
      'Seçili günün uyku seçimleri temizlensin mi? Elle girilen kayıtlar ve Sağlık verileri değişmez.';

  @override
  String get healthAsNap => 'Gündüz uykusu olarak işaretle';

  @override
  String get healthAsNight => 'Gece uykusu olarak işaretle';
}
