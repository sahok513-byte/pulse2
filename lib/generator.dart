import 'dart:math';
import 'models.dart';
import 'combo_engine.dart';
import 'hypno_engine.dart';

/// Результат генерации: новая задача ИЛИ продление существующей.
class GenResult {
  final TaskItem? newTask;
  final int? extendTaskId;
  final int addSec;
  final int addReward;
  final String? message;
  final ComboActionResult? combo;

  const GenResult({
    this.newTask,
    this.extendTaskId,
    this.addSec = 0,
    this.addReward = 0,
    this.message,
    this.combo,
  });
}

class TaskGenerator {
  final Random _random = Random();

  final List<String> _recentCategories = [];
  static const int _recentLimit = 6;
  static const int _bpmMax = 120;

  static int _bpmForTier(int tier) {
    switch (tier) {
      case 1:
        return 30;
      case 2:
        return 60;
      case 3:
        return 90;
      default:
        return 60;
    }
  }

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

  // ---------- ГРУППЫ КОНФЛИКТОВ ----------

  static const Set<String> _bottomGroup = {
    'skirt', 'pants', 'jeans', 'shorts', 'leggings', 'capri',
    'dress', 'sarafan', 'jumpsuit', 'tutu',
  };
  static const Set<String> _topGroup = {
    'blouse', 'top', 'sweater', 'bodysuit',
    'turtleneck', 'oversized_shirt', 'tunic',
  };
  static const Set<String> _outerGroup = {
    'jacket', 'coat', 'cardigan', 'trench', 'puffer', 'fur_coat',
  };
  static const Set<String> _footwearGroup = {
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes',
    'ballerinas', 'booties', 'slippers',
  };
  static const Set<String> _braGroup = {
    'bra_bralette', 'bra_pushup', 'bra_balconette', 'bra_sport', 'lingerie_set',
  };
  static const Set<String> _pantiesGroup = {
    'panties_thong', 'panties_tanga', 'panties_brazilian', 'panties_shorts', 'lingerie_set',
  };
  static const Set<String> _hosieryGroup = {'stockings', 'tights', 'kneesocks'};
  static const Set<String> _sleepGroup = {'nightgown', 'pajamas'};
  static const Set<String> _fullOutfit = {'dress', 'sarafan', 'jumpsuit'};

  static const Set<String> _costumeCats = {
    'costume_maid', 'costume_catgirl', 'costume_nurse',
    'costume_student', 'costume_bunny', 'costume_secretary',
  };

  // Носимые на время: повторный ролл по занятому предмету ПРОДЛЕВАЕТ задание
  static const Set<String> _extendable = {
    'plug', 'beads', 'chastity', 'collar', 'breast_forms', 'nipple_clamps',
    'cuffs', 'blindfold', 'kegel_balls',
    'tail_plug', 'vibrating_plug', 'inflatable_plug', 'jewel_plug', 'gag',
  };

  bool _conflicts(String category, Set<String> occupied) {
    bool overlaps(Set<String> g) => occupied.any(g.contains);

    if (_bottomGroup.contains(category) && overlaps(_bottomGroup)) return true;
    if (_topGroup.contains(category) && overlaps(_topGroup)) return true;
    if (_outerGroup.contains(category) && overlaps(_outerGroup)) return true;
    if (_footwearGroup.contains(category) && overlaps(_footwearGroup)) return true;
    if (_braGroup.contains(category) && overlaps(_braGroup)) return true;
    if (_pantiesGroup.contains(category) && overlaps(_pantiesGroup)) return true;
    if (_hosieryGroup.contains(category) && overlaps(_hosieryGroup)) return true;
    if (_sleepGroup.contains(category) && overlaps(_sleepGroup)) return true;

    if (_fullOutfit.contains(category)) {
      if (overlaps(_topGroup) || overlaps(_bottomGroup)) return true;
    } else if (_topGroup.contains(category) || _bottomGroup.contains(category)) {
      if (overlaps(_fullOutfit)) return true;
    }

    if (_costumeCats.contains(category)) {
      if (overlaps(_costumeCats) || overlaps(_topGroup) ||
          overlaps(_bottomGroup) || overlaps(_fullOutfit)) return true;
    }
    if (overlaps(_costumeCats) &&
        (_topGroup.contains(category) || _bottomGroup.contains(category) ||
            _fullOutfit.contains(category))) return true;

    return false;
  }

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
    // Гипноз (спец-задача)
    'hypno': [
      {
        'title': 'Гипноз',
        'subtitle': 'Погружение',
        'zone': 'practice',
        'slot': 'habit',
        'reward': 0,
        'penalty': 0,
        'intensity': 2,
      },
    ],

    // BDSM-аксессуары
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

