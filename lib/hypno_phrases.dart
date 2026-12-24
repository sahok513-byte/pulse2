class HypnoFetish {
  final String id;
  final String nameKey;
  final Map<String, List<String>> phrases;

  const HypnoFetish({
    required this.id,
    required this.nameKey,
    required this.phrases,
  });
}

class HypnoPhrases {
  static const String levelLight = 'light';
  static const String levelMedium = 'medium';
  static const String levelStrict = 'strict';

  static const List<String> levels = [levelLight, levelMedium, levelStrict];

  static String levelLabelKey(String level) {
    switch (level) {
      case levelLight:
        return 'Лёгкий';
      case levelStrict:
        return 'Строгий';
      default:
        return 'Средний';
    }
  }

  static const Map<String, List<String>> neutral = {
    levelLight: [
      'Дыши ровно и глубоко',
      'Расслабь тело с каждым выдохом',
      'Слушай свой пульс',
      'Ты в безопасности и покое',
    ],
    levelMedium: [
      'Погружайся глубже с каждым вдохом',
      'Отпусти мысли и следуй за ритмом',
      'Ты входишь в гипноз легко',
      'Каждая секунда уводит тебя глубже',
    ],
    levelStrict: [
      'Ты не выйдешь из гипноза без приказа',
      'Твоя воля растворяется в ритме',
      'Слушай только мой голос',
      'Ты полностью подчиняешься ритму',
    ],
  };

