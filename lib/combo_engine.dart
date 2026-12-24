import 'app_locale.dart';
import 'models.dart';

class ComboActionResult {
  final String key;
  final String title;
  final List<String> members;
  final int slotCost;
  final int durationSec;
  final int reward;
  final int penalty;
  final int? bpm;
  final int? mergeTaskId;
  final bool isExtend;
  final List<int> idsToDelete;
  final String message;

  const ComboActionResult({
    required this.key,
    required this.title,
    required this.members,
    required this.slotCost,
    required this.durationSec,
    required this.reward,
    required this.penalty,
    required this.bpm,
    required this.mergeTaskId,
    required this.isExtend,
    required this.idsToDelete,
    required this.message,
  });
}

class ComboEngine {
  static const List<Map<String, dynamic>> rules = [
    {'key': 'schoolgirl', 'title': 'Школьница', 'members': ['skirt', 'blouse', 'kneesocks']},
    {'key': 'strict_school', 'title': 'Строгая школа', 'members': ['costume_student', 'kneesocks', 'blouse']},
    {'key': 'office', 'title': 'Офисная', 'members': ['blouse', 'pants', 'heels', 'glasses']},
    {'key': 'secretary', 'title': 'Секретарша', 'members': ['costume_secretary', 'glasses', 'stockings']},
    {'key': 'maid', 'title': 'Горничная', 'members': ['costume_maid', 'kneesocks', 'garter_belt']},
    {'key': 'nurse', 'title': 'Медсестра', 'members': ['costume_nurse', 'gloves', 'tights']},
    {'key': 'bunny', 'title': 'Зайка', 'members': ['costume_bunny', 'heels', 'collar']},
    {'key': 'catgirl', 'title': 'Кошкодевочка', 'members': ['costume_catgirl', 'tail_plug', 'collar']},
    {'key': 'vamp', 'title': 'Вамп', 'members': ['dress', 'heels', 'stockings', 'makeup']},
    {'key': 'evening', 'title': 'Вечерний выход', 'members': ['dress', 'heels', 'makeup', 'jewelry', 'bag']},
    {'key': 'secret_date', 'title': 'Тайное свидание', 'members': ['dress', 'lingerie_set', 'heels', 'makeup']},
    {'key': 'full_fem', 'title': 'Полное преображение', 'members': ['breast_forms', 'dress', 'heels', 'makeup', 'lingerie_set']},
    {'key': 'almost_girl', 'title': 'Почти как девушка', 'members': ['breast_forms', 'lingerie_set']},
    {'key': 'casual_cutie', 'title': 'Милашка', 'members': ['skirt', 'top', 'ballerinas']},
    {'key': 'cozy_home', 'title': 'Домашняя', 'members': ['oversized_shirt', 'kneesocks']},
    {'key': 'sleepy', 'title': 'Сонная', 'members': ['nightgown', 'slippers']},
    {'key': 'pajama_party', 'title': 'Пижамная вечеринка', 'members': ['pajamas', 'kneesocks', 'robe']},
    {'key': 'spa', 'title': 'СПА-образ', 'members': ['swimsuit', 'robe', 'slippers']},
    {'key': 'sport', 'title': 'Спортивная', 'members': ['bra_sport', 'leggings', 'sneakers']},
    {'key': 'autumn_walk', 'title': 'Осенняя прогулка', 'members': ['trench', 'jeans', 'booties', 'scarf', 'bag']},
    {'key': 'winter_walk', 'title': 'Зимняя прогулка', 'members': ['puffer', 'sweater', 'jeans', 'boots', 'hat', 'gloves']},
    {'key': 'summer_walk', 'title': 'Летняя прогулка', 'members': ['sarafan', 'sandals', 'hat', 'glasses']},
    {'key': 'slim', 'title': 'Стройность', 'members': ['bodysuit', 'tights', 'heels']},
    {'key': 'bridal', 'title': 'Невеста', 'members': ['lingerie_set', 'stockings', 'garter_belt', 'heels']},
    {'key': 'dp', 'title': 'Двойное проникновение', 'members': ['dildo_oral', 'dildo_anal']},
    {'key': 'double_control', 'title': 'Двойной контроль', 'members': ['plug', 'vibrator']},
    {'key': 'vibro_plug_combo', 'title': 'Вибро-дуэт', 'members': ['vibrating_plug', 'vibrator']},
    {'key': 'tail_vibro', 'title': 'Хвостатая', 'members': ['tail_plug', 'vibrator']},
    {'key': 'silence', 'title': 'Безмолвие', 'members': ['gag', 'blindfold']},
    {'key': 'isolation', 'title': 'Полная изоляция', 'members': ['cuffs', 'blindfold', 'gag', 'restraint']},
    {'key': 'submission', 'title': 'Покорность', 'members': ['collar', 'cuffs', 'restraint']},
    {'key': 'pain_intensity', 'title': 'Грань', 'members': ['paddle', 'nipple_clamps', 'cuffs']},
    {'key': 'pump_set', 'title': 'Насосы', 'members': ['pump', 'nipple_clamps']},
    {'key': 'stretch', 'title': 'Растяжка', 'members': ['spreader_bar', 'restraint', 'blindfold']},
  ];

