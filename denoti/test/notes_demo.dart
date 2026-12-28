import 'package:denoti/data/journal_store.dart';

/// Seed an empty test journal only. Normal app startup never imports this file.
void seedNotesDemo(JournalStore store, DateTime today) {
  if (store.started ||
      store.notes().isNotEmpty ||
      store.noteFolders().isNotEmpty) {
    throw StateError('An empty test journal is required');
  }
  DateTime day(int offset) =>
      DateTime(today.year, today.month, today.day - offset);
  store.setLanguage('uk');
  final work = store.createNoteFolder('Робота', color: 0);
  final ideas = store.createNoteFolder('Ідеї', color: 3);
  final personal = store.createNoteFolder('Особисте', color: 1);
  final trips = store.createNoteFolder('Подорожі', color: 2);
  final books = store.createNoteFolder('Книжки', color: 0);
  final sport = store.createNoteFolder('Спорт', color: 2);
  final denoti = store.createNoteFolder('Denoti', parentId: work, color: 3);
  final design = store.createNoteFolder('Дизайн', parentId: denoti, color: 1);
  final meetings = store.createNoteFolder('Зустрічі', parentId: work, color: 2);
  final carpathians = store.createNoteFolder(
    'Карпати',
    parentId: trips,
    color: 0,
  );
  final recipes = store.createNoteFolder(
    'Рецепти',
    parentId: personal,
    color: 3,
  );
  store.createNoteFolder('На потім', parentId: ideas);
  store.orderNoteFolders(null, [work, ideas, personal, trips, books, sport]);
  store.saveDay(
    day(0),
    (mood: 5, note: 'Сьогодні хочу більше часу для читання.'),
    {
      'work': const AreaEntry(
        scale: AreaScale.points,
        note: 'Уточнити пріоритети на наступний тиждень.',
        rating: 4,
      ),
    },
  );
  for (final (folder, title, text, dates)
      in <(String?, String, String, List<int>)>[
        (
          work,
          'План тижня',
          'Пн — огляд макетів. Ср — демо прототипу. Пт — підсумки.',
          [0, 3],
        ),
        (
          work,
          'Ранковий огляд',
          'Відповісти на питання команди й оновити опис задач.',
          [1],
        ),
        (
          denoti,
          'План релізу',
          'Перевірити нотатки, вкладення та перехід до потрібного дня.',
          [0, 2],
        ),
        (
          denoti,
          'Перевірка синхронізації',
          'Порівняти розташування нотаток після роботи без мережі.',
          [1],
        ),
        (
          design,
          'Обкладинки для світлої та темної тем на маленькому екрані',
          'Зробити два варіанти й перевірити контраст заголовка.',
          [7],
        ),
        (
          design,
          'Іконки',
          'Спробувати тонший контур і більше місця між діями.',
          [12],
        ),
        (
          meetings,
          'Демо в п’ятницю',
          'Почати із запису думки. Показати пошук та експорт.',
          [4],
        ),
        (
          meetings,
          'Підсумки місяця',
          'Зібрати приклади із відгуків і визначити три пріоритети.',
          [32],
        ),
        (ideas, 'Ідея для обкладинки', 'Нове небо та вечірні схили.', [0]),
        (
          ideas,
          'Мапа улюблених місць',
          'Додати назву, фото та короткий спогад для кожної точки.',
          [1, 8],
        ),
        (
          ideas,
          'Добірка на вихідні',
          'Прогулянка біля річки, виставка графіки, нова кав’ярня.',
          [2],
        ),
        (
          ideas,
          'Лист у майбутнє',
          'Що хочу згадати про цей рік через п’ять років?',
          [],
        ),
        (
          personal,
          'Малі радощі',
          'Гаряче какао після прогулянки, свіжа випічка і тиха музика.',
          [0],
        ),
        (
          personal,
          'Зимовий вечір',
          'Підготувати настільні ігри, чай та пледи.',
          [6],
        ),
        (
          recipes,
          'Печені яблука',
          'Вирізати серединки й наповнити сумішшю горіхів та кориці.',
          [14],
        ),
        (
          recipes,
          'Сніданок на двох',
          'Йогурт, заморожені ягоди, гранола й крапля меду.',
          [36],
        ),
        (
          trips,
          'Львів за два дні',
          'Перший день — центр і книгарні. Другий — парк і галерея.',
          [65],
        ),
        (
          trips,
          'Маршрут на весну',
          'Порівняти ранкові потяги та зберегти адреси музеїв.',
          [110],
        ),
        (
          carpathians,
          'Зимовий рюкзак',
          'Термос, ліхтарик, запасні рукавиці, теплі шкарпетки.',
          [180],
        ),
        (
          carpathians,
          'Після походу',
          'Занотувати час на підйом і додати фото з полонини.',
          [375],
        ),
        (
          books,
          'Черга читання',
          'Спочатку збірка оповідань, потім біографія фотографки.',
          [0],
        ),
        (
          books,
          'Нотатки з читацького клубу',
          'Обговорити альтернативний фінал і мотивацію героїв.',
          [22],
        ),
        (
          sport,
          'Ранкова пробіжка',
          'П’ять кіл парком у спокійному темпі.',
          [0, 2],
        ),
        (
          sport,
          'Плавання',
          'Спробувати інший ритм дихання на наступному занятті.',
          [8],
        ),
        (null, 'Список покупок', 'Мандарини, житній хліб, імбир та кава.', [0]),
        (
          null,
          'Забрати посилку',
          'Після обіду зайти у відділення біля парку.',
          [1],
        ),
        (
          null,
          'Швидка думка',
          'Записати звуки зимового міста для домашнього проєкту.',
          [],
        ),
      ]) {
    final note = store.saveNote(
      title: title,
      body: text,
      links: NoteLinks(days: dates.map(day).toList()),
      initialFolderId: folder,
    );
    if (title == 'План релізу') store.setNotePinned(note.id, true);
  }
  store.markStarted();
}