  static const List<HypnoFetish> fetishes = [
    HypnoFetish(
      id: 'dresses_skirts',
      nameKey: 'Платья и юбки',
      phrases: {
        levelLight: [
          'Почувствуй, как юбка касается ног',
          'Платье обнимает твоё тело',
          'Ты носишь юбку с удовольствием',
        ],
        levelMedium: [
          'Каждый шаг в юбке подчиняется ритму',
          'Платье подчёркивает твою фигуру',
          'Юбка напоминает, кто ты сегодня',
        ],
        levelStrict: [
          'Ты не снимешь платье без приказа',
          'Каждый взгляд на юбку напоминает о контроле',
          'Платье становится твоей второй кожей',
        ],
      },
    ),
    HypnoFetish(
      id: 'stockings',
      nameKey: 'Чулки',
      phrases: {
        levelLight: [
          'Шёлк чулок ласкает кожу',
          'Почувствуй пояс чулок на бёдрах',
          'Чулки делают твои ноги особенными',
        ],
        levelMedium: [
          'Каждое движение отзывается в чулках',
          'Ты помнишь о чулках под одеждой',
          'Чулки держат твой образ в тонусе',
        ],
        levelStrict: [
          'Ты не снимешь чулки до конца сеанса',
          'Каждая складка чулок подчиняется мне',
          'Чулки прикованы к твоим ногам',
        ],
      },
    ),
    HypnoFetish(
      id: 'corsets',
      nameKey: 'Корсеты',
      phrases: {
        levelLight: [
          'Корсет мягко обнимает талию',
          'Дыши глубоко, чувствуя корсет',
          'Корсет помогает держать осанку',
        ],
        levelMedium: [
          'С каждым вдохом корсет стягивается сильнее',
          'Твоя талия в корсете слушается ритма',
          'Корсет напоминает о твоей форме',
        ],
        levelStrict: [
          'Ты не расстегнёшь корсет без разрешения',
          'Корсет сжимает волю до предела',
          'Каждый вдох в корсете — мой приказ',
        ],
      },
    ),
    HypnoFetish(
      id: 'lingerie',
      nameKey: 'Бельё',
      phrases: {
        levelLight: [
          'Кружево белья ласкает кожу',
          'Почувствуй тонкую ткань на себе',
          'Бельё делает тебя увереннее',
        ],
        levelMedium: [
          'Каждое движение отзывается в белье',
          'Ты помнишь, что на тебе бельё',
          'Бельё напоминает о твоей роли',
        ],
        levelStrict: [
          'Ты не снимешь бельё без приказа',
          'Каждый край белья подчиняется мне',
          'Бельё стало твоей тайной бронёй',
        ],
      },
    ),
    HypnoFetish(
      id: 'heels',
      nameKey: 'Обувь на каблуке',
      phrases: {
        levelLight: [
          'Каблуки задают твой ритм',
          'Почувствуй высоту каблука',
          'Ты идёшь легко и уверенно',
        ],
        levelMedium: [
          'Каждый шаг на каблуках слушается меня',
          'Твой шаг на каблуках становится ровнее',
          'Каблуки ведут тебя за собой',
        ],
        levelStrict: [
          'Ты не снимешь каблуки без разрешения',
          'Стоять на каблуках — твой долг',
          'Каблуки держат тебя на поводке',
        ],
      },
    ),
    HypnoFetish(
      id: 'wigs',
      nameKey: 'Парики',
      phrases: {
        levelLight: [
          'Парик меняет твой образ',
          'Почувствуй волосы парика на плечах',
          'Новый образ начинается с парика',
        ],
        levelMedium: [
          'Парик придаёт тебе новую роль',
          'Ты видишь себя в зеркале иначе',
          'Волосы парика слушаются ритма',
        ],
        levelStrict: [
          'Ты не снимешь парик без приказа',
          'Парик прячет того, кем ты был',
          'Новый образ стал твоей маской',
        ],
      },
    ),
    HypnoFetish(
      id: 'makeup',
      nameKey: 'Макияж',
      phrases: {
        levelLight: [
          'Макияж подчёркивает твои глаза',
          'Почувствуй помаду на губах',
          'Ты нравишься себе с макияжем',
        ],
        levelMedium: [
          'Каждый слой макияжа меняет тебя',
          'Твои глаза под макияжем смотрят глубже',
          'Макияж готовит тебя к роли',
        ],
        levelStrict: [
          'Ты не сотрёшь макияж без приказа',
          'Макияж скрывает твоё лицо',
          'Ты носишь макияж как знак подчинения',
        ],
      },
    ),
    HypnoFetish(
      id: 'jewelry',
      nameKey: 'Украшения',
      phrases: {
        levelLight: [
          'Украшения блестят на твоей коже',
          'Почувствуй вес ожерелья',
          'Украшения добавляют тебе сияния',
        ],
        levelMedium: [
          'Каждое украшение подчёркивает твой образ',
          'Ты носишь украшения как знак роли',
          'Блеск украшений держит твой взгляд',
        ],
        levelStrict: [
          'Ты не снимешь украшения без разрешения',
          'Украшения сковывают тебя сиянием',
          'Каждый камень на тебе — мой знак',
        ],
      },
    ),
    HypnoFetish(
      id: 'collar',
      nameKey: 'Ошейник',
      phrases: {
        levelLight: [
          'Ошейник мягко обнимает шею',
          'Почувствуй его тепло на коже',
          'С ошейником ты чувствуешь себя ближе',
        ],
        levelMedium: [
          'Ошейник напоминает, кому ты служишь',
          'Каждое движение шеи отзывается в ошейнике',
          'Ты носишь ошейник с гордостью',
        ],
        levelStrict: [
          'Ты не снимешь ошейник без разрешения',
          'Ошейник держит тебя на коротком поводке',
          'Каждая мысль проходит через ошейник',
        ],
      },
    ),
    HypnoFetish(
      id: 'cuffs',
      nameKey: 'Наручники',
      phrases: {
        levelLight: [
          'Наручники касаются твоих запястий',
          'Почувствуй, как руки становятся послушными',
          'Мягкие наручники учат доверию',
        ],
        levelMedium: [
          'Наручники напоминают о твоей покорности',
          'Каждое движение рук отзывается в наручниках',
          'Ты принимаешь наручники как часть игры',
        ],
        levelStrict: [
          'Ты не снимешь наручники без приказа',
          'Наручники забирают твою свободу',
          'Руки в наручниках ждут только меня',
        ],
      },
    ),
    HypnoFetish(
      id: 'blindfold',
      nameKey: 'Повязка на глаза',
      phrases: {
        levelLight: [
          'Повязка на глазах открывает другие чувства',
          'Темнота ласкает твои глаза',
          'Почувствуй мир без зрения',
        ],
        levelMedium: [
          'С повязкой на глазах слух становится острее',
          'Не видеть — значит доверять',
          'Каждый звук под повязкой звучит громче',
        ],
        levelStrict: [
          'Ты не снимешь повязку без разрешения',
          'Темнота под повязкой подчиняется мне',
          'С повязкой ты видишь только меня',
        ],
      },
    ),
    HypnoFetish(
      id: 'chastity',
      nameKey: 'Пояс верности',
      phrases: {
        levelLight: [
          'Пояс верности надёжно хранит твой секрет',
          'Почувствуй его замок на себе',
          'Ты спокойно носишь пояс верности',
        ],
        levelMedium: [
          'Каждое движение напоминает о поясе верности',
          'Замок пояса верности держит твоё желание',
          'Ты помнишь, что пояс верности на тебе',
        ],
        levelStrict: [
          'Пояс верности не снять без моего ключа',
          'Желание под замком пояса верности растёт',
          'Ключ от пояса верности только у меня',
        ],
      },
    ),
    HypnoFetish(
      id: 'toys',
      nameKey: 'Игрушки',
      phrases: {
        levelLight: [
          'Игрушка в твоих руках ждёт команды',
          'Почувствуй её форму и вес',
          'Игрушки открывают новые ощущения',
        ],
        levelMedium: [
          'Игрушка следует твоему ритму',
          'Каждое движение игрушки отзывается в тебе',
          'Ты позволяешь игрушке вести тебя',
        ],
        levelStrict: [
          'Ты не уберёшь игрушку без приказа',
          'Игрушка подчиняет тебя ритму',
          'Ты принадлежишь игрушке до конца сеанса',
        ],
      },
    ),
  ];

  static List<String> pool({
    required String level,
    required Set<String> fetishIds,
  }) {
    final result = <String>[];
    for (final fetish in fetishes) {
      if (fetishIds.contains(fetish.id)) {
        result.addAll(fetish.phrases[level] ?? const []);
      }
    }
    if (result.isEmpty) {
      result.addAll(neutral[level] ?? const []);
    }
    return result;
  }
}

class HypnoPhraseDeck {
  final List<String> _pool;
  final List<String> _queue = [];
  final List<String> _recent = [];
  String? _last;

  HypnoPhraseDeck(this._pool) {
    if (_pool.isNotEmpty) _refill();
  }

  void _refill() {
    final next = List<String>.from(_pool);
    next.shuffle();
    if (next.length > 1 && next.first == _last) {
      final swap = next[1];
      next[1] = next.first;
      next[0] = swap;
    }
    _queue.addAll(next);
  }

  bool get isEmpty => _pool.isEmpty;

  String? next() {
    if (_pool.isEmpty) return null;
    if (_queue.isEmpty) _refill();
    final value = _queue.removeAt(0);
    _last = value;
    _recent.add(value);
    if (_recent.length > 24) _recent.removeAt(0);
    return value;
  }

  List<String> get recent => List.unmodifiable(_recent);
}
