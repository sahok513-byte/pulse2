import 'icons/pulse_icons.dart';
import 'models.dart';
import 'toys_catalog.dart';

class WardrobeCatalogItem {
  final String id;
  final String nameKey;
  final String categoryKey;
  final String icon;
  final String subtype;
  final List<String> taskCategories;
  final List<String> fetishes;
  final bool is18Plus;
  final String zone;
  final String slot;

  const WardrobeCatalogItem({
    required this.id,
    required this.nameKey,
    required this.categoryKey,
    required this.icon,
    required this.subtype,
    required this.taskCategories,
    required this.fetishes,
    this.is18Plus = false,
    this.zone = 'wearing',
    this.slot = 'outfit',
  });
}

class WardrobeCatalog {
  static const List<String> shelfCategories = [
    'clothing_bottom',
    'clothing_top',
    'clothing_outer',
    'lingerie',
    'body',
    'footwear',
    'costume',
    'home_sleep',
    'accessory',
    'bdsm',
  ];

  static const List<WardrobeCatalogItem> items = [
    WardrobeCatalogItem(
      id: 'dress_classic',
      nameKey: 'Платье',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'dress',
      taskCategories: ['dress', 'walk_skirt'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'dress_sheath',
      nameKey: 'Платье-футляр',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'dress',
      taskCategories: ['dress'],
      fetishes: ['Феминизация', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'dress_evening',
      nameKey: 'Вечернее платье',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'dress',
      taskCategories: ['dress', 'walk_skirt'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'dress_back',
      nameKey: 'Платье с открытой спиной',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'dress',
      taskCategories: ['dress', 'walk_skirt'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'sarafan',
      nameKey: 'Сарафан',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'sarafan',
      taskCategories: ['sarafan'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'skirt_classic',
      nameKey: 'Юбка',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'skirt',
      taskCategories: ['skirt', 'walk_skirt'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'skirt_pencil',
      nameKey: 'Юбка-карандаш',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'skirt',
      taskCategories: ['skirt', 'walk_skirt'],
      fetishes: ['Феминизация', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'skirt_pleated',
      nameKey: 'Юбка-плиссе',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'skirt',
      taskCategories: ['skirt'],
      fetishes: ['Феминизация', 'Костюмы'],
    ),
    WardrobeCatalogItem(
      id: 'skirt_mini',
      nameKey: 'Мини-юбка',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'skirt',
      taskCategories: ['skirt', 'walk_skirt'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'tutu',
      nameKey: 'Пачка',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'tutu',
      taskCategories: ['tutu'],
      fetishes: ['Костюмы', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'shorts',
      nameKey: 'Шорты',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'shorts',
      taskCategories: ['shorts'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'pants',
      nameKey: 'Брюки',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'pants',
      taskCategories: ['pants'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'jeans',
      nameKey: 'Джинсы',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'jeans',
      taskCategories: ['jeans'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'leggings',
      nameKey: 'Лосины',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'leggings',
      taskCategories: ['leggings'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'capri',
      nameKey: 'Капри',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.skirt,
      subtype: 'capri',
      taskCategories: ['capri'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'jumpsuit',
      nameKey: 'Комбинезон',
      categoryKey: 'clothing_bottom',
      icon: PulseIcons.dress,
      subtype: 'jumpsuit',
      taskCategories: ['jumpsuit'],
      fetishes: ['Феминизация', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'blouse',
      nameKey: 'Блузка',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'blouse',
      taskCategories: ['blouse'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'blouse_bow',
      nameKey: 'Блузка с бантом',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'blouse',
      taskCategories: ['blouse'],
      fetishes: ['Феминизация', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'top',
      nameKey: 'Топ',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'top',
      taskCategories: ['top'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'sweater',
      nameKey: 'Свитер',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'sweater',
      taskCategories: ['sweater'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'turtleneck',
      nameKey: 'Водолазка',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'turtleneck',
      taskCategories: ['turtleneck'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'oversized_shirt',
      nameKey: 'Рубашка оверсайз',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'oversized_shirt',
      taskCategories: ['oversized_shirt'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'tunic',
      nameKey: 'Туника',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'tunic',
      taskCategories: ['tunic'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'jacket',
      nameKey: 'Куртка',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'jacket',
      taskCategories: ['jacket'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'coat',
      nameKey: 'Пальто',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'coat',
      taskCategories: ['coat'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'cardigan',
      nameKey: 'Кардиган',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'cardigan',
      taskCategories: ['cardigan'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'trench',
      nameKey: 'Тренч',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'trench',
      taskCategories: ['trench'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'puffer',
      nameKey: 'Пуховик',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'puffer',
      taskCategories: ['puffer'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'fur_coat',
      nameKey: 'Шуба/Дублёнка',
      categoryKey: 'clothing_outer',
      icon: PulseIcons.dress,
      subtype: 'fur_coat',
      taskCategories: ['fur_coat'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'vest',
      nameKey: 'Жилет',
      categoryKey: 'clothing_top',
      icon: PulseIcons.dress,
      subtype: 'top',
      taskCategories: ['top'],
      fetishes: ['Феминизация', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'lingerie_set',
      nameKey: 'Комплект белья',
      categoryKey: 'lingerie',
      icon: PulseIcons.lingerie,
      subtype: 'lingerie_set',
      taskCategories: ['lingerie_set', 'walk_lingerie'],
      fetishes: ['Бельё и чулки', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'bra_bralette',
      nameKey: 'Бралетт',
      categoryKey: 'lingerie',
      icon: PulseIcons.bra,
      subtype: 'bra_bralette',
      taskCategories: ['bra_bralette'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'bra_pushup',
      nameKey: 'Пуш-ап',
      categoryKey: 'lingerie',
      icon: PulseIcons.bra,
      subtype: 'bra_pushup',
      taskCategories: ['bra_pushup'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'bra_balconette',
      nameKey: 'Балконет',
      categoryKey: 'lingerie',
      icon: PulseIcons.bra,
      subtype: 'bra_balconette',
      taskCategories: ['bra_balconette'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'bra_sport',
      nameKey: 'Спортивный бюстгальтер',
      categoryKey: 'lingerie',
      icon: PulseIcons.bra,
      subtype: 'bra_sport',
      taskCategories: ['bra_sport'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'panties_thong',
      nameKey: 'Стринги',
      categoryKey: 'lingerie',
      icon: PulseIcons.panties,
      subtype: 'panties_thong',
      taskCategories: ['panties_thong'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'panties_tanga',
      nameKey: 'Танга',
      categoryKey: 'lingerie',
      icon: PulseIcons.panties,
      subtype: 'panties_tanga',
      taskCategories: ['panties_tanga'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'panties_brazilian',
      nameKey: 'Бразилиана',
      categoryKey: 'lingerie',
      icon: PulseIcons.panties,
      subtype: 'panties_brazilian',
      taskCategories: ['panties_brazilian'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'panties_shorts',
      nameKey: 'Шортики',
      categoryKey: 'lingerie',
      icon: PulseIcons.panties,
      subtype: 'panties_shorts',
      taskCategories: ['panties_shorts'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'stockings',
      nameKey: 'Чулки',
      categoryKey: 'lingerie',
      icon: PulseIcons.stockings,
      subtype: 'stockings',
      taskCategories: ['stockings', 'walk_skirt'],
      fetishes: ['Бельё и чулки', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'tights',
      nameKey: 'Колготки',
      categoryKey: 'lingerie',
      icon: PulseIcons.stockings,
      subtype: 'tights',
      taskCategories: ['tights'],
      fetishes: ['Бельё и чулки', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'kneesocks',
      nameKey: 'Гольфы',
      categoryKey: 'lingerie',
      icon: PulseIcons.stockings,
      subtype: 'kneesocks',
      taskCategories: ['kneesocks'],
      fetishes: ['Бельё и чулки', 'Ролевые игры'],
    ),
    WardrobeCatalogItem(
      id: 'garter_belt',
      nameKey: 'Гартер-пояс',
      categoryKey: 'lingerie',
      icon: PulseIcons.stockings,
      subtype: 'garter_belt',
      taskCategories: ['garter_belt'],
      fetishes: ['Бельё и чулки'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'garters',
      nameKey: 'Подвязки',
      categoryKey: 'lingerie',
      icon: PulseIcons.stockings,
      subtype: 'garter_belt',
      taskCategories: ['garter_belt'],
      fetishes: ['Бельё и чулки'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'bodysuit',
      nameKey: 'Боди',
      categoryKey: 'body',
      icon: PulseIcons.corset,
      subtype: 'bodysuit',
      taskCategories: ['bodysuit'],
      fetishes: ['Феминизация', 'Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'corset',
      nameKey: 'Корсет',
      categoryKey: 'body',
      icon: PulseIcons.corset,
      subtype: 'bodysuit',
      taskCategories: ['bodysuit'],
      fetishes: ['Феминизация', 'Корсеты'],
    ),
    WardrobeCatalogItem(
      id: 'bustier',
      nameKey: 'Корсет-бюстье',
      categoryKey: 'body',
      icon: PulseIcons.corset,
      subtype: 'bra_balconette',
      taskCategories: ['bra_balconette'],
      fetishes: ['Феминизация', 'Корсеты'],
    ),
    WardrobeCatalogItem(
      id: 'chemise',
      nameKey: 'Боди-комбинация',
      categoryKey: 'body',
      icon: PulseIcons.corset,
      subtype: 'lingerie_set',
      taskCategories: ['lingerie_set'],
      fetishes: ['Бельё и чулки', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'heels',
      nameKey: 'Каблуки',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'heels',
      taskCategories: ['heels', 'walk_heels'],
      fetishes: ['Обувь', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'stilettos',
      nameKey: 'Туфли на шпильке',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'heels',
      taskCategories: ['heels', 'walk_heels'],
      fetishes: ['Обувь', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'sandals_heel',
      nameKey: 'Босоножки',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'sandals',
      taskCategories: ['sandals'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'boots',
      nameKey: 'Сапоги',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'boots',
      taskCategories: ['boots'],
      fetishes: ['Обувь', 'Фетиш'],
    ),
    WardrobeCatalogItem(
      id: 'booties',
      nameKey: 'Ботильоны',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'booties',
      taskCategories: ['booties'],
      fetishes: ['Обувь', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'sneakers',
      nameKey: 'Кроссовки',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'sneakers',
      taskCategories: ['sneakers'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'sandals',
      nameKey: 'Сандалии',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'sandals',
      taskCategories: ['sandals'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'ballerinas',
      nameKey: 'Балетки',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'ballerinas',
      taskCategories: ['ballerinas'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'home_shoes',
      nameKey: 'Домашняя обувь',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'home_shoes',
      taskCategories: ['home_shoes'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'slippers',
      nameKey: 'Шлёпанцы',
      categoryKey: 'footwear',
      icon: PulseIcons.heels,
      subtype: 'slippers',
      taskCategories: ['slippers'],
      fetishes: ['Обувь'],
    ),
    WardrobeCatalogItem(
      id: 'costume_maid',
      nameKey: 'Костюм горничной',
      categoryKey: 'costume',
      icon: PulseIcons.maidCostume,
      subtype: 'costume_maid',
      taskCategories: ['costume_maid', 'walk_costume'],
      fetishes: ['Костюмы', 'Ролевые игры'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'costume_bunny',
      nameKey: 'Костюм зайки',
      categoryKey: 'costume',
      icon: PulseIcons.bunny,
      subtype: 'costume_bunny',
      taskCategories: ['costume_bunny', 'walk_costume'],
      fetishes: ['Костюмы', 'Пэтплей'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'costume_catgirl',
      nameKey: 'Костюм кошкодевочки',
      categoryKey: 'costume',
      icon: PulseIcons.cat,
      subtype: 'costume_catgirl',
      taskCategories: ['costume_catgirl', 'walk_costume'],
      fetishes: ['Костюмы', 'Пэтплей'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'costume_nurse',
      nameKey: 'Костюм медсестры',
      categoryKey: 'costume',
      icon: PulseIcons.dress,
      subtype: 'costume_nurse',
      taskCategories: ['costume_nurse', 'walk_costume'],
      fetishes: ['Костюмы', 'Ролевые игры'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'costume_student',
      nameKey: 'Костюм студентки',
      categoryKey: 'costume',
      icon: PulseIcons.dress,
      subtype: 'costume_student',
      taskCategories: ['costume_student', 'walk_costume'],
      fetishes: ['Костюмы', 'Ролевые игры'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'costume_secretary',
      nameKey: 'Костюм секретарши',
      categoryKey: 'costume',
      icon: PulseIcons.dress,
      subtype: 'costume_secretary',
      taskCategories: ['costume_secretary', 'walk_costume'],
      fetishes: ['Костюмы', 'Ролевые игры'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'nightgown',
      nameKey: 'Ночная сорочка',
      categoryKey: 'home_sleep',
      icon: PulseIcons.lingerie,
      subtype: 'nightgown',
      taskCategories: ['nightgown'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'pajamas',
      nameKey: 'Пижама',
      categoryKey: 'home_sleep',
      icon: PulseIcons.lingerie,
      subtype: 'pajamas',
      taskCategories: ['pajamas'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'robe',
      nameKey: 'Халат',
      categoryKey: 'home_sleep',
      icon: PulseIcons.lingerie,
      subtype: 'robe',
      taskCategories: ['robe'],
      fetishes: ['Бельё и чулки'],
    ),
    WardrobeCatalogItem(
      id: 'swimsuit',
      nameKey: 'Купальник',
      categoryKey: 'home_sleep',
      icon: PulseIcons.lingerie,
      subtype: 'swimsuit',
      taskCategories: ['swimsuit'],
      fetishes: ['Феминизация', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'glasses',
      nameKey: 'Очки',
      categoryKey: 'accessory',
      icon: PulseIcons.mirror,
      subtype: 'glasses',
      taskCategories: ['glasses'],
      fetishes: ['Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'bag',
      nameKey: 'Сумка/Рюкзак',
      categoryKey: 'accessory',
      icon: PulseIcons.mirror,
      subtype: 'bag',
      taskCategories: ['bag'],
      fetishes: ['Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'jewelry',
      nameKey: 'Украшения',
      categoryKey: 'accessory',
      icon: PulseIcons.necklace,
      subtype: 'jewelry',
      taskCategories: ['jewelry'],
      fetishes: ['Украшения'],
    ),
    WardrobeCatalogItem(
      id: 'necklace',
      nameKey: 'Ожерелье',
      categoryKey: 'accessory',
      icon: PulseIcons.necklace,
      subtype: 'jewelry',
      taskCategories: ['jewelry'],
      fetishes: ['Украшения', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'choker',
      nameKey: 'Чокер',
      categoryKey: 'accessory',
      icon: PulseIcons.necklace,
      subtype: 'jewelry',
      taskCategories: ['jewelry'],
      fetishes: ['Украшения', 'Фетиш'],
    ),
    WardrobeCatalogItem(
      id: 'hat',
      nameKey: 'Головной убор',
      categoryKey: 'accessory',
      icon: PulseIcons.mirror,
      subtype: 'hat',
      taskCategories: ['hat'],
      fetishes: ['Украшения', 'Прогулки'],
    ),
    WardrobeCatalogItem(
      id: 'scarf',
      nameKey: 'Шарф/Платок',
      categoryKey: 'accessory',
      icon: PulseIcons.mirror,
      subtype: 'scarf',
      taskCategories: ['scarf'],
      fetishes: ['Украшения'],
    ),
    WardrobeCatalogItem(
      id: 'gloves',
      nameKey: 'Перчатки',
      categoryKey: 'accessory',
      icon: PulseIcons.mirror,
      subtype: 'gloves',
      taskCategories: ['gloves'],
      fetishes: ['Феминизация', 'Костюмы'],
    ),
    WardrobeCatalogItem(
      id: 'makeup',
      nameKey: 'Макияж',
      categoryKey: 'accessory',
      icon: PulseIcons.makeup,
      subtype: 'makeup',
      taskCategories: ['makeup'],
      fetishes: ['Макияж', 'Феминизация'],
    ),
    WardrobeCatalogItem(
      id: 'wig',
      nameKey: 'Парик',
      categoryKey: 'accessory',
      icon: PulseIcons.wig,
      subtype: 'makeup',
      taskCategories: ['makeup'],
      fetishes: ['Феминизация', 'Макияж'],
    ),
    WardrobeCatalogItem(
      id: 'collar',
      nameKey: 'Ошейник',
      categoryKey: 'bdsm',
      icon: PulseIcons.collar,
      subtype: 'collar',
      taskCategories: ['collar', 'walk_collar'],
      fetishes: ['Пэтплей', 'Фиксация'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'leash',
      nameKey: 'Поводок',
      categoryKey: 'bdsm',
      icon: PulseIcons.collar,
      subtype: 'collar',
      taskCategories: ['collar', 'walk_collar'],
      fetishes: ['Пэтплей', 'Фиксация'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'cuffs',
      nameKey: 'Наручники',
      categoryKey: 'bdsm',
      icon: PulseIcons.cuffs,
      subtype: 'cuffs',
      taskCategories: ['cuffs', 'restraint'],
      fetishes: ['Фиксация', 'BDSM'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'blindfold',
      nameKey: 'Повязка на глаза',
      categoryKey: 'bdsm',
      icon: PulseIcons.blindfold,
      subtype: 'blindfold',
      taskCategories: ['blindfold'],
      fetishes: ['Сенсорика', 'Фиксация'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'chastity_belt',
      nameKey: 'Пояс верности',
      categoryKey: 'bdsm',
      icon: PulseIcons.chastityBelt,
      subtype: 'chastity',
      taskCategories: ['chastity'],
      fetishes: ['Пояс верности', 'Феминизация'],
      is18Plus: true,
      slot: 'background',
    ),
    WardrobeCatalogItem(
      id: 'nipple_clamps',
      nameKey: 'Зажимы',
      categoryKey: 'bdsm',
      icon: PulseIcons.cuffs,
      subtype: 'nipple_clamps',
      taskCategories: ['nipple_clamps'],
      fetishes: ['Сенсорика', 'BDSM'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'breast_forms',
      nameKey: 'Накладная грудь',
      categoryKey: 'bdsm',
      icon: PulseIcons.bra,
      subtype: 'breast_forms',
      taskCategories: ['breast_forms', 'walk_breast_forms'],
      fetishes: ['Феминизация'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'gag',
      nameKey: 'Кляп',
      categoryKey: 'bdsm',
      icon: PulseIcons.gag,
      subtype: 'gag',
      taskCategories: ['gag'],
      fetishes: ['Фиксация', 'BDSM'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'restraint',
      nameKey: 'Фиксация',
      categoryKey: 'bdsm',
      icon: PulseIcons.cuffs,
      subtype: 'restraint',
      taskCategories: ['restraint'],
      fetishes: ['Фиксация', 'BDSM'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'spreader_bar',
      nameKey: 'Спредер-бар',
      categoryKey: 'bdsm',
      icon: PulseIcons.cuffs,
      subtype: 'spreader_bar',
      taskCategories: ['spreader_bar'],
      fetishes: ['Фиксация', 'BDSM'],
      is18Plus: true,
    ),
    WardrobeCatalogItem(
      id: 'paddle',
      nameKey: 'Лопатка',
      categoryKey: 'bdsm',
      icon: PulseIcons.flogger,
      subtype: 'paddle',
      taskCategories: ['paddle'],
      fetishes: ['BDSM', 'Сенсорика'],
      is18Plus: true,
    ),
  ];

  static String iconForSubtype(String subtype) {
    for (final item in items) {
      if (item.subtype == subtype) return item.icon;
    }
    return PulseIcons.lock;
  }

  static String iconForCategory(String categoryKey) {
    switch (categoryKey) {
      case 'clothing_bottom':
        return PulseIcons.skirt;
      case 'clothing_top':
        return PulseIcons.corset;
      case 'clothing_outer':
        return PulseIcons.dress;
      case 'lingerie':
        return PulseIcons.lingerie;
      case 'body':
        return PulseIcons.corset;
      case 'footwear':
        return PulseIcons.heels;
      case 'costume':
        return PulseIcons.maidCostume;
      case 'home_sleep':
        return PulseIcons.lingerie;
      case 'accessory':
        return PulseIcons.necklace;
      case 'bdsm':
        return PulseIcons.collar;
      case 'toy':
        return PulseIcons.vibrator;
      default:
        return PulseIcons.lock;
    }
  }

  static String iconForItem(InventoryItem item) {
    final stored = item.attrs['icon']?.toString();
    if (stored != null && PulseIcons.all.contains(stored)) return stored;
    final toyId = item.attrs['toy_id']?.toString();
    if (toyId != null) {
      final toyIcon = ToysCatalog.iconForId(toyId);
      if (toyIcon != null) return toyIcon;
    }
    final bySubtype = iconForSubtype(item.subtype);
    if (bySubtype != PulseIcons.lock) return bySubtype;
    if (item.category == 'toy') {
      return ToysCatalog.iconForSubtype(item.subtype);
    }
    return iconForCategory(item.category);
  }

  static String categoryLabel(String categoryKey) {
    switch (categoryKey) {
      case 'clothing_bottom':
        return 'Одежда: низ';
      case 'clothing_top':
        return 'Одежда: верх';
      case 'clothing_outer':
        return 'Верхняя одежда';
      case 'lingerie':
        return 'Бельё';
      case 'body':
        return 'Корсеты и боди';
      case 'footwear':
        return 'Обувь';
      case 'costume':
        return 'Костюмы';
      case 'home_sleep':
        return 'Дом и сон';
      case 'accessory':
        return 'Аксессуары';
      case 'bdsm':
        return 'Аксессуары 18+';
      default:
        return 'Другое';
    }
  }
}
