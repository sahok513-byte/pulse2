import 'app_locale.dart';
import 'hypno_phrases.dart';
import 'models.dart';

class HypnoEngine {
  static const int minDurationMin = 30;
  static const int maxDurationMin = 180;
  static const int defaultDurationMin = 60;

  static const double rewardFactor = 0.75;
  static const double penaltyFactor = 1.25;

  static bool isAtmosphere(TaskItem t) =>
      t.durationSec == null || t.durationSec! <= 0;

  static bool isBelt(TaskItem t) => t.isBeltOrBg;

  static bool canBeMember(TaskItem t) {
    if (t.id == null) return false;
    if (t.isBeltOrBg) return false;
    if (t.isHypno) return false;
    if (t.status == 'done' || t.status == 'stopped') return false;
    return true;
  }

  static bool canBeAutoMember(TaskItem t) {
    if (!canBeMember(t)) return false;
    return t.status == 'active' || t.status == 'paused';
  }

  static bool canBeManualMember(TaskItem t) {
    if (!canBeMember(t)) return false;
    return t.status == 'planned' || t.status == 'active' || t.status == 'paused';
  }

  static double ratio(TaskItem t, int hypnoDurationSec) {
    final d = t.durationSec;
    if (d == null || d <= 0) return 0.0;
    if (d <= hypnoDurationSec) return 1.0;
    return hypnoDurationSec / d;
  }

  static double _memberReward(TaskItem t, int hypnoDurationSec) {
    if (t.isBeltOrBg) return 0;
    if (isAtmosphere(t)) return 0;
    return t.reward * ratio(t, hypnoDurationSec);
  }

  static double _memberPenalty(TaskItem t, int hypnoDurationSec) {
    if (t.isBeltOrBg) return 0;
    if (isAtmosphere(t)) return 0;
    return t.penalty * ratio(t, hypnoDurationSec);
  }

  static int calculateReward(List<TaskItem> members, int hypnoDurationSec) {
    if (hypnoDurationSec <= 0) return 0;
    double sum = 0;
    for (final t in members) {
      sum += _memberReward(t, hypnoDurationSec);
    }
    return (sum * rewardFactor).round();
  }

  static int calculatePenalty(List<TaskItem> members, int hypnoDurationSec) {
    if (hypnoDurationSec <= 0) return 0;
    double sum = 0;
    for (final t in members) {
      sum += _memberPenalty(t, hypnoDurationSec);
    }
    return (sum * penaltyFactor).round();
  }

  static int memberReward(TaskItem t, int hypnoDurationSec) =>
      _memberReward(t, hypnoDurationSec).round();

  static int memberPenalty(TaskItem t, int hypnoDurationSec) =>
      _memberPenalty(t, hypnoDurationSec).round();

  static bool isFullRatio(TaskItem t, int hypnoDurationSec) {
    if (isAtmosphere(t)) return true;
    final d = t.durationSec!;
    return d <= hypnoDurationSec;
  }

  static double percentKept(TaskItem t, int hypnoDurationSec) {
    if (isAtmosphere(t)) return 0.0;
    return ratio(t, hypnoDurationSec);
  }

  static List<int> pickAutoMembers(List<TaskItem> activeTasks) {
    final ids = <int>[];
    for (final t in activeTasks) {
      if (canBeAutoMember(t)) ids.add(t.id!);
    }
    return ids;
  }

  static List<TaskItem> resolveMembers(
    List<TaskItem> allTasks,
    List<int> ids,
  ) {
    final byId = <int, TaskItem>{};
    for (final t in allTasks) {
      if (t.id != null) byId[t.id!] = t;
    }
    final result = <TaskItem>[];
    for (final id in ids) {
      final t = byId[id];
      if (t != null) result.add(t);
    }
    return result;
  }

  static TaskItem? findBelt(List<TaskItem> allTasks) {
    for (final t in allTasks) {
      if (t.isBeltOrBg && (t.status == 'active' || t.status == 'paused')) {
        return t;
      }
    }
    return null;
  }

  static int clampDurationSec(int minutes) {
    final m = minutes.clamp(minDurationMin, maxDurationMin);
    return m * 60;
  }

  static String formatDuration(int sec) {
    if (sec >= 3600) {
      final h = sec ~/ 3600;
      final m = (sec % 3600) ~/ 60;
      return m == 0
          ? AppLocale.instance.tf('{h} ч', {'h': '$h'})
          : AppLocale.instance.tf('{h} ч {m} мин', {'h': '$h', 'm': '$m'});
    }
    return AppLocale.instance.tf('{n} мин', {'n': '${(sec / 60).round()}'});
  }

  static int defaultDurationSec() => defaultDurationMin * 60;

  static String normalizeLevel(String? level) {
    if (level != null && HypnoPhrases.levels.contains(level)) return level;
    return HypnoPhrases.levelMedium;
  }

  static List<String> phrasePool({
    String? level,
    Set<String> fetishIds = const {},
  }) {
    return HypnoPhrases.pool(
      level: normalizeLevel(level),
      fetishIds: fetishIds,
    );
  }

  static HypnoPhraseDeck phraseDeck({
    String? level,
    Set<String> fetishIds = const {},
  }) {
    return HypnoPhraseDeck(
      phrasePool(level: level, fetishIds: fetishIds),
    );
  }

  static String localizedPhrase(String key) => AppLocale.instance.t(key);
}
