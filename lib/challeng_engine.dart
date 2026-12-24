import 'dart:convert';
import 'dart:math';
import 'app_locale.dart';
import 'models.dart';

class ChallengItem {
  final int? id;
  final String name;
  final String subtype;
  final String zone;

  const ChallengItem({
    this.id,
    required this.name,
    required this.subtype,
    required this.zone,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'subtype': subtype,
        'zone': zone,
      };

  factory ChallengItem.fromMap(Map<String, dynamic> m) => ChallengItem(
        id: m['id'] as int?,
        name: (m['name'] ?? '').toString(),
        subtype: (m['subtype'] ?? '').toString(),
        zone: (m['zone'] ?? '').toString(),
      );
}

class ChallengCondition {
  final String placeKey;
  final String placeTitle;
  final bool extreme;
  final String? inscriptionKey;
  final String? inscriptionTitle;
  final String? inscriptionOnKey;
  final String? inscriptionOnTitle;
  final String? actionKey;
  final String? actionTitle;
  final List<ChallengItem> items;

  const ChallengCondition({
    required this.placeKey,
    required this.placeTitle,
    this.extreme = false,
    this.inscriptionKey,
    this.inscriptionTitle,
    this.inscriptionOnKey,
    this.inscriptionOnTitle,
    this.actionKey,
    this.actionTitle,
    this.items = const [],
  });

  Map<String, dynamic> toMap() => {
        'place': placeKey,
        'place_title': placeTitle,
        'extreme': extreme,
        if (inscriptionKey != null) 'inscription': inscriptionKey,
        if (inscriptionTitle != null) 'inscription_title': inscriptionTitle,
        if (inscriptionOnKey != null) 'inscription_on': inscriptionOnKey,
        if (inscriptionOnTitle != null)
          'inscription_on_title': inscriptionOnTitle,
        if (actionKey != null) 'action': actionKey,
        if (actionTitle != null) 'action_title': actionTitle,
        if (items.isNotEmpty) 'items': items.map((e) => e.toMap()).toList(),
      };

  String toJson() => jsonEncode(toMap());

  String toText() {
    final parts = <String>[];
    if (placeTitle.isNotEmpty) {
      parts.add(AppLocale.instance.t(placeTitle));
    }

    if (items.isNotEmpty) {
      final phrases = items
          .map((i) => ChallengEngine.itemPhrase(i.subtype) ?? '+ ${i.name}')
          .toList();
      if (phrases.length == 1) {
        parts.add(phrases.first);
      } else {
        parts.add(AppLocale.instance.tf('{a} и {b}', {
          'a': phrases[0],
          'b': phrases.sublist(1).join(', '),
        }));
      }
    }

    if (inscriptionTitle != null && inscriptionTitle!.isNotEmpty) {
      final on = (inscriptionOnTitle != null && inscriptionOnTitle!.isNotEmpty)
          ? ' ${AppLocale.instance.t(inscriptionOnTitle!)}'
          : '';
      parts.add(AppLocale.instance.tf(
              'Надпись «{title}»', {'title': inscriptionTitle!}) +
          on);
    }

    if (actionTitle != null && actionTitle!.isNotEmpty) {
      parts.add(AppLocale.instance.t(actionTitle!));
    }

    return parts.isEmpty
        ? AppLocale.instance.t('Подтверди, что пояс на тебе')
        : parts.join(' · ');
  }

