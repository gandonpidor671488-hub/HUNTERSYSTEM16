import 'models.dart';

const List<String> statKeys = ['str', 'end', 'int', 'dis', 'hea'];

const Map<String, String> statNames = {
  'str': 'Сила',
  'end': 'Выносливость',
  'int': 'Интеллект',
  'dis': 'Дисциплина',
  'hea': 'Здоровье',
};

const List<String> weekdayNames = [
  'Понедельник',
  'Вторник',
  'Среда',
  'Четверг',
  'Пятница',
  'Суббота',
  'Воскресенье',
];

const List<String> weekdayShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

// Порядок групп на экране заданий
const List<String> groupOrder = ['Тренировка', 'Отдых', 'Тело', 'Ум', 'Дисциплина', 'Свои'];

int xpForLevel(int level) => 100 + level * level * 15;

String rankFor(int level) {
  if (level >= 75) return 'S';
  if (level >= 50) return 'A';
  if (level >= 35) return 'B';
  if (level >= 20) return 'C';
  if (level >= 10) return 'D';
  return 'E';
}

// Задания, которые есть каждый день
const List<Quest> baseQuests = [
  Quest(id: 'body_warm', title: 'Зарядка', group: 'Тело', stat: 'end', target: 10, unit: 'мин', step: 5, xp: 15),
  Quest(id: 'body_water', title: 'Вода', group: 'Тело', stat: 'hea', target: 8, unit: 'стак.', step: 1, xp: 15),
  Quest(id: 'body_steps', title: 'Шаги', group: 'Тело', stat: 'end', target: 8000, unit: 'шагов', step: 1000, xp: 20),
  Quest(id: 'body_sleep', title: 'Лечь спать до 23:30', group: 'Тело', stat: 'hea', target: 1, unit: '', step: 1, xp: 15),
  Quest(id: 'mind_read', title: 'Чтение', group: 'Ум', stat: 'int', target: 20, unit: 'мин', step: 5, xp: 20),
  Quest(id: 'mind_lang', title: 'Изучение языка', group: 'Ум', stat: 'int', target: 15, unit: 'мин', step: 5, xp: 15),
  Quest(id: 'mind_skill', title: 'Курс или навык', group: 'Ум', stat: 'int', target: 30, unit: 'мин', step: 10, xp: 20),
  Quest(id: 'disc_clean', title: 'Уборка', group: 'Дисциплина', stat: 'dis', target: 10, unit: 'мин', step: 5, xp: 10),
  Quest(id: 'disc_plan', title: 'План на день', group: 'Дисциплина', stat: 'dis', target: 1, unit: '', step: 1, xp: 10),
  Quest(id: 'disc_social', title: 'Время без соцсетей', group: 'Дисциплина', stat: 'dis', target: 60, unit: 'мин', step: 15, xp: 15),
];

// Дни тренировок (повышенный XP)
const List<Quest> trainingQuests = [
  Quest(id: 'train_warm', title: 'Разминка', group: 'Тренировка', stat: 'end', target: 10, unit: 'мин', step: 5, xp: 20),
  Quest(id: 'train_main', title: 'Основная тренировка', group: 'Тренировка', stat: 'str', target: 60, unit: 'мин', step: 15, xp: 60),
  Quest(id: 'train_stretch', title: 'Растяжка', group: 'Тренировка', stat: 'hea', target: 10, unit: 'мин', step: 5, xp: 20),
  Quest(id: 'train_protein', title: 'Питание: норма белка', group: 'Тренировка', stat: 'hea', target: 1, unit: '', step: 1, xp: 20),
];

// Остальные дни: лёгкая активность и восстановление
const List<Quest> restQuests = [
  Quest(id: 'rest_walk', title: 'Лёгкая активность (прогулка)', group: 'Отдых', stat: 'end', target: 30, unit: 'мин', step: 10, xp: 20),
  Quest(id: 'rest_recover', title: 'Восстановление: растяжка, отдых', group: 'Отдых', stat: 'hea', target: 10, unit: 'мин', step: 5, xp: 15),
];

const List<PenaltyDef> penaltyPool = [
  PenaltyDef('Штрафные приседания', 50, 'раз', 10),
  PenaltyDef('Штрафные отжимания', 30, 'раз', 5),
  PenaltyDef('Быстрая ходьба', 20, 'мин', 5),
  PenaltyDef('Штрафная планка', 3, 'мин', 1),
];

const List<TitleDef> allTitles = [
  TitleDef('newbie', 'Игрок', 'Начало пути'),
  TitleDef('streak3', '3 дня без пропусков', 'Серия из 3 дней'),
  TitleDef('streak7', '7 дней без пропусков', 'Серия из 7 дней'),
  TitleDef('streak14', '14 дней без пропусков', 'Серия из 14 дней'),
  TitleDef('streak30', 'Несгибаемый', 'Серия из 30 дней'),
  TitleDef('raid1', 'Победитель рейда', 'Первый выполненный рейд'),
  TitleDef('tasks100', 'Сотня заданий', '100 выполненных заданий'),
  TitleDef('lvl10', 'Охотник D-ранга', 'Достигнут 10 уровень'),
  TitleDef('lvl20', 'Охотник C-ранга', 'Достигнут 20 уровень'),
];

TitleDef titleById(String id) {
  for (final t in allTitles) {
    if (t.id == id) return t;
  }
  return allTitles.first;
}
