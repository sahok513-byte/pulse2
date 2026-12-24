import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/achievements.dart';
import 'package:pulse/icons/pulse_icons.dart';
import 'package:pulse/l10n/strings_extra.dart';

void main() {
  const oldIds = {
    'first_task',
    'daily_7',
    'daily_30',
    'walk_first',
    'chastity_done',
    'clean_10',
    'voice_50',
    'points_1000',
    'first_combo',
    'combo_5',
    'combo_big',
    'belt_check',
    'first_report',
    'challenger_10',
    'extreme_report',
    'body_inscription',
    'no_rerolls_5',
    'speedrunner',
  };

  const maxStats = AchievementStats(
    doneTasks: 999,
    streak: 999,
    streakComeback: 9,
    cleanWeekDays: 30,
    currentPoints: 9999,
    totalEarned: 99999,
    totalSpent: 99999,
    purchaseCount: 99,
    comboDone: 99,
    comboBig: 9,
    cleanHomeDone: 99,
    voiceDone: 99,
    walkDone: 9,
    chastityDone: 9,
    beltChecks: 9,
    reports: 99,
    extremeReports: 9,
    bodyReports: 9,
    noRerollReports: 99,
    speedReports: 9,
    itemsCount: 99,
    categoriesCount: 99,
    lookCategoriesCount: 99,
    toyCount: 99,
    wearDays: 99,
    hypnoSessions: 99,
    hypnoMinutes: 999,
    hypnoLevels: 3,
    hypnoFetishes: 13,
    diaryDays: 99,
    diaryLongest: 999,
    shiftsCount: 99,
    earlyShifts: 99,
    earlyDone: 99,
  );

  test('achievement ids are unique', () {
    final ids = achievementDefs.map((d) => d.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('at least 25 new achievements with valid fields', () {
    final ids = achievementDefs.map((d) => d.id).toSet();
    final added = ids.difference(oldIds);
    expect(added.length, greaterThanOrEqualTo(25));
    expect(ids.containsAll(oldIds), isTrue);
    for (final def in achievementDefs) {
      expect(achievementRarities.contains(def.rarity), isTrue,
          reason: def.id);
      expect(PulseIcons.all.contains(def.icon), isTrue, reason: def.id);
      expect(achievementSections.containsKey(def.section), isTrue,
          reason: def.id);
      expect(def.target, greaterThan(0), reason: def.id);
      expect(extraEn.containsKey(def.titleKey), isTrue, reason: def.id);
      expect(extraEn.containsKey(def.descKey), isTrue, reason: def.id);
      expect(extraUk.containsKey(def.titleKey), isTrue, reason: def.id);
      expect(extraUk.containsKey(def.descKey), isTrue, reason: def.id);
      expect(extraDe.containsKey(def.titleKey), isTrue, reason: def.id);
      expect(extraDe.containsKey(def.descKey), isTrue, reason: def.id);
    }
  });

  test('each section and rarity is used', () {
    for (final section in achievementSections.keys) {
      expect(achievementDefs.any((d) => d.section == section), isTrue,
          reason: section);
    }
    for (final rarity in achievementRarities) {
      expect(achievementDefs.any((d) => d.rarity == rarity), isTrue,
          reason: rarity);
    }
    expect(achievementDefs.where((d) => d.hidden).length,
        greaterThanOrEqualTo(5));
  });

  test('no achievements unlock with empty stats', () {
    final ids = achievementIdsToUnlock(
      const AchievementStats(),
      <String>{},
    );
    expect(ids, isEmpty);
  });

  test('max stats unlock all achievements', () {
    final ids = achievementIdsToUnlock(maxStats, <String>{});
    expect(ids.length, achievementDefs.length);
    expect(ids.toSet(), achievementDefs.map((d) => d.id).toSet());
  });

  test('already unlocked achievements are not returned again', () {
    final ids = achievementIdsToUnlock(maxStats, {'first_task', 'diary_7'});
    expect(ids.contains('first_task'), isFalse);
    expect(ids.contains('diary_7'), isFalse);
    expect(ids.length, achievementDefs.length - 2);
  });

  test('partial stats unlock matching achievements only', () {
    const stats = AchievementStats(
      doneTasks: 3,
      streak: 3,
      diaryDays: 7,
      diaryLongest: 500,
      itemsCount: 10,
      categoriesCount: 10,
      lookCategoriesCount: 5,
      toyCount: 3,
      hypnoSessions: 1,
      totalSpent: 100,
      purchaseCount: 3,
      shiftsCount: 1,
      earlyShifts: 1,
    );
    final ids = achievementIdsToUnlock(stats, <String>{}).toSet();
    expect(
      ids,
      containsAll({
        'first_task',
        'streak_3',
        'diary_7',
        'diary_long',
        'wardrobe_first',
        'wardrobe_10',
        'wardrobe_all_categories',
        'full_look',
        'toys_3',
        'hypno_first',
        'spend_100',
        'buy_3',
        'shift_first',
        'early_shift',
      }),
    );
    expect(ids.contains('tasks_100'), isFalse);
    expect(ids.contains('daily_7'), isFalse);
    expect(ids.contains('hypno_20'), isFalse);
    expect(ids.contains('spend_500'), isFalse);
  });

  test('progress is clamped to target', () {
    final tasks = achievementDefs.firstWhere((d) => d.id == 'tasks_100');
    expect(tasks.progress(const AchievementStats(doneTasks: 150)), 100);
    expect(tasks.progress(const AchievementStats(doneTasks: 42)), 42);
    expect(tasks.progress(const AchievementStats()), 0);
  });
}
