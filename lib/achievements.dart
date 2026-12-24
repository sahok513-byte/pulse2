import 'package:shared_preferences/shared_preferences.dart';
import 'database.dart';
import 'hypno_phrases.dart';
import 'icons/pulse_icons.dart';
import 'models.dart';
import 'wardrobe_catalog.dart';

class AchievementStats {
  final int doneTasks;
  final int streak;
  final int streakComeback;
  final int cleanWeekDays;
  final int currentPoints;
  final int totalEarned;
  final int totalSpent;
  final int purchaseCount;
  final int comboDone;
  final int comboBig;
  final int cleanHomeDone;
  final int voiceDone;
  final int walkDone;
  final int chastityDone;
  final int beltChecks;
  final int reports;
  final int extremeReports;
  final int bodyReports;
  final int noRerollReports;
  final int speedReports;
  final int itemsCount;
  final int categoriesCount;
  final int lookCategoriesCount;
  final int toyCount;
  final int wearDays;
  final int hypnoSessions;
  final int hypnoMinutes;
  final int hypnoLevels;
  final int hypnoFetishes;
  final int diaryDays;
  final int diaryLongest;
  final int shiftsCount;
  final int earlyShifts;
  final int earlyDone;

  const AchievementStats({
    this.doneTasks = 0,
    this.streak = 0,
    this.streakComeback = 0,
    this.cleanWeekDays = 0,
    this.currentPoints = 0,
    this.totalEarned = 0,
    this.totalSpent = 0,
    this.purchaseCount = 0,
    this.comboDone = 0,
    this.comboBig = 0,
    this.cleanHomeDone = 0,
    this.voiceDone = 0,
    this.walkDone = 0,
    this.chastityDone = 0,
    this.beltChecks = 0,
    this.reports = 0,
    this.extremeReports = 0,
    this.bodyReports = 0,
    this.noRerollReports = 0,
    this.speedReports = 0,
    this.itemsCount = 0,
    this.categoriesCount = 0,
    this.lookCategoriesCount = 0,
    this.toyCount = 0,
    this.wearDays = 0,
    this.hypnoSessions = 0,
    this.hypnoMinutes = 0,
    this.hypnoLevels = 0,
    this.hypnoFetishes = 0,
    this.diaryDays = 0,
    this.diaryLongest = 0,
    this.shiftsCount = 0,
    this.earlyShifts = 0,
    this.earlyDone = 0,
  });
}

class AchievementDef {
  final String id;
  final String titleKey;
  final String descKey;
  final String icon;
  final String rarity;
  final bool hidden;
  final String section;
  final int target;
  final int Function(AchievementStats) progressOf;

  const AchievementDef({
    required this.id,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    required this.rarity,
    this.hidden = false,
    required this.section,
    required this.target,
    required this.progressOf,
  });

  int progress(AchievementStats stats) {
    final value = progressOf(stats);
    if (value < 0) return 0;
    if (value > target) return target;
    return value;
  }

  bool isUnlocked(AchievementStats stats) => progressOf(stats) >= target;
}

const List<String> achievementRarities = ['common', 'rare', 'epic'];

String rarityLabelKey(String rarity) {
  switch (rarity) {
    case 'rare':
      return 'Редкая';
    case 'epic':
      return 'Эпическая';
    default:
      return 'Обычная';
  }
}

const Map<String, String> achievementSections = {
  'general': 'Общие',
  'combo': 'Комбо',
  'belt': 'Пояс верности',
  'challenge': 'Челленджи',
  'wardrobe': 'Гардероб',
  'hypno': 'Гипноз',
  'rewards': 'Награды',
  'diary': 'Дневник и отчёты',
  'schedule': 'Расписание',
};

