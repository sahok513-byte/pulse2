import 'top_toast.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import 'app_locale.dart';
import 'challeng_engine.dart';
import 'database.dart';
import 'duration_format.dart';
import 'models.dart';
import 'generator.dart';
import 'combo_engine.dart';
import 'hypno_engine.dart';
import 'hypno_screen.dart';
import 'language_picker_screen.dart';
import 'inventory_screen.dart';
import 'settings_screen.dart';
import 'task_detail_screen.dart';
import 'diary_screen.dart';
import 'rewards_screen.dart';
import 'pin_lock.dart';
import 'services.dart';
import 'custom_icons.dart';
import 'wardrobe_catalog.dart';
import 'icons/nav_icons.dart';
import 'icons/pulse_icons.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  for (final lang in ['ru', 'uk', 'en', 'de']) {
    await initializeDateFormatting(lang, null);
  }
  await AppLocale.instance.load();
  await initNotifications();
  runApp(const PulseApp());
}

class PulseApp extends StatefulWidget {
  const PulseApp({super.key});

  @override
  State<PulseApp> createState() => _PulseAppState();
}

class _PulseAppState extends State<PulseApp> {
  @override
  void initState() {
    super.initState();
    AppLocale.instance.addListener(_onLocaleChanged);
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppLocale.instance.removeListener(_onLocaleChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocale.instance;
    return MaterialApp(
      title: 'Pulse',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocale.supportedLocales,
      locale: loc.locale,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F0F13),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF9D4EDD),
          secondary: Color(0xFFC77DFF),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(foregroundColor: Colors.white),
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _pin;
  bool _unlocked = false;
  bool _loading = true;
  bool _needLang = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('app_pin');
    final lang = prefs.getString('app_lang');
    if (!mounted) return;
    setState(() {
      _pin = (pin != null && pin.isNotEmpty) ? pin : null;
      _needLang = (lang == null || lang.isEmpty);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_needLang) {
      return LanguagePickerScreen(
        onPicked: () => setState(() => _needLang = false),
      );
    }
    if (_pin != null && !_unlocked) {
      return PinLockScreen(
        pin: _pin!,
        onUnlocked: () => setState(() => _unlocked = true),
      );
    }
    return const MainScreen();
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const TodayScreen(),
    const DiaryScreen(),
    const InventoryScreen(),
    const RewardsScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    return Scaffold(
      body: SafeArea(child: _screens[_currentIndex]),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: const Color(0xFF16161A),
          indicatorColor: const Color(0xFF9D4EDD).withOpacity(0.3),
          height: 66,
          labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ),
        child: NavigationBar(
          backgroundColor: const Color(0xFF16161A),
          indicatorColor: const Color(0xFF9D4EDD).withOpacity(0.3),
          selectedIndex: _currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) =>
              setState(() => _currentIndex = index),
          destinations: [
            NavigationDestination(
              icon: NavIcon(NavIcons.today, size: 26, color: Colors.grey, glow: false), selectedIcon: const NavIcon(NavIcons.today, size: 26),
              label: t('Сегодня'),
            ),
            NavigationDestination(
              icon: NavIcon(NavIcons.diary, size: 26, color: Colors.grey, glow: false), selectedIcon: const NavIcon(NavIcons.diary, size: 26),
              label: t('Дневник'),
            ),
            NavigationDestination(
              icon: NavIcon(NavIcons.wardrobe, size: 26, color: Colors.grey, glow: false), selectedIcon: const NavIcon(NavIcons.wardrobe, size: 26),
              label: t('Гардероб'),
            ),
            NavigationDestination(
              icon: NavIcon(NavIcons.rewards, size: 26, color: Colors.grey, glow: false), selectedIcon: const NavIcon(NavIcons.rewards, size: 26),
              label: t('Награды'),
            ),
            NavigationDestination(
              icon: NavIcon(NavIcons.settings, size: 26, color: Colors.grey, glow: false), selectedIcon: const NavIcon(NavIcons.settings, size: 26),
              label: t('Настройки'),
            ),
          ],
        ),
      ),
    );
  }
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<TaskItem> _tasks = [];
  List<InventoryItem> _inventory = [];
  bool _isLoading = true;
  String? _error;
  final TaskGenerator _generator = TaskGenerator();
  Timer? _midnightTimer;
  Timer? _uiTicker;

  bool _isWorkMode = false;
  String _workMode = 'base';
  int _maxConcurrent = 5;
  Map<String, bool> _disabledCategories = {};
  int _totalPoints = 0;
  int _streak = 0;

  String _nextShiftText = '';
  String _sleepTimeText = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
    _uiTicker = Timer.periodic(const Duration(seconds: 30), (_) async {
      await _syncBeltFromDb();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _uiTicker?.cancel();
    super.dispose();
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int _toMin(String s) {
    final p = s.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  bool _isOnShiftAt(DateTime moment, List<ScheduleShift> shifts) {
    for (int i = 0; i <= 1; i++) {
      final d = moment.subtract(Duration(days: i));
      final ds = _fmtDate(d);
      ScheduleShift? s;
      for (final x in shifts) {
        if (x.date == ds) {
          s = x;
          break;
        }
      }
      if (s == null ||
          s.isDayOff ||
          s.shiftStart == null ||
          s.shiftEnd == null) {
        continue;
      }
      final sMin = _toMin(s.shiftStart!);
      final eMin = _toMin(s.shiftEnd!);
      final nMin = moment.hour * 60 + moment.minute;
      if (eMin >= sMin) {
        if (i == 0 && nMin >= sMin && nMin <= eMin) return true;
      } else {
        if (i == 0 && nMin >= sMin) return true;
        if (i == 1 && nMin <= eMin) return true;
      }
    }
    return false;
  }

  String _nextShiftLabel(DateTime now, List<ScheduleShift> shifts) {
    final t = AppLocale.instance;
    for (int i = 0; i <= 1; i++) {
      final d = now.subtract(Duration(days: i));
      final ds = _fmtDate(d);
      ScheduleShift? s;
      for (final x in shifts) {
        if (x.date == ds) {
          s = x;
          break;
        }
      }
      if (s == null ||
          s.isDayOff ||
          s.shiftStart == null ||
          s.shiftEnd == null) {
        continue;
      }
      final sMin = _toMin(s.shiftStart!);
      final eMin = _toMin(s.shiftEnd!);
      final nMin = now.hour * 60 + now.minute;
      bool active = false;
      if (eMin >= sMin) {
        active = i == 0 && nMin >= sMin && nMin <= eMin;
      } else {
        active = (i == 0 && nMin >= sMin) || (i == 1 && nMin <= eMin);
      }
      if (active) {
        final hh = (eMin ~/ 60).toString().padLeft(2, '0');
        final mm = (eMin % 60).toString().padLeft(2, '0');
        return t.tf('Сейчас: до {time}', {'time': '$hh:$mm'});
      }
    }
    for (int i = 0; i <= 7; i++) {
      final d = now.add(Duration(days: i));
      final ds = _fmtDate(d);
      ScheduleShift? s;
      for (final x in shifts) {
        if (x.date == ds) {
          s = x;
          break;
        }
      }
      if (s == null || s.isDayOff || s.shiftStart == null) continue;
      final sMin = _toMin(s.shiftStart!);
      final nMin = now.hour * 60 + now.minute;
      if (i == 0 && nMin >= sMin) continue;
      final hh = s.shiftStart!.substring(0, 5);
      if (i == 0) return t.tf('Сегодня: {time}', {'time': hh});
      if (i == 1) return t.tf('Завтра: {time}', {'time': hh});
      final dd = d.day.toString().padLeft(2, '0');
      final mm = d.month.toString().padLeft(2, '0');
      return t.tf('{date}: {time}', {'date': '$dd.$mm', 'time': hh});
    }
    return t.t('Выходной');
  }

  String _sleepLabel(
      DateTime now, List<ScheduleShift> shifts, int sleepHours, int prepMin) {
    final t = AppLocale.instance;
    String? nextStart;
    for (int i = 0; i <= 7; i++) {
      final d = now.add(Duration(days: i));
      final ds = _fmtDate(d);
      ScheduleShift? s;
      for (final x in shifts) {
        if (x.date == ds) {
          s = x;
          break;
        }
      }
      if (s == null || s.isDayOff || s.shiftStart == null) continue;
      final sMin = _toMin(s.shiftStart!);
      final nMin = now.hour * 60 + now.minute;
      if (i == 0 && nMin >= sMin) continue;
      nextStart = s.shiftStart;
      break;
    }
    if (nextStart == null) return '';
    final sMin = _toMin(nextStart);
    var wake = sMin - prepMin;
    if (wake < 0) wake += 1440;
    var sleep = wake - sleepHours * 60;
    while (sleep < 0) {
      sleep += 1440;
    }
    final hh = (sleep ~/ 60).toString().padLeft(2, '0');
    final mm = (sleep % 60).toString().padLeft(2, '0');
    final whh = (wake ~/ 60).toString().padLeft(2, '0');
    final wmm = (wake % 60).toString().padLeft(2, '0');
    return '${t.tf('Лечь: {time}', {'time': '$hh:$mm'})} · ${t.tf('Встать: {time}', {'time': '$whh:$wmm'})}';
  }

  Future<List<TaskItem>> _syncBelt(
      List<TaskItem> tasks, SharedPreferences prefs) async {
    final intervalMin = prefs.getInt('check_interval_min') ?? 1440;
    final intervalSec = intervalMin * 60;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final disabledList = prefs.getStringList('challeng_disabled_places');
    final disabledPlaces = disabledList != null
        ? disabledList.toSet()
        : ChallengEngine.defaultDisabledPlaces();
    final allowBody = prefs.getBool('challeng_body_inscription') ?? true;
    final allowFace = prefs.getBool('challeng_face') ?? false;
    final rng = Random();
    bool changed = false;
    bool missedTime = false;
    bool missedPenalty = false;

    for (final t in tasks) {
      if (!t.isBeltOrBg || t.id == null) continue;
      if (t.status != 'active' && t.status != 'paused') continue;
      final updates = <String, dynamic>{};

      if (t.checkIntervalSec != intervalSec) {
        updates['check_interval_sec'] = intervalSec;
        updates['check_condition'] = null;
        updates['check_deadline'] = null;
        updates['check_rerolls_left'] = ChallengEngine.maxRerolls;
        if (t.status == 'active') {
          updates['last_check_at'] = nowMs;
        }
      } else if (t.status == 'active') {
        if (t.checkOverdue) {
          if (rng.nextBool()) {
            await DatabaseHelper.instance.extendTask(t.id!, 86400, 0);
            missedTime = true;
          } else {
            await DatabaseHelper.instance.addPointsLog(PointsLog(
              taskId: t.id!,
              delta: -100,
              reason: 'check_missed',
              timestamp: nowMs,
            ));
            missedPenalty = true;
          }
          updates['check_condition'] = null;
          updates['check_deadline'] = null;
          updates['check_rerolls_left'] = ChallengEngine.maxRerolls;
          updates['last_check_at'] = nowMs;
          updates['missed_checks'] = (t.missedChecks ?? 0) + 1;
        } else if (t.beltCheckDue) {
          final inventory = await DatabaseHelper.instance.getItems();
          final cond = ChallengEngine.generate(
            disabledPlaces: disabledPlaces,
            allowBodyInscription: allowBody,
            allowFace: allowFace,
            inventory: inventory,
          );
          if (cond != null) {
            updates['check_condition'] = cond.toJson();
            updates['check_deadline'] = ChallengEngine.initialDeadline(nowMs);
            updates['check_rerolls_left'] = ChallengEngine.maxRerolls;
          }
        }
      }

      if (updates.isNotEmpty) {
        await DatabaseHelper.instance.updateTask(t.id!, updates);
        changed = true;
      }
    }

    if (changed) {
      final fresh = await DatabaseHelper.instance.getTasks();
      for (final t in fresh) {
        if (t.isBeltOrBg && t.id != null) {
          if (t.status == 'active' || t.status == 'paused') {
            await scheduleBeltCheckReminder(t);
          } else {
            await cancelBeltCheckReminder(t.id!);
          }
        }
      }
      if (missedTime || missedPenalty) {
        Future.delayed(Duration.zero, () {
          if (!mounted) return;
          if (missedTime) {
            showTopToast(
              context,
              AppLocale.instance.t('Пропущена проверка пояса: +24 ч носки'),
              icon: Icons.warning_amber,
            );
          }
          if (missedPenalty) {
            showTopToast(
              context,
              AppLocale.instance.t('Пропущена проверка пояса: −100 ⭐'),
              icon: Icons.warning_amber,
            );
          }
        });
      }
      return fresh;
    }
    return tasks;
  }

  Future<void> _syncBeltFromDb() async {
    final prefs = await SharedPreferences.getInstance();
    final tasks = await DatabaseHelper.instance.getTasks();
    final updated = await _syncBelt(tasks, prefs);
    _tasks = updated;
  }

  Future<void> _ensureDailyTasks(
    SharedPreferences prefs,
    String level,
    Map<String, bool> disabled,
  ) async {
    if (!(prefs.getBool('daily_enabled') ?? true)) return;
    final now = DateTime.now();
    final todayStr = _fmtDate(now);
    final lastDaily = prefs.getString('daily_date');
    if (lastDaily == todayStr) return;
    final dailies =
        _generator.generateDailyTasks(level: level, disabledCategories: disabled);
    for (final d in dailies) {
      await DatabaseHelper.instance.addTask(d);
    }
    await prefs.setString('daily_date', todayStr);
  }

  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(midnight.difference(now), () {
      _loadAll();
    });
  }

  Future<void> _loadAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final disabled = <String, bool>{};
      final disabledList = prefs.getStringList('disabled_task_types');
      if (disabledList != null) {
        for (final k in disabledList) {
          disabled[k] = true;
        }
      } else {
        final disabledStr = prefs.getString('disabled_categories') ?? '';
        if (disabledStr.isNotEmpty) {
          for (final k in disabledStr.split(',')) {
            if (k.isNotEmpty) disabled[k] = true;
          }
        }
      }

      final now = DateTime.now();
      final startOfToday = DateTime(now.year, now.month, now.day);
      final failRes = await DatabaseHelper.instance.failOverdue(
        startOfToday.millisecondsSinceEpoch,
        now.millisecondsSinceEpoch,
      );
      final failed = failRes['failed'] ?? 0;
      final autoDone = failRes['autoDone'] ?? 0;

      final level = prefs.getString('task_preset') ??
          prefs.getString('active_preset') ??
          'custom';
      await _ensureDailyTasks(prefs, level, disabled);

      List<TaskItem> tasks = await DatabaseHelper.instance.getTasks();
      tasks = await _syncBelt(tasks, prefs);

      for (final t in tasks) {
        if (t.isBeltOrBg && t.id != null) {
          if (t.status == 'active' || t.status == 'paused') {
            await scheduleBeltCheckReminder(t);
          } else {
            await cancelBeltCheckReminder(t.id!);
          }
        }
      }

      final inventory = await DatabaseHelper.instance.getItems();
      final points = await DatabaseHelper.instance.getPoints();
      final streak = prefs.getInt('streak_count') ?? 0;

      final shifts = await DatabaseHelper.instance.getSchedule();
      final currentlyAtWork = _isOnShiftAt(now, shifts);

      final nextShift = _nextShiftLabel(now, shifts);
      final sleepHours = prefs.getInt('sleep_hours') ?? 8;
      final prepMin = prefs.getInt('prep_minutes') ?? 60;
      final sleepTime = _sleepLabel(now, shifts, sleepHours, prepMin);

      await HomeWidget.saveWidgetData<String>('next_shift', nextShift);
      await HomeWidget.saveWidgetData<String>('sleep_time', sleepTime);
      await HomeWidget.updateWidget(androidName: 'PulseWidget');

      if (prefs.getBool('notif_enabled') ?? true) {
        await applyNotificationProfile();
        await scheduleDailyReminder(prefs.getInt('notif_hour') ?? 21);
        await scheduleRandomPings();
      }

      if (mounted) {
        setState(() {
          _tasks = tasks;
          _inventory = inventory;
          _totalPoints = points;
          _streak = streak;
          _disabledCategories = disabled;
          _isWorkMode = currentlyAtWork;
          _workMode = prefs.getString('work_mode_type') ?? 'base';
          _maxConcurrent = prefs.getInt('max_tasks') ?? 5;
          _nextShiftText = nextShift;
          _sleepTimeText = sleepTime;
          _isLoading = false;
          _error = null;
        });

        if (failed > 0 || autoDone > 0) {
          Future.delayed(Duration.zero, () {
            if (!mounted) return;
            showTopToast(
              context,
              AppLocale.instance.tf(
                  'Итоги ночи: провалено {failed}, зачтено автоматически {autoDone}',
                  {'failed': '$failed', 'autoDone': '$autoDone'}),
              icon: Icons.nights_stay_outlined,
            );
          });
        }
      }

      await checkAchievements();
      _scheduleMidnight();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error =
              AppLocale.instance.tf('Ошибка загрузки: {error}', {'error': '$e'});
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _generateNewTask() async {
    final prefs = await SharedPreferences.getInstance();
    final freedomUntil = prefs.getInt('freedom_until') ?? 0;
    if (freedomUntil > DateTime.now().millisecondsSinceEpoch) {
      if (!mounted) return;
      final until = DateFormat('HH:mm')
          .format(DateTime.fromMillisecondsSinceEpoch(freedomUntil));
      showTopToast(
        context,
        AppLocale.instance.tf('Свобода активна до {until} — новые задания не выдаются', {'until': until}),
        icon: Icons.nights_stay,
      );
      return;
    }

    final dailyLimit = prefs.getInt('daily_limit') ?? 100;
    final now = DateTime.now();
    final todayStr = _fmtDate(now);
    final earnedToday = await DatabaseHelper.instance
        .getPointsForDate(todayStr, excludeDaily: true);
    final bool limitReached = earnedToday >= dailyLimit;

    final forceRare = prefs.getBool('force_rare') ?? false;
    final level = prefs.getString('task_preset') ??
        prefs.getString('active_preset') ??
        'custom';
    final hypnoDurationMin =
        prefs.getInt('hypno_duration_min') ?? HypnoEngine.defaultDurationMin;

    final result = _generator.generateTask(
      activeTasks: _tasks,
      inventory: _inventory,
      isWorkMode: _isWorkMode,
      workMode: _workMode,
      maxConcurrent: _maxConcurrent,
      disabledCategories: _disabledCategories,
      forceRare: forceRare,
      level: level,
      hypnoDurationMin: hypnoDurationMin,
    );

    if (result == null) {
      if (!mounted) return;
      showTopToast(
        context,
        AppLocale.instance.t('Нет доступных заданий (все слоты заняты или категории отключены)'),
        icon: Icons.block,
      );
      return;
    }

    if (result.combo == null &&
        result.extendTaskId == null &&
        result.newTask != null &&
        limitReached) {
      if (!mounted) return;
      showTopToast(
        context,
        AppLocale.instance.tf(
            'Дневной лимит баллов достигнут ({earned}/{limit}). Продолжишь завтра.',
            {'earned': '$earnedToday', 'limit': '$dailyLimit'}),
        icon: Icons.star_outline,
      );
      return;
    }

    if (forceRare) {
      await prefs.setBool('force_rare', false);
    }

    if (result.combo != null) {
      final combo = result.combo!;
      if (combo.mergeTaskId != null) {
        final data = <String, dynamic>{
          'title': combo.title,
          'kind': 'combo',
          'combo_key': combo.key,
          'combo_members': combo.members.join(','),
          'slot_cost': combo.slotCost,
          'reward': combo.reward,
          'penalty': combo.penalty,
          'bpm': combo.bpm,
        };
        if (combo.durationSec > 0) {
          data['duration_sec'] = combo.durationSec;
          data['subtitle'] = ComboEngine.formatDuration(combo.durationSec);
        }
        await DatabaseHelper.instance.updateTask(combo.mergeTaskId!, data);
      }
      for (final delId in combo.idsToDelete) {
        await DatabaseHelper.instance.deleteTask(delId);
      }
      if (mounted) {
        showTopToast(
          context,
          result.message ??
              AppLocale.instance.tf('Комбо собрано: {title}', {'title': combo.title}),
          icon: Icons.auto_awesome,
        );
      }
    } else if (result.extendTaskId != null) {
      await DatabaseHelper.instance
          .extendTask(result.extendTaskId!, result.addSec, result.addReward);
      if (mounted) {
        showTopToast(
          context,
          result.message ?? AppLocale.instance.t('Задание продлено'),
          icon: Icons.all_inclusive,
        );
      }
    } else if (result.newTask != null) {
      await DatabaseHelper.instance.addTask(result.newTask!);
    }
    _loadAll();
  }

  void _openTaskDetail(TaskItem task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
    _loadAll();
  }

  Future<void> _openHypno(TaskItem task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HypnoScreen(task: task)),
    );
    _loadAll();
  }

  String _taskIconKey(TaskItem task, InventoryItem linkedItem) {
    if (task.itemId != null &&
        linkedItem.subtype.isNotEmpty &&
        linkedItem.subtype != 'other') {
      return linkedItem.subtype;
    }
    switch (task.category) {
      case 'dildo_anal':
      case 'dildo_oral':
        return 'dildo';
      case 'walk_plug':
        return 'plug';
      case 'walk_heels':
        return 'heels';
      case 'walk_skirt':
        return 'skirt';
      case 'walk_lingerie':
        return 'lingerie';
      case 'walk_collar':
        return 'collar';
      case 'walk_breast_forms':
        return 'breast_forms';
      case 'walk_costume':
        return 'costume_maid';
      case 'clean_home':
        return 'clean_home';
      case 'restraint':
        return 'rope';
      default:
        return task.category.isNotEmpty ? task.category : 'other';
    }
  }

  bool _isToday(int? ts) {
    if (ts == null) return false;
    final now = DateTime.now();
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  bool _hasActiveBelt() {
    for (final t in _tasks) {
      if (t.isBeltOrBg && (t.status == 'active' || t.status == 'paused')) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);
    final dateStr =
        DateFormat('EEEE, d MMMM', AppLocale.instance.lang).format(now);

    TaskItem? beltCheck;
    for (final tsk in _tasks) {
      if (tsk.isBeltOrBg &&
          tsk.status == 'active' &&
          (tsk.beltCheckDue ||
              (tsk.checkCondition != null && tsk.checkCondition!.isNotEmpty))) {
        beltCheck = tsk;
        break;
      }
    }

    TaskItem? hypnoTask;
    for (final tsk in _tasks) {
      if (tsk.isHypno &&
          (tsk.status == 'planned' ||
              tsk.status == 'active' ||
              tsk.status == 'paused')) {
        hypnoTask = tsk;
        break;
      }
    }
    final Set<int> hypnoMemberIds =
        hypnoTask != null ? hypnoTask.hypnoMemberIds.toSet() : <int>{};

    final dailyActiveRaw = _tasks
        .where((tsk) =>
            tsk.kind == 'daily' &&
            (tsk.status == 'planned' ||
                tsk.status == 'active' ||
                tsk.status == 'paused') &&
            !(tsk.id != null && hypnoMemberIds.contains(tsk.id)))
        .toList();
    final Map<String, TaskItem> dailyByCat = {};
    for (final tsk in dailyActiveRaw) {
      dailyByCat[tsk.category] = tsk;
    }
    final dailyActive = dailyByCat.values.toList();

    final active = _tasks
        .where((tsk) =>
            (tsk.status == 'active' || tsk.status == 'paused') &&
            tsk.kind != 'daily' &&
            !tsk.isHypno &&
            !(tsk.id != null && hypnoMemberIds.contains(tsk.id)))
        .toList()
      ..sort((a, b) {
        final ab = a.isBeltOrBg ? 0 : 1;
        final bb = b.isBeltOrBg ? 0 : 1;
        return ab.compareTo(bb);
      });

    final planned = _tasks
        .where((tsk) =>
            tsk.status == 'planned' &&
            tsk.kind != 'daily' &&
            !tsk.isHypno &&
            !(tsk.id != null && hypnoMemberIds.contains(tsk.id)))
        .toList();

    final doneToday = _tasks
        .where((tsk) =>
            tsk.status == 'done' &&
            (_isToday(tsk.createdAt) || _isToday(tsk.startedAt)))
        .toList();
    final failedToday = _tasks
        .where((tsk) =>
            tsk.status == 'stopped' &&
            (_isToday(tsk.createdAt) || _isToday(tsk.startedAt)))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: _error == null
          ? FloatingActionButton(
              onPressed: _generateNewTask,
              backgroundColor: const Color(0xFF9D4EDD),
              foregroundColor: Colors.white,
              child: const Icon(Icons.casino),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAll,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              t('Сегодня'),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                dateStr,
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16161A),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    timeStr,
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w300,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                  Text(
                                    _isWorkMode
                                        ? t('На работе')
                                        : t('Свободное время'),
                                    style: TextStyle(
                                      color: _isWorkMode
                                          ? Colors.orangeAccent
                                          : Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _nextShiftText,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13,
                                    ),
                                  ),
                                  if (_sleepTimeText.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      _sleepTimeText,
                                      style: const TextStyle(
                                        color: Color(0xFFC77DFF),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.6,
                          children: [
                            _buildStatCube(
                              Icons.star,
                              '$_totalPoints',
                              t('Баллы'),
                              const Color(0xFFC77DFF),
                            ),
                            _buildStatCube(
                              Icons.local_fire_department,
                              '$_streak',
                              t('Стрик'),
                              const Color(0xFFFF7A59),
                            ),
                            _buildStatCube(
                              Icons.layers,
                              '${active.length + planned.length}/$_maxConcurrent',
                              t('Активно'),
                              const Color(0xFF9D4EDD),
                            ),
                            _buildStatCube(
                              Icons.inventory,
                              '${_inventory.length}',
                              t('Предметов'),
                              const Color(0xFFC77DFF),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        if (beltCheck != null) ...[
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2A1A3A),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFC77DFF),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF9D4EDD)
                                      .withOpacity(0.35),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: Colors.amberAccent,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      t('Проверка пояса'),
                                      style: const TextStyle(
                                        color: Color(0xFFC77DFF),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  ChallengEngine.describe(
                                      beltCheck.checkCondition),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => _openTaskDetail(beltCheck!),
                                    icon: const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 16,
                                      color: Color(0xFFC77DFF),
                                    ),
                                    label: Text(
                                      t('Открыть'),
                                      style: const TextStyle(
                                        color: Color(0xFFC77DFF),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        if (hypnoTask != null) ...[
                          Text(
                            t('ОСОБЫЕ'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFC77DFF),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildHypnoCard(hypnoTask),
                          const SizedBox(height: 20),
                        ],
                        if (dailyActive.isNotEmpty) ...[
                          Text(
                            t('Ежедневные'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...dailyActive.map((tsk) => _buildTaskCard(tsk)),
                          const SizedBox(height: 20),
                        ],
                        if (active.isNotEmpty) ...[
                          Text(
                            t('В процессе'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...active.map((tsk) => _buildTaskCard(tsk)),
                          const SizedBox(height: 20),
                        ],
                        if (planned.isNotEmpty) ...[
                          Text(
                            t('Запланировано'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...planned.map((tsk) => _buildTaskCard(tsk)),
                          const SizedBox(height: 20),
                        ],
                        if (doneToday.isNotEmpty) ...[
                          Text(
                            t('Выполнено'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...doneToday.map((tsk) => _buildTaskCard(tsk)),
                          const SizedBox(height: 20),
                        ],
                        if (failedToday.isNotEmpty) ...[
                          Text(
                            t('Провалено'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...failedToday.map((tsk) => _buildTaskCard(tsk)),
                        ],
                        if (_tasks.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Center(
                              child: Text(
                                t('Пусто. Нажми на кубик, чтобы сгенерировать задание.'),
                                style: const TextStyle(color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildHypnoCard(TaskItem hypno) {
    final t = AppLocale.instance.t;
    final memberIds = hypno.hypnoMemberIds;
    final members = <TaskItem>[];
    for (final id in memberIds) {
      for (final tsk in _tasks) {
        if (tsk.id == id) {
          members.add(tsk);
          break;
        }
      }
    }
    final hSec = hypno.hypnoDurationSec ?? hypno.durationSec ?? 0;
    final durText = hSec > 0 ? HypnoEngine.formatDuration(hSec) : '—';
    final isActive = hypno.status == 'active';
    final belt = _hasActiveBelt();

    return GestureDetector(
      onTap: () => _openHypno(hypno),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1226),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFC77DFF),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9D4EDD).withOpacity(0.35),
              blurRadius: 18,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.blur_on, color: Color(0xFFC77DFF), size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    hypno.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  durText,
                  style: const TextStyle(
                    color: Color(0xFFC77DFF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              isActive
                  ? t('Идёт погружение — нажми, чтобы открыть')
                  : t('Нажми, чтобы настроить и начать'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            if (members.isEmpty && !belt)
              Text(
                t('Пока пусто — добавь таски перед стартом'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              )
            else ...[
              Text(
                t('В гипнозе:'),
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFE0C3FC),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              if (belt)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline,
                          size: 14, color: Color(0xFFC77DFF)),
                      const SizedBox(width: 6),
                      Text(
                        t('Пояс верности'),
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFFE0C3FC)),
                      ),
                    ],
                  ),
                ),
              ...members.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.circle,
                            size: 6, color: Color(0xFFC77DFF)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatCube(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTaskTrailing(TaskItem task, bool isActive, bool isDone) {
    if (isDone) {
      return const Icon(Icons.check_circle, color: Colors.green, size: 28);
    }
    if (task.isFailed) {
      return const Icon(Icons.cancel, color: Colors.redAccent, size: 28);
    }
    if (isActive && task.isTimed) {
      final isPaused = task.status == 'paused';
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaused ? Icons.pause_circle_outline : Icons.timer_outlined,
            color: isPaused ? Colors.orangeAccent : const Color(0xFF9D4EDD),
            size: 20,
          ),
          const SizedBox(height: 2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 76),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatDurationRu(task.remaining, compact: true),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isPaused
                      ? Colors.orangeAccent
                      : const Color(0xFFC77DFF),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Icon(
      isActive ? Icons.play_circle : Icons.radio_button_unchecked,
      color: isActive ? const Color(0xFF9D4EDD) : Colors.grey,
      size: 28,
    );
  }

  Widget _buildTaskCard(TaskItem task) {
    final t = AppLocale.instance.t;
    final isActive = task.status == 'active' || task.status == 'paused';
    final isDone = task.status == 'done';
    final isFailed = task.status == 'stopped';

    final linkedItem = _inventory.firstWhere(
      (i) => i.id == task.itemId,
      orElse: () => InventoryItem(name: '', category: '', zone: ''),
    );
    final hasPhoto =
        linkedItem.photoPath != null && File(linkedItem.photoPath!).existsSync();

    final borderColor = isFailed
        ? Colors.redAccent
        : isActive
            ? const Color(0xFF9D4EDD)
            : isDone
                ? Colors.green.withOpacity(0.3)
                : null;

    return GestureDetector(
      onTap: () => _openTaskDetail(task),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(15),
          border: borderColor != null
              ? Border.all(color: borderColor, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            hasPhoto
                ? Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: FileImage(File(linkedItem.photoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                : linkedItem.id != null
                    ? PulseIcon(
                        WardrobeCatalog.iconForItem(linkedItem),
                        size: 44,
                      )
                    : getIconForSubtype(_taskIconKey(task, linkedItem), size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (task.isCombo) ...[
                        const Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: Color(0xFFC77DFF),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            decoration:
                                isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? Colors.grey : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    task.subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  if (task.isBeltOrBg &&
                      task.status == 'active' &&
                      task.checkCondition != null &&
                      task.checkCondition!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        t('Требуется фото-отчёт'),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (task.finisherText != null)
                    Text(
                      '→ ${task.finisherText}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFC77DFF),
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.add_circle_outline,
                        size: 13,
                        color: Colors.greenAccent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '+${task.reward}',
                        style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.remove_circle_outline,
                        size: 13,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '−${task.penalty}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 11,
                        ),
                      ),
                      if (task.effectiveBpm != null) ...[
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.flash_on,
                          size: 13,
                          color: Color(0xFF9D4EDD),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          AppLocale.instance
                              .tf('{n}/мин', {'n': '${task.effectiveBpm}'}),
                          style: const TextStyle(
                            color: Color(0xFF9D4EDD),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            _buildTaskTrailing(task, isActive, isDone),
          ],
        ),
      ),
    );
  }
}
