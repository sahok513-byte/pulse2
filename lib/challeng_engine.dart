import 'dart:convert';
import 'dart:math';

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
      };

  String toJson() => jsonEncode(toMap());

  String toText() {
    final parts = <String>[];
    if (inscriptionTitle != null) {
      final on = inscriptionOnTitle != null ? ' $inscriptionOnTitle' : '';
      parts.add('Надпись «$inscriptionTitle»$on');
    }
    parts.add(placeTitle);
    if (actionTitle != null) parts.add(actionTitle!);
    return parts.join(' · ');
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

  static const Map<String, String> inscriptionPlaces = {
    'paper': 'на бумаге',
    'mirror': 'на зеркале',
    'body': 'на теле',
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

  static Set<String> defaultDisabledPlaces() => extremePlaces.keys.toSet();

  static ChallengCondition? generate({
    required Set<String> disabledPlaces,
    required bool allowBodyInscription,
    required bool allowFace,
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
      insTitle = insEntry.value;
      final onOptions = <MapEntry<String, String>>[
        const MapEntry('paper', 'на бумаге'),
        const MapEntry('mirror', 'на зеркале'),
      ];
      if (allowBodyInscription && !extreme) {
        onOptions.add(const MapEntry('body', 'на теле'));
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
        actTitle = actEntry.value;
      }
    }

    return ChallengCondition(
      placeKey: placeEntry.key,
      placeTitle: placeEntry.value,
      extreme: extreme,
      inscriptionKey: insKey,
      inscriptionTitle: insTitle,
      inscriptionOnKey: insOnKey,
      inscriptionOnTitle: insOnTitle,
      actionKey: actKey,
      actionTitle: actTitle,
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
        ? raw
        : 'Подтверди, что пояс на тебе';
  }

  static int initialDeadline(int nowMs) =>
      nowMs + reportWindowMinutes * 60 * 1000;

  static int rerollDeadline(int currentDeadlineMs, int nowMs) {
    final minDeadline = nowMs + 5 * 60 * 1000;
    final newD =
        currentDeadlineMs - rerollPenaltyMinutes * 60 * 1000;
    return newD < minDeadline ? minDeadline : newD;
  }
}