final List<AchievementDef> achievementDefs = [
  AchievementDef(
    id: 'first_task',
    titleKey: 'Первый шаг',
    descKey: 'Выполнить первое задание',
    icon: PulseIcons.candle,
    rarity: 'common',
    section: 'general',
    target: 1,
    progressOf: (s) => s.doneTasks,
  ),
  AchievementDef(
    id: 'daily_7',
    titleKey: 'Неделя дисциплины',
    descKey: 'Стрик 7 дней',
    icon: PulseIcons.lock,
    rarity: 'common',
    section: 'general',
    target: 7,
    progressOf: (s) => s.streak,
  ),
  AchievementDef(
    id: 'daily_30',
    titleKey: 'Месяц силы',
    descKey: 'Стрик 30 дней',
    icon: PulseIcons.cage,
    rarity: 'rare',
    section: 'general',
    target: 30,
    progressOf: (s) => s.streak,
  ),
  AchievementDef(
    id: 'walk_first',
    titleKey: 'Выход в свет',
    descKey: 'Первая прогулка в образе',
    icon: PulseIcons.heels,
    rarity: 'common',
    section: 'general',
    target: 1,
    progressOf: (s) => s.walkDone,
  ),
  AchievementDef(
    id: 'chastity_done',
    titleKey: 'Верность',
    descKey: 'Завершить пояс верности',
    icon: PulseIcons.chastityBelt,
    rarity: 'rare',
    section: 'belt',
    target: 1,
    progressOf: (s) => s.chastityDone,
  ),
  AchievementDef(
    id: 'clean_10',
    titleKey: 'Идеальный дом',
    descKey: 'Выполнить 10 уборок',
    icon: PulseIcons.mirror,
    rarity: 'common',
    section: 'general',
    target: 10,
    progressOf: (s) => s.cleanHomeDone,
  ),
  AchievementDef(
    id: 'voice_50',
    titleKey: 'Голос',
    descKey: '50 выполненных заданий голоса',
    icon: PulseIcons.necklace,
    rarity: 'rare',
    section: 'general',
    target: 50,
    progressOf: (s) => s.voiceDone,
  ),
  AchievementDef(
    id: 'points_1000',
    titleKey: 'Тысяча',
    descKey: '1000 баллов за всё время',
    icon: PulseIcons.dress,
    rarity: 'common',
    section: 'rewards',
    target: 1000,
    progressOf: (s) => s.totalEarned,
  ),
  AchievementDef(
    id: 'first_combo',
    titleKey: 'Первое комбо',
    descKey: 'Собрать и выполнить первое комбо',
    icon: PulseIcons.corset,
    rarity: 'common',
    section: 'combo',
    target: 1,
    progressOf: (s) => s.comboDone,
  ),
  AchievementDef(
    id: 'combo_5',
    titleKey: 'Мастер комбо',
    descKey: 'Выполнить 5 комбо',
    icon: PulseIcons.maidCostume,
    rarity: 'rare',
    section: 'combo',
    target: 5,
    progressOf: (s) => s.comboDone,
  ),
  AchievementDef(
    id: 'combo_big',
    titleKey: 'Большая компания',
    descKey: 'Комбо из 4 и более предметов',
    icon: PulseIcons.lingerie,
    rarity: 'rare',
    section: 'combo',
    target: 1,
    progressOf: (s) => s.comboBig,
  ),
  AchievementDef(
    id: 'belt_check',
    titleKey: 'Под контролем',
    descKey: 'Подтвердить ношение пояса фото',
    icon: PulseIcons.cage,
    rarity: 'common',
    section: 'belt',
    target: 1,
    progressOf: (s) => s.beltChecks,
  ),
  AchievementDef(
    id: 'first_report',
    titleKey: 'Фото-отчёт',
    descKey: 'Первый челлендж-отчёт по поясу',
    icon: PulseIcons.mirror,
    rarity: 'common',
    section: 'challenge',
    target: 1,
    progressOf: (s) => s.reports,
  ),
  AchievementDef(
    id: 'challenger_10',
    titleKey: 'Челленджер',
    descKey: '10 челлендж-отчётов',
    icon: PulseIcons.candle,
    rarity: 'rare',
    section: 'challenge',
    target: 10,
    progressOf: (s) => s.reports,
  ),
  AchievementDef(
    id: 'extreme_report',
    titleKey: 'Экстремал',
    descKey: 'Отчёт в экстремальном месте',
    icon: PulseIcons.flogger,
    rarity: 'epic',
    section: 'challenge',
    target: 1,
    progressOf: (s) => s.extremeReports,
  ),
  AchievementDef(
    id: 'body_inscription',
    titleKey: 'Художник',
    descKey: 'Надпись на теле в отчёте',
    icon: PulseIcons.makeup,
    rarity: 'rare',
    section: 'challenge',
    target: 1,
    progressOf: (s) => s.bodyReports,
  ),
  AchievementDef(
    id: 'no_rerolls_5',
    titleKey: 'Без реролов',
    descKey: '5 отчётов подряд без реролов',
    icon: PulseIcons.cuffs,
    rarity: 'rare',
    section: 'challenge',
    target: 5,
    progressOf: (s) => s.noRerollReports,
  ),
  AchievementDef(
    id: 'speedrunner',
    titleKey: 'Скорострел',
    descKey: 'Успеть за 5 минут до дедлайна',
    icon: PulseIcons.heels,
    rarity: 'rare',
    section: 'challenge',
    target: 1,
    progressOf: (s) => s.speedReports,
  ),
  AchievementDef(
    id: 'tasks_100',
    titleKey: 'Сотня заданий',
    descKey: 'Выполнить 100 заданий',
    icon: PulseIcons.candle,
    rarity: 'common',
    section: 'general',
    target: 100,
    progressOf: (s) => s.doneTasks,
  ),
  AchievementDef(
    id: 'tasks_500',
    titleKey: 'Пятьсот заданий',
    descKey: 'Выполнить 500 заданий',
    icon: PulseIcons.cage,
    rarity: 'epic',
    section: 'general',
    target: 500,
    progressOf: (s) => s.doneTasks,
  ),
  AchievementDef(
    id: 'streak_3',
    titleKey: 'Разгон',
    descKey: 'Стрик 3 дня',
    icon: PulseIcons.lock,
    rarity: 'common',
    section: 'general',
    target: 3,
    progressOf: (s) => s.streak,
  ),
  AchievementDef(
    id: 'streak_60',
    titleKey: 'Два месяца силы',
    descKey: 'Стрик 60 дней',
    icon: PulseIcons.chastityBelt,
    rarity: 'epic',
    section: 'general',
    target: 60,
    progressOf: (s) => s.streak,
  ),
  AchievementDef(
    id: 'streak_comeback',
    titleKey: 'Второе дыхание',
    descKey: 'Вернуться к стрику после пропуска',
    icon: PulseIcons.mirror,
    rarity: 'rare',
    hidden: true,
    section: 'general',
    target: 1,
    progressOf: (s) => s.streakComeback,
  ),
  AchievementDef(
    id: 'clean_week',
    titleKey: 'Идеальная неделя',
    descKey: '7 дней с заданиями и без провала',
    icon: PulseIcons.candle,
    rarity: 'rare',
    hidden: true,
    section: 'general',
    target: 7,
    progressOf: (s) => s.cleanWeekDays,
  ),
  AchievementDef(
    id: 'wardrobe_first',
    titleKey: 'Первый наряд',
    descKey: 'Добавить первую вещь в гардероб',
    icon: PulseIcons.dress,
    rarity: 'common',
    section: 'wardrobe',
    target: 1,
    progressOf: (s) => s.itemsCount,
  ),
  AchievementDef(
    id: 'wardrobe_10',
    titleKey: 'Десять вещей',
    descKey: 'В гардеробе 10 вещей',
    icon: PulseIcons.skirt,
    rarity: 'common',
    section: 'wardrobe',
    target: 10,
    progressOf: (s) => s.itemsCount,
  ),
  AchievementDef(
    id: 'wardrobe_30',
    titleKey: 'Гардероб мечты',
    descKey: 'В гардеробе 30 вещей',
    icon: PulseIcons.corset,
    rarity: 'rare',
    section: 'wardrobe',
    target: 30,
    progressOf: (s) => s.itemsCount,
  ),
  AchievementDef(
    id: 'wardrobe_all_categories',
    titleKey: 'Полный шкаф',
    descKey: 'Добавить вещи из всех категорий гардероба',
    icon: PulseIcons.lingerie,
    rarity: 'rare',
    section: 'wardrobe',
    target: 10,
    progressOf: (s) => s.categoriesCount,
  ),
  AchievementDef(
    id: 'full_look',
    titleKey: 'Полный образ',
    descKey: 'Собрать образ из 5 категорий одежды',
    icon: PulseIcons.heels,
    rarity: 'common',
    section: 'wardrobe',
    target: 5,
    progressOf: (s) => s.lookCategoriesCount,
  ),
  AchievementDef(
    id: 'wear_7_days',
    titleKey: 'Неделя в образе',
    descKey: 'Носить вещи 7 разных дней',
    icon: PulseIcons.stockings,
    rarity: 'rare',
    section: 'wardrobe',
    target: 7,
    progressOf: (s) => s.wearDays,
  ),
  AchievementDef(
    id: 'toys_3',
    titleKey: 'Первые игрушки',
    descKey: 'Добавить 3 игрушки 18+',
    icon: PulseIcons.plug,
    rarity: 'common',
    section: 'wardrobe',
    target: 3,
    progressOf: (s) => s.toyCount,
  ),
  AchievementDef(
    id: 'toys_10',
    titleKey: 'Коллекция игрушек',
    descKey: 'Добавить 10 игрушек 18+',
    icon: PulseIcons.vibrator,
    rarity: 'rare',
    hidden: true,
    section: 'wardrobe',
    target: 10,
    progressOf: (s) => s.toyCount,
  ),
  AchievementDef(
    id: 'hypno_first',
    titleKey: 'Первое погружение',
    descKey: 'Завершить первый сеанс гипноза',
    icon: PulseIcons.candle,
    rarity: 'common',
    section: 'hypno',
    target: 1,
    progressOf: (s) => s.hypnoSessions,
  ),
  AchievementDef(
    id: 'hypno_5',
    titleKey: 'Пять погружений',
    descKey: 'Завершить 5 сеансов гипноза',
    icon: PulseIcons.mirror,
    rarity: 'common',
    section: 'hypno',
    target: 5,
    progressOf: (s) => s.hypnoSessions,
  ),
  AchievementDef(
    id: 'hypno_20',
    titleKey: 'Гипно-мастер',
    descKey: 'Завершить 20 сеансов гипноза',
    icon: PulseIcons.cage,
    rarity: 'rare',
    section: 'hypno',
    target: 20,
    progressOf: (s) => s.hypnoSessions,
  ),
  AchievementDef(
    id: 'hypno_60_min',
    titleKey: 'Час под гипнозом',
    descKey: 'Провести в гипнозе 60 минут',
    icon: PulseIcons.lock,
    rarity: 'common',
    section: 'hypno',
    target: 60,
    progressOf: (s) => s.hypnoMinutes,
  ),
  AchievementDef(
    id: 'hypno_all_levels',
    titleKey: 'Все уровни',
    descKey: 'Пройти гипноз на всех трёх уровнях',
    icon: PulseIcons.collar,
    rarity: 'rare',
    section: 'hypno',
    target: 3,
    progressOf: (s) => s.hypnoLevels,
  ),
  AchievementDef(
    id: 'hypno_all_fetishes',
    titleKey: 'Все фетиши',
    descKey: 'Использовать все 13 фетишей в гипнозе',
    icon: PulseIcons.necklace,
    rarity: 'epic',
    hidden: true,
    section: 'hypno',
    target: 13,
    progressOf: (s) => s.hypnoFetishes,
  ),
  AchievementDef(
    id: 'spend_100',
    titleKey: 'Первые траты',
    descKey: 'Потратить 100 баллов на награды',
    icon: PulseIcons.necklace,
    rarity: 'common',
    section: 'rewards',
    target: 100,
    progressOf: (s) => s.totalSpent,
  ),
  AchievementDef(
    id: 'spend_500',
    titleKey: 'Щедрая душа',
    descKey: 'Потратить 500 баллов на награды',
    icon: PulseIcons.lingerie,
    rarity: 'rare',
    section: 'rewards',
    target: 500,
    progressOf: (s) => s.totalSpent,
  ),
  AchievementDef(
    id: 'points_5000',
    titleKey: 'Копилка',
    descKey: 'Заработать 5000 баллов за всё время',
    icon: PulseIcons.cage,
    rarity: 'rare',
    section: 'rewards',
    target: 5000,
    progressOf: (s) => s.totalEarned,
  ),
  AchievementDef(
    id: 'buy_3',
    titleKey: 'Три покупки',
    descKey: 'Купить 3 награды',
    icon: PulseIcons.corset,
    rarity: 'common',
    section: 'rewards',
    target: 3,
    progressOf: (s) => s.purchaseCount,
  ),
  AchievementDef(
    id: 'buy_10',
    titleKey: 'Десять покупок',
    descKey: 'Купить 10 наград',
    icon: PulseIcons.flogger,
    rarity: 'rare',
    section: 'rewards',
    target: 10,
    progressOf: (s) => s.purchaseCount,
  ),
  AchievementDef(
    id: 'diary_7',
    titleKey: 'Неделя записей',
    descKey: 'Заполнить дневник за 7 дней',
    icon: PulseIcons.mirror,
    rarity: 'common',
    section: 'diary',
    target: 7,
    progressOf: (s) => s.diaryDays,
  ),
  AchievementDef(
    id: 'diary_30',
    titleKey: 'Дневник на месяц',
    descKey: 'Заполнить дневник за 30 дней',
    icon: PulseIcons.candle,
    rarity: 'rare',
    section: 'diary',
    target: 30,
    progressOf: (s) => s.diaryDays,
  ),
  AchievementDef(
    id: 'diary_long',
    titleKey: 'Длинная история',
    descKey: 'Написать запись в дневник на 500 символов',
    icon: PulseIcons.necklace,
    rarity: 'epic',
    hidden: true,
    section: 'diary',
    target: 500,
    progressOf: (s) => s.diaryLongest,
  ),
  AchievementDef(
    id: 'report_5',
    titleKey: 'Пять фото-отчётов',
    descKey: 'Отправить 5 челлендж-отчётов',
    icon: PulseIcons.mirror,
    rarity: 'common',
    section: 'diary',
    target: 5,
    progressOf: (s) => s.reports,
  ),
  AchievementDef(
    id: 'shift_first',
    titleKey: 'Отмечена смена',
    descKey: 'Отметить первую рабочую смену',
    icon: PulseIcons.heels,
    rarity: 'common',
    section: 'schedule',
    target: 1,
    progressOf: (s) => s.shiftsCount,
  ),
  AchievementDef(
    id: 'shift_12',
    titleKey: 'Полный месяц смен',
    descKey: 'Отметить 12 рабочих смен',
    icon: PulseIcons.cage,
    rarity: 'rare',
    section: 'schedule',
    target: 12,
    progressOf: (s) => s.shiftsCount,
  ),
  AchievementDef(
    id: 'early_shift',
    titleKey: 'Ранняя смена',
    descKey: 'Отметить смену с началом до 9 утра',
    icon: PulseIcons.stockings,
    rarity: 'common',
    section: 'schedule',
    target: 1,
    progressOf: (s) => s.earlyShifts,
  ),
  AchievementDef(
    id: 'early_5',
    titleKey: 'Ранняя пташка',
    descKey: 'Выполнить 5 заданий до 9 утра',
    icon: PulseIcons.candle,
    rarity: 'rare',
    hidden: true,
    section: 'schedule',
    target: 5,
    progressOf: (s) => s.earlyDone,
  ),
];

