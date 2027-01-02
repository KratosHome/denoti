// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class StringsUk extends Strings {
  StringsUk([String locale = 'uk']) : super(locale);

  @override
  String get welcomeTitle => 'Що робить твій\nдень кращим?';

  @override
  String get welcomeJournal => 'Настрій і нотатки';

  @override
  String get welcomeJournalDetail => 'Оцінюй роботу, спорт і стосунки окремо.';

  @override
  String get welcomePlans => 'Плани з повторами';

  @override
  String get welcomePlansDetail => 'Задачі, нагадування й будильники.';

  @override
  String get welcomeStats => 'Статистика й календар';

  @override
  String get welcomeStatsDetail => 'Дивись, у які дні настрій був кращим.';

  @override
  String get localPhone => 'Записи тільки на телефоні';

  @override
  String get localMac => 'Записи тільки на Mac';

  @override
  String get localDetail => 'Безкоштовно й без реєстрації.';

  @override
  String get sync => 'Синхронізація між пристроями';

  @override
  String get syncDetail => 'Згодом  ·  підписка за \$5 на місяць';

  @override
  String get syncPrivacy =>
      'Сервер зберігає зашифровані зміни до доставки, щонайдовше 30 днів.';

  @override
  String get syncOnlineOnly =>
      'Обидва пристрої мають бути онлайн одночасно. До підтвердження доставки зміни чекатимуть на пристрої, де їх внесено.';

  @override
  String get syncConsentRequired =>
      'Для відкладеної доставки потрібна нова згода.';

  @override
  String get syncQueueConsent => 'Увімкнути відкладену доставку';

  @override
  String get syncQueueTerms =>
      'Коли відкриваєш Denoti, зміни надходять автоматично, навіть якщо інший пристрій офлайн. Синхронізація використовує наскрізне шифрування. Якщо її вимкнути, обмін зупиниться. Сервер видалить уже отримані зміни після підтвердження збереження на пристрої одержувача або через 30 днів.';

  @override
  String get authTitle => 'Обліковий запис';

  @override
  String get authLocal => 'Локальний режим';

  @override
  String get authLocalInfo =>
      'Після входу Denoti автоматично синхронізує історію, зміни й видалення у вибраних категоріях між пристроями одного акаунта. Якщо ввімкнути відповідні категорії, передаватимуться й щоденні значення лічильника та прив’язки задач до «Стосунків».';

  @override
  String get authUnavailable => 'У цій збірці вхід ще не налаштовано.';

  @override
  String get authSignIn => 'Увійти без пароля Denoti';

  @override
  String get authEnter => 'Увійти в Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Увійти через $provider';
  }

  @override
  String get authConnected => 'Вхід виконано';

  @override
  String get authMethods => 'Способи входу';

  @override
  String get authCode => 'Одноразовий код';

  @override
  String get authCodeHint =>
      'Скопіюй код із 12 символів зі сторінки Denoti в браузері та встав його сюди протягом 2 хвилин.';

  @override
  String get authCodeInvalid =>
      'Код недійсний або його строк минув. Почни вхід знову.';

  @override
  String get authLink => 'Додати спосіб входу';

  @override
  String get authConfirmLink =>
      'Додати цей спосіб входу до поточного профілю? Використовуй лише власний обліковий запис.';

  @override
  String get authConflict =>
      'Цей спосіб входу вже пов’язаний з іншим профілем або його вже додано.';

  @override
  String get authError => 'Не вдалося завершити вхід. Спробуй ще раз.';

  @override
  String get authSignOut => 'Вийти з профілю';

  @override
  String get authSessionEnded => 'Сесія завершилася. Увійди знову.';

  @override
  String get authSignOutError =>
      'Не вдалося завершити сесію на сервері. Перевір з’єднання та спробуй ще раз.';

  @override
  String get trustTitle => 'Довірені пристрої';

  @override
  String get trustStart => 'Повторити підключення';

  @override
  String get trustHere => 'Цей пристрій';

  @override
  String get trustReady => 'Довірений';

  @override
  String get trustRefresh => 'Оновити список';

  @override
  String get trustRevoke => 'Відкликати доступ';

  @override
  String get trustRevokeHint =>
      'На цьому пристрої буде виконано вихід. Локальні записи залишаться. Щоб підключитися знову, увійди в акаунт на ньому.';

  @override
  String get trustReset => 'Змінити ключ пристрою';

  @override
  String get trustResetHint =>
      'Поточний ключ і сесію буде видалено. Увійди знову, щоб створити новий ключ.';

  @override
  String get trustDelete => 'Видалити профіль';

  @override
  String get trustDeleteHint =>
      'Профіль, способи входу й сесії на всіх пристроях буде видалено назавжди. Локальні записи залишаться.';

  @override
  String get trustError =>
      'Не вдалося підтвердити доступ. Онови список і спробуй ще раз.';

  @override
  String get trustUnlock => 'Надати доступ до В’язки ключів';

  @override
  String get trustUnlockHint =>
      'Щоб відновити вхід, дозволь Denoti прочитати збережений сеанс у В’язці ключів macOS. Пароль вводь лише в системному вікні.';

  @override
  String get syncAwaitingPair =>
      'Увійди в той самий акаунт на іншому пристрої. Обмін почнеться автоматично.';

  @override
  String get syncUpdateDevice => 'Онови й відкрий Denoti на іншому пристрої.';

  @override
  String get trustVaultError =>
      'Захищене сховище недоступне. Розблокуй пристрій і спробуй ще раз.';

  @override
  String get trustSignOutHint =>
      'Вихід видалить ключ цього пристрою. Локальні записи залишаться.';

  @override
  String get syncConflicts => 'Суперечливі зміни';

  @override
  String get syncConflictHint =>
      'Вибери, яку версію залишити. Інші поля не зміняться.';

  @override
  String get syncNoConflicts => 'Усі зміни узгоджено.';

  @override
  String get syncQueue => 'Очікують доставки';

  @override
  String get syncToSend => 'Очікують надсилання';

  @override
  String get syncOnServer => 'На сервері';

  @override
  String get syncNeedsChoice => 'Потрібен вибір';

  @override
  String get syncCompare => 'Порівняти версії';

  @override
  String get syncDecideLater => 'Вирішити пізніше';

  @override
  String get syncOtherDevice => 'Інший пристрій';

  @override
  String get syncMergeManually => 'Об’єднати вручну';

  @override
  String get syncKeepBoth => 'Зберегти обидві';

  @override
  String get syncPreview => 'Попередній перегляд';

  @override
  String get syncOriginal => 'Оригінал';

  @override
  String get syncCopy => 'Копія';

  @override
  String get syncLinks => 'Прив’язки';

  @override
  String get syncNoLinks => 'Без прив’язок';

  @override
  String get syncChoose => 'Залишити цю версію';

  @override
  String get syncRemoved => 'Видалити запис';

  @override
  String get syncKeep => 'Зберегти запис';

  @override
  String get syncCleared => 'Очистити поле';

  @override
  String get syncLocalVersion => 'На цьому пристрої';

  @override
  String get syncStale => 'Запис змінився. Переглянь версії ще раз.';

  @override
  String get syncAreaName => 'Назва сфери';

  @override
  String get syncAreaIcon => 'Іконка сфери';

  @override
  String get syncAreaQuestion => 'Запитання сфери';

  @override
  String get syncCounterValue => 'Значення лічильника за день';

  @override
  String get syncRelationshipLink => 'Прив’язка задачі до «Стосунків»';

  @override
  String get syncEntry => 'Запис';

  @override
  String get syncQueueHint =>
      'Зміни залишаються в черзі на цьому пристрої, доки кожен одержувач не підтвердить збереження. За відкладеної доставки сервер зберігає зашифровані зміни до 30 днів.';

  @override
  String get syncStart => 'Увімкнути синхронізацію';

  @override
  String get syncScope =>
      'Перевірені пристрої синхронізуватимуть збережену історію, нові записи, зміни й видалення лише в категоріях, увімкнених на обох пристроях. Залежно від вибору це також стосується налаштувань і щоденних значень лічильника та прив’язок задач до «Стосунків».';

  @override
  String get syncCategories => 'Категорії синхронізації';

  @override
  String get syncCategoriesHint =>
      'Цей вибір діє на цьому пристрої. Збережена історія, нові записи, зміни й видалення синхронізуються лише для категорій, увімкнених на обох пристроях. Якщо вимкнути категорію, залежні від неї теж вимкнуться. Локальні дані залишаться. Вкладення вмикаються окремо.';

  @override
  String syncRequires(String categories) {
    return 'Спочатку ввімкни $categories';
  }

  @override
  String get syncCatDay => 'Настрій і текст дня';

  @override
  String get syncCatAreas => 'Сфери, поля та порядок';

  @override
  String get syncCatEntries => 'Записи й оцінки сфер';

  @override
  String get syncCatPlans => 'Задачі, повтори й підзадачі';

  @override
  String get syncCatNotes => 'Нотатки й прив’язки';

  @override
  String get syncCatTimers => 'Таймери';

  @override
  String get syncCatGoals => 'Цілі та нагороди';

  @override
  String get syncCatReminders => 'Нагадування й попередження';

  @override
  String get syncCatAlarms => 'Будильники';

  @override
  String get syncCatCounter => 'Лічильник і його значення';

  @override
  String get syncCatRelationships => 'Прив’язки задач до «Стосунків»';

  @override
  String get syncCatRules => 'Правила лімітів застосунків';

  @override
  String get syncCatPreferences => 'Мова, тема й картки статистики';

  @override
  String get syncAttachments => 'Голосові записи й малюнки';

  @override
  String get syncAttachmentsHint =>
      'Увімкни окремо на обох сумісних пристроях.';

  @override
  String get syncAttachmentsConsent =>
      'Між перевіреними пристроями передаватимуться голосові записи й малюнки за всі збережені дні, зокрема попередні, а також зміни й видалення. Чернетки та файли понад 5 МіБ залишаться тут. Вимкнення синхронізації не видалить збережені копії.';

  @override
  String get syncAttachmentsLarge => 'Локальні файли понад 5 МіБ';

  @override
  String get syncAttachmentKeep => 'Залишити вкладення';

  @override
  String get syncExcluded =>
      'Нотатки й інші записи у сфері «Стосунки», дані циклу, чернетки, медичні дані та налаштування захисту залишаються на цьому пристрої. Для голосових записів і малюнків потрібна окрема згода.';

  @override
  String get syncWaiting => 'Очікуємо на синхронізацію';

  @override
  String get syncSending => 'Передаємо зміни…';

  @override
  String get syncOnline => 'З’єднання встановлено';

  @override
  String get syncRetrying => 'Повторимо спробу автоматично';

  @override
  String get syncLastExchange => 'Останній успішний обмін';

  @override
  String get syncNever => 'Обміну ще не було';

  @override
  String get syncQueued => 'Із них на сервері';

  @override
  String get syncExpires => 'Найближчий строк зберігання';

  @override
  String get syncNoPackets => 'Черга порожня';

  @override
  String get syncRecovering => 'Повторна звірка';

  @override
  String get syncFailed => 'Не вдалося синхронізувати';

  @override
  String get syncConnectionError =>
      'Перевір підключення до інтернету та доступність сервера.';

  @override
  String get syncLocalError =>
      'Не вдалося підготувати зміни на цьому пристрої.';

  @override
  String get syncNow => 'Синхронізувати зараз';

  @override
  String get syncServerMissing =>
      'У цій збірці сервер синхронізації не налаштовано.';

  @override
  String get syncNeedsPeer => 'Очікуємо на інший пристрій';

  @override
  String get syncWaitingDelivery => 'Очікуємо на підтвердження доставки';

  @override
  String get syncReconcileHint =>
      'Строк зберігання минув. Denoti повторно надішле актуальні зміни.';

  @override
  String get supportTitle => 'Підтримка';

  @override
  String get supportWrite => 'Написати нам';

  @override
  String get supportIntro =>
      'Команда Denoti отримає звернення в приватному чаті Telegram.';

  @override
  String get supportTopic => 'Тема';

  @override
  String get supportBug => 'Помилка';

  @override
  String get supportIdea => 'Ідея';

  @override
  String get supportQuestion => 'Питання';

  @override
  String get supportMessage => 'Повідомлення';

  @override
  String get supportHint => 'Що сталося або що варто покращити?';

  @override
  String get supportContact => 'Контакт для відповіді';

  @override
  String get supportContactHint => 'Пошта або @ім’я в Telegram';

  @override
  String get supportNoContact => 'Без контакту ми не зможемо відповісти.';

  @override
  String get supportInvalidContact =>
      'Вкажи дійсну пошту або ім’я в Telegram у форматі @username.';

  @override
  String get supportDevice => 'Додати версію та платформу';

  @override
  String get supportPrivacyTitle => 'Що ми отримаємо';

  @override
  String get supportScreenshotAdd => 'Додати скриншот';

  @override
  String get supportScreenshot => 'Скриншот';

  @override
  String get supportScreenshotPreview => 'Переглянути скриншот';

  @override
  String get supportScreenshotRemove => 'Прибрати скриншот';

  @override
  String get supportScreenshotError =>
      'Не вдалося відкрити зображення. Вибери інше.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Зі скриншотом можна надіслати до $limit символів. Скороти текст або прибери скриншот.';
  }

  @override
  String get supportPrivacy =>
      'Приховай на скриншоті паролі й коди доступу. Записи щоденника та журнали помилок не додаються.';

  @override
  String get supportSend => 'Надіслати';

  @override
  String get supportSending => 'Надсилаємо…';

  @override
  String get supportSent => 'Звернення доставлено';

  @override
  String get supportThanks => 'Дякуємо, що допомагаєш покращувати Denoti!';

  @override
  String get supportNew => 'Нове звернення';

  @override
  String get supportOffline => 'Немає мережі';

  @override
  String get supportDraftSaved => 'Чернетку збережено на цьому пристрої.';

  @override
  String get supportDraftError =>
      'Не вдалося зберегти чернетку на цьому пристрої.';

  @override
  String get supportUnknown => 'Статус невідомий';

  @override
  String get supportUnknownDetail =>
      'Поки не знаємо, чи доставлено звернення. Перевір статус, щоб уникнути повтору.';

  @override
  String get supportCheck => 'Перевірити статус';

  @override
  String get supportLimited => 'Забагато звернень. Спробуй за хвилину.';

  @override
  String get supportDailyLimit =>
      'З цієї мережі можна надіслати до 5 звернень за 24 години. Спробуй пізніше.';

  @override
  String get supportUnavailable => 'Не вдалося надіслати. Спробуй пізніше.';

  @override
  String get supportInvalid => 'Перевір текст і контакт для відповіді.';

  @override
  String get supportRetry => 'Повторити надсилання';

  @override
  String get supportNumber => 'Номер звернення';

  @override
  String get supportReply => 'Відповімо за вказаним контактом.';

  @override
  String get supportTeam => 'Команда Denoti';

  @override
  String get supportExplain =>
      'Опиши проблему або поділись ідеєю. Підписка для цього не потрібна.';

  @override
  String get supportRequired => 'Обов’язково';

  @override
  String get supportSyncTitle => 'Якщо зміни не з’явилися';

  @override
  String get supportSyncOnline =>
      'Відкрий Denoti на обох пристроях з доступом до інтернету.';

  @override
  String get supportSyncAccount =>
      'Переконайся, що на них обрано той самий профіль Denoti.';

  @override
  String get supportSyncTrust =>
      'Перевір, чи обидва пристрої довірені й чи ввімкнено обмін потрібними даними.';

  @override
  String get supportMine => 'Моє звернення';

  @override
  String get supportNotProvided => 'Не вказано';

  @override
  String get supportCheckInfo => 'Перевірка не створить нового звернення.';

  @override
  String get supportChecking => 'Перевіряємо…';

  @override
  String get analyticsTitle => 'Технічна аналітика';

  @override
  String get analyticsLocal =>
      'Denoti обчислює статистику щоденника на цьому пристрої.';

  @override
  String get analyticsReport =>
      'За твоєю згодою сервер синхронізації Denoti отримуватиме лише версію застосунку, платформу й категорію результату синхронізації. У звітах немає записів чи ідентифікаторів.';

  @override
  String get analyticsRetention =>
      'Сервер тримає в пам’яті лише загальні лічильники й обнуляє їх щодня о 00:00 UTC.';

  @override
  String get analyticsToggle => 'Надсилати технічні звіти';

  @override
  String get analyticsChoice =>
      'Надсилання можна вимкнути тут будь-коли. Синхронізація працюватиме й далі.';

  @override
  String get analyticsUnavailable =>
      'У цій збірці сервер синхронізації не налаштовано. Звіти не надсилаються.';

  @override
  String get planColor => 'Колір задачі';

  @override
  String get colorAuto => 'Автоматично';

  @override
  String get colorAccent => 'Акцентний';

  @override
  String get colorLavender => 'Лавандовий';

  @override
  String get colorBlue => 'Блакитний';

  @override
  String get colorMint => 'М’ятний';

  @override
  String get colorGold => 'Золотистий';

  @override
  String get colorPink => 'Рожевий';

  @override
  String get backupTitle => 'Зашифрована копія';

  @override
  String get backupAutomatic => 'Автоматичні копії';

  @override
  String get backupAutomaticHint =>
      'На цьому пристрої Denoti зберігає окрему копію через 5 хвилин після останньої зміни.';

  @override
  String get backupAutomaticUnlock =>
      'Створи або перевір ручну копію, щоб Denoti зберіг ключ у В’язці ключів цього пристрою.';

  @override
  String get backupAutomaticActive =>
      'Після розблокування або перезапуску застосунку копіювання відновиться автоматично.';

  @override
  String get backupAutomaticKeyError =>
      'Немає доступу до ключа резервної копії у В’язці ключів. Перевір ручну копію ще раз.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Автоматичні копії вимкнено. Розблокуй В’язку ключів, щоб видалити збережений ключ.';

  @override
  String get backupAutomaticKeyPending => 'Перевіряємо В’язку ключів…';

  @override
  String get backupAutomaticFailed => 'Не вдалося оновити автоматичну копію.';

  @override
  String get backupAutomaticExport => 'Зберегти автоматичну копію…';

  @override
  String get backupAutomaticLatest => 'Остання автокопія на пристрої';

  @override
  String get backupFolderLatest => 'Останній запис у папку';

  @override
  String get backupTimeUnknown => 'Поки немає даних';

  @override
  String get backupFolder => 'Додаткова папка для копій';

  @override
  String get backupFolderHint =>
      'Denoti зберігає 7 останніх зашифрованих копій із цього пристрою у вибраній папці — локально або в iCloud Drive.';

  @override
  String get backupFolderChoose => 'Вибрати папку…';

  @override
  String get backupFolderChange => 'Змінити папку…';

  @override
  String get backupFolderRemove => 'Від’єднати папку';

  @override
  String get backupFolderError =>
      'Немає доступу до папки. Перевір дозволи або вибери іншу папку.';

  @override
  String get backupFolderWriteError =>
      'Локальну копію збережено. Не вдалося записати додаткову копію.';

  @override
  String get backupFolderLocal => 'Лише на цьому пристрої';

  @override
  String get backupAutomaticReadError => 'Не вдалося завантажити налаштування.';

  @override
  String get backupAutomaticError =>
      'Не вдалося зберегти вибір. Спробуй ще раз.';

  @override
  String get backupIntro =>
      'Копія містить записи щоденника, голосові записи й малюнки. Створити й перевірити її можна без входу в акаунт.';

  @override
  String get backupPasswordHint =>
      'Використай окремий пароль від 12 символів. Збережи його в безпечному місці. Denoti не зможе його відновити.';

  @override
  String get backupCreate => 'Створити й перевірити';

  @override
  String get backupReplace => 'Замінити копію';

  @override
  String get backupReplacePrompt =>
      'Замінити попередню копію після успішної перевірки нової?';

  @override
  String get backupVerify => 'Перевірити відновлення';

  @override
  String get backupSuccess =>
      'Відновлення перевірено. Записи в щоденнику не змінено.';

  @override
  String get backupCreateError =>
      'Не вдалося створити й перевірити копію. Перевір вільне місце та спробуй ще раз.';

  @override
  String get backupVerifyError =>
      'Перевір пароль. Можливо, копія пошкоджена або недоступна.';

  @override
  String get backupReadError => 'Не вдалося перевірити наявність копії.';

  @override
  String get backupTooLarge =>
      'Щоденник завеликий для створення копії на цьому пристрої.';

  @override
  String get backupExport => 'Зберегти файл…';

  @override
  String get backupExportHint =>
      'Файл міститиме дані на момент створення копії. Щоб відкрити його, потрібен пароль цієї копії.';

  @override
  String get backupExportSuccess => 'Зашифрований файл збережено.';

  @override
  String get backupExportError =>
      'Не вдалося зберегти файл. Перевір вільне місце або вибери іншу папку.';

  @override
  String get backupExportStale =>
      'Локальна копія змінилася або недоступна. Онови дані й спробуй ще раз.';

  @override
  String get backupImport => 'Відновити з файлу…';

  @override
  String get backupImportHint =>
      'Введи пароль вибраної копії, щоб перевірити її без змін у щоденнику.';

  @override
  String get backupImportCheck => 'Перевірити файл';

  @override
  String get backupImportPreview => 'Попередній перегляд';

  @override
  String get backupImportDate => 'Дата зміни файлу';

  @override
  String get backupImportAttachments => 'Вкладення';

  @override
  String get backupImportWarning =>
      'Відновлення замінить поточний щоденник даними з копії. Зміни, яких у ній немає, буде втрачено.';

  @override
  String get backupImportReadError =>
      'Не вдалося відкрити файл. Вибери доступну копію у форматі .denoti.';

  @override
  String get backupImportIncompatible =>
      'Ця версія Denoti не підтримує формат або структуру даних цієї копії.';

  @override
  String get backupImportTooLarge => 'Файл перевищує допустимий розмір копії.';

  @override
  String get backupRestore => 'Відновити щоденник…';

  @override
  String get backupRestoreConfirm => 'Замінити щоденник';

  @override
  String get backupRestoreHint =>
      'Введи пароль цієї копії ще раз, щоб підтвердити заміну. Обмін вимкнеться на цьому пристрої. У разі помилки поточні дані збережуться.';

  @override
  String get backupRestoreProgress => 'Відновлюємо щоденник…';

  @override
  String get backupRestoreSuccess =>
      'Щоденник відновлено. Обмін на цьому пристрої вимкнено.';

  @override
  String get backupRestoreError =>
      'Не вдалося відновити щоденник. Поточні дані збережено.';

  @override
  String get backupRestorePasswordError =>
      'Неправильний пароль копії. Спробуй ще раз.';

  @override
  String get backupRestoreWarning =>
      'Невідправлені зміни буде видалено з черги. Відновлені записи залишаться на цьому пристрої, доки ти сам не ввімкнеш обмін.';

  @override
  String get backupRestoreAlarms =>
      'Відновлені будильники буде поставлено на паузу.';

  @override
  String get start => 'Почати';

  @override
  String get storage => 'Зберігання даних';

  @override
  String get close => 'Закрити';

  @override
  String get macFree => 'На Mac · безкоштовно';

  @override
  String get phoneFree => 'На телефоні · безкоштовно';

  @override
  String get offline =>
      'Можеш писати без інтернету. Записи зберігаються на цьому пристрої.';

  @override
  String get comingPrice => 'Згодом · \$5 на місяць';

  @override
  String get planDetails =>
      'Підписка знадобиться лише для синхронізації щоденника між пристроями.';

  @override
  String get goJournal => 'До щоденника';

  @override
  String get day => 'День';

  @override
  String get calendar => 'Календар';

  @override
  String get plans => 'Плани';

  @override
  String get tasks => 'Задачі';

  @override
  String get reminders => 'Нагадування';

  @override
  String get alarms => 'Будильники';

  @override
  String get alarm => 'Будильник';

  @override
  String get alarmAdd => 'Додати будильник';

  @override
  String get alarmNew => 'Новий будильник';

  @override
  String get alarmEdit => 'Редагувати будильник';

  @override
  String get alarmDelete => 'Видалити будильник';

  @override
  String get alarmRemoveHint =>
      'Будильник і його відкладений сигнал буде видалено.';

  @override
  String get alarmName => 'Назва будильника';

  @override
  String get alarmWake => 'Прокинутися';

  @override
  String get alarmNext => 'Наступний сигнал';

  @override
  String get alarmEmpty => 'Будильників поки немає';

  @override
  String get alarmNoNext => 'Немає запланованих сигналів';

  @override
  String get alarmSnooze => 'Відкласти на 10 хв';

  @override
  String get alarmStop => 'Зупинити';

  @override
  String get alarmSnoozed => 'Відкладено';

  @override
  String get alarmRinging => 'Час настав';

  @override
  String get alarmTest => 'Перевірити звук';

  @override
  String get alarmPermission => 'Дозволити будильники';

  @override
  String get alarmDenied =>
      'Будильники вимкнено в системних налаштуваннях. Розклад збережено.';

  @override
  String get alarmFallback =>
      'На цьому пристрої доступні лише звичайні нагадування. Звук залежить від налаштувань сповіщень і режиму фокусування.';

  @override
  String get alarmLimit =>
      'Частину сигналів не заплановано. Вимкніть зайві будильники або скоротіть розклад.';

  @override
  String get alarmPast => 'Виберіть майбутній час або змініть повторення.';

  @override
  String get alarmDevice => 'Де звучить будильник';

  @override
  String get alarmDeviceHint =>
      'Відкрий Denoti на вибраному пристрої, щоб отримати розклад і дозволити сигнали.';

  @override
  String get alarmSignal => 'Час сигналу';

  @override
  String get alarmEnabled => 'Увімкнено';

  @override
  String get alarmDisabled => 'Вимкнено';

  @override
  String get alarmUnavailable =>
      'Не вдалося запланувати сигнал. Перевірте доступ і спробуйте ще раз.';

  @override
  String get alarmHorizon =>
      'Для складних розкладів Denoti готує найближчі сигнали. Відкривайте застосунок, щоб оновлювати чергу.';

  @override
  String get alarmUsage =>
      'Denoti використовує будильники, щоб подавати сигнал у вибраний вами час, навіть коли екран заблоковано.';

  @override
  String get alarmPreview => 'Перегляд';

  @override
  String get alarmCancelSnooze => 'Скасувати відкладання';

  @override
  String get alarmCheck => 'Попередній перегляд';

  @override
  String get alarmMacNotice =>
      'На Mac сигнал надходить як сповіщення. Звук залежить від налаштувань сповіщень і фокусування. У режимі сну сигнал може не прозвучати.';

  @override
  String get alarmHaptics => 'Вібрація';

  @override
  String get alarmHapticsSystem => 'Керує iOS';

  @override
  String get alarmTrial => 'Пробний сигнал';

  @override
  String get alarmTrialAction => 'Запланувати пробний сигнал';

  @override
  String get alarmTrialHint =>
      'Після збереження будильник спрацює один раз. Звук можливий навіть у беззвучному режимі.';

  @override
  String get alarmTrialFallback =>
      'Після збереження надійде одне пробне сповіщення.';

  @override
  String get alarmSoundFallback =>
      'Мелодія недоступна. Натомість прозвучить системний звук.';

  @override
  String get newReminder => 'Нове нагадування';

  @override
  String get editReminder => 'Редагувати нагадування';

  @override
  String get addReminder => 'Додати нагадування';

  @override
  String get createReminder => 'Створити нагадування';

  @override
  String get deleteReminder => 'Видалити нагадування';

  @override
  String get deleteReminderHint =>
      'Нагадування та всі його майбутні сповіщення буде видалено.';

  @override
  String get reminderText => 'Текст нагадування';

  @override
  String get reminderPlaceholder => 'Наприклад, полити квіти';

  @override
  String get reminderTimes => 'Час сповіщень';

  @override
  String get reminderTimeHint =>
      'До трьох разів на день. Кожне сповіщення рахується окремо.';

  @override
  String get addTime => 'Додати час';

  @override
  String get removeTime => 'Видалити час';

  @override
  String get duplicateTime => 'Цей час уже вибрано';

  @override
  String get noReminderTimes =>
      'Зміни час або дату. Час усіх сповіщень уже минув.';

  @override
  String get activeReminders => 'Активні';

  @override
  String get taskReminders => 'Нагадування про задачі';

  @override
  String get noReminders => 'Нагадувань поки немає';

  @override
  String get noRemindersHint =>
      'Вибери дні й час, коли хочеш отримувати сповіщення.';

  @override
  String get pauseReminder => 'Призупинити';

  @override
  String get resumeReminder => 'Відновити';

  @override
  String get paused => 'На паузі';

  @override
  String get active => 'Активне';

  @override
  String get ended => 'Завершено';

  @override
  String get nextAlert => 'Наступне сповіщення';

  @override
  String get alertSound => 'Звук';

  @override
  String get alertSounds => 'Звуки сповіщень';

  @override
  String get alerts => 'Сповіщення';

  @override
  String get alertOff => 'Без сповіщення';

  @override
  String get alertAtStart => 'На початку';

  @override
  String get alertBefore => 'До початку';

  @override
  String get alertDenied =>
      'Сповіщення вимкнено. Дозволь їх у системних налаштуваннях.';

  @override
  String get alertFailed => 'Не вдалося оновити сповіщення. Спробуй ще раз.';

  @override
  String get enableAlerts => 'Увімкнути сповіщення';

  @override
  String get alertEnabled => 'Сповіщення дозволено';

  @override
  String get alertHorizon =>
      'Denoti планує до 60 найближчих сповіщень. Відкривай застосунок, щоб оновити розклад.';

  @override
  String get soundSystem => 'Системний';

  @override
  String get soundSilent => 'Без звуку';

  @override
  String get soundInherit => 'За замовчуванням';

  @override
  String get soundDew => 'Крапля';

  @override
  String get soundOrbit => 'М’які ноти';

  @override
  String get soundChime => 'Дзвіночок';

  @override
  String get soundTide => 'Приплив';

  @override
  String get soundAdd => 'Імпортувати звук';

  @override
  String get soundBuiltIn => 'Вбудовані звуки';

  @override
  String get soundCustom => 'Мої звуки';

  @override
  String get soundPreview => 'Прослухати';

  @override
  String get soundRemove => 'Видалити звук';

  @override
  String get soundRemoveHint => 'Замість цього звуку лунатиме стандартний.';

  @override
  String get soundInvalid =>
      'Не вдалося відкрити звук. Вибери інший аудіофайл.';

  @override
  String get soundLimit => 'Вибери аудіофайл тривалістю менш як 30 секунд.';

  @override
  String get soundGroups => 'Типи сповіщень';

  @override
  String get soundAreaHint =>
      'Звук сфери має пріоритет над звуком групи. Для окремого нагадування можна вибрати свій звук.';

  @override
  String get soundImportHint =>
      'Аудіо має тривати менш як 30 секунд. Файл зберігається на цьому пристрої.';

  @override
  String get reminderLabel => 'Нагадування';

  @override
  String get planAdd => 'Додати задачу';

  @override
  String get planNew => 'Нова задача';

  @override
  String get planCreate => 'Створити задачу';

  @override
  String get planNameHint => 'Наприклад, прогулянка біля річки';

  @override
  String get planEdit => 'Змінити задачу';

  @override
  String get planRemove => 'Видалити задачу';

  @override
  String get planRemoveConfirm => 'Видалити задачу?';

  @override
  String get planOnlyThis => 'Лише цю задачу';

  @override
  String get planFollowing => 'Цю й наступні';

  @override
  String get planOnce => 'Один раз';

  @override
  String get planDaily => 'Щодня';

  @override
  String get planWeekly => 'За днями';

  @override
  String get planWeekdays => 'У будні';

  @override
  String get planRepeat => 'Повторення';

  @override
  String get planChooseDays => 'Вибери хоча б один день тижня';

  @override
  String get planNoArea => 'Без сфери';

  @override
  String get planDate => 'Дата';

  @override
  String get planTime => 'Час';

  @override
  String get planPending => 'Заплановано';

  @override
  String get planCompleted => 'Виконано';

  @override
  String get planEmpty => 'На цей день задач немає';

  @override
  String get planNext => 'Наступний повтор';

  @override
  String get planPrevWeek => 'Попередній тиждень';

  @override
  String get planNextWeek => 'Наступний тиждень';

  @override
  String get planError => 'Не вдалося зберегти зміни. Спробуй ще раз.';

  @override
  String get planUndo => 'Скасувати виконання';

  @override
  String get planCheck => 'Позначити виконаною';

  @override
  String get planAllDone => 'Усі задачі виконано';

  @override
  String get planOnceHint => 'Після виконання задача не повториться.';

  @override
  String get planDailyHint => 'Задача з’являтиметься щодня.';

  @override
  String get planScope => 'Що змінити?';

  @override
  String get planSeriesHint => 'Попередні дні залишаться без змін.';

  @override
  String get repeatNone => 'Не повторювати';

  @override
  String get repeatWeekends => 'У вихідні';

  @override
  String get repeatWeekly => 'Щотижня';

  @override
  String get repeatMonthly => 'Щомісяця';

  @override
  String get repeatYearly => 'Щороку';

  @override
  String get repeatCustom => 'Власний розклад';

  @override
  String get repeatCustomHint => 'Інтервал, дні тижня або місяця';

  @override
  String get repeatApply => 'Застосувати';

  @override
  String get repeatEnd => 'Завершення';

  @override
  String get repeatNever => 'Ніколи';

  @override
  String get repeatUnlimited => 'Без кінцевої дати';

  @override
  String get repeatUntil => 'У певну дату';

  @override
  String get repeatCount => 'За кількістю';

  @override
  String get repeatCountHint => 'Кожен повтор рахується окремо.';

  @override
  String get repeatInclusive => 'Включно з цією датою';

  @override
  String get repeatEndTitle => 'Коли завершити повторення?';

  @override
  String get repeatDays => 'Дні';

  @override
  String get repeatWeeks => 'Тижні';

  @override
  String get repeatMonths => 'Місяці';

  @override
  String get repeatYears => 'Роки';

  @override
  String get repeatDayUnit => 'дн.';

  @override
  String get repeatWeekUnit => 'тиж.';

  @override
  String get repeatMonthUnit => 'міс.';

  @override
  String get repeatYearUnit => 'р.';

  @override
  String get repeatEvery => 'Інтервал повторення';

  @override
  String get repeatOnDays => 'Дні тижня';

  @override
  String get repeatByDate => 'За числом';

  @override
  String get repeatByWeekday => 'За днем тижня';

  @override
  String get repeatOrdinal => 'Тиждень місяця';

  @override
  String get repeatFirst => 'Перший';

  @override
  String get repeatSecond => 'Другий';

  @override
  String get repeatThird => 'Третій';

  @override
  String get repeatFourth => 'Четвертий';

  @override
  String get repeatLast => 'Останній';

  @override
  String get repeatDayOfMonth => 'День місяця';

  @override
  String get repeatSchedule => 'Розклад';

  @override
  String get repeatNoDates =>
      'Жодна дата не відповідає розкладу. Зміни правило або дату завершення.';

  @override
  String get repeatMonday => 'Тиждень починається в понеділок.';

  @override
  String get repeatUpcoming => 'Найближчі дати';

  @override
  String get repeatShortMonth =>
      'Якщо обраного числа немає, задача припаде на останній день місяця. Обране число в розкладі не зміниться.';

  @override
  String repeatEveryDays(String value) {
    return 'Раз на $value дн.';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Раз на $value тиж.';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Раз на $value міс.';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Раз на $value р.';
  }

  @override
  String repeatOnDate(String value) {
    return '$value-го числа';
  }

  @override
  String repeatUpTo(String value) {
    return 'До $value включно';
  }

  @override
  String repeatAfter(String value) {
    return 'Після $value повт.';
  }

  @override
  String get stats => 'Статистика';

  @override
  String get apps => 'Застосунки';

  @override
  String get usageDevices => 'За пристроями';

  @override
  String get usagePhone => 'Телефон';

  @override
  String get usageComputer => 'Комп’ютер';

  @override
  String get usageSum => 'Сума часу пристроїв';

  @override
  String get usageSumHint =>
      'Одночасне використання враховано окремо. Ліміти діють на кожному пристрої незалежно.';

  @override
  String get usageShare => 'Ділитися підсумками';

  @override
  String get usageShareHint =>
      'Тільки час за день і тип пристрою. Без назв програм. Вимкнення прибере підсумки після обміну.';

  @override
  String get usageManual => 'Ввести час за день';

  @override
  String get usageManualSource => 'Введено вручну';

  @override
  String get usageAppleHint =>
      'Apple показує екранний час лише в системному звіті. Щоб побачити час iPhone на комп’ютері, введи підсумок за день вручну.';

  @override
  String get usageWaiting => 'Увімкни обмін підсумками на обох пристроях.';

  @override
  String get usageNoSource => 'Пристрій не передав даних за цей період.';

  @override
  String get usageUpdated => 'Оновлено';

  @override
  String get usageInvalid => 'Вкажи час від 0 до 24 годин.';

  @override
  String get usageNotConnected =>
      'Для обміну під’єднай пристрої до синхронізації Denoti.';

  @override
  String get usageUpgrade =>
      'Для обміну потрібна підтримка на сервері й обох пристроях.';

  @override
  String get usagePartial => 'Враховано лише дні з даними.';

  @override
  String get usageClear => 'Прибрати час за день';

  @override
  String get usageDeviceLocal => 'Цей пристрій';

  @override
  String get usageAutomatic => 'Автоматично';

  @override
  String get usageOff => 'Облік часу вимкнений';

  @override
  String get appTimeTitle => 'Час у застосунках';

  @override
  String get appTimeEmpty => 'Даних за цей період ще немає';

  @override
  String get appTimeUnavailable =>
      'Автоматичний облік у цій версії недоступний.';

  @override
  String get appTimePermission => 'Дозволити облік часу?';

  @override
  String get appTimeConsent =>
      'Надай Denoti доступ до екранного часу. Дозвіл можна відкликати в системних налаштуваннях.';

  @override
  String get appTimeAndroidConsent =>
      'У налаштуваннях Android надай Denoti доступ до статистики використання. Дані про окремі програми залишаються на пристрої. Ділитися підсумком за день можна лише за твоєю згодою.';

  @override
  String get appTimeAndroidSettings => 'Відкрити налаштування';

  @override
  String get appTimeAndroidAlerts =>
      'Застосунок залишиться доступним. Android може доставити сповіщення із затримкою.';

  @override
  String get appTimeAndroidTask =>
      'У звіті враховується весь час у застосунку. Таймер задачі працює окремо.';

  @override
  String get appTimeAllow => 'Надати доступ';

  @override
  String get appTimeDenied =>
      'Доступ до екранного часу вимкнено. Перевір системні налаштування.';

  @override
  String get appTimeCheck => 'Перевірити доступ';

  @override
  String get appTimeAppleGuide =>
      'У «Параметрах» відкрий «Екранний час» і ввімкни «Активність у програмах і на вебсайтах». Там можна переглянути звіт, навіть коли Denoti закрито.';

  @override
  String get appTimePrivacy => 'Denoti не читає вміст екрана.';

  @override
  String get appTimeTracking => 'Облік часу';

  @override
  String get appTimeTrackingHint =>
      'Після ввімкнення Denoti рахує час в активній програмі, поки працює на Mac. Дані про окремі програми залишаються на пристрої. Ділитися підсумком за день можна лише за твоєю згодою.';

  @override
  String get appTimeDesktopHint =>
      'Поки Denoti запущена, вона рахує час в активній програмі. Дані про окремі програми залишаються на пристрої. Ділитися підсумком за день можна лише за твоєю згодою.';

  @override
  String get appTimeWayland =>
      'У цьому сеансі Wayland Denoti не може визначити активну програму. Можна користуватися таймером задач або перейти до сеансу X11.';

  @override
  String get appTimeIdle =>
      'Облік призупиняється після 5 хвилин бездіяльності.';

  @override
  String get appTimeWaiting =>
      'Відкрий іншу програму на кілька секунд, потім повернися сюди.';

  @override
  String get appTimeError => 'Не вдалося оновити облік часу. Спробуй ще раз.';

  @override
  String get appTimeManual =>
      'Щоб відстежувати час вручну, запусти таймер у задачі.';

  @override
  String get appTimeTasks => 'Перейти до задач';

  @override
  String get appTimeLink => 'Зв’язок із щоденником';

  @override
  String get appTimeByArea => 'За сферами';

  @override
  String get appTimeUnlinked => 'Без прив’язки';

  @override
  String get appTimeAutomatic => 'Весь час застосунку належить вибраній сфері.';

  @override
  String get appTimeDuringTask =>
      'Зараховується лише час у застосунку, коли працює таймер вибраної задачі або її підзадачі. Сам таймер не змінюється.';

  @override
  String get appTimeSelectApps => 'Вибрати застосунки';

  @override
  String get appTimeFilterHint =>
      'Вибери окремі застосунки без категорій і сайтів. Звіт показує весь їхній час окремо від таймера.';

  @override
  String get appTimeNoTask => 'Без задачі';

  @override
  String get appTimeLinkError =>
      'Не вдалося змінити прив’язку. Спробуй ще раз.';

  @override
  String get appTimeAllApps => 'Усі застосунки';

  @override
  String get appRules => 'Спільні правила';

  @override
  String get appRuleName => 'Назва правила';

  @override
  String get appRuleCreate => 'Створити спільне правило';

  @override
  String get appRuleUse => 'Застосувати правило';

  @override
  String get appRulesHint =>
      'Назва правила, ліміт, нагадування й прив’язка синхронізуються між перевіреними пристроями. Програму вибери окремо на кожному пристрої. Час і блокування залишаються локальними.';

  @override
  String get appRuleStop => 'Від’єднати програму';

  @override
  String get appRuleStopHint =>
      'Поточні налаштування залишаться на цьому пристрої.';

  @override
  String get appRuleDelete => 'Видалити правило на всіх пристроях?';

  @override
  String get appRulePending => 'Переглянути зміни';

  @override
  String get appRulesUpdate =>
      'Для обміну правилами онови Denoti на обох пристроях і сервері.';

  @override
  String get appRulesOffline =>
      'Увімкни синхронізацію щоденника, щоб ділитися правилами.';

  @override
  String get appRulePrivate =>
      'Цю прив’язку не можна передати на інші пристрої.';

  @override
  String get appLimits => 'Ліміти часу';

  @override
  String get appLimit => 'Ліміт часу';

  @override
  String get appLimitAdd => 'Додати ліміт';

  @override
  String get appLimitRemove => 'Видалити ліміт';

  @override
  String get appLimitDaily => 'На день';

  @override
  String get appLimitWeekly => 'На тиждень';

  @override
  String get appLimitMonthly => 'На місяць';

  @override
  String get appLimitCustom => 'Власний період';

  @override
  String get appLimitGoal => 'Ціль на період';

  @override
  String get appLimitLeft => 'Залишилося';

  @override
  String get appLimitReached => 'Ліміт вичерпано';

  @override
  String get appLimitOver => 'Перевищення';

  @override
  String get appLimitUpcoming => 'Ще не почався';

  @override
  String get appLimitEnded => 'Період завершено';

  @override
  String get appLimitUsed => 'Використано';

  @override
  String get appLimitHint =>
      'Ліміт показує використаний час за період. Застосунок залишиться доступним.';

  @override
  String get appLimitSelect => 'Вибери один застосунок без категорій і сайтів.';

  @override
  String get appLimitError => 'Не вдалося оновити ліміти. Спробуй ще раз.';

  @override
  String get appLimitMax => 'Максимум';

  @override
  String get appLimitAtEnd => 'Коли ліміт вичерпано';

  @override
  String get appLimitNotifyHint =>
      'Сповістимо, коли час закінчиться. Можеш також отримати попередження заздалегідь.';

  @override
  String appLimitWarning(int minutes) {
    return 'До ліміту залишилося $minutes хв.';
  }

  @override
  String get appLimitRestrict => 'Обмежити доступ';

  @override
  String get appLimitRestricted => 'Доступ обмежено';

  @override
  String appLimitRestore(String date) {
    return 'Доступ відновиться $date о 00:00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Коли час вийде, «Екранний час» заблокує доступ до застосунку.';

  @override
  String get appLimitAlertsOnly => 'Лише сповіщення';

  @override
  String get appLimitRestrictError =>
      'Не вдалося налаштувати обмеження. Перевір доступ до екранного часу й спробуй ще раз.';

  @override
  String get appLimitGoalHint =>
      'Для періодів понад 7 днів на цьому пристрої можна лише переглядати час використання. Сповіщення й блокування недоступні.';

  @override
  String get appLimitMonitorError =>
      'Не вдалося ввімкнути сповіщення для цього ліміту. Спробуй вимкнути інший ліміт або змінити період.';

  @override
  String get settings => 'Налаштування';

  @override
  String get settingsJournal => 'Мій щоденник';

  @override
  String get settingsData => 'Мої дані';

  @override
  String get settingsOffline => 'Працює без інтернету';

  @override
  String get settingsOn => 'Увімкнено';

  @override
  String get settingsOff => 'Вимкнено';

  @override
  String get settingsVisibleAreas => 'У щоденнику';

  @override
  String get settingsCustomSounds => 'Змінені звуки';

  @override
  String get settingsSystemSounds => 'Системні звуки';

  @override
  String get settingsSync => 'Синхронізація';

  @override
  String get settingsSoon => 'Згодом';

  @override
  String get settingsFree => 'Безкоштовно';

  @override
  String get settingsNow => 'Зараз';

  @override
  String get settingsPrice => '\$5 на місяць';

  @override
  String get settingsPhone => 'На телефоні';

  @override
  String get settingsMac => 'На Mac';

  @override
  String get settingsSyncInfo =>
      'Коли відкриваєш Denoti, зміни надходять автоматично, навіть якщо інший пристрій офлайн.';

  @override
  String get protectTitle => 'Захист застосунку';

  @override
  String get protectEnabled => 'Щоденник захищено';

  @override
  String get protectDisabled => 'Доступ без пароля';

  @override
  String get protectIntro =>
      'Створи пароль для входу в щоденник на цьому пристрої.';

  @override
  String get protectLocal => 'Пароль діє на цьому пристрої.';

  @override
  String get protectUnlocking => 'Розблокування';

  @override
  String get protectAppPassword => 'Пароль застосунку';

  @override
  String get protectPassword => 'Пароль';

  @override
  String get protectCreate => 'Створити пароль';

  @override
  String get protectChange => 'Змінити пароль';

  @override
  String get protectDisable => 'Вимкнути захист';

  @override
  String get protectDisableHint =>
      'Після вимкнення щоденник відкриватиметься без пароля.';

  @override
  String get protectBioHint => 'Замість введення пароля';

  @override
  String get protectBioUnavailable =>
      'Біометрія недоступна. Скористайся паролем.';

  @override
  String get protectBioReason => 'Підтвердь доступ до щоденника Denoti.';

  @override
  String get protectConfirm => 'Підтвердь доступ';

  @override
  String get protectAuto => 'Автоблокування';

  @override
  String get protectWhen => 'Коли блокувати після виходу із застосунку?';

  @override
  String get protectNow => 'Одразу';

  @override
  String get protectOne => 'Через 1 хвилину';

  @override
  String get protectFive => 'Через 5 хвилин';

  @override
  String get protectLock => 'Заблокувати зараз';

  @override
  String get protectNew => 'Новий пароль';

  @override
  String get protectHeading => 'Пароль для щоденника';

  @override
  String get protectCurrent => 'Поточний пароль';

  @override
  String get protectRepeat => 'Повтори пароль';

  @override
  String get protectMinimum => 'Щонайменше 8 символів';

  @override
  String get protectMatches => 'Паролі збігаються';

  @override
  String get protectMismatch => 'Паролі не збігаються';

  @override
  String get protectSave => 'Зберегти пароль';

  @override
  String get protectSaved => 'Пароль збережено';

  @override
  String get protectChanged => 'Пароль змінено';

  @override
  String get protectNext => 'Під час наступного входу введи новий пароль.';

  @override
  String get protectCheck => 'Перевір блокування';

  @override
  String get protectCheckHint =>
      'Заблокуй щоденник зараз, щоб побачити екран входу.';

  @override
  String get protectLocked => 'Щоденник заблоковано';

  @override
  String get protectEnter => 'Введи пароль застосунку.';

  @override
  String get protectOpen => 'Відкрити щоденник';

  @override
  String get protectInvalid => 'Неправильний пароль. Спробуй ще раз.';

  @override
  String get protectWait =>
      'Забагато спроб. Зачекай кілька хвилин або віднови доступ.';

  @override
  String get protectForgot => 'Не пам’ятаєш пароль?';

  @override
  String get protectRecover => 'Відновити доступ';

  @override
  String get protectRecoveryHint =>
      'Пароль можна скинути через системну перевірку. Це зможе зробити кожен, хто знає код або пароль пристрою.';

  @override
  String get protectRecoveryReason =>
      'Підтвердь особу для скидання пароля Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Не вдалося підтвердити особу. Перевір налаштування захисту пристрою.';

  @override
  String get protectError => 'Не вдалося перевірити захист. Спробуй ще раз.';

  @override
  String get protectShow => 'Показати пароль';

  @override
  String get protectHide => 'Сховати пароль';

  @override
  String get protectBiometrics => 'Біометрія';

  @override
  String protectBiometricLogin(String method) {
    return 'Вхід із $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Введи пароль застосунку або скористайся $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'Під час наступного входу введи новий пароль або скористайся $method.';
  }

  @override
  String get myDay => 'Мій день';

  @override
  String get today => 'Сьогодні';

  @override
  String get yesterday => 'Учора';

  @override
  String get moodTitle => 'Як минув день?';

  @override
  String get mood1 => 'Дуже погано';

  @override
  String get mood2 => 'Погано';

  @override
  String get mood3 => 'Спокійно';

  @override
  String get mood4 => 'Добре';

  @override
  String get mood5 => 'Чудово';

  @override
  String get note => 'Моя нотатка';

  @override
  String get noteHint => 'Що запам’яталося за день?';

  @override
  String get save => 'Зберегти';

  @override
  String get saveError => 'Не вдалося зберегти запис. Спробуй ще раз.';

  @override
  String get readError =>
      'Не вдалося прочитати записи. Дані залишаються на пристрої.';

  @override
  String get retry => 'Спробувати ще раз';

  @override
  String get themeTitle => 'Тема оформлення';

  @override
  String get themeLocalOnly => 'Тема лише на цьому пристрої';

  @override
  String get themeLocalHint => 'Вимкни, щоб повернути останню тему акаунта.';

  @override
  String get themeSharedHint =>
      'Зараз тема спільна. Якщо ввімкнути, тут залишиться поточна тема.';

  @override
  String get themeOrbit => 'Орбіта';

  @override
  String get themePorcelain => 'Порцеляна';

  @override
  String get themeShchedryk => 'Щедрик';

  @override
  String get themeAfterglow => 'Післясвітло';

  @override
  String get themeMatcha => 'Матча';

  @override
  String get themeStandard => 'Основні';

  @override
  String get themeHoliday => 'Святкові';

  @override
  String themeBase(String name) {
    return 'Основна тема · $name';
  }

  @override
  String themeActive(String name) {
    return 'Зараз · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date повернеться «$name»';
  }

  @override
  String themeUntil(String date) {
    return 'До $date включно';
  }

  @override
  String get holidayEnabled => 'Змінювати тему у свята';

  @override
  String get holidayHint => 'За 7 днів до свята й 7 днів після';

  @override
  String get holidayCalendar => 'Календар свят';

  @override
  String get holidayAutomatic => 'Автоматично';

  @override
  String get holidayInternational => 'Міжнародні свята';

  @override
  String holidayDeviceRegion(String name) {
    return 'Регіон пристрою · $name';
  }

  @override
  String get holidayLanguageHint => 'Мова застосунку не зміниться';

  @override
  String get holidayRegionSearch => 'Країна або регіон';

  @override
  String get holidayRegions => 'Країни й регіони';

  @override
  String get holidayNow => 'Зараз';

  @override
  String get holidayUpNext => 'Наступна тема';

  @override
  String holidayFrom(String date, String name) {
    return 'З $date — $name';
  }

  @override
  String get holidayPreview => 'Перегляд';

  @override
  String get holidayPreviewAction => 'Переглянути тему';

  @override
  String get holidayPreviewTitle => 'Перегляд тем';

  @override
  String get holidayBrowse => 'Усі свята';

  @override
  String get holidayCatalog => 'Святкові теми';

  @override
  String get holidayPreviewHint => 'Перегляд не змінює основну тему';

  @override
  String get holidaySearch => 'Назва свята';

  @override
  String get holidayEndPreview => 'Завершити перегляд';

  @override
  String get holidayDisable => 'Вимкнути святкові теми';

  @override
  String get holidayEmpty => 'Святкових тем поки немає';

  @override
  String get holidayEmptyHint =>
      'Коли з’являться перші теми, тут можна буде увімкнути автоматичну зміну.';

  @override
  String get holidayBackToStandard => 'До основних тем';

  @override
  String get holidayNoResults => 'Нічого не знайдено';

  @override
  String get holidayNoUpcoming => 'Немає запланованих змін';

  @override
  String get holidayLocalHint => 'Календар і теми збережено тут';

  @override
  String get holidaySharedHint =>
      'Теми й календар свят синхронізуються між сумісними пристроями';

  @override
  String get holidayNewYear => 'Новий рік';

  @override
  String get holidayChristmas => 'Різдво';

  @override
  String get holidayEaster => 'Великдень';

  @override
  String get holidayValentinesDay => 'День закоханих';

  @override
  String get holidayHalloween => 'Гелловін';

  @override
  String get holidayLabourDay => 'День праці';

  @override
  String get holidayPolandConstitution => 'День Конституції Польщі';

  @override
  String get holidayVyshyvanka => 'День вишиванки';

  @override
  String get holidayUkraineConstitution => 'День Конституції України';

  @override
  String get holidayUkraineIndependence => 'День Незалежності України';

  @override
  String get holidaySaintNicholas => 'День святого Миколая';

  @override
  String get holidaySpringFestival => 'Свято весни';

  @override
  String get holidaySeollal => 'Соллаль';

  @override
  String get holidayTet => 'Тет';

  @override
  String get holidaySongkran => 'Сонгкран';

  @override
  String get holidayEidAlFitr => 'Ід аль-Фітр';

  @override
  String get holidayEidAlAdha => 'Ід аль-Адха';

  @override
  String get holidayDiwali => 'Дівалі';

  @override
  String get holidayHoli => 'Холі';

  @override
  String get holidayThanksgiving => 'День подяки';

  @override
  String get holidayCanadaDay => 'День Канади';

  @override
  String get holidayUsIndependence => 'День незалежності США';

  @override
  String get holidayQuebecNationalDay => 'Національне свято Квебеку';

  @override
  String get holidayBastilleDay => 'Національне свято Франції';

  @override
  String get holidayKingsDay => 'День короля';

  @override
  String get holidayBelgiumNationalDay => 'Національне свято Бельгії';

  @override
  String get holidayGermanUnity => 'День німецької єдності';

  @override
  String get holidayPolandIndependence => 'День незалежності Польщі';

  @override
  String get holidayItalyRepublic => 'День Республіки в Італії';

  @override
  String get holidayFerragosto => 'Феррагосто';

  @override
  String get holidayThreeKings => 'День трьох королів';

  @override
  String get holidaySpainNationalDay => 'Національне свято Іспанії';

  @override
  String get holidayPortugalFreedom => 'День свободи';

  @override
  String get holidayPortugalDay => 'День Португалії';

  @override
  String get holidayBrazilCarnival => 'Карнавал у Бразилії';

  @override
  String get holidayBrazilIndependence => 'День незалежності Бразилії';

  @override
  String get holidayMexicoIndependence => 'День незалежності Мексики';

  @override
  String get holidayDayOfTheDead => 'День мертвих';

  @override
  String get holidayLanternFestival => 'Свято ліхтарів';

  @override
  String get holidayDragonBoat => 'Свято човнів-драконів';

  @override
  String get holidayMidAutumn => 'Свято середини осені';

  @override
  String get holidayChuseok => 'Чхусок';

  @override
  String get holidayGreeneryDay => 'День зелені';

  @override
  String get holidayChildrensDay => 'День дітей';

  @override
  String get holidayMarineDay => 'День моря';

  @override
  String get holidayMountainDay => 'День гір';

  @override
  String get holidayHangulDay => 'День хангиля';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'День незалежності В’єтнаму';

  @override
  String get holidayLoyKrathong => 'Лой Кратонг';

  @override
  String get holidayIndiaRepublic => 'День Республіки Індії';

  @override
  String get holidayIndiaIndependence => 'День незалежності Індії';

  @override
  String get holidayDurgaPuja => 'Дурґа-пуджа';

  @override
  String get holidayBengaliNewYear => 'Бенгальський Новий рік';

  @override
  String get holidayNyepi => 'Ньєпі';

  @override
  String get holidayWaisak => 'Весак';

  @override
  String get holidayIndonesiaIndependence => 'День незалежності Індонезії';

  @override
  String get holidayBangladeshIndependence => 'День незалежності Бангладеш';

  @override
  String get holidayUaeUnion => 'День Союзу ОАЕ';

  @override
  String get holidayShamElNessim => 'Шам-ель-Нессім';

  @override
  String get holidayTurkeyChildren => 'День національного суверенітету й дітей';

  @override
  String get holidayTurkeyRepublic => 'День Республіки Туреччини';

  @override
  String get holidaySaintDavid => 'День святого Давида';

  @override
  String get holidaySaintGeorge => 'День святого Георгія';

  @override
  String get holidayWomensDay => 'Міжнародний жіночий день';

  @override
  String get holidaySaintPatrick => 'День святого Патрика';

  @override
  String get holidayAprilFools => 'День сміху';

  @override
  String get holidayInternationalCatDay => 'Міжнародний день котів';

  @override
  String get holidayInternationalDogDay => 'Міжнародний день собак';

  @override
  String get holidayWorldTourismDay => 'Всесвітній день туризму';

  @override
  String get holidayInternationalCoffeeDay => 'Міжнародний день кави';

  @override
  String get holidayInternationalMusicDay => 'Міжнародний день музики';

  @override
  String get holidayWorldSmileDay => 'Всесвітній день усмішки';

  @override
  String get holidayWorldAnimalDay => 'Всесвітній день тварин';

  @override
  String get holidayWorldKindnessDay => 'Всесвітній день доброти';

  @override
  String get holidayInternationalMensDay => 'Міжнародний чоловічий день';

  @override
  String get holidayInternationalHappinessDay => 'Міжнародний день щастя';

  @override
  String get holidayWorldHealthDay => 'Всесвітній день здоров’я';

  @override
  String get holidayEarthDay => 'День Землі';

  @override
  String get holidayWorldBookDay => 'Всесвітній день книги';

  @override
  String get holidayMothersDay => 'День матері';

  @override
  String get holidayInternationalFamilyDay => 'Міжнародний день сім’ї';

  @override
  String get holidayWorldOceansDay => 'Всесвітній день океанів';

  @override
  String get holidayFathersDay => 'День батька';

  @override
  String get holidayInternationalYogaDay => 'Міжнародний день йоги';

  @override
  String get holidayInternationalFriendshipDay => 'Міжнародний день дружби';

  @override
  String get holidayInternationalPeaceDay => 'Міжнародний день миру';

  @override
  String get holidayWorldMentalHealthDay =>
      'Всесвітній день психічного здоров’я';

  @override
  String get holidayWorldChildrensDay => 'Всесвітній день дитини';

  @override
  String get holidayWorldMeditationDay => 'Всесвітній день медитації';

  @override
  String get holidayUkraineUnity => 'День Соборності України';

  @override
  String get holidayUkraineTrinity => 'Трійця';

  @override
  String get holidayIvanKupala => 'Івана Купала';

  @override
  String get holidayUkraineStatehood => 'День Української Державності';

  @override
  String get holidayUkraineFlag => 'День Державного Прапора України';

  @override
  String get holidayUkraineDefenders => 'День захисників і захисниць України';

  @override
  String get holidayUkraineArmedForces => 'День Збройних Сил України';

  @override
  String get holidayBirthday => 'День народження';

  @override
  String get holidayBirthdaySet => 'Вказати дату';

  @override
  String get holidayBirthdayHint =>
      'Зберігаємо лише день і місяць. Тема з’явиться на цьому пристрої тільки в день народження.';

  @override
  String get holidayBirthdayRemove => 'Прибрати дату';

  @override
  String get language => 'Мова';

  @override
  String get systemLanguage => 'Мова системи';

  @override
  String get languageSyncHint =>
      'Мова синхронізується в межах акаунта. З опцією «Мова системи» кожен пристрій використовує власну мову.';

  @override
  String get searchLanguage => 'Знайти мову';

  @override
  String get noResults => 'Мову не знайдено';

  @override
  String get preferences => 'Уподобання';

  @override
  String get localOnly => 'Тільки на цьому пристрої';

  @override
  String get monthEmpty => 'Цього місяця записів ще немає';

  @override
  String get weekEmpty => 'Додай перший запис, щоб побачити статистику.';

  @override
  String get entries => 'Записи';

  @override
  String get lastWeek => 'Останні 7 днів';

  @override
  String get averageMood => 'Середній настрій';

  @override
  String get mood => 'Настрій';

  @override
  String get notes => 'Нотатки';

  @override
  String get noEntry => 'За цей день немає запису';

  @override
  String get editDay => 'Відкрити в розділі «День»';

  @override
  String get statsAllTime => 'Увесь час';

  @override
  String get statsCustomDates => 'Свої дати';

  @override
  String get statsEmptyRange => 'За ці дати даних немає';

  @override
  String get statsCompare => 'Порівняти з попереднім періодом';

  @override
  String get statsReset => 'Скинути';

  @override
  String get statsAreas => 'Сфери';

  @override
  String get statsMyAi => 'Мій ШІ';

  @override
  String get statsCards => 'Налаштувати показники';

  @override
  String get statsByArea => 'Показники за сферами';

  @override
  String get statsCompletedDaily => 'Виконано за днями';

  @override
  String get statsRemaining => 'Залишилося';

  @override
  String get statsMultiHint =>
      'Торкнися назви, щоб вибрати одну сферу. Для кількох постав позначки.';

  @override
  String get statsSeparate => 'Фокус і час таймерів рахуємо окремо.';

  @override
  String get statsLow => 'Найменше';

  @override
  String get statsHigh => 'Найбільше';

  @override
  String get statsDaily => 'За днями';

  @override
  String get statsSavedTimers => 'Збережений час таймерів';

  @override
  String get statsTimerHint =>
      'Після виконання задачі таймери стають на паузу, а відпрацьований час зберігається.';

  @override
  String get statsShortGoals => 'Цілі';

  @override
  String get statsShortFocus => 'Фокус';

  @override
  String get statsShortMeetings => 'Зустрічі';

  @override
  String get statsAiIntro =>
      'Обери період, сфери й показники. Скопіюй звіт із запитом і встав у чат зі своїм ШІ.';

  @override
  String get statsAiPrompt =>
      'Це звіт із мого щоденника Denoti. Відповідай українською. Спирайся лише на наведені дані. Якщо є запитання, спочатку дай на нього відповідь. Знайди закономірності, порівняй періоди, якщо їх кілька, і запропонуй два конкретні кроки. Вкажи, де даних замало. Не вважай пропуски нулями.';

  @override
  String get statsAiNoteCount => 'Кількість нотаток';

  @override
  String get statsAiDaysWithData => 'Лише дні з даними';

  @override
  String get statsAiWeeklyGoals => 'Тижневі цілі';

  @override
  String get statsAiSummary => 'Підсумок';

  @override
  String get statsAiMetrics => 'Що додати';

  @override
  String get statsAiQuestion => 'Запитання для ШІ';

  @override
  String get statsAiTemplates => 'Шаблони запитань';

  @override
  String get statsAiPatterns => 'Знайди закономірності';

  @override
  String get statsAiCompare => 'Порівняй періоди';

  @override
  String get statsAiPlan => 'Запропонуй план';

  @override
  String get statsAiNoQuestion => 'Без запитання';

  @override
  String get statsAiExcluded => 'До звіту не входять';

  @override
  String get statsAiPrivate =>
      'Тексти записів і нотаток, вкладення, назви задач і власних сфер, дані приватних трекерів та Apple Health, екранний час і події календаря. Зі «Стосунків» до звіту входять лише оцінки сердечками.';

  @override
  String get statsAiOpen => 'Переглянути звіт';

  @override
  String get statsAiPreview => 'Попередній перегляд';

  @override
  String get statsAiMissing => '—  Немає значення за цей день';

  @override
  String get statsAiSelect => 'Вибери хоча б один показник';

  @override
  String get statsAiNoData => 'Немає даних для звіту';

  @override
  String get statsAiCopied => 'Звіт скопійовано';

  @override
  String get statsAiFailed => 'Не вдалося передати звіт. Спробуй інший спосіб.';

  @override
  String get statsOverview => 'Огляд';

  @override
  String get calendarAll => 'Усі сфери';

  @override
  String get calendarDots => 'Крапки';

  @override
  String get calendarScores => 'Оцінки';

  @override
  String get calendarFaces => 'Смайли';

  @override
  String get calendarFilter => 'Сфера';

  @override
  String get calendarFilterHint => 'Що показувати під датами?';

  @override
  String get calendarMood => 'Настрій дня';

  @override
  String get calendarUnrated => 'Без оцінки';

  @override
  String get calendarAreaEmpty => 'За цей день у цій сфері немає запису';

  @override
  String get calendarDotsHint => 'Крапка означає день із записом.';

  @override
  String get calendarHeartHint => 'Серце показує оцінку за день.';

  @override
  String get calendarAreaScore => 'Оцінка сфери';

  @override
  String get calendarDayDetails => 'Запис за день';

  @override
  String get previousMonth => 'Попередній місяць';

  @override
  String get nextMonth => 'Наступний місяць';

  @override
  String get dataInfo => 'Твій щоденник';

  @override
  String get recentEntries => 'Останні записи';

  @override
  String get back => 'Назад';

  @override
  String get noMood => 'Настрій не вказано';

  @override
  String get editLanguage => 'Змінити мову';

  @override
  String get migrationWarning =>
      'Деякі старі записи не вдалося імпортувати. Оригінали залишилися на пристрої.';

  @override
  String get done => 'Готово';

  @override
  String get areas => 'Сфери дня';

  @override
  String get manageAreas => 'Налаштувати сфери';

  @override
  String get manage => 'Налаштувати';

  @override
  String get addArea => 'Додати сферу';

  @override
  String get editArea => 'Редагувати сферу';

  @override
  String get areaName => 'Назва';

  @override
  String get areaExample => 'Наприклад, читання';

  @override
  String get areaScale => 'Шкала оцінювання';

  @override
  String get faces => 'Смайлики';

  @override
  String get points => 'Бали 1–5';

  @override
  String get hearts => 'Серця';

  @override
  String get heartLow => 'Складно';

  @override
  String get heartHigh => 'Разом';

  @override
  String get scaleHint =>
      'Нова шкала діятиме для нових оцінок. Попередні збережуться у вихідному форматі.';

  @override
  String get metricName => 'Додаткове числове поле';

  @override
  String get metricExample => 'Наприклад, сторінки';

  @override
  String get unit => 'Одиниця виміру';

  @override
  String get showInJournal => 'Показувати у щоденнику';

  @override
  String get saveArea => 'Зберегти сферу';

  @override
  String get emptyName => 'Введи назву';

  @override
  String get duplicateName => 'Сфера з такою назвою вже є';

  @override
  String get hidden => 'Приховано';

  @override
  String get moveUp => 'Вище';

  @override
  String get moveDown => 'Нижче';

  @override
  String get work => 'Робота';

  @override
  String get sport => 'Спорт';

  @override
  String get love => 'Стосунки';

  @override
  String get sleep => 'Сон';

  @override
  String get duration => 'Тривалість';

  @override
  String get minutes => 'хв';

  @override
  String get hours => 'год';

  @override
  String get walk => 'Прогулянка';

  @override
  String get draft => 'Чернетка';

  @override
  String get savedState => 'Збережено';

  @override
  String get dayEdit => 'Редагувати';

  @override
  String get dayDiscard => 'Відкинути зміни';

  @override
  String get dayDiscardTitle => 'Відкинути чернетку?';

  @override
  String get dayDiscardHint =>
      'Незбережені зміни за цей день буде втрачено. Збережений запис залишиться.';

  @override
  String get dayDelete => 'Видалити запис';

  @override
  String dayDeleteTitle(String date) {
    return 'Видалити запис за $date?';
  }

  @override
  String get dayDeleteHint =>
      'Настрій, текст запису, оцінки й нотатки сфер та чернетку за цей день буде видалено. Прив’язані нотатки й історія трекерів збережуться. Цю дію не можна скасувати.';

  @override
  String get dayDeleted => 'Запис видалено';

  @override
  String get dayDraftError => 'Не вдалося зберегти чернетку на пристрої.';

  @override
  String get dayInvalidFields => 'Перевір значення в полях сфер';

  @override
  String get dayDeleteError => 'Не вдалося видалити запис. Спробуй ще раз.';

  @override
  String get dayActions => 'Дії із записом';

  @override
  String get dayReadOnly => 'Лише перегляд';

  @override
  String get dayOlderDrafts => 'Попередні чернетки';

  @override
  String get dayReadOnlyHint =>
      'Редагувати можна сьогоднішній день і п’ять попередніх.';

  @override
  String get dayGoalAdd => 'Додати ціль';

  @override
  String get dayGoalHint => 'Наприклад, гуляти тричі на тиждень.';

  @override
  String get dayGoalWalk => 'Більше гуляти';

  @override
  String get dayGoalWork => 'Нотатка про роботу';

  @override
  String get dayGoalFrequency => 'Днів на тиждень';

  @override
  String get dayGoalMinutes => 'Мінімум на прогулянку';

  @override
  String get dayGoalSave => 'Зберегти ціль';

  @override
  String get dayGoalEdit => 'Редагувати ціль';

  @override
  String get dayGoalRemove => 'Видалити ціль';

  @override
  String get dayGoalRule =>
      'Зараховуються лише збережені записи за цей тиждень.';

  @override
  String get dayGoalError => 'Не вдалося оновити ціль. Спробуй ще раз.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count із $target';
  }

  @override
  String get dayGoalWeek => 'Ціль на тиждень';

  @override
  String get areaNote => 'Нотатка';

  @override
  String get invalidNumber => 'Введи ціле число';

  @override
  String get manageHint =>
      'Торкнися сфери, щоб її змінити. Щоб змінити порядок, перетягни сферу за маркер.';

  @override
  String get removeArea => 'Видалити сферу';

  @override
  String get removeAreaHint =>
      'Попередні записи збережуться. Повернути сферу можна через «Додати сферу».';

  @override
  String get removeCycleHint => 'Нагадування про цикл також вимкнуться.';

  @override
  String get removeLoveHint => 'Лічильник вимкнеться.';

  @override
  String get dragArea => 'Перетягни, щоб змінити порядок';

  @override
  String get areaTemplates => 'Готові сфери';

  @override
  String get restoreArea => 'Відновити сферу';

  @override
  String get customArea => 'Власна сфера';

  @override
  String get removedAreas => 'Видалені сфери';

  @override
  String get activeArea => 'Уже додано';

  @override
  String get enableArea => 'Додати в щоденник';

  @override
  String get privateTrackers => 'Трекери';

  @override
  String get privacyHint =>
      'За увімкненої синхронізації налаштування й щоденні значення лічильника передаються між перевіреними пристроями. Дані циклу залишаються на цьому пристрої.';

  @override
  String get emojiCounter => 'Лічильник';

  @override
  String get counterHint => 'Вибери емоджі для позначок у сфері «Стосунки».';

  @override
  String get counterStats => 'Історія лічильника';

  @override
  String get counterUp => 'Додати один';

  @override
  String get counterDown => 'Відняти один';

  @override
  String get activeDays => 'Активні дні';

  @override
  String get totalCount => 'Усього';

  @override
  String get week => 'Тиждень';

  @override
  String get month => 'Місяць';

  @override
  String get year => 'Рік';

  @override
  String get withEvents => 'Дні з подіями';

  @override
  String get withoutEvents => 'Інші дні із записами';

  @override
  String get noEvents => 'За цей період немає збережених подій';

  @override
  String get cycle => 'Цикл';

  @override
  String get cycleDay => 'День циклу';

  @override
  String get periodDay => 'День менструації';

  @override
  String get estimatedStart => 'Орієнтовний початок';

  @override
  String get estimateHint =>
      'Дати приблизні. Не використовуй прогноз для контрацепції.';

  @override
  String get periodStart => 'Почалася менструація';

  @override
  String get periodEnd => 'Завершити менструацію';

  @override
  String get periodHistory => 'Календар менструацій';

  @override
  String get periodOverlap =>
      'Перевір дати. Менструації не можуть перетинатися чи починатися в майбутньому.';

  @override
  String get flow => 'Інтенсивність';

  @override
  String get lightFlow => 'Слабка';

  @override
  String get mediumFlow => 'Помірна';

  @override
  String get heavyFlow => 'Рясна';

  @override
  String get feeling => 'Самопочуття';

  @override
  String get symptoms => 'Симптоми';

  @override
  String get pain => 'Біль';

  @override
  String get tired => 'Втома';

  @override
  String get bloating => 'Здуття';

  @override
  String get confirm => 'Підтвердити';

  @override
  String get cancel => 'Скасувати';

  @override
  String get cycleDayHint =>
      'Деталі зберігаються автоматично разом із записом за день.';

  @override
  String get addPeriod => 'Додати менструацію';

  @override
  String get editPeriod => 'Змінити дати';

  @override
  String get startDate => 'Дата початку';

  @override
  String get endDate => 'Останній день';

  @override
  String get ongoing => 'Триває';

  @override
  String get removePeriod => 'Видалити дати';

  @override
  String get removePeriodHint =>
      'Видаляться лише дати. Щоденні записи залишаться.';

  @override
  String get noPeriods =>
      'Додай дати останньої менструації, щоб почати відстеження.';

  @override
  String get cycleLength => 'Тривалість циклу';

  @override
  String get periodLength => 'Тривалість менструації';

  @override
  String get daysUnit => 'дн.';

  @override
  String get optional => 'Необов’язково';

  @override
  String get cycleHint =>
      'За бажанням вкажи звичну тривалість у днях. Після трьох повних циклів прогноз спиратиметься на останні записи.';

  @override
  String get reminder => 'Приватне нагадування';

  @override
  String get reminderHint =>
      'У день очікуваного початку, без особистих подробиць.';

  @override
  String get reminderBody => 'Знайди хвилинку для себе.';

  @override
  String get reminderError =>
      'Не вдалося встановити нагадування. Перевір дозвіл на сповіщення.';

  @override
  String get reminderTime => 'Час нагадування';

  @override
  String get lengthError =>
      'Вкажи цілі дні. Менструація не може бути довшою за цикл.';

  @override
  String get cycleDetails => 'Щоденні відмітки';

  @override
  String get areaIconTitle => 'Іконка сфери';

  @override
  String get areaQuestionLabel => 'Запитання для нотатки';

  @override
  String get areaQuestionHint => 'Що запам’яталося?';

  @override
  String get areaWorkPrompt => 'Що вдалося сьогодні?';

  @override
  String get areaSportPrompt => 'Як минуло тренування?';

  @override
  String get areaLovePrompt => 'Що нас сьогодні зблизило?';

  @override
  String get areaSleepPrompt => 'Як тобі спалося?';

  @override
  String get areaPreviewTitle => 'Картка в щоденнику';

  @override
  String get areaCreate => 'Створити сферу';

  @override
  String get areaCreated => 'Сферу додано';

  @override
  String get areaFieldsTitle => 'Поля на день';

  @override
  String get areaAddField => 'Додати поле';

  @override
  String get areaEditField => 'Редагувати поле';

  @override
  String get areaRemoveField => 'Видалити поле';

  @override
  String get areaRemoveFieldHint =>
      'Поле зникне з нових записів. Попередні відповіді збережуться.';

  @override
  String get areaFieldName => 'Назва поля';

  @override
  String get areaFieldDuplicate => 'Поле з такою назвою вже є';

  @override
  String get areaFieldKind => 'Тип відповіді';

  @override
  String get areaFieldNumber => 'Число';

  @override
  String get areaFieldText => 'Текст';

  @override
  String get areaFieldYesNo => 'Так або ні';

  @override
  String get areaYes => 'Так';

  @override
  String get areaNo => 'Ні';

  @override
  String get areaFocus => 'Час у фокусі';

  @override
  String get areaMeetings => 'Кількість зустрічей';

  @override
  String get areaDistance => 'Дистанція';

  @override
  String get areaTogether => 'Час разом';

  @override
  String get areaKm => 'км';

  @override
  String get areaExpandNote => 'Розгорнути нотатку';

  @override
  String get areaApplyNote => 'До запису за день';

  @override
  String get areaDecimalHint =>
      'Введи число від 0 до 999999, до трьох знаків після коми.';

  @override
  String get areaNoteLimit => 'До 2 000 символів';

  @override
  String get areaPreviousField => 'Поле з попереднього запису';

  @override
  String get areaAnswerHint => 'Твоя відповідь';

  @override
  String get areaFieldSample => 'Приклад у щоденнику';

  @override
  String get areaFieldOptional => 'Усі поля заповнювати необов’язково.';

  @override
  String get areaFieldAdded => 'Поле додано';

  @override
  String get areaGood => 'Добре';

  @override
  String get cycleNoEstimate =>
      'Для прогнозу додай дату початку й звичну тривалість циклу або вкажи чотири дати початку.';

  @override
  String get cycleMissed =>
      'Орієнтовна дата вже минула. Додай пропущені дати, щоб оновити прогноз.';

  @override
  String get cycleOpen => 'Коли менструація завершиться, вкажи останній день.';

  @override
  String get privateOnly =>
      'Зберігається окремо від щоденника. Інші записи за цей день залишаться без змін.';

  @override
  String get editCheckIn => 'Змінити відмітки за день';

  @override
  String get privateDraft => 'Враховано незбережені зміни за цю дату.';

  @override
  String get privateNoData => 'За цю дату немає позначок';

  @override
  String get editCounter => 'Змінити кількість';

  @override
  String get privateCounterHint =>
      'Вибери дату, щоб додати або змінити кількість подій. Щоб прибрати позначку, встанови нуль.';

  @override
  String get privateRestore =>
      'Увімкни трекер знову, щоб побачити історію. Нагадування потрібно ввімкнути окремо.';

  @override
  String get privateCounterHidden =>
      'Щоб бачити лічильник у дні, увімкни показ сфери «Стосунки».';

  @override
  String get voiceTitle => 'Голосова нотатка';

  @override
  String get voiceStart => 'Почати запис';

  @override
  String get voiceRecording => 'Триває запис';

  @override
  String get voicePaused => 'Запис призупинено';

  @override
  String get voiceResume => 'Продовжити запис';

  @override
  String get voicePause => 'Призупинити запис';

  @override
  String get voiceFinish => 'Завершити запис';

  @override
  String get voicePlay => 'Прослухати запис';

  @override
  String get voicePausePlay => 'Призупинити відтворення';

  @override
  String get voiceRedo => 'Записати ще раз';

  @override
  String get voiceHint =>
      'Аудіо синхронізується лише за окремою згодою. До нотатки можна додати текст.';

  @override
  String get voicePermission =>
      'Щоб записати голосову нотатку, дозволь Denoti доступ до мікрофона в налаштуваннях пристрою.';

  @override
  String get voiceInterrupted =>
      'Запис перервано. Перевір аудіо, перш ніж продовжити.';

  @override
  String get voiceTooShort => 'Запис закороткий. Спробуй ще раз.';

  @override
  String get voiceLimit => 'Досягнуто ліміту запису у 10 хвилин.';

  @override
  String get voiceUnavailable =>
      'Мікрофон недоступний. Перевір пристрій введення.';

  @override
  String get voiceError => 'Не вдалося обробити аудіо. Спробуй ще раз.';

  @override
  String get voiceDraftSaved => 'Голос збережено в чернетці дня';

  @override
  String get mediaNoSpace =>
      'Бракує місця на пристрої. Звільни місце й спробуй ще раз.';

  @override
  String get mediaAttach => 'Прикріпити до запису';

  @override
  String get mediaDiscardTitle => 'Скасувати зміни?';

  @override
  String get mediaDiscardHint =>
      'Незбережені зміни у вкладенні зникнуть. Запис за день залишиться без змін.';

  @override
  String get mediaDiscard => 'Скасувати зміни';

  @override
  String get inkTitle => 'Рукописна нотатка';

  @override
  String get inkPen => 'Перо';

  @override
  String get inkEraser => 'Гумка';

  @override
  String get inkUndo => 'Скасувати дію';

  @override
  String get inkRedo => 'Повторити дію';

  @override
  String get inkClear => 'Очистити полотно';

  @override
  String get inkPreview => 'Переглянути';

  @override
  String get inkEdit => 'Редагувати малюнок';

  @override
  String get inkHint =>
      'Пиши стилусом, пальцем або мишею. Нотатка збережеться як малюнок.';

  @override
  String get inkError => 'Не вдалося відкрити малюнок.';

  @override
  String get inkColor => 'Колір пера';

  @override
  String get inkSize => 'Товщина лінії';

  @override
  String get inkLimit =>
      'На полотні забагато ліній. Скасуй останню дію або очисти полотно.';

  @override
  String get mediaVoice => 'Голос';

  @override
  String get mediaInk => 'Рукопис';

  @override
  String get mediaRemove => 'Видалити вкладення';

  @override
  String get mediaRemoveHint => 'Інші нотатки залишаться.';

  @override
  String get mediaOpenError => 'Не вдалося відкрити вкладення. Спробуй ще раз.';

  @override
  String get mediaMicUsage =>
      'Мікрофон потрібен для голосових нотаток за день. Аудіо синхронізується лише за окремою згодою.';

  @override
  String get voicePlaying => 'Відтворення';

  @override
  String get journalPromptTitle => 'Нагадування про запис';

  @override
  String get journalPromptQuestion => 'Коли нагадувати про запис?';

  @override
  String get journalPromptBody => 'Як минув день? Час для нотатки.';

  @override
  String get journalMorning => 'Ранок';

  @override
  String get journalNoon => 'Обід';

  @override
  String get journalEvening => 'Вечір';

  @override
  String get journalCustomTime => 'Свій час';

  @override
  String get journalWeekdays => 'Дні тижня';

  @override
  String get journalChooseDay => 'Вибери хоча б один день тижня.';

  @override
  String get journalSkipSaved => 'Не нагадувати після збереження дня';

  @override
  String get journalSameTime => 'Коли час збігається, надійде одне сповіщення.';

  @override
  String get journalCustomHint =>
      'Свій час можна поєднати з іншими нагадуваннями.';

  @override
  String get journalChooseTime => 'Вибери годину та хвилини.';

  @override
  String get journalPermissionHint =>
      'Щоб отримувати нагадування, дозволь сповіщення для Denoti.';

  @override
  String get journalTimeHint => 'Можна вибрати кілька варіантів.';

  @override
  String get journalChooseSlot => 'Вибери час для нагадування.';

  @override
  String get journalSavedToday => 'Сьогоднішній запис уже збережено.';

  @override
  String get journalOtherReminders => 'Інші нагадування';

  @override
  String get goalsTitle => 'Мої цілі';

  @override
  String get goalNew => 'Нова ціль';

  @override
  String get goalCreate => 'Створити ціль';

  @override
  String get goalName => 'Назва цілі';

  @override
  String get goalArea => 'Сфера';

  @override
  String get goalRuleTitle => 'Як зараховується день';

  @override
  String get goalNoteRule =>
      'Напиши нотатку в обраній сфері. За день зараховується один запис.';

  @override
  String get goalWalkRule =>
      'У сфері «Спорт» познач прогулянку й укажи тривалість.';

  @override
  String get goalNoteDays => 'Дні з нотаткою';

  @override
  String get goalWalkFrom => 'Прогулянки від';

  @override
  String get goalPrefs => 'Що тобі до душі?';

  @override
  String get goalPark => 'Парк';

  @override
  String get goalMusic => 'Музика';

  @override
  String get goalFriends => 'Друзі';

  @override
  String get goalPrefsHint => 'Від цих уподобань залежать підказки.';

  @override
  String get goalRemindDays => 'Дні нагадувань';

  @override
  String get goalRemindHint => 'Прогрес зараховується в будь-який день тижня.';

  @override
  String get goalAlertBody => 'Час зробити крок до своєї цілі.';

  @override
  String get goalEnd => 'Завершити ціль';

  @override
  String get goalEndHint =>
      'Нагадування припиняться. Прогрес за цей і попередні тижні залишиться в історії.';

  @override
  String get goalEnded => 'Ціль завершено';

  @override
  String get goalAdded => 'Ціль додано';

  @override
  String get goalThisWeek => 'Цього тижня';

  @override
  String get goalLastWeek => 'Минулий тиждень';

  @override
  String get goalEmpty => 'Активних цілей поки немає';

  @override
  String get goalEmptyHint =>
      'Обери сферу й виріши, скільки днів на тиждень хочеш приділяти їй час.';

  @override
  String get goalNoAreas =>
      'Додай або ввімкни сферу в налаштуваннях, щоб створити ціль.';

  @override
  String get goalIdea => 'Ідея для нової цілі';

  @override
  String get goalWorkHint => 'Запиши, що вдалося зробити за день.';

  @override
  String get goalParkHint => 'Пройдися знайомою стежкою в парку.';

  @override
  String get goalMusicHint => 'Увімкни улюблену музику для прогулянки.';

  @override
  String get goalFriendsHint => 'Запроси друзів на прогулянку.';

  @override
  String get goalCounted => 'Що зараховано';

  @override
  String get goalNoEntries => 'Зарахованих записів поки немає';

  @override
  String get goalReward => 'Твоя нагорода';

  @override
  String get goalRewardItems => 'Тема «Світанок» і звук «Хвилі»';

  @override
  String get goalRewardHint =>
      'Нагорода за виконану ціль збережена. Вибір оформлення стане доступним пізніше.';

  @override
  String get goalArchived => 'Минулі тижні доступні лише для перегляду.';

  @override
  String get goalHistoryEmpty => 'За минулий тиждень цілей немає';

  @override
  String get goalInactive => 'Сфера прихована. Нагадування призупинено.';

  @override
  String get goalProgressTitle => 'Прогрес цілі';

  @override
  String get goalOpenEntry => 'Відкрити запис';

  @override
  String get goalCountedToday => 'Сьогодні вже зараховано';

  @override
  String get calendarFirstTitle => 'Тут будуть твої записи';

  @override
  String get calendarFirstHint =>
      'Зроби перший запис, щоб потім знайти його за датою.';

  @override
  String get calendarFirstAction => 'До першого запису';

  @override
  String get calendarNoMatches =>
      'За цей місяць у вибраній сфері немає записів.';

  @override
  String get calendarClearFilter => 'Показати всі сфери';

  @override
  String get calendarToday => 'До сьогодні';

  @override
  String get archiveWeek => 'Статистика тижня';

  @override
  String get archiveWeekEmpty => 'За цей тиждень немає записів.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Оцінено $count із $total днів';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Днів з оцінкою 4 або 5 · $count із $total.';
  }

  @override
  String get statsViewEntries => 'Усі записи місяця';

  @override
  String get statsBestMonth => 'Найкращий місяць';

  @override
  String get statsStreak => 'Найдовша серія (днів)';

  @override
  String get statsUnrated => 'Записи без оцінки';

  @override
  String get statsRatings => 'Оцінки';

  @override
  String get statsPrevious => 'Попередній період';

  @override
  String get statsNext => 'Наступний період';

  @override
  String get statsCurrent => 'Поточний період';

  @override
  String get statsPeriod => 'Період огляду';

  @override
  String statsThrough(String date) {
    return 'До $date включно';
  }

  @override
  String get statsYearEmpty => 'За цей рік записів немає';

  @override
  String get statsSample => 'Приклад · Підсумок тижня';

  @override
  String get statsStart => 'Що поліпшує твій настрій?';

  @override
  String get statsHint =>
      'Оціни день і запиши, що робив. За кілька днів побачиш, коли почувався краще.';

  @override
  String get statsChange => 'Порівняно з тими ж днями попереднього тижня';

  @override
  String get statsInsight => 'Що помітно за тиждень';

  @override
  String statsPeak(String score) {
    return 'Найкращий настрій · $score із 5';
  }

  @override
  String get statsNoRatings =>
      'Щоб побачити середній настрій, додай оцінку дня.';

  @override
  String get statsFieldSummary => 'Додаткові поля';

  @override
  String get statsAverage => 'У середньому';

  @override
  String get statsWalks => 'Прогулянки';

  @override
  String get statsWalkTime => 'Час прогулянок';

  @override
  String get statsTimedWalks => 'Прогулянки з указаним часом';

  @override
  String get statsScaleNote => 'Порівнюються лише оцінки за однаковою шкалою.';

  @override
  String get statsNoAreaScore => 'За цей період у сфері немає оцінок.';

  @override
  String get statsRelated => 'Пов’язані записи';

  @override
  String get statsWalkMood => 'Прогулянки й настрій';

  @override
  String get statsWithWalk => 'З прогулянкою';

  @override
  String get statsNoWalkMark => 'Без позначки';

  @override
  String get statsWalkMissing =>
      'Для порівняння потрібні оцінки настрою за дні з позначкою прогулянки й без неї.';

  @override
  String get statsWalkCaution =>
      'За один тиждень рано робити висновки. Можливо, ти гуляв і в інші дні, але не позначив цього.';

  @override
  String get statsLocalTip => 'За твоїми записами · На цьому пристрої';

  @override
  String statsWalkIdea(String minutes) {
    return 'Як щодо прогулянки на $minutes хв?';
  }

  @override
  String get statsWalkPlan => 'Переглянути план прогулянок';

  @override
  String get statsCreateWalk => 'Запланувати прогулянку';

  @override
  String get statsEnableSport =>
      'Щоб запланувати прогулянку, увімкни сферу спорту.';

  @override
  String get statsWalkDiff => 'Різниця середніх оцінок настрою';

  @override
  String get statsRatedDays => 'Дні з оцінкою';

  @override
  String get statsWalkDays => 'Дні з позначкою прогулянки';

  @override
  String get statsLowest => 'Найнижча оцінка настрою';

  @override
  String get planWhenAlert => 'Коли нагадати';

  @override
  String get planAlertPast => 'Час сповіщення вже минув.';

  @override
  String get planAlertMissing =>
      'Через переведення годинника такого часу в цей день немає.';

  @override
  String get planAlertNone => 'Для цієї задачі немає майбутніх сповіщень.';

  @override
  String get planAlertSkip => 'Зберегти без сповіщення?';

  @override
  String get planAlertLater => 'Можна нагадати про наступні повтори.';

  @override
  String get planAlertFull =>
      'Черга сповіщень заповнена. Відкрий Denoti ближче до дати задачі, щоб оновити розклад.';

  @override
  String get planSaved => 'Задачу збережено';

  @override
  String get planAlertScheduled => 'Сповіщення заплановано';

  @override
  String get planAlertNotSet => 'Сповіщення не заплановано';

  @override
  String planMinutesBefore(String minutes) {
    return 'За $minutes хвилин';
  }

  @override
  String get planHourBefore => 'За годину';

  @override
  String get repeatReminderMonth =>
      'Якщо обраного числа немає, нагадування припаде на останній день місяця. Далі діятиме початковий розклад.';

  @override
  String get repeatAlarmMonth =>
      'Якщо обраного числа немає, будильник спрацює в останній день місяця. Далі діятиме початковий розклад.';

  @override
  String get repeatTaskCount =>
      'Кожна запланована задача рахується один раз, навіть якщо її пропустити.';

  @override
  String get repeatReminderCount =>
      'Кожен час нагадування рахується окремо. Пауза не подовжує розклад.';

  @override
  String get repeatAlarmCount =>
      'Кожен запланований сигнал рахується один раз. Відкладання не додає повтору.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Сповіщень на день — $times · Днів у розкладі — $days';
  }

  @override
  String get repeatLastAlert => 'Останнє сповіщення';

  @override
  String get repeatLastAlarm => 'Останній сигнал';

  @override
  String get soundRemoveFailed => 'Не вдалося видалити звук. Спробуй ще раз.';

  @override
  String get soundFromArea => 'Звук сфери';

  @override
  String get soundFromGroup => 'Звук групи';

  @override
  String get soundForReminder => 'Для цього нагадування';

  @override
  String get scheduleStartHint => 'Розклад діє з вибраної дати.';

  @override
  String get scheduleEndTitle => 'Дата завершення';

  @override
  String get scheduleEndHint => 'Цей день входить до розкладу.';

  @override
  String get scheduleChooseEnd => 'Вибери дату';

  @override
  String scheduleTaskAt(String time) {
    return 'Задача о $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Вибери дату початку не пізніше останнього дня.';

  @override
  String get notesAllTab => 'Усі';

  @override
  String get notesFolders => 'Папки';

  @override
  String get notesFolder => 'Папка';

  @override
  String get notesFolderName => 'Назва папки';

  @override
  String get notesUnfiled => 'Без папки';

  @override
  String get notesMyFolders => 'Мої папки';

  @override
  String get notesByDate => 'За датами';

  @override
  String get notesNewFolder => 'Нова папка';

  @override
  String get notesEditFolder => 'Редагувати папку';

  @override
  String get notesFolderColor => 'Колір папки';

  @override
  String get notesMoveFolder => 'Перемістити папку';

  @override
  String get notesMove => 'Перемістити до папки';

  @override
  String get notesDeleteFolder => 'Видалити папку?';

  @override
  String get notesDeleteFolderHint =>
      'Нотатки перейдуть до «Без папки». Підпапки піднімуться на рівень вище.';

  @override
  String get notesSorting => 'Сортування';

  @override
  String get notesSortName => 'За назвою';

  @override
  String get notesSortChanged => 'За зміною';

  @override
  String get notesSortNew => 'Спочатку нові';

  @override
  String get notesSortOld => 'Спочатку старі';

  @override
  String get notesSortManual => 'Власний порядок';

  @override
  String get notesFolderSearch => 'Пошук у папках';

  @override
  String get notesEmptyFolder => 'Папка порожня';

  @override
  String get notesSubfolders => 'Підпапки';

  @override
  String get notesLinkDay => 'Прив’язати до дня';

  @override
  String get notesCreate => 'Створити нотатку';

  @override
  String get notesEmptyTitle => 'Запиши першу думку';

  @override
  String get notesEmptyBody => 'Почни з кількох слів.';

  @override
  String get notesSearch => 'Пошук у нотатках';

  @override
  String get notesPinned => 'Закріплені';

  @override
  String get notesRecent => 'Нещодавні';

  @override
  String get notesResults => 'Результати пошуку';

  @override
  String get notesNoResults => 'Нотаток не знайдено';

  @override
  String get notesClearSearch => 'Очистити пошук';

  @override
  String get notesTitle => 'Заголовок';

  @override
  String get notesBody => 'Запиши свою думку…';

  @override
  String get notesSaving => 'Збереження…';

  @override
  String get notesSaveError =>
      'Не вдалося зберегти нотатку. Текст залишився в редакторі.';

  @override
  String get notesPin => 'Закріпити нотатку';

  @override
  String get notesUnpin => 'Відкріпити нотатку';

  @override
  String get notesDelete => 'Видалити нотатку';

  @override
  String get notesDeleteTitle => 'Видалити нотатку?';

  @override
  String get notesDeleteBody =>
      'Нотатку та її зв’язки буде видалено. Щоденник і задачі залишаться без змін.';

  @override
  String get notesActionError => 'Не вдалося оновити нотатки. Спробуй ще раз.';

  @override
  String get notesEmptyError =>
      'Додай заголовок або текст, щоб зберегти нотатку.';

  @override
  String get notesEdit => 'Редагувати нотатку';

  @override
  String get noteLink => 'Прив’язати';

  @override
  String get noteLinkTitle => 'Прив’язати нотатку';

  @override
  String get noteLinkHint => 'Можна додати кілька зв’язків.';

  @override
  String get noteUnlink => 'Відв’язати';

  @override
  String get noteLinkTask => 'Вибрати задачу';

  @override
  String get noteLinkArea => 'Вибрати сферу';

  @override
  String get noteLinkDay => 'Вибрати день';

  @override
  String get noteLinkSeries => 'Уся серія';

  @override
  String get noteLinkOnce => 'Лише цей повтор';

  @override
  String get noteLinkDayHint =>
      'Прив’язка до дня не змінить оцінку й статистику.';

  @override
  String get noteLinkNoResults => 'Нічого не знайдено';

  @override
  String get notesForDay => 'Нотатки за день';

  @override
  String get notesAll => 'Усі нотатки';

  @override
  String get notesLinkExisting => 'Прив’язати наявну';

  @override
  String get notesNoneForDay => 'На цей день поки немає нотаток';

  @override
  String get notesLinkEmpty => 'Немає інших нотаток для прив’язки';

  @override
  String get notesUnlinkDayHint =>
      'Нотатка залишиться у списку. Інші прив’язки збережуться.';

  @override
  String get notesForDayFilter => 'За день';

  @override
  String get notesForArea => 'Нотатки сфери';

  @override
  String get notesAllInArea => 'Усі у сфері';

  @override
  String notesOnDate(String date) {
    return 'За $date';
  }

  @override
  String get notesNoneForArea => 'У цій сфері поки немає нотаток';

  @override
  String get notesNoneForAreaDay =>
      'У цій сфері за вибраний день немає нотаток';

  @override
  String get notesUnlinkAreaHint => 'Нотатка й решта зв’язків збережуться.';

  @override
  String get notesInactiveArea =>
      'Сферу приховано або видалено. Щоб додати зв’язки, поверни її до «Мого дня».';

  @override
  String get notesCreateHere => 'Створити тут';

  @override
  String get notesNoActiveAreas =>
      'Додай сферу в розділі «День», щоб прив’язувати нотатки.';

  @override
  String get notesLinkAreaDay =>
      'Нотатку буде прив’язано і до сфери, і до вибраного дня.';

  @override
  String get notesForTask => 'Нотатки задачі';

  @override
  String get notesThisOccurrence => 'Цей повтор';

  @override
  String get notesNoneForTask => 'У цієї задачі ще немає нотаток';

  @override
  String get notesNoneForOccurrence => 'Для цього повтору ще немає нотаток';

  @override
  String get notesNoneForSeries => 'Для всієї серії ще немає нотаток';

  @override
  String get notesUnlinkTaskHint => 'Нотатка й решта зв’язків збережуться.';

  @override
  String get notesUnlinkSeriesHint =>
      'Нотатка більше не буде спільною для всієї серії. Окремі прив’язки до повторів збережуться.';

  @override
  String get notesAttachSeriesHint =>
      'Нотатка буде доступна для всіх повторів цієї задачі.';

  @override
  String get notesAttachOccurrenceHint =>
      'Нотатку буде прив’язано лише до цього повтору.';

  @override
  String get notesTaskUnavailable => 'Цей повтор більше недоступний.';

  @override
  String get notesTaskCalendarHint =>
      'Вибери день, на який заплановано задачу.';

  @override
  String get notesTextMode => 'Текст';

  @override
  String get notesReadMode => 'Читати';

  @override
  String get notesFormatting => 'Форматування';

  @override
  String get notesPlain => 'Без форматування';

  @override
  String get notesHeading => 'Заголовок';

  @override
  String get notesBold => 'Жирний';

  @override
  String get notesItalic => 'Курсив';

  @override
  String get notesBullets => 'Маркований список';

  @override
  String get notesNumbered => 'Нумерований список';

  @override
  String get notesChecklist => 'Чекліст';

  @override
  String get notesQuote => 'Цитата';

  @override
  String get notesCode => 'Код';

  @override
  String get notesStrike => 'Закреслений';

  @override
  String get notesLargerText => 'Збільшити текст';

  @override
  String get notesNormalText => 'Звичайний розмір тексту';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done із $total';
  }

  @override
  String get notesUndo => 'Скасувати дію';

  @override
  String get notesRedo => 'Повторити дію';

  @override
  String get notesImportFile => 'Імпортувати .md';

  @override
  String get notesExportFile => 'Зберегти .md';

  @override
  String get notesFilePreview => 'Лише читання';

  @override
  String get notesFileCopyHint =>
      'Denoti додасть копію. Вихідний файл залишиться без змін.';

  @override
  String get notesFileAdd => 'Додати в нотатки';

  @override
  String get notesFileInvalid =>
      'Вибери текстовий файл .md або .markdown у кодуванні UTF-8.';

  @override
  String get notesFileTooLarge => 'Вибери файл розміром до 2 МБ.';

  @override
  String get notesFileEmpty => 'У файлі немає тексту.';

  @override
  String get notesFileReadError => 'Не вдалося прочитати файл.';

  @override
  String get notesFileChooseAnother => 'Вибрати інший файл';

  @override
  String get notesFileWriteError =>
      'Не вдалося зберегти файл. Вибери інше місце або спробуй ще раз.';

  @override
  String get notesFileSaved => 'Файл збережено';

  @override
  String get notesFileExportTitle => 'Зберегти як файл';

  @override
  String get notesFileExportHint =>
      'Файл міститиме лише заголовок і текст. Прив’язки залишаться в Denoti. Файл не захищатиметься паролем застосунку.';

  @override
  String get notesFileBack => 'До нотатки';

  @override
  String get notesFileName => 'Назва файлу';

  @override
  String get notesFileDuplicate =>
      'Така нотатка вже є. Якщо продовжити, з’явиться ще одна копія.';

  @override
  String get notesFileUnsupported =>
      'На цьому пристрої вибір файлів недоступний.';

  @override
  String get hideKeyboard => 'Сховати клавіатуру';

  @override
  String get localDevice => 'Записи лише на цьому пристрої';

  @override
  String get settingsDevice => 'На цьому пристрої';

  @override
  String get storagePrivacy =>
      'Записи зберігаються на цьому пристрої. За твоєю згодою Denoti синхронізує зміни між перевіреними пристроями з наскрізним шифруванням. Сервер видаляє зміни після підтвердження збереження або через 30 днів.';

  @override
  String get welcomeTasksDetail => 'Разові задачі та задачі з повторами.';

  @override
  String get subtaskList => 'Підзадачі';

  @override
  String get subtaskAdd => 'Додати підзадачу';

  @override
  String get subtaskEdit => 'Змінити підзадачу';

  @override
  String get subtaskDetails => 'Опис';

  @override
  String get subtaskClose => 'Завершити підзадачу';

  @override
  String get subtaskRemoved => 'Підзадачу завершено';

  @override
  String get areaCloseToday => 'Позначити виконаною за цей день';

  @override
  String get areaReopenToday => 'Зняти позначку виконання';

  @override
  String get areaClosedToday => 'Сферу позначено як виконану';

  @override
  String get areaUndo => 'Скасувати';

  @override
  String get timerNotifications => 'Сповіщення таймера';

  @override
  String get timerLockScreen => 'На заблокованому екрані';

  @override
  String get timerLockDenied =>
      'Дозволь дії наживо для Denoti в параметрах iPhone.';

  @override
  String get timerLockFailed =>
      'Не вдалося показати таймер на заблокованому екрані.';

  @override
  String get timerNextTask => 'Наступна';

  @override
  String get timerPause => 'Пауза';

  @override
  String get timerResume => 'Продовжити';

  @override
  String get timerEndedBody => 'Час вийшов. Перевір таймер у Denoti.';

  @override
  String get buildLabel => 'Збірка';

  @override
  String get workTimer => 'Таймер';

  @override
  String get workEndTime => 'Час закінчення';

  @override
  String get workTimerReset => 'Скинути таймер';

  @override
  String get workTimerResetHint => 'Відлік і накопичений час буде скинуто.';

  @override
  String get workTimerExpired => 'Час вийшов';

  @override
  String get workTimerAlert => 'Сповістити про завершення';

  @override
  String get workTimerRunning => 'Триває';

  @override
  String get subtaskClearConfirm => 'Завершити задачу й зберегти підзадачі?';

  @override
  String get workScheduleConfirm =>
      'Після зміни розкладу частина повторів зникне разом із таймерами й підзадачами. Зберегти зміни?';

  @override
  String get healthIntegrations => 'Інтеграції';

  @override
  String get healthAutoImport => 'Автоматично додавати до щоденника';

  @override
  String get healthAutoHint =>
      'Тривалість сну, вид і тривалість кожного тренування оновлюватимуться автоматично, зокрема за попередні дні. Якщо синхронізацію ввімкнено, ці дані передаватимуться на довірені пристрої.';

  @override
  String get healthAutoRemove =>
      'Видалити автоматичні підсумки вимкнених категорій зі щоденника й синхронізованих пристроїв? Ручні записи залишаться.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Тренування';

  @override
  String get healthHint =>
      'Переглянь вибрані дані на цьому iPhone. Denoti не зберігає їх у щоденнику й не надсилає на сервер.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'У «Здоров’ї» відкрий профіль → «Програми та служби» → Connect. Дозволь запис сну й тренувань. Під час синхронізації годинника тримай Garmin Connect відкритим. У Denoti дозволь читання вибраних даних.';

  @override
  String get healthSourceReview =>
      'Повернися до Denoti. Відкритий список оновиться автоматично. Якщо одне тренування є у двох джерелах, додай його лише раз.';

  @override
  String get healthSources => 'Джерела даних';

  @override
  String get healthSourceSetup => 'Як підключити застосунки';

  @override
  String get healthStravaGuide =>
      'У Strava відкрий «Ви» → налаштування → «Керування застосунками та пристроями» → Health. Натисни «+» → «Connect», дозволь запис тренувань і ввімкни «Send to Health».';

  @override
  String get healthPolarGuide =>
      'У Polar Flow відкрий «Більше» → «Загальні налаштування» й увімкни Apple Health. Дозволь запис сну й тренувань. Якщо даних немає, натисни «Синхронізувати зараз».';

  @override
  String get healthOuraGuide =>
      'У меню Oura відкрий «Налаштування» → «Обмін даними» → Apple Health і ввімкни «Connect to Health». Дозволь запис сну з фазами й тренувань. Для Gen3 і новіших моделей потрібна активна підписка Oura.';

  @override
  String get healthSleepStages => 'Фази сну';

  @override
  String get healthSleepCore => 'Легкий сон';

  @override
  String get healthSleepDeep => 'Глибокий сон';

  @override
  String get healthSleepREM => 'REM-сон';

  @override
  String get healthSleepUnspecified => 'Без уточнення фази';

  @override
  String get healthAllSources => 'Усі джерела';

  @override
  String get healthWorkoutDuplicate =>
      'Різні джерела могли записати одне тренування. Вибери запис, який хочеш додати.';

  @override
  String get healthRead => 'Запитати доступ і переглянути';

  @override
  String get healthUnavailable => 'Apple Health недоступний на цьому пристрої.';

  @override
  String get healthEmpty => 'Немає доступних записів';

  @override
  String get healthHelp =>
      'Перевір доступ Denoti у «Здоров’я» → профіль → «Програми». Дані й далі можна вводити вручну.';

  @override
  String get healthError => 'Не вдалося прочитати дані. Спробуй ще раз.';

  @override
  String get healthCancelled => 'Запит скасовано.';

  @override
  String get healthSleepWindow =>
      'Нічний сон враховуємо за датою пробудження. Денний сон можна додати окремо.';

  @override
  String get healthOverlap =>
      'Тренування, що перетинаються в часі, не враховано в підсумку.';

  @override
  String get healthWalking => 'Ходьба';

  @override
  String get healthRunning => 'Біг';

  @override
  String get healthCycling => 'Велоспорт';

  @override
  String get healthSwimming => 'Плавання';

  @override
  String get healthOtherWorkout => 'Інше тренування';

  @override
  String get healthTotal => 'Разом';

  @override
  String get healthPreview => 'Переглянути';

  @override
  String get healthKm => 'км';

  @override
  String get healthStrength => 'Силове тренування';

  @override
  String get healthHiking => 'Піший похід';

  @override
  String get healthYoga => 'Йога';

  @override
  String get healthHiit => 'Високоінтенсивні інтервали';

  @override
  String get healthElliptical => 'Еліптичний тренажер';

  @override
  String get healthRowing => 'Веслування';

  @override
  String get healthPilates => 'Пілатес';

  @override
  String get healthAdd => 'Додати до дня';

  @override
  String get healthSkip => 'Пропустити';

  @override
  String get healthAdded => 'Додано до дня';

  @override
  String get healthSkipped => 'Пропущено';

  @override
  String get healthKeep => 'Залишити ручний запис';

  @override
  String get healthSeparate => 'Врахувати окремо';

  @override
  String get healthConflict => 'Уже враховано?';

  @override
  String get healthConflictHint =>
      'Якщо це інше тренування, врахуй його окремо. Запис і таймер залишаться без змін.';

  @override
  String get healthManual => 'Ручний запис';

  @override
  String get healthReplace => 'Замінити тренування, що збігається в часі?';

  @override
  String get healthReplaceHint =>
      'У підсумку буде враховано лише вибране тренування.';

  @override
  String get healthShowSport => 'Показати «Спорт» у розділі «Мій день»';

  @override
  String get healthClear => 'Скинути вибір тренувань';

  @override
  String get healthClearHint =>
      'Скинути всі рішення, збережені для цього щоденника на цьому iPhone? Дані програми «Здоров’я» та ручні записи залишаться без змін.';

  @override
  String get healthMissing =>
      'Деякі підтверджені тренування недоступні. Перевір записи та доступ у «Здоров’ї».';

  @override
  String get healthClearDay => 'Скинути вибір за цей день';

  @override
  String get healthClearDayHint =>
      'Скинути вибір тренувань за цей день на цьому iPhone? Ручні записи й дані в «Здоров’ї» залишаться без змін.';

  @override
  String get healthWorkoutHint =>
      'У «Спорті» на цьому iPhone з’являться лише підтверджені тренування. Denoti не надсилає дані про здоров’я на сервер.';

  @override
  String get healthFrom => 'З Apple Health';

  @override
  String get healthReview => 'Переглянути тренування';

  @override
  String get healthNight => 'Нічний сон';

  @override
  String get healthNap => 'Денний сон';

  @override
  String get healthReviewSleep => 'Переглянути сон';

  @override
  String get healthSleepHint =>
      'У «Сні» на цьому iPhone з’являться лише підтверджені записи. Дані залишаються на пристрої.';

  @override
  String get healthSleepManual =>
      'Уже є ручний запис. Можна залишити його або показати сон з Apple Health окремо. Час не додається двічі.';

  @override
  String get healthSleepSeparate => 'Показати окремо';

  @override
  String get healthSleepOverlap =>
      'Для одного періоду сну вибери одне джерело.';

  @override
  String get healthSleepReplace =>
      'Замінити вибране джерело для цього періоду сну?';

  @override
  String get healthShowSleep => 'Показати «Сон» у розділі «Мій день»';

  @override
  String get healthSleepMissing =>
      'Деякі записи сну недоступні. Перевір записи та доступ у «Здоров’ї».';

  @override
  String get healthClearSleep => 'Скинути вибір сну';

  @override
  String get healthClearSleepDay => 'Скинути вибір сну за цей день';

  @override
  String get healthClearSleepHint =>
      'Скинути вибір сну для цього щоденника на цьому iPhone? Ручні записи й дані в «Здоров’ї» залишаться без змін.';

  @override
  String get healthClearSleepDayHint =>
      'Скинути вибір сну за цей день? Ручні записи й дані в «Здоров’ї» залишаться без змін.';

  @override
  String get healthAsNap => 'Позначити як денний сон';

  @override
  String get healthAsNight => 'Позначити як нічний сон';
}
