import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'dart:math';
import 'database.dart';
import 'app_locale.dart';
import 'models.dart';

final FlutterLocalNotificationsPlugin _notif =
    FlutterLocalNotificationsPlugin();

Future<bool> ensureNotificationPermission() async {
  try {
    final android = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final enabled = await android.areNotificationsEnabled() ?? false;
      if (!enabled) {
        final granted =
            await android.requestNotificationsPermission() ?? false;
        return granted;
      }
    }
    return true;
  } catch (_) {
    return false;
  }
}

Future<void> initNotifications() async {
  tzdata.initializeTimeZones();

  try {
    final offset = DateTime.now().timeZoneOffset;
    final h = offset.inHours;
    const map = {
      -12: 'Pacific/Kwajalein',
      -8: 'America/Los_Angeles',
      -5: 'America/New_York',
      -3: 'America/Sao_Paulo',
      0: 'UTC',
      1: 'Europe/Warsaw',
      2: 'Europe/Kyiv',
      3: 'Europe/Moscow',
      4: 'Europe/Samara',
      5: 'Asia/Yekaterinburg',
      6: 'Asia/Omsk',
      7: 'Asia/Novosibirsk',
      8: 'Asia/Irkutsk',
      9: 'Asia/Yakutsk',
      10: 'Asia/Vladivostok',
    };
    final name = map[h] ?? 'UTC';
    tz.setLocalLocation(tz.getLocation(name));
  } catch (_) {
    tz.setLocalLocation(tz.getLocation('UTC'));
  }

  try {
    await _notif.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  } catch (_) {}
}

Future<void> scheduleDailyReminder(int hour) async {
  final granted = await ensureNotificationPermission();
  if (!granted) return;

  await _notif.cancel(0);

  final prefs = await SharedPreferences.getInstance();
  final activeStart = prefs.getInt('active_hours_start') ?? 12;
  final quietStart = prefs.getInt('quiet_hours_start') ?? 4;
  final quietEnd = prefs.getInt('quiet_hours_end') ?? 11;

  bool inQuietHours(int h) {
    if (quietStart <= quietEnd) {
      return h >= quietStart && h < quietEnd;
    }
    return h >= quietStart || h < quietEnd;
  }

  if (inQuietHours(hour)) {
    hour = activeStart;
  }

  final now = DateTime.now();
  var next = DateTime(now.year, now.month, now.day, hour, 0);
  if (!next.isAfter(now)) next = next.add(const Duration(days: 1));

  await _notif.zonedSchedule(
    0,
    'Pulse',
    AppLocale.instance.t('Проверь задания: ночью невыполненные станут проваленными'),
    tz.TZDateTime.from(next, tz.local),
    NotificationDetails(
      android: AndroidNotificationDetails(
        'pulse_daily',
        AppLocale.instance.t('Напоминания'),
        channelDescription:
            AppLocale.instance.t('Вечерняя проверка заданий'),
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    ),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
    matchDateTimeComponents: DateTimeComponents.time,
  );
}

Future<void> applyNotificationProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final profile = prefs.getString('notification_profile') ?? 'lark';
  if (profile == 'owl') {
    await prefs.setInt('active_hours_start', 12);
    await prefs.setInt('active_hours_end', 3);
    await prefs.setInt('quiet_hours_start', 4);
    await prefs.setInt('quiet_hours_end', 11);
  } else if (profile == 'lark') {
    await prefs.setInt('active_hours_start', 8);
    await prefs.setInt('active_hours_end', 23);
    await prefs.setInt('quiet_hours_start', 0);
    await prefs.setInt('quiet_hours_end', 7);
  }
}