List<String> achievementIdsToUnlock(
  AchievementStats stats,
  Set<String> alreadyUnlocked,
) {
  final result = <String>[];
  for (final def in achievementDefs) {
    if (alreadyUnlocked.contains(def.id)) continue;
    if (def.isUnlocked(stats)) result.add(def.id);
  }
  return result;
}

String _dayKey(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

int _cleanWeekDays(List<TaskItem> tasks) {
  final doneDays = <String>{};
  final failedDays = <String>{};
  for (final task in tasks) {
    final ms = task.startedAt ?? task.createdAt;
    if (ms == null) continue;
    final key = _dayKey(ms);
    if (task.status == 'done') doneDays.add(key);
    if (task.status == 'stopped') failedDays.add(key);
  }
  if (doneDays.isEmpty) return 0;
  final now = DateTime.now();
  var best = 0;
  var current = 0;
  for (var i = 59; i >= 0; i--) {
    final d = now.subtract(Duration(days: i));
    final key =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    if (failedDays.contains(key) || !doneDays.contains(key)) {
      current = 0;
    } else {
      current++;
      if (current > best) best = current;
    }
  }
  return best;
}

Future<AchievementStats> collectAchievementStats() async {
  final db = DatabaseHelper.instance;
  final prefs = await SharedPreferences.getInstance();
  final tasks = await db.getTasks();
  final log = await db.getPointsLog();
  final notes = await db.getDiaryNotes();
  final items = await db.getItems();
  final shifts = await db.getSchedule();

  final done = tasks.where((t) => t.status == 'done').toList();

  var totalEarned = 0;
  var totalSpent = 0;
  var purchaseCount = 0;
  for (final entry in log) {
    if (entry.delta > 0) totalEarned += entry.delta;
    if (entry.delta < 0 && entry.reason.startsWith('spend_')) {
      totalSpent += -entry.delta;
      purchaseCount++;
    }
  }

  var comboDone = 0;
  var comboBig = 0;
  var cleanHome = 0;
  var voice = 0;
  var walk = 0;
  var chastity = 0;
  var beltChecks = 0;
  var earlyDone = 0;
  final wearDaySet = <String>{};
  for (final task in done) {
    if (task.isCombo || task.kind == 'combo') {
      comboDone++;
      if (task.slotCost >= 4) comboBig = 1;
    }
    if (task.category == 'clean_home') cleanHome++;
    if (task.category == 'voice') voice++;
    if (task.category.startsWith('walk_')) walk = 1;
    if (task.category == 'chastity') chastity = 1;
    if (task.isBeltOrBg && task.lastCheckAt != null) beltChecks = 1;
    if (task.startedAt != null &&
        DateTime.fromMillisecondsSinceEpoch(task.startedAt!).hour < 9) {
      earlyDone++;
    }
    if (task.zone == 'wearing' ||
        task.slot == 'outfit' ||
        task.slot == 'worn') {
      final ms = task.startedAt ?? task.createdAt;
      if (ms != null) wearDaySet.add(_dayKey(ms));
    }
  }

  final categorySet = <String>{};
  final lookSet = <String>{};
  var toyCount = 0;
  const lookCategories = {
    'clothing_bottom',
    'clothing_top',
    'clothing_outer',
    'footwear',
    'lingerie',
    'body',
    'accessory',
  };
  for (final item in items) {
    if (WardrobeCatalog.shelfCategories.contains(item.category)) {
      categorySet.add(item.category);
    }
    if (lookCategories.contains(item.category)) lookSet.add(item.category);
    if (item.category == 'toy' || item.attrs.containsKey('toy_id')) {
      toyCount++;
    }
  }

  final diaryNotes =
      notes.where((n) => n.text.trim().isNotEmpty).toList();
  var diaryLongest = 0;
  for (final note in diaryNotes) {
    final len = note.text.trim().length;
    if (len > diaryLongest) diaryLongest = len;
  }

  var shiftsCount = 0;
  var earlyShifts = 0;
  for (final shift in shifts) {
    if (shift.isDayOff || shift.shiftStart == null) continue;
    shiftsCount++;
    final hour = int.tryParse(shift.shiftStart!.split(':').first) ?? 9;
    if (hour < 9) earlyShifts++;
  }

  final hypnoTasks = done.where((t) => t.isHypno).toList();
  var hypnoMinutes = 0;
  for (final task in hypnoTasks) {
    final sec = task.hypnoDurationSec ?? task.durationSec ?? 0;
    hypnoMinutes += (sec / 60).round();
  }
  final hypnoSessionsPref = prefs.getInt('hypno_done_sessions') ?? 0;
  final hypnoMinutesPref = prefs.getInt('hypno_done_minutes') ?? 0;
  final hypnoLevels = (prefs.getStringList('hypno_done_levels') ?? const [])
      .where((e) => HypnoPhrases.levels.contains(e))
      .toSet()
      .length;
  final validFetishes = HypnoPhrases.fetishes.map((f) => f.id).toSet();
  final hypnoFetishes =
      (prefs.getStringList('hypno_done_fetishes') ?? const [])
          .where(validFetishes.contains)
          .toSet()
          .length;

  return AchievementStats(
    doneTasks: done.length,
    streak: prefs.getInt('streak_count') ?? 0,
    streakComeback: prefs.getInt('streak_comeback_count') ?? 0,
    cleanWeekDays: _cleanWeekDays(tasks),
    currentPoints: await db.getPoints(),
    totalEarned: totalEarned,
    totalSpent: totalSpent,
    purchaseCount: purchaseCount,
    comboDone: comboDone,
    comboBig: comboBig,
    cleanHomeDone: cleanHome,
    voiceDone: voice,
    walkDone: walk,
    chastityDone: chastity,
    beltChecks: beltChecks,
    reports: prefs.getInt('challeng_reports_count') ?? 0,
    extremeReports: prefs.getInt('challeng_extreme_count') ?? 0,
    bodyReports: prefs.getInt('challeng_body_count') ?? 0,
    noRerollReports: prefs.getInt('challeng_no_reroll_count') ?? 0,
    speedReports: prefs.getInt('challeng_speed_count') ?? 0,
    itemsCount: items.length,
    categoriesCount: categorySet.length,
    lookCategoriesCount: lookSet.length,
    toyCount: toyCount,
    wearDays: wearDaySet.length,
    hypnoSessions:
        hypnoTasks.length > hypnoSessionsPref ? hypnoTasks.length : hypnoSessionsPref,
    hypnoMinutes:
        hypnoMinutes > hypnoMinutesPref ? hypnoMinutes : hypnoMinutesPref,
    hypnoLevels: hypnoLevels,
    hypnoFetishes: hypnoFetishes,
    diaryDays: diaryNotes.length,
    diaryLongest: diaryLongest,
    shiftsCount: shiftsCount,
    earlyShifts: earlyShifts,
    earlyDone: earlyDone,
  );
}