  static const Map<String, Set<String>> _zones = {
    'plug': {'anal'},
    'tail_plug': {'anal'},
    'vibrating_plug': {'anal'},
    'inflatable_plug': {'anal'},
    'jewel_plug': {'anal'},
    'beads': {'anal'},
    'kegel_balls': {'anal'},
    'dildo_anal': {'anal'},
    'prostate_massager': {'anal'},
    'walk_plug': {'anal'},
    'dildo_oral': {'oral'},
    'gag': {'oral'},
    'masturbator': {'oral'},
  };

  static Set<String> _zonesOf(String category) => _zones[category] ?? {'wearing'};

  static bool isValidRule(List<String> members) {
    int anal = 0;
    int oral = 0;
    for (final m in members) {
      final z = _zonesOf(m);
      if (z.contains('anal')) anal++;
      if (z.contains('oral')) oral++;
    }
    return anal <= 1 && oral <= 1;
  }

  static String formatDuration(int sec) {
    if (sec >= 86400) {
      return AppLocale.instance.tf('{n} д', {'n': '${(sec / 86400).ceil()}'});
    }
    if (sec >= 3600) {
      return AppLocale.instance.tf('{n} ч', {'n': '${(sec / 3600).round()}'});
    }
    if (sec >= 60) {
      return AppLocale.instance.tf('{n} мин', {'n': '${(sec / 60).round()}'});
    }
    return AppLocale.instance.tf('{n} с', {'n': '$sec'});
  }

  static ComboActionResult? resolve({
    required String candidateCategory,
    required int candidateDurationSec,
    required int candidateReward,
    required int candidatePenalty,
    required int? candidateBpm,
    required List<TaskItem> activeTasks,
  }) {
    for (final rule in rules) {
      final members = List<String>.from(rule['members']);
      if (!members.contains(candidateCategory)) continue;
      if (!isValidRule(members)) continue;

      final key = rule['key'] as String;
      final title = AppLocale.instance.t(rule['title'] as String);

      final existing = activeTasks.where((t) =>
        t.comboKey == key &&
        (t.status == 'active' || t.status == 'paused' || t.status == 'planned') &&
        t.id != null
      ).toList();

      if (existing.isNotEmpty) {
        final combo = existing.first;
        final newDur = (combo.durationSec ?? 0) + candidateDurationSec;
        final newRew = combo.reward + candidateReward;
        final newPen = combo.penalty + candidatePenalty;
        int? maxBpm = combo.effectiveBpm;
        if (candidateBpm != null && (maxBpm == null || candidateBpm > maxBpm)) {
          maxBpm = candidateBpm;
        }
        return ComboActionResult(
          key: key,
          title: title,
          members: members,
          slotCost: members.length,
          durationSec: newDur,
          reward: newRew,
          penalty: newPen,
          bpm: maxBpm,
          mergeTaskId: combo.id,
          isExtend: true,
          idsToDelete: const [],
          message: AppLocale.instance.tf('Комбо продлено: {title}', {'title': title}),
        );
      }

      final others = members.where((m) => m != candidateCategory).toList();
      if (others.isEmpty) continue;

      final matched = <TaskItem>[];
      bool ok = true;
      for (final m in others) {
        final found = activeTasks.where((t) =>
          t.category == m &&
          t.comboKey == null &&
          (t.status == 'active' || t.status == 'paused' || t.status == 'planned') &&
          t.id != null
        ).toList();
        if (found.isEmpty) {
          ok = false;
          break;
        }
        matched.add(found.first);
      }
      if (!ok) continue;

      int totalDur = candidateDurationSec;
      int totalRew = candidateReward;
      int totalPen = candidatePenalty;
      int? maxBpm = candidateBpm;

      for (final t in matched) {
        totalDur += t.durationSec ?? 0;
        totalRew += t.reward;
        totalPen += t.penalty;
        final tbpm = t.effectiveBpm;
        if (tbpm != null && (maxBpm == null || tbpm > maxBpm)) {
          maxBpm = tbpm;
        }
      }

      final bonus = members.length >= 4 ? 1.5 : 1.25;
      totalRew = (totalRew * bonus).round();
      totalPen = (totalPen * bonus).round();

      final mergeInto = matched.first;
      final deleteIds = matched.skip(1).map((t) => t.id!).toList();

      return ComboActionResult(
        key: key,
        title: title,
        members: members,
        slotCost: members.length,
        durationSec: totalDur,
        reward: totalRew,
        penalty: totalPen,
        bpm: maxBpm,
        mergeTaskId: mergeInto.id,
        isExtend: false,
        idsToDelete: deleteIds,
        message: AppLocale.instance.tf('Комбо: {title}', {'title': title}),
      );
    }
    return null;
  }
}
