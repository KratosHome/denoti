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
  String get welcomeBody =>
      'Позначай настрій і записуй, що відбулося. За тиждень побачиш, у які дні тобі було краще і що їх об’єднує.';

  @override
  String get localPhone => 'Записи тільки на телефоні';

  @override
  String get localMac => 'Записи тільки на Mac';

  @override
  String get localDetail => 'Без реєстрації. Щоденник безкоштовний.';

  @override
  String get sync => 'Синхронізація між пристроями';

  @override
  String get syncDetail => 'Згодом  ·  підписка за \$5 на місяць';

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
  String get stats => 'Статистика';

  @override
  String get settings => 'Налаштування';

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
  String get saved => 'Запис збережено';

  @override
  String get saveError => 'Не вдалося зберегти запис. Спробуй ще раз.';

  @override
  String get readError =>
      'Не вдалося прочитати записи. Дані залишаються на пристрої.';

  @override
  String get retry => 'Спробувати ще раз';

  @override
  String get language => 'Мова';

  @override
  String get systemLanguage => 'Мова системи';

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
  String get weekEmpty => 'Збережи перший запис, щоб побачити статистику.';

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
}
