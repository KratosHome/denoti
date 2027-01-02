// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class StringsRu extends Strings {
  StringsRu([String locale = 'ru']) : super(locale);

  @override
  String get welcomeTitle => 'Что делает твой\nдень лучше?';

  @override
  String get welcomeJournal => 'Настроение и заметки';

  @override
  String get welcomeJournalDetail =>
      'Оценивай работу, спорт и отношения отдельно.';

  @override
  String get welcomePlans => 'Планы с повторами';

  @override
  String get welcomePlansDetail => 'Задачи, напоминания и будильники.';

  @override
  String get welcomeStats => 'Статистика и календарь';

  @override
  String get welcomeStatsDetail => 'Смотри, в какие дни настроение было лучше.';

  @override
  String get localPhone => 'Записи только на телефоне';

  @override
  String get localMac => 'Записи только на Mac';

  @override
  String get localDetail => 'Бесплатно и без регистрации.';

  @override
  String get sync => 'Синхронизация между устройствами';

  @override
  String get syncDetail => 'Скоро · 5 \$ в месяц';

  @override
  String get syncPrivacy =>
      'Сервер хранит зашифрованные изменения до доставки, не дольше 30 дней.';

  @override
  String get syncOnlineOnly =>
      'Оба устройства должны быть в сети одновременно. До подтверждения доставки изменения останутся на устройстве, где их внесли.';

  @override
  String get syncConsentRequired =>
      'Для отложенной доставки нужно повторное согласие.';

  @override
  String get syncQueueConsent => 'Включить отложенную доставку';

  @override
  String get syncQueueTerms =>
      'При открытии Denoti изменения поступают автоматически, даже если другое устройство не в сети. Для синхронизации используется сквозное шифрование. Если выключить синхронизацию, обмен остановится. Сервер удалит уже полученные изменения после подтверждения сохранения на устройстве получателя или через 30 дней.';

  @override
  String get authTitle => 'Учётная запись';

  @override
  String get authLocal => 'Локальный режим';

  @override
  String get authLocalInfo =>
      'После входа Denoti автоматически синхронизирует историю, изменения и удаления между устройствами одного аккаунта только для категорий, выбранных на обоих. Если включить соответствующие категории, это касается и ежедневных значений счётчика и привязок задач к «Отношениям».';

  @override
  String get authUnavailable => 'В этой сборке вход ещё не настроен.';

  @override
  String get authSignIn => 'Войти без пароля Denoti';

  @override
  String get authEnter => 'Войти в Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Войти через $provider';
  }

  @override
  String get authConnected => 'Вход выполнен';

  @override
  String get authMethods => 'Способы входа';

  @override
  String get authCode => 'Одноразовый код';

  @override
  String get authCodeHint =>
      'Скопируй код из 12 символов со страницы Denoti в браузере и вставь его сюда в течение 2 минут.';

  @override
  String get authCodeInvalid =>
      'Код неверный или срок его действия истёк. Начни вход заново.';

  @override
  String get authLink => 'Добавить способ входа';

  @override
  String get authConfirmLink =>
      'Добавить этот способ входа в текущий профиль? Используй только свою учётную запись.';

  @override
  String get authConflict =>
      'Этот способ входа уже связан с другим профилем или уже добавлен.';

  @override
  String get authError => 'Не удалось войти. Попробуй ещё раз.';

  @override
  String get authSignOut => 'Выйти из профиля';

  @override
  String get authSessionEnded => 'Сеанс завершён. Войди снова.';

  @override
  String get authSignOutError =>
      'Не удалось завершить сеанс на сервере. Проверь соединение и попробуй ещё раз.';

  @override
  String get trustTitle => 'Доверенные устройства';

  @override
  String get trustStart => 'Повторить подключение';

  @override
  String get trustHere => 'Это устройство';

  @override
  String get trustReady => 'Доверенное';

  @override
  String get trustRefresh => 'Обновить список';

  @override
  String get trustRevoke => 'Отозвать доступ';

  @override
  String get trustRevokeHint =>
      'На этом устройстве будет выполнен выход. Локальные записи сохранятся. Чтобы подключиться снова, войди в аккаунт на нём.';

  @override
  String get trustReset => 'Сменить ключ устройства';

  @override
  String get trustResetHint =>
      'Текущий ключ будет удалён, а сеанс завершится. Войди снова, чтобы создать новый ключ.';

  @override
  String get trustDelete => 'Удалить профиль';

  @override
  String get trustDeleteHint =>
      'Профиль, способы входа и сеансы на всех устройствах будут удалены навсегда. Локальные записи сохранятся.';

  @override
  String get trustError =>
      'Не удалось подтвердить доступ. Обнови список и попробуй ещё раз.';

  @override
  String get trustUnlock => 'Разрешить доступ к связке ключей';

  @override
  String get trustUnlockHint =>
      'Чтобы восстановить вход, разреши Denoti прочитать сохранённый сеанс в связке ключей macOS. Вводи пароль только в системном окне.';

  @override
  String get syncAwaitingPair =>
      'Войди в тот же аккаунт на другом устройстве. Синхронизация начнётся автоматически.';

  @override
  String get syncUpdateDevice => 'Обнови и открой Denoti на другом устройстве.';

  @override
  String get trustVaultError =>
      'Защищённое хранилище недоступно. Разблокируй устройство и попробуй ещё раз.';

  @override
  String get trustSignOutHint =>
      'При выходе ключ этого устройства будет удалён. Локальные записи сохранятся.';

  @override
  String get syncConflicts => 'Конфликтующие изменения';

  @override
  String get syncConflictHint =>
      'Выбери, какую версию оставить. Остальные поля не изменятся.';

  @override
  String get syncNoConflicts => 'Все изменения согласованы.';

  @override
  String get syncQueue => 'Ожидают доставки';

  @override
  String get syncToSend => 'Ожидают отправки';

  @override
  String get syncOnServer => 'На сервере';

  @override
  String get syncNeedsChoice => 'Нужен выбор';

  @override
  String get syncCompare => 'Сравнить версии';

  @override
  String get syncDecideLater => 'Решить позже';

  @override
  String get syncOtherDevice => 'Другое устройство';

  @override
  String get syncMergeManually => 'Объединить вручную';

  @override
  String get syncKeepBoth => 'Сохранить обе';

  @override
  String get syncPreview => 'Предпросмотр';

  @override
  String get syncOriginal => 'Оригинал';

  @override
  String get syncCopy => 'Копия';

  @override
  String get syncLinks => 'Привязки';

  @override
  String get syncNoLinks => 'Без привязок';

  @override
  String get syncChoose => 'Оставить эту версию';

  @override
  String get syncRemoved => 'Удалить запись';

  @override
  String get syncKeep => 'Сохранить запись';

  @override
  String get syncCleared => 'Очистить поле';

  @override
  String get syncLocalVersion => 'На этом устройстве';

  @override
  String get syncStale => 'Запись изменилась. Просмотри версии ещё раз.';

  @override
  String get syncAreaName => 'Название сферы';

  @override
  String get syncAreaIcon => 'Значок сферы';

  @override
  String get syncAreaQuestion => 'Вопрос сферы';

  @override
  String get syncCounterValue => 'Значение счётчика за день';

  @override
  String get syncRelationshipLink => 'Привязка задачи к «Отношениям»';

  @override
  String get syncEntry => 'Запись';

  @override
  String get syncQueueHint =>
      'Изменения остаются в очереди на этом устройстве, пока каждый получатель не подтвердит сохранение. При отложенной доставке сервер хранит зашифрованные изменения до 30 дней.';

  @override
  String get syncStart => 'Включить синхронизацию';

  @override
  String get syncScope =>
      'Проверенные устройства будут обмениваться сохранённой историей, новыми записями, изменениями и удалениями только для категорий, включённых на обоих устройствах. Сюда могут входить настройки и ежедневные значения счётчика и привязки задач к «Отношениям».';

  @override
  String get syncCategories => 'Категории синхронизации';

  @override
  String get syncCategoriesHint =>
      'Этот выбор действует на этом устройстве. Сохранённая история, новые записи, изменения и удаления синхронизируются только для категорий, включённых на обоих устройствах. При отключении категории зависимые от неё категории тоже отключатся. Локальные данные останутся. Вложения включаются отдельно.';

  @override
  String syncRequires(String categories) {
    return 'Сначала включи $categories';
  }

  @override
  String get syncCatDay => 'Настроение и текст дня';

  @override
  String get syncCatAreas => 'Сферы, поля и порядок';

  @override
  String get syncCatEntries => 'Записи и оценки сфер';

  @override
  String get syncCatPlans => 'Задачи, повторы и подзадачи';

  @override
  String get syncCatNotes => 'Заметки и привязки';

  @override
  String get syncCatTimers => 'Таймеры';

  @override
  String get syncCatGoals => 'Цели и награды';

  @override
  String get syncCatReminders => 'Напоминания и предупреждения';

  @override
  String get syncCatAlarms => 'Будильники';

  @override
  String get syncCatCounter => 'Счётчик и его значения';

  @override
  String get syncCatRelationships => 'Привязки задач к «Отношениям»';

  @override
  String get syncCatRules => 'Правила лимитов приложений';

  @override
  String get syncCatPreferences => 'Язык, тема и карточки статистики';

  @override
  String get syncAttachments => 'Голосовые записи и рисунки';

  @override
  String get syncAttachmentsHint =>
      'Включи отдельно на обоих совместимых устройствах.';

  @override
  String get syncAttachmentsConsent =>
      'Проверенные устройства будут синхронизировать голосовые записи и рисунки за все сохранённые дни, включая прошлые, а также изменения и удаления. Черновики и файлы больше 5 МиБ останутся здесь. Отключение не удалит сохранённые копии.';

  @override
  String get syncAttachmentsLarge => 'Локальные файлы больше 5 МиБ';

  @override
  String get syncAttachmentKeep => 'Оставить вложение';

  @override
  String get syncExcluded =>
      'Заметки и другие записи в сфере «Отношения», данные цикла, черновики, медицинские данные и настройки защиты остаются на этом устройстве. Для голосовых записей и рисунков требуется отдельное согласие.';

  @override
  String get syncWaiting => 'Ожидание синхронизации';

  @override
  String get syncSending => 'Отправляем изменения…';

  @override
  String get syncOnline => 'Подключено';

  @override
  String get syncRetrying => 'Повторим попытку автоматически';

  @override
  String get syncLastExchange => 'Последний успешный обмен';

  @override
  String get syncNever => 'Обмена ещё не было';

  @override
  String get syncQueued => 'Из них на сервере';

  @override
  String get syncExpires => 'Ближайший срок хранения';

  @override
  String get syncNoPackets => 'Очередь пуста';

  @override
  String get syncRecovering => 'Повторная сверка';

  @override
  String get syncFailed => 'Не удалось синхронизировать';

  @override
  String get syncConnectionError =>
      'Проверь подключение к интернету и доступность сервера.';

  @override
  String get syncLocalError =>
      'Не удалось подготовить изменения на этом устройстве.';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncServerMissing =>
      'В этой сборке сервер синхронизации не настроен.';

  @override
  String get syncNeedsPeer => 'Ожидаем другое устройство';

  @override
  String get syncWaitingDelivery => 'Ожидаем подтверждения доставки';

  @override
  String get syncReconcileHint =>
      'Срок хранения истёк. Denoti повторно отправит актуальные изменения.';

  @override
  String get supportTitle => 'Поддержка';

  @override
  String get supportWrite => 'Написать нам';

  @override
  String get supportIntro =>
      'Команда Denoti получит обращение в закрытом чате Telegram.';

  @override
  String get supportTopic => 'Тема';

  @override
  String get supportBug => 'Ошибка';

  @override
  String get supportIdea => 'Идея';

  @override
  String get supportQuestion => 'Вопрос';

  @override
  String get supportMessage => 'Сообщение';

  @override
  String get supportHint => 'Что произошло или что стоит улучшить?';

  @override
  String get supportContact => 'Контакт для ответа';

  @override
  String get supportContactHint => 'Электронная почта или @username';

  @override
  String get supportNoContact => 'Без контакта мы не сможем ответить.';

  @override
  String get supportInvalidContact =>
      'Укажи действующий адрес почты или имя в Telegram в формате @username.';

  @override
  String get supportDevice => 'Добавить платформу и версию приложения';

  @override
  String get supportPrivacyTitle => 'Что отправляем';

  @override
  String get supportScreenshotAdd => 'Добавить скриншот';

  @override
  String get supportScreenshot => 'Скриншот';

  @override
  String get supportScreenshotPreview => 'Посмотреть скриншот';

  @override
  String get supportScreenshotRemove => 'Убрать скриншот';

  @override
  String get supportScreenshotError =>
      'Не удалось открыть изображение. Выбери другое.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Со скриншотом можно отправить до $limit символов. Сократи текст или убери скриншот.';
  }

  @override
  String get supportPrivacy =>
      'Прикрепляется только выбранный скриншот. Скрой пароли и коды доступа. Записи дневника и журналы ошибок автоматически не добавляются.';

  @override
  String get supportSend => 'Отправить';

  @override
  String get supportSending => 'Отправляем…';

  @override
  String get supportSent => 'Обращение доставлено';

  @override
  String get supportThanks => 'Спасибо, что помогаешь улучшать Denoti!';

  @override
  String get supportNew => 'Новое обращение';

  @override
  String get supportOffline => 'Нет сети';

  @override
  String get supportDraftSaved => 'Черновик сохранён на этом устройстве.';

  @override
  String get supportDraftError =>
      'Не удалось сохранить черновик на этом устройстве.';

  @override
  String get supportUnknown => 'Ждём подтверждения';

  @override
  String get supportUnknownDetail =>
      'Пока не знаем, доставлено ли обращение. Проверь статус, чтобы не отправлять его дважды.';

  @override
  String get supportCheck => 'Проверить статус';

  @override
  String get supportLimited =>
      'Слишком много обращений. Попробуй через минуту.';

  @override
  String get supportDailyLimit =>
      'Из этой сети можно отправить до 5 обращений за 24 часа. Попробуй позже.';

  @override
  String get supportUnavailable => 'Не удалось отправить. Попробуй позже.';

  @override
  String get supportInvalid => 'Проверь текст и контакт для ответа.';

  @override
  String get supportRetry => 'Отправить снова';

  @override
  String get supportNumber => 'Номер обращения';

  @override
  String get supportReply => 'Ответим по указанному контакту.';

  @override
  String get supportTeam => 'Команда Denoti';

  @override
  String get supportExplain =>
      'Опиши проблему или поделись идеей. Подписка для этого не нужна.';

  @override
  String get supportRequired => 'Обязательно';

  @override
  String get supportSyncTitle => 'Если изменения не появились';

  @override
  String get supportSyncOnline =>
      'Подключи оба устройства к интернету и открой на них Denoti.';

  @override
  String get supportSyncAccount =>
      'Убедись, что на обоих выбран один и тот же профиль Denoti.';

  @override
  String get supportSyncTrust =>
      'Проверь, что оба устройства доверенные и обмен нужными данными включён.';

  @override
  String get supportMine => 'Моё обращение';

  @override
  String get supportNotProvided => 'Не указано';

  @override
  String get supportCheckInfo => 'Проверка не создаст новое обращение.';

  @override
  String get supportChecking => 'Проверяем…';

  @override
  String get analyticsTitle => 'Техническая аналитика';

  @override
  String get analyticsLocal =>
      'Denoti рассчитывает статистику дневника на этом устройстве.';

  @override
  String get analyticsReport =>
      'С твоего согласия сервер синхронизации Denoti будет получать только версию приложения, платформу и категорию результата синхронизации. В отчётах нет записей дневника и идентификаторов.';

  @override
  String get analyticsRetention =>
      'Сервер хранит в памяти только общие счётчики и обнуляет их каждый день в 00:00 UTC.';

  @override
  String get analyticsToggle => 'Отправлять технические отчёты';

  @override
  String get analyticsChoice =>
      'Здесь можно в любой момент отключить отчёты. Синхронизация продолжит работать.';

  @override
  String get analyticsUnavailable =>
      'В этой сборке сервер синхронизации не настроен. Отчёты не отправляются.';

  @override
  String get planColor => 'Цвет задачи';

  @override
  String get colorAuto => 'Автоматически';

  @override
  String get colorAccent => 'Акцентный';

  @override
  String get colorLavender => 'Лавандовый';

  @override
  String get colorBlue => 'Голубой';

  @override
  String get colorMint => 'Мятный';

  @override
  String get colorGold => 'Золотистый';

  @override
  String get colorPink => 'Розовый';

  @override
  String get backupTitle => 'Зашифрованная копия';

  @override
  String get backupAutomatic => 'Автоматические копии';

  @override
  String get backupAutomaticHint =>
      'Denoti сохраняет на этом устройстве отдельную копию через 5 минут после последнего изменения.';

  @override
  String get backupAutomaticUnlock =>
      'Создай или проверь копию вручную, чтобы Denoti сохранил ключ в связке ключей этого устройства.';

  @override
  String get backupAutomaticActive =>
      'После разблокировки или перезапуска приложения копирование возобновится автоматически.';

  @override
  String get backupAutomaticKeyError =>
      'Нет доступа к ключу резервной копии в связке ключей. Ещё раз проверь копию, созданную вручную.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Автоматические копии отключены. Разблокируй Связку ключей, чтобы удалить сохранённый ключ.';

  @override
  String get backupAutomaticKeyPending => 'Проверяем связку ключей…';

  @override
  String get backupAutomaticFailed =>
      'Не удалось обновить автоматическую копию.';

  @override
  String get backupAutomaticExport => 'Сохранить автоматическую копию…';

  @override
  String get backupAutomaticLatest => 'Последняя автокопия на устройстве';

  @override
  String get backupFolderLatest => 'Последняя запись в папку';

  @override
  String get backupTimeUnknown => 'Пока нет данных';

  @override
  String get backupFolder => 'Дополнительная папка для копий';

  @override
  String get backupFolderHint =>
      'В выбранной папке на устройстве или в iCloud Drive Denoti хранит 7 последних зашифрованных копий с этого устройства.';

  @override
  String get backupFolderChoose => 'Выбрать папку…';

  @override
  String get backupFolderChange => 'Изменить папку…';

  @override
  String get backupFolderRemove => 'Отключить папку';

  @override
  String get backupFolderError =>
      'Не удаётся использовать папку. Проверь доступ или выбери другую.';

  @override
  String get backupFolderWriteError =>
      'Локальная копия сохранена. Не удалось записать дополнительную копию.';

  @override
  String get backupFolderLocal => 'Только на этом устройстве';

  @override
  String get backupAutomaticReadError => 'Не удалось загрузить настройку.';

  @override
  String get backupAutomaticError =>
      'Не удалось сохранить выбор. Попробуй ещё раз.';

  @override
  String get backupIntro =>
      'В копию входят записи дневника, голосовые записи и рисунки. Создать и проверить её можно без входа в аккаунт.';

  @override
  String get backupPasswordHint =>
      'Используй отдельный пароль длиной от 12 символов. Сохрани его в безопасном месте. Denoti не сможет его восстановить.';

  @override
  String get backupCreate => 'Создать и проверить';

  @override
  String get backupReplace => 'Заменить копию';

  @override
  String get backupReplacePrompt =>
      'Заменить предыдущую копию после успешной проверки новой?';

  @override
  String get backupVerify => 'Проверить восстановление';

  @override
  String get backupSuccess =>
      'Восстановление проверено. Записи в дневнике не изменены.';

  @override
  String get backupCreateError =>
      'Не удалось создать и проверить копию. Проверь свободное место и попробуй ещё раз.';

  @override
  String get backupVerifyError =>
      'Проверь пароль. Возможно, копия повреждена или недоступна.';

  @override
  String get backupReadError => 'Не удалось проверить наличие копии.';

  @override
  String get backupTooLarge =>
      'Дневник слишком большой для создания копии на этом устройстве.';

  @override
  String get backupExport => 'Сохранить файл…';

  @override
  String get backupExportHint =>
      'В файле будут данные на момент создания копии. Чтобы открыть его, понадобится пароль этой копии.';

  @override
  String get backupExportSuccess => 'Зашифрованный файл сохранён.';

  @override
  String get backupExportError =>
      'Не удалось сохранить файл. Проверь свободное место или выбери другую папку.';

  @override
  String get backupExportStale =>
      'Локальная копия изменилась или недоступна. Обнови данные и попробуй ещё раз.';

  @override
  String get backupImport => 'Восстановить из файла…';

  @override
  String get backupImportHint =>
      'Введи пароль выбранной копии, чтобы проверить её без изменений в дневнике.';

  @override
  String get backupImportCheck => 'Проверить файл';

  @override
  String get backupImportPreview => 'Предпросмотр';

  @override
  String get backupImportDate => 'Дата изменения файла';

  @override
  String get backupImportAttachments => 'Вложения';

  @override
  String get backupImportWarning =>
      'При восстановлении данные из копии заменят текущий дневник. Изменения, которых нет в копии, будут потеряны.';

  @override
  String get backupImportReadError =>
      'Не удалось открыть файл. Выбери доступную копию в формате .denoti.';

  @override
  String get backupImportIncompatible =>
      'Эта версия Denoti не поддерживает формат или структуру данных этой копии.';

  @override
  String get backupImportTooLarge => 'Файл превышает допустимый размер копии.';

  @override
  String get backupRestore => 'Восстановить дневник…';

  @override
  String get backupRestoreConfirm => 'Заменить дневник';

  @override
  String get backupRestoreHint =>
      'Введи пароль этой копии ещё раз, чтобы подтвердить замену. Обмен на этом устройстве отключится. В случае ошибки текущие данные сохранятся.';

  @override
  String get backupRestoreProgress => 'Восстанавливаем дневник…';

  @override
  String get backupRestoreSuccess =>
      'Дневник восстановлен. Обмен на этом устройстве отключён.';

  @override
  String get backupRestoreError =>
      'Не удалось восстановить дневник. Текущие данные сохранены.';

  @override
  String get backupRestorePasswordError =>
      'Неверный пароль копии. Попробуй ещё раз.';

  @override
  String get backupRestoreWarning =>
      'Неотправленные изменения будут удалены из очереди. Восстановленные записи останутся на этом устройстве, пока ты сам не включишь обмен.';

  @override
  String get backupRestoreAlarms =>
      'Восстановленные будильники будут поставлены на паузу.';

  @override
  String get start => 'Начать';

  @override
  String get storage => 'Хранение данных';

  @override
  String get close => 'Закрыть';

  @override
  String get macFree => 'На Mac · Бесплатно';

  @override
  String get phoneFree => 'На телефоне · Бесплатно';

  @override
  String get offline =>
      'Можно писать без интернета. Записи хранятся на этом устройстве.';

  @override
  String get comingPrice => 'Скоро · 5 \$ в месяц';

  @override
  String get planDetails =>
      'Подписка понадобится только для синхронизации дневника между устройствами.';

  @override
  String get goJournal => 'Открыть дневник';

  @override
  String get day => 'День';

  @override
  String get calendar => 'Календарь';

  @override
  String get plans => 'Планы';

  @override
  String get tasks => 'Задачи';

  @override
  String get reminders => 'Напоминания';

  @override
  String get alarms => 'Будильники';

  @override
  String get alarm => 'Будильник';

  @override
  String get alarmAdd => 'Добавить будильник';

  @override
  String get alarmNew => 'Новый будильник';

  @override
  String get alarmEdit => 'Изменить будильник';

  @override
  String get alarmDelete => 'Удалить будильник';

  @override
  String get alarmRemoveHint =>
      'Будильник и его отложенный сигнал будут удалены.';

  @override
  String get alarmName => 'Название будильника';

  @override
  String get alarmWake => 'Проснуться';

  @override
  String get alarmNext => 'Следующий сигнал';

  @override
  String get alarmEmpty => 'Будильников пока нет';

  @override
  String get alarmNoNext => 'Нет запланированных сигналов';

  @override
  String get alarmSnooze => 'Отложить на 10 мин';

  @override
  String get alarmStop => 'Остановить';

  @override
  String get alarmSnoozed => 'Отложено';

  @override
  String get alarmRinging => 'Пора';

  @override
  String get alarmTest => 'Проверить звук';

  @override
  String get alarmPermission => 'Разрешить будильники';

  @override
  String get alarmDenied =>
      'Будильники отключены в системных настройках. Расписание сохранено.';

  @override
  String get alarmFallback =>
      'На этом устройстве доступны только обычные напоминания. Звук зависит от настроек уведомлений и фокусирования.';

  @override
  String get alarmLimit =>
      'Часть сигналов не удалось запланировать. Отключи лишние будильники или сократи расписание.';

  @override
  String get alarmPast =>
      'Выбери время в будущем или измени параметры повтора.';

  @override
  String get alarmDevice => 'Где звучит будильник';

  @override
  String get alarmDeviceHint =>
      'Открой Denoti на выбранном устройстве, чтобы получить расписание и разрешить сигналы.';

  @override
  String get alarmSignal => 'Время сигнала';

  @override
  String get alarmEnabled => 'Включено';

  @override
  String get alarmDisabled => 'Выключено';

  @override
  String get alarmUnavailable =>
      'Не удалось запланировать сигнал. Проверь разрешения и попробуй ещё раз.';

  @override
  String get alarmHorizon =>
      'Для сложных расписаний Denoti заранее планирует ближайшие сигналы. Открывай приложение, чтобы добавлять следующие.';

  @override
  String get alarmUsage =>
      'Denoti использует будильники, чтобы подавать сигнал в выбранное время, даже когда экран заблокирован.';

  @override
  String get alarmPreview => 'Предпросмотр';

  @override
  String get alarmCancelSnooze => 'Отменить отсрочку';

  @override
  String get alarmCheck => 'Предпросмотр будильника';

  @override
  String get alarmMacNotice =>
      'На Mac Denoti отправляет уведомления. Звук зависит от настроек уведомлений и фокусирования. В режиме сна сигнал может не прозвучать.';

  @override
  String get alarmHaptics => 'Вибрация';

  @override
  String get alarmHapticsSystem => 'Управляется iOS';

  @override
  String get alarmTrial => 'Пробный сигнал';

  @override
  String get alarmTrialAction => 'Запланировать пробный сигнал';

  @override
  String get alarmTrialHint =>
      'Сохрани, чтобы запланировать один реальный сигнал. Он может прозвучать даже в беззвучном режиме.';

  @override
  String get alarmTrialFallback =>
      'Сохрани, чтобы запланировать одно пробное уведомление.';

  @override
  String get alarmSoundFallback =>
      'Звук недоступен. Вместо него прозвучит системный сигнал.';

  @override
  String get newReminder => 'Новое напоминание';

  @override
  String get editReminder => 'Изменить напоминание';

  @override
  String get addReminder => 'Добавить напоминание';

  @override
  String get createReminder => 'Создать напоминание';

  @override
  String get deleteReminder => 'Удалить напоминание';

  @override
  String get deleteReminderHint =>
      'Напоминание и все его будущие уведомления будут удалены.';

  @override
  String get reminderText => 'Текст напоминания';

  @override
  String get reminderPlaceholder => 'Например, полить цветы';

  @override
  String get reminderTimes => 'Время уведомлений';

  @override
  String get reminderTimeHint =>
      'До трёх раз в день. Каждое уведомление считается отдельно.';

  @override
  String get addTime => 'Добавить время';

  @override
  String get removeTime => 'Удалить время';

  @override
  String get duplicateTime => 'Это время уже выбрано';

  @override
  String get noReminderTimes =>
      'Время всех уведомлений уже прошло. Измени время или дату.';

  @override
  String get activeReminders => 'Активные';

  @override
  String get taskReminders => 'Напоминания о задачах';

  @override
  String get noReminders => 'Напоминаний пока нет';

  @override
  String get noRemindersHint => 'Выбери дни и время для уведомлений.';

  @override
  String get pauseReminder => 'Приостановить';

  @override
  String get resumeReminder => 'Возобновить';

  @override
  String get paused => 'На паузе';

  @override
  String get active => 'Активно';

  @override
  String get ended => 'Завершено';

  @override
  String get nextAlert => 'Следующее уведомление';

  @override
  String get alertSound => 'Звук';

  @override
  String get alertSounds => 'Звуки уведомлений';

  @override
  String get alerts => 'Уведомления';

  @override
  String get alertOff => 'Без уведомления';

  @override
  String get alertAtStart => 'В начале';

  @override
  String get alertBefore => 'До начала';

  @override
  String get alertDenied =>
      'Уведомления отключены. Разреши их в системных настройках.';

  @override
  String get alertFailed =>
      'Не удалось обновить уведомления. Попробуй ещё раз.';

  @override
  String get enableAlerts => 'Включить уведомления';

  @override
  String get alertEnabled => 'Уведомления разрешены';

  @override
  String get alertHorizon =>
      'Denoti планирует до 60 ближайших уведомлений. Открывай приложение, чтобы обновить расписание.';

  @override
  String get soundSystem => 'Системный';

  @override
  String get soundSilent => 'Без звука';

  @override
  String get soundInherit => 'По умолчанию';

  @override
  String get soundDew => 'Капля';

  @override
  String get soundOrbit => 'Мягкие ноты';

  @override
  String get soundChime => 'Колокольчик';

  @override
  String get soundTide => 'Прилив';

  @override
  String get soundAdd => 'Импортировать звук';

  @override
  String get soundBuiltIn => 'Встроенные звуки';

  @override
  String get soundCustom => 'Мои звуки';

  @override
  String get soundPreview => 'Прослушать';

  @override
  String get soundRemove => 'Удалить звук';

  @override
  String get soundRemoveHint =>
      'Вместо этого звука будет использоваться звук по умолчанию.';

  @override
  String get soundInvalid =>
      'Не удалось открыть звук. Выбери другой аудиофайл.';

  @override
  String get soundLimit => 'Выбери аудиофайл короче 30 секунд.';

  @override
  String get soundGroups => 'Типы уведомлений';

  @override
  String get soundAreaHint =>
      'Звук сферы имеет приоритет над звуком группы. Для отдельного напоминания можно выбрать свой звук.';

  @override
  String get soundImportHint =>
      'Аудио должно длиться меньше 30 секунд. Файл хранится на этом устройстве.';

  @override
  String get reminderLabel => 'Напоминание';

  @override
  String get planAdd => 'Добавить задачу';

  @override
  String get planNew => 'Новая задача';

  @override
  String get planCreate => 'Создать задачу';

  @override
  String get planNameHint => 'Например, прогулка у реки';

  @override
  String get planEdit => 'Изменить задачу';

  @override
  String get planRemove => 'Удалить задачу';

  @override
  String get planRemoveConfirm => 'Удалить задачу?';

  @override
  String get planOnlyThis => 'Только эту задачу';

  @override
  String get planFollowing => 'Эту и следующие';

  @override
  String get planOnce => 'Один раз';

  @override
  String get planDaily => 'Ежедневно';

  @override
  String get planWeekly => 'По дням';

  @override
  String get planWeekdays => 'По будням';

  @override
  String get planRepeat => 'Повторение';

  @override
  String get planChooseDays => 'Выбери хотя бы один день недели';

  @override
  String get planNoArea => 'Без сферы';

  @override
  String get planDate => 'Дата';

  @override
  String get planTime => 'Время';

  @override
  String get planPending => 'Запланировано';

  @override
  String get planCompleted => 'Выполнено';

  @override
  String get planEmpty => 'На этот день задач нет';

  @override
  String get planNext => 'Следующий повтор';

  @override
  String get planPrevWeek => 'Предыдущая неделя';

  @override
  String get planNextWeek => 'Следующая неделя';

  @override
  String get planError => 'Не удалось сохранить изменения. Попробуй ещё раз.';

  @override
  String get planUndo => 'Отметить невыполненной';

  @override
  String get planCheck => 'Отметить выполненной';

  @override
  String get planAllDone => 'Все задачи выполнены';

  @override
  String get planOnceHint => 'После выполнения задача не повторится.';

  @override
  String get planDailyHint => 'Задача будет появляться каждый день.';

  @override
  String get planScope => 'Что изменить?';

  @override
  String get planSeriesHint => 'Предыдущие дни останутся без изменений.';

  @override
  String get repeatNone => 'Не повторять';

  @override
  String get repeatWeekends => 'По выходным';

  @override
  String get repeatWeekly => 'Еженедельно';

  @override
  String get repeatMonthly => 'Ежемесячно';

  @override
  String get repeatYearly => 'Ежегодно';

  @override
  String get repeatCustom => 'Своё расписание';

  @override
  String get repeatCustomHint => 'Интервал, дни недели или месяца';

  @override
  String get repeatApply => 'Применить';

  @override
  String get repeatEnd => 'Завершение';

  @override
  String get repeatNever => 'Никогда';

  @override
  String get repeatUnlimited => 'Без даты окончания';

  @override
  String get repeatUntil => 'В определённую дату';

  @override
  String get repeatCount => 'По числу повторов';

  @override
  String get repeatCountHint => 'Каждый повтор учитывается отдельно.';

  @override
  String get repeatInclusive => 'Включая эту дату';

  @override
  String get repeatEndTitle => 'Когда завершить повторение?';

  @override
  String get repeatDays => 'Дни';

  @override
  String get repeatWeeks => 'Недели';

  @override
  String get repeatMonths => 'Месяцы';

  @override
  String get repeatYears => 'Годы';

  @override
  String get repeatDayUnit => 'дн.';

  @override
  String get repeatWeekUnit => 'нед.';

  @override
  String get repeatMonthUnit => 'мес.';

  @override
  String get repeatYearUnit => 'г.';

  @override
  String get repeatEvery => 'Повторять раз в';

  @override
  String get repeatOnDays => 'Дни недели';

  @override
  String get repeatByDate => 'По числу';

  @override
  String get repeatByWeekday => 'По дню недели';

  @override
  String get repeatOrdinal => 'Неделя месяца';

  @override
  String get repeatFirst => 'Первый';

  @override
  String get repeatSecond => 'Второй';

  @override
  String get repeatThird => 'Третий';

  @override
  String get repeatFourth => 'Четвёртый';

  @override
  String get repeatLast => 'Последний';

  @override
  String get repeatDayOfMonth => 'День месяца';

  @override
  String get repeatSchedule => 'Расписание';

  @override
  String get repeatNoDates =>
      'Нет подходящих дат. Измени правило или дату окончания.';

  @override
  String get repeatMonday => 'Неделя начинается в понедельник.';

  @override
  String get repeatUpcoming => 'Ближайшие даты';

  @override
  String get repeatShortMonth =>
      'Если выбранного числа нет, задача придётся на последний день месяца. Для следующих повторов сохранится выбранное число.';

  @override
  String repeatEveryDays(String value) {
    return 'Раз в $value дн.';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'Раз в $value нед.';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'Раз в $value мес.';
  }

  @override
  String repeatEveryYears(String value) {
    return 'Раз в $value г.';
  }

  @override
  String repeatOnDate(String value) {
    return '$value-го числа';
  }

  @override
  String repeatUpTo(String value) {
    return 'До $value включительно';
  }

  @override
  String repeatAfter(String value) {
    return 'После $value повт.';
  }

  @override
  String get stats => 'Статистика';

  @override
  String get apps => 'Приложения';

  @override
  String get usageDevices => 'По устройствам';

  @override
  String get usagePhone => 'Телефон';

  @override
  String get usageComputer => 'Компьютер';

  @override
  String get usageSum => 'Сумма времени на устройствах';

  @override
  String get usageSumHint =>
      'При одновременном использовании время на каждом устройстве учитывается отдельно. Лимиты действуют независимо.';

  @override
  String get usageShare => 'Делиться итогами';

  @override
  String get usageShareHint =>
      'Передаются только время за день и тип устройства, без названий приложений. Если отключить обмен, итоги исчезнут после синхронизации.';

  @override
  String get usageManual => 'Ввести время за день';

  @override
  String get usageManualSource => 'Введено вручную';

  @override
  String get usageAppleHint =>
      'Apple показывает экранное время только в системном отчёте. Чтобы видеть время iPhone на компьютере, введи итог за день вручную.';

  @override
  String get usageWaiting => 'Включи обмен итогами на обоих устройствах.';

  @override
  String get usageNoSource => 'Устройство не передало данные за этот период.';

  @override
  String get usageUpdated => 'Обновлено';

  @override
  String get usageInvalid => 'Укажи время от 0 до 24 часов.';

  @override
  String get usageNotConnected =>
      'Для обмена подключи устройства к синхронизации Denoti.';

  @override
  String get usageUpgrade =>
      'Сервер и оба устройства должны поддерживать обмен итогами.';

  @override
  String get usagePartial => 'Учтены только дни с данными.';

  @override
  String get usageClear => 'Удалить итог за день';

  @override
  String get usageDeviceLocal => 'Это устройство';

  @override
  String get usageAutomatic => 'Автоматически';

  @override
  String get usageOff => 'Учёт времени выключен';

  @override
  String get appTimeTitle => 'Время в приложениях';

  @override
  String get appTimeEmpty => 'За этот период пока нет данных';

  @override
  String get appTimeUnavailable =>
      'Автоматический учёт в этой версии недоступен.';

  @override
  String get appTimePermission => 'Разрешить учёт времени?';

  @override
  String get appTimeConsent =>
      'Предоставь Denoti доступ к экранному времени. Разрешение можно отозвать в системных настройках.';

  @override
  String get appTimeAndroidConsent =>
      'В настройках Android предоставь Denoti доступ к статистике использования. Данные по отдельным приложениям остаются на устройстве. Итоги за день передаются только с твоего согласия.';

  @override
  String get appTimeAndroidSettings => 'Открыть настройки';

  @override
  String get appTimeAndroidAlerts =>
      'Приложение останется доступным. Android может доставлять уведомления с задержкой.';

  @override
  String get appTimeAndroidTask =>
      'В отчёте учитывается всё время в приложении. Таймер задачи работает отдельно.';

  @override
  String get appTimeAllow => 'Предоставить доступ';

  @override
  String get appTimeDenied =>
      'Доступ к экранному времени отключён. Проверь системные настройки.';

  @override
  String get appTimeCheck => 'Проверить доступ';

  @override
  String get appTimeAppleGuide =>
      'В настройках открой «Экранное время» и включи «Активность приложений и сайтов». Система учитывает время, даже когда Denoti закрыт.';

  @override
  String get appTimePrivacy => 'Denoti не читает содержимое экрана.';

  @override
  String get appTimeTracking => 'Учёт времени';

  @override
  String get appTimeTrackingHint =>
      'После включения этой функции Denoti учитывает время в активном приложении, пока работает на Mac. Данные по отдельным приложениям остаются на устройстве. Итоги за день передаются только с твоего согласия.';

  @override
  String get appTimeDesktopHint =>
      'Пока Denoti работает, он учитывает время в активном приложении. Данные по отдельным приложениям остаются на устройстве. Итоги за день передаются только с твоего согласия.';

  @override
  String get appTimeWayland =>
      'В этом сеансе Wayland Denoti не может определить активное приложение. Можно воспользоваться таймером задачи или перейти в сеанс X11.';

  @override
  String get appTimeIdle =>
      'Учёт приостанавливается после 5 минут бездействия.';

  @override
  String get appTimeWaiting =>
      'Открой другое приложение на несколько секунд, затем вернись сюда.';

  @override
  String get appTimeError =>
      'Не удалось обновить учёт времени. Попробуй ещё раз.';

  @override
  String get appTimeManual =>
      'Чтобы отслеживать время вручную, запусти таймер в задаче.';

  @override
  String get appTimeTasks => 'Перейти к задачам';

  @override
  String get appTimeLink => 'Связь с дневником';

  @override
  String get appTimeByArea => 'По сферам';

  @override
  String get appTimeUnlinked => 'Без привязки';

  @override
  String get appTimeAutomatic =>
      'Всё время использования приложения относится к выбранной сфере.';

  @override
  String get appTimeDuringTask =>
      'Учитывается только время в приложении, пока работает таймер выбранной задачи или её подзадачи. Сам таймер не меняется.';

  @override
  String get appTimeSelectApps => 'Выбрать приложения';

  @override
  String get appTimeFilterHint =>
      'Выбери отдельные приложения без категорий и сайтов. В отчёте всё время их использования показано отдельно от таймера.';

  @override
  String get appTimeNoTask => 'Без задачи';

  @override
  String get appTimeLinkError =>
      'Не удалось изменить привязку. Попробуй ещё раз.';

  @override
  String get appTimeAllApps => 'Все приложения';

  @override
  String get appRules => 'Общие правила';

  @override
  String get appRuleName => 'Название правила';

  @override
  String get appRuleCreate => 'Создать общее правило';

  @override
  String get appRuleUse => 'Применить правило';

  @override
  String get appRulesHint =>
      'Название правила, лимит, напоминания и привязка синхронизируются между проверенными устройствами. Выбери приложение отдельно на каждом устройстве. Время использования и настройки блокировки сохраняются только на этом устройстве.';

  @override
  String get appRuleStop => 'Отвязать приложение';

  @override
  String get appRuleStopHint =>
      'Текущие настройки останутся на этом устройстве.';

  @override
  String get appRuleDelete => 'Удалить правило на всех устройствах?';

  @override
  String get appRulePending => 'Просмотреть изменения';

  @override
  String get appRulesUpdate =>
      'Чтобы делиться правилами, обнови Denoti на обоих устройствах и на сервере.';

  @override
  String get appRulesOffline =>
      'Включи синхронизацию дневника, чтобы делиться правилами.';

  @override
  String get appRulePrivate =>
      'Эту привязку нельзя передать на другие устройства.';

  @override
  String get appLimits => 'Лимиты времени';

  @override
  String get appLimit => 'Лимит времени';

  @override
  String get appLimitAdd => 'Добавить лимит';

  @override
  String get appLimitRemove => 'Удалить лимит';

  @override
  String get appLimitDaily => 'На день';

  @override
  String get appLimitWeekly => 'На неделю';

  @override
  String get appLimitMonthly => 'На месяц';

  @override
  String get appLimitCustom => 'Свой период';

  @override
  String get appLimitGoal => 'Цель на период';

  @override
  String get appLimitLeft => 'Осталось';

  @override
  String get appLimitReached => 'Лимит исчерпан';

  @override
  String get appLimitOver => 'Превышение';

  @override
  String get appLimitUpcoming => 'Ещё не начался';

  @override
  String get appLimitEnded => 'Период завершён';

  @override
  String get appLimitUsed => 'Использовано';

  @override
  String get appLimitHint =>
      'Лимит показывает время использования приложения за выбранный период. Приложение останется доступным.';

  @override
  String get appLimitSelect => 'Выбери одно приложение без категорий и сайтов.';

  @override
  String get appLimitError => 'Не удалось обновить лимиты. Попробуй ещё раз.';

  @override
  String get appLimitMax => 'Максимум';

  @override
  String get appLimitAtEnd => 'Когда лимит исчерпан';

  @override
  String get appLimitNotifyHint =>
      'Уведомим, когда время закончится. Можно также получить предупреждение заранее.';

  @override
  String appLimitWarning(int minutes) {
    return 'До исчерпания лимита осталось $minutes мин.';
  }

  @override
  String get appLimitRestrict => 'Ограничить доступ';

  @override
  String get appLimitRestricted => 'Доступ ограничен';

  @override
  String appLimitRestore(String date) {
    return 'Доступ восстановится $date в 00:00.';
  }

  @override
  String get appLimitRestrictHint =>
      'Когда время закончится, «Экранное время» заблокирует доступ к приложению.';

  @override
  String get appLimitAlertsOnly => 'Только уведомления';

  @override
  String get appLimitRestrictError =>
      'Не удалось настроить ограничение. Проверь доступ к экранному времени и попробуй ещё раз.';

  @override
  String get appLimitGoalHint =>
      'Для периодов дольше 7 дней на этом устройстве доступен только просмотр времени без уведомлений и блокировки приложения.';

  @override
  String get appLimitMonitorError =>
      'Не удалось включить уведомления для этого лимита. Попробуй отключить другой лимит или изменить период.';

  @override
  String get settings => 'Настройки';

  @override
  String get settingsJournal => 'Мой дневник';

  @override
  String get settingsData => 'Мои данные';

  @override
  String get settingsOffline => 'Работает без интернета';

  @override
  String get settingsOn => 'Включено';

  @override
  String get settingsOff => 'Выключено';

  @override
  String get settingsVisibleAreas => 'В дневнике';

  @override
  String get settingsCustomSounds => 'Изменённые звуки';

  @override
  String get settingsSystemSounds => 'Системные звуки';

  @override
  String get settingsSync => 'Синхронизация';

  @override
  String get settingsSoon => 'Скоро';

  @override
  String get settingsFree => 'Бесплатно';

  @override
  String get settingsNow => 'Сейчас';

  @override
  String get settingsPrice => '5 \$ в месяц';

  @override
  String get settingsPhone => 'На телефоне';

  @override
  String get settingsMac => 'На Mac';

  @override
  String get settingsSyncInfo =>
      'При открытии Denoti изменения поступают автоматически, даже если другое устройство не в сети.';

  @override
  String get protectTitle => 'Защита приложения';

  @override
  String get protectEnabled => 'Дневник защищён';

  @override
  String get protectDisabled => 'Доступ без пароля';

  @override
  String get protectIntro =>
      'Создай пароль, чтобы защитить свой дневник на этом устройстве.';

  @override
  String get protectLocal => 'Пароль действует на этом устройстве.';

  @override
  String get protectUnlocking => 'Разблокировка';

  @override
  String get protectAppPassword => 'Пароль приложения';

  @override
  String get protectPassword => 'Пароль';

  @override
  String get protectCreate => 'Создать пароль';

  @override
  String get protectChange => 'Изменить пароль';

  @override
  String get protectDisable => 'Отключить защиту';

  @override
  String get protectDisableHint =>
      'После отключения защиты дневник будет открываться без пароля.';

  @override
  String get protectBioHint => 'Вместо ввода пароля';

  @override
  String get protectBioUnavailable => 'Биометрия недоступна. Введи пароль.';

  @override
  String get protectBioReason => 'Подтверди доступ к дневнику Denoti.';

  @override
  String get protectConfirm => 'Подтверди доступ';

  @override
  String get protectAuto => 'Автоблокировка';

  @override
  String get protectWhen =>
      'Когда блокировать дневник после выхода из приложения?';

  @override
  String get protectNow => 'Сразу';

  @override
  String get protectOne => 'Через 1 минуту';

  @override
  String get protectFive => 'Через 5 минут';

  @override
  String get protectLock => 'Заблокировать сейчас';

  @override
  String get protectNew => 'Новый пароль';

  @override
  String get protectHeading => 'Пароль для дневника';

  @override
  String get protectCurrent => 'Текущий пароль';

  @override
  String get protectRepeat => 'Повтори пароль';

  @override
  String get protectMinimum => 'Не менее 8 символов';

  @override
  String get protectMatches => 'Пароли совпадают';

  @override
  String get protectMismatch => 'Пароли не совпадают';

  @override
  String get protectSave => 'Сохранить пароль';

  @override
  String get protectSaved => 'Пароль сохранён';

  @override
  String get protectChanged => 'Пароль изменён';

  @override
  String get protectNext => 'При следующем входе введи новый пароль.';

  @override
  String get protectCheck => 'Проверить блокировку';

  @override
  String get protectCheckHint =>
      'Заблокируй дневник сейчас, чтобы увидеть экран входа.';

  @override
  String get protectLocked => 'Дневник заблокирован';

  @override
  String get protectEnter => 'Введи пароль приложения.';

  @override
  String get protectOpen => 'Открыть дневник';

  @override
  String get protectInvalid => 'Неверный пароль. Попробуй ещё раз.';

  @override
  String get protectWait =>
      'Слишком много попыток. Подожди несколько минут или восстанови доступ.';

  @override
  String get protectForgot => 'Не помнишь пароль?';

  @override
  String get protectRecover => 'Восстановить доступ';

  @override
  String get protectRecoveryHint =>
      'Пароль можно сбросить, подтвердив личность на этом устройстве. Это может сделать любой, кто знает код или пароль устройства.';

  @override
  String get protectRecoveryReason =>
      'Подтверди личность, чтобы сбросить пароль Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Не удалось подтвердить личность. Проверь настройки безопасности устройства.';

  @override
  String get protectError =>
      'Не удалось проверить настройки защиты. Попробуй ещё раз.';

  @override
  String get protectShow => 'Показать пароль';

  @override
  String get protectHide => 'Скрыть пароль';

  @override
  String get protectBiometrics => 'Биометрия';

  @override
  String protectBiometricLogin(String method) {
    return 'Вход с $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Введи пароль приложения или используй $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'При следующем входе введи новый пароль или используй $method.';
  }

  @override
  String get myDay => 'Мой день';

  @override
  String get today => 'Сегодня';

  @override
  String get yesterday => 'Вчера';

  @override
  String get moodTitle => 'Как прошёл день?';

  @override
  String get mood1 => 'Очень плохо';

  @override
  String get mood2 => 'Плохо';

  @override
  String get mood3 => 'Нормально';

  @override
  String get mood4 => 'Хорошо';

  @override
  String get mood5 => 'Отлично';

  @override
  String get note => 'Моя заметка';

  @override
  String get noteHint => 'Что запомнилось сегодня?';

  @override
  String get save => 'Сохранить';

  @override
  String get saveError => 'Не удалось сохранить запись. Попробуй ещё раз.';

  @override
  String get readError =>
      'Не удалось загрузить записи. Они по-прежнему хранятся на этом устройстве.';

  @override
  String get retry => 'Попробовать ещё раз';

  @override
  String get themeTitle => 'Тема оформления';

  @override
  String get themeLocalOnly => 'Тема только на этом устройстве';

  @override
  String get themeLocalHint =>
      'Выключи, чтобы вернуть последнюю тему аккаунта.';

  @override
  String get themeSharedHint =>
      'Сейчас тема общая. Если включить, здесь останется текущая тема.';

  @override
  String get themeOrbit => 'Орбита';

  @override
  String get themePorcelain => 'Фарфор';

  @override
  String get themeShchedryk => 'Щедрик';

  @override
  String get themeAfterglow => 'Послесвечение';

  @override
  String get themeMatcha => 'Матча';

  @override
  String get themeStandard => 'Основные';

  @override
  String get themeHoliday => 'Праздничные';

  @override
  String themeBase(String name) {
    return 'Основная тема · $name';
  }

  @override
  String themeActive(String name) {
    return 'Сейчас · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return '$date вернётся «$name»';
  }

  @override
  String themeUntil(String date) {
    return 'До $date включительно';
  }

  @override
  String get holidayEnabled => 'Менять тему в праздники';

  @override
  String get holidayHint => 'За 7 дней до праздника и 7 дней после';

  @override
  String get holidayCalendar => 'Календарь праздников';

  @override
  String get holidayAutomatic => 'Автоматически';

  @override
  String get holidayInternational => 'Международные праздники';

  @override
  String holidayDeviceRegion(String name) {
    return 'Регион устройства · $name';
  }

  @override
  String get holidayLanguageHint => 'Язык приложения не изменится';

  @override
  String get holidayRegionSearch => 'Страна или регион';

  @override
  String get holidayRegions => 'Страны и регионы';

  @override
  String get holidayNow => 'Сейчас';

  @override
  String get holidayUpNext => 'Следующая тема';

  @override
  String holidayFrom(String date, String name) {
    return 'С $date — $name';
  }

  @override
  String get holidayPreview => 'Предпросмотр';

  @override
  String get holidayPreviewAction => 'Посмотреть тему';

  @override
  String get holidayPreviewTitle => 'Просмотр тем';

  @override
  String get holidayBrowse => 'Все праздники';

  @override
  String get holidayCatalog => 'Праздничные темы';

  @override
  String get holidayPreviewHint => 'Просмотр не меняет основную тему';

  @override
  String get holidaySearch => 'Название праздника';

  @override
  String get holidayEndPreview => 'Завершить просмотр';

  @override
  String get holidayDisable => 'Отключить праздничные темы';

  @override
  String get holidayEmpty => 'Праздничных тем пока нет';

  @override
  String get holidayEmptyHint =>
      'Когда появятся первые темы, здесь можно будет включить автоматическую смену.';

  @override
  String get holidayBackToStandard => 'К основным темам';

  @override
  String get holidayNoResults => 'Ничего не найдено';

  @override
  String get holidayNoUpcoming => 'Нет запланированных изменений';

  @override
  String get holidayLocalHint => 'Темы и календарь сохранены здесь';

  @override
  String get holidaySharedHint =>
      'Темы и календарь праздников синхронизируются между совместимыми устройствами';

  @override
  String get holidayNewYear => 'Новый год';

  @override
  String get holidayChristmas => 'Рождество';

  @override
  String get holidayEaster => 'Пасха';

  @override
  String get holidayValentinesDay => 'День влюблённых';

  @override
  String get holidayHalloween => 'Хэллоуин';

  @override
  String get holidayLabourDay => 'День труда';

  @override
  String get holidayPolandConstitution => 'День Конституции Польши';

  @override
  String get holidayVyshyvanka => 'День вышиванки';

  @override
  String get holidayUkraineConstitution => 'День Конституции Украины';

  @override
  String get holidayUkraineIndependence => 'День Независимости Украины';

  @override
  String get holidaySaintNicholas => 'День святого Николая';

  @override
  String get holidaySpringFestival => 'Праздник весны';

  @override
  String get holidaySeollal => 'Соллаль';

  @override
  String get holidayTet => 'Тет';

  @override
  String get holidaySongkran => 'Сонгкран';

  @override
  String get holidayEidAlFitr => 'Ураза-байрам';

  @override
  String get holidayEidAlAdha => 'Курбан-байрам';

  @override
  String get holidayDiwali => 'Дивали';

  @override
  String get holidayHoli => 'Холи';

  @override
  String get holidayThanksgiving => 'День благодарения';

  @override
  String get holidayCanadaDay => 'День Канады';

  @override
  String get holidayUsIndependence => 'День независимости США';

  @override
  String get holidayQuebecNationalDay => 'Национальный праздник Квебека';

  @override
  String get holidayBastilleDay => 'Национальный праздник Франции';

  @override
  String get holidayKingsDay => 'День короля';

  @override
  String get holidayBelgiumNationalDay => 'Национальный праздник Бельгии';

  @override
  String get holidayGermanUnity => 'День германского единства';

  @override
  String get holidayPolandIndependence => 'День независимости Польши';

  @override
  String get holidayItalyRepublic => 'День Республики в Италии';

  @override
  String get holidayFerragosto => 'Феррагосто';

  @override
  String get holidayThreeKings => 'День трёх королей';

  @override
  String get holidaySpainNationalDay => 'Национальный праздник Испании';

  @override
  String get holidayPortugalFreedom => 'День свободы';

  @override
  String get holidayPortugalDay => 'День Португалии';

  @override
  String get holidayBrazilCarnival => 'Карнавал в Бразилии';

  @override
  String get holidayBrazilIndependence => 'День независимости Бразилии';

  @override
  String get holidayMexicoIndependence => 'День независимости Мексики';

  @override
  String get holidayDayOfTheDead => 'День мёртвых';

  @override
  String get holidayLanternFestival => 'Праздник фонарей';

  @override
  String get holidayDragonBoat => 'Праздник драконьих лодок';

  @override
  String get holidayMidAutumn => 'Праздник середины осени';

  @override
  String get holidayChuseok => 'Чхусок';

  @override
  String get holidayGreeneryDay => 'День зелени';

  @override
  String get holidayChildrensDay => 'День детей';

  @override
  String get holidayMarineDay => 'День моря';

  @override
  String get holidayMountainDay => 'День гор';

  @override
  String get holidayHangulDay => 'День хангыля';

  @override
  String get holidayTetTrungThu => 'Тет Чунг Тху';

  @override
  String get holidayVietnamIndependence => 'День независимости Вьетнама';

  @override
  String get holidayLoyKrathong => 'Лой Кратонг';

  @override
  String get holidayIndiaRepublic => 'День Республики Индия';

  @override
  String get holidayIndiaIndependence => 'День независимости Индии';

  @override
  String get holidayDurgaPuja => 'Дурга-пуджа';

  @override
  String get holidayBengaliNewYear => 'Бенгальский Новый год';

  @override
  String get holidayNyepi => 'Ньепи';

  @override
  String get holidayWaisak => 'Весак';

  @override
  String get holidayIndonesiaIndependence => 'День независимости Индонезии';

  @override
  String get holidayBangladeshIndependence => 'День независимости Бангладеш';

  @override
  String get holidayUaeUnion => 'День Союза ОАЭ';

  @override
  String get holidayShamElNessim => 'Шам-эль-Нессим';

  @override
  String get holidayTurkeyChildren => 'День национального суверенитета и детей';

  @override
  String get holidayTurkeyRepublic => 'День Республики в Турции';

  @override
  String get holidaySaintDavid => 'День святого Давида';

  @override
  String get holidaySaintGeorge => 'День святого Георгия';

  @override
  String get holidayWomensDay => 'Международный женский день';

  @override
  String get holidaySaintPatrick => 'День святого Патрика';

  @override
  String get holidayAprilFools => 'День смеха';

  @override
  String get holidayInternationalCatDay => 'Международный день кошек';

  @override
  String get holidayInternationalDogDay => 'Международный день собак';

  @override
  String get holidayWorldTourismDay => 'Всемирный день туризма';

  @override
  String get holidayInternationalCoffeeDay => 'Международный день кофе';

  @override
  String get holidayInternationalMusicDay => 'Международный день музыки';

  @override
  String get holidayWorldSmileDay => 'Всемирный день улыбки';

  @override
  String get holidayWorldAnimalDay => 'Всемирный день животных';

  @override
  String get holidayWorldKindnessDay => 'Всемирный день доброты';

  @override
  String get holidayInternationalMensDay => 'Международный мужской день';

  @override
  String get holidayInternationalHappinessDay => 'Международный день счастья';

  @override
  String get holidayWorldHealthDay => 'Всемирный день здоровья';

  @override
  String get holidayEarthDay => 'День Земли';

  @override
  String get holidayWorldBookDay => 'Всемирный день книги';

  @override
  String get holidayMothersDay => 'День матери';

  @override
  String get holidayInternationalFamilyDay => 'Международный день семей';

  @override
  String get holidayWorldOceansDay => 'Всемирный день океанов';

  @override
  String get holidayFathersDay => 'День отца';

  @override
  String get holidayInternationalYogaDay => 'Международный день йоги';

  @override
  String get holidayInternationalFriendshipDay => 'Международный день дружбы';

  @override
  String get holidayInternationalPeaceDay => 'Международный день мира';

  @override
  String get holidayWorldMentalHealthDay =>
      'Всемирный день психического здоровья';

  @override
  String get holidayWorldChildrensDay => 'Всемирный день ребёнка';

  @override
  String get holidayWorldMeditationDay => 'Всемирный день медитации';

  @override
  String get holidayUkraineUnity => 'День Соборности Украины';

  @override
  String get holidayUkraineTrinity => 'Троица';

  @override
  String get holidayIvanKupala => 'Ивана Купала';

  @override
  String get holidayUkraineStatehood => 'День Украинской Государственности';

  @override
  String get holidayUkraineFlag => 'День Государственного Флага Украины';

  @override
  String get holidayUkraineDefenders => 'День защитников и защитниц Украины';

  @override
  String get holidayUkraineArmedForces => 'День Вооружённых Сил Украины';

  @override
  String get holidayBirthday => 'День рождения';

  @override
  String get holidayBirthdaySet => 'Указать дату';

  @override
  String get holidayBirthdayHint =>
      'Сохраняются только день и месяц. Тема появится на этом устройстве только в ваш день рождения.';

  @override
  String get holidayBirthdayRemove => 'Убрать дату';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Язык системы';

  @override
  String get languageSyncHint =>
      'Язык синхронизируется в рамках аккаунта. С опцией «Язык системы» каждое устройство использует свой язык.';

  @override
  String get searchLanguage => 'Найти язык';

  @override
  String get noResults => 'Языки не найдены';

  @override
  String get preferences => 'Предпочтения';

  @override
  String get localOnly => 'Только на этом устройстве';

  @override
  String get monthEmpty => 'В этом месяце пока нет записей';

  @override
  String get weekEmpty => 'Добавь первую запись, чтобы увидеть статистику.';

  @override
  String get entries => 'Записи';

  @override
  String get lastWeek => 'Последние 7 дней';

  @override
  String get averageMood => 'Среднее настроение';

  @override
  String get mood => 'Настроение';

  @override
  String get notes => 'Заметки';

  @override
  String get noEntry => 'За этот день нет записи';

  @override
  String get editDay => 'Открыть в разделе «День»';

  @override
  String get statsAllTime => 'Всё время';

  @override
  String get statsCustomDates => 'Свои даты';

  @override
  String get statsEmptyRange => 'За эти даты данных нет';

  @override
  String get statsCompare => 'Сравнить с предыдущим периодом';

  @override
  String get statsReset => 'Сбросить';

  @override
  String get statsAreas => 'Сферы';

  @override
  String get statsMyAi => 'Мой ИИ';

  @override
  String get statsCards => 'Настроить показатели';

  @override
  String get statsByArea => 'Показатели по сферам';

  @override
  String get statsCompletedDaily => 'Выполнено по дням';

  @override
  String get statsRemaining => 'Осталось';

  @override
  String get statsMultiHint =>
      'Нажми на название для одной сферы или отметь несколько.';

  @override
  String get statsSeparate => 'Фокус и время таймеров считаем отдельно.';

  @override
  String get statsLow => 'Минимум';

  @override
  String get statsHigh => 'Максимум';

  @override
  String get statsDaily => 'По дням';

  @override
  String get statsSavedTimers => 'Сохранённое время таймеров';

  @override
  String get statsTimerHint =>
      'При завершении задачи таймеры ставятся на паузу, а учтённое время сохраняется.';

  @override
  String get statsShortGoals => 'Цели';

  @override
  String get statsShortFocus => 'Фокус';

  @override
  String get statsShortMeetings => 'Встречи';

  @override
  String get statsAiIntro =>
      'Выбери период, сферы и показатели. Проверь отчёт, скопируй его вместе с запросом и вставь в чат со своим ИИ.';

  @override
  String get statsAiPrompt =>
      'Это отчёт из моего дневника Denoti. Ответь по-русски, опираясь только на приведённые данные. Если в отчёте есть вопрос, сначала ответь на него. Выяви закономерности, по возможности сравни периоды и предложи два конкретных шага на будущее. Укажи, где данных не хватает, и не считай пропуски нулями.';

  @override
  String get statsAiNoteCount => 'Количество заметок';

  @override
  String get statsAiDaysWithData => 'Только дни с данными';

  @override
  String get statsAiWeeklyGoals => 'Цели на неделю';

  @override
  String get statsAiSummary => 'Сводка';

  @override
  String get statsAiMetrics => 'Что добавить';

  @override
  String get statsAiQuestion => 'Вопрос для ИИ';

  @override
  String get statsAiTemplates => 'Шаблоны вопросов';

  @override
  String get statsAiPatterns => 'Найди закономерности';

  @override
  String get statsAiCompare => 'Сравни периоды';

  @override
  String get statsAiPlan => 'Предложи план';

  @override
  String get statsAiNoQuestion => 'Без вопроса';

  @override
  String get statsAiExcluded => 'В отчёт не входят';

  @override
  String get statsAiPrivate =>
      'Тексты записей и заметок, вложения, названия задач и своих сфер, приватные трекеры, данные Apple Health, экранное время и события календаря. Из сферы «Отношения» в отчёт попадают только оценки сердечками.';

  @override
  String get statsAiOpen => 'Посмотреть отчёт';

  @override
  String get statsAiPreview => 'Предпросмотр';

  @override
  String get statsAiMissing => '—  Нет значения за этот день';

  @override
  String get statsAiSelect => 'Выбери хотя бы один показатель';

  @override
  String get statsAiNoData => 'Нет данных для отчёта';

  @override
  String get statsAiCopied => 'Отчёт скопирован';

  @override
  String get statsAiFailed =>
      'Не удалось поделиться отчётом. Попробуй другой способ.';

  @override
  String get statsOverview => 'Обзор';

  @override
  String get calendarAll => 'Все сферы';

  @override
  String get calendarDots => 'Точки';

  @override
  String get calendarScores => 'Оценки';

  @override
  String get calendarFaces => 'Смайлы';

  @override
  String get calendarFilter => 'Сфера';

  @override
  String get calendarFilterHint => 'Что показывать под датами?';

  @override
  String get calendarMood => 'Настроение дня';

  @override
  String get calendarUnrated => 'Без оценки';

  @override
  String get calendarAreaEmpty => 'За этот день в этой сфере нет записи';

  @override
  String get calendarDotsHint => 'Точка отмечает день с записью.';

  @override
  String get calendarHeartHint => 'Сердце показывает оценку за день.';

  @override
  String get calendarAreaScore => 'Оценка сферы';

  @override
  String get calendarDayDetails => 'Запись за день';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String get dataInfo => 'Твой дневник';

  @override
  String get recentEntries => 'Последние записи';

  @override
  String get back => 'Назад';

  @override
  String get noMood => 'Настроение не выбрано';

  @override
  String get editLanguage => 'Изменить язык';

  @override
  String get migrationWarning =>
      'Некоторые старые записи не удалось перенести. Оригиналы остались на этом устройстве.';

  @override
  String get done => 'Готово';

  @override
  String get areas => 'Сферы дня';

  @override
  String get manageAreas => 'Настроить сферы';

  @override
  String get manage => 'Настроить';

  @override
  String get addArea => 'Добавить сферу';

  @override
  String get editArea => 'Изменить сферу';

  @override
  String get areaName => 'Название';

  @override
  String get areaExample => 'Например, чтение';

  @override
  String get areaScale => 'Шкала оценки';

  @override
  String get faces => 'Смайлики';

  @override
  String get points => 'Баллы 1–5';

  @override
  String get hearts => 'Сердца';

  @override
  String get heartLow => 'Сложно';

  @override
  String get heartHigh => 'Вместе';

  @override
  String get scaleHint =>
      'Новая шкала будет действовать только для новых оценок. Предыдущие сохранятся в исходном формате.';

  @override
  String get metricName => 'Дополнительное числовое поле';

  @override
  String get metricExample => 'Например, страницы';

  @override
  String get unit => 'Единица измерения';

  @override
  String get showInJournal => 'Показывать в дневнике';

  @override
  String get saveArea => 'Сохранить сферу';

  @override
  String get emptyName => 'Введи название';

  @override
  String get duplicateName => 'Сфера с таким названием уже есть';

  @override
  String get hidden => 'Скрыта';

  @override
  String get moveUp => 'Выше';

  @override
  String get moveDown => 'Ниже';

  @override
  String get work => 'Работа';

  @override
  String get sport => 'Спорт';

  @override
  String get love => 'Отношения';

  @override
  String get sleep => 'Сон';

  @override
  String get duration => 'Длительность';

  @override
  String get minutes => 'мин';

  @override
  String get hours => 'ч';

  @override
  String get walk => 'Прогулка';

  @override
  String get draft => 'Черновик';

  @override
  String get savedState => 'Сохранено';

  @override
  String get dayEdit => 'Редактировать';

  @override
  String get dayDiscard => 'Отменить изменения';

  @override
  String get dayDiscardTitle => 'Удалить черновик?';

  @override
  String get dayDiscardHint =>
      'Несохранённые изменения за этот день будут потеряны. Сохранённая запись останется.';

  @override
  String get dayDelete => 'Удалить запись';

  @override
  String dayDeleteTitle(String date) {
    return 'Удалить запись за $date?';
  }

  @override
  String get dayDeleteHint =>
      'Настроение, текст записи, оценки и комментарии по сферам и черновик за этот день будут удалены. Привязанные заметки и история трекеров сохранятся. Это действие нельзя отменить.';

  @override
  String get dayDeleted => 'Запись удалена';

  @override
  String get dayDraftError => 'Не удалось сохранить черновик на устройстве.';

  @override
  String get dayInvalidFields => 'Проверь значения в полях сфер';

  @override
  String get dayDeleteError => 'Не удалось удалить запись. Попробуй ещё раз.';

  @override
  String get dayActions => 'Действия с записью';

  @override
  String get dayReadOnly => 'Только просмотр';

  @override
  String get dayOlderDrafts => 'Предыдущие черновики';

  @override
  String get dayReadOnlyHint =>
      'Можно редактировать записи за сегодня и пять предыдущих дней.';

  @override
  String get dayGoalAdd => 'Добавить цель';

  @override
  String get dayGoalHint => 'Например, гулять трижды в неделю.';

  @override
  String get dayGoalWalk => 'Больше гулять';

  @override
  String get dayGoalWork => 'Заметка о работе';

  @override
  String get dayGoalFrequency => 'Дней в неделю';

  @override
  String get dayGoalMinutes => 'Минимальная длительность прогулки';

  @override
  String get dayGoalSave => 'Сохранить цель';

  @override
  String get dayGoalEdit => 'Изменить цель';

  @override
  String get dayGoalRemove => 'Удалить цель';

  @override
  String get dayGoalRule =>
      'Учитываются только сохранённые записи за эту неделю.';

  @override
  String get dayGoalError => 'Не удалось обновить цель. Попробуй ещё раз.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count из $target';
  }

  @override
  String get dayGoalWeek => 'Цель на неделю';

  @override
  String get areaNote => 'Заметка';

  @override
  String get invalidNumber => 'Введи целое число';

  @override
  String get manageHint =>
      'Нажми на сферу, чтобы изменить её. Для изменения порядка перетащи сферу за маркер.';

  @override
  String get removeArea => 'Удалить сферу';

  @override
  String get removeAreaHint =>
      'Предыдущие записи сохранятся. Вернуть сферу можно через «Добавить сферу».';

  @override
  String get removeCycleHint => 'Напоминания о цикле тоже отключатся.';

  @override
  String get removeLoveHint => 'Счётчик с эмодзи отключится.';

  @override
  String get dragArea => 'Перетащи, чтобы изменить порядок';

  @override
  String get areaTemplates => 'Готовые сферы';

  @override
  String get restoreArea => 'Восстановить сферу';

  @override
  String get customArea => 'Своя сфера';

  @override
  String get removedAreas => 'Удалённые сферы';

  @override
  String get activeArea => 'Уже добавлено';

  @override
  String get enableArea => 'Добавить в дневник';

  @override
  String get privateTrackers => 'Трекеры';

  @override
  String get privacyHint =>
      'При включённой синхронизации настройки и ежедневные значения счётчика передаются между проверенными устройствами. Данные цикла остаются на этом устройстве.';

  @override
  String get emojiCounter => 'Счётчик';

  @override
  String get counterHint =>
      'Появится в сфере «Отношения». Выбери символ, значение которого знаешь только ты.';

  @override
  String get counterStats => 'История счётчика';

  @override
  String get counterUp => 'Увеличить на один';

  @override
  String get counterDown => 'Уменьшить на один';

  @override
  String get activeDays => 'Активные дни';

  @override
  String get totalCount => 'Всего';

  @override
  String get week => 'Неделя';

  @override
  String get month => 'Месяц';

  @override
  String get year => 'Год';

  @override
  String get withEvents => 'Дни с событиями';

  @override
  String get withoutEvents => 'Другие дни с записями';

  @override
  String get noEvents => 'За этот период нет сохранённых событий';

  @override
  String get cycle => 'Цикл';

  @override
  String get cycleDay => 'День цикла';

  @override
  String get periodDay => 'День менструации';

  @override
  String get estimatedStart => 'Ожидаемое начало';

  @override
  String get estimateHint =>
      'Даты приблизительные. Не используй прогноз для контрацепции.';

  @override
  String get periodStart => 'Началась менструация';

  @override
  String get periodEnd => 'Завершить менструацию';

  @override
  String get periodHistory => 'Календарь менструаций';

  @override
  String get periodOverlap =>
      'Проверь даты. Менструации не могут пересекаться или начинаться в будущем.';

  @override
  String get flow => 'Интенсивность';

  @override
  String get lightFlow => 'Слабая';

  @override
  String get mediumFlow => 'Умеренная';

  @override
  String get heavyFlow => 'Сильная';

  @override
  String get feeling => 'Самочувствие';

  @override
  String get symptoms => 'Симптомы';

  @override
  String get pain => 'Боль';

  @override
  String get tired => 'Усталость';

  @override
  String get bloating => 'Вздутие';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get cancel => 'Отмена';

  @override
  String get cycleDayHint =>
      'Детали автоматически сохраняются вместе с записью за день.';

  @override
  String get addPeriod => 'Добавить менструацию';

  @override
  String get editPeriod => 'Изменить даты';

  @override
  String get startDate => 'Дата начала';

  @override
  String get endDate => 'Последний день';

  @override
  String get ongoing => 'Продолжается';

  @override
  String get removePeriod => 'Удалить даты';

  @override
  String get removePeriodHint =>
      'Удалятся только даты. Ежедневные записи сохранятся.';

  @override
  String get noPeriods =>
      'Добавь даты последней менструации, чтобы начать отслеживать цикл.';

  @override
  String get cycleLength => 'Длительность цикла';

  @override
  String get periodLength => 'Длительность менструации';

  @override
  String get daysUnit => 'дн.';

  @override
  String get optional => 'Необязательно';

  @override
  String get cycleHint =>
      'Если знаешь обычную длительность цикла и менструации, укажи её в днях. После трёх полных циклов прогноз будет учитывать последние записи.';

  @override
  String get reminder => 'Личное напоминание';

  @override
  String get reminderHint =>
      'В день предполагаемого начала, без личных подробностей.';

  @override
  String get reminderBody => 'Удели себе минутку.';

  @override
  String get reminderError =>
      'Не удалось установить напоминание. Проверь, разрешены ли уведомления.';

  @override
  String get reminderTime => 'Время напоминания';

  @override
  String get lengthError =>
      'Укажи целое число дней. Менструация не может быть длиннее цикла.';

  @override
  String get cycleDetails => 'Ежедневные отметки';

  @override
  String get areaIconTitle => 'Значок сферы';

  @override
  String get areaQuestionLabel => 'Вопрос для заметки';

  @override
  String get areaQuestionHint => 'Что запомнилось?';

  @override
  String get areaWorkPrompt => 'Что сегодня удалось?';

  @override
  String get areaSportPrompt => 'Как прошла тренировка?';

  @override
  String get areaLovePrompt => 'Что нас сегодня сблизило?';

  @override
  String get areaSleepPrompt => 'Как тебе спалось?';

  @override
  String get areaPreviewTitle => 'Карточка в дневнике';

  @override
  String get areaCreate => 'Создать сферу';

  @override
  String get areaCreated => 'Сфера добавлена';

  @override
  String get areaFieldsTitle => 'Поля на день';

  @override
  String get areaAddField => 'Добавить поле';

  @override
  String get areaEditField => 'Изменить поле';

  @override
  String get areaRemoveField => 'Удалить поле';

  @override
  String get areaRemoveFieldHint =>
      'Поле исчезнет из новых записей. Предыдущие ответы сохранятся.';

  @override
  String get areaFieldName => 'Название поля';

  @override
  String get areaFieldDuplicate => 'Поле с таким названием уже есть';

  @override
  String get areaFieldKind => 'Тип ответа';

  @override
  String get areaFieldNumber => 'Число';

  @override
  String get areaFieldText => 'Текст';

  @override
  String get areaFieldYesNo => 'Да или нет';

  @override
  String get areaYes => 'Да';

  @override
  String get areaNo => 'Нет';

  @override
  String get areaFocus => 'Время концентрации';

  @override
  String get areaMeetings => 'Количество встреч';

  @override
  String get areaDistance => 'Дистанция';

  @override
  String get areaTogether => 'Время вместе';

  @override
  String get areaKm => 'км';

  @override
  String get areaExpandNote => 'Развернуть заметку';

  @override
  String get areaApplyNote => 'К записи за день';

  @override
  String get areaDecimalHint =>
      'Введи число от 0 до 999 999 с точностью до трёх знаков после запятой.';

  @override
  String get areaNoteLimit => 'До 2 000 символов';

  @override
  String get areaPreviousField => 'Поле из предыдущей записи';

  @override
  String get areaAnswerHint => 'Твой ответ';

  @override
  String get areaFieldSample => 'Пример в дневнике';

  @override
  String get areaFieldOptional => 'Все поля необязательны.';

  @override
  String get areaFieldAdded => 'Поле добавлено';

  @override
  String get areaGood => 'Хорошо';

  @override
  String get cycleNoEstimate =>
      'Для прогноза укажи дату начала и обычную длительность цикла или добавь четыре даты начала.';

  @override
  String get cycleMissed =>
      'Ожидаемая дата уже прошла. Добавь пропущенные даты, чтобы обновить прогноз.';

  @override
  String get cycleOpen =>
      'Когда менструация закончится, отметь последний день.';

  @override
  String get privateOnly =>
      'Данные сохраняются отдельно от дневника. Другие записи за этот день останутся без изменений.';

  @override
  String get editCheckIn => 'Изменить отметки за день';

  @override
  String get privateDraft => 'Учтены несохранённые изменения за эту дату.';

  @override
  String get privateNoData => 'За эту дату нет отметок';

  @override
  String get editCounter => 'Изменить количество';

  @override
  String get privateCounterHint =>
      'Выбери дату, чтобы добавить события или изменить их количество. Чтобы убрать отметку, установи ноль.';

  @override
  String get privateRestore =>
      'Снова включи трекер, чтобы увидеть историю. Напоминания нужно включить отдельно.';

  @override
  String get privateCounterHidden =>
      'Чтобы видеть счётчик в разделе «Мой день», включи показ сферы «Отношения».';

  @override
  String get voiceTitle => 'Голосовая заметка';

  @override
  String get voiceStart => 'Начать запись';

  @override
  String get voiceRecording => 'Идёт запись';

  @override
  String get voicePaused => 'Запись приостановлена';

  @override
  String get voiceResume => 'Продолжить запись';

  @override
  String get voicePause => 'Приостановить запись';

  @override
  String get voiceFinish => 'Завершить запись';

  @override
  String get voicePlay => 'Прослушать запись';

  @override
  String get voicePausePlay => 'Приостановить воспроизведение';

  @override
  String get voiceRedo => 'Записать заново';

  @override
  String get voiceHint =>
      'Аудио синхронизируется только с отдельного согласия. К записи можно добавить текст.';

  @override
  String get voicePermission =>
      'Чтобы записать голосовую заметку, разреши Denoti доступ к микрофону в настройках устройства.';

  @override
  String get voiceInterrupted =>
      'Запись прервана. Прослушай аудио, прежде чем продолжить.';

  @override
  String get voiceTooShort => 'Запись слишком короткая. Попробуй ещё раз.';

  @override
  String get voiceLimit => 'Достигнут лимит записи в 10 минут.';

  @override
  String get voiceUnavailable =>
      'Микрофон недоступен. Проверь устройство ввода.';

  @override
  String get voiceError => 'Аудио недоступно. Попробуй ещё раз.';

  @override
  String get voiceDraftSaved =>
      'Голосовая запись сохранена в черновике за день';

  @override
  String get mediaNoSpace =>
      'Недостаточно места. Освободи место на устройстве и попробуй ещё раз.';

  @override
  String get mediaAttach => 'Прикрепить к записи';

  @override
  String get mediaDiscardTitle => 'Отменить изменения?';

  @override
  String get mediaDiscardHint =>
      'Несохранённые изменения этого вложения будут потеряны. Запись за день останется без изменений.';

  @override
  String get mediaDiscard => 'Отменить изменения';

  @override
  String get inkTitle => 'Рукописная заметка';

  @override
  String get inkPen => 'Перо';

  @override
  String get inkEraser => 'Ластик';

  @override
  String get inkUndo => 'Отменить действие';

  @override
  String get inkRedo => 'Повторить действие';

  @override
  String get inkClear => 'Очистить холст';

  @override
  String get inkPreview => 'Предпросмотр';

  @override
  String get inkEdit => 'Изменить рисунок';

  @override
  String get inkHint =>
      'Пиши стилусом, пальцем или мышью. Заметка сохранится в виде рисунка.';

  @override
  String get inkError => 'Не удалось открыть рисунок.';

  @override
  String get inkColor => 'Цвет пера';

  @override
  String get inkSize => 'Толщина линии';

  @override
  String get inkLimit =>
      'Слишком много линий. Отмени последнее действие или очисти холст.';

  @override
  String get mediaVoice => 'Голос';

  @override
  String get mediaInk => 'От руки';

  @override
  String get mediaRemove => 'Удалить вложение';

  @override
  String get mediaRemoveHint => 'Другие заметки сохранятся.';

  @override
  String get mediaOpenError => 'Не удалось открыть вложение. Попробуй ещё раз.';

  @override
  String get mediaMicUsage =>
      'Denoti использует микрофон для записи голосовых заметок в дневнике. Аудио синхронизируется только с отдельного согласия.';

  @override
  String get voicePlaying => 'Воспроизведение';

  @override
  String get journalPromptTitle => 'Напоминания о записи';

  @override
  String get journalPromptQuestion => 'Когда напоминать о записи?';

  @override
  String get journalPromptBody => 'Как прошёл день? Время для заметки.';

  @override
  String get journalMorning => 'Утро';

  @override
  String get journalNoon => 'Обед';

  @override
  String get journalEvening => 'Вечер';

  @override
  String get journalCustomTime => 'Своё время';

  @override
  String get journalWeekdays => 'Дни недели';

  @override
  String get journalChooseDay => 'Выбери хотя бы один день недели.';

  @override
  String get journalSkipSaved =>
      'Не напоминать после сохранения записи за день';

  @override
  String get journalSameTime =>
      'Если время совпадает, придёт одно уведомление.';

  @override
  String get journalCustomHint =>
      'Своё время можно сочетать с другими напоминаниями.';

  @override
  String get journalChooseTime => 'Выбери часы и минуты.';

  @override
  String get journalPermissionHint =>
      'Чтобы получать напоминания, разреши уведомления для Denoti.';

  @override
  String get journalTimeHint => 'Можно выбрать несколько вариантов.';

  @override
  String get journalChooseSlot => 'Выбери время для напоминания.';

  @override
  String get journalSavedToday => 'Сегодняшняя запись уже сохранена.';

  @override
  String get journalOtherReminders => 'Другие напоминания';

  @override
  String get goalsTitle => 'Мои цели';

  @override
  String get goalNew => 'Новая цель';

  @override
  String get goalCreate => 'Создать цель';

  @override
  String get goalName => 'Название цели';

  @override
  String get goalArea => 'Сфера';

  @override
  String get goalRuleTitle => 'Как засчитывается день';

  @override
  String get goalNoteRule =>
      'Напиши заметку в выбранной сфере. За день засчитывается только одна запись.';

  @override
  String get goalWalkRule =>
      'В сфере «Спорт» отметь прогулку и укажи её длительность.';

  @override
  String get goalNoteDays => 'Дни с заметкой';

  @override
  String get goalWalkFrom => 'Прогулки от';

  @override
  String get goalPrefs => 'Что тебе по душе?';

  @override
  String get goalPark => 'Парк';

  @override
  String get goalMusic => 'Музыка';

  @override
  String get goalFriends => 'Друзья';

  @override
  String get goalPrefsHint => 'От этих предпочтений зависят подсказки.';

  @override
  String get goalRemindDays => 'Дни напоминаний';

  @override
  String get goalRemindHint => 'Прогресс засчитывается в любой день недели.';

  @override
  String get goalAlertBody => 'Пора сделать шаг к своей цели.';

  @override
  String get goalEnd => 'Завершить цель';

  @override
  String get goalEndHint =>
      'Напоминания прекратятся. Прогресс за эту и предыдущие недели останется в истории.';

  @override
  String get goalEnded => 'Цель завершена';

  @override
  String get goalAdded => 'Цель добавлена';

  @override
  String get goalThisWeek => 'Эта неделя';

  @override
  String get goalLastWeek => 'Прошлая неделя';

  @override
  String get goalEmpty => 'Активных целей пока нет';

  @override
  String get goalEmptyHint =>
      'Выбери сферу и реши, сколько дней в неделю хочешь уделять ей время.';

  @override
  String get goalNoAreas =>
      'Чтобы создать цель, добавь или включи сферу в настройках.';

  @override
  String get goalIdea => 'Идея для новой цели';

  @override
  String get goalWorkHint => 'Запиши, что удалось сделать за день.';

  @override
  String get goalParkHint => 'Пройдись по знакомой тропинке в парке.';

  @override
  String get goalMusicHint => 'Включи любимую музыку на прогулке.';

  @override
  String get goalFriendsHint => 'Пригласи друзей на прогулку.';

  @override
  String get goalCounted => 'Что засчитано';

  @override
  String get goalNoEntries => 'Засчитанных записей пока нет';

  @override
  String get goalReward => 'Твоя награда';

  @override
  String get goalRewardItems => 'Тема «Рассвет» и звук «Волны»';

  @override
  String get goalRewardHint =>
      'Награда за достижение цели сохранена. Выбрать оформление можно будет позже.';

  @override
  String get goalArchived => 'Прошлые недели доступны только для просмотра.';

  @override
  String get goalHistoryEmpty => 'За прошлую неделю целей нет';

  @override
  String get goalInactive => 'Сфера скрыта. Напоминания приостановлены.';

  @override
  String get goalProgressTitle => 'Прогресс по цели';

  @override
  String get goalOpenEntry => 'Открыть запись';

  @override
  String get goalCountedToday => 'Сегодняшний день уже засчитан';

  @override
  String get calendarFirstTitle => 'Здесь появятся твои записи';

  @override
  String get calendarFirstHint =>
      'Сделай первую запись, чтобы потом найти её по дате.';

  @override
  String get calendarFirstAction => 'К первой записи';

  @override
  String get calendarNoMatches =>
      'В выбранной сфере за этот месяц нет записей.';

  @override
  String get calendarClearFilter => 'Показать все сферы';

  @override
  String get calendarToday => 'К сегодняшнему дню';

  @override
  String get archiveWeek => 'Статистика недели';

  @override
  String get archiveWeekEmpty => 'За эту неделю нет записей.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Дней с оценкой · $count из $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Дней с оценкой 4 или 5 · $count из $total';
  }

  @override
  String get statsViewEntries => 'Все записи за месяц';

  @override
  String get statsBestMonth => 'Лучший месяц';

  @override
  String get statsStreak => 'Самая длинная серия (дней)';

  @override
  String get statsUnrated => 'Записи без оценки';

  @override
  String get statsRatings => 'Оценки';

  @override
  String get statsPrevious => 'Предыдущий период';

  @override
  String get statsNext => 'Следующий период';

  @override
  String get statsCurrent => 'Текущий период';

  @override
  String get statsPeriod => 'Период обзора';

  @override
  String statsThrough(String date) {
    return 'По $date включительно';
  }

  @override
  String get statsYearEmpty => 'За этот год нет записей';

  @override
  String get statsSample => 'Пример · Итоги недели';

  @override
  String get statsStart => 'Что поднимает тебе настроение?';

  @override
  String get statsHint =>
      'Оцени день и запиши, чем занимался. Через несколько дней увидишь, когда тебе было лучше.';

  @override
  String get statsChange => 'По сравнению с теми же днями предыдущей недели';

  @override
  String get statsInsight => 'Итоги недели';

  @override
  String statsPeak(String score) {
    return 'Лучшее настроение · $score из 5';
  }

  @override
  String get statsNoRatings =>
      'Оцени настроение, чтобы увидеть среднее значение.';

  @override
  String get statsFieldSummary => 'Дополнительные поля';

  @override
  String get statsAverage => 'В среднем';

  @override
  String get statsWalks => 'Прогулки';

  @override
  String get statsWalkTime => 'Время прогулок';

  @override
  String get statsTimedWalks => 'Прогулки с указанной длительностью';

  @override
  String get statsScaleNote =>
      'Сравниваются только оценки по одной и той же шкале.';

  @override
  String get statsNoAreaScore => 'За этот период в сфере нет оценок.';

  @override
  String get statsRelated => 'Связанные записи';

  @override
  String get statsWalkMood => 'Прогулки и настроение';

  @override
  String get statsWithWalk => 'Прогулка отмечена';

  @override
  String get statsNoWalkMark => 'Без отметки';

  @override
  String get statsWalkMissing =>
      'Для сравнения нужны оценки настроения и в дни с отметкой о прогулке, и в дни без неё.';

  @override
  String get statsWalkCaution =>
      'За одну неделю рано делать выводы. Возможно, ты гулял и в другие дни, но не отметил это.';

  @override
  String get statsLocalTip => 'По твоим записям · На этом устройстве';

  @override
  String statsWalkIdea(String minutes) {
    return 'Как насчёт прогулки на $minutes мин? Потом оцени своё настроение.';
  }

  @override
  String get statsWalkPlan => 'Посмотреть план прогулок';

  @override
  String get statsCreateWalk => 'Запланировать прогулку';

  @override
  String get statsEnableSport =>
      'Чтобы запланировать прогулку, включи сферу «Спорт».';

  @override
  String get statsWalkDiff => 'Разница средних оценок настроения';

  @override
  String get statsRatedDays => 'Дни с оценкой';

  @override
  String get statsWalkDays => 'Дни с отметкой о прогулке';

  @override
  String get statsLowest => 'Самая низкая оценка настроения';

  @override
  String get planWhenAlert => 'Когда напомнить';

  @override
  String get planAlertPast => 'Время напоминания уже прошло.';

  @override
  String get planAlertMissing =>
      'Из-за перевода часов в этот день нет такого времени.';

  @override
  String get planAlertNone => 'Для этой задачи нет предстоящих уведомлений.';

  @override
  String get planAlertSkip => 'Сохранить без уведомления?';

  @override
  String get planAlertLater =>
      'Уведомления придут только для будущих повторов.';

  @override
  String get planAlertFull =>
      'Очередь уведомлений заполнена. Открой Denoti ближе к дате задачи, чтобы обновить расписание.';

  @override
  String get planSaved => 'Задача сохранена';

  @override
  String get planAlertScheduled => 'Уведомление запланировано';

  @override
  String get planAlertNotSet => 'Уведомление не запланировано';

  @override
  String planMinutesBefore(String minutes) {
    return 'За $minutes минут';
  }

  @override
  String get planHourBefore => 'За час';

  @override
  String get repeatReminderMonth =>
      'Если выбранного числа нет, напоминание придёт в последний день месяца. Дальше действует исходное расписание.';

  @override
  String get repeatAlarmMonth =>
      'Если выбранного числа нет, будильник сработает в последний день месяца. Дальше действует исходное расписание.';

  @override
  String get repeatTaskCount =>
      'Каждая запланированная задача учитывается один раз, даже если её пропустить.';

  @override
  String get repeatReminderCount =>
      'Каждое время напоминания учитывается отдельно. Пауза не продлевает расписание.';

  @override
  String get repeatAlarmCount =>
      'Каждый запланированный сигнал учитывается один раз. Если отложить сигнал, повтор не добавится.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Уведомлений в день — $times · Дней в расписании — $days';
  }

  @override
  String get repeatLastAlert => 'Последнее уведомление';

  @override
  String get repeatLastAlarm => 'Последний сигнал';

  @override
  String get soundRemoveFailed => 'Не удалось удалить звук. Попробуй ещё раз.';

  @override
  String get soundFromArea => 'Звук сферы';

  @override
  String get soundFromGroup => 'Звук группы';

  @override
  String get soundForReminder => 'Для этого напоминания';

  @override
  String get scheduleStartHint => 'Расписание действует с выбранной даты.';

  @override
  String get scheduleEndTitle => 'Дата окончания';

  @override
  String get scheduleEndHint => 'Этот день входит в расписание.';

  @override
  String get scheduleChooseEnd => 'Выбери дату';

  @override
  String scheduleTaskAt(String time) {
    return 'Задача в $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Выбери дату начала не позднее последнего дня.';

  @override
  String get notesAllTab => 'Все';

  @override
  String get notesFolders => 'Папки';

  @override
  String get notesFolder => 'Папка';

  @override
  String get notesFolderName => 'Название папки';

  @override
  String get notesUnfiled => 'Без папки';

  @override
  String get notesMyFolders => 'Мои папки';

  @override
  String get notesByDate => 'По датам';

  @override
  String get notesNewFolder => 'Новая папка';

  @override
  String get notesEditFolder => 'Изменить папку';

  @override
  String get notesFolderColor => 'Цвет папки';

  @override
  String get notesMoveFolder => 'Переместить папку';

  @override
  String get notesMove => 'Переместить в папку';

  @override
  String get notesDeleteFolder => 'Удалить папку?';

  @override
  String get notesDeleteFolderHint =>
      'Заметки перейдут в «Без папки». Подпапки поднимутся на один уровень.';

  @override
  String get notesSorting => 'Сортировка';

  @override
  String get notesSortName => 'По названию';

  @override
  String get notesSortChanged => 'По изменению';

  @override
  String get notesSortNew => 'Сначала новые';

  @override
  String get notesSortOld => 'Сначала старые';

  @override
  String get notesSortManual => 'Свой порядок';

  @override
  String get notesFolderSearch => 'Поиск по папкам';

  @override
  String get notesEmptyFolder => 'Папка пуста';

  @override
  String get notesSubfolders => 'Подпапки';

  @override
  String get notesLinkDay => 'Привязать к дню';

  @override
  String get notesCreate => 'Создать заметку';

  @override
  String get notesEmptyTitle => 'Запиши первую мысль';

  @override
  String get notesEmptyBody => 'Начни с нескольких слов.';

  @override
  String get notesSearch => 'Поиск в заметках';

  @override
  String get notesPinned => 'Закреплённые';

  @override
  String get notesRecent => 'Недавние';

  @override
  String get notesResults => 'Результаты поиска';

  @override
  String get notesNoResults => 'Заметки не найдены';

  @override
  String get notesClearSearch => 'Очистить поиск';

  @override
  String get notesTitle => 'Заголовок';

  @override
  String get notesBody => 'Запиши свою мысль…';

  @override
  String get notesSaving => 'Сохранение…';

  @override
  String get notesSaveError =>
      'Не удалось сохранить заметку. Текст остался в редакторе.';

  @override
  String get notesPin => 'Закрепить заметку';

  @override
  String get notesUnpin => 'Открепить заметку';

  @override
  String get notesDelete => 'Удалить заметку';

  @override
  String get notesDeleteTitle => 'Удалить эту заметку?';

  @override
  String get notesDeleteBody =>
      'Заметка и её связи будут удалены. Дневник и задачи останутся без изменений.';

  @override
  String get notesActionError =>
      'Не удалось обновить заметки. Попробуй ещё раз.';

  @override
  String get notesEmptyError =>
      'Добавь заголовок или текст, чтобы сохранить заметку.';

  @override
  String get notesEdit => 'Изменить заметку';

  @override
  String get noteLink => 'Привязать';

  @override
  String get noteLinkTitle => 'Привязать заметку';

  @override
  String get noteLinkHint => 'Можно добавить несколько связей.';

  @override
  String get noteUnlink => 'Отвязать';

  @override
  String get noteLinkTask => 'Выбрать задачу';

  @override
  String get noteLinkArea => 'Выбрать сферу';

  @override
  String get noteLinkDay => 'Выбрать день';

  @override
  String get noteLinkSeries => 'Вся серия';

  @override
  String get noteLinkOnce => 'Только этот повтор';

  @override
  String get noteLinkDayHint =>
      'Привязка к дню не изменит его оценку и статистику.';

  @override
  String get noteLinkNoResults => 'Ничего не найдено';

  @override
  String get notesForDay => 'Заметки за день';

  @override
  String get notesAll => 'Все заметки';

  @override
  String get notesLinkExisting => 'Привязать существующую';

  @override
  String get notesNoneForDay => 'На этот день пока нет заметок';

  @override
  String get notesLinkEmpty => 'Нет других заметок для привязки';

  @override
  String get notesUnlinkDayHint =>
      'Заметка останется в списке. Остальные привязки сохранятся.';

  @override
  String get notesForDayFilter => 'За день';

  @override
  String get notesForArea => 'Заметки сферы';

  @override
  String get notesAllInArea => 'Все в сфере';

  @override
  String notesOnDate(String date) {
    return 'За $date';
  }

  @override
  String get notesNoneForArea => 'В этой сфере пока нет заметок';

  @override
  String get notesNoneForAreaDay =>
      'В этой сфере нет заметок за выбранный день';

  @override
  String get notesUnlinkAreaHint => 'Заметка и остальные связи сохранятся.';

  @override
  String get notesInactiveArea =>
      'Сфера скрыта или удалена. Чтобы привязывать заметки, верни её в раздел «Мой день».';

  @override
  String get notesCreateHere => 'Создать здесь';

  @override
  String get notesNoActiveAreas =>
      'Добавь сферу в разделе «День», чтобы привязывать заметки.';

  @override
  String get notesLinkAreaDay =>
      'Заметка будет привязана и к сфере, и к выбранному дню.';

  @override
  String get notesForTask => 'Заметки задачи';

  @override
  String get notesThisOccurrence => 'Этот повтор';

  @override
  String get notesNoneForTask => 'У этой задачи пока нет заметок';

  @override
  String get notesNoneForOccurrence => 'Для этого повтора пока нет заметок';

  @override
  String get notesNoneForSeries => 'Для всей серии пока нет заметок';

  @override
  String get notesUnlinkTaskHint => 'Заметка и остальные связи сохранятся.';

  @override
  String get notesUnlinkSeriesHint =>
      'Заметка больше не будет общей для всей серии. Отдельные привязки к повторам сохранятся.';

  @override
  String get notesAttachSeriesHint =>
      'Заметка будет доступна для всех повторов этой задачи.';

  @override
  String get notesAttachOccurrenceHint =>
      'Заметка будет привязана только к этому повтору.';

  @override
  String get notesTaskUnavailable => 'Этот повтор больше недоступен.';

  @override
  String get notesTaskCalendarHint =>
      'Выбери день, на который запланирована задача.';

  @override
  String get notesTextMode => 'Текст';

  @override
  String get notesReadMode => 'Читать';

  @override
  String get notesFormatting => 'Форматирование';

  @override
  String get notesPlain => 'Без форматирования';

  @override
  String get notesHeading => 'Заголовок';

  @override
  String get notesBold => 'Жирный';

  @override
  String get notesItalic => 'Курсив';

  @override
  String get notesBullets => 'Маркированный список';

  @override
  String get notesNumbered => 'Нумерованный список';

  @override
  String get notesChecklist => 'Чек-лист';

  @override
  String get notesQuote => 'Цитата';

  @override
  String get notesCode => 'Код';

  @override
  String get notesStrike => 'Зачёркнутый';

  @override
  String get notesLargerText => 'Увеличить текст';

  @override
  String get notesNormalText => 'Обычный размер текста';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done из $total';
  }

  @override
  String get notesUndo => 'Отменить действие';

  @override
  String get notesRedo => 'Повторить действие';

  @override
  String get notesImportFile => 'Импортировать .md';

  @override
  String get notesExportFile => 'Сохранить .md';

  @override
  String get notesFilePreview => 'Только чтение';

  @override
  String get notesFileCopyHint =>
      'Denoti добавит копию. Исходный файл останется без изменений.';

  @override
  String get notesFileAdd => 'Добавить в заметки';

  @override
  String get notesFileInvalid =>
      'Выбери текстовый файл .md или .markdown в кодировке UTF-8.';

  @override
  String get notesFileTooLarge => 'Выбери файл размером до 2 МБ.';

  @override
  String get notesFileEmpty => 'В файле нет текста.';

  @override
  String get notesFileReadError => 'Не удалось прочитать файл.';

  @override
  String get notesFileChooseAnother => 'Выбрать другой файл';

  @override
  String get notesFileWriteError =>
      'Не удалось сохранить файл. Выбери другое место или попробуй ещё раз.';

  @override
  String get notesFileSaved => 'Файл сохранён';

  @override
  String get notesFileExportTitle => 'Сохранить как файл';

  @override
  String get notesFileExportHint =>
      'В файле будут только заголовок и текст. Привязки останутся в Denoti. Пароль приложения не будет защищать файл.';

  @override
  String get notesFileBack => 'К заметке';

  @override
  String get notesFileName => 'Имя файла';

  @override
  String get notesFileDuplicate =>
      'Такая заметка уже есть. Если продолжить, появится ещё одна копия.';

  @override
  String get notesFileUnsupported =>
      'На этом устройстве выбор файлов недоступен.';

  @override
  String get hideKeyboard => 'Скрыть клавиатуру';

  @override
  String get localDevice => 'Записи только на этом устройстве';

  @override
  String get settingsDevice => 'На этом устройстве';

  @override
  String get storagePrivacy =>
      'Записи хранятся на этом устройстве. С твоего согласия Denoti синхронизирует изменения между проверенными устройствами со сквозным шифрованием. Сервер удаляет изменения после подтверждения сохранения или через 30 дней.';

  @override
  String get welcomeTasksDetail => 'Разовые и повторяющиеся задачи.';

  @override
  String get subtaskList => 'Подзадачи';

  @override
  String get subtaskAdd => 'Добавить подзадачу';

  @override
  String get subtaskEdit => 'Изменить подзадачу';

  @override
  String get subtaskDetails => 'Описание';

  @override
  String get subtaskClose => 'Завершить подзадачу';

  @override
  String get subtaskRemoved => 'Подзадача завершена';

  @override
  String get areaCloseToday => 'Отметить выполненной за этот день';

  @override
  String get areaReopenToday => 'Снять отметку о выполнении';

  @override
  String get areaClosedToday => 'Сфера отмечена выполненной за этот день';

  @override
  String get areaUndo => 'Отменить';

  @override
  String get timerNotifications => 'Уведомления таймера';

  @override
  String get timerLockScreen => 'На экране блокировки';

  @override
  String get timerLockDenied =>
      'В настройках iPhone разреши «Эфир активности» для Denoti.';

  @override
  String get timerLockFailed =>
      'Не удалось показать таймер на экране блокировки.';

  @override
  String get timerNextTask => 'Следующая';

  @override
  String get timerPause => 'Пауза';

  @override
  String get timerResume => 'Продолжить';

  @override
  String get timerEndedBody => 'Время вышло. Проверь таймер в Denoti.';

  @override
  String get buildLabel => 'Сборка';

  @override
  String get workTimer => 'Таймер';

  @override
  String get workEndTime => 'Время окончания';

  @override
  String get workTimerReset => 'Сбросить таймер';

  @override
  String get workTimerResetHint => 'Таймер и накопленное время будут сброшены.';

  @override
  String get workTimerExpired => 'Время вышло';

  @override
  String get workTimerAlert => 'Уведомить об окончании';

  @override
  String get workTimerRunning => 'Идёт отсчёт';

  @override
  String get subtaskClearConfirm => 'Завершить задачу и сохранить подзадачи?';

  @override
  String get workScheduleConfirm =>
      'После изменения расписания часть повторов исчезнет вместе с таймерами и подзадачами. Сохранить изменения?';

  @override
  String get healthIntegrations => 'Интеграции';

  @override
  String get healthAutoImport => 'Автоматически добавлять в дневник';

  @override
  String get healthAutoHint =>
      'Длительность сна, вид и продолжительность каждой тренировки будут обновляться автоматически, в том числе за предыдущие дни. Если синхронизация включена, эти данные будут передаваться на доверенные устройства.';

  @override
  String get healthAutoRemove =>
      'Удалить автоматические итоги отключённых категорий из дневника и с синхронизированных устройств? Записи, добавленные вручную, сохранятся.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Тренировки';

  @override
  String get healthHint =>
      'Посмотри выбранные данные на этом iPhone. Denoti не сохраняет их в дневнике и не отправляет на сервер.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'В приложении «Здоровье» открой профиль → «Приложения и службы» → Connect. Разреши запись сна и тренировок. Синхронизируй часы, оставив Garmin Connect открытым. В Denoti разреши чтение выбранных данных.';

  @override
  String get healthSourceReview =>
      'Вернись в Denoti. Открытый список обновится автоматически. Если одна тренировка есть в двух источниках, добавь её только один раз.';

  @override
  String get healthSources => 'Источники данных';

  @override
  String get healthSourceSetup => 'Как подключить приложения';

  @override
  String get healthStravaGuide =>
      'В Strava открой «Вы» → настройки → «Управление приложениями и устройствами» → Health. Нажми «+» → «Connect», разреши запись тренировок и включи «Send to Health».';

  @override
  String get healthPolarGuide =>
      'В Polar Flow открой «Ещё» → «Общие настройки» и включи Apple Health. Разреши запись сна и тренировок. Если данных нет, нажми «Синхронизировать сейчас».';

  @override
  String get healthOuraGuide =>
      'В меню Oura открой «Настройки» → «Обмен данными» → Apple Health и включи «Connect to Health». Разреши запись тренировок и сна с указанием фаз. Для Gen3 и более новых моделей нужна активная подписка Oura.';

  @override
  String get healthSleepStages => 'Фазы сна';

  @override
  String get healthSleepCore => 'Лёгкий сон';

  @override
  String get healthSleepDeep => 'Глубокий сон';

  @override
  String get healthSleepREM => 'REM-сон';

  @override
  String get healthSleepUnspecified => 'Фаза не указана';

  @override
  String get healthAllSources => 'Все источники';

  @override
  String get healthWorkoutDuplicate =>
      'Разные источники могли записать одну и ту же тренировку. Выбери запись, которую хочешь добавить.';

  @override
  String get healthRead => 'Запросить доступ и посмотреть';

  @override
  String get healthUnavailable => 'Apple Health недоступен на этом устройстве.';

  @override
  String get healthEmpty => 'Нет доступных записей';

  @override
  String get healthHelp =>
      'Проверь доступ Denoti в приложении «Здоровье» → профиль → «Приложения». Данные по-прежнему можно вводить вручную.';

  @override
  String get healthError => 'Не удалось прочитать данные. Попробуй ещё раз.';

  @override
  String get healthCancelled => 'Запрос отменён.';

  @override
  String get healthSleepWindow =>
      'Ночной сон учитывается по дате пробуждения. Дневной сон можно добавить отдельно.';

  @override
  String get healthOverlap =>
      'Пересекающиеся по времени тренировки не входят в итог.';

  @override
  String get healthWalking => 'Ходьба';

  @override
  String get healthRunning => 'Бег';

  @override
  String get healthCycling => 'Велоспорт';

  @override
  String get healthSwimming => 'Плавание';

  @override
  String get healthOtherWorkout => 'Другая тренировка';

  @override
  String get healthTotal => 'Всего';

  @override
  String get healthPreview => 'Посмотреть';

  @override
  String get healthKm => 'км';

  @override
  String get healthStrength => 'Силовая тренировка';

  @override
  String get healthHiking => 'Пеший поход';

  @override
  String get healthYoga => 'Йога';

  @override
  String get healthHiit => 'Высокоинтенсивные интервалы';

  @override
  String get healthElliptical => 'Эллиптический тренажёр';

  @override
  String get healthRowing => 'Гребля';

  @override
  String get healthPilates => 'Пилатес';

  @override
  String get healthAdd => 'Добавить в день';

  @override
  String get healthSkip => 'Пропустить';

  @override
  String get healthAdded => 'Добавлено в день';

  @override
  String get healthSkipped => 'Пропущено';

  @override
  String get healthKeep => 'Оставить ручную запись';

  @override
  String get healthSeparate => 'Учесть отдельно';

  @override
  String get healthConflict => 'Уже учтено?';

  @override
  String get healthConflictHint =>
      'Если это другая тренировка, учтите её отдельно. Ваша запись и таймер останутся без изменений.';

  @override
  String get healthManual => 'Ручная запись';

  @override
  String get healthReplace =>
      'Заменить тренировку, которая совпадает по времени?';

  @override
  String get healthReplaceHint =>
      'В итоге будет учтена только выбранная тренировка.';

  @override
  String get healthShowSport => 'Показывать «Спорт» в разделе «Мой день»';

  @override
  String get healthClear => 'Сбросить выбор тренировок';

  @override
  String get healthClearHint =>
      'Сбросить все решения, сохранённые для этого дневника на этом iPhone? Данные приложения «Здоровье» и ручные записи останутся без изменений.';

  @override
  String get healthMissing =>
      'Некоторые подтверждённые тренировки недоступны. Проверь записи и права доступа в приложении «Здоровье».';

  @override
  String get healthClearDay => 'Сбросить выбор за этот день';

  @override
  String get healthClearDayHint =>
      'Сбросить выбор тренировок за этот день на этом iPhone? Ручные записи и данные приложения «Здоровье» останутся без изменений.';

  @override
  String get healthWorkoutHint =>
      'В разделе «Спорт» на этом iPhone отображаются только подтверждённые тренировки. Ваши данные о здоровье никогда не отправляются на сервер.';

  @override
  String get healthFrom => 'Из приложения «Здоровье» Apple';

  @override
  String get healthReview => 'Проверить тренировки';

  @override
  String get healthNight => 'Ночной сон';

  @override
  String get healthNap => 'Дневной сон';

  @override
  String get healthReviewSleep => 'Посмотреть сон';

  @override
  String get healthSleepHint =>
      'В разделе «Сон» на этом iPhone появятся только подтверждённые записи. Данные остаются на устройстве.';

  @override
  String get healthSleepManual =>
      'Уже есть ручная запись. Можно оставить её или показать сон из Apple Health отдельно. Время не учитывается дважды.';

  @override
  String get healthSleepSeparate => 'Показать отдельно';

  @override
  String get healthSleepOverlap =>
      'Для каждого периода сна выбери один источник.';

  @override
  String get healthSleepReplace =>
      'Заменить выбранный источник для этого периода сна?';

  @override
  String get healthShowSleep => 'Показать «Сон» в разделе «Мой день»';

  @override
  String get healthSleepMissing =>
      'Некоторые записи сна недоступны. Проверь записи и доступ в приложении «Здоровье».';

  @override
  String get healthClearSleep => 'Сбросить выбор сна';

  @override
  String get healthClearSleepDay => 'Сбросить выбор сна за этот день';

  @override
  String get healthClearSleepHint =>
      'Сбросить выбор сна для этого дневника на этом iPhone? Ручные записи и данные приложения «Здоровье» останутся без изменений.';

  @override
  String get healthClearSleepDayHint =>
      'Сбросить выбор сна за этот день? Ручные записи и данные приложения «Здоровье» останутся без изменений.';

  @override
  String get healthAsNap => 'Отметить как дневной сон';

  @override
  String get healthAsNight => 'Отметить как ночной сон';
}