Future<void> scheduleRandomPings() async {
  final prefs = await SharedPreferences.getInstance();
  final enabled = prefs.getBool('random_pings_enabled') ?? true;
  if (!enabled) return;
  final granted = await ensureNotificationPermission();
  if (!granted) return;

  final count = (prefs.getInt('random_pings_per_day') ?? 4).clamp(1, 10) as int;
  final start = prefs.getInt('active_hours_start') ?? 12;
  final end = prefs.getInt('active_hours_end') ?? 3;

  for (var i = 100; i < 110; i++) {
    await _notif.cancel(i);
  }

  final random = Random();
  final texts = [
    AppLocale.instance.t('Пора отметить прогресс'),
    AppLocale.instance.t('Таймер идёт'),
    AppLocale.instance.t('Загляни в Pulse'),
    AppLocale.instance.t('Как дела?'),
    AppLocale.instance.t('Отметка дня'),
  ];

  final now = DateTime.now();

  var windowStart = DateTime(now.year, now.month, now.day, start);
  if (!windowStart.isAfter(now)) {
    windowStart = windowStart.add(const Duration(days: 1));
  }
  DateTime windowEnd(DateTime s) => start > end
      ? s.add(Duration(hours: 24 - start + end))
      : s.add(Duration(hours: end - start));

  var effectiveStart = windowStart;
  var effectiveEnd = windowEnd(windowStart);

  const minSpacing = Duration(minutes: 45);
  if (effectiveEnd.difference(effectiveStart) < minSpacing * count) {
    effectiveStart = effectiveStart.add(const Duration(days: 1));
    effectiveEnd = windowEnd(effectiveStart);
  }

  final windowMs = effectiveEnd.difference(effectiveStart).inMilliseconds;
  if (windowMs <= 0) return;

  final slotMs = windowMs ~/ count;
  for (var i = 0; i < count; i++) {

    final jitter = slotMs > 1 ? random.nextInt((slotMs * 0.7).round()) : 0;
    final ping = effectiveStart.add(
      Duration(milliseconds: i * slotMs + jitter),
    );
    final id = 100 + i;

    await _notif.zonedSchedule(
      id,
      'Pulse',
      texts[random.nextInt(texts.length)],
      tz.TZDateTime.from(ping, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'pulse_daily',
          AppLocale.instance.t('Напоминания'),
          channelDescription:
              AppLocale.instance.t('Вечерняя проверка заданий'),
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}

Future<void> cancelNotifications() async {
  await _notif.cancelAll();
}

Future<void> scheduleBeltCheckReminder(TaskItem task) async {
  if (task.id == null) return;
  final id = 1000 + task.id!;
  await _notif.cancel(id);

  final nowMs = DateTime.now().millisecondsSinceEpoch;
  int? targetMs;
  if (task.checkDeadline != null) {
    targetMs = task.checkDeadline;
  } else {
    final interval = task.checkIntervalSec ?? 86400;
    if (interval > 0) {
      final base = task.lastCheckAt ?? task.startedAt ?? nowMs;
      targetMs = base + interval * 1000;
    }
  }
  if (targetMs == null) return;

  final target = DateTime.fromMillisecondsSinceEpoch(targetMs);
  if (!target.isAfter(DateTime.now())) return;

  try {
    await _notif.zonedSchedule(
      id,
      'Pulse',
      AppLocale.instance.t('Пора подтвердить ношение'),
      tz.TZDateTime.from(target, tz.local),
      NotificationDetails(
        android: AndroidNotificationDetails(
          'pulse_belt',
          AppLocale.instance.t('Проверка пояса'),
          channelDescription:
              AppLocale.instance.t('Напоминание подтвердить ношение'),
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  } catch (_) {}
}

Future<void> cancelBeltCheckReminder(int taskId) async {
  await _notif.cancel(1000 + taskId);
}

Future<void> updateStreak() async {
  final prefs = await SharedPreferences.getInstance();
  final now = DateTime.now();
  final today = DateFormat('yyyy-MM-dd').format(now);
  final last = prefs.getString('streak_last_day');
  if (last == today) return;

  final yesterday =
      DateFormat('yyyy-MM-dd').format(now.subtract(const Duration(days: 1)));
  int streak = prefs.getInt('streak_count') ?? 0;
  if (last == yesterday) {
    streak++;
  } else {
    streak = 1;
  }
  await prefs.setInt('streak_count', streak);
  await prefs.setString('streak_last_day', today);

  if (streak % 7 == 0) {
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: 50,
      reason: 'streak_bonus',
      timestamp: now.millisecondsSinceEpoch,
    ));
  }
}

Future<void> checkAchievements() async {
  final db = DatabaseHelper.instance;
  final tasks = await db.getTasks();
  final done = tasks.where((t) => t.status == 'done').toList();

  final prefs = await SharedPreferences.getInstance();
  final streak = prefs.getInt('streak_count') ?? 0;
  final points = await db.getPoints();

  if (done.isNotEmpty) await db.unlockAchievement('first_task');
  if (done.any((t) => t.category.startsWith('walk_'))) {
    await db.unlockAchievement('walk_first');
  }
  if (done.any((t) => t.category == 'chastity')) {
    await db.unlockAchievement('chastity_done');
  }
  if (done.where((t) => t.category == 'clean_home').length >= 10) {
    await db.unlockAchievement('clean_10');
  }
  if (done.where((t) => t.category == 'voice').length >= 50) {
    await db.unlockAchievement('voice_50');
  }
  if (streak >= 7) await db.unlockAchievement('daily_7');
  if (streak >= 30) await db.unlockAchievement('daily_30');
  if (points >= 1000) await db.unlockAchievement('points_1000');

  final doneCombos = done.where((t) => t.isCombo || t.kind == 'combo').toList();
  if (doneCombos.isNotEmpty) await db.unlockAchievement('first_combo');
  if (doneCombos.length >= 5) await db.unlockAchievement('combo_5');
  if (doneCombos.any((t) => t.slotCost >= 4)) {
    await db.unlockAchievement('combo_big');
  }

  if (done.any((t) => t.isBeltOrBg && t.lastCheckAt != null)) {
    await db.unlockAchievement('belt_check');
  }

  final reports = prefs.getInt('challeng_reports_count') ?? 0;
  if (reports >= 1) await db.unlockAchievement('first_report');
  if (reports >= 10) await db.unlockAchievement('challenger_10');
  if ((prefs.getInt('challeng_extreme_count') ?? 0) >= 1) {
    await db.unlockAchievement('extreme_report');
  }
  if ((prefs.getInt('challeng_body_count') ?? 0) >= 1) {
    await db.unlockAchievement('body_inscription');
  }
  if ((prefs.getInt('challeng_no_reroll_count') ?? 0) >= 5) {
    await db.unlockAchievement('no_rerolls_5');
  }
  if ((prefs.getInt('challeng_speed_count') ?? 0) >= 1) {
    await db.unlockAchievement('speedrunner');
  }
}
Future<bool> isNotificationPermissionGranted() async {
  try {
    final android = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    return true;
  } catch (_) {
    return false;
  }
}

Future<int> countScheduledPings() async {
  try {
    final pending = await _notif.pendingNotificationRequests();
    int count = 0;
    for (final p in pending) {
      if (p.id >= 100 && p.id < 110) count++;
    }
    return count;
  } catch (_) {
    return 0;
  }
}
