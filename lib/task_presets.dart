class TaskCategoryGroup {
  final String key;
  final String title;
  final List<String> keys;

  const TaskCategoryGroup({
    required this.key,
    required this.title,
    required this.keys,
  });
}

const Map<String, String> taskCategoryTitles = {
  'water': 'Вода',
  'posture': 'Осанка',
  'voice': 'Голос',
  'skincare': 'Уход за кожей',
  'clean_home': 'Уборка',
  'hypno': 'Гипноз',
  'nightgown': 'Ночная сорочка',
  'pajamas': 'Пижама',
  'robe': 'Халат',
  'skirt': 'Юбка',
  'pants': 'Брюки',
  'jeans': 'Джинсы',
  'shorts': 'Шорты',
  'leggings': 'Лосины',
  'capri': 'Капри',
  'dress': 'Платье',
  'sarafan': 'Сарафан',
  'jumpsuit': 'Комбинезон',
  'tutu': 'Пачка',
  'blouse': 'Блузка/Рубашка',
  'top': 'Топ/Майка',
  'sweater': 'Свитер/Кофта',
  'bodysuit': 'Боди',
  'turtleneck': 'Водолазка',
  'oversized_shirt': 'Рубашка оверсайз',
  'tunic': 'Туника',
  'jacket': 'Куртка/Пиджак',
  'coat': 'Пальто/Плащ',
  'cardigan': 'Кардиган/Ветровка',
  'trench': 'Тренч',
  'puffer': 'Пуховик',
  'fur_coat': 'Шуба/Дублёнка',
  'swimsuit': 'Купальник',
  'glasses': 'Очки',
  'bag': 'Сумка/Рюкзак',
  'jewelry': 'Украшения',
  'hat': 'Головной убор',
  'scarf': 'Шарф/Платок',
  'gloves': 'Перчатки',
  'makeup': 'Макияж',
  'panties_thong': 'Стринги',
  'panties_tanga': 'Танга',
  'panties_brazilian': 'Бразилиана',
  'panties_shorts': 'Шортики',
  'bra_bralette': 'Бралетт',
  'bra_pushup': 'Пуш-ап',
  'bra_balconette': 'Балконет',
  'bra_sport': 'Спортивный бюстгальтер',
  'stockings': 'Чулки',
  'tights': 'Колготки',
  'kneesocks': 'Гольфы',
  'garter_belt': 'Гартер-пояс',
  'lingerie_set': 'Комплект белья',
  'heels': 'Каблуки',
  'boots': 'Ботинки/Сапоги',
  'sneakers': 'Кроссовки',
  'sandals': 'Сандалии',
  'ballerinas': 'Балетки',
  'booties': 'Ботильоны',
  'home_shoes': 'Домашняя обувь',
  'slippers': 'Шлёпанцы',
  'costume_maid': 'Костюм горничной',
  'costume_catgirl': 'Костюм кошкодевочки',
  'costume_nurse': 'Костюм медсестры',
  'costume_student': 'Костюм студентки',
  'costume_bunny': 'Костюм зайки',
  'costume_secretary': 'Костюм секретарши',
  'chastity': 'Пояс верности',
  'collar': 'Ошейник',
  'blindfold': 'Повязка на глаза',
  'cuffs': 'Наручники',
  'nipple_clamps': 'Зажимы',
  'breast_forms': 'Накладная грудь',
  'restraint': 'Фиксация',
  'spreader_bar': 'Спредер-бар',
  'paddle': 'Лопатка',
  'pump': 'Помпа',
  'plug': 'Пробки',
  'tail_plug': 'Пробка с хвостом',
  'vibrating_plug': 'Вибропробка',
  'inflatable_plug': 'Инфляционная пробка',
  'jewel_plug': 'Ювелирная пробка',
  'beads': 'Бусы',
  'kegel_balls': 'Шарики Кегеля',
  'anal_douche': 'Подготовка (душ)',
  'dildo_anal': 'Дилдо (анал)',
  'dildo_oral': 'Дилдо (орал)',
  'prostate_massager': 'Стимулятор простаты',
  'gag': 'Кляп',
  'masturbator': 'Мастурбатор',
  'strapon': 'Страпон',
  'vibrator': 'Вибратор',
  'walk_plug': 'Прогулка с пробкой',
  'walk_heels': 'Прогулка на каблуках',
  'walk_skirt': 'Прогулка в юбке',
  'walk_costume': 'Прогулка в костюме',
  'walk_lingerie': 'Прогулка в белье',
  'walk_collar': 'Прогулка с ошейником',
  'walk_breast_forms': 'Прогулка с формами',
};