  factory ChallengCondition.fromMap(Map<String, dynamic> m) =>
      ChallengCondition(
        placeKey: (m['place'] ?? 'home').toString(),
        placeTitle: (m['place_title'] ?? 'Дома').toString(),
        extreme: m['extreme'] == true,
        inscriptionKey: m['inscription']?.toString(),
        inscriptionTitle: m['inscription_title']?.toString(),
        inscriptionOnKey: m['inscription_on']?.toString(),
        inscriptionOnTitle: m['inscription_on_title']?.toString(),
        actionKey: m['action']?.toString(),
        actionTitle: m['action_title']?.toString(),
        items: (m['items'] as List?)
                ?.map((e) =>
                    ChallengItem.fromMap(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            const [],
      );
}

class ChallengEngine {
  static const int reportWindowMinutes = 60;
  static const int rerollPenaltyMinutes = 10;
  static const int maxRerolls = 3;

  static const Map<String, String> basePlaces = {
    'home': 'Дома',
    'window': 'У окна',
    'bathroom': 'В ванной',
    'balcony': 'На балконе',
    'mirror': 'Перед зеркалом',
    'bed': 'На кровати',
    'kitchen': 'На кухне',
    'hallway': 'В прихожей',
    'closet': 'В шкафу',
    'under_blanket': 'Под одеялом',
    'shower': 'В душе',
    'floor': 'На полу',
  };

  static const Map<String, String> extremePlaces = {
    'street': 'На улице',
    'car': 'В машине',
    'forest': 'В лесу',
    'park': 'В парке',
    'fitting_room': 'В примерочной',
    'staircase': 'На лестнице',
    'elevator': 'В лифте',
    'parking': 'На парковке',
    'rooftop': 'На крыше',
    'beach': 'На пляже',
    'public_toilet': 'В общественном туалете',
    'transport': 'В транспорте',
    'country': 'За городом',
    'garden': 'В саду',
    'garage': 'В гараже',
    'basement': 'В подвале',
    'attic': 'На чердаке',
  };

  static const Map<String, String> inscriptions = {
    'slut': 'ШЛЮХА',
    'sissy': 'СИССИ',
    'property': 'СОБСТВЕННОСТЬ',
    'slave': 'РАБ',
    'toy': 'ИГРУШКА',
    'pussy': 'КИСКА',
    'whore': 'ШЛЮШКА',
    'bitch': 'СУКА',
    'girl': 'ДЕВОЧКА',
    'maid': 'ГОРНИЧНАЯ',
    'nurse': 'МЕДСЕСТРА',
    'bunny': 'ЗАЙКА',
    'catgirl': 'КОШКОДЕВОЧКА',
    'bride': 'НЕВЕСТА',
    'slutty': 'РАЗВРАТНИЦА',
    'horny': 'ПОХОТЛИВАЯ',
    'empty': 'ПУСТАЯ',
    'mine': 'МОЯ',
    'yours': 'ТВОЯ',
    'thing': 'ВЕЩЬ',
    'silence': 'МОЛЧАТЬ',
    'obey': 'СЛУШАТЬСЯ',
    'kneel': 'НА КОЛЕНЯХ',
    'mouth': 'РОТ',
    'ass': 'ПОПА',
    'hole': 'ДЫРКА',
    'training': 'ТРЕНИРОВКА',
    'lesson': 'УРОК',
    'punishment': 'НАКАЗАНИЕ',
    'reward': 'ПООЩРЕНИЕ',
    'secret': 'СЕКРЕТ',
    'pulse': 'PULSE',
    '18+': '18+',
    'hold': 'ДЕРЖИ',
    'endure': 'ТЕРПИ',
    'count': 'СЧИТАЙ',
    'breathe': 'ДЫШИ',
    'listen': 'СЛУШАЙ',
    'obey_me': 'ПОВИНУЙСЯ',
    'good': 'ХОРОШАЯ',
    'bad': 'ПЛОХАЯ',
    'mine_only': 'ТОЛЬКО МОЯ',
    'no_touch': 'НЕ ТРОГАТЬ',
    'open': 'ОТКРЫТА',
    'ready': 'ГОТОВА',
    'yours_forever': 'НАВСЕГДА ТВОЯ',
  };

  static const Map<String, String> actions = {
    'angles': 'Фото с разных ракурсов',
    'video10': 'Видео 10 секунд',
    'face': 'Открытое лицо',
    'closeup': 'Крупный план',
    'mirror_selfie': 'Селфи в зеркале',
    'low_angle': 'Ракурс снизу',
    'high_angle': 'Ракурс сверху',
    'with_toy': 'С игрушкой',
    'with_plug': 'С пробкой',
    'with_belt': 'С поясом',
    'countdown': 'С таймером на фото',
    'holding_sign': 'Держать табличку',
    'write_time': 'Написать время на бумаге',
    'two_photos': 'Два фото',
    'before_after': 'До/после',
    'in_mouth': 'С предметом во рту',
  };

  static const Map<String, String> _itemPhrases = {
    'skirt': 'в юбке',
    'dress': 'в платье',
    'blouse': 'в блузке',
    'top': 'в топе',
    'sweater': 'в свитере',
    'bodysuit': 'в боди',
    'turtleneck': 'в водолазке',
    'oversized_shirt': 'в рубашке оверсайз',
    'tunic': 'в тунике',
    'pants': 'в брюках',
    'jeans': 'в джинсах',
    'shorts': 'в шортах',
    'leggings': 'в лосинах',
    'capri': 'в капри',
    'sarafan': 'в сарафане',
    'jumpsuit': 'в комбинезоне',
    'tutu': 'в пачке',
    'heels': 'на каблуках',
    'boots': 'в ботинках',
    'sneakers': 'в кроссовках',
    'sandals': 'в сандалиях',
    'ballerinas': 'в балетках',
    'booties': 'в ботильонах',
    'home_shoes': 'в домашней обуви',
    'slippers': 'в шлёпанцах',
    'stockings': 'в чулках',
    'tights': 'в колготках',
    'kneesocks': 'в гольфах',
    'garter_belt': 'с гартер-поясом',
    'lingerie_set': 'в комплекте белья',
    'panties_thong': 'в стрингах',
    'panties_tanga': 'в танга',
    'panties_brazilian': 'в бразилиане',
    'panties_shorts': 'в шортиках',
    'bra_bralette': 'в бралетте',
    'bra_pushup': 'в пуш-апе',
    'bra_balconette': 'в балконете',
    'bra_sport': 'в спорт-бра',
    'nightgown': 'в ночной сорочке',
    'pajamas': 'в пижаме',
    'robe': 'в халате',
    'swimsuit': 'в купальнике',
    'glasses': 'в очках',
    'bag': 'с сумкой',
    'jewelry': 'с украшениями',
    'hat': 'в головном уборе',
    'scarf': 'с шарфом',
    'gloves': 'в перчатках',
    'makeup': 'с макияжем',
    'costume_maid': 'в костюме горничной',
    'costume_catgirl': 'в костюме кошкодевочки',
    'costume_nurse': 'в костюме медсестры',
    'costume_student': 'в костюме студентки',
    'costume_bunny': 'в костюме зайки',
    'costume_secretary': 'в костюме секретарши',
    'plug': 'с пробкой',
    'tail_plug': 'с хвостом',
    'vibrating_plug': 'с вибропробкой',
    'inflatable_plug': 'с инфляционной пробкой',
    'jewel_plug': 'с ювелирной пробкой',
    'beads': 'с бусами',
    'kegel_balls': 'с шариками Кегеля',
    'dildo_anal': 'с дилдо (анал)',
    'dildo_oral': 'с дилдо (орал)',
    'prostate_massager': 'со стимулятором простаты',
    'gag': 'с кляпом',
    'masturbator': 'с мастурбатором',
    'strapon': 'со страпоном',
    'vibrator': 'с вибратором',
    'restraint': 'с фиксацией',
    'spreader_bar': 'со спредер-баром',
    'paddle': 'с лопаткой',
    'pump': 'с помпой',
    'nipple_clamps': 'с зажимами',
    'breast_forms': 'с накладной грудью',
    'collar': 'с ошейником',
    'blindfold': 'с повязкой на глаза',
    'cuffs': 'с манжетами',
  };

  static String? itemPhrase(String subtype) {
    final phrase = _itemPhrases[subtype];
    return phrase == null ? null : AppLocale.instance.t(phrase);
  }

  static Set<String> defaultDisabledPlaces() => extremePlaces.keys.toSet();

  static ChallengCondition? generate({
    required Set<String> disabledPlaces,
    required bool allowBodyInscription,
    required bool allowFace,
    List<InventoryItem> inventory = const [],
    Random? random,
  }) {
    final rng = random ?? Random();
    final baseAvailable = basePlaces.entries
        .where((e) => !disabledPlaces.contains(e.key))
        .toList();
    final extremeAvailable = extremePlaces.entries
        .where((e) => !disabledPlaces.contains(e.key))
        .toList();
    var all = [...baseAvailable, ...extremeAvailable];
    if (all.isEmpty) {
      all = [const MapEntry('home', 'Дома')];
    }
    final placeEntry = all[rng.nextInt(all.length)];
    final extreme = extremePlaces.containsKey(placeEntry.key);

    String? insKey, insTitle, insOnKey, insOnTitle;
    if (rng.nextDouble() < 0.55) {
      final insEntry =
          inscriptions.entries.elementAt(rng.nextInt(inscriptions.length));
      insKey = insEntry.key;
      insTitle = AppLocale.instance.t(insEntry.value);
      final onOptions = <MapEntry<String, String>>[
        MapEntry('paper', AppLocale.instance.t('на бумаге')),
        MapEntry('mirror', AppLocale.instance.t('на зеркале')),
      ];
      if (allowBodyInscription && !extreme) {
        onOptions.add(MapEntry('body', AppLocale.instance.t('на теле')));
        onOptions.add(MapEntry('ass', AppLocale.instance.t('на попе')));
      }
      final onEntry = onOptions[rng.nextInt(onOptions.length)];
      insOnKey = onEntry.key;
      insOnTitle = onEntry.value;
    }

    String? actKey, actTitle;
    if (rng.nextDouble() < 0.45) {
      final opts = actions.entries.where((e) {
        if (e.key == 'face' && !allowFace) return false;
        return true;
      }).toList();
      if (opts.isNotEmpty) {
        final actEntry = opts[rng.nextInt(opts.length)];
        actKey = actEntry.key;
        actTitle = AppLocale.instance.t(actEntry.value);
      }
    }

    final items = <ChallengItem>[];
    if (inventory.isNotEmpty && rng.nextDouble() < 0.75) {
      final wearing = inventory
          .where((i) =>
              i.zone == 'wearing' &&
              i.subtype.isNotEmpty &&
              i.subtype != 'other' &&
              i.subtype != 'chastity' &&
              i.slot != 'background')
          .toList();
      final toys = inventory
          .where((i) =>
              (i.zone == 'anal' || i.zone == 'oral' || i.zone == 'active') &&
              i.subtype.isNotEmpty &&
              i.subtype != 'other' &&
              i.subtype != 'chastity')
          .toList();

      if (wearing.isNotEmpty && rng.nextDouble() < 0.7) {
        final pick = wearing[rng.nextInt(wearing.length)];
        items.add(ChallengItem(
          id: pick.id,
          name: pick.name,
          subtype: pick.subtype,
          zone: pick.zone,
        ));
      }
      if (toys.isNotEmpty && rng.nextDouble() < 0.6) {
        final pick = toys[rng.nextInt(toys.length)];
        bool conflict = false;
        if (pick.zone == 'anal' && items.any((e) => e.zone == 'anal')) {
          conflict = true;
        }
        if (pick.zone == 'oral' && items.any((e) => e.zone == 'oral')) {
          conflict = true;
        }
        if (!conflict) {
          items.add(ChallengItem(
            id: pick.id,
            name: pick.name,
            subtype: pick.subtype,
            zone: pick.zone,
          ));
        }
      }
    }

    return ChallengCondition(
      placeKey: placeEntry.key,
      placeTitle: AppLocale.instance.t(placeEntry.value),
      extreme: extreme,
      inscriptionKey: insKey,
      inscriptionTitle: insTitle,
      inscriptionOnKey: insOnKey,
      inscriptionOnTitle: insOnTitle,
      actionKey: actKey,
      actionTitle: actTitle,
      items: items,
    );
  }

  static ChallengCondition? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (!raw.trimLeft().startsWith('{')) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return ChallengCondition.fromMap(m);
    } catch (_) {
      return null;
    }
  }

  static String describe(String? raw) {
    final c = tryParse(raw);
    if (c != null) return c.toText();
    return (raw != null && raw.isNotEmpty)
        ? AppLocale.instance.t(raw)
        : AppLocale.instance.t('Подтверди, что пояс на тебе');
  }

  static int initialDeadline(int nowMs) =>
      nowMs + reportWindowMinutes * 60 * 1000;

  static int rerollDeadline(int currentDeadlineMs, int nowMs) {
    final minDeadline = nowMs + 5 * 60 * 1000;
    final newD = currentDeadlineMs - rerollPenaltyMinutes * 60 * 1000;
    return newD < minDeadline ? minDeadline : newD;
  }
}