    // Обувь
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
    'ballerinas': [
      {'title': 'Балетки', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Балетки', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '480'},
    ],
    'booties': [
      {'title': 'Ботильоны', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
      {'title': 'Ботильоны', 'subtitle': 'Носить на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '60'},
    ],
    'slippers': [
      {'title': 'Шлёпанцы', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 5, 'penalty': 5, 'intensity': 1, 'min': '120'},
    ],

    // Одежда: низ
    'skirt': [
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'style': 'короткая', 'min': '60'},
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'style': 'длинная', 'min': '120'},
      {'title': 'Юбка ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'style': 'миди', 'min': '180'},
    ],
    'pants': [
      {'title': 'Брюки/Штаны', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Брюки/Штаны', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '480'},
    ],
    'jeans': [
      {'title': 'Джинсы', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Джинсы', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '480'},
      {'title': 'Джинсы', 'subtitle': 'Носить дома весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '480'},
    ],
    'shorts': [
      {'title': 'Шорты', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '60'},
    ],
    'leggings': [
      {'title': 'Лосины/Леггинсы', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'capri': [
      {'title': 'Капри', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'dress': [
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'style': 'повседневное', 'min': '60'},
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 2, 'style': 'вечернее', 'min': '120'},
      {'title': 'Платье ({style})', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'style': 'домашнее', 'min': '120'},
    ],
    'sarafan': [
      {'title': 'Сарафан', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
      {'title': 'Сарафан', 'subtitle': 'Носить на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '60'},
    ],
    'jumpsuit': [
      {'title': 'Комбинезон', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'min': '120'},
      {'title': 'Комбинезон', 'subtitle': 'Носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '480'},
    ],
    'tutu': [
      {'title': 'Пачка', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '60'},
      {'title': 'Пачка', 'subtitle': 'Носить с чулками {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '60', 'rare': true},
    ],

    // Одежда: верх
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
    'turtleneck': [
      {'title': 'Водолазка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
      {'title': 'Водолазка', 'subtitle': 'Носить с ошейником под ней {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '240', 'rare': true},
    ],
    'oversized_shirt': [
      {'title': 'Рубашка оверсайз', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
      {'title': 'Рубашка оверсайз', 'subtitle': 'Как платье дома, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '120', 'rare': true},
    ],
    'tunic': [
      {'title': 'Туника', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],

    // Верхняя одежда
    'jacket': [
      {'title': 'Куртка/Пиджак', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '120'},
    ],
    'coat': [
      {'title': 'Пальто/Плащ', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '180'},
    ],
    'cardigan': [
      {'title': 'Кардиган/Ветровка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '120'},
    ],
    'trench': [
      {'title': 'Тренч', 'subtitle': 'Носить на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '60'},
    ],
    'puffer': [
      {'title': 'Пуховик', 'subtitle': 'Носить на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '60'},
    ],
    'fur_coat': [
      {'title': 'Шуба/Дублёнка', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '60'},
    ],

    // Нижнее бельё
    'panties_thong': [
      {'title': 'Стринги', 'subtitle': 'Носить под одеждой', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '480'},
      {'title': 'Стринги', 'subtitle': 'Носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '480'},
    ],
    'panties_tanga': [
      {'title': 'Танга', 'subtitle': 'Носить под одеждой', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '480'},
      {'title': 'Танга', 'subtitle': 'Носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '480'},
    ],
    'panties_brazilian': [
      {'title': 'Бразилиана', 'subtitle': 'Носить под одеждой', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '480'},
      {'title': 'Бразилиана', 'subtitle': 'Носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '480'},
    ],
    'panties_shorts': [
      {'title': 'Шортики', 'subtitle': 'Носить под одеждой', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '480'},
      {'title': 'Шортики', 'subtitle': 'Носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '480'},
    ],
    'bra_bralette': [
      {'title': 'Бралетт', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Бралетт', 'subtitle': 'Носить под одеждой на смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '480', 'rare': true},
    ],
    'bra_pushup': [
      {'title': 'Пуш-ап', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Пуш-ап', 'subtitle': 'Носить под одеждой весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '480'},
    ],
    'bra_balconette': [
      {'title': 'Балконет', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'bra_sport': [
      {'title': 'Спортивный бюстгальтер', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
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
    'kneesocks': [
      {'title': 'Гольфы', 'subtitle': 'Носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '120'},
      {'title': 'Гольфы', 'subtitle': 'Школьный образ, носить {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '240', 'rare': true},
    ],
    'garter_belt': [
      {'title': 'Гартер-пояс', 'subtitle': 'Носить с чулками {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '120'},
      {'title': 'Гартер-пояс', 'subtitle': 'Полный комплект, носить смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 40, 'penalty': 40, 'intensity': 3, 'min': '480', 'rare': true},
    ],
    'lingerie_set': [
      {'title': 'Комплект белья', 'subtitle': 'Носить весь день', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '480'},
      {'title': 'Комплект белья', 'subtitle': 'Под одеждой на смену', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '480', 'rare': true},
    ],

    // Дом и сон
    'nightgown': [
      {'title': 'Ночная сорочка', 'subtitle': 'Вечер дома, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
      {'title': 'Ночная сорочка', 'subtitle': 'Спать в ней', 'zone': 'wearing', 'slot': 'outfit', 'reward': 25, 'penalty': 25, 'intensity': 1, 'h': '8'},
    ],
    'pajamas': [
      {'title': 'Пижама', 'subtitle': 'Вечерний образ, {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '120'},
    ],
    'robe': [
      {'title': 'Халат', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '120'},
    ],
    'swimsuit': [
      {'title': 'Купальник', 'subtitle': 'Носить дома {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '60'},
      {'title': 'Купальник', 'subtitle': 'Под одеждой на прогулке {min} мин', 'zone': 'wearing', 'slot': 'outfit', 'reward': 35, 'penalty': 35, 'intensity': 3, 'min': '30', 'minLevel': 3, 'rare': true},
    ],

    // Аксессуары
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

    // Костюмы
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

    // Прогулки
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

    // Уборка (комбо: сама цепляет свободные костюм/каблуки/пробку)
    'clean_home': [
      {'title': 'Уборка', 'subtitle': 'Прибраться в квартире, {min} мин', 'zone': 'practice', 'slot': 'habit', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '30'},
      {'title': 'Уборка', 'subtitle': 'Генеральная: пыль, полы, зеркало, {min} мин', 'zone': 'practice', 'slot': 'habit', 'reward': 35, 'penalty': 35, 'intensity': 2, 'min': '60'},
    ],

    // Игрушки: пробки и анал
    'plug': [
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 15, 'penalty': 15, 'intensity': 1, 'size': '2.5', 'h': '1'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'size': '3.5', 'h': '2'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 60, 'penalty': 60, 'intensity': 3, 'size': '4.5', 'h': '4'},
      {'title': 'Пробка {size} см', 'subtitle': 'Носить на прогулке {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 45, 'penalty': 45, 'intensity': 2, 'size': '3.5', 'h': '3', 'rare': true},
    ],
    'tail_plug': [
      {'title': 'Пробка с хвостом ({tail})', 'subtitle': 'Носить дома {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '60', 'tail': 'лисий'},
      {'title': 'Пробка с хвостом ({tail})', 'subtitle': 'Носить под юбкой {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 45, 'penalty': 45, 'intensity': 3, 'min': '120', 'rare': true},
      {'title': 'Хвост на прогулке', 'subtitle': 'Под юбкой, {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 55, 'penalty': 55, 'intensity': 3, 'min': '30', 'minLevel': 3, 'rare': true},
    ],
    'vibrating_plug': [
      {'title': 'Вибропробка', 'subtitle': 'Режим 1, носить {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '30', 'bpm': 20},
      {'title': 'Вибропробка', 'subtitle': 'Режим 2, носить {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 40, 'penalty': 40, 'intensity': 3, 'min': '45', 'bpm': 40},
      {'title': 'Вибропробка', 'subtitle': 'Режим 3, носить {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 60, 'penalty': 60, 'intensity': 3, 'min': '30', 'bpm': 60, 'rare': true},
    ],
    'inflatable_plug': [
      {'title': 'Инфляционная пробка', 'subtitle': 'Накачать до {pumps}, носить {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 30, 'penalty': 30, 'intensity': 2, 'pumps': '2', 'min': '30'},
      {'title': 'Инфляционная пробка', 'subtitle': 'Накачать до {pumps}, носить {min} мин', 'zone': 'anal', 'slot': 'worn', 'reward': 50, 'penalty': 50, 'intensity': 3, 'pumps': '3', 'min': '45', 'rare': true},
    ],
    'jewel_plug': [
      {'title': 'Ювелирная пробка', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 2, 'h': '2'},
      {'title': 'Ювелирная пробка', 'subtitle': 'Носить смену', 'zone': 'anal', 'slot': 'worn', 'reward': 45, 'penalty': 45, 'intensity': 3, 'h': '8', 'rare': true},
    ],
    'beads': [
      {'title': 'Бусы', 'subtitle': 'Секции по предмету', 'zone': 'anal', 'slot': 'worn', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '5'},
      {'title': 'Бусы: полное погружение', 'subtitle': 'Все секции', 'zone': 'anal', 'slot': 'worn', 'reward': 10, 'penalty': 10, 'intensity': 2, 'min': '10', 'full': true},
    ],
    'kegel_balls': [
      {'title': 'Шарики Кегеля', 'subtitle': 'Носить {h} ч', 'zone': 'anal', 'slot': 'worn', 'reward': 20, 'penalty': 20, 'intensity': 1, 'h': '2'},
      {'title': 'Шарики Кегеля', 'subtitle': 'Носить весь день', 'zone': 'anal', 'slot': 'worn', 'reward': 40, 'penalty': 40, 'intensity': 2, 'h': '8', 'rare': true},
    ],
    'anal_douche': [
      {'title': 'Подготовка', 'subtitle': 'Анальный душ, ритуал {min} мин', 'zone': 'practice', 'slot': 'habit', 'reward': 10, 'penalty': 10, 'intensity': 1, 'min': '15'},
    ],
    'dildo_anal': [
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Медленно {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 20, 'penalty': 20, 'intensity': 1, 'min': '5', 'bpm': 20, 'length': '13'},
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Средне {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 40, 'penalty': 40, 'intensity': 2, 'min': '15', 'bpm': 40, 'length': '15'},
      {'title': 'Дилдо {length} см (анал)', 'subtitle': 'Быстро {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 60, 'penalty': 60, 'intensity': 3, 'min': '20', 'bpm': 60, 'length': '17'},
    ],
    'prostate_massager': [
      {'title': 'Стимулятор простаты', 'subtitle': 'Медленная сессия {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '10', 'bpm': 20},
      {'title': 'Стимулятор простаты', 'subtitle': 'Сессия {min} мин', 'zone': 'anal', 'slot': 'active', 'reward': 45, 'penalty': 45, 'intensity': 3, 'min': '15', 'bpm': 40},
    ],

    // Игрушки: орал
    'dildo_oral': [
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Медленно {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 15, 'penalty': 15, 'intensity': 1, 'min': '5', 'bpm': 20, 'length': '13'},
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Средне {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '10', 'bpm': 40, 'length': '15'},
      {'title': 'Дилдо {length} см (орал)', 'subtitle': 'Быстро {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 45, 'penalty': 45, 'intensity': 3, 'min': '15', 'bpm': 60, 'length': '17'},
    ],
    'gag': [
      {'title': 'Кляп', 'subtitle': 'Носить {min} мин', 'zone': 'oral', 'slot': 'worn', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '15'},
      {'title': 'Кляп', 'subtitle': 'Носить {min} мин, молчание', 'zone': 'oral', 'slot': 'worn', 'reward': 35, 'penalty': 35, 'intensity': 3, 'min': '30'},
      {'title': 'Кляп', 'subtitle': 'Носить во время уборки, {min} мин', 'zone': 'oral', 'slot': 'worn', 'reward': 40, 'penalty': 40, 'intensity': 3, 'min': '30', 'rare': true},
    ],
    'masturbator': [
      {'title': 'Мастурбатор', 'subtitle': 'Оральный тренинг, {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '10', 'bpm': 20},
      {'title': 'Мастурбатор', 'subtitle': 'Тренинг, {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 35, 'penalty': 35, 'intensity': 3, 'min': '15', 'bpm': 40},
    ],
    'strapon': [
      {'title': 'Страпон', 'subtitle': 'Носить под одеждой {min} мин', 'zone': 'wearing', 'slot': 'worn', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '60'},
      {'title': 'Страпон', 'subtitle': 'Тренировка орала, {min} мин', 'zone': 'oral', 'slot': 'active', 'reward': 35, 'penalty': 35, 'intensity': 3, 'min': '10', 'bpm': 30},
    ],

    // Игрушки: вибро и фиксация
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
    'spreader_bar': [
      {'title': 'Спредер-бар', 'subtitle': 'Ходить по дому {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 30, 'penalty': 30, 'intensity': 2, 'min': '15'},
      {'title': 'Спредер-бар', 'subtitle': 'Лежать в фиксации {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 45, 'penalty': 45, 'intensity': 3, 'min': '20'},
    ],
    'paddle': [
      {'title': 'Лопатка', 'subtitle': 'Сессия {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 25, 'penalty': 25, 'intensity': 2, 'min': '10'},
      {'title': 'Лопатка', 'subtitle': '{swats} шлепков перед сном', 'zone': 'active', 'slot': 'active', 'reward': 35, 'penalty': 35, 'intensity': 3, 'swats': '20', 'min': '10', 'rare': true},
    ],
    'pump': [
      {'title': 'Помпа', 'subtitle': 'Сессия {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 20, 'penalty': 20, 'intensity': 2, 'min': '10'},
      {'title': 'Помпа', 'subtitle': 'Длинная сессия {min} мин', 'zone': 'active', 'slot': 'active', 'reward': 35, 'penalty': 35, 'intensity': 3, 'min': '20', 'rare': true},
    ],
  };

  static const workModeAllowed = {
    'min': <String>{},
    'base': <String>{'wearing', 'practice'},
    'full': <String>{'wearing', 'practice', 'anal', 'oral', 'active'},
  };

  /// Какие подтипы инвентаря подходят категории.
  List<String> _subtypesOf(String category) {
    if (category == 'walk_costume') return _costumeCats.toList();
    if (category == 'walk_lingerie') return _pantiesGroup.toList();
    const m = {
      'plug': 'plug', 'beads': 'beads', 'dildo_anal': 'dildo', 'dildo_oral': 'dildo',
      'vibrator': 'vibrator', 'chastity': 'chastity', 'restraint': 'rope',
      'tail_plug': 'tail_plug', 'vibrating_plug': 'vibrating_plug',
      'inflatable_plug': 'inflatable_plug', 'jewel_plug': 'jewel_plug',
      'kegel_balls': 'kegel_balls', 'anal_douche': 'anal_douche',
      'prostate_massager': 'prostate_massager', 'gag': 'gag',
      'masturbator': 'masturbator', 'strapon': 'strapon',
      'paddle': 'paddle', 'spreader_bar': 'spreader_bar', 'pump': 'pump',
      'heels': 'heels', 'boots': 'boots', 'sneakers': 'sneakers',
      'sandals': 'sandals', 'home_shoes': 'home_shoes',
      'ballerinas': 'ballerinas', 'booties': 'booties', 'slippers': 'slippers',
      'stockings': 'stockings', 'tights': 'tights', 'kneesocks': 'kneesocks',
      'skirt': 'skirt', 'pants': 'pants', 'jeans': 'jeans', 'shorts': 'shorts',
      'leggings': 'leggings', 'capri': 'capri', 'dress': 'dress',
      'sarafan': 'sarafan', 'jumpsuit': 'jumpsuit', 'tutu': 'tutu',
      'blouse': 'blouse', 'top': 'top', 'sweater': 'sweater', 'bodysuit': 'bodysuit',
      'turtleneck': 'turtleneck', 'oversized_shirt': 'oversized_shirt', 'tunic': 'tunic',
      'jacket': 'jacket', 'coat': 'coat', 'cardigan': 'cardigan',
      'trench': 'trench', 'puffer': 'puffer', 'fur_coat': 'fur_coat',
      'panties_thong': 'panties_thong', 'panties_tanga': 'panties_tanga',
      'panties_brazilian': 'panties_brazilian', 'panties_shorts': 'panties_shorts',
      'bra_bralette': 'bra_bralette', 'bra_pushup': 'bra_pushup',
      'bra_balconette': 'bra_balconette', 'bra_sport': 'bra_sport',
      'garter_belt': 'garter_belt', 'lingerie_set': 'lingerie_set',
      'nightgown': 'nightgown', 'pajamas': 'pajamas', 'robe': 'robe', 'swimsuit': 'swimsuit',
      'glasses': 'glasses', 'bag': 'bag', 'jewelry': 'jewelry', 'hat': 'hat',
      'scarf': 'scarf', 'gloves': 'gloves', 'makeup': 'makeup',
      'nipple_clamps': 'nipple_clamps', 'breast_forms': 'breast_forms',
      'collar': 'collar', 'blindfold': 'blindfold', 'cuffs': 'cuffs',
      'costume_maid': 'costume_maid', 'costume_catgirl': 'costume_catgirl',
      'costume_nurse': 'costume_nurse', 'costume_student': 'costume_student',
      'costume_bunny': 'costume_bunny', 'costume_secretary': 'costume_secretary',
      'walk_plug': 'plug', 'walk_heels': 'heels', 'walk_skirt': 'skirt',
      'walk_collar': 'collar', 'walk_breast_forms': 'breast_forms',
    };
    final s = m[category];
    return s == null ? const [] : [s];
  }

  GenResult? generateTask({
    required List<TaskItem> activeTasks,
    required List<InventoryItem> inventory,
    required bool isWorkMode,
    required String workMode,
    required int maxConcurrent,
    required Map<String, bool> disabledCategories,
    bool forceRare = false,
    String level = 'standard',
    int hypnoDurationMin = HypnoEngine.defaultDurationMin,
  }) {
    final tier = _tierOf(level);

    // Слоты занимают только задания рулетки (не фон, не ежедневки)
    final nonBackgroundActive = activeTasks
        .where((t) => t.status != 'done' && t.status != 'stopped'
        && t.slot != 'background' && t.kind != 'daily')
        .toList();
    final bool slotsFull = nonBackgroundActive.length >= maxConcurrent;

    final occupiedZones = <String>{};
    final occupiedSubtypes = <String>{};
    final activeItemIds = <int>{};

    for (final t in activeTasks) {
      if (t.status == 'done' || t.status == 'stopped') continue;

      // Фоновое задание (пояс верности и т.п.): запоминаем itemId,
      // но НЕ занимаем зону и подтип — игрушки должны выпадать
      if (t.slot == 'background') {
        if (t.itemId != null) activeItemIds.add(t.itemId!);
        continue;
      }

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

    final available = <_Candidate>[];

    for (final entry in _templates.entries) {
      final category = entry.key;

      // Маппинг под ключи из настроек
      String disabledKey = category;
      if (category.startsWith('dildo')) disabledKey = 'dildo';
      if (category == 'clean_home') disabledKey = 'cleaning';
      if (category == 'skincare') disabledKey = 'care';

      if (disabledCategories[category] == true ||
          disabledCategories[disabledKey] == true) {
        continue;
      }

      // Уборка — не чаще одного раза в день и не дублируется, пока активна/выполнена сегодня
      if (category == 'clean_home') {
        final now = DateTime.now();
        final hasCleaning = activeTasks.any((t) {
          if (t.category != 'clean_home' && t.title.toLowerCase().contains('уборк')) {
            return false;
          }
          final isCleaningTask = t.category == 'clean_home' ||
              t.title.toLowerCase().contains('уборк');
          if (!isCleaningTask) return false;

          if (t.status == 'active' ||
              t.status == 'planned' ||
              t.status == 'paused') {
            return true;
          }
          if (t.status == 'done') {
            final ts = t.createdAt ?? t.startedAt;
            if (ts != null) {
              final d = DateTime.fromMillisecondsSinceEpoch(ts);
              if (d.year == now.year &&
                  d.month == now.month &&
                  d.day == now.day) {
                return true;
              }
            }
          }
          return false;
        });
        if (hasCleaning) continue;
      }

      // Гипноз не должен дублироваться, пока активен/запланирован
      if (category == 'hypno') {
        final hasHypno = activeTasks.any((t) =>
            t.isHypno &&
            (t.status == 'active' ||
                t.status == 'planned' ||
                t.status == 'paused'));
        if (hasHypno) continue;
      }

      // Всё, кроме уборки и гипноза, требует предмет из гардероба
      final needsItem = category != 'clean_home' && category != 'hypno';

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
              ok = true; // пробка/бусы на работе в базовом режиме
            }
            if (!ok) continue;
          }
        }

        if ((zone == 'anal' || zone == 'oral') && occupiedZones.contains(zone)) continue;

        if (_conflicts(category, occupiedSubtypes)) continue;

        InventoryItem? matchedItem;
        TaskItem? extendTarget;

        if (needsItem) {
          final subtypes = _subtypesOf(category);
          if (subtypes.isEmpty) continue;

          // 1. Ищем свободный предмет
          for (final item in inventory) {
            if (subtypes.contains(item.subtype) && !activeItemIds.contains(item.id)) {
              matchedItem = item;
              break;
            }
          }

          // 2. Свободного нет, но предмет есть и занят активной задачей:
          //    продлеваемое носимое → кандидат на ПРОДЛЕНИЕ
          if (matchedItem == null) {
            final anyExists = inventory.any((i) => subtypes.contains(i.subtype));
            final hasDuration = tpl['min'] != null || tpl['h'] != null;
            if (anyExists && hasDuration && _extendable.contains(category)) {
              for (final t in activeTasks) {
                if (t.status == 'done' || t.status == 'stopped') continue;
                if (t.itemId == null) continue;
                final it = inventory.firstWhere(
                      (i) => i.id == t.itemId,
                  orElse: () => InventoryItem(name: '', category: '', zone: ''),
                );
                if (subtypes.contains(it.subtype)) {
                  extendTarget = t;
                  break;
                }
              }
              if (extendTarget == null) continue;
            } else {
              continue;
            }
          }
        }

        if (slotsFull && extendTarget == null) continue;
        available.add(_Candidate(
          template: tpl, category: category,
          item: matchedItem, extendTarget: extendTarget,
        ));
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

    // ---- ПРОДЛЕНИЕ: слот не тратится, время и награда растут ----
    if (selected.extendTarget != null) {
      int addSec = 0;
      if (tpl['min'] != null) {
        addSec = int.parse(tpl['min'].toString()) * 60;
      } else if (tpl['h'] != null) {
        addSec = int.parse(tpl['h'].toString()) * 3600;
      }
      if (addSec <= 0) return null;
      final addReward = ((tpl['reward'] as int) * 0.5).round();
      final timeStr = addSec >= 3600
          ? '${addSec ~/ 3600} ч'
          : '${addSec ~/ 60} мин';
      return GenResult(
        extendTaskId: selected.extendTarget!.id,
        addSec: addSec,
        addReward: addReward,
        message: '${tpl['title']} — продление: +$timeStr, +$addReward ⭐',
      );
    }

    // ---- ГИПНОЗ: спец-задача ----
    if (selected.category == 'hypno') {
      final hSec = HypnoEngine.clampDurationSec(hypnoDurationMin);
      final autoIds = HypnoEngine.pickAutoMembers(activeTasks);
      final members = HypnoEngine.resolveMembers(activeTasks, autoIds);
      final belt = HypnoEngine.findBelt(activeTasks);
      final rew = HypnoEngine.calculateReward(members, hSec);
      final pen = HypnoEngine.calculatePenalty(members, hSec);
      final idsStr = autoIds.isEmpty ? null : autoIds.join(',');
      final count = members.length;
      final subtitleStr = count == 0
          ? 'Погружение · ${HypnoEngine.formatDuration(hSec)}'
          : 'В гипнозе: $count · ${HypnoEngine.formatDuration(hSec)}';
      return GenResult(
        newTask: TaskItem(
          title: 'Гипноз',
          subtitle: belt != null && count == 0
              ? 'С поясом · ${HypnoEngine.formatDuration(hSec)}'
              : subtitleStr,
          zone: 'practice',
          slot: 'habit',
          status: 'planned',
          reward: rew,
          penalty: pen,
          intensity: 2,
          durationSec: hSec,
          bpm: null,
          finisherText: null,
          kind: 'hypno',
          hint: _hintFor('hypno', tier),
          category: 'hypno',
          hypnoMembers: idsStr,
          hypnoDurationSec: hSec,
        ),
      );
    }

    // ---- Новая задача ----
    final vars = Map<String, dynamic>.from(tpl);
    final itemAttrs = item?.attrs ?? const <String, dynamic>{};
    if (itemAttrs['diameter_cm'] != null) vars['size'] = itemAttrs['diameter_cm'];
    if (itemAttrs['length_cm'] != null) vars['length'] = itemAttrs['length_cm'];
    if (itemAttrs['den'] != null &&
        (selected.category == 'stockings' || selected.category == 'tights')) {
      vars['den'] = itemAttrs['den'];
    }
    if (itemAttrs['tail'] != null && selected.category == 'tail_plug') {
      vars['tail'] = itemAttrs['tail'];
    }
    if (itemAttrs['pumps'] != null && selected.category == 'inflatable_plug') {
      vars['pumps'] = itemAttrs['pumps'];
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

    // БУСЫ: количество секций берём из предмета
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

    // КОМБО УБОРКИ: цепляем свободный костюм / каблуки / пробку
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
        if (i.subtype == 'heels' && !activeItemIds.contains(i.id) &&
            !occupiedSubtypes.contains('heels')) {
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

    int? bpm = tpl['bpm'] as int?;
    if (bpm == null) {
      bpm = tier == 3 ? _bpmMax : _bpmForTier(tier);
    }

    final newTask = TaskItem(
      title: title, subtitle: subtitle, zone: tpl['zone'] as String,
      slot: tpl['slot'] as String, status: 'planned',
      reward: reward, penalty: penalty,
      intensity: intensityVal,
      itemId: resultItem?.id, durationSec: durationSec,
      bpm: bpm, finisherText: finisherText,
      kind: 'normal',
      hint: hint,
      category: selected.category,
    );

    final combo = ComboEngine.resolve(
      candidateCategory: selected.category,
      candidateDurationSec: durationSec ?? 0,
      candidateReward: reward,
      candidatePenalty: penalty,
      candidateBpm: bpm,
      activeTasks: activeTasks,
    );

    if (combo != null) {
      return GenResult(
        newTask: newTask,
        combo: combo,
        message: combo.message,
      );
    }

    return GenResult(newTask: newTask);
  }

  // ---------- ПОДСКАЗКИ ПО УРОВНЯМ ----------

  String? _hintFor(String category, int tier) {
    String pick(String t1, String t2, String t3) =>
        tier == 1 ? t1 : (tier == 2 ? t2 : t3);

    switch (category) {
      case 'hypno':
        return pick(
          'Растворись в ритме, дыши ровно и слушай внушение. Не сопротивляйся — просто следуй.',
          'Позволь мыслям уйти, оставь только ритм и слова. Тело расслаблено, разум открыт.',
          'Полное погружение: внешний мир исчез. Есть только ритм, слова и твоя готовность слушать.',
        );
      case 'plug':
        return pick(
          'Смазка на водной основе — обязательно. Вводи медленно, на выдохе. Боль — сигнал остановиться.',
          'Удобнее вводить лёжа на боку, колени подогнуты. После снятия — подмыться тёплой водой.',
          'Перед долгим ношением убедись, что сможешь снять в любом туалете. И возьми влажные салфетки.',
        );
      case 'tail_plug':
        return pick(
          'Хвост — та же пробка: смазка, медленно, на выдохе. Хвост пока только дома.',
          'Хвост под юбкой незаметен — проверь посадку перед выходом из комнаты.',
          'Хвост на прогулке — твой секрет. Юбка длиннее, шаг обычный.',
        );
      case 'vibrating_plug':
        return pick(
          'Начни с первого режима. Смазка — обязательно.',
          'Режим переключается в любой момент. Держи паузы на грани.',
          'Третий режим — для смелых. Ритмовод держит темп, дыши в такт.',
        );
      case 'inflatable_plug':
        return pick(
          'Накачивай по одной груше за раз. Дискомфорт — стоп, страви воздух.',
          'Груша рядом всегда: сдуть можно за секунду. Так безопаснее.',
          'Полная накачка — только с тренированной базой. Страви немного на грани.',
        );
      case 'jewel_plug':
        return pick(
          'Металл скользкий только со смазкой, а ощущается плотнее силикона. Начни с часа.',
          'Металл холодный — согрей в руках перед вводом.',
          'Розочка на смену — твой скрытый ритуал. Никто не знает, кроме тебя.',
        );
      case 'beads':
        return pick(
          'Вводи по одной секции за раз, без спешки. Смазки много не бывает.',
          'Держи за основание и двигай медленно. Контроль — всегда за тобой.',
          'Полное погружение — только с тренированной базой. Разминка меньшим числом секций обязательна.',
        );
      case 'kegel_balls':
        return pick(
          'Начни с часа. Шарики внутри — мышцы сами держат их.',
          'Тренировка в движении: ходьба усиливает эффект.',
          'Весь день с шариками — к вечеру мышцы узнают новое.',
        );
      case 'anal_douche':
        return 'Тёплая вода, не горячая. Ритуал перед анальными заданиями — 15 минут.';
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
      case 'ballerinas':
        return 'Балетки — тренировка перед каблуками: та же посадка, но плоская подошва.';
      case 'booties':
        return 'Ботильоны устойчивее каблуков: каблук толстый, голенище держит ногу.';
      case 'makeup':
        return pick(
          'Тушь и блеск для губ — уже образ. Ошиблась — ватная палочка с кремом.',
          'Тени в тон глаз, для дня — нейтральная помада. Вечером — стрелки.',
          'Вечерний макияж строится на одном акценте: либо глаза, либо губы — не оба сразу.',
        );
      case 'panties_thong':
      case 'panties_tanga':
      case 'panties_brazilian':
      case 'panties_shorts':
        return pick(
          'Размер важнее модели: впивается — возьми больше. Ткань — дышащая.',
          'Бельё под одеждой — твой секрет. Он добавляет походке лёгкости весь день.',
          'Весь день в белье — к вечеру оно станет частью тебя.',
        );
      case 'bra_bralette':
      case 'bra_pushup':
      case 'bra_balconette':
      case 'bra_sport':
        return pick(
          'Паралон мягче косточек для старта. Застёжка спереди — проще.',
          'Лямки не должны врезаться: отрегулируй сразу.',
          'Пуш-ап весь день — снимай дома и давай коже отдохнуть.',
        );
      case 'lingerie_set':
        return 'Комплект — маленький ритуал: надеваешь целиком, и день уже другой.';
      case 'garter_belt':
        return pick(
          'Пояс надевается первым, чулки крепятся последними. Зажимы — вперёд.',
          'Проверь зажимы перед выходом: расстегнутый — стрелка на чулке.',
          'Полный комплект на смену — твой самый красивый секрет.',
        );
      case 'stockings':
      case 'tights':
        return pick(
          'Снимай кольца перед надеванием — одна зацепка, и день испорчен.',
          'Чулки крепятся к поясу или силиконовой полоске — проверь до выхода.',
          'Под брюками достаточно «невидимых» — стрелки на чулках оставь для юбки.',
        );
      case 'kneesocks':
        return 'Гольфы + юбка = школьный образ. Резинка не должна врезаться.';
      case 'nightgown':
      case 'pajamas':
        return 'Ночной образ начинается с вечера: переоделась — и режим сна включился.';
      case 'robe':
        return 'Халат — домашний дресс-код: завязан пояс, волосы собраны.';
      case 'swimsuit':
        return pick(
          'Дома — как топ. Проверь посадку заранее.',
          'Под одеждой купальник почти не чувствуется — в этом и кайф.',
          'Купальник под одеждой на прогулке — смелый секрет. Куртка сверху.',
        );
      case 'dildo_anal':
        return pick(
          'Смазка, медленно, дыхание. Твой ритм — твой темп.',
          'Расслабление — главное. Напряжение — враг глубины.',
          'Ритмовод держит темп. Дыши в такт — и тело подстроится.',
        );
      case 'prostate_massager':
        return pick(
          'Изогнутая форма сама найдёт точку. Медленно и со смазкой.',
          'Сессия — без спешки: эффект нарастает волнами.',
          'Дыши глубже и не торопись — так сессия работает в полную силу.',
        );
      case 'dildo_oral':
        return pick(
          'Глубина не важна, аккуратность — да. Дыши носом.',
          'Темп задаёт ритмовод. Губы сомкнуты, зубы спрятаны.',
          'Слюна — лучшая смазка. Не спеши: ниже темп — выше контроль.',
        );
      case 'gag':
        return pick(
          'Первый раз — 5–10 минут. Дыши носом, это главное.',
          'Слюни — норма. Полотенце рядом.',
          'Кляп во время уборки — двойное погружение в роль.',
        );
      case 'masturbator':
        return pick(
          'Смазка внутрь — обязательно. Темп медленный.',
          'Ритмовод задаёт темп — держи губы сомкнутыми.',
          'Тренинг с ритмоводом — как тренажёр: темп выше, контроль крепче.',
        );
      case 'strapon':
        return pick(
          'Под одеждой — твой секрет. Трусики-шлейка держат плотно.',
          'Ношение меняет походку — бёдра шире, шаг увереннее.',
          'Тренировка орала на страпоне — вершина тренинга. Ритмовод в помощь.',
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
      case 'spreader_bar':
        return 'Спредер меняет центр тяжести: шаги маленькие, у опоры — держись.';
      case 'paddle':
        return pick(
          'Начни с лёгких касаний. Разогрев — обязательно.',
          'Сессия — по нарастающей: от лёгких к ощутимым.',
          'Шлепки перед сном — ритуал завершения дня. Считай вслух.',
        );
      case 'pump':
        return pick(
          'Вакуум нарастает медленно. Дискомфорт — страви сразу.',
          'Сессия короткая: пара минут под вакуумом, пауза, повтор.',
          'Длинная сессия — только если кожа спокойно переносит. Паузы обязательны.',
        );
      case 'collar':
        return pick(
          'Между шеей и ошейником должен проходить палец. Проверь сразу.',
          'Ошейник под одеждой — твой скрытый ритуал. Никто не знает, кроме тебя.',
          'На прогулке застёгивай плотно, но проверяй натяжение каждый час.',
        );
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
      case 'jeans':
        return 'Джинсы женского кроя сидят иначе: выше талия, уже штанины. Проверь посадку сидя.';
      case 'turtleneck':
        return 'Водолазка подчёркивает силуэт — осанка решает всё.';
      case 'sarafan':
        return 'Сарафан — летний образ: бретельки отрегулируй заранее.';
      case 'jumpsuit':
        return 'Комбинезон — цельный образ, но в туалет ходить дольше. Планируй.';
      case 'tutu':
        return 'Пачка добавляет объём — юбка живёт своей жизнью при каждом шаге.';
      default:
        return null;
    }
  }
}

class _Candidate {
  final Map<String, dynamic> template;
  final String category;
  final InventoryItem? item;
  final TaskItem? extendTarget; // если предмет занят — продлеваем это задание

  _Candidate({
    required this.template,
    required this.category,
    this.item,
    this.extendTarget,
  });
}