const List<TaskCategoryGroup> taskCategoryGroups = [
  TaskCategoryGroup(
    key: 'health',
    title: 'Здоровье и привычки',
    keys: ['water', 'posture', 'voice', 'skincare'],
  ),
  TaskCategoryGroup(
    key: 'home',
    title: 'Дом и уборка',
    keys: ['clean_home'],
  ),
  TaskCategoryGroup(
    key: 'hypno',
    title: 'Гипноз и внушение',
    keys: ['hypno'],
  ),
  TaskCategoryGroup(
    key: 'sleep',
    title: 'Сон и режим',
    keys: ['nightgown', 'pajamas', 'robe'],
  ),
  TaskCategoryGroup(
    key: 'clothes',
    title: 'Одежда и внешний вид',
    keys: [
      'skirt',
      'pants',
      'jeans',
      'shorts',
      'leggings',
      'capri',
      'dress',
      'sarafan',
      'jumpsuit',
      'tutu',
      'blouse',
      'top',
      'sweater',
      'bodysuit',
      'turtleneck',
      'oversized_shirt',
      'tunic',
      'jacket',
      'coat',
      'cardigan',
      'trench',
      'puffer',
      'fur_coat',
      'swimsuit',
      'glasses',
      'bag',
      'jewelry',
      'hat',
      'scarf',
      'gloves',
      'makeup',
    ],
  ),
  TaskCategoryGroup(
    key: 'lingerie',
    title: 'Бельё и чулки',
    keys: [
      'panties_thong',
      'panties_tanga',
      'panties_brazilian',
      'panties_shorts',
      'bra_bralette',
      'bra_pushup',
      'bra_balconette',
      'bra_sport',
      'stockings',
      'tights',
      'kneesocks',
      'garter_belt',
      'lingerie_set',
    ],
  ),
  TaskCategoryGroup(
    key: 'shoes',
    title: 'Обувь',
    keys: [
      'heels',
      'boots',
      'sneakers',
      'sandals',
      'ballerinas',
      'booties',
      'home_shoes',
      'slippers',
    ],
  ),
  TaskCategoryGroup(
    key: 'costumes',
    title: 'Костюмы',
    keys: [
      'costume_maid',
      'costume_catgirl',
      'costume_nurse',
      'costume_student',
      'costume_bunny',
      'costume_secretary',
    ],
  ),
  TaskCategoryGroup(
    key: 'devices',
    title: 'Пояс верности и устройства',
    keys: [
      'chastity',
      'collar',
      'blindfold',
      'cuffs',
      'nipple_clamps',
      'breast_forms',
    ],
  ),
  TaskCategoryGroup(
    key: 'punishment',
    title: 'Наказания',
    keys: ['restraint', 'spreader_bar', 'paddle', 'pump'],
  ),
  TaskCategoryGroup(
    key: 'toys',
    title: '18+ игрушки',
    keys: [
      'plug',
      'tail_plug',
      'vibrating_plug',
      'inflatable_plug',
      'jewel_plug',
      'beads',
      'kegel_balls',
      'anal_douche',
      'dildo_anal',
      'dildo_oral',
      'prostate_massager',
      'gag',
      'masturbator',
      'strapon',
      'vibrator',
    ],
  ),
  TaskCategoryGroup(
    key: 'walks',
    title: 'Прогулки',
    keys: [
      'walk_plug',
      'walk_heels',
      'walk_skirt',
      'walk_costume',
      'walk_lingerie',
      'walk_collar',
      'walk_breast_forms',
    ],
  ),
];

final List<String> taskAllCategories =
    taskCategoryGroups.expand((g) => g.keys).toList(growable: false);

const Map<String, int> taskPresetSlots = {
  'novice': 3,
  'standard': 5,
  'brave': 7,
  'max': 10,
};

const Map<String, String> taskPresetSubtitles = {
  'novice': 'Базовые привычки, одежда, обувь, сон',
  'standard': 'Бельё, костюмы, пояс, пробки',
  'brave': 'Всё, кроме активных игрушек',
  'max': 'Всё, включая актив',
};

const Set<String> _activeToyKeys = {
  'dildo_anal',
  'dildo_oral',
  'prostate_massager',
  'masturbator',
  'strapon',
  'vibrator',
  'restraint',
  'spreader_bar',
  'paddle',
  'pump',
};

const Set<String> _lightToyKeys = {
  'plug',
  'tail_plug',
  'jewel_plug',
  'beads',
  'kegel_balls',
  'anal_douche',
};

Set<String> _groupKeys(String key) {
  return taskCategoryGroups.firstWhere((g) => g.key == key).keys.toSet();
}

Map<String, Set<String>> _buildPresetEnabled() {
  final all = taskAllCategories.toSet();
  final novice = <String>{
    ..._groupKeys('health'),
    ..._groupKeys('home'),
    ..._groupKeys('sleep'),
    ..._groupKeys('clothes'),
    ..._groupKeys('shoes'),
  };
  final standard = <String>{
    ...novice,
    ..._groupKeys('lingerie'),
    ..._groupKeys('costumes'),
    ..._groupKeys('devices'),
    ..._lightToyKeys,
  };
  final brave = <String>{...all}..removeAll(_activeToyKeys);
  return {
    'novice': novice,
    'standard': standard,
    'brave': brave,
    'max': all,
  };
}

final Map<String, Set<String>> taskPresetEnabled = _buildPresetEnabled();

Set<String> disabledForPreset(String preset) {
  final enabled = taskPresetEnabled[preset] ?? taskPresetEnabled['max']!;
  return taskAllCategories.where((k) => !enabled.contains(k)).toSet();
}

String effectivePreset(String saved, Set<String> disabled) {
  if (!taskPresetSlots.containsKey(saved)) return 'custom';
  final expected = disabledForPreset(saved);
  if (expected.length == disabled.length && expected.containsAll(disabled)) {
    return saved;
  }
  return 'custom';
}

Set<String> normalizeDisabledTaskTypes(Iterable<String> raw) {
  final result = raw.toSet();
  if (result.remove('cleaning')) result.add('clean_home');
  if (result.remove('care')) result.add('skincare');
  if (result.remove('dildo')) {
    result.add('dildo_anal');
    result.add('dildo_oral');
  }
  return result;
}
