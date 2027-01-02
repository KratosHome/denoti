# 25.4.1. Екрани Denoti для перевірки тем

[Еталони та інструкція запуску](holiday-themes.md#2541-спільна-основа) · [Сценарії A0–A7](skills-audit.md) · [Контроль карти](../denoti/test/theme_screen_inventory_test.dart)

Карта описує місця, у яких користувач бачить тему, на основі `0.1.0+87`. У `0.1.0+106` додано вибір дати й діапазону, запитання для ШІ та чотири екрани Apple Health, доступні тільки в інтерфейсі iOS. Для семи нових сценаріїв збережено 50 контрольних сум у п’яти базових темах. У `0.1.0+119` перевірено 165 цілей, зокрема перегляд знімка для підтримки, час на телефоні й вимкнення імпорту Apple Health. Один ID означає окрему ціль знімка. Той самий екран може відкриватися кількома шляхами або змінювати стан без навігації. **Наявність рядка чи тестового файла не підтверджує візуальної перевірки.** Для приймання теми потрібні самі кадри та результати перегляду.

## Як користуватися картою

1. Для кожної теми відкрити маршрут із колонки «Дія». Взяти [вигаданий профіль](../denoti/test/audit_fixture.dart), зафіксувати місцеву дату та час у сценарії, дочекатися шрифтів і декодування ілюстрації. Динамічні дані підмінити у тесті. Для окремого кадру завантаження зафіксувати перехідний стан. Жодних реальних записів, паролів чи даних підключених пристроїв.
2. Прив’язати кожен кадр до версії, платформи, розміру, мови, масштабу, теми, ID та стану. Розрізняти обидва способи входу, наприклад `theme-picker` з `from-day` і `from-settings`. Для довгого вмісту зняти верх та низ. Перелік ID доступний через [themeScreenIds()](../denoti/test/support/theme_screen_inventory.dart).
3. Перевірити кожен доступний стан на iPhone і Mac. Для кожного поєднання розрізняти «пройдено», «дефект», «ще не знято» і «недоступно» з причиною. Відсутність потрібного знімка залишає перевірку відкритою. Повторити проблемний сценарій після виправлення, зберігати знімки локально в `.local/audit/<версія>/`.
4. «Код» веде до файла `denoti/lib/<шлях>.dart` і виклику після двокрапки. `page` об’єднує `push` та `MaterialPageRoute`, `tab` позначає вкладку, `#` вказує на вбудований стан чи елемент, `+` об’єднує виклики спільної панелі. «Тест» вказує на споріднений сценарій у `denoti/test/<назва>_test.dart`. Це відправна точка для підготовки даних, охоплення кожного стану слід перевіряти окремо.

## Запуск, спільні дії й основна навігація

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `bootstrap` | `main:#JournalOpenError` | Холодний старт із затримкою відкриття сховища | Анімація відкриття журналу, помилка читання, повторна спроба | `bootstrap` |
| `welcome` | `welcome_page:#WelcomePage` | Відкрити вперше й після повернення до журналу | Логотип, версія, мова, вертикальна ілюстрація, розгорнуте сховище, «Почати», збій запису | `welcome` |
| `language` | `ui/languages:showModalBottomSheet` | Вибір мови на старті та в налаштуваннях | Системна, вибрана вручну, довга назва, арабська, закриття | `onboarding_settings` |
| `storage` | `ui/storage_page:page` | Відкрити з вітання та налаштувань | Локально, підключення, перехід до журналу або облікового запису, копія на Apple | `onboarding_settings` |
| `lock` | `ui/protection_gate:MaterialPageRoute` | Заблокувати журнал і повернутися до нього | Пароль, помилка, тайм-аут, біометрія, відмова, прихований журнал | `protection_flow` |
| `navigation` | `ui/tabs:#JournalTabs` | Змінити вкладку й показати клавіатуру | Активна, неактивна, безпечні відступи, прокрутка під панеллю, RTL | `tabs` |
| `day` | `ui/journal_shell:tab` | Відкрити «Мій день» і змінити дату | Порожньо, з даними, настрій, шість дат, редагування довгого тексту, чернетка, збій та повтор | `day_draft_flow` |
| `plans` | `ui/journal_shell:tab` | Вибрати «Плани», тиждень і день | Порожньо, активні, виконані згорнуті й розгорнуті, вибрана дата, помилка | `plan_flow` |
| `notes` | `ui/journal_shell:tab` | Відкрити «Нотатки» та прокрутити список | Порожньо, закріплено, чекліст, довгий текст, збій читання, повтор | `notes_flow` |
| `stats` | `ui/journal_shell:tab` | Відкрити огляд статистики | Перший запис, порожній період, дані, помилка, межа навігації | `stats_overview` |
| `apps` | `ui/journal_shell:tab` | Відкрити «Застосунки» | Запит доступу, відмова, недоступність, очікування, збій, порожній і повний звіт | `app_time_page` |
| `settings` | `ui/journal_shell:tab` | Відкрити «Налаштування» та прокрутити до останньої дії | Локально та з обліковим записом, довгі підписи, стани перемикачів, версія | `onboarding_settings` |
| `theme-picker` | `ui/theme_picker:showModalBottomSheet` | Відкрити з «Мого дня» і налаштувань | Основні й святкові теми, порожній каталог, календар, пошук, локальний режим, наступна зміна, тимчасовий перегляд, збереження, відмова, закриття без зміни, поворот | `theme_picker` |
| `keyboard` | `main:#_KeyboardViewport` | Набрати текст у редакторі й повернути телефон | Нижня й бічна кнопки, фокус, видимий курсор, поля під клавіатурою | `iphone_landscape` |
| `notification` | `ui/journal_shell:#_pendingTap` | Відкрити сповіщення під час запуску і з активного журналу | День, задача, нагадування, ціль, ліміт, застаріле посилання, перехід після розблокування | `notification_navigation` |

## День, чернетки, вкладення і сфери

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `day-actions` | `ui/day_actions:showModalBottomSheet` | Меню обраного дня | Збережений запис, поточна й попередні чернетки, відсутність зайвих команд | `day_draft_flow` |
| `day-confirm` | `ui/day_actions:showDialog` | Відкинути зміни або видалити день | Обидва тексти підтвердження, скасування і небезпечна дія | `day_draft_flow` |
| `drafts` | `ui/older_drafts:showModalBottomSheet` | Відкрити попередні чернетки | Одна й багато дат, довгі назви днів, прокрутка | `day_draft_flow` |
| `draft` | `ui/older_drafts:showModalBottomSheet` | Вибрати стару чернетку | Лише читання, вкладення і сфери, запис зник, помилка читання | `day_draft_flow` |
| `day-media` | `ui/day_media:#DayMedia` | Додати вкладення до дня | Без вкладень, ескіз, відтворення, недоступний медіафайл, тільки перегляд | `day_media_flow` |
| `media-remove` | `ui/day_media:showDialog` | Видалення вкладення | Скасування і підтвердження | `day_media_flow` |
| `voice` | `ui/voice_note:showModalBottomSheet` | Записати голосову нотатку на Apple | Очікування дозволу, відмова, запис, тривалість, прослуховування, помилка | `voice_note` |
| `voice-discard` | `ui/voice_note:showDialog` | Закрити незбережений запис | Повернення до запису і втрата змін | `voice_note` |
| `ink` | `ui/ink_note:page` | Створити чи відкрити малюнок | Полотно, палітра, гумка, скасування, пошкоджені дані | `ink_note` |
| `ink-discard` | `ui/ink_note:showDialog` | Вийти до збереження малюнка | Скасувати вихід або відкинути зміни | `ink_note` |
| `areas` | `ui/area_settings:showModalBottomSheet+_sheet` | Керування сферами з дня та налаштувань | Доступні, приховані, закриті, перетягування, довгі назви | `area_lifecycle_flow` |
| `area-picker` | `ui/area_settings:_sheet` | Додати сферу | Вбудована чи власна, недоступні варіанти | `area_flow` |
| `area-editor` | `ui/area_settings:_sheet` | Створити чи змінити сферу | Назва, значок, попередній перегляд, поля, помилка введення | `area_lifecycle_flow` |
| `area-icon` | `ui/area_preview:_sheet` | Змінити значок сфери | Обраний значок, інші варіанти, перенесення сітки | `area_flow` |
| `area-delete` | `ui/area_settings:showDialog` | Видалити сферу | Довга назва, наслідки, скасування | `area_lifecycle_flow` |
| `area-entry` | `ui/area_card:showModalBottomSheet` | Розгорнути запис сфери | Рейтинг, поля, нотатки, довгий текст, збереження з клавіатурою | `area_flow` |
| `area-field` | `ui/area_fields_editor:showModalBottomSheet` | Додати і редагувати поле сфери | Кожен тип, обмеження, одиниці, помилки | `area_fields_flow` |
| `area-field-delete` | `ui/area_fields_editor:showDialog` | Видалити поле | Назва і небезпечна дія | `area_fields_flow` |

## Приватні трекери й цілі

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `trackers` | `ui/tracker_settings:showModalBottomSheet` | Відкрити трекери у налаштуваннях або конфігурації сфери | Приховано, ввімкнено, налаштування циклу та лічильника, нагадування | `tracker_flow` |
| `tracker-time` | `ui/tracker_settings:showTimePicker` | Змінити час нагадування трекера | Циферблат і введення, вибір та скасування | `tracker_flow` |
| `counter-history` | `ui/counter_history:showModalBottomSheet` | Історія лічильника | Тиждень, місяць, рік, нульові значення, обраний день | `private_tracker_flows` |
| `counter-editor` | `ui/counter_history:showModalBottomSheet` | Редагувати окремий день лічильника | Менше, більше, нуль, значення та кнопки | `private_tracker_flows` |
| `cycle-change` | `ui/cycle_card:showDialog` | Позначити початок або завершення періоду | Підтвердження дати, скасування | `tracker_flow` |
| `cycle-history` | `ui/period_history:showModalBottomSheet+_sheet` | Відкрити історію циклу | Календар, прогноз, пропуски, список за місяць, помилка та повтор | `cycle_calendar` |
| `cycle-day` | `ui/period_history:_sheet` | Вибрати день у календарі циклу | Запис за день, симптоми, зміна та збереження | `cycle_calendar` |
| `cycle-editor` | `ui/period_history:_sheet` | Додати чи змінити період | Відкритий, завершений, накладання дат, помилка | `private_tracker_flows` |
| `cycle-details` | `ui/period_history:_sheet` | Відкрити подробиці циклу | Довгий опис, дрібний текст, прокрутка | `cycle_calendar` |
| `cycle-date` | `ui/period_history:showDatePicker` | Змінити дату початку або кінця періоду | Вибір, обмеження, скасування | `cycle_calendar` |
| `cycle-delete` | `ui/period_history:showDialog` | Видалити період | Наслідки, кнопки видалення й скасування | `private_tracker_flows` |
| `goals` | `ui/goals:page` | У «Статистиці» відкрити «Мої цілі» в огляді поточного тижня | Перший запуск, прогрес, завершення, нагорода, історія | `goals_flow` |
| `goal-details` | `ui/goals:page` | Вибрати ціль | Інший тиждень, виконано частково й повністю, перехід до запису | `goals_flow` |
| `goal-editor` | `ui/goal_editor:page` | Створити або змінити тижневу ціль | Прогулянка, нотатка, частота, нагадування і невалідний ввід | `goal_editor` |
| `goal-end` | `ui/goal_editor:showDialog` | Завершити ціль | Скасування й підтвердження | `goal_editor` |
| `goal-time` | `ui/goal_editor:page` | Призначити час для цілі | Час, обраний варіант, застосування | `goal_editor` |

## Плани, повтори та робочий таймер

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `plan-date` | `ui/plan_week:showDatePicker` | Натиснути дату над тижнем | Минулий і майбутній день, перехід між місяцями | `plan_flow` |
| `plan-actions` | `ui/plan_actions:showModalBottomSheet+_actions` | Меню активної й завершеної задачі | Деталі, підзадачі, нотатки, редагування, видалення | `plan_flow` |
| `plan-scope` | `ui/plan_actions:_actions` | Змінити разове виконання або серію | Редагування і видалення, одинична дія та вся серія | `plan_flow` |
| `plan-delete` | `ui/plan_actions:showDialog` | Підтвердити видалення задачі | Одна задача і серія, скасування | `plan_flow` |
| `plan-editor` | `ui/plan_editor:page` | Створити чи редагувати задачу | Довга назва, пріоритет кольору, час, сфера, без дати завершення, помилка | `plan_flow` |
| `plan-area` | `ui/plan_editor:showModalBottomSheet` | Прив’язати задачу до сфери | Без сфери, доступні й обрана, перенесення назви | `plan_flow` |
| `plan-time` | `ui/plan_editor:showDialog` | Час задачі або завершення таймера | Цифри, розділювач, 12 і 24 години, застосування | `plan_flow` |
| `plan-alert` | `ui/plan_editor:page` | Задати сповіщення про задачу | Вимкнено, на початку, заздалегідь, попередній перегляд | `plan_alert_flow` |
| `plan-alert-missed` | `ui/task_notification:showDialog` | Зберегти сповіщення, час якого минув | Попередження і вибір дії | `plan_alert_flow` |
| `plan-save` | `ui/plan_editor:showDialog` | Змінити серію і зберегти | Підтвердження змін та повернення в редактор | `plan_flow` |
| `repeat` | `ui/plan_editor:page` | Вибрати повтор задачі | Один раз, щодня, щотижня, власне правило, немає дат | `recurrence_flow` |
| `repeat-custom` | `ui/repeat_editor:page` | Відкрити власне правило | Інтервал, дні тижня та місяця, прев’ю наступних дат | `recurrence_flow` |
| `repeat-end` | `ui/repeat_end:page` | Задати завершення повтору | Без обмежень, кількість разів, дата, помилка | `recurrence_flow` |
| `repeat-ordinal` | `ui/repeat_end:page` | Вибрати порядковий день місяця | День, позиція у місяці, обмеження | `recurrence_flow` |
| `repeat-time` | `ui/repeat_widgets:showTimePicker` | Ввести точний час через спільне поле | Фокус, текст, помилка, застосування | `recurrence_flow` |
| `schedule-date` | `ui/schedule_date:showDatePicker` | Початок разової події | Вибраний день, гранична дата | `recurrence_flow` |
| `schedule` | `ui/schedule_date:page` | Відкрити межі серії | Початок і кінець, попередження про хибний порядок, недоступна дія | `recurrence_flow` |
| `schedule-input` | `ui/schedule_date:showDatePicker` | Натиснути на межу в редакторі серії | Ручне введення, хибна дата і виправлення | `recurrence_flow` |
| `subtask` | `ui/task_work:page` | Змінити підзадачі з панелі задачі | Нові й виконані, редагування, довгий текст | `work_subtasks_flow` |
| `subtask-confirm` | `ui/task_work:showDialog` | Змінити виконання з підзадачами | Попередження, скасувати чи очистити відмітки | `work_subtasks_flow` |
| `timer` | `ui/work_timer:showModalBottomSheet` | Відкрити таймер задачі та сфери | Зупинено, запущено, пауза, час минув, сповіщення, згортання | `work_timer` |
| `timer-reset` | `ui/work_timer:showDialog` | Скинути таймер | Зберегти поточний час чи скинути | `work_timer` |

## Нагадування, будильники та звуки

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `reminders` | `ui/reminders:#_ReminderList` | Перемкнути «Плани» на нагадування та відкрити з налаштувань | Порожньо, активні й призупинені, попередження про дозвіл | `reminder_flow` |
| `reminder-details` | `ui/reminders:page` | Вибрати нагадування | Текст, перелік часів, активність, редагування | `reminder_flow` |
| `reminder-delete` | `ui/reminders:showDialog` | Видалити нагадування | Заголовок, скасування, видалення | `reminder_flow` |
| `reminder-editor` | `ui/reminder_editor:page` | Додати або змінити нагадування | Порожній текст, сфера, звук, повтор, помилка | `reminder_flow` |
| `reminder-times` | `ui/reminder_editor:page` | Налаштувати час нагадувань | Один або кілька часів, дублікати, видалення | `reminder_flow` |
| `reminder-time` | `ui/reminder_times:showTimePicker` | Ввести час нагадування | Клавіатура, підтвердження, помилка | `reminder_flow` |
| `reminder-repeat` | `ui/reminder_editor:page` | Вибрати повтор нагадування | Поточний вибір, власні правила, дата і кілька часів | `repeat_context` |
| `journal-prompt` | `ui/journal_prompt:page` | Налаштувати нагадування вести щоденник | Вимкнено, типові варіанти, власний час, прев’ю | `journal_prompt_flow` |
| `journal-time` | `ui/journal_prompt:page` | Задати власний час запису | Змінене значення і застосування | `journal_prompt_flow` |
| `alarms` | `ui/alarms:#_AlarmsList` | Перемкнути «Плани» на будильники | Список, найближчий сигнал, призупинення, проба, попередження | `alarm_flow` |
| `alarm-editor` | `ui/alarm_editor:page` | Додати, випробувати і змінити будильник | Час, підпис, звук, повторення, відкладення, минула дата, недоступність | `alarm_flow` |
| `alarm-device` | `ui/alarm_editor:showDialog` | Змінити пристрій для сигналу | Локальний, віддалений, довга й невідома назва | `alarm_devices` |
| `alarm-delete` | `ui/alarm_editor:showDialog` | Видалити будильник | Звичайний і пробний режими, скасування | `alarm_flow` |
| `alarm-repeat` | `ui/alarm_editor:page` | Вибрати повтор будильника | Дні тижня, довільне правило, межі серії | `repeat_context` |
| `alarm-preview` | `ui/alarm_screen:page` | Переглянути найближчий сигнал | Обкладинка і кнопки у режимі перегляду | `alarm_signal` |
| `alarm` | `ui/alarm_screen:#AlarmHost` | Зімітувати активний сигнал поверх відкритого редактора | Зупинка, відкласти, заборона дій, повернення до попереднього стану | `alarm_signal` |
| `sounds` | `ui/sound_settings:page` | Відкрити звуки в налаштуваннях | Групи, власні звуки, імпорт, очікування і помилки | `sound_settings` |
| `sound-picker` | `ui/sound_settings:page` | Вибрати звук для групи або події | Успадкований, вбудований, власний, без звуку, прослуховування | `sound_settings` |
| `sound-delete` | `ui/sound_settings:showDialog` | Видалити власний звук | Довга назва, підтвердження, невдала спроба | `sound_settings` |

## Нотатки, зв’язки та файли

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `folder-editor` | `ui/note_folder_actions:showDialog` | Створити папку або змінити її назву й колір | Поле назви, палітра, поточний колір, збереження | `notes_library` |
| `folder-menu` | `ui/note_folder_actions:PopupMenuButton` | Відкрити меню папки | Назва, переміщення, видалення | `notes_library` |
| `folder-delete` | `ui/note_folder_actions:showDialog` | Видалити папку | Підтвердження та скасування | `notes_library` |
| `folder-destination` | `ui/note_folder_actions:showModalBottomSheet` | Перемістити нотатку або папку | Дерево папок, пошук, створення папки | `notes_library` |
| `notes-sort` | `ui/note_folder_actions:PopupMenuButton` | Вибрати порядок відображення нотаток | Ручний порядок, режими сортування й поточний вибір | `notes_library` |
| `note-day-filter` | `ui/notes_dates:PopupMenuButton` | Вкладка дня у нотатках → сфера | Назва сфери, поточний вибір, контраст | `notes_dates` |
| `note-calendar` | `ui/notes_dates:showDialog+showModalBottomSheet` | Відкрити календар нотаток на Mac або iPhone | Місяць, вибір року, точки записів, поточна дата | `notes_dates` |
| `note-archive` | `ui/notes_archive:#NotesArchive` | Переглянути нотатки за датами | Дерево дат, лічильники, бічна панель на Mac | `notes_dates` |
| `note-source` | `ui/note_source_editor:showDialog` | Редагувати текст дня через нотатки | Дата, текст, скасування і збереження | `note_source_flow` |
| `note-search` | `ui/notes_page:#_search` | Знайти нотатку й очистити рядок пошуку | Збіги, немає результатів, фокус, перехід назад | `notes_flow` |
| `note-menu` | `ui/notes_page:PopupMenuButton` | Меню нотатки у списку та всередині фільтра | Закріпити, експорт, відв’язати, видалити, недоступні команди | `notes_flow` |
| `note-delete` | `ui/notes_page:showDialog` | Видалити нотатку | Підтвердження, скасування, відновлення з повідомлення | `notes_flow` |
| `note-date` | `ui/notes_page:showDatePicker` | Вибрати день для фільтра | Поточна й обрана дата, скасування | `day_notes_calendar` |
| `note-area` | `ui/notes_page:showModalBottomSheet` | Відфільтрувати за сферою | Колір, назва і значок, довгий список | `area_notes_flow` |
| `note-task` | `ui/note_links:page` | Вибрати задачу для перегляду нотаток | Пошук, дата, повторювана задача, порожній список | `task_notes_flow` |
| `task-note-date` | `ui/task_notes:showDatePicker` | Вибрати дату нотаток задачі | Виконання серії, підказка, обраний день | `task_notes_flow` |
| `linked-notes` | `ui/note_scope:page` | Відкрити нотатки дня, сфери або задачі | Порожньо, прив’язаний список, фільтр, додавання | `day_notes_flow` |
| `note-existing` | `ui/notes_page:page` | Прив’язати наявну нотатку | Пошук, список кандидатів, повернення без вибору | `area_notes_flow` |
| `note-detach` | `ui/note_scope:showDialog` | Відв’язати нотатку з відфільтрованого списку | Назва цілі, вибір дії | `task_notes_flow` |
| `note-editor` | `ui/notes_page:page` | Відкрити нотатку чи створити нову | Текст, Markdown, чекліст, клавіатура, порожній текст, збереження, помилка, скасування | `note_editor_markdown` |
| `note-reader` | `ui/note_reader:#_NoteReader` | Перемкнутись у режим читання | Заголовки, текст, списки, відмічені пункти, прогрес | `notes_flow` |
| `note-format` | `ui/note_toolbar:showModalBottomSheet` | Додаткові команди форматування | Виділення, прев’ю, застосування, закриття | `note_toolbar` |
| `note-links` | `ui/note_links:showModalBottomSheet` | Додати зв’язок у редакторі | День, сфера, задача, доступні дії | `note_links` |
| `note-link-picker` | `ui/note_links:page` | Вибрати адресата зв’язку | Усі три види, активний фільтр, порожньо, зв’язок уже є | `note_links` |
| `note-link-date` | `ui/note_links:showDatePicker` | Змінити дату в переліку зв’язків | Поточна дата, інший місяць, скасування | `note_links` |
| `note-unlink` | `ui/note_links:showDialog` | Вилучити зв’язок із редактора | Скасувати або підтвердити, решта позначок зв’язку | `note_links` |
| `note-import` | `ui/note_files:page` | Відкрити попередній перегляд Markdown на Apple | Довгий файл і назва, перегляд, підтвердження імпорту | `note_files_flow` |
| `note-file-error` | `ui/note_files:showDialog` | Зімітувати помилку читання файлу | Причина, відмова чи повтор, доступність кнопок | `note_files_flow` |
| `note-export` | `ui/note_files:showModalBottomSheet` | Експортувати нотатку на Apple | Назва, формат, очікування, скасування і помилка | `note_files_flow` |

## Статистика та архів

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `stats-calendar` | `ui/stats_calendar:#_Calendar` | Перемкнути огляд на календар | Крапки, числа, обличчя, день без оцінки, сьогодні, вибраний день | `stats_calendar` |
| `stats-date` | `ui/insights:showDatePicker` | Перейти до обраної дати | Інший рік і місяць, межі даних | `stats_period_flow` |
| `stats-period` | `ui/stats_filters:showModalBottomSheet` | Відкрити вибір періоду | Тиждень, місяць, рік та активна позначка | `stats_period_flow` |
| `stats-filter` | `ui/stats_filters:#_AreaFilter` | Відкрити фільтр сфер | Усі, одна сфера, довгий перелік | `stats_calendar` |
| `stats-range` | `ui/stats_filters:showDateRangePicker` | Вибрати довільний діапазон | Початок, кінець, скасування, межа сьогодні | `stats_dashboard` |
| `stats-single-day` | `ui/stats_filters:showDatePicker` | Вибрати один день | Поточний день, попередній рік, скасування | `stats_dashboard` |
| `stats-ai-question` | `ui/stats_ai:PopupMenuButton` | Вибрати запитання для ШІ | З порівнянням і без нього, власне запитання | `stats_ai` |
| `health-preview` | `ui/health_day:page` | Переглянути імпорт за день | Сон, тренування, накладання, повторне відкриття | `health_settings` |
| `health-date` | `ui/health_settings:showDatePicker` | Обрати дату в Apple Health | Поточний день, ніч через північ і межа діапазону | `health_settings` |
| `health-options` | `ui/health_settings:PopupMenuButton` | Вибрати категорію для очищення | Сон і тренування, скасування | `health_settings` |
| `health-auto-remove` | `ui/health_settings:showDialog` | Вимкнути автоматичне оновлення категорії Apple Health | Попередження, скасування та збереження | `health_settings` |
| `health-clear` | `ui/health_settings:showDialog` | Підтвердити очищення рішень | Назва категорії, скасування, підтвердження | `health_settings` |
| `stats-week` | `ui/stats_week:#_WeekChart` | Огляд тижня | Сім колонок, пропущені оцінки, обраний день | `stats_overview` |
| `stats-month` | `ui/stats_month:#_MonthOverview` | Огляд місяця | Короткий і довгий місяць, пропуски, підписи днів | `stats_period_flow` |
| `stats-year` | `ui/stats_year:#_YearOverview` | Огляд року | Дванадцять місяців, без оцінки, серія днів, найкращий місяць | `stats_year` |
| `stats-month-entries` | `ui/stats_period:page` | Перейти до записів місяця | Список, дати та позначки, перехід до дня | `stats_year` |
| `stats-report` | `ui/stats_report:page` | Вибрати звіт сфери | Графік, шкала, текст і дані запису, пропущені значення | `stats_area_reports` |
| `stats-fields` | `ui/stats_fields:#_FieldSummary` | Порівняти поля у звіті | Різні типи, довгі назви, одиниці і колір | `stats_fields` |
| `stats-tip` | `ui/stats_tip:page` | Розгорнути тижневу підказку | Групи настроїв, прогулянки, перехід до запису | `stats_tip` |
| `archive-day` | `ui/archive_day:page` | Відкрити день із календаря, звіту, цілі або сповіщення | Архів і доступне редагування, обкладинка, відсутність запису, нотатки й медіа | `archive_calendar_flow` |
| `archive-week` | `ui/archive_week:page` | Перейти з архівного дня до тижня | Поточний або давній тиждень, межа року, повернення до дня | `archive_calendar_flow` |

## Час у застосунках

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `app-devices` | `ui/device_app_usage:#DeviceAppUsage` | Перемкнути пристрій та групування | Програми або сфери, кільце, денні стовпчики, порожньо, довгі назви | `desktop_app_usage` |
| `phone-usage-date` | `ui/usage_devices:showDatePicker` | На iOS обрати день для введення екранного часу | Межі періоду, вибір і скасування | `usage_devices` |
| `phone-usage-time` | `ui/usage_devices:showDialog` | На iOS ввести екранний час телефона | Дата, введене значення та збереження | `usage_devices` |
| `app-filter` | `ui/app_time_page:DropdownButton` | На iOS відкрити фільтр підключених груп | Усі програми, сфера, задача, порожня група | `app_time_page` |
| `app-link` | `ui/app_time_links:showDialog` | Прив’язати застосунок до сфери чи задачі | Створення, зміна, відв’язування, помилка | `app_time_links` |
| `app-link-target` | `ui/app_time_links:DropdownButton` | Відкрити список цілей у вікні зв’язку | Поточна ціль, довга назва, інші варіанти | `app_time_links` |
| `app-rules` | `ui/app_usage_limits:#AppRulesPanel` | Відкрити правила й обмеження | Локальні й синхронізовані, відсутність мережі, очікування доставки | `app_usage_limits` |
| `app-rule-delete` | `ui/app_usage_limits:showDialog` | Видалити правило | Скасування, підтвердження та збій | `app_usage_limits` |
| `app-limit` | `ui/app_limit_editor:showDialog` | Створити чи змінити ліміт | Тривалість, дні, сповіщення, відхилений дозвіл, зміни на іншому пристрої | `app_rule_editor` |
| `app-limit-range` | `ui/app_limit_editor:showDateRangePicker` | Вибрати свій діапазон ліміту | Один день, перехід між місяцями, початок і кінець | `app_rule_editor` |
| `app-limit-rule` | `ui/app_limit_editor:DropdownButton` | Прив’язати ліміт до правила | Немає активної прив’язки, поточне, недоступне правило | `app_rule_editor` |

## Обліковий запис, дані та синхронізація

| ID | Код | Дія | Що зняти | Тест |
| --- | --- | --- | --- | --- |
| `support` | `ui/settings_page:page` | Підтримка → Написати нам | Чернетка, згода, відсутня мережа, підтвердження доставки й перевірка статусу | `support_page` |
| `support-screenshot` | `ui/support_screenshot:showDialog` | Відкрити доданий знімок у зверненні | Перегляд, масштабування та закриття без надсилання | `support_page` |
| `account` | `ui/settings_page:page` | Відкрити профіль у налаштуваннях | Без входу, очікування браузера, скасування, помилка, вхід, вихід, відновлення сеансу | `account_page` |
| `devices` | `ui/trusted_devices:#_devicePanel` | Відкрити список пристроїв в обліковому записі | Поточний, віддалений, очікування довіри, довга назва, офлайн | `account_page` |
| `device-confirm` | `ui/trusted_devices:showDialog` | Відкрити підтвердження дії з пристроєм | Скасування, підтвердження на макеті авторизації, помилка | `account_page` |
| `sync-categories` | `ui/account_page:showModalBottomSheet` | Обрати категорії синхронізації | Усі, окремі, налаштування теми, вимкнені, збереження | `sync_categories` |
| `sync-status` | `ui/settings_page:page` | Відкрити статус обміну | Вимкнено, немає мережі, у черзі, доставлено, конфлікт, помилка та повтор | `sync_status_data` |
| `sync-account` | `ui/sync_status:page` | Перейти до профілю зі статусу обміну | Керування пристроями й повернення на попередній екран | `account_page` |
| `sync-conflicts` | `ui/sync_conflicts:page` | Розгорнути невирішені конфлікти | Дві версії поля, довгі значення, мова, тема, стан після вирішення | `sync_conflicts` |
| `sync-confirm` | `ui/sync_conflicts:showDialog` | Підтвердити вибір версії | Обидва варіанти, скасування, наступне поле | `sync_preferences` |
| `sync-note-resolution` | `ui/sync_conflicts:showDialog` | Відкрити конфлікт нотатки й обрати спосіб збереження | Ручне об’єднання тексту, перегляд оригіналу та копії перед збереженням обох версій | `sync_conflicts` |
| `protection` | `ui/settings_page:page` | Відкрити захист на Apple | Огляд, створення, зміна, успіх, біометрія, затримка, вимкнення, помилки | `protection_flow` |
| `backup` | `ui/backup_page:page` | Відкрити зашифровану копію зі сховища на Apple | Очікування, недоступна копія, створення, перевірка, заміна, пароль і його підтвердження | `backup_page` |
| `analytics` | `ui/analytics_settings:showModalBottomSheet` | Відкрити налаштування аналітики | Увімкнено, вимкнено, опис, повернення | `onboarding_settings` |

## Додаткові перевірки кожного екрана

- Порівняти 320 × 568 з текстом 200%, 390 × 844 із системними відступами, поворот 667 × 375, вітання Mac 940 × 650, робоче вікно 1040 × 780 та його зміну розміру. Для довгих рядків повторити з найбільшою локалізованою назвою і арабською розкладкою справа наліво. Для тексту перевіряти контраст 4,5∶1 на фактичному фоні кадру.
- Окремо перевірити приховані частини списку, колір фокусу, наведення, натискання, заблоковані дії, попередження, індикатори, короткі повідомлення з діями, меню і темне тло під діалогом. Змінити тему поверх відкритої форми, переконатися, що вміст, фокус, прокрутка, таймер і чернетка збережені.
- Для iPhone перевірити нативну панель вкладок, повернення жестом, Face ID за наявності, системний вибір програм, звіт екранного часу, таймер на заблокованому екрані. Для Mac перевірити Tab, Shift+Tab, Escape, наведення, зміну ширини і повернення з браузера. Окремо повторити на Android з його кнопкою повернення й дозволами та на Windows і Linux для доступних сценаріїв.
- Нативні запити дозволів, браузер, системне меню файлів, біометрія та інтеграції ОС мають окремі перевірки на пристрої. У тестах віджетів [тестова конфігурація](../denoti/test/flutter_test_config.dart) може вмикати Apple-сервіси через заглушку. Позначати такий кадр як Flutter, окремо від симулятора та фізичного пристрою.

## Підтримка карти

З каталогу `denoti` виконати `flutter test test/theme_screen_inventory_test.dart`. При додаванні маршруту, діалогу, панелі чи вбудованого стану записати рядок до відповідної таблиці, додати сценарій знімка і перевірити потрібні стани. Надалі зберігати ID, навіть коли змінюються назва та переклади.

Перевірка порівнює кількість відомих викликів у файлах і порядок вкладок. Вона виявляє нові й застарілі входи, зокрема повторні виклики з одного файла. Вона не виконує навігацію. Заміна вмісту за тим самим викликом, новий вбудований стан, нативний екран або власна обгортка потребують ручної звірки. При появі нового API переходу розширити перелік у тесті й додати контрольний приклад.
