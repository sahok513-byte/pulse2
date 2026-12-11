import 'dart:math';
import 'models.dart';

class TaskGenerator {
  final Random _random = Random();

  final List<String> _recentCategories = [];
  static const int _recentLimit = 6;

  static int _tierOf(String level) {
    switch (level) {
      case 'novice':
        return 1;
      case 'brave':
      case 'max':
        return 3;
      case 'standard':
      default:
        return 2;
    }
  }

  void _rememberCategory(String category) {
    _recentCategories.remove(category);
    _recentCategories.add(category);
    if (_recentCategories.length > _recentLimit) {
      _recentCategories.removeAt(0);
    }
  }

  String _pick(List<String> list) => list[_random.nextInt(list.length)];

  static const Map<String, String> _costumeGenitive = {
    'costume_maid': 'горничной',
    'costume_catgirl': 'кошкодевочки',
    'costume_nurse': 'медсестры',
    'costume_student': 'студентки',
    'costume_bunny': 'зайки',
    'costume_secretary': 'секретарши',
  };

  // ---------- ЕЖЕДНЕВНАЯ БАЗА ----------

  static const List<String> _voiceNovice = [
    '«Привет! Как приятно тебя видеть снова.»',
    '«Сегодня отличный день для прогулки, правда?»',
    '«Эта юбка мне очень идёт, мне кажется.»',
    '«Спасибо, что помог мне — ты такой милый.»',
    '«Я немного волнуюсь, но всё будет хорошо.»',
    '«Не могла бы ты показать, как это делается?»',
  ];

  static const List<String> _voiceStandard = [
    '«Ой, я совсем забыла зонт дома! Придётся переждать дождь где-нибудь в кафе.»',
    '«Я так долго выбирала это платье и наконец решилась его надеть. Как тебе?»',
    '«Знаешь, я записалась на танцы. Всегда мечтала научиться двигаться грациозно.»',
    '«Давай зайдём в тот магазинчик? Говорят, там чудесные духи.»',
    '«Если я задержусь на работе, не жди меня с ужином. Я предупредила, да?»',
  ];

  static const List<String> _voiceBrave = [
    '«— Девушка, подскажите, как пройти к театру? — Конечно: направо, затем два квартала прямо. Вам понравится здание, оно старинное.»',
    '«— Кажется, мы раньше не встречались. Меня зовут Алиса. — Очень приятно! Я как раз собиралась на кофе. Составишь компанию?»',
    '«— Что вы будете заказывать? — Латте с сиропом, пожалуйста. И, если можно, круассан — я сегодня заслужила.»',
    '«— Мне нужна ваша помощь с выбором подарка. — С удовольствием! Расскажите, что она любит, и мы подберём что-то особенное.»',
  ];

  List<TaskItem> generateDailyTasks({
    required String level,
    required Map<String, bool> disabledCategories,
  }) {
    final tier = _tierOf(level);
    final tasks = <TaskItem>[];

    if (disabledCategories['water'] != true) {
      tasks.add(TaskItem(
        title: 'Вода 2 л', subtitle: 'Выпить за день',
        zone: 'practice', slot: 'habit', status: 'planned',
        reward: 15, penalty: 15, intensity: 1, kind: 'daily',
        category: 'water',
        hint: 'Ставь бутылку на видное место. Пол-литра каждые пару часов — и к вечеру норма закрыта.',
      ));
    }

    if (disabledCategories['posture'] != true) {
      tasks.add(TaskItem(
        title: 'Осанка', subtitle: 'Держать спину 30 мин',
        zone: 'practice', slot: 'habit', status: 'planned',
        reward: 15, penalty: 15, intensity: 1, kind: 'daily',
        durationSec: 1800, category: 'posture',
        hint: 'Проверка: лопатки, затылок и поясница касаются стены. Подбородок — параллельно полу.',
      ));
    }

    if (disabledCategories['voice'] != true) {
      final isDialogue = tier >= 3;
      final line = isDialogue
          ? _pick(_voiceBrave)
          : (tier == 1 ? _pick(_voiceNovice) : _pick(_voiceStandard));
      tasks.add(TaskItem(
        title: 'Голос',
        subtitle: isDialogue ? 'Озвучь диалог по ролям' : 'Произнеси вслух',
        zone: 'practice', slot: 'habit', status: 'planned',
        reward: 15, penalty: 15, intensity: isDialogue ? 2 : 1, kind: 'daily',
        category: 'voice',
        hint: line,
      ));
    }

    if (disabledCategories['skincare'] != true) {
      tasks.add(TaskItem(
        title: 'Уход за кожей', subtitle: 'Вечерний ритуал',
        zone: 'practice', slot: 'habit', status: 'planned',
        reward: 15, penalty: 15, intensity: 1, kind: 'daily',
        category: 'skincare',
        hint: 'Очищение → тоник → крем. Три шага, пять минут — и кожа скажет спасибо.',
      ));
    }

    return tasks;
  }

