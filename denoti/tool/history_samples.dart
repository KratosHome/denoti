import 'dart:math';

import 'package:denoti/data/journal_store.dart';

const _areas = [
  Area(id: 'work', scale: AreaScale.points),
  Area(id: 'sport', scale: AreaScale.faces),
  Area(id: 'love', scale: AreaScale.hearts),
  Area(id: 'sleep', scale: AreaScale.faces),
];

const _notes = [
  [
    'День виснажив. Лягаю раніше.',
    'Важко було зосередитися навіть на дрібницях.',
    'Переніс кілька справ і вимкнув сповіщення.',
    'Потрібна пауза. Залишив на завтра тільки одну справу.',
  ],
  [
    'Довелося змінити плани. Завтра спробую ще раз.',
    'Справ було забагато. Ввечері нарешті стало тихо.',
    'Через дощ скоротив прогулянку. Вдома почитав.',
    'Усе довелося переробити. Наступного разу почну з чернетки.',
  ],
  [
    'Звичайний день. Встиг зробити найважливіше.',
    'Ранок почався з кави й короткого списку справ.',
    'Ввечері розібрав старі фотографії. Знайшов кілька вдалих кадрів.',
    'Довго збирався, зате нарешті навів лад на столі.',
  ],
  [
    'Знайшов час для себе. Хочу частіше так робити.',
    'Після обіду з’явилося друге дихання.',
    'Зустрілися з друзями без жодного плану. Гарний вечір.',
    'Пройшовся новим маршрутом. Хочу повернутися туди з камерою.',
  ],
  [
    'Усе склалося як хотілося. Навіть вечір залишився вільним.',
    'Давно не було стільки енергії та ідей!',
    'Завершив те, що відкладав кілька тижнів. Нарешті!',
    'Сьогодні вистачило сил і на справи, і на відпочинок.',
  ],
];

/// Each date has the same sample in the calendar and in every overview.
({
  Map<DateTime, Entry> entries,
  List<Area> areas,
  Map<DateTime, Map<String, AreaEntry>> byDay,
})
historySamples(DateTime first, DateTime last) {
  final entries = <DateTime, Entry>{};
  final byDay = <DateTime, Map<String, AreaEntry>>{};
  for (
    var day = DateTime(first.year, first.month, first.day);
    !day.isAfter(last);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (day.day == 11 && day.month.isOdd) {
      entries[day] = (
        mood: null,
        note: 'Сьогодні без оцінок. Залишу собі цей вечір.',
      );
      continue;
    }
    final random = Random(day.year * 10000 + day.month * 100 + day.day);
    final weekend = day.weekday >= DateTime.saturday;
    final trend = const [0, -1, 0, 1, 1, 0, 1, 0, -1, 0, 1, 0][day.month - 1];
    final energy = random.nextInt(5) + random.nextInt(5);
    final mood = ((energy + trend + (weekend ? 2 : 0)) ~/ 2 + 1).clamp(1, 5);
    final options = _notes[mood - 1];
    entries[day] = (mood: mood, note: options[random.nextInt(options.length)]);

    final work = 1 + random.nextInt(5);
    final walk = random.nextBool();
    final together = random.nextInt(4) != 0;
    final hours = (4 + mood + random.nextInt(3) - 1).clamp(5, 9);
    byDay[day] = {
      if (!weekend)
        'work': AreaEntry(
          scale: AreaScale.points,
          rating: work,
          note: work >= 4
              ? 'Завершив складну задачу до обіду.'
              : 'Наради зайняли пів дня.',
        ),
      if (day.day == 7)
        'sport': const AreaEntry(
          scale: AreaScale.faces,
          note: 'День відпочинку між тренуваннями.',
        )
      else if (day.weekday == DateTime.wednesday || random.nextBool())
        'sport': AreaEntry(
          scale: AreaScale.faces,
          rating: 2 + random.nextInt(4),
          duration: 15 + 5 * random.nextInt(12),
          walk: walk,
          note: walk ? 'Пройшовся парком біля дому.' : 'Тренування в залі.',
        ),
      if (weekend || random.nextInt(3) == 0)
        'love': AreaEntry(
          scale: AreaScale.hearts,
          rating: together ? 2 : 1,
          note: together
              ? 'Приготували вечерю разом.'
              : 'Не зійшлися в планах на вихідні.',
        ),
      'sleep': AreaEntry(
        scale: AreaScale.faces,
        rating: hours - 4,
        duration: hours,
        note: hours < 7 ? 'Заснув пізно.' : 'Прокинувся до будильника.',
      ),
    };
  }
  return (entries: entries, areas: _areas, byDay: byDay);
}
