import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import 'database.dart';
import 'models.dart';

final FlutterLocalNotificationsPlugin _notif =
FlutterLocalNotificationsPlugin();

/// Инициализация уведомлений: таймзона + плагин.
/// Разрешение здесь НЕ запрашиваем — иначе на Android 13+ диалог не покажется.
Future<void> initNotifications() async {
  tzdata.initializeTimeZones();

  // Ставим локальную таймзону по текущему смещению устройства.
  // (Без пакета flutter_timezone — минимально достаточный fallback.)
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
  } catch (_) {
    // не блокируем запуск приложения, если плагин не поднялся
  }
}

/// Ежедневное напоминание в заданный час (повторяется само).
/// Вызывать можно из UI — здесь же покажется системный диалог разрешения,
/// если его ещё нет.
Future<void> scheduleDailyReminder(int hour) async {
  // 1. Проверяем/запрашиваем разрешение (Activity уже активна)
  try {
    final android = _notif.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final enabled = await android.areNotificationsEnabled() ?? false;
      if (!enabled) {
        final granted =
            await android.requestNotificationsPermission() ?? false;
        if (!granted) return; // пользователь отказал — тихо выходим
      }
    }
  } catch (_) {
    return;
  }

  // 2. Отменяем прошлое напоминание с этим ID, ставим новое
  await _notif.cancel(0);

  final now = DateTime.now();
  var next = DateTime(now.year, now.month, now.day, hour, 0);
  if (!next.isAfter(now)) next = next.add(const Duration(days: 1));

  await _notif.zonedSchedule(
    0,
    'Pulse',
    'Проверь задания: ночью невыполненные станут проваленными',
    tz.TZDateTime.from(next, tz.local),
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'pulse_daily',
        'Напоминания',
        channelDescription: 'Вечерняя проверка заданий',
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

Future<void> cancelNotifications() async {
  await _notif.cancelAll();
}

/// Стрик: день засчитывается, если выполнено хотя бы одно задание.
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

/// Проверка и разблокировка ачивок. Вызывается при загрузке «Сегодня».
Future<void> checkAchievements() async {
  final db = DatabaseHelper.instance;
  final tasks = await db.getTasks();
  final done = tasks.where((t) => t.status == 'done').toList();
  if (done.isEmpty) return;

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
}