  // ---------- РУЛЕТКА ----------

  final Map<String, List<Map<String, dynamic>>> _templates = {
    'nipple_clamps': [
      {'title': 'Зажимы для сосков', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '15'},
      {'title': 'Зажимы для сосков', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '30'},
      {'title': 'Зажимы для сосков', 'subtitle': 'Носить под одеждой {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '60', 'rare': true},
    ],
    'breast_forms': [
      {'title': 'Накладная грудь', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Накладная грудь', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '120'},
      {'title': 'Накладная грудь', 'subtitle': 'Носить под одеждой {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '240', 'rare': true},
    ],
    'collar': [
      {'title': 'Ошейник', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '60'},
      {'title': 'Ошейник', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '480'},
      {'title': 'Ошейник', 'subtitle': 'Носить под одеждой {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '240', 'rare': true},
    ],
    'blindfold': [
      {'title': 'Повязка на глаза', 'subtitle': 'Находиться {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '10'},
      {'title': 'Повязка на глаза', 'subtitle': 'Находиться {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '30'},
    ],
    'cuffs': [
      {'title': 'Манжеты', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '30'},
      {'title': 'Манжеты', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '60'},
    ],

    'heels': [
      {'title': 'Каблуки {height} см', 'subtitle': 'Ходить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'height': '5', 'min': '30'},
      {'title': 'Каблуки {height} см', 'subtitle': 'Ходить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'height': '10', 'min': '60'},
      {'title': 'Каблуки {height} см', 'subtitle': 'Ходить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 50, 'penalty': 50, 'intensity': 3, 'height': '14', 'min': '120'},
      {'title': 'Каблуки {height} см', 'subtitle': 'Ходить по дому {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'height': '7', 'min': '45'},
      {'title': 'Каблуки {height} см', 'subtitle': 'Не снимать {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 70, 'penalty': 70, 'intensity': 3, 'height': '16', 'min': '180', 'epic': true},
    ],
    'boots': [
      {'title': 'Ботинки/Сапоги', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '60'},
      {'title': 'Ботинки/Сапоги', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '240'},
      {'title': 'Ботинки/Сапоги', 'subtitle': 'Носить на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '120'},
    ],
    'sneakers': [
      {'title': 'Кроссовки', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '120'},
    ],
    'sandals': [
      {'title': 'Сандалии', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '60'},
    ],
    'home_shoes': [
      {'title': 'Домашняя обувь', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 5, 'penalty': 5, 'intensity': 1, 'min': '120'},
    ],

    'stockings': [
      {'title': 'Чулки {den} ден', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'den': '20', 'min': '60'},
      {'title': 'Чулки {den} ден', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'den': '40', 'min': '180'},
      {'title': 'Чулки {den} ден', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 3, 'den': '60', 'min': '480'},
      {'title': 'Чулки {den} ден', 'subtitle': 'Носить под брюками {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'den': '30', 'min': '240'},
    ],
    'tights': [
      {'title': 'Колготки {den} ден', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'den': '20', 'min': '60'},
      {'title': 'Колготки {den} ден', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'den': '40', 'min': '180'},
      {'title': 'Колготки {den} ден', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 3, 'den': '60', 'min': '480'},
      {'title': 'Колготки {den} ден', 'subtitle': 'Носить под брюками {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'den': '30', 'min': '240'},
    ],
    'skirt': [
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'style': 'короткая', 'min': '60'},
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'style': 'длинная', 'min': '120'},
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'style': 'миди', 'min': '180'},
    ],
    'pants': [
      {'title': 'Брюки/Штаны', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Брюки/Штаны', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '480'},
    ],
    'shorts': [
      {'title': 'Шорты', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'leggings': [
      {'title': 'Лосины/Леггинсы', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'lingerie': [
      {'title': 'Нижнее бельё', 'subtitle': 'Носить под одеждой', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1},
      {'title': 'Нижнее бельё', 'subtitle': 'Носить дома', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2},
      {'title': 'Нижнее бельё', 'subtitle': 'Комплект, носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1},
    ],
    'dress': [
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'style': 'повседневное', 'min': '60'},
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 2, 'style': 'вечернее', 'min': '120'},
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'style': 'домашнее', 'min': '120'},
    ],

    'blouse': [
      {'title': 'Блузка/Рубашка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'top': [
      {'title': 'Топ/Майка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'sweater': [
      {'title': 'Свитер/Кофта', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
    ],
    'bodysuit': [
      {'title': 'Боди', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '60'},
    ],

    'jacket': [
      {'title': 'Куртка/Пиджак', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '120'},
    ],
    'coat': [
      {'title': 'Пальто/Плащ', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '180'},
    ],
    'cardigan': [
      {'title': 'Кардиган/Ветровка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
    ],

    'glasses': [
      {'title': 'Очки', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'bag': [
      {'title': 'Сумка/Рюкзак', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'jewelry': [
      {'title': 'Украшения', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '180'},
    ],
    'hat': [
      {'title': 'Головной убор', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'scarf': [
      {'title': 'Шарф/Платок', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'gloves': [
      {'title': 'Перчатки', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'makeup': [
      {'title': 'Макияж', 'subtitle': 'Лёгкий', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1},
      {'title': 'Макияж', 'subtitle': 'Полный дневной', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2},
      {'title': 'Макияж', 'subtitle': 'Вечерний', 'zone': 'wearing', 'slot': 'outfit', 'reward': 45, 'penalty': 45, 'intensity': 3},
    ],

    // КОСТЮМЫ
    'costume_maid': [
      {'title': 'Костюм горничной', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Горничная на прогулке', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 50, 'penalty': 50, 'intensity': 3, 'min': '30', 'rare': true, 'minLevel': 3},
    ],
    'costume_catgirl': [
      {'title': 'Костюм кошкодевочки', 'subtitle': 'Носить {min} мин, двигаться плавно', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Костюм кошкодевочки', 'subtitle': 'Носить {min} мин, на вопросы отвечать «мяу»', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '45', 'rare': true},
      {'title': 'Кошкодевочка на прогулке', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 50, 'penalty': 50, 'intensity': 3, 'min': '30', 'minLevel': 3},
    ],
    'costume_nurse': [
      {'title': 'Костюм медсестры', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Медсестра на прогулке', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 50, 'penalty': 50, 'intensity': 3, 'min': '30', 'minLevel': 3, 'rare': true},
    ],
    'costume_student': [
      {'title': 'Костюм студентки', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Костюм студентки', 'subtitle': 'Переписать страницу конспекта красивым почерком, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '30', 'rare': true},
    ],
    'costume_bunny': [
      {'title': 'Костюм зайки', 'subtitle': 'Носить дома, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '45'},
      {'title': 'Зайка под плащом', 'subtitle': 'Выйти на прогулку, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 55, 'penalty': 55, 'intensity': 3, 'min': '30', 'minLevel': 3, 'rare': true},
    ],
    'costume_secretary': [
      {'title': 'Костюм секретарши', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '60'},
      {'title': 'Костюм секретарши', 'subtitle': 'Поработать за столом в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '45'},
    ],

    // ПРОГУЛКИ
    'walk_plug': [
      {'title': 'Прогулка с пробкой', 'subtitle': 'Выйти на улицу на {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 45, 'penalty': 45, 'intensity': 2, 'h': '1', 'minLevel': 2},
      {'title': 'Прогулка с пробкой', 'subtitle': 'Долгая прогулка, {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 70, 'penalty': 70, 'intensity': 3, 'h': '2', 'minLevel': 3, 'rare': true},
    ],
    'walk_heels': [
      {'title': 'Прогулка на каблуках', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '30', 'minLevel': 3},
    ],
    'walk_skirt': [
      {'title': 'Прогулка в юбке', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '30', 'minLevel': 3},
    ],
    'walk_costume': [
      {'title': 'Прогулка в костюме', 'subtitle': 'Выйти в образе, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 50, 'penalty': 50, 'intensity': 3, 'min': '30', 'minLevel': 3},
    ],
    'walk_lingerie': [
      {'title': 'Прогулка в белье под одеждой', 'subtitle': 'Секрет под курткой, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '30', 'minLevel': 3},
    ],
    'walk_collar': [
      {'title': 'Прогулка с ошейником', 'subtitle': 'Под одеждой, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '30', 'minLevel': 3},
    ],
    'walk_breast_forms': [
      {'title': 'Прогулка с накладной грудью', 'subtitle': 'Под одеждой, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '30', 'minLevel': 3},
    ],

    // УБОРКА (комбо-категория: предметы цепляются автоматически)
    'clean_home': [
      {'title': 'Уборка', 'subtitle': 'Прибраться в квартире, {min} мин', 'zone': 'practice', 'slot': 'habit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '30'},
      {'title': 'Уборка', 'subtitle': 'Генеральная: пыль, полы, зеркало, {min} мин', 'zone': 'practice', 'slot': 'habit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '60'},
    ],

    'plug': [
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 15, 'penalty': 15, 'intensity': 1, 'size': '2.5', 'h': '1'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'size': '3.5', 'h': '2'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 60, 'penalty': 60, 'intensity': 3, 'size': '4.5', 'h': '4'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить на прогулке {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 45, 'penalty': 45, 'intensity': 2, 'size': '3.5', 'h': '3', 'rare': true},
    ],
    'beads': [
      {'title': 'Бусы', 'subtitle': 'Секции по предмету', 'zone': 'anal', 'slot': 'worn', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '5'},
      {'title': 'Бусы: полное погружение', 'subtitle': 'Все секции', 'zone': 'anal', 'slot': 'worn', 'reward': 10, 'penalty': 10, 'intensity': 2, 'min': '10', 'full': true},
    ],
    'dildo_anal': [
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Медленно {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '5', 'bpm': 20, 'length': '13'},
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Средне {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '15', 'bpm': 40, 'length': '15'},
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Быстро {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 60, 'penalty': 60, 'intensity': 3, 'min': '20', 'bpm': 60, 'length': '17'},
    ],
    'dildo_oral': [
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Медленно {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '5', 'bpm': 20, 'length': '13'},
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Средне {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '10', 'bpm': 40, 'length': '15'},
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Быстро {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 45, 'penalty': 45, 'intensity': 3, 'min': '15', 'bpm': 60, 'length': '17'},
    ],
    'vibrator': [
      {'title': 'Вибратор', 'subtitle': 'Скорость 1, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '5'},
      {'title': 'Вибратор', 'subtitle': 'Скорость 2, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '10'},
      {'title': 'Вибратор', 'subtitle': 'Скорость 3, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 60, 'penalty': 60, 'intensity': 3, 'min': '15'},
    ],
    'chastity': [
      {'title': 'Пояс верности', 'subtitle': 'Носить 1 день', 'zone': 'wearing', 'slot': 'background', 'reward': 50, 'penalty': 50, 'intensity': 1, 'h': '24'},
      {'title': 'Пояс верности', 'subtitle': 'Носить 3 дня', 'zone': 'wearing', 'slot': 'background', 'reward': 150, 'penalty': 150, 'intensity': 2, 'h': '72'},
      {'title': 'Пояс верности', 'subtitle': 'Носить 7 дней', 'zone': 'wearing', 'slot': 'background', 'reward': 350, 'penalty': 350, 'intensity': 3, 'h': '168'},
    ],
    'restraint': [
      {'title': 'Мягкая фиксация', 'subtitle': '1 точка, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '5'},
      {'title': 'Мягкая фиксация', 'subtitle': '2 точки, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '10'},
      {'title': 'Мягкая фиксация', 'subtitle': '3 точки, {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 50, 'penalty': 50, 'intensity': 3, 'min': '20'},
    ],
  };

  static const workModeAllowed = {
    'min': <String>{},
    'base': <String>{'wearing', 'practice'},
    'full': <String>{'wearing', 'practice', 'anal', 'oral', 'active'},
  };

  static const Set<String> _costumeCats = {
    'costume_maid', 'costume_catgirl', 'costume_nurse',
    'costume_student', 'costume_bunny', 'costume_secretary',
  };

  TaskItem? generateTask({
    required List<TaskItem> activeTasks,
    required List<InventoryItem> inventory,
    required bool isWorkMode,
    required String workMode,
    required int maxConcurrent,
    required Map<String, bool> disabledCategories,
    bool forceRare = false,
    String level = 'standard',
  }) {
    final tier = _tierOf(level);

    final nonBackgroundActive = activeTasks
        .where((t) => t.status != 'done' && t.status != 'stopped'
        && t.slot != 'background' && t.kind != 'daily')
        .toList();
    if (nonBackgroundActive.length >= maxConcurrent) return null;

    final occupiedZones = <String>{};
    final occupiedSubtypes = <String>{};
    final activeItemIds = <int>{};

    for (final t in activeTasks) {
      if (t.status == 'done' || t.status == 'stopped') continue;

      if (t.zone == 'anal' || t.zone == 'oral') {
        occupiedZones.add(t.zone);
      }

      if (t.itemId != null) {
        activeItemIds.add(t.itemId!);
        final item = inventory.firstWhere(
                (i) => i.id == t.itemId,
            orElse: () => InventoryItem(name: '', category: '', zone: '')
        );
        if (item.subtype.isNotEmpty && item.subtype != 'other') {
          occupiedSubtypes.add(item.subtype);
        }
      }
    }

    final occupiedHasCostume = occupiedSubtypes.any((s) => s.startsWith('costume_'));

    final available = <_Candidate>[];

    for (final entry in _templates.entries) {
      final category = entry.key;
      if (disabledCategories[category] == true) continue;

      for (final tpl in entry.value) {
        final zone = tpl['zone'] as String;
        final slot = tpl['slot'] as String;

        final minLevel = tpl['minLevel'] as int? ?? 1;
        if (tier < minLevel) continue;

        if (isWorkMode) {
          if (workMode == 'min') {
            if (category != 'chastity') continue;
          } else {
            final allowed = workModeAllowed[workMode] ?? const <String>{};
            var ok = allowed.contains(zone);
            if (!ok && workMode == 'base' && zone == 'anal' && slot == 'worn') {
              ok = true;
            }
            if (!ok) continue;
          }
        }

        if ((zone == 'anal' || zone == 'oral') && occupiedZones.contains(zone)) continue;

        if (occupiedSubtypes.contains(category)) continue;

        if (category == 'dress' && (occupiedSubtypes.contains('skirt') || occupiedSubtypes.contains('pants') || occupiedSubtypes.contains('shorts'))) continue;
        if ((category == 'skirt' || category == 'pants' || category == 'shorts') && occupiedSubtypes.contains('dress')) continue;

        if (category == 'tights' && occupiedSubtypes.contains('stockings')) continue;
        if (category == 'stockings' && occupiedSubtypes.contains('tights')) continue;

        if (category == 'blouse' || category == 'top' || category == 'sweater' || category == 'bodysuit') {
          if (occupiedSubtypes.contains('dress')) continue;
        }
        if (category == 'dress') {
          if (occupiedSubtypes.contains('blouse') || occupiedSubtypes.contains('top') || occupiedSubtypes.contains('sweater') || occupiedSubtypes.contains('bodysuit')) continue;
        }

        if (['jacket', 'coat', 'cardigan'].contains(category)) {
          if (occupiedSubtypes.contains('jacket') || occupiedSubtypes.contains('coat') || occupiedSubtypes.contains('cardigan')) continue;
        }

        if (['heels', 'boots', 'sneakers', 'sandals', 'home_shoes'].contains(category)) {
          if (occupiedSubtypes.contains('heels') || occupiedSubtypes.contains('boots') || occupiedSubtypes.contains('sneakers') || occupiedSubtypes.contains('sandals') || occupiedSubtypes.contains('home_shoes')) continue;
        }

        if (_costumeCats.contains(category)) {
          if (occupiedHasCostume ||
              occupiedSubtypes.contains('dress') ||
              occupiedSubtypes.contains('skirt') ||
              occupiedSubtypes.contains('pants') ||
              occupiedSubtypes.contains('shorts') ||
              occupiedSubtypes.contains('blouse') ||
              occupiedSubtypes.contains('top') ||
              occupiedSubtypes.contains('sweater') ||
              occupiedSubtypes.contains('bodysuit')) continue;
        }
        if (occupiedHasCostume &&
            (category == 'dress' || category == 'skirt' || category == 'pants' ||
                category == 'shorts' || category == 'blouse' || category == 'top' ||
                category == 'sweater' || category == 'bodysuit')) continue;

        final needsItem = {
          'plug', 'beads', 'dildo_anal', 'dildo_oral', 'vibrator', 'chastity', 'restraint',
          'heels', 'boots', 'sneakers', 'sandals', 'home_shoes',
          'stockings', 'tights', 'skirt', 'pants', 'shorts', 'leggings', 'lingerie', 'dress',
          'blouse', 'top', 'sweater', 'bodysuit',
          'jacket', 'coat', 'cardigan',
          'glasses', 'bag', 'jewelry', 'hat', 'scarf', 'gloves', 'makeup',
          'nipple_clamps', 'breast_forms', 'collar', 'blindfold', 'cuffs',
          'costume_maid', 'costume_catgirl', 'costume_nurse', 'costume_student',
          'costume_bunny', 'costume_secretary',
          'walk_plug', 'walk_heels', 'walk_skirt', 'walk_costume', 'walk_lingerie',
          'walk_collar', 'walk_breast_forms',
        }.contains(category);

        InventoryItem? matchedItem;
        if (needsItem) {
          matchedItem = _findMatchingItem(inventory, category, activeItemIds);
          if (matchedItem == null) continue;
        }

        available.add(_Candidate(template: tpl, category: category, item: matchedItem));
      }
    }

    if (available.isEmpty) return null;

    var pool = available;
    if (forceRare) {
      final rareOnes = available
          .where((c) => c.template['rare'] == true || c.template['epic'] == true)
          .toList();
      if (rareOnes.isNotEmpty) pool = rareOnes;
    }

    // Веса: уборка втрое реже обычных, недавние категории — ещё втрое реже
    final weights = pool.map((c) {
      var w = c.category == 'clean_home' ? 0.35 : 1.0;
      if (_recentCategories.contains(c.category)) w *= 0.3;
      return w;
    }).toList();
    final totalWeight = weights.fold<double>(0, (a, b) => a + b);
    double roll = _random.nextDouble() * totalWeight;
    _Candidate selected = pool.last;
    for (int i = 0; i < pool.length; i++) {
      roll -= weights[i];
      if (roll <= 0) {
        selected = pool[i];
        break;
      }
    }
    _rememberCategory(selected.category);

    final tpl = selected.template;
    final item = selected.item;

    final vars = Map<String, dynamic>.from(tpl);
    final itemAttrs = item?.attrs ?? const <String, dynamic>{};
    if (itemAttrs['diameter_cm'] != null) {
      vars['size'] = itemAttrs['diameter_cm'];
    }
    if (itemAttrs['length_cm'] != null) {
      vars['length'] = itemAttrs['length_cm'];
    }
    if (itemAttrs['den'] != null &&
        (selected.category == 'stockings' || selected.category == 'tights')) {
      vars['den'] = itemAttrs['den'];
    }

    String title = vars['title'] as String;
    String subtitle = vars['subtitle'] as String;
    for (final key in vars.keys) {
      if (key != 'title' && key != 'subtitle' && key != 'zone' && key != 'slot' &&
          key != 'reward' && key != 'penalty' && key != 'intensity' && key != 'bpm' &&
          key != 'rare' && key != 'epic' && key != 'full' && key != 'minLevel') {
        title = title.replaceAll('{$key}', vars[key].toString());
        subtitle = subtitle.replaceAll('{$key}', vars[key].toString());
      }
    }

    int reward = tpl['reward'] as int;
    int penalty = tpl['penalty'] as int;
    if (tpl['epic'] == true) {
      reward = (reward * 2).round();
      penalty = (penalty * 2).round();
      subtitle = '$subtitle · Эпик ×2';
    } else if (tpl['rare'] == true) {
      reward = (reward * 1.5).round();
      penalty = (penalty * 1.5).round();
      subtitle = '$subtitle · Редкое ×1.5';
    }

    int? durationSec;
    if (tpl['min'] != null) {
      durationSec = int.parse(tpl['min'].toString()) * 60;
    } else if (tpl['h'] != null) {
      durationSec = int.parse(tpl['h'].toString()) * 3600;
    }

    int intensityVal = tpl['intensity'] as int;

    String? hint = _hintFor(selected.category, tier);

    // БУСЫ: секции из предмета
    if (selected.category == 'beads') {
      final maxSections = int.tryParse('${item?.attrs['sections'] ?? ''}') ?? 4;
      final isFull = tpl['full'] == true;
      final sections = isFull ? maxSections : 1 + _random.nextInt(maxSections);
      final holdMin = isFull ? 10 + maxSections * 2 : 4 + sections * 2;
      reward = 6 * sections + 4;
      title = isFull ? 'Бусы: все $maxSections сек.' : 'Бусы: $sections/$maxSections сек.';
      if (isFull) {
        reward = (reward * 1.5).round();
        subtitle = 'Полное погружение, держать $holdMin мин · Редкое ×1.5';
      } else {
        subtitle = 'Вставить $sections сек., держать $holdMin мин';
      }
      penalty = reward;
      intensityVal = sections <= 3 ? 1 : (sections <= 6 ? 2 : 3);
      durationSec = holdMin * 60;
    }

    // КОМБО УБОРКИ: цепляем свободные костюм / каблуки / пробку
    InventoryItem? resultItem = item;
    if (selected.category == 'clean_home') {
      InventoryItem? costume;
      for (final i in inventory) {
        if (i.subtype.startsWith('costume_') && !activeItemIds.contains(i.id)) {
          costume = i;
          break;
        }
      }
      InventoryItem? plug;
      if (!occupiedZones.contains('anal')) {
        for (final i in inventory) {
          if (i.subtype == 'plug' && !activeItemIds.contains(i.id)) {
            plug = i;
            break;
          }
        }
      }
      InventoryItem? heels;
      for (final i in inventory) {
        if (i.subtype == 'heels' && !activeItemIds.contains(i.id) && !occupiedSubtypes.contains('heels')) {
          heels = i;
          break;
        }
      }

      final parts = <String>[];

      if (costume != null && _random.nextDouble() < 0.8) {
        resultItem = costume;
        parts.add('в образе ${_costumeGenitive[costume.subtype] ?? 'в костюме'}');
        reward += 20; penalty += 20;
        hint = _hintFor(costume.subtype, tier);
      } else if (heels != null && _random.nextDouble() < 0.5) {
        resultItem = heels;
        parts.add('на каблуках');
        reward += 15; penalty += 15;
      }
      if (plug != null && _random.nextDouble() < 0.5) {
        resultItem ??= plug;
        parts.add('с пробкой');
        reward += 15; penalty += 15;
        hint ??= _hintFor('plug', tier);
      }

      if (parts.isNotEmpty) {
        title = 'Уборка ${parts.join(', ')}';
        intensityVal = parts.length >= 2 ? 3 : 2;
      }
    }

    String? finisherText;
    if (selected.category == 'chastity') {
      final hasVibrator = inventory.any((i) => i.subtype == 'vibrator');
      if (hasVibrator) {
        finisherText = 'По завершении — разрядка вибратором';
      }
    }

    return TaskItem(
      title: title, subtitle: subtitle, zone: tpl['zone'] as String,
      slot: tpl['slot'] as String, status: 'planned',
      reward: reward, penalty: penalty,
      intensity: intensityVal,
      itemId: resultItem?.id, durationSec: durationSec,
      bpm: tpl['bpm'] as int?, finisherText: finisherText,
      kind: 'normal',
      hint: hint,
      category: selected.category,
    );
  }

  InventoryItem? _findMatchingItem(List<InventoryItem> inventory, String category, Set<int> activeItemIds) {
    if (category == 'walk_costume') {
      for (final item in inventory) {
        if (item.subtype.startsWith('costume_') && !activeItemIds.contains(item.id)) {
          return item;
        }
      }
      return null;
    }

    final subtypeMap = {
      'plug': 'plug', 'beads': 'beads', 'dildo_anal': 'dildo', 'dildo_oral': 'dildo',
      'vibrator': 'vibrator', 'chastity': 'chastity', 'restraint': 'rope',
      'heels': 'heels', 'boots': 'boots', 'sneakers': 'sneakers', 'sandals': 'sandals', 'home_shoes': 'home_shoes',
      'stockings': 'stockings', 'tights': 'tights', 'skirt': 'skirt', 'pants': 'pants', 'shorts': 'shorts', 'leggings': 'leggings',
      'lingerie': 'lingerie', 'dress': 'dress',
      'blouse': 'blouse', 'top': 'top', 'sweater': 'sweater', 'bodysuit': 'bodysuit',
      'jacket': 'jacket', 'coat': 'coat', 'cardigan': 'cardigan',
      'glasses': 'glasses', 'bag': 'bag', 'jewelry': 'jewelry', 'hat': 'hat', 'scarf': 'scarf', 'gloves': 'gloves',
      'makeup': 'makeup',
      'nipple_clamps': 'nipple_clamps',
      'breast_forms': 'breast_forms',
      'collar': 'collar',
      'blindfold': 'blindfold',
      'cuffs': 'cuffs',
      'costume_maid': 'costume_maid', 'costume_catgirl': 'costume_catgirl',
      'costume_nurse': 'costume_nurse', 'costume_student': 'costume_student',
      'costume_bunny': 'costume_bunny', 'costume_secretary': 'costume_secretary',
      'walk_plug': 'plug', 'walk_heels': 'heels', 'walk_skirt': 'skirt',
      'walk_lingerie': 'lingerie', 'walk_collar': 'collar', 'walk_breast_forms': 'breast_forms',
    };
    final subtype = subtypeMap[category];
    if (subtype == null) return null;

    for (final item in inventory) {
      if (item.subtype == subtype && !activeItemIds.contains(item.id)) {
        return item;
      }
    }
    return null;
  }

  // ---------- ПОДСКАЗКИ ПО УРОВНЯМ ----------

  String? _hintFor(String category, int tier) {
    String pick(String t1, String t2, String t3) =>
        tier == 1 ? t1 : (tier == 2 ? t2 : t3);

    switch (category) {
      case 'plug':
        return pick(
          'Смазка на водной основе — обязательно. Вводи медленно, на выдохе. Боль — сигнал остановиться.',
          'Удобнее вводить лёжа на боку, колени подогнуты. После снятия — подмыться тёплой водой.',
          'Перед долгим ношением убедись, что сможешь снять в любом туалете. И возьми влажные салфетки.',
        );
      case 'beads':
        return pick(
          'Вводи по одной секции за раз, без спешки. Смазки много не бывает.',
          'Держи за основание и двигай медленно. Контроль — всегда за тобой.',
          'Полное погружение — только с тренированной базой. Разминка меньшим числом секций обязательна.',
        );
      case 'chastity':
        return pick(
          'Первый день — самый тяжёлый. Больше воды, меньше суеты, отвлеки себя делами.',
          'Гигиена в поясе — ключ к долгим марафонам. Промывай зону при каждой возможности.',
          'Пояс + вибратор в финале — классика. Реши заранее, когда разрядка, и держись плана.',
        );
      case 'heels':
        return pick(
          'Начни дома: держись за стены, шаг маленький, с пятки на носок.',
          'Шаг короче, колени мягче, бёдра ведут движение — походка женственнее.',
          'На улице смотри на горизонт, не на ноги. Уверенность — половина образа.',
        );
      case 'makeup':
        return pick(
          'Тушь и блеск для губ — уже образ. Ошиблась — ватная палочка с кремом.',
          'Тени в тон глаз, для дня — нейтральная помада. Вечером — стрелки.',
          'Вечерний макияж строится на одном акценте: либо глаза, либо губы — не оба сразу.',
        );
      case 'lingerie':
        return pick(
          'Комплект по размеру — половина комфорта. Лямки не должны врезаться.',
          'Бельё под одеждой — твой секрет. Он добавляет походке лёгкости весь день.',
          'Под облегающее платье — бесшовное. Под открытое — то, что красиво видно.',
        );
      case 'collar':
        return pick(
          'Между шеей и ошейником должен проходить палец. Проверь сразу.',
          'Ошейник под одеждой — твой скрытый ритуал. Никто не знает, кроме тебя.',
          'На прогулке застёгивай плотно, но проверяй натяжение каждый час.',
        );
      case 'stockings':
      case 'tights':
        return pick(
          'Снимай кольца перед надеванием — одна зацепка, и день испорчен.',
          'Чулки крепятся к поясу или силиконовой полоске — проверь до выхода.',
          'Под брюками достаточно «невидимых» — стрелки на чулках оставь для юбки.',
        );
      case 'dildo_anal':
        return pick(
          'Смазка, медленно, дыхание. Твой ритм — твой темп.',
          'Расслабление — главное. Напряжение — враг глубины.',
          'Ритмовод держит темп. Дыши в такт — и тело подстроится.',
        );
      case 'dildo_oral':
        return pick(
          'Глубина не важна, аккуратность — да. Дыши носом.',
          'Темп задаёт ритмовод. Губы сомкнуты, зубы спрятаны.',
          'Слюна — лучшая смазка. Не спеши: ниже темп — выше контроль.',
        );
      case 'vibrator':
        return pick(
          'Начни с первой скорости. Разрядка — по правилам задания.',
          'Волны нарастают — держи паузы на грани.',
          'Третья скорость — финальный аккорд. Не сдерживайся, если задание разрешает.',
        );
      case 'nipple_clamps':
        return pick(
          'Первый раз — 5–10 минут. Снятие самое острое: массируй после.',
          'Регулируй силу винтом. Онемение — сигнал снять.',
          'Под одеждой — секрет на весь день. Проверяй чувствительность каждый час.',
        );
      case 'breast_forms':
        return pick(
          'Формы в специальный бюстгальтер — так они сидят естественно.',
          'Вес форм меняет осанку — расправь плечи, и образ станет цельным.',
          'Весь день под одеждой — вечером проверь кожу и дай ей отдохнуть.',
        );
      case 'restraint':
        return 'Фиксация — всегда с быстрым выходом рядом. Проверь до старта.';
      case 'blindfold':
        return 'Повязка обостряет слух и осязание. Двигайся медленно.';
      case 'cuffs':
        return 'Манжеты — не до онемения. Проверяй пальцы каждые 15 минут.';
      case 'walk_plug':
        return pick(
          'Смажь пробку перед выходом. Маршрут — с туалетами, шаг обычный.',
          'Смажь пробку перед выходом. Маршрут — с туалетами, шаг — обычный, спешка выдаёт.',
          'Долгая прогулка — кайф от скрытности. Салфетки с собой, маршрут спланирован.',
        );
      case 'walk_heels':
        return 'Первый выход — вечер и тихий маршрут. Наушники с музыкой снимают напряжение.';
      case 'walk_skirt':
        return 'Юбка + колготки + уверенный шаг. Взгляд вперёд, не в асфальт.';
      case 'walk_costume':
        return 'Детали решают: фартук завязан ровно, чулки без стрелок, причёска на месте.';
      case 'walk_lingerie':
        return 'Бельё под одеждой — твой секрет. Он греет лучше любой куртки.';
      case 'walk_collar':
        return 'Ошейник под водолазкой или шарфом. Твой ритуал никому не виден.';
      case 'walk_breast_forms':
        return 'Формы в бюстгальтер с косточками держатся лучше. Проверь посадку перед выходом.';
      case 'clean_home':
        return 'Таймер на 25 минут и любимая музыка — уборка пройдёт незаметно.';
      case 'costume_maid':
        return 'Образ горничной — это детали: фартук, чулки, аккуратная причёска, плавные движения.';
      case 'costume_catgirl':
        return 'Кошкодевочка — это пластика: мягкие шаги, плавные руки. Попробуй «мяу» вместо «да».';
      case 'costume_nurse':
        return 'Медсестра — аккуратность: белый цвет требует чистоты, образ — спокойной уверенности.';
      case 'costume_student':
        return 'Студентку завершает тетрадь с красивым почерком. Попробуй переписать страницу.';
      case 'costume_bunny':
        return 'Зайка — самый смелый из костюмов. Дома — идеально, на улицу — с плащом сверху.';
      case 'costume_secretary':
        return 'Секретарша — осанка и собранность. Сядь за стол прямо, ноги вместе.';
      default:
        return null;
    }
  }
}

class _Candidate {
  final Map<String, dynamic> template;
  final String category;
  final InventoryItem? item;
  _Candidate({required this.template, required this.category, this.item});
}