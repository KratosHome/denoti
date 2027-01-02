// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class StringsPl extends Strings {
  StringsPl([String locale = 'pl']) : super(locale);

  @override
  String get welcomeTitle => 'Co sprawia, że\ndzień jest lepszy?';

  @override
  String get welcomeJournal => 'Nastrój i notatki';

  @override
  String get welcomeJournalDetail => 'Oceniaj osobno pracę, sport i relacje.';

  @override
  String get welcomePlans => 'Cykliczne plany';

  @override
  String get welcomePlansDetail => 'Zadania, przypomnienia i budziki.';

  @override
  String get welcomeStats => 'Statystyki i kalendarz';

  @override
  String get welcomeStatsDetail => 'Sprawdź, kiedy nastrój był lepszy.';

  @override
  String get localPhone => 'Wpisy zostają na telefonie';

  @override
  String get localMac => 'Wpisy zostają na Macu';

  @override
  String get localDetail => 'Za darmo i bez rejestracji.';

  @override
  String get sync => 'Synchronizacja urządzeń';

  @override
  String get syncDetail => 'Wkrótce · 5 USD miesięcznie';

  @override
  String get syncPrivacy =>
      'Serwer przechowuje zaszyfrowane zmiany do doręczenia, maksymalnie 30 dni.';

  @override
  String get syncOnlineOnly =>
      'Oba urządzenia muszą być jednocześnie online. Zmiany pozostaną na urządzeniu, na którym je wprowadzono, dopóki drugie urządzenie nie potwierdzi odbioru.';

  @override
  String get syncConsentRequired =>
      'Odroczone dostarczanie wymaga ponownej zgody.';

  @override
  String get syncQueueConsent => 'Włącz odroczone dostarczanie';

  @override
  String get syncQueueTerms =>
      'Denoti automatycznie odbiera zmiany po otwarciu aplikacji, nawet gdy drugie urządzenie jest offline. Synchronizacja korzysta z szyfrowania end-to-end. Jej wyłączenie wstrzymuje przesyłanie. Serwer usuwa odebrane już zmiany po potwierdzeniu ich zapisania przez urządzenie odbiorcy lub najpóźniej po 30 dniach.';

  @override
  String get authTitle => 'Konto';

  @override
  String get authLocal => 'Tryb lokalny';

  @override
  String get authLocalInfo =>
      'Po zalogowaniu Denoti automatycznie synchronizuje historię, zmiany i usunięcia między urządzeniami na tym samym koncie tylko w kategoriach wybranych na obu. Po włączeniu odpowiednich kategorii obejmuje to też dzienne wartości licznika i powiązania zadań z obszarem „Relacje”.';

  @override
  String get authUnavailable =>
      'Logowanie w tej wersji nie jest jeszcze skonfigurowane.';

  @override
  String get authSignIn => 'Zaloguj się bez hasła Denoti';

  @override
  String get authEnter => 'Zaloguj się do Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Zaloguj się przez $provider';
  }

  @override
  String get authConnected => 'Zalogowano';

  @override
  String get authMethods => 'Metody logowania';

  @override
  String get authCode => 'Kod jednorazowy';

  @override
  String get authCodeHint =>
      'Skopiuj 12-znakowy kod ze strony Denoti w przeglądarce i wklej go tutaj w ciągu 2 minut.';

  @override
  String get authCodeInvalid =>
      'Kod jest nieprawidłowy lub wygasł. Zaloguj się ponownie.';

  @override
  String get authLink => 'Dodaj metodę logowania';

  @override
  String get authConfirmLink =>
      'Dodać tę metodę logowania do bieżącego profilu? Korzystaj tylko z własnego konta.';

  @override
  String get authConflict =>
      'Ta metoda logowania jest już powiązana z innym profilem lub została już dodana.';

  @override
  String get authError => 'Nie udało się zalogować. Spróbuj ponownie.';

  @override
  String get authSignOut => 'Wyloguj się';

  @override
  String get authSessionEnded => 'Sesja dobiegła końca. Zaloguj się ponownie.';

  @override
  String get authSignOutError =>
      'Nie udało się zakończyć sesji na serwerze. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get trustTitle => 'Zaufane urządzenia';

  @override
  String get trustStart => 'Połącz ponownie';

  @override
  String get trustHere => 'To urządzenie';

  @override
  String get trustReady => 'Zaufane';

  @override
  String get trustRefresh => 'Odśwież listę';

  @override
  String get trustRevoke => 'Cofnij dostęp';

  @override
  String get trustRevokeHint =>
      'Sesja na tym urządzeniu zostanie zakończona. Lokalne wpisy pozostaną. Aby połączyć je ponownie, zaloguj się na nim jeszcze raz.';

  @override
  String get trustReset => 'Zmień klucz urządzenia';

  @override
  String get trustResetHint =>
      'Obecny klucz zostanie usunięty, a sesja się zakończy. Zaloguj się ponownie, aby utworzyć nowy klucz.';

  @override
  String get trustDelete => 'Usuń profil';

  @override
  String get trustDeleteHint =>
      'Profil, metody logowania i sesje na wszystkich urządzeniach zostaną trwale usunięte. Lokalne wpisy pozostaną na urządzeniach.';

  @override
  String get trustError =>
      'Nie udało się potwierdzić dostępu. Odśwież listę i spróbuj ponownie.';

  @override
  String get trustUnlock => 'Pozwól na dostęp do pęku kluczy';

  @override
  String get trustUnlockHint =>
      'Aby przywrócić logowanie, pozwól Denoti odczytać sesję zapisaną w pęku kluczy macOS. Wpisz hasło tylko w oknie systemowym.';

  @override
  String get syncAwaitingPair =>
      'Zaloguj się na to samo konto na innym urządzeniu. Synchronizacja rozpocznie się automatycznie.';

  @override
  String get syncUpdateDevice =>
      'Zaktualizuj i otwórz Denoti na drugim urządzeniu.';

  @override
  String get trustVaultError =>
      'Bezpieczny magazyn jest niedostępny. Odblokuj urządzenie i spróbuj ponownie.';

  @override
  String get trustSignOutHint =>
      'Wylogowanie usunie klucz tego urządzenia. Lokalne wpisy pozostaną na urządzeniu.';

  @override
  String get syncConflicts => 'Sprzeczne zmiany';

  @override
  String get syncConflictHint =>
      'Wybierz wersję do zachowania. Pozostałe pola się nie zmienią.';

  @override
  String get syncNoConflicts => 'Wszystkie zmiany uzgodniono.';

  @override
  String get syncQueue => 'Oczekują na dostarczenie';

  @override
  String get syncToSend => 'Oczekują na wysłanie';

  @override
  String get syncOnServer => 'Na serwerze';

  @override
  String get syncNeedsChoice => 'Wymagają wyboru';

  @override
  String get syncCompare => 'Porównaj wersje';

  @override
  String get syncDecideLater => 'Zdecyduj później';

  @override
  String get syncOtherDevice => 'Inne urządzenie';

  @override
  String get syncMergeManually => 'Scal ręcznie';

  @override
  String get syncKeepBoth => 'Zachowaj obie';

  @override
  String get syncPreview => 'Podgląd';

  @override
  String get syncOriginal => 'Oryginał';

  @override
  String get syncCopy => 'Kopia';

  @override
  String get syncLinks => 'Powiązania';

  @override
  String get syncNoLinks => 'Brak powiązań';

  @override
  String get syncChoose => 'Zachowaj tę wersję';

  @override
  String get syncRemoved => 'Usuń wpis';

  @override
  String get syncKeep => 'Zachowaj wpis';

  @override
  String get syncCleared => 'Wyczyść pole';

  @override
  String get syncLocalVersion => 'Na tym urządzeniu';

  @override
  String get syncStale => 'Wpis się zmienił. Sprawdź wersje ponownie.';

  @override
  String get syncAreaName => 'Nazwa sfery';

  @override
  String get syncAreaIcon => 'Ikona sfery';

  @override
  String get syncAreaQuestion => 'Pytanie dotyczące sfery';

  @override
  String get syncCounterValue => 'Dzienna wartość licznika';

  @override
  String get syncRelationshipLink => 'Powiązanie zadania z obszarem „Relacje”';

  @override
  String get syncEntry => 'Wpis';

  @override
  String get syncQueueHint =>
      'Zmiany pozostają w kolejce na tym urządzeniu, aż każdy odbiorca potwierdzi ich zapisanie. Przy odroczonym dostarczaniu serwer przechowuje zaszyfrowane zmiany maksymalnie 30 dni.';

  @override
  String get syncStart => 'Włącz synchronizację';

  @override
  String get syncScope =>
      'Zweryfikowane urządzenia będą synchronizować zapisaną historię, nowe wpisy, zmiany i usunięcia tylko w kategoriach włączonych na obu urządzeniach. Mogą one obejmować ustawienia i dzienne wartości licznika oraz powiązania zadań z obszarem „Relacje”.';

  @override
  String get syncCategories => 'Kategorie synchronizacji';

  @override
  String get syncCategoriesHint =>
      'Ten wybór dotyczy tego urządzenia. Zapisana historia, nowe wpisy, zmiany i usunięcia synchronizują się tylko w kategoriach włączonych na obu urządzeniach. Wyłączenie kategorii wyłącza też zależne od niej kategorie. Dane lokalne pozostają na urządzeniu. Załączniki włącz osobno.';

  @override
  String syncRequires(String categories) {
    return 'Najpierw włącz $categories';
  }

  @override
  String get syncCatDay => 'Nastrój i tekst dnia';

  @override
  String get syncCatAreas => 'Obszary, pola i kolejność';

  @override
  String get syncCatEntries => 'Wpisy i oceny obszarów';

  @override
  String get syncCatPlans => 'Zadania, powtórzenia i podzadania';

  @override
  String get syncCatNotes => 'Notatki i powiązania';

  @override
  String get syncCatTimers => 'Minutniki';

  @override
  String get syncCatGoals => 'Cele i nagrody';

  @override
  String get syncCatReminders => 'Przypomnienia i alerty';

  @override
  String get syncCatAlarms => 'Budziki';

  @override
  String get syncCatCounter => 'Licznik i jego wartości';

  @override
  String get syncCatRelationships => 'Powiązania zadań z obszarem „Relacje”';

  @override
  String get syncCatRules => 'Reguły limitów czasu w aplikacjach';

  @override
  String get syncCatPreferences => 'Język, motyw i karty statystyk';

  @override
  String get syncAttachments => 'Nagrania głosowe i rysunki';

  @override
  String get syncAttachmentsHint =>
      'Włącz osobno na obu zgodnych urządzeniach.';

  @override
  String get syncAttachmentsConsent =>
      'Zweryfikowane urządzenia będą synchronizować nagrania i rysunki ze wszystkich zapisanych dni, także wcześniejszych, wraz ze zmianami i usunięciami. Szkice i pliki powyżej 5 MiB zostaną tutaj. Wyłączenie tej opcji nie usunie zapisanych kopii.';

  @override
  String get syncAttachmentsLarge => 'Pliki lokalne powyżej 5 MiB';

  @override
  String get syncAttachmentKeep => 'Zachowaj załącznik';

  @override
  String get syncExcluded =>
      'Notatki i inne wpisy w obszarze „Relacje”, dane cyklu, szkice, dane zdrowotne i ustawienia zabezpieczeń pozostają na tym urządzeniu. Nagrania głosowe i rysunki wymagają osobnej zgody.';

  @override
  String get syncWaiting => 'Oczekiwanie na synchronizację';

  @override
  String get syncSending => 'Wysyłanie zmian…';

  @override
  String get syncOnline => 'Połączono';

  @override
  String get syncRetrying => 'Automatyczna ponowna próba';

  @override
  String get syncLastExchange => 'Ostatnia udana synchronizacja';

  @override
  String get syncNever => 'Jeszcze nie synchronizowano';

  @override
  String get syncQueued => 'W tym na serwerze';

  @override
  String get syncExpires => 'Najbliższy termin wygaśnięcia';

  @override
  String get syncNoPackets => 'Kolejka jest pusta';

  @override
  String get syncRecovering => 'Ponowne sprawdzanie';

  @override
  String get syncFailed => 'Synchronizacja nie powiodła się';

  @override
  String get syncConnectionError =>
      'Sprawdź połączenie z internetem i dostępność serwera.';

  @override
  String get syncLocalError =>
      'Nie udało się przygotować zmian na tym urządzeniu.';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncServerMissing =>
      'W tej wersji nie skonfigurowano serwera synchronizacji.';

  @override
  String get syncNeedsPeer => 'Oczekiwanie na inne urządzenie';

  @override
  String get syncWaitingDelivery => 'Oczekiwanie na potwierdzenie dostarczenia';

  @override
  String get syncReconcileHint =>
      'Okres przechowywania minął. Denoti ponownie wyśle aktualne zmiany.';

  @override
  String get supportTitle => 'Pomoc';

  @override
  String get supportWrite => 'Napisz do nas';

  @override
  String get supportIntro =>
      'Zespół Denoti otrzyma wiadomość na prywatnym czacie w Telegramie.';

  @override
  String get supportTopic => 'Temat';

  @override
  String get supportBug => 'Błąd';

  @override
  String get supportIdea => 'Pomysł';

  @override
  String get supportQuestion => 'Pytanie';

  @override
  String get supportMessage => 'Wiadomość';

  @override
  String get supportHint => 'Co się stało lub co możemy poprawić?';

  @override
  String get supportContact => 'Kontakt do odpowiedzi';

  @override
  String get supportContactHint => 'E-mail lub @username';

  @override
  String get supportNoContact =>
      'Bez danych kontaktowych nie będziemy mogli odpowiedzieć.';

  @override
  String get supportInvalidContact =>
      'Podaj prawidłowy adres e-mail lub nazwę użytkownika Telegrama w formacie @username.';

  @override
  String get supportDevice => 'Dołącz platformę i wersję aplikacji';

  @override
  String get supportPrivacyTitle => 'Co wysyłamy';

  @override
  String get supportScreenshotAdd => 'Dodaj zrzut ekranu';

  @override
  String get supportScreenshot => 'Zrzut ekranu';

  @override
  String get supportScreenshotPreview => 'Zobacz zrzut ekranu';

  @override
  String get supportScreenshotRemove => 'Usuń zrzut ekranu';

  @override
  String get supportScreenshotError =>
      'Nie udało się otworzyć obrazu. Wybierz inny.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Ze zrzutem ekranu możesz wysłać do $limit znaków. Skróć tekst lub usuń zrzut.';
  }

  @override
  String get supportPrivacy =>
      'Dołączamy tylko wybrany zrzut ekranu. Ukryj hasła i kody dostępu. Wpisy z dziennika i rejestry błędów nie są dodawane automatycznie.';

  @override
  String get supportSend => 'Wyślij';

  @override
  String get supportSending => 'Wysyłanie…';

  @override
  String get supportSent => 'Dostarczono zgłoszenie';

  @override
  String get supportThanks => 'Dziękujemy za pomoc w ulepszaniu Denoti!';

  @override
  String get supportNew => 'Nowe zgłoszenie';

  @override
  String get supportOffline => 'Brak połączenia';

  @override
  String get supportDraftSaved => 'Szkic zapisano na tym urządzeniu.';

  @override
  String get supportDraftError =>
      'Nie udało się zapisać szkicu na tym urządzeniu.';

  @override
  String get supportUnknown => 'Czekamy na potwierdzenie';

  @override
  String get supportUnknownDetail =>
      'Nie wiemy jeszcze, czy zgłoszenie dotarło. Sprawdź status, by uniknąć ponownego wysłania.';

  @override
  String get supportCheck => 'Sprawdź status';

  @override
  String get supportLimited =>
      'Zbyt wiele zgłoszeń. Spróbuj ponownie za minutę.';

  @override
  String get supportDailyLimit =>
      'Z tej sieci można wysłać do 5 zgłoszeń w ciągu 24 godzin. Spróbuj ponownie później.';

  @override
  String get supportUnavailable => 'Nie udało się wysłać. Spróbuj później.';

  @override
  String get supportInvalid => 'Sprawdź treść wiadomości i dane kontaktowe.';

  @override
  String get supportRetry => 'Wyślij ponownie';

  @override
  String get supportNumber => 'Numer zgłoszenia';

  @override
  String get supportReply => 'Skorzystamy z podanych danych, aby odpowiedzieć.';

  @override
  String get supportTeam => 'Zespół Denoti';

  @override
  String get supportExplain =>
      'Opisz problem lub podziel się pomysłem. Nie potrzebujesz subskrypcji.';

  @override
  String get supportRequired => 'Wymagane';

  @override
  String get supportSyncTitle => 'Jeśli nie widzisz zmian';

  @override
  String get supportSyncOnline =>
      'Podłącz oba urządzenia do internetu i otwórz na nich Denoti.';

  @override
  String get supportSyncAccount =>
      'Upewnij się, że na obu wybrano ten sam profil Denoti.';

  @override
  String get supportSyncTrust =>
      'Sprawdź, czy oba urządzenia są zaufane i czy włączono synchronizację potrzebnych danych.';

  @override
  String get supportMine => 'Moje zgłoszenie';

  @override
  String get supportNotProvided => 'Nie podano';

  @override
  String get supportCheckInfo =>
      'Sprawdzenie statusu nie utworzy nowego zgłoszenia.';

  @override
  String get supportChecking => 'Sprawdzanie…';

  @override
  String get analyticsTitle => 'Analityka techniczna';

  @override
  String get analyticsLocal =>
      'Denoti oblicza statystyki dziennika na tym urządzeniu.';

  @override
  String get analyticsReport =>
      'Za Twoją zgodą serwer synchronizacji Denoti otrzyma tylko wersję aplikacji, platformę i kategorię wyniku synchronizacji. Raporty nie zawierają wpisów ani identyfikatorów.';

  @override
  String get analyticsRetention =>
      'Serwer przechowuje w pamięci tylko zbiorcze liczniki i zeruje je codziennie o 00:00 UTC.';

  @override
  String get analyticsToggle => 'Wysyłaj raporty techniczne';

  @override
  String get analyticsChoice =>
      'W każdej chwili możesz tu wyłączyć raporty. Synchronizacja nadal będzie działać.';

  @override
  String get analyticsUnavailable =>
      'W tej wersji nie skonfigurowano serwera synchronizacji. Raporty nie są wysyłane.';

  @override
  String get planColor => 'Kolor zadania';

  @override
  String get colorAuto => 'Automatyczny';

  @override
  String get colorAccent => 'Kolor akcentu';

  @override
  String get colorLavender => 'Lawendowy';

  @override
  String get colorBlue => 'Niebieski';

  @override
  String get colorMint => 'Miętowy';

  @override
  String get colorGold => 'Złoty';

  @override
  String get colorPink => 'Różowy';

  @override
  String get backupTitle => 'Zaszyfrowana kopia zapasowa';

  @override
  String get backupAutomatic => 'Automatyczne kopie zapasowe';

  @override
  String get backupAutomaticHint =>
      'Denoti zapisuje na tym urządzeniu osobną kopię 5 minut po ostatniej zmianie.';

  @override
  String get backupAutomaticUnlock =>
      'Utwórz lub sprawdź ręczną kopię zapasową, aby Denoti mogło zapisać klucz w pęku kluczy tego urządzenia.';

  @override
  String get backupAutomaticActive =>
      'Po odblokowaniu lub ponownym uruchomieniu aplikacji tworzenie kopii zostanie automatycznie wznowione.';

  @override
  String get backupAutomaticKeyError =>
      'Brak dostępu do klucza kopii zapasowej w pęku kluczy. Sprawdź ponownie ręczną kopię zapasową.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Kopie automatyczne są wyłączone. Odblokuj pęk kluczy, aby usunąć zapisany klucz.';

  @override
  String get backupAutomaticKeyPending => 'Sprawdzanie pęku kluczy…';

  @override
  String get backupAutomaticFailed =>
      'Nie udało się zaktualizować automatycznej kopii.';

  @override
  String get backupAutomaticExport => 'Zapisz automatyczną kopię…';

  @override
  String get backupAutomaticLatest => 'Ostatnia kopia na tym urządzeniu';

  @override
  String get backupFolderLatest => 'Ostatni zapis w folderze';

  @override
  String get backupTimeUnknown => 'Brak danych';

  @override
  String get backupFolder => 'Dodatkowy folder kopii zapasowych';

  @override
  String get backupFolderHint =>
      'Denoti przechowuje 7 ostatnich zaszyfrowanych kopii zapasowych z tego urządzenia w wybranym folderze lokalnym lub w iCloud Drive.';

  @override
  String get backupFolderChoose => 'Wybierz folder…';

  @override
  String get backupFolderChange => 'Zmień folder…';

  @override
  String get backupFolderRemove => 'Przestań używać folderu';

  @override
  String get backupFolderError =>
      'Nie można użyć tego folderu. Sprawdź uprawnienia lub wybierz inny.';

  @override
  String get backupFolderWriteError =>
      'Kopia lokalna jest bezpieczna. Nie udało się zapisać dodatkowej kopii.';

  @override
  String get backupFolderLocal => 'Tylko na tym urządzeniu';

  @override
  String get backupAutomaticReadError =>
      'Nie udało się wczytać tego ustawienia.';

  @override
  String get backupAutomaticError =>
      'Nie udało się zapisać wyboru. Spróbuj ponownie.';

  @override
  String get backupIntro =>
      'Kopia zapasowa zawiera wpisy w dzienniku, nagrania głosowe i rysunki. Możesz ją utworzyć i sprawdzić bez logowania.';

  @override
  String get backupPasswordHint =>
      'Użyj osobnego hasła o długości co najmniej 12 znaków. Zachowaj je w bezpiecznym miejscu. Denoti nie będzie w stanie go odzyskać.';

  @override
  String get backupCreate => 'Utwórz i sprawdź';

  @override
  String get backupReplace => 'Zastąp kopię';

  @override
  String get backupReplacePrompt =>
      'Zastąpić poprzednią kopię po pomyślnej weryfikacji nowej?';

  @override
  String get backupVerify => 'Sprawdź przywracanie';

  @override
  String get backupSuccess =>
      'Test przywracania zakończony pomyślnie. Wpisy w dzienniku pozostały bez zmian.';

  @override
  String get backupCreateError =>
      'Nie udało się utworzyć i sprawdzić kopii. Sprawdź ilość wolnego miejsca i spróbuj ponownie.';

  @override
  String get backupVerifyError =>
      'Sprawdź hasło. Kopia może być uszkodzona lub niedostępna.';

  @override
  String get backupReadError =>
      'Nie udało się sprawdzić, czy istnieje kopia zapasowa.';

  @override
  String get backupTooLarge =>
      'Dziennik jest za duży, by utworzyć kopię na tym urządzeniu.';

  @override
  String get backupExport => 'Zapisz plik…';

  @override
  String get backupExportHint =>
      'Plik będzie zawierać dane z chwili utworzenia kopii. Do jego otwarcia potrzebne będzie hasło do tej kopii.';

  @override
  String get backupExportSuccess => 'Zapisano zaszyfrowany plik.';

  @override
  String get backupExportError =>
      'Nie udało się zapisać pliku. Sprawdź ilość wolnego miejsca lub wybierz inny folder.';

  @override
  String get backupExportStale =>
      'Lokalna kopia zapasowa zmieniła się lub jest niedostępna. Odśwież dane i spróbuj ponownie.';

  @override
  String get backupImport => 'Przywróć z pliku…';

  @override
  String get backupImportHint =>
      'Wpisz hasło wybranej kopii zapasowej, aby ją sprawdzić bez wprowadzania zmian w dzienniku.';

  @override
  String get backupImportCheck => 'Sprawdź plik';

  @override
  String get backupImportPreview => 'Podgląd';

  @override
  String get backupImportDate => 'Data modyfikacji pliku';

  @override
  String get backupImportAttachments => 'Załączniki';

  @override
  String get backupImportWarning =>
      'Przywrócenie zastąpi bieżący dziennik danymi z kopii zapasowej. Wszystkie zmiany, których nie ma w kopii, zostaną utracone.';

  @override
  String get backupImportReadError =>
      'Nie udało się otworzyć pliku. Wybierz kopię w formacie .denoti, do której masz dostęp.';

  @override
  String get backupImportIncompatible =>
      'Ta wersja Denoti nie obsługuje formatu lub struktury danych tej kopii zapasowej.';

  @override
  String get backupImportTooLarge =>
      'Plik przekracza dopuszczalny rozmiar kopii zapasowej.';

  @override
  String get backupRestore => 'Przywróć dziennik…';

  @override
  String get backupRestoreConfirm => 'Zastąp dziennik';

  @override
  String get backupRestoreHint =>
      'Wpisz ponownie hasło tej kopii, aby potwierdzić zastąpienie dziennika. Synchronizacja na tym urządzeniu zostanie wyłączona. W razie błędu obecne dane zostaną zachowane.';

  @override
  String get backupRestoreProgress => 'Przywracanie dziennika…';

  @override
  String get backupRestoreSuccess =>
      'Przywrócono dziennik. Synchronizacja na tym urządzeniu jest wyłączona.';

  @override
  String get backupRestoreError =>
      'Nie udało się przywrócić dziennika. Obecne dane zostały zachowane.';

  @override
  String get backupRestorePasswordError =>
      'Nieprawidłowe hasło kopii zapasowej. Spróbuj ponownie.';

  @override
  String get backupRestoreWarning =>
      'Niewysłane zmiany zostaną usunięte z kolejki. Przywrócone wpisy pozostaną na tym urządzeniu do czasu ponownego włączenia synchronizacji.';

  @override
  String get backupRestoreAlarms => 'Przywrócone budziki zostaną wstrzymane.';

  @override
  String get start => 'Zacznij';

  @override
  String get storage => 'Przechowywanie danych';

  @override
  String get close => 'Zamknij';

  @override
  String get macFree => 'Na Macu · Bezpłatnie';

  @override
  String get phoneFree => 'Na telefonie · Bezpłatnie';

  @override
  String get offline =>
      'Możesz pisać bez internetu. Wpisy są zapisywane na tym urządzeniu.';

  @override
  String get comingPrice => 'Wkrótce · 5 USD miesięcznie';

  @override
  String get planDetails =>
      'Subskrypcja będzie potrzebna tylko do synchronizacji dziennika między urządzeniami.';

  @override
  String get goJournal => 'Otwórz dziennik';

  @override
  String get day => 'Dzień';

  @override
  String get calendar => 'Kalendarz';

  @override
  String get plans => 'Plany';

  @override
  String get tasks => 'Zadania';

  @override
  String get reminders => 'Przypomnienia';

  @override
  String get alarms => 'Budziki';

  @override
  String get alarm => 'Budzik';

  @override
  String get alarmAdd => 'Dodaj budzik';

  @override
  String get alarmNew => 'Nowy budzik';

  @override
  String get alarmEdit => 'Edytuj budzik';

  @override
  String get alarmDelete => 'Usuń budzik';

  @override
  String get alarmRemoveHint =>
      'Budzik zostanie usunięty razem z odłożonym alarmem.';

  @override
  String get alarmName => 'Nazwa budzika';

  @override
  String get alarmWake => 'Pobudka';

  @override
  String get alarmNext => 'Następny alarm';

  @override
  String get alarmEmpty => 'Nie masz jeszcze budzików';

  @override
  String get alarmNoNext => 'Brak zaplanowanych alarmów';

  @override
  String get alarmSnooze => 'Drzemka na 10 min';

  @override
  String get alarmStop => 'Zatrzymaj';

  @override
  String get alarmSnoozed => 'Drzemka';

  @override
  String get alarmRinging => 'Już czas';

  @override
  String get alarmTest => 'Sprawdź dźwięk';

  @override
  String get alarmPermission => 'Zezwól na alarmy';

  @override
  String get alarmDenied =>
      'Alarmy są wyłączone w ustawieniach systemowych. Harmonogram został zapisany.';

  @override
  String get alarmFallback =>
      'Na tym urządzeniu dostępne są tylko zwykłe przypomnienia. Dźwięk zależy od ustawień powiadomień i trybu skupienia.';

  @override
  String get alarmLimit =>
      'Nie udało się zaplanować części alarmów. Wyłącz zbędne budziki lub skróć harmonogram.';

  @override
  String get alarmPast =>
      'Wybierz późniejszą godzinę lub zmień ustawienia powtarzania.';

  @override
  String get alarmDevice => 'Urządzenie z budzikiem';

  @override
  String get alarmDeviceHint =>
      'Otwórz Denoti na wybranym urządzeniu, aby pobrać harmonogram i zezwolić na alarmy.';

  @override
  String get alarmSignal => 'Godzina alarmu';

  @override
  String get alarmEnabled => 'Włączony';

  @override
  String get alarmDisabled => 'Wyłączony';

  @override
  String get alarmUnavailable =>
      'Nie udało się ustawić alarmu. Sprawdź uprawnienia i spróbuj ponownie.';

  @override
  String get alarmHorizon =>
      'Przy złożonych harmonogramach Denoti ustawia z wyprzedzeniem kilka najbliższych alarmów. Otwieraj aplikację, by zaplanować kolejne.';

  @override
  String get alarmUsage =>
      'Denoti używa alarmów, by dać Ci znać o wybranej godzinie, nawet gdy ekran jest zablokowany.';

  @override
  String get alarmPreview => 'Podgląd';

  @override
  String get alarmCancelSnooze => 'Anuluj drzemkę';

  @override
  String get alarmCheck => 'Podgląd alarmu';

  @override
  String get alarmMacNotice =>
      'Mac korzysta z powiadomień. Dźwięk zależy od ustawień powiadomień i trybu skupienia. W trybie uśpienia Mac może nie odtworzyć dźwięku.';

  @override
  String get alarmHaptics => 'Wibracje';

  @override
  String get alarmHapticsSystem => 'Steruje nimi iOS';

  @override
  String get alarmTrial => 'Alarm testowy';

  @override
  String get alarmTrialAction => 'Zaplanuj alarm testowy';

  @override
  String get alarmTrialHint =>
      'Zapisz, aby ustawić jeden rzeczywisty alarm. Może zadzwonić nawet w trybie cichym.';

  @override
  String get alarmTrialFallback =>
      'Zapisz, aby zaplanować jedno powiadomienie testowe.';

  @override
  String get alarmSoundFallback =>
      'Dźwięk jest niedostępny. Zamiast niego usłyszysz dźwięk systemowy.';

  @override
  String get newReminder => 'Nowe przypomnienie';

  @override
  String get editReminder => 'Edytuj przypomnienie';

  @override
  String get addReminder => 'Dodaj przypomnienie';

  @override
  String get createReminder => 'Utwórz przypomnienie';

  @override
  String get deleteReminder => 'Usuń przypomnienie';

  @override
  String get deleteReminderHint =>
      'To przypomnienie i wszystkie jego przyszłe powiadomienia zostaną usunięte.';

  @override
  String get reminderText => 'Treść przypomnienia';

  @override
  String get reminderPlaceholder => 'Na przykład podlać kwiaty';

  @override
  String get reminderTimes => 'Godziny powiadomień';

  @override
  String get reminderTimeHint =>
      'Do trzech razy dziennie. Każde powiadomienie liczy się osobno.';

  @override
  String get addTime => 'Dodaj godzinę';

  @override
  String get removeTime => 'Usuń godzinę';

  @override
  String get duplicateTime => 'Ta godzina jest już wybrana';

  @override
  String get noReminderTimes =>
      'Wszystkie terminy już minęły. Zmień godzinę lub datę.';

  @override
  String get activeReminders => 'Aktywne';

  @override
  String get taskReminders => 'Przypomnienia o zadaniach';

  @override
  String get noReminders => 'Brak przypomnień';

  @override
  String get noRemindersHint =>
      'Wybierz dni i godziny, w których chcesz otrzymywać powiadomienia.';

  @override
  String get pauseReminder => 'Wstrzymaj';

  @override
  String get resumeReminder => 'Wznów';

  @override
  String get paused => 'Wstrzymane';

  @override
  String get active => 'Aktywne';

  @override
  String get ended => 'Zakończone';

  @override
  String get nextAlert => 'Następne powiadomienie';

  @override
  String get alertSound => 'Dźwięk';

  @override
  String get alertSounds => 'Dźwięki powiadomień';

  @override
  String get alerts => 'Powiadomienia';

  @override
  String get alertOff => 'Bez powiadomienia';

  @override
  String get alertAtStart => 'Na początku';

  @override
  String get alertBefore => 'Przed rozpoczęciem';

  @override
  String get alertDenied =>
      'Powiadomienia są wyłączone. Zezwól na nie w ustawieniach systemu.';

  @override
  String get alertFailed =>
      'Nie udało się zaktualizować powiadomień. Spróbuj ponownie.';

  @override
  String get enableAlerts => 'Włącz powiadomienia';

  @override
  String get alertEnabled => 'Powiadomienia dozwolone';

  @override
  String get alertHorizon =>
      'Denoti planuje do 60 najbliższych powiadomień. Otwieraj aplikację, aby odświeżać harmonogram.';

  @override
  String get soundSystem => 'Systemowy';

  @override
  String get soundSilent => 'Bez dźwięku';

  @override
  String get soundInherit => 'Domyślny';

  @override
  String get soundDew => 'Kropla';

  @override
  String get soundOrbit => 'Łagodne nuty';

  @override
  String get soundChime => 'Dzwonek';

  @override
  String get soundTide => 'Przypływ';

  @override
  String get soundAdd => 'Importuj dźwięk';

  @override
  String get soundBuiltIn => 'Wbudowane dźwięki';

  @override
  String get soundCustom => 'Moje dźwięki';

  @override
  String get soundPreview => 'Odsłuchaj';

  @override
  String get soundRemove => 'Usuń dźwięk';

  @override
  String get soundRemoveHint => 'Ten dźwięk zostanie zastąpiony domyślnym.';

  @override
  String get soundInvalid =>
      'Nie udało się otworzyć dźwięku. Wybierz inny plik audio.';

  @override
  String get soundLimit => 'Wybierz plik audio krótszy niż 30 sekund.';

  @override
  String get soundGroups => 'Typy powiadomień';

  @override
  String get soundAreaHint =>
      'Dźwięk sfery ma pierwszeństwo przed dźwiękiem grupy. Dla pojedynczego przypomnienia możesz wybrać osobny dźwięk.';

  @override
  String get soundImportHint =>
      'Nagranie musi trwać krócej niż 30 sekund. Plik jest przechowywany na tym urządzeniu.';

  @override
  String get reminderLabel => 'Przypomnienie';

  @override
  String get planAdd => 'Dodaj zadanie';

  @override
  String get planNew => 'Nowe zadanie';

  @override
  String get planCreate => 'Utwórz zadanie';

  @override
  String get planNameHint => 'Na przykład spacer nad rzeką';

  @override
  String get planEdit => 'Edytuj zadanie';

  @override
  String get planRemove => 'Usuń zadanie';

  @override
  String get planRemoveConfirm => 'Usunąć zadanie?';

  @override
  String get planOnlyThis => 'Tylko to zadanie';

  @override
  String get planFollowing => 'To i kolejne zadania';

  @override
  String get planOnce => 'Raz';

  @override
  String get planDaily => 'Codziennie';

  @override
  String get planWeekly => 'Wybierz dni';

  @override
  String get planWeekdays => 'W dni robocze';

  @override
  String get planRepeat => 'Powtarzanie';

  @override
  String get planChooseDays => 'Wybierz co najmniej jeden dzień tygodnia';

  @override
  String get planNoArea => 'Bez sfery';

  @override
  String get planDate => 'Data';

  @override
  String get planTime => 'Godzina';

  @override
  String get planPending => 'Zaplanowane';

  @override
  String get planCompleted => 'Wykonane';

  @override
  String get planEmpty => 'Na ten dzień nie ma żadnych zadań';

  @override
  String get planNext => 'Następne powtórzenie';

  @override
  String get planPrevWeek => 'Poprzedni tydzień';

  @override
  String get planNextWeek => 'Następny tydzień';

  @override
  String get planError => 'Nie udało się zapisać zmian. Spróbuj ponownie.';

  @override
  String get planUndo => 'Oznacz jako niewykonane';

  @override
  String get planCheck => 'Oznacz jako wykonane';

  @override
  String get planAllDone => 'Wszystkie zadania wykonane';

  @override
  String get planOnceHint => 'To zadanie nie powtórzy się po wykonaniu.';

  @override
  String get planDailyHint => 'To zadanie będzie pojawiać się codziennie.';

  @override
  String get planScope => 'Co chcesz zmienić?';

  @override
  String get planSeriesHint => 'Poprzednie dni pozostaną bez zmian.';

  @override
  String get repeatNone => 'Nie powtarzaj';

  @override
  String get repeatWeekends => 'W weekendy';

  @override
  String get repeatWeekly => 'Co tydzień';

  @override
  String get repeatMonthly => 'Co miesiąc';

  @override
  String get repeatYearly => 'Co rok';

  @override
  String get repeatCustom => 'Własny harmonogram';

  @override
  String get repeatCustomHint => 'Odstęp, dni tygodnia lub miesiąca';

  @override
  String get repeatApply => 'Zastosuj';

  @override
  String get repeatEnd => 'Zakończenie';

  @override
  String get repeatNever => 'Nigdy';

  @override
  String get repeatUnlimited => 'Bez daty końcowej';

  @override
  String get repeatUntil => 'W wybranym dniu';

  @override
  String get repeatCount => 'Po określonej liczbie powtórzeń';

  @override
  String get repeatCountHint => 'Każde powtórzenie liczy się osobno.';

  @override
  String get repeatInclusive => 'Włącznie z tym dniem';

  @override
  String get repeatEndTitle => 'Kiedy zakończyć powtarzanie?';

  @override
  String get repeatDays => 'Dni';

  @override
  String get repeatWeeks => 'Tygodnie';

  @override
  String get repeatMonths => 'Miesiące';

  @override
  String get repeatYears => 'Lata';

  @override
  String get repeatDayUnit => 'd';

  @override
  String get repeatWeekUnit => 'tyg.';

  @override
  String get repeatMonthUnit => 'mies.';

  @override
  String get repeatYearUnit => 'r.';

  @override
  String get repeatEvery => 'Powtarzaj co';

  @override
  String get repeatOnDays => 'Dni tygodnia';

  @override
  String get repeatByDate => 'Według daty';

  @override
  String get repeatByWeekday => 'Według dnia tygodnia';

  @override
  String get repeatOrdinal => 'Tydzień miesiąca';

  @override
  String get repeatFirst => 'Pierwszy';

  @override
  String get repeatSecond => 'Drugi';

  @override
  String get repeatThird => 'Trzeci';

  @override
  String get repeatFourth => 'Czwarty';

  @override
  String get repeatLast => 'Ostatni';

  @override
  String get repeatDayOfMonth => 'Dzień miesiąca';

  @override
  String get repeatSchedule => 'Harmonogram';

  @override
  String get repeatNoDates =>
      'Żadna data nie pasuje do harmonogramu. Zmień regułę lub datę końcową.';

  @override
  String get repeatMonday => 'Tydzień zaczyna się w poniedziałek.';

  @override
  String get repeatUpcoming => 'Najbliższe terminy';

  @override
  String get repeatShortMonth =>
      'Jeśli w danym miesiącu brakuje wybranego dnia, zadanie przypada na ostatni dzień miesiąca. Kolejne terminy nadal zależą od pierwotnie wybranego dnia.';

  @override
  String repeatEveryDays(String value) {
    return 'Co $value dni';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Co $value tyg.';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Co $value mies.';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Co $value r.';
  }

  @override
  String repeatOnDate(String value) {
    return '$value. dnia miesiąca';
  }

  @override
  String repeatUpTo(String value) {
    return 'Do $value włącznie';
  }

  @override
  String repeatAfter(String value) {
    return 'Po $value powt.';
  }

  @override
  String get stats => 'Statystyki';

  @override
  String get apps => 'Aplikacje';

  @override
  String get usageDevices => 'Według urządzeń';

  @override
  String get usagePhone => 'Telefon';

  @override
  String get usageComputer => 'Komputer';

  @override
  String get usageSum => 'Łączny czas na urządzeniach';

  @override
  String get usageSumHint =>
      'Czas równoczesnego korzystania z kilku urządzeń liczy się osobno. Każde urządzenie ma własny limit.';

  @override
  String get usageShare => 'Udostępniaj podsumowania';

  @override
  String get usageShareHint =>
      'Udostępniasz tylko łączny czas w danym dniu i typ urządzenia, bez nazw aplikacji. Po wyłączeniu tej opcji podsumowania znikną przy następnej synchronizacji.';

  @override
  String get usageManual => 'Wpisz czas za dzień';

  @override
  String get usageManualSource => 'Wpisano ręcznie';

  @override
  String get usageAppleHint =>
      'Apple pokazuje czas przed ekranem tylko w raporcie systemowym. Aby zobaczyć czas z iPhone’a na komputerze, wpisz ręcznie sumę za dzień.';

  @override
  String get usageWaiting =>
      'Włącz udostępnianie podsumowań na obu urządzeniach.';

  @override
  String get usageNoSource => 'Urządzenie nie przesłało danych za ten okres.';

  @override
  String get usageUpdated => 'Zaktualizowano';

  @override
  String get usageInvalid => 'Podaj czas od 0 do 24 godzin.';

  @override
  String get usageNotConnected =>
      'Aby udostępniać podsumowania, włącz synchronizację Denoti na obu urządzeniach.';

  @override
  String get usageUpgrade =>
      'Serwer i oba urządzenia muszą obsługiwać udostępnianie podsumowań.';

  @override
  String get usagePartial => 'Uwzględniono tylko dni z danymi.';

  @override
  String get usageClear => 'Usuń sumę za dzień';

  @override
  String get usageDeviceLocal => 'To urządzenie';

  @override
  String get usageAutomatic => 'Automatycznie';

  @override
  String get usageOff => 'Pomiar czasu jest wyłączony';

  @override
  String get appTimeTitle => 'Czas w aplikacjach';

  @override
  String get appTimeEmpty => 'Brak danych za ten okres';

  @override
  String get appTimeUnavailable =>
      'Automatyczne mierzenie czasu jest niedostępne w tej wersji.';

  @override
  String get appTimePermission => 'Zezwolić na mierzenie czasu?';

  @override
  String get appTimeConsent =>
      'Zezwól Denoti na dostęp do funkcji Czas przed ekranem. Możesz cofnąć zgodę w ustawieniach systemu.';

  @override
  String get appTimeAndroidConsent =>
      'W ustawieniach Androida zezwól Denoti na dostęp do statystyk użytkowania. Dane poszczególnych aplikacji pozostają na urządzeniu. Dzienna suma jest udostępniana tylko za Twoją zgodą.';

  @override
  String get appTimeAndroidSettings => 'Otwórz ustawienia';

  @override
  String get appTimeAndroidAlerts =>
      'Aplikacja pozostanie dostępna. Android może dostarczać powiadomienia z opóźnieniem.';

  @override
  String get appTimeAndroidTask =>
      'Raport obejmuje cały czas korzystania z aplikacji. Minutnik zadania działa niezależnie.';

  @override
  String get appTimeAllow => 'Zezwól na dostęp';

  @override
  String get appTimeDenied =>
      'Dostęp do funkcji Czas przed ekranem jest wyłączony. Sprawdź ustawienia systemu.';

  @override
  String get appTimeCheck => 'Sprawdź dostęp';

  @override
  String get appTimeAppleGuide =>
      'W Ustawieniach otwórz Czas przed ekranem i włącz aktywność w aplikacjach i witrynach. System mierzy czas także po zamknięciu Denoti.';

  @override
  String get appTimePrivacy => 'Denoti nie odczytuje zawartości ekranu.';

  @override
  String get appTimeTracking => 'Pomiar czasu';

  @override
  String get appTimeTrackingHint =>
      'Po włączeniu tej opcji Denoti mierzy czas spędzony w aktywnej aplikacji, dopóki działa. Dane poszczególnych aplikacji pozostają na urządzeniu. Dzienna suma jest udostępniana tylko za Twoją zgodą.';

  @override
  String get appTimeDesktopHint =>
      'Podczas działania Denoti mierzy czas spędzony w aktywnej aplikacji. Dane poszczególnych aplikacji pozostają na urządzeniu. Dzienna suma jest udostępniana tylko za Twoją zgodą.';

  @override
  String get appTimeWayland =>
      'W tej sesji Wayland Denoti nie może rozpoznać aktywnej aplikacji. Możesz użyć minutnika w zadaniu lub przełączyć się na sesję X11.';

  @override
  String get appTimeIdle =>
      'Po 5 minutach bezczynności pomiar czasu zostaje wstrzymany.';

  @override
  String get appTimeWaiting =>
      'Użyj innej aplikacji przez kilka sekund, a potem wróć tutaj.';

  @override
  String get appTimeError =>
      'Nie udało się zaktualizować pomiaru czasu. Spróbuj ponownie.';

  @override
  String get appTimeManual =>
      'Aby mierzyć czas ręcznie, uruchom minutnik w zadaniu.';

  @override
  String get appTimeTasks => 'Przejdź do zadań';

  @override
  String get appTimeLink => 'Połącz z dziennikiem';

  @override
  String get appTimeByArea => 'Według sfer';

  @override
  String get appTimeUnlinked => 'Bez powiązania';

  @override
  String get appTimeAutomatic =>
      'Cały czas spędzony w aplikacji jest przypisywany do wybranej sfery.';

  @override
  String get appTimeDuringTask =>
      'Liczy się tylko czas spędzony w aplikacji, gdy działa minutnik wybranego zadania lub jednego z jego podzadań. Nie wpływa to na minutnik.';

  @override
  String get appTimeSelectApps => 'Wybierz aplikacje';

  @override
  String get appTimeFilterHint =>
      'Wybierz pojedyncze aplikacje bez kategorii i witryn. Raport pokazuje łączny czas korzystania z aplikacji oddzielnie od czasu mierzonego przez minutnik.';

  @override
  String get appTimeNoTask => 'Bez zadania';

  @override
  String get appTimeLinkError =>
      'Nie udało się zmienić powiązania. Spróbuj ponownie.';

  @override
  String get appTimeAllApps => 'Wszystkie aplikacje';

  @override
  String get appRules => 'Wspólne reguły';

  @override
  String get appRuleName => 'Nazwa reguły';

  @override
  String get appRuleCreate => 'Utwórz wspólną regułę';

  @override
  String get appRuleUse => 'Zastosuj regułę';

  @override
  String get appRulesHint =>
      'Nazwa reguły, limit czasu, przypomnienia i powiązanie z dziennikiem są synchronizowane między zweryfikowanymi urządzeniami. Wybierz aplikację osobno na każdym urządzeniu. Czas korzystania i ustawienia blokowania pozostają na danym urządzeniu.';

  @override
  String get appRuleStop => 'Odłącz aplikację';

  @override
  String get appRuleStopHint =>
      'Bieżące ustawienia pozostaną na tym urządzeniu.';

  @override
  String get appRuleDelete => 'Usunąć regułę ze wszystkich urządzeń?';

  @override
  String get appRulePending => 'Przejrzyj zmiany';

  @override
  String get appRulesUpdate =>
      'Aby udostępniać reguły, zaktualizuj Denoti na obu urządzeniach i na serwerze.';

  @override
  String get appRulesOffline =>
      'Włącz synchronizację dziennika, aby udostępniać reguły.';

  @override
  String get appRulePrivate =>
      'Tego powiązania nie można udostępnić innym urządzeniom.';

  @override
  String get appLimits => 'Limity czasu';

  @override
  String get appLimit => 'Limit czasu';

  @override
  String get appLimitAdd => 'Dodaj limit';

  @override
  String get appLimitRemove => 'Usuń limit';

  @override
  String get appLimitDaily => 'Na dzień';

  @override
  String get appLimitWeekly => 'Na tydzień';

  @override
  String get appLimitMonthly => 'Na miesiąc';

  @override
  String get appLimitCustom => 'Własny okres';

  @override
  String get appLimitGoal => 'Cel na ten okres';

  @override
  String get appLimitLeft => 'Pozostało';

  @override
  String get appLimitReached => 'Osiągnięto limit';

  @override
  String get appLimitOver => 'Przekroczenie';

  @override
  String get appLimitUpcoming => 'Jeszcze się nie rozpoczął';

  @override
  String get appLimitEnded => 'Okres zakończony';

  @override
  String get appLimitUsed => 'Wykorzystano';

  @override
  String get appLimitHint =>
      'Limit pokazuje czas korzystania z aplikacji w wybranym okresie. Aplikacja pozostanie dostępna.';

  @override
  String get appLimitSelect =>
      'Wybierz jedną aplikację bez kategorii i witryn.';

  @override
  String get appLimitError =>
      'Nie udało się zaktualizować limitów. Spróbuj ponownie.';

  @override
  String get appLimitMax => 'Maksimum';

  @override
  String get appLimitAtEnd => 'Po osiągnięciu limitu';

  @override
  String get appLimitNotifyHint =>
      'Powiadomimy Cię, gdy czas się skończy. Możesz też wcześniej otrzymać ostrzeżenie.';

  @override
  String appLimitWarning(int minutes) {
    return 'Do osiągnięcia limitu pozostało $minutes min.';
  }

  @override
  String get appLimitRestrict => 'Ogranicz dostęp';

  @override
  String get appLimitRestricted => 'Dostęp ograniczony';

  @override
  String appLimitRestore(String date) {
    return 'Dostęp zostanie przywrócony $date o 00:00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Po upływie limitu funkcja Czas przed ekranem zablokuje dostęp do aplikacji.';

  @override
  String get appLimitAlertsOnly => 'Tylko powiadomienia';

  @override
  String get appLimitRestrictError =>
      'Nie udało się ustawić ograniczenia. Sprawdź dostęp do funkcji Czas przed ekranem i spróbuj ponownie.';

  @override
  String get appLimitGoalHint =>
      'Dla okresów dłuższych niż 7 dni to urządzenie pokazuje tylko czas korzystania z aplikacji. Nie wysyła powiadomień ani nie blokuje aplikacji.';

  @override
  String get appLimitMonitorError =>
      'Nie udało się włączyć powiadomień dla tego limitu. Spróbuj wyłączyć inny limit lub zmienić okres.';

  @override
  String get settings => 'Ustawienia';

  @override
  String get settingsJournal => 'Mój dziennik';

  @override
  String get settingsData => 'Moje dane';

  @override
  String get settingsOffline => 'Działa bez internetu';

  @override
  String get settingsOn => 'Włączono';

  @override
  String get settingsOff => 'Wyłączono';

  @override
  String get settingsVisibleAreas => 'W dzienniku';

  @override
  String get settingsCustomSounds => 'Zmienione dźwięki';

  @override
  String get settingsSystemSounds => 'Dźwięki systemowe';

  @override
  String get settingsSync => 'Synchronizacja';

  @override
  String get settingsSoon => 'Wkrótce';

  @override
  String get settingsFree => 'Bezpłatnie';

  @override
  String get settingsNow => 'Teraz';

  @override
  String get settingsPrice => '5 USD miesięcznie';

  @override
  String get settingsPhone => 'Na telefonie';

  @override
  String get settingsMac => 'Na Macu';

  @override
  String get settingsSyncInfo =>
      'Denoti automatycznie odbiera zmiany po otwarciu aplikacji, nawet gdy drugie urządzenie jest offline.';

  @override
  String get protectTitle => 'Ochrona aplikacji';

  @override
  String get protectEnabled => 'Dziennik jest chroniony';

  @override
  String get protectDisabled => 'Dostęp bez hasła';

  @override
  String get protectIntro =>
      'Ustaw hasło, by chronić swój dziennik na tym urządzeniu.';

  @override
  String get protectLocal => 'Hasło obowiązuje na tym urządzeniu.';

  @override
  String get protectUnlocking => 'Odblokowywanie';

  @override
  String get protectAppPassword => 'Hasło aplikacji';

  @override
  String get protectPassword => 'Hasło';

  @override
  String get protectCreate => 'Utwórz hasło';

  @override
  String get protectChange => 'Zmień hasło';

  @override
  String get protectDisable => 'Wyłącz ochronę';

  @override
  String get protectDisableHint =>
      'Po wyłączeniu ochrony dziennik będzie się otwierał bez hasła.';

  @override
  String get protectBioHint => 'Zamiast wpisywania hasła';

  @override
  String get protectBioUnavailable => 'Biometria jest niedostępna. Użyj hasła.';

  @override
  String get protectBioReason => 'Potwierdź dostęp do dziennika Denoti.';

  @override
  String get protectConfirm => 'Potwierdź dostęp';

  @override
  String get protectAuto => 'Automatyczna blokada';

  @override
  String get protectWhen => 'Kiedy blokować dziennik po wyjściu z aplikacji?';

  @override
  String get protectNow => 'Od razu';

  @override
  String get protectOne => 'Po 1 minucie';

  @override
  String get protectFive => 'Po 5 minutach';

  @override
  String get protectLock => 'Zablokuj teraz';

  @override
  String get protectNew => 'Nowe hasło';

  @override
  String get protectHeading => 'Hasło do dziennika';

  @override
  String get protectCurrent => 'Obecne hasło';

  @override
  String get protectRepeat => 'Powtórz hasło';

  @override
  String get protectMinimum => 'Co najmniej 8 znaków';

  @override
  String get protectMatches => 'Hasła są zgodne';

  @override
  String get protectMismatch => 'Hasła się różnią';

  @override
  String get protectSave => 'Zapisz hasło';

  @override
  String get protectSaved => 'Hasło zapisane';

  @override
  String get protectChanged => 'Hasło zmienione';

  @override
  String get protectNext => 'Przy następnym logowaniu wpisz nowe hasło.';

  @override
  String get protectCheck => 'Sprawdź blokadę';

  @override
  String get protectCheckHint =>
      'Zablokuj teraz dziennik, aby zobaczyć ekran logowania.';

  @override
  String get protectLocked => 'Dziennik zablokowany';

  @override
  String get protectEnter => 'Wpisz hasło aplikacji.';

  @override
  String get protectOpen => 'Otwórz dziennik';

  @override
  String get protectInvalid => 'Nieprawidłowe hasło. Spróbuj ponownie.';

  @override
  String get protectWait =>
      'Zbyt wiele prób. Poczekaj kilka minut lub odzyskaj dostęp.';

  @override
  String get protectForgot => 'Nie pamiętasz hasła?';

  @override
  String get protectRecover => 'Odzyskaj dostęp';

  @override
  String get protectRecoveryHint =>
      'Możesz zresetować hasło, potwierdzając tożsamość na tym urządzeniu. Może to zrobić każda osoba, która zna kod lub hasło urządzenia.';

  @override
  String get protectRecoveryReason =>
      'Potwierdź tożsamość, aby zresetować hasło do Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Nie udało się potwierdzić tożsamości. Sprawdź ustawienia zabezpieczeń urządzenia.';

  @override
  String get protectError =>
      'Nie udało się sprawdzić ustawień ochrony. Spróbuj ponownie.';

  @override
  String get protectShow => 'Pokaż hasło';

  @override
  String get protectHide => 'Ukryj hasło';

  @override
  String get protectBiometrics => 'Biometria';

  @override
  String protectBiometricLogin(String method) {
    return 'Odblokuj za pomocą $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Wpisz hasło aplikacji lub użyj $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Przy następnym logowaniu wpisz nowe hasło lub użyj $method.';
  }

  @override
  String get myDay => 'Mój dzień';

  @override
  String get today => 'Dzisiaj';

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get moodTitle => 'Jak minął ci dzień?';

  @override
  String get mood1 => 'Bardzo źle';

  @override
  String get mood2 => 'Źle';

  @override
  String get mood3 => 'W porządku';

  @override
  String get mood4 => 'Dobrze';

  @override
  String get mood5 => 'Świetnie';

  @override
  String get note => 'Moja notatka';

  @override
  String get noteHint => 'Co z dzisiejszego dnia zostało ci w pamięci?';

  @override
  String get save => 'Zapisz';

  @override
  String get saveError => 'Nie udało się zapisać wpisu. Spróbuj ponownie.';

  @override
  String get readError =>
      'Nie udało się wczytać wpisów. Nadal są na tym urządzeniu.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get themeTitle => 'Motyw';

  @override
  String get themeLocalOnly => 'Motyw tylko na tym urządzeniu';

  @override
  String get themeLocalHint => 'Wyłącz, aby przywrócić ostatni motyw konta.';

  @override
  String get themeSharedHint =>
      'Motyw jest wspólny. Włącz, aby zachować tutaj obecny motyw.';

  @override
  String get themeOrbit => 'Orbita';

  @override
  String get themePorcelain => 'Porcelana';

  @override
  String get themeShchedryk => 'Szczedryk';

  @override
  String get themeAfterglow => 'Poświata';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Podstawowe';

  @override
  String get themeHoliday => 'Świąteczne';

  @override
  String themeBase(String name) {
    return 'Motyw podstawowy · $name';
  }

  @override
  String themeActive(String name) {
    return 'Teraz · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date wróci motyw „$name”';
  }

  @override
  String themeUntil(String date) {
    return 'Do $date włącznie';
  }

  @override
  String get holidayEnabled => 'Zmieniaj motyw na święta';

  @override
  String get holidayHint => 'Od 7 dni przed świętem do 7 dni po nim';

  @override
  String get holidayCalendar => 'Kalendarz świąt';

  @override
  String get holidayAutomatic => 'Automatycznie';

  @override
  String get holidayInternational => 'Święta międzynarodowe';

  @override
  String holidayDeviceRegion(String name) {
    return 'Region urządzenia · $name';
  }

  @override
  String get holidayLanguageHint => 'Język aplikacji się nie zmieni';

  @override
  String get holidayRegionSearch => 'Kraj lub region';

  @override
  String get holidayRegions => 'Kraje i regiony';

  @override
  String get holidayNow => 'Teraz';

  @override
  String get holidayUpNext => 'Następny motyw';

  @override
  String holidayFrom(String date, String name) {
    return 'Od $date — $name';
  }

  @override
  String get holidayPreview => 'Podgląd';

  @override
  String get holidayPreviewAction => 'Podejrzyj motyw';

  @override
  String get holidayPreviewTitle => 'Podgląd motywów';

  @override
  String get holidayBrowse => 'Wszystkie święta';

  @override
  String get holidayCatalog => 'Motywy świąteczne';

  @override
  String get holidayPreviewHint => 'Podgląd nie zmienia motywu podstawowego';

  @override
  String get holidaySearch => 'Nazwa święta';

  @override
  String get holidayEndPreview => 'Zakończ podgląd';

  @override
  String get holidayDisable => 'Wyłącz motywy świąteczne';

  @override
  String get holidayEmpty => 'Nie ma jeszcze motywów świątecznych';

  @override
  String get holidayEmptyHint =>
      'Gdy pojawią się pierwsze motywy, tutaj włączysz automatyczną zmianę.';

  @override
  String get holidayBackToStandard => 'Wróć do motywów podstawowych';

  @override
  String get holidayNoResults => 'Brak wyników';

  @override
  String get holidayNoUpcoming => 'Brak zaplanowanych zmian';

  @override
  String get holidayLocalHint => 'Motywy i kalendarz zapisano tutaj';

  @override
  String get holidaySharedHint =>
      'Motywy i kalendarz świąt synchronizują się między zgodnymi urządzeniami';

  @override
  String get holidayNewYear => 'Nowy Rok';

  @override
  String get holidayChristmas => 'Boże Narodzenie';

  @override
  String get holidayEaster => 'Wielkanoc';

  @override
  String get holidayValentinesDay => 'Walentynki';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Święto Pracy';

  @override
  String get holidayPolandConstitution => 'Święto Konstytucji 3 Maja';

  @override
  String get holidayVyshyvanka => 'Dzień Wyszywanki';

  @override
  String get holidayUkraineConstitution => 'Dzień Konstytucji Ukrainy';

  @override
  String get holidayUkraineIndependence => 'Dzień Niepodległości Ukrainy';

  @override
  String get holidaySaintNicholas => 'Dzień Świętego Mikołaja';

  @override
  String get holidaySpringFestival => 'Święto Wiosny';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Święto Przerwania Postu';

  @override
  String get holidayEidAlAdha => 'Święto Ofiarowania';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Święto Dziękczynienia';

  @override
  String get holidayCanadaDay => 'Dzień Kanady';

  @override
  String get holidayUsIndependence => 'Dzień Niepodległości USA';

  @override
  String get holidayQuebecNationalDay => 'Święto Narodowe Quebecu';

  @override
  String get holidayBastilleDay => 'Święto Narodowe Francji';

  @override
  String get holidayKingsDay => 'Dzień Króla';

  @override
  String get holidayBelgiumNationalDay => 'Święto Narodowe Belgii';

  @override
  String get holidayGermanUnity => 'Dzień Jedności Niemiec';

  @override
  String get holidayPolandIndependence => 'Narodowe Święto Niepodległości';

  @override
  String get holidayItalyRepublic => 'Święto Republiki Włoskiej';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Święto Trzech Króli';

  @override
  String get holidaySpainNationalDay => 'Święto Narodowe Hiszpanii';

  @override
  String get holidayPortugalFreedom => 'Dzień Wolności';

  @override
  String get holidayPortugalDay => 'Dzień Portugalii';

  @override
  String get holidayBrazilCarnival => 'Karnawał w Brazylii';

  @override
  String get holidayBrazilIndependence => 'Dzień Niepodległości Brazylii';

  @override
  String get holidayMexicoIndependence => 'Dzień Niepodległości Meksyku';

  @override
  String get holidayDayOfTheDead => 'Święto Zmarłych';

  @override
  String get holidayLanternFestival => 'Święto Latarni';

  @override
  String get holidayDragonBoat => 'Święto Smoczych Łodzi';

  @override
  String get holidayMidAutumn => 'Święto Środka Jesieni';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Dzień Zieleni';

  @override
  String get holidayChildrensDay => 'Dzień Dziecka';

  @override
  String get holidayMarineDay => 'Dzień Morza';

  @override
  String get holidayMountainDay => 'Dzień Gór';

  @override
  String get holidayHangulDay => 'Dzień Hangulu';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Dzień Niepodległości Wietnamu';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Dzień Republiki Indii';

  @override
  String get holidayIndiaIndependence => 'Dzień Niepodległości Indii';

  @override
  String get holidayDurgaPuja => 'Durga Pudźa';

  @override
  String get holidayBengaliNewYear => 'Bengalski Nowy Rok';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Wesak';

  @override
  String get holidayIndonesiaIndependence => 'Dzień Niepodległości Indonezji';

  @override
  String get holidayBangladeshIndependence =>
      'Dzień Niepodległości Bangladeszu';

  @override
  String get holidayUaeUnion => 'Dzień Unii ZEA';

  @override
  String get holidayShamElNessim => 'Szam el-Nesim';

  @override
  String get holidayTurkeyChildren => 'Dzień Suwerenności Narodowej i Dziecka';

  @override
  String get holidayTurkeyRepublic => 'Dzień Republiki Turcji';

  @override
  String get holidaySaintDavid => 'Dzień Świętego Dawida';

  @override
  String get holidaySaintGeorge => 'Dzień Świętego Jerzego';

  @override
  String get holidayWomensDay => 'Międzynarodowy Dzień Kobiet';

  @override
  String get holidaySaintPatrick => 'Dzień Świętego Patryka';

  @override
  String get holidayAprilFools => 'Prima aprilis';

  @override
  String get holidayInternationalCatDay => 'Międzynarodowy Dzień Kota';

  @override
  String get holidayInternationalDogDay => 'Międzynarodowy Dzień Psa';

  @override
  String get holidayWorldTourismDay => 'Światowy Dzień Turystyki';

  @override
  String get holidayInternationalCoffeeDay => 'Międzynarodowy Dzień Kawy';

  @override
  String get holidayInternationalMusicDay => 'Międzynarodowy Dzień Muzyki';

  @override
  String get holidayWorldSmileDay => 'Światowy Dzień Uśmiechu';

  @override
  String get holidayWorldAnimalDay => 'Światowy Dzień Zwierząt';

  @override
  String get holidayWorldKindnessDay => 'Światowy Dzień Życzliwości';

  @override
  String get holidayInternationalMensDay => 'Międzynarodowy Dzień Mężczyzn';

  @override
  String get holidayInternationalHappinessDay =>
      'Międzynarodowy Dzień Szczęścia';

  @override
  String get holidayWorldHealthDay => 'Światowy Dzień Zdrowia';

  @override
  String get holidayEarthDay => 'Dzień Ziemi';

  @override
  String get holidayWorldBookDay => 'Światowy Dzień Książki';

  @override
  String get holidayMothersDay => 'Dzień Matki';

  @override
  String get holidayInternationalFamilyDay => 'Międzynarodowy Dzień Rodzin';

  @override
  String get holidayWorldOceansDay => 'Światowy Dzień Oceanów';

  @override
  String get holidayFathersDay => 'Dzień Ojca';

  @override
  String get holidayInternationalYogaDay => 'Międzynarodowy Dzień Jogi';

  @override
  String get holidayInternationalFriendshipDay =>
      'Międzynarodowy Dzień Przyjaźni';

  @override
  String get holidayInternationalPeaceDay => 'Międzynarodowy Dzień Pokoju';

  @override
  String get holidayWorldMentalHealthDay =>
      'Światowy Dzień Zdrowia Psychicznego';

  @override
  String get holidayWorldChildrensDay => 'Światowy Dzień Dziecka';

  @override
  String get holidayWorldMeditationDay => 'Światowy Dzień Medytacji';

  @override
  String get holidayUkraineUnity => 'Dzień Jedności Ukrainy';

  @override
  String get holidayUkraineTrinity => 'Zielone Świątki';

  @override
  String get holidayIvanKupala => 'Noc Kupały';

  @override
  String get holidayUkraineStatehood => 'Dzień Państwowości Ukraińskiej';

  @override
  String get holidayUkraineFlag => 'Dzień Flagi Państwowej Ukrainy';

  @override
  String get holidayUkraineDefenders => 'Dzień Obrońców i Obrończyń Ukrainy';

  @override
  String get holidayUkraineArmedForces => 'Dzień Sił Zbrojnych Ukrainy';

  @override
  String get holidayBirthday => 'Urodziny';

  @override
  String get holidayBirthdaySet => 'Ustaw datę';

  @override
  String get holidayBirthdayHint =>
      'Zapisujemy tylko dzień i miesiąc. Motyw pojawi się na tym urządzeniu tylko w dniu Twoich urodzin.';

  @override
  String get holidayBirthdayRemove => 'Usuń datę';

  @override
  String get language => 'Język';

  @override
  String get systemLanguage => 'Język systemu';

  @override
  String get languageSyncHint =>
      'Język synchronizuje się w ramach konta. Po wybraniu opcji „Język systemu” każde urządzenie używa własnego języka.';

  @override
  String get searchLanguage => 'Znajdź język';

  @override
  String get noResults => 'Nie znaleziono języków';

  @override
  String get preferences => 'Preferencje';

  @override
  String get localOnly => 'Tylko na tym urządzeniu';

  @override
  String get monthEmpty => 'Brak wpisów w tym miesiącu';

  @override
  String get weekEmpty => 'Dodaj pierwszy wpis, aby zobaczyć statystyki.';

  @override
  String get entries => 'Wpisy';

  @override
  String get lastWeek => 'Ostatnie 7 dni';

  @override
  String get averageMood => 'Średni nastrój';

  @override
  String get mood => 'Nastrój';

  @override
  String get notes => 'Notatki';

  @override
  String get noEntry => 'Brak wpisu z tego dnia';

  @override
  String get editDay => 'Otwórz w zakładce „Dzień”';

  @override
  String get statsAllTime => 'Cały czas';

  @override
  String get statsCustomDates => 'Własne daty';

  @override
  String get statsEmptyRange => 'Brak danych dla tych dat';

  @override
  String get statsCompare => 'Porównaj z poprzednim okresem';

  @override
  String get statsReset => 'Resetuj';

  @override
  String get statsAreas => 'Obszary';

  @override
  String get statsMyAi => 'Moja AI';

  @override
  String get statsCards => 'Dostosuj wskaźniki';

  @override
  String get statsByArea => 'Wskaźniki wg obszaru';

  @override
  String get statsCompletedDaily => 'Wykonane dziennie';

  @override
  String get statsRemaining => 'Pozostało';

  @override
  String get statsMultiHint =>
      'Dotknij nazwy jednego obszaru lub zaznacz kilka.';

  @override
  String get statsSeparate => 'Czas skupienia i czas minutnika liczymy osobno.';

  @override
  String get statsLow => 'Minimum';

  @override
  String get statsHigh => 'Maksimum';

  @override
  String get statsDaily => 'Według dni';

  @override
  String get statsSavedTimers => 'Czas zapisanych minutników';

  @override
  String get statsTimerHint =>
      'Po ukończeniu zadania liczniki czasu zostają wstrzymane, a zmierzony czas zachowany.';

  @override
  String get statsShortGoals => 'Cele';

  @override
  String get statsShortFocus => 'Skupienie';

  @override
  String get statsShortMeetings => 'Spotkania';

  @override
  String get statsAiIntro =>
      'Wybierz okres, obszary i wskaźniki. Sprawdź podgląd raportu, a potem skopiuj raport wraz z poleceniem i wklej go na czacie z AI.';

  @override
  String get statsAiPrompt =>
      'To raport z mojego dziennika Denoti. Odpowiedz po polsku, korzystając wyłącznie z przedstawionych danych. Jeśli do raportu dołączone jest pytanie, najpierw na nie odpowiedz. Wskaż prawidłowości, w miarę możliwości porównaj okresy i zaproponuj dwa konkretne kroki na przyszłość. Zaznacz, gdzie brakuje danych, i nie traktuj brakujących wartości jako zer.';

  @override
  String get statsAiNoteCount => 'Liczba notatek';

  @override
  String get statsAiDaysWithData => 'Tylko dni z danymi';

  @override
  String get statsAiWeeklyGoals => 'Cele tygodniowe';

  @override
  String get statsAiSummary => 'Podsumowanie';

  @override
  String get statsAiMetrics => 'Dodaj do raportu';

  @override
  String get statsAiQuestion => 'Pytanie do AI';

  @override
  String get statsAiTemplates => 'Szablony pytań';

  @override
  String get statsAiPatterns => 'Znajdź prawidłowości';

  @override
  String get statsAiCompare => 'Porównaj okresy';

  @override
  String get statsAiPlan => 'Zaproponuj plan';

  @override
  String get statsAiNoQuestion => 'Bez pytania';

  @override
  String get statsAiExcluded => 'Raport nie zawiera';

  @override
  String get statsAiPrivate =>
      'Treści wpisów i notatek, załączników, nazw zadań i własnych obszarów, prywatnych rejestrów, danych z Apple Health, czasu przed ekranem ani wydarzeń z kalendarza. Z obszaru „Relacje” uwzględniane są tylko oceny wyrażone serduszkami.';

  @override
  String get statsAiOpen => 'Podgląd raportu';

  @override
  String get statsAiPreview => 'Podgląd';

  @override
  String get statsAiMissing => '—  Brak wartości w tym dniu';

  @override
  String get statsAiSelect => 'Wybierz co najmniej jeden wskaźnik';

  @override
  String get statsAiNoData => 'Brak danych do raportu';

  @override
  String get statsAiCopied => 'Skopiowano raport';

  @override
  String get statsAiFailed =>
      'Nie udało się udostępnić raportu. Spróbuj inaczej.';

  @override
  String get statsOverview => 'Przegląd';

  @override
  String get calendarAll => 'Wszystkie sfery';

  @override
  String get calendarDots => 'Kropki';

  @override
  String get calendarScores => 'Oceny';

  @override
  String get calendarFaces => 'Buźki';

  @override
  String get calendarFilter => 'Sfera';

  @override
  String get calendarFilterHint => 'Co pokazać pod datami?';

  @override
  String get calendarMood => 'Nastrój dnia';

  @override
  String get calendarUnrated => 'Bez oceny';

  @override
  String get calendarAreaEmpty => 'Tego dnia nie ma wpisu w tej sferze';

  @override
  String get calendarDotsHint => 'Kropka oznacza dzień z wpisem.';

  @override
  String get calendarHeartHint => 'Serce pokazuje ocenę za dany dzień.';

  @override
  String get calendarAreaScore => 'Ocena sfery';

  @override
  String get calendarDayDetails => 'Wpis z danego dnia';

  @override
  String get previousMonth => 'Poprzedni miesiąc';

  @override
  String get nextMonth => 'Następny miesiąc';

  @override
  String get dataInfo => 'Twój dziennik';

  @override
  String get recentEntries => 'Ostatnie wpisy';

  @override
  String get back => 'Wstecz';

  @override
  String get noMood => 'Nie wybrano nastroju';

  @override
  String get editLanguage => 'Zmień język';

  @override
  String get migrationWarning =>
      'Nie udało się zaimportować części starszych wpisów. Oryginały nadal są na tym urządzeniu.';

  @override
  String get done => 'Gotowe';

  @override
  String get areas => 'Sfery życia';

  @override
  String get manageAreas => 'Zarządzaj sferami';

  @override
  String get manage => 'Zarządzaj';

  @override
  String get addArea => 'Dodaj sferę';

  @override
  String get editArea => 'Edytuj sferę';

  @override
  String get areaName => 'Nazwa';

  @override
  String get areaExample => 'Na przykład czytanie';

  @override
  String get areaScale => 'Skala ocen';

  @override
  String get faces => 'Buźki';

  @override
  String get points => 'Punkty 1–5';

  @override
  String get hearts => 'Serca';

  @override
  String get heartLow => 'Trudno';

  @override
  String get heartHigh => 'Razem';

  @override
  String get scaleHint =>
      'Ta skala będzie stosowana do nowych ocen. Wcześniejsze oceny zachowają pierwotną skalę.';

  @override
  String get metricName => 'Dodatkowe pole liczbowe';

  @override
  String get metricExample => 'Na przykład liczba stron';

  @override
  String get unit => 'Jednostka';

  @override
  String get showInJournal => 'Pokaż w dzienniku';

  @override
  String get saveArea => 'Zapisz sferę';

  @override
  String get emptyName => 'Wpisz nazwę';

  @override
  String get duplicateName => 'Ta nazwa jest już zajęta';

  @override
  String get hidden => 'Ukryta';

  @override
  String get moveUp => 'Przenieś wyżej';

  @override
  String get moveDown => 'Przenieś niżej';

  @override
  String get work => 'Praca';

  @override
  String get sport => 'Sport';

  @override
  String get love => 'Relacje';

  @override
  String get sleep => 'Sen';

  @override
  String get duration => 'Czas trwania';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'godz.';

  @override
  String get walk => 'Spacer';

  @override
  String get draft => 'Szkic';

  @override
  String get savedState => 'Zapisano';

  @override
  String get dayEdit => 'Edytuj';

  @override
  String get dayDiscard => 'Odrzuć zmiany';

  @override
  String get dayDiscardTitle => 'Odrzucić szkic?';

  @override
  String get dayDiscardHint =>
      'Niezapisane zmiany z tego dnia zostaną utracone. Zapisany wpis pozostanie bez zmian.';

  @override
  String get dayDelete => 'Usuń wpis';

  @override
  String dayDeleteTitle(String date) {
    return 'Usunąć wpis z dnia $date?';
  }

  @override
  String get dayDeleteHint =>
      'Nastrój, treść wpisu, oceny i komentarze do sfer życia oraz szkic z tego dnia zostaną usunięte. Powiązane notatki i historia pomiarów pozostaną bez zmian. Tej czynności nie można cofnąć.';

  @override
  String get dayDeleted => 'Wpis usunięty';

  @override
  String get dayDraftError => 'Nie udało się zapisać szkicu na urządzeniu.';

  @override
  String get dayInvalidFields => 'Sprawdź wartości w polach sfer życia';

  @override
  String get dayDeleteError => 'Nie udało się usunąć wpisu. Spróbuj ponownie.';

  @override
  String get dayActions => 'Opcje wpisu';

  @override
  String get dayReadOnly => 'Tylko do odczytu';

  @override
  String get dayOlderDrafts => 'Wcześniejsze szkice';

  @override
  String get dayReadOnlyHint =>
      'Możesz edytować tylko wpisy z dzisiaj i pięciu poprzednich dni.';

  @override
  String get dayGoalAdd => 'Dodaj cel';

  @override
  String get dayGoalHint => 'Na przykład spacer trzy razy w tygodniu.';

  @override
  String get dayGoalWalk => 'Więcej spacerów';

  @override
  String get dayGoalWork => 'Notatka o pracy';

  @override
  String get dayGoalFrequency => 'Dni w tygodniu';

  @override
  String get dayGoalMinutes => 'Minimalny czas spaceru';

  @override
  String get dayGoalSave => 'Zapisz cel';

  @override
  String get dayGoalEdit => 'Edytuj cel';

  @override
  String get dayGoalRemove => 'Usuń cel';

  @override
  String get dayGoalRule => 'Liczą się tylko zapisane wpisy z tego tygodnia.';

  @override
  String get dayGoalError =>
      'Nie udało się zaktualizować celu. Spróbuj ponownie.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count z $target';
  }

  @override
  String get dayGoalWeek => 'Cel na tydzień';

  @override
  String get areaNote => 'Notatka';

  @override
  String get invalidNumber => 'Wpisz liczbę całkowitą';

  @override
  String get manageHint =>
      'Stuknij sferę, aby ją edytować. Przeciągnij uchwyt, aby zmienić kolejność.';

  @override
  String get removeArea => 'Usuń sferę';

  @override
  String get removeAreaHint =>
      'Dotychczasowe wpisy zostaną zachowane. Możesz przywrócić tę sferę za pomocą opcji „Dodaj sferę”.';

  @override
  String get removeCycleHint =>
      'Przypomnienia o cyklu również zostaną wyłączone.';

  @override
  String get removeLoveHint => 'Licznik z emoji zostanie wyłączony.';

  @override
  String get dragArea => 'Przeciągnij, aby zmienić kolejność';

  @override
  String get areaTemplates => 'Gotowe sfery';

  @override
  String get restoreArea => 'Przywróć sferę';

  @override
  String get customArea => 'Własna sfera';

  @override
  String get removedAreas => 'Usunięte sfery';

  @override
  String get activeArea => 'Już dodano';

  @override
  String get enableArea => 'Dodaj do dziennika';

  @override
  String get privateTrackers => 'Trackery';

  @override
  String get privacyHint =>
      'Gdy synchronizacja jest włączona, zweryfikowane urządzenia wymieniają ustawienia i dzienne wartości licznika. Dane cyklu pozostają na tym urządzeniu.';

  @override
  String get emojiCounter => 'Licznik';

  @override
  String get counterHint =>
      'Licznik pojawi się w sferze „Relacje”. Wybierz symbol, którego znaczenie znasz tylko ty.';

  @override
  String get counterStats => 'Historia licznika';

  @override
  String get counterUp => 'Dodaj jeden';

  @override
  String get counterDown => 'Odejmij jeden';

  @override
  String get activeDays => 'Aktywne dni';

  @override
  String get totalCount => 'Łącznie';

  @override
  String get week => 'Tydzień';

  @override
  String get month => 'Miesiąc';

  @override
  String get year => 'Rok';

  @override
  String get withEvents => 'Dni z wydarzeniami';

  @override
  String get withoutEvents => 'Inne dni z wpisami';

  @override
  String get noEvents => 'Brak zapisanych wydarzeń w tym okresie';

  @override
  String get cycle => 'Cykl';

  @override
  String get cycleDay => 'Dzień cyklu';

  @override
  String get periodDay => 'Dzień miesiączki';

  @override
  String get estimatedStart => 'Przewidywany początek';

  @override
  String get estimateHint =>
      'Daty są orientacyjne. Nie stosuj tych prognoz jako metody antykoncepcji.';

  @override
  String get periodStart => 'Początek miesiączki';

  @override
  String get periodEnd => 'Koniec miesiączki';

  @override
  String get periodHistory => 'Kalendarz miesiączek';

  @override
  String get periodOverlap =>
      'Sprawdź daty. Miesiączki nie mogą się nakładać ani zaczynać w przyszłości.';

  @override
  String get flow => 'Obfitość krwawienia';

  @override
  String get lightFlow => 'Skąpe';

  @override
  String get mediumFlow => 'Umiarkowane';

  @override
  String get heavyFlow => 'Obfite';

  @override
  String get feeling => 'Samopoczucie';

  @override
  String get symptoms => 'Objawy';

  @override
  String get pain => 'Ból';

  @override
  String get tired => 'Zmęczenie';

  @override
  String get bloating => 'Wzdęcia';

  @override
  String get confirm => 'Potwierdź';

  @override
  String get cancel => 'Anuluj';

  @override
  String get cycleDayHint =>
      'Szczegóły zapisują się automatycznie razem z wpisem z danego dnia.';

  @override
  String get addPeriod => 'Dodaj miesiączkę';

  @override
  String get editPeriod => 'Zmień daty';

  @override
  String get startDate => 'Data rozpoczęcia';

  @override
  String get endDate => 'Ostatni dzień';

  @override
  String get ongoing => 'W toku';

  @override
  String get removePeriod => 'Usuń daty';

  @override
  String get removePeriodHint =>
      'Usunięte zostaną tylko daty. Codzienne zapiski pozostaną bez zmian.';

  @override
  String get noPeriods =>
      'Dodaj daty ostatniej miesiączki, aby zacząć śledzić cykl.';

  @override
  String get cycleLength => 'Długość cyklu';

  @override
  String get periodLength => 'Długość miesiączki';

  @override
  String get daysUnit => 'dni';

  @override
  String get optional => 'Opcjonalnie';

  @override
  String get cycleHint =>
      'Jeśli wiesz, ile dni zwykle trwają cykl i miesiączka, wpisz te wartości. Po trzech pełnych cyklach prognoza będzie oparta na ostatnich wpisach.';

  @override
  String get reminder => 'Prywatne przypomnienie';

  @override
  String get reminderHint =>
      'W przewidywanym dniu rozpoczęcia, bez prywatnych informacji.';

  @override
  String get reminderBody => 'Znajdź chwilę dla siebie.';

  @override
  String get reminderError =>
      'Nie udało się ustawić przypomnienia. Sprawdź uprawnienia do wysyłania powiadomień.';

  @override
  String get reminderTime => 'Godzina przypomnienia';

  @override
  String get lengthError =>
      'Podaj pełne dni. Miesiączka nie może trwać dłużej niż cykl.';

  @override
  String get cycleDetails => 'Codzienne wpisy';

  @override
  String get areaIconTitle => 'Ikona sfery';

  @override
  String get areaQuestionLabel => 'Pytanie do notatki';

  @override
  String get areaQuestionHint => 'Co zapadło ci w pamięć?';

  @override
  String get areaWorkPrompt => 'Co ci się dziś udało?';

  @override
  String get areaSportPrompt => 'Jak minął trening?';

  @override
  String get areaLovePrompt => 'Co nas dziś do siebie zbliżyło?';

  @override
  String get areaSleepPrompt => 'Jak ci się spało?';

  @override
  String get areaPreviewTitle => 'Podgląd karty w dzienniku';

  @override
  String get areaCreate => 'Utwórz sferę';

  @override
  String get areaCreated => 'Dodano sferę';

  @override
  String get areaFieldsTitle => 'Pola na każdy dzień';

  @override
  String get areaAddField => 'Dodaj pole';

  @override
  String get areaEditField => 'Edytuj pole';

  @override
  String get areaRemoveField => 'Usuń pole';

  @override
  String get areaRemoveFieldHint =>
      'To pole nie pojawi się już w nowych wpisach. Dotychczasowe odpowiedzi pozostaną zapisane.';

  @override
  String get areaFieldName => 'Nazwa pola';

  @override
  String get areaFieldDuplicate => 'Pole o tej nazwie już istnieje';

  @override
  String get areaFieldKind => 'Rodzaj odpowiedzi';

  @override
  String get areaFieldNumber => 'Liczba';

  @override
  String get areaFieldText => 'Tekst';

  @override
  String get areaFieldYesNo => 'Tak lub nie';

  @override
  String get areaYes => 'Tak';

  @override
  String get areaNo => 'Nie';

  @override
  String get areaFocus => 'Czas skupienia';

  @override
  String get areaMeetings => 'Liczba spotkań';

  @override
  String get areaDistance => 'Dystans';

  @override
  String get areaTogether => 'Wspólny czas';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Rozwiń notatkę';

  @override
  String get areaApplyNote => 'Wróć do wpisu z tego dnia';

  @override
  String get areaDecimalHint =>
      'Wpisz liczbę od 0 do 999 999 z maksymalnie trzema miejscami po przecinku.';

  @override
  String get areaNoteLimit => 'Do 2000 znaków';

  @override
  String get areaPreviousField => 'Pole z poprzedniego wpisu';

  @override
  String get areaAnswerHint => 'Twoja odpowiedź';

  @override
  String get areaFieldSample => 'Podgląd w dzienniku';

  @override
  String get areaFieldOptional => 'Wszystkie pola są opcjonalne.';

  @override
  String get areaFieldAdded => 'Dodano pole';

  @override
  String get areaGood => 'Dobrze';

  @override
  String get cycleNoEstimate =>
      'Aby uzyskać prognozę, podaj datę początku miesiączki i typową długość cyklu albo wpisz cztery daty rozpoczęcia miesiączki.';

  @override
  String get cycleMissed =>
      'Przewidywana data już minęła. Uzupełnij brakujące daty, aby zaktualizować prognozę.';

  @override
  String get cycleOpen =>
      'Gdy miesiączka się skończy, zaznacz jej ostatni dzień.';

  @override
  String get privateOnly =>
      'Dane są zapisywane osobno, poza dziennikiem. Pozostałe wpisy z tego dnia się nie zmienią.';

  @override
  String get editCheckIn => 'Edytuj wpisy z tego dnia';

  @override
  String get privateDraft => 'Uwzględniono niezapisane zmiany z tego dnia.';

  @override
  String get privateNoData => 'Brak wpisów z tego dnia';

  @override
  String get editCounter => 'Zmień liczbę wydarzeń';

  @override
  String get privateCounterHint =>
      'Wybierz datę, aby dodać wydarzenia lub zmienić ich liczbę. Ustaw zero, aby usunąć oznaczenie.';

  @override
  String get privateRestore =>
      'Włącz ponownie rejestr, aby zobaczyć historię. Przypomnienia trzeba włączyć osobno.';

  @override
  String get privateCounterHidden =>
      'Aby zobaczyć licznik w widoku „Mój dzień”, włącz wyświetlanie sfery „Relacje”.';

  @override
  String get voiceTitle => 'Notatka głosowa';

  @override
  String get voiceStart => 'Rozpocznij nagrywanie';

  @override
  String get voiceRecording => 'Nagrywanie';

  @override
  String get voicePaused => 'Nagrywanie wstrzymane';

  @override
  String get voiceResume => 'Wznów nagrywanie';

  @override
  String get voicePause => 'Wstrzymaj nagrywanie';

  @override
  String get voiceFinish => 'Zakończ nagrywanie';

  @override
  String get voicePlay => 'Odsłuchaj nagranie';

  @override
  String get voicePausePlay => 'Wstrzymaj odtwarzanie';

  @override
  String get voiceRedo => 'Nagraj ponownie';

  @override
  String get voiceHint =>
      'Synchronizacja nagrań wymaga osobnej zgody. Do wpisu możesz dodać tekst.';

  @override
  String get voicePermission =>
      'Aby nagrać notatkę głosową, zezwól Denoti na dostęp do mikrofonu w ustawieniach systemu.';

  @override
  String get voiceInterrupted =>
      'Nagrywanie przerwane. Odsłuchaj nagranie przed wznowieniem.';

  @override
  String get voiceTooShort => 'Nagranie jest za krótkie. Spróbuj ponownie.';

  @override
  String get voiceLimit => 'Osiągnięto limit nagrywania wynoszący 10 minut.';

  @override
  String get voiceUnavailable =>
      'Mikrofon jest niedostępny. Sprawdź urządzenie wejściowe.';

  @override
  String get voiceError => 'Dźwięk jest niedostępny. Spróbuj ponownie.';

  @override
  String get voiceDraftSaved =>
      'Nagranie głosowe zapisano w szkicu wpisu z tego dnia';

  @override
  String get mediaNoSpace =>
      'Za mało miejsca. Zwolnij trochę miejsca i spróbuj ponownie.';

  @override
  String get mediaAttach => 'Dołącz do wpisu';

  @override
  String get mediaDiscardTitle => 'Odrzucić zmiany?';

  @override
  String get mediaDiscardHint =>
      'Niezapisane zmiany w tym załączniku zostaną utracone. Twój wpis pozostanie bez zmian.';

  @override
  String get mediaDiscard => 'Odrzuć zmiany';

  @override
  String get inkTitle => 'Notatka odręczna';

  @override
  String get inkPen => 'Pióro';

  @override
  String get inkEraser => 'Gumka';

  @override
  String get inkUndo => 'Cofnij';

  @override
  String get inkRedo => 'Ponów';

  @override
  String get inkClear => 'Wyczyść płótno';

  @override
  String get inkPreview => 'Podgląd';

  @override
  String get inkEdit => 'Edytuj rysunek';

  @override
  String get inkHint =>
      'Pisz rysikiem, palcem lub myszą. Notatka zostanie zapisana jako rysunek.';

  @override
  String get inkError => 'Nie udało się otworzyć rysunku.';

  @override
  String get inkColor => 'Kolor pióra';

  @override
  String get inkSize => 'Grubość linii';

  @override
  String get inkLimit =>
      'Osiągnięto limit linii. Cofnij ostatnią linię lub wyczyść płótno.';

  @override
  String get mediaVoice => 'Głos';

  @override
  String get mediaInk => 'Odręcznie';

  @override
  String get mediaRemove => 'Usuń załącznik';

  @override
  String get mediaRemoveHint => 'Pozostałe notatki zostaną zachowane.';

  @override
  String get mediaOpenError =>
      'Nie udało się otworzyć załącznika. Spróbuj ponownie.';

  @override
  String get mediaMicUsage =>
      'Denoti używa mikrofonu do nagrywania notatek głosowych do wpisów w dzienniku. Synchronizacja nagrań wymaga osobnej zgody.';

  @override
  String get voicePlaying => 'Odtwarzanie';

  @override
  String get journalPromptTitle => 'Przypomnienia o wpisie';

  @override
  String get journalPromptQuestion =>
      'Kiedy przypominać o wpisie do dziennika?';

  @override
  String get journalPromptBody => 'Jak minął dzień? Czas na notatkę.';

  @override
  String get journalMorning => 'Rano';

  @override
  String get journalNoon => 'W porze obiadu';

  @override
  String get journalEvening => 'Wieczorem';

  @override
  String get journalCustomTime => 'Własna godzina';

  @override
  String get journalWeekdays => 'Dni tygodnia';

  @override
  String get journalChooseDay => 'Wybierz co najmniej jeden dzień tygodnia.';

  @override
  String get journalSkipSaved =>
      'Nie przypominaj po zapisaniu dzisiejszego wpisu';

  @override
  String get journalSameTime =>
      'Jeśli godziny się pokrywają, otrzymasz tylko jedno powiadomienie.';

  @override
  String get journalCustomHint =>
      'Możesz połączyć własną godzinę z innymi przypomnieniami.';

  @override
  String get journalChooseTime => 'Wybierz godzinę i minuty.';

  @override
  String get journalPermissionHint =>
      'Aby otrzymywać przypomnienia, zezwól aplikacji Denoti na wysyłanie powiadomień.';

  @override
  String get journalTimeHint => 'Możesz wybrać kilka opcji.';

  @override
  String get journalChooseSlot => 'Wybierz godzinę przypomnienia.';

  @override
  String get journalSavedToday => 'Dzisiejszy wpis jest już zapisany.';

  @override
  String get journalOtherReminders => 'Inne przypomnienia';

  @override
  String get goalsTitle => 'Moje cele';

  @override
  String get goalNew => 'Nowy cel';

  @override
  String get goalCreate => 'Utwórz cel';

  @override
  String get goalName => 'Nazwa celu';

  @override
  String get goalArea => 'Sfera';

  @override
  String get goalRuleTitle => 'Kiedy dzień się liczy';

  @override
  String get goalNoteRule =>
      'Dodaj notatkę w wybranej sferze. Liczy się tylko jeden wpis dziennie.';

  @override
  String get goalWalkRule =>
      'W sferze „Sport” wybierz „Spacer” i podaj czas trwania.';

  @override
  String get goalNoteDays => 'Dni z notatką';

  @override
  String get goalWalkFrom => 'Spacery trwające co najmniej';

  @override
  String get goalPrefs => 'Co lubisz?';

  @override
  String get goalPark => 'Park';

  @override
  String get goalMusic => 'Muzyka';

  @override
  String get goalFriends => 'Znajomi';

  @override
  String get goalPrefsHint => 'Wskazówki zależą od tych preferencji.';

  @override
  String get goalRemindDays => 'Dni przypomnień';

  @override
  String get goalRemindHint => 'Postępy liczą się w każdy dzień tygodnia.';

  @override
  String get goalAlertBody => 'Czas zrobić krok w stronę celu.';

  @override
  String get goalEnd => 'Zakończ cel';

  @override
  String get goalEndHint =>
      'Przestaniesz otrzymywać przypomnienia. Postępy z tego tygodnia i poprzednich tygodni pozostaną w historii.';

  @override
  String get goalEnded => 'Cel zakończony';

  @override
  String get goalAdded => 'Dodano cel';

  @override
  String get goalThisWeek => 'Ten tydzień';

  @override
  String get goalLastWeek => 'Poprzedni tydzień';

  @override
  String get goalEmpty => 'Nie masz jeszcze aktywnych celów';

  @override
  String get goalEmptyHint =>
      'Wybierz sferę i zdecyduj, ile dni w tygodniu chcesz jej poświęcić.';

  @override
  String get goalNoAreas =>
      'Aby utworzyć cel, dodaj lub włącz sferę w ustawieniach.';

  @override
  String get goalIdea => 'Pomysł na nowy cel';

  @override
  String get goalWorkHint => 'Zapisz, co udało Ci się dziś zrobić.';

  @override
  String get goalParkHint => 'Przejdź się znajomą ścieżką w parku.';

  @override
  String get goalMusicHint => 'Włącz ulubioną muzykę na spacerze.';

  @override
  String get goalFriendsHint => 'Zaproś znajomych na spacer.';

  @override
  String get goalCounted => 'Zaliczone wpisy';

  @override
  String get goalNoEntries => 'Nie ma jeszcze zaliczonych wpisów';

  @override
  String get goalReward => 'Twoja nagroda';

  @override
  String get goalRewardItems => 'Motyw „Świt” i dźwięk „Fale”';

  @override
  String get goalRewardHint =>
      'Nagroda za osiągnięcie celu została zapisana. Opcje personalizacji będą dostępne później.';

  @override
  String get goalArchived => 'Poprzednie tygodnie można tylko przeglądać.';

  @override
  String get goalHistoryEmpty => 'Brak celów w poprzednim tygodniu';

  @override
  String get goalInactive => 'Sfera jest ukryta. Przypomnienia są wstrzymane.';

  @override
  String get goalProgressTitle => 'Postępy w realizacji celu';

  @override
  String get goalOpenEntry => 'Otwórz wpis';

  @override
  String get goalCountedToday => 'Dzisiejszy dzień jest już zaliczony';

  @override
  String get calendarFirstTitle => 'Tutaj pojawią się Twoje wpisy';

  @override
  String get calendarFirstHint =>
      'Dodaj pierwszy wpis, by później znaleźć go po dacie.';

  @override
  String get calendarFirstAction => 'Dodaj pierwszy wpis';

  @override
  String get calendarNoMatches =>
      'Brak wpisów w wybranej sferze w tym miesiącu.';

  @override
  String get calendarClearFilter => 'Pokaż wszystkie sfery';

  @override
  String get calendarToday => 'Przejdź do dziś';

  @override
  String get archiveWeek => 'Statystyki tygodnia';

  @override
  String get archiveWeekEmpty => 'Brak wpisów w tym tygodniu.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Ocenione dni · $count z $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Dni z oceną 4 lub 5 · $count z $total';
  }

  @override
  String get statsViewEntries => 'Zobacz wszystkie wpisy';

  @override
  String get statsBestMonth => 'Najlepszy miesiąc';

  @override
  String get statsStreak => 'Najdłuższa seria (dni)';

  @override
  String get statsUnrated => 'Wpisy bez oceny';

  @override
  String get statsRatings => 'Oceny';

  @override
  String get statsPrevious => 'Poprzedni okres';

  @override
  String get statsNext => 'Następny okres';

  @override
  String get statsCurrent => 'Bieżący okres';

  @override
  String get statsPeriod => 'Okres podsumowania';

  @override
  String statsThrough(String date) {
    return 'Do $date włącznie';
  }

  @override
  String get statsYearEmpty => 'Brak wpisów w tym roku';

  @override
  String get statsSample => 'Przykład · Podsumowanie tygodnia';

  @override
  String get statsStart => 'Co poprawia Ci nastrój?';

  @override
  String get statsHint =>
      'Oceń dzień i zapisz swoje zajęcia. Po kilku dniach zobaczysz, kiedy Twój nastrój był lepszy.';

  @override
  String get statsChange =>
      'W porównaniu z tymi samymi dniami poprzedniego tygodnia';

  @override
  String get statsInsight => 'Tydzień w skrócie';

  @override
  String statsPeak(String score) {
    return 'Najlepszy nastrój · $score z 5';
  }

  @override
  String get statsNoRatings => 'Oceń swój nastrój, aby zobaczyć średnią.';

  @override
  String get statsFieldSummary => 'Dodatkowe pola';

  @override
  String get statsAverage => 'Średnia';

  @override
  String get statsWalks => 'Spacery';

  @override
  String get statsWalkTime => 'Czas spacerów';

  @override
  String get statsTimedWalks => 'Spacery z podanym czasem trwania';

  @override
  String get statsScaleNote => 'Porównywane są tylko oceny w tej samej skali.';

  @override
  String get statsNoAreaScore => 'Brak ocen w tej sferze w wybranym okresie.';

  @override
  String get statsRelated => 'Powiązane wpisy';

  @override
  String get statsWalkMood => 'Spacery a nastrój';

  @override
  String get statsWithWalk => 'Zaznaczony spacer';

  @override
  String get statsNoWalkMark => 'Bez zaznaczonego spaceru';

  @override
  String get statsWalkMissing =>
      'Aby porównać wyniki, oceń nastrój zarówno w dni z zaznaczonym spacerem, jak i w pozostałe dni.';

  @override
  String get statsWalkCaution =>
      'Tydzień to za mało, by wyciągać wnioski. Być może nie wszystkie spacery zostały zaznaczone.';

  @override
  String get statsLocalTip => 'Na podstawie Twoich wpisów · Na tym urządzeniu';

  @override
  String statsWalkIdea(String minutes) {
    return 'Może spacer na $minutes min? Po powrocie oceń swój nastrój.';
  }

  @override
  String get statsWalkPlan => 'Zobacz plan spacerów';

  @override
  String get statsCreateWalk => 'Zaplanuj spacer';

  @override
  String get statsEnableSport => 'Włącz sferę „Sport”, aby zaplanować spacer.';

  @override
  String get statsWalkDiff => 'Różnica średnich ocen nastroju';

  @override
  String get statsRatedDays => 'Dni z oceną';

  @override
  String get statsWalkDays => 'Dni z zaznaczonym spacerem';

  @override
  String get statsLowest => 'Najniższa ocena nastroju';

  @override
  String get planWhenAlert => 'Kiedy przypomnieć';

  @override
  String get planAlertPast => 'Godzina przypomnienia już minęła.';

  @override
  String get planAlertMissing =>
      'Z powodu zmiany czasu tego dnia nie ma takiej godziny.';

  @override
  String get planAlertNone => 'Nie ma nadchodzących powiadomień o tym zadaniu.';

  @override
  String get planAlertSkip => 'Zapisać bez powiadomienia?';

  @override
  String get planAlertLater =>
      'Zaplanowane zostaną tylko przyszłe przypomnienia.';

  @override
  String get planAlertFull =>
      'Kolejka powiadomień jest pełna. Otwórz Denoti bliżej terminu zadania, aby odświeżyć harmonogram.';

  @override
  String get planSaved => 'Zapisano zadanie';

  @override
  String get planAlertScheduled => 'Zaplanowano powiadomienie';

  @override
  String get planAlertNotSet => 'Nie zaplanowano powiadomienia';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minut wcześniej';
  }

  @override
  String get planHourBefore => 'Godzinę wcześniej';

  @override
  String get repeatReminderMonth =>
      'Jeśli w miesiącu nie ma wybranego dnia, przypomnienie przypada na ostatni dzień miesiąca. Kolejne terminy się nie zmieniają.';

  @override
  String get repeatAlarmMonth =>
      'Jeśli w miesiącu nie ma wybranego dnia, budzik zadzwoni ostatniego dnia miesiąca. Kolejne terminy się nie zmieniają.';

  @override
  String get repeatTaskCount =>
      'Każde zaplanowane zadanie liczy się raz, nawet jeśli je pominiesz.';

  @override
  String get repeatReminderCount =>
      'Każda godzina przypomnienia liczy się osobno. Wstrzymanie nie wydłuża harmonogramu.';

  @override
  String get repeatAlarmCount =>
      'Każdy zaplanowany alarm liczy się raz. Drzemka nie dodaje powtórzenia.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Powiadomienia dziennie – $times · Liczba dni – $days';
  }

  @override
  String get repeatLastAlert => 'Ostatnie powiadomienie';

  @override
  String get repeatLastAlarm => 'Ostatni alarm';

  @override
  String get soundRemoveFailed =>
      'Nie udało się usunąć dźwięku. Spróbuj ponownie.';

  @override
  String get soundFromArea => 'Dźwięk sfery';

  @override
  String get soundFromGroup => 'Dźwięk grupy';

  @override
  String get soundForReminder => 'Dla tego przypomnienia';

  @override
  String get scheduleStartHint => 'Harmonogram zaczyna się tego dnia.';

  @override
  String get scheduleEndTitle => 'Data zakończenia';

  @override
  String get scheduleEndHint => 'Harmonogram obejmuje również ten dzień.';

  @override
  String get scheduleChooseEnd => 'Wybierz datę';

  @override
  String scheduleTaskAt(String time) {
    return 'Zadanie o $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Wybierz datę rozpoczęcia nie późniejszą niż data zakończenia.';

  @override
  String get notesAllTab => 'Wszystkie';

  @override
  String get notesFolders => 'Foldery';

  @override
  String get notesFolder => 'Folder';

  @override
  String get notesFolderName => 'Nazwa folderu';

  @override
  String get notesUnfiled => 'Bez folderu';

  @override
  String get notesMyFolders => 'Moje foldery';

  @override
  String get notesByDate => 'Według dat';

  @override
  String get notesNewFolder => 'Nowy folder';

  @override
  String get notesEditFolder => 'Edytuj folder';

  @override
  String get notesFolderColor => 'Kolor folderu';

  @override
  String get notesMoveFolder => 'Przenieś folder';

  @override
  String get notesMove => 'Przenieś do folderu';

  @override
  String get notesDeleteFolder => 'Usunąć folder?';

  @override
  String get notesDeleteFolderHint =>
      'Notatki trafią do „Bez folderu”. Podfoldery zostaną przeniesione o poziom wyżej.';

  @override
  String get notesSorting => 'Sortowanie';

  @override
  String get notesSortName => 'Według nazwy';

  @override
  String get notesSortChanged => 'Ostatnia zmiana';

  @override
  String get notesSortNew => 'Najnowsze najpierw';

  @override
  String get notesSortOld => 'Najstarsze najpierw';

  @override
  String get notesSortManual => 'Własna kolejność';

  @override
  String get notesFolderSearch => 'Szukaj folderów';

  @override
  String get notesEmptyFolder => 'Pusty folder';

  @override
  String get notesSubfolders => 'Podfoldery';

  @override
  String get notesLinkDay => 'Połącz z dniem';

  @override
  String get notesCreate => 'Utwórz notatkę';

  @override
  String get notesEmptyTitle => 'Zapisz pierwszą myśl';

  @override
  String get notesEmptyBody => 'Zacznij od kilku słów.';

  @override
  String get notesSearch => 'Szukaj w notatkach';

  @override
  String get notesPinned => 'Przypięte';

  @override
  String get notesRecent => 'Ostatnie';

  @override
  String get notesResults => 'Wyniki wyszukiwania';

  @override
  String get notesNoResults => 'Nie znaleziono notatek';

  @override
  String get notesClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get notesTitle => 'Tytuł';

  @override
  String get notesBody => 'Zapisz swoją myśl…';

  @override
  String get notesSaving => 'Zapisywanie…';

  @override
  String get notesSaveError =>
      'Nie udało się zapisać notatki. Tekst nadal jest w edytorze.';

  @override
  String get notesPin => 'Przypnij notatkę';

  @override
  String get notesUnpin => 'Odepnij notatkę';

  @override
  String get notesDelete => 'Usuń notatkę';

  @override
  String get notesDeleteTitle => 'Usunąć tę notatkę?';

  @override
  String get notesDeleteBody =>
      'Notatka i jej powiązania zostaną usunięte. Dziennik i zadania pozostaną bez zmian.';

  @override
  String get notesActionError =>
      'Nie udało się zaktualizować notatek. Spróbuj ponownie.';

  @override
  String get notesEmptyError => 'Dodaj tytuł lub tekst, aby zapisać notatkę.';

  @override
  String get notesEdit => 'Edytuj notatkę';

  @override
  String get noteLink => 'Powiąż';

  @override
  String get noteLinkTitle => 'Powiąż notatkę';

  @override
  String get noteLinkHint => 'Możesz dodać kilka powiązań.';

  @override
  String get noteUnlink => 'Usuń powiązanie';

  @override
  String get noteLinkTask => 'Wybierz zadanie';

  @override
  String get noteLinkArea => 'Wybierz sferę';

  @override
  String get noteLinkDay => 'Wybierz dzień';

  @override
  String get noteLinkSeries => 'Cała seria';

  @override
  String get noteLinkOnce => 'Tylko to wystąpienie';

  @override
  String get noteLinkDayHint =>
      'Powiązanie z dniem nie wpłynie na jego ocenę ani statystyki.';

  @override
  String get noteLinkNoResults => 'Brak wyników';

  @override
  String get notesForDay => 'Notatki z tego dnia';

  @override
  String get notesAll => 'Wszystkie notatki';

  @override
  String get notesLinkExisting => 'Powiąż istniejącą notatkę';

  @override
  String get notesNoneForDay => 'Nie ma jeszcze notatek na ten dzień';

  @override
  String get notesLinkEmpty => 'Nie ma innych notatek do powiązania';

  @override
  String get notesUnlinkDayHint =>
      'Notatka pozostanie na liście. Pozostałe powiązania zostaną zachowane.';

  @override
  String get notesForDayFilter => 'Ten dzień';

  @override
  String get notesForArea => 'Notatki ze sfery';

  @override
  String get notesAllInArea => 'Wszystkie w sferze';

  @override
  String notesOnDate(String date) {
    return 'Z $date';
  }

  @override
  String get notesNoneForArea => 'W tej sferze nie ma jeszcze notatek';

  @override
  String get notesNoneForAreaDay =>
      'W tej sferze nie ma notatek z wybranego dnia';

  @override
  String get notesUnlinkAreaHint =>
      'Notatka i pozostałe powiązania zostaną zachowane.';

  @override
  String get notesInactiveArea =>
      'Ta sfera jest ukryta lub usunięta. Przywróć ją w sekcji „Mój dzień”, aby powiązać z nią notatki.';

  @override
  String get notesCreateHere => 'Utwórz tutaj';

  @override
  String get notesNoActiveAreas =>
      'Dodaj sferę w sekcji „Dzień”, aby powiązać z nią notatki.';

  @override
  String get notesLinkAreaDay =>
      'Notatka zostanie powiązana zarówno ze sferą, jak i z wybranym dniem.';

  @override
  String get notesForTask => 'Notatki do zadania';

  @override
  String get notesThisOccurrence => 'To wystąpienie';

  @override
  String get notesNoneForTask => 'To zadanie nie ma jeszcze notatek';

  @override
  String get notesNoneForOccurrence =>
      'Nie ma jeszcze notatek do tego wystąpienia';

  @override
  String get notesNoneForSeries => 'Nie ma jeszcze notatek dla całej serii';

  @override
  String get notesUnlinkTaskHint =>
      'Notatka i pozostałe powiązania zostaną zachowane.';

  @override
  String get notesUnlinkSeriesHint =>
      'Notatka nie będzie już wspólna dla całej serii. Powiązania z poszczególnymi wystąpieniami zostaną zachowane.';

  @override
  String get notesAttachSeriesHint =>
      'Notatka będzie dostępna dla każdego wystąpienia tego zadania.';

  @override
  String get notesAttachOccurrenceHint =>
      'Notatka zostanie powiązana tylko z tym wystąpieniem.';

  @override
  String get notesTaskUnavailable => 'To wystąpienie nie jest już dostępne.';

  @override
  String get notesTaskCalendarHint =>
      'Wybierz dzień, na który zaplanowano zadanie.';

  @override
  String get notesTextMode => 'Tekst';

  @override
  String get notesReadMode => 'Czytaj';

  @override
  String get notesFormatting => 'Formatowanie';

  @override
  String get notesPlain => 'Bez formatowania';

  @override
  String get notesHeading => 'Nagłówek';

  @override
  String get notesBold => 'Pogrubienie';

  @override
  String get notesItalic => 'Kursywa';

  @override
  String get notesBullets => 'Lista punktowana';

  @override
  String get notesNumbered => 'Lista numerowana';

  @override
  String get notesChecklist => 'Lista kontrolna';

  @override
  String get notesQuote => 'Cytat';

  @override
  String get notesCode => 'Kod';

  @override
  String get notesStrike => 'Przekreślenie';

  @override
  String get notesLargerText => 'Powiększ tekst';

  @override
  String get notesNormalText => 'Zwykły rozmiar tekstu';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done z $total';
  }

  @override
  String get notesUndo => 'Cofnij';

  @override
  String get notesRedo => 'Ponów';

  @override
  String get notesImportFile => 'Importuj .md';

  @override
  String get notesExportFile => 'Zapisz jako .md';

  @override
  String get notesFilePreview => 'Tylko do odczytu';

  @override
  String get notesFileCopyHint =>
      'Denoti doda kopię. Oryginalny plik pozostanie bez zmian.';

  @override
  String get notesFileAdd => 'Dodaj do notatek';

  @override
  String get notesFileInvalid =>
      'Wybierz plik tekstowy .md lub .markdown w kodowaniu UTF-8.';

  @override
  String get notesFileTooLarge => 'Wybierz plik o rozmiarze do 2 MB.';

  @override
  String get notesFileEmpty => 'Plik nie zawiera tekstu.';

  @override
  String get notesFileReadError => 'Nie udało się odczytać pliku.';

  @override
  String get notesFileChooseAnother => 'Wybierz inny plik';

  @override
  String get notesFileWriteError =>
      'Nie udało się zapisać pliku. Wybierz inną lokalizację lub spróbuj ponownie.';

  @override
  String get notesFileSaved => 'Zapisano plik';

  @override
  String get notesFileExportTitle => 'Zapisz jako plik';

  @override
  String get notesFileExportHint =>
      'Plik będzie zawierał tylko tytuł i tekst. Powiązania pozostaną w Denoti. Hasło aplikacji nie będzie chronić pliku.';

  @override
  String get notesFileBack => 'Wróć do notatki';

  @override
  String get notesFileName => 'Nazwa pliku';

  @override
  String get notesFileDuplicate =>
      'Taka notatka już istnieje. Jeśli chcesz kontynuować, powstanie kolejna kopia.';

  @override
  String get notesFileUnsupported =>
      'Na tym urządzeniu nie można wybierać plików.';

  @override
  String get hideKeyboard => 'Ukryj klawiaturę';

  @override
  String get localDevice => 'Wpisy tylko na tym urządzeniu';

  @override
  String get settingsDevice => 'Na tym urządzeniu';

  @override
  String get storagePrivacy =>
      'Wpisy są przechowywane na tym urządzeniu. Za Twoją zgodą Denoti synchronizuje zmiany między zweryfikowanymi urządzeniami z szyfrowaniem end-to-end. Serwer usuwa zmiany po potwierdzeniu ich zapisania lub najpóźniej po 30 dniach.';

  @override
  String get welcomeTasksDetail => 'Zadania jednorazowe i cykliczne.';

  @override
  String get subtaskList => 'Podzadania';

  @override
  String get subtaskAdd => 'Dodaj podzadanie';

  @override
  String get subtaskEdit => 'Edytuj podzadanie';

  @override
  String get subtaskDetails => 'Opis';

  @override
  String get subtaskClose => 'Ukończ podzadanie';

  @override
  String get subtaskRemoved => 'Podzadanie ukończone';

  @override
  String get areaCloseToday => 'Oznacz jako ukończone w tym dniu';

  @override
  String get areaReopenToday => 'Usuń oznaczenie ukończenia';

  @override
  String get areaClosedToday => 'Obszar ukończony w tym dniu';

  @override
  String get areaUndo => 'Cofnij';

  @override
  String get timerNotifications => 'Powiadomienia minutnika';

  @override
  String get timerLockScreen => 'Pokaż na ekranie blokady';

  @override
  String get timerLockDenied =>
      'W ustawieniach iPhone’a zezwól aplikacji Denoti na wydarzenia na żywo.';

  @override
  String get timerLockFailed =>
      'Nie udało się wyświetlić minutnika na ekranie blokady.';

  @override
  String get timerNextTask => 'Następne';

  @override
  String get timerPause => 'Wstrzymaj';

  @override
  String get timerResume => 'Wznów';

  @override
  String get timerEndedBody => 'Czas minął. Sprawdź minutnik w Denoti.';

  @override
  String get buildLabel => 'Kompilacja';

  @override
  String get workTimer => 'Minutnik';

  @override
  String get workEndTime => 'Godzina zakończenia';

  @override
  String get workTimerReset => 'Wyzeruj minutnik';

  @override
  String get workTimerResetHint =>
      'Minutnik i naliczony czas zostaną wyzerowane.';

  @override
  String get workTimerExpired => 'Czas minął';

  @override
  String get workTimerAlert => 'Powiadom po upływie czasu';

  @override
  String get workTimerRunning => 'W toku';

  @override
  String get subtaskClearConfirm => 'Ukończyć zadanie i zachować podzadania?';

  @override
  String get workScheduleConfirm =>
      'Zmiana harmonogramu usunie niektóre powtórzenia wraz z ich minutnikami i podzadaniami. Zapisać zmiany?';

  @override
  String get healthIntegrations => 'Integracje';

  @override
  String get healthAutoImport => 'Automatycznie dodawaj do dziennika';

  @override
  String get healthAutoHint =>
      'Czas snu oraz rodzaj i czas trwania każdego treningu będą aktualizowane automatycznie, również za poprzednie dni. Gdy synchronizacja jest włączona, te dane są wysyłane na zaufane urządzenia.';

  @override
  String get healthAutoRemove =>
      'Usunąć automatyczne podsumowania wyłączonych kategorii z dziennika i zsynchronizowanych urządzeń? Ręczne wpisy zostaną zachowane.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Treningi';

  @override
  String get healthHint =>
      'Zobacz wybrane dane na tym iPhonie. Denoti nie zapisuje ich w dzienniku ani nie wysyła na serwer.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'W aplikacji Zdrowie otwórz profil → Aplikacje i usługi → Connect. Zezwól na zapisywanie snu i treningów. Podczas synchronizacji zegarka pozostaw aplikację Garmin Connect otwartą. W Denoti zezwól na odczyt wybranych danych.';

  @override
  String get healthSourceReview =>
      'Wróć do Denoti. Otwarty podgląd odświeży się automatycznie. Jeśli ten sam trening pochodzi z dwóch źródeł, dodaj go tylko raz.';

  @override
  String get healthSources => 'Źródła danych';

  @override
  String get healthSourceSetup => 'Jak połączyć aplikacje';

  @override
  String get healthStravaGuide =>
      'W aplikacji Strava wybierz „Ty” → „Ustawienia” → „Zarządzaj aplikacjami i urządzeniami” → Health. Stuknij „+” → „Connect”, zezwól na zapisywanie treningów i włącz „Send to Health”.';

  @override
  String get healthPolarGuide =>
      'W Polar Flow wybierz „Więcej” → „Ustawienia ogólne” i włącz Apple Health. Zezwól na zapisywanie snu i treningów. Jeśli nie widzisz danych, stuknij „Synchronizuj teraz”.';

  @override
  String get healthOuraGuide =>
      'W menu Oura wybierz „Ustawienia” → „Udostępnianie danych” → Apple Health i włącz „Connect to Health”. Zezwól na zapisywanie treningów oraz snu wraz z jego fazami. Modele Gen3 i nowsze wymagają aktywnego członkostwa Oura.';

  @override
  String get healthSleepStages => 'Fazy snu';

  @override
  String get healthSleepCore => 'Sen lekki';

  @override
  String get healthSleepDeep => 'Sen głęboki';

  @override
  String get healthSleepREM => 'Sen REM';

  @override
  String get healthSleepUnspecified => 'Faza nieokreślona';

  @override
  String get healthAllSources => 'Wszystkie źródła';

  @override
  String get healthWorkoutDuplicate =>
      'Różne źródła mogły zarejestrować ten sam trening. Wybierz wpis, który chcesz dodać.';

  @override
  String get healthRead => 'Poproś o dostęp i zobacz dane';

  @override
  String get healthUnavailable =>
      'Aplikacja Zdrowie nie jest dostępna na tym urządzeniu.';

  @override
  String get healthEmpty => 'Brak dostępnych wpisów';

  @override
  String get healthHelp =>
      'Sprawdź dostęp Denoti w Zdrowie → Profil → Aplikacje. Nadal możesz wpisywać dane ręcznie.';

  @override
  String get healthError => 'Nie udało się odczytać danych. Spróbuj ponownie.';

  @override
  String get healthCancelled => 'Prośba anulowana.';

  @override
  String get healthSleepWindow =>
      'Sen nocny przypisujemy do dnia pobudki. Drzemki możesz dodawać osobno.';

  @override
  String get healthOverlap =>
      'Treningi nakładające się w czasie są pomijane w sumie.';

  @override
  String get healthWalking => 'Chód';

  @override
  String get healthRunning => 'Bieganie';

  @override
  String get healthCycling => 'Jazda na rowerze';

  @override
  String get healthSwimming => 'Pływanie';

  @override
  String get healthOtherWorkout => 'Inny trening';

  @override
  String get healthTotal => 'Łącznie';

  @override
  String get healthPreview => 'Podgląd';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Trening siłowy';

  @override
  String get healthHiking => 'Wędrówka';

  @override
  String get healthYoga => 'Joga';

  @override
  String get healthHiit => 'Interwały o wysokiej intensywności';

  @override
  String get healthElliptical => 'Orbitrek';

  @override
  String get healthRowing => 'Wioślarstwo';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Dodaj do dnia';

  @override
  String get healthSkip => 'Pomiń';

  @override
  String get healthAdded => 'Dodano do dnia';

  @override
  String get healthSkipped => 'Pominięto';

  @override
  String get healthKeep => 'Zachowaj ręczny wpis';

  @override
  String get healthSeparate => 'Policz osobno';

  @override
  String get healthConflict => 'Już uwzględniono?';

  @override
  String get healthConflictHint =>
      'Jeśli to inny trening, policz go osobno. Twój wpis i minutnik pozostaną bez zmian.';

  @override
  String get healthManual => 'Ręczny wpis';

  @override
  String get healthReplace => 'Zastąpić trening, który pokrywa się w czasie?';

  @override
  String get healthReplaceHint =>
      'Do sumy zostanie wliczony tylko wybrany trening.';

  @override
  String get healthShowSport => 'Pokaż „Ćwiczenia” w sekcji „Mój dzień”';

  @override
  String get healthClear => 'Wyczyść wybory dotyczące treningów';

  @override
  String get healthClearHint =>
      'Usunąć wszystkie wybory zapisane dla tego dziennika na tym iPhonie? Dane w aplikacji Zdrowie i ręczne wpisy pozostaną bez zmian.';

  @override
  String get healthMissing =>
      'Niektóre potwierdzone treningi są niedostępne. Sprawdź wpisy i uprawnienia w aplikacji Zdrowie.';

  @override
  String get healthClearDay => 'Wyczyść wybór z tego dnia';

  @override
  String get healthClearDayHint =>
      'Wyczyścić wybór treningów z tego dnia na tym iPhonie? Ręczne wpisy i dane w aplikacji Zdrowie pozostaną bez zmian.';

  @override
  String get healthWorkoutHint =>
      'Na tym iPhonie w sekcji „Ćwiczenia” pojawiają się tylko potwierdzone treningi. Twoje dane zdrowotne nigdy nie są wysyłane na serwer.';

  @override
  String get healthFrom => 'Z aplikacji Zdrowie Apple';

  @override
  String get healthReview => 'Przejrzyj treningi';

  @override
  String get healthNight => 'Sen nocny';

  @override
  String get healthNap => 'Drzemka';

  @override
  String get healthReviewSleep => 'Przejrzyj sen';

  @override
  String get healthSleepHint =>
      'W sekcji „Sen” na tym iPhonie widać tylko potwierdzone wpisy. Dane pozostają na urządzeniu.';

  @override
  String get healthSleepManual =>
      'Masz już ręczny wpis. Możesz go zachować lub osobno wyświetlić sen z aplikacji Zdrowie. Czas nie będzie liczony podwójnie.';

  @override
  String get healthSleepSeparate => 'Pokaż osobno';

  @override
  String get healthSleepOverlap =>
      'Wybierz jedno źródło dla każdego okresu snu.';

  @override
  String get healthSleepReplace =>
      'Zastąpić wybrane źródło dla tego okresu snu?';

  @override
  String get healthShowSleep => 'Pokaż „Sen” w sekcji „Mój dzień”';

  @override
  String get healthSleepMissing =>
      'Niektóre wpisy o śnie są niedostępne. Sprawdź wpisy i uprawnienia w aplikacji Zdrowie.';

  @override
  String get healthClearSleep => 'Wyczyść wybór snu';

  @override
  String get healthClearSleepDay => 'Wyczyść wybór snu z tego dnia';

  @override
  String get healthClearSleepHint =>
      'Wyczyścić wybór snu dla tego dziennika na tym iPhonie? Ręczne wpisy i dane w aplikacji Zdrowie pozostaną bez zmian.';

  @override
  String get healthClearSleepDayHint =>
      'Wyczyścić wybór snu z tego dnia? Ręczne wpisy i dane w aplikacji Zdrowie pozostaną bez zmian.';

  @override
  String get healthAsNap => 'Oznacz jako drzemkę';

  @override
  String get healthAsNight => 'Oznacz jako sen nocny';
}
