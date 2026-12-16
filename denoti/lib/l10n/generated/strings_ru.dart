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
  String get welcomeBody =>
      'Отмечай настроение и записывай, что произошло. Через неделю увидишь, в какие дни тебе было лучше и что их объединяет.';

  @override
  String get localPhone => 'Записи только на телефоне';

  @override
  String get localMac => 'Записи только на Mac';

  @override
  String get localDetail => 'Без регистрации. Дневник бесплатный.';

  @override
  String get sync => 'Синхронизация между устройствами';

  @override
  String get syncDetail => 'Скоро · 5 \$ в месяц';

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
  String get stats => 'Статистика';

  @override
  String get settings => 'Настройки';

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
  String get saved => 'Запись сохранена';

  @override
  String get saveError => 'Не удалось сохранить запись. Попробуй ещё раз.';

  @override
  String get readError =>
      'Не удалось загрузить записи. Они по-прежнему хранятся на этом устройстве.';

  @override
  String get retry => 'Попробовать ещё раз';

  @override
  String get language => 'Язык';

  @override
  String get systemLanguage => 'Язык системы';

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
  String get weekEmpty => 'Сохрани первую запись, чтобы увидеть статистику.';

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
}
