import 'top_toast.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import 'challeng_engine.dart';
import 'database.dart';
import 'duration_format.dart';
import 'models.dart';
import 'generator.dart';
import 'combo_engine.dart';
import 'hypno_engine.dart';
import 'hypno_screen.dart';
import 'inventory_screen.dart';
import 'settings_screen.dart';
import 'task_detail_screen.dart';
import 'diary_screen.dart';
import 'rewards_screen.dart';
import 'pin_lock.dart';
import 'services.dart';
import 'custom_icons.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru', null);
  await initNotifications();
  runApp(const PulseApp());
}

class PulseApp extends StatelessWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pulse',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru', 'RU'),
        Locale('en', 'US'),
      ],
      locale: const Locale('ru', 'RU'),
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('app_pin');
    if (!mounted) return;
    setState(() {
      _pin = (pin != null && pin.isNotEmpty) ? pin : null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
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
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today),
              label: 'Сегодня',
            ),
            NavigationDestination(
              icon: Icon(Icons.book_outlined),
              selectedIcon: Icon(Icons.book),
              label: 'Дневник',
            ),
            NavigationDestination(
              icon: Icon(Icons.checkroom_outlined),
              selectedIcon: Icon(Icons.checkroom),
              label: 'Гардероб',
            ),
            NavigationDestination(
              icon: Icon(Icons.redeem_outlined),
              selectedIcon: Icon(Icons.redeem),
              label: 'Награды',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Настройки',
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

  String _nextShiftText = 'Завтра: —';
  String _sleepTimeText = 'Спать до: —';

  @override
  void initState() {
    super.initState();
    _loadAll();
    _uiTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _uiTicker?.cancel();
    super.dispose();
  }

  Future<void> _ensureDailyTasks(
    SharedPreferences prefs,
    String level,
    Map<String, bool> disabled,
  ) async {
    if (!(prefs.getBool('daily_enabled') ?? true)) return;
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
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
      final intervalMin = prefs.getInt('check_interval_min') ?? 1440;
      final intervalSec = intervalMin * 60;
      bool beltUpdated = false;
      for (final t in tasks) {
        if (t.isBeltOrBg &&
            (t.status == 'active' || t.status == 'paused') &&
            t.checkIntervalSec == null &&
            t.id != null) {
          final base = t.startedAt ?? now.millisecondsSinceEpoch;
          await DatabaseHelper.instance.updateTask(t.id!, {
            'check_interval_sec': intervalSec,
            'last_check_at': base,
            'check_deadline': base + intervalSec * 1000,
            'check_condition': 'Подтверди, что пояс на тебе',
            'check_rerolls_left': 3,
          });
          beltUpdated = true;
        }
      }
      if (beltUpdated) {
        tasks = await DatabaseHelper.instance.getTasks();
      }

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

      final todayStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final shifts = await DatabaseHelper.instance.getSchedule();
      final todayShift = shifts.firstWhere(
        (s) => s.date == todayStr,
        orElse: () => ScheduleShift(date: todayStr, isDayOff: true),
      );

      bool currentlyAtWork = false;
      final workModeEnabled = prefs.getBool('work_mode') ?? true;
      if (workModeEnabled &&
          !todayShift.isDayOff &&
          todayShift.shiftStart != null &&
          todayShift.shiftEnd != null) {
        final startParts = todayShift.shiftStart!.split(':');
        final endParts = todayShift.shiftEnd!.split(':');
        final startMin = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
        final endMin = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
        final nowMin = now.hour * 60 + now.minute;
        if (endMin >= startMin) {
          currentlyAtWork = nowMin >= startMin && nowMin <= endMin;
        } else {
          currentlyAtWork = nowMin >= startMin || nowMin <= endMin;
        }
      }

      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowStr =
          '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
      final tomorrowShift = shifts.firstWhere(
        (s) => s.date == tomorrowStr,
        orElse: () => ScheduleShift(date: tomorrowStr, isDayOff: true),
      );

      String nextShift = 'Выходной';
      String sleepTime = '—';

      if (!tomorrowShift.isDayOff && tomorrowShift.shiftStart != null) {
        nextShift = 'смена ${tomorrowShift.shiftStart!.substring(0, 5)}';
        final sleepHours = prefs.getInt('sleep_hours') ?? 8;
        final prepMin = prefs.getInt('prep_minutes') ?? 60;
        final startParts = tomorrowShift.shiftStart!.split(':');
        final startMin = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
        var wake = startMin - prepMin;
        if (wake < 0) wake += 1440;
        var sleepMin = ((wake - sleepHours * 60) % 1440 + 1440) % 1440;
        sleepTime =
            '${(sleepMin ~/ 60).toString().padLeft(2, '0')}:${(sleepMin % 60).toString().padLeft(2, '0')}';
      }

      await HomeWidget.saveWidgetData<String>('next_shift', nextShift);
      await HomeWidget.saveWidgetData<String>('sleep_time', sleepTime);
      await HomeWidget.updateWidget(androidName: 'PulseWidget');

      if (prefs.getBool('notif_enabled') ?? true) {
        await scheduleDailyReminder(prefs.getInt('notif_hour') ?? 21);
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
          _nextShiftText = 'Завтра: $nextShift';
          _sleepTimeText = 'Спать до: $sleepTime';
          _isLoading = false;
          _error = null;
        });

        if (failed > 0 || autoDone > 0) {
          Future.delayed(Duration.zero, () {
            if (!mounted) return;
            showTopToast(
              context,
              'Итоги ночи: провалено $failed, зачтено автоматически $autoDone',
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
          _error = e.toString();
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
        'Свобода активна до $until — новые задания не выдаются',
        icon: Icons.nights_stay,
      );
      return;
    }

    final dailyLimit = prefs.getInt('daily_limit') ?? 100;
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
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
        'Нет доступных заданий (все слоты заняты или категории отключены)',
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
        'Дневной лимит баллов достигнут ($earnedToday/$dailyLimit). Продолжишь завтра.',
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
          result.message ?? combo.message,
          icon: Icons.auto_awesome,
        );
      }
    } else if (result.extendTaskId != null) {
      await DatabaseHelper.instance
          .extendTask(result.extendTaskId!, result.addSec, result.addReward);
      if (mounted) {
        showTopToast(
          context,
          result.message ?? 'Задание продлено',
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
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(now);
    final dateStr = DateFormat('EEEE, d MMMM', 'ru').format(now);

    TaskItem? beltCheck;
    for (final t in _tasks) {
      if (t.isBeltOrBg &&
          t.status == 'active' &&
          (t.beltCheckDue ||
              (t.checkCondition != null && t.checkCondition!.isNotEmpty))) {
        beltCheck = t;
        break;
      }
    }

    TaskItem? hypnoTask;
    for (final t in _tasks) {
      if (t.isHypno &&
          (t.status == 'planned' ||
              t.status == 'active' ||
              t.status == 'paused')) {
        hypnoTask = t;
        break;
      }
    }
    final Set<int> hypnoMemberIds =
        hypnoTask != null ? hypnoTask.hypnoMemberIds.toSet() : <int>{};

    final dailyActiveRaw = _tasks
        .where((t) =>
            t.kind == 'daily' &&
            (t.status == 'planned' ||
                t.status == 'active' ||
                t.status == 'paused') &&
            !(t.id != null && hypnoMemberIds.contains(t.id)))
        .toList();
    final Map<String, TaskItem> dailyByCat = {};
    for (final t in dailyActiveRaw) {
      dailyByCat[t.category] = t;
    }
    final dailyActive = dailyByCat.values.toList();

    final active = _tasks
        .where((t) =>
            (t.status == 'active' || t.status == 'paused') &&
            t.kind != 'daily' &&
            !t.isHypno &&
            !(t.id != null && hypnoMemberIds.contains(t.id)))
        .toList()
      ..sort((a, b) {
        final ab = a.isBeltOrBg ? 0 : 1;
        final bb = b.isBeltOrBg ? 0 : 1;
        return ab.compareTo(bb);
      });

    final planned = _tasks
        .where((t) =>
            t.status == 'planned' &&
            t.kind != 'daily' &&
            !t.isHypno &&
            !(t.id != null && hypnoMemberIds.contains(t.id)))
        .toList();

    final doneToday = _tasks
        .where((t) =>
            t.status == 'done' &&
            (_isToday(t.createdAt) || _isToday(t.startedAt)))
        .toList();
    final failedToday = _tasks
        .where((t) =>
            t.status == 'stopped' &&
            (_isToday(t.createdAt) || _isToday(t.startedAt)))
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
                      'Ошибка загрузки:\n$_error',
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
                            const Text(
                              'Сегодня',
                              style: TextStyle(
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
                                        ? 'На работе'
                                        : 'Свободное время',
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
                                  const SizedBox(height: 4),
                                  Text(
                                    _sleepTimeText,
                                    style: const TextStyle(
                                      color: Color(0xFFC77DFF),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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
                              'Баллы',
                              const Color(0xFFC77DFF),
                            ),
                            _buildStatCube(
                              Icons.local_fire_department,
                              '$_streak',
                              'Стрик',
                              const Color(0xFFFF7A59),
                            ),
                            _buildStatCube(
                              Icons.layers,
                              '${active.length + planned.length}/$_maxConcurrent',
                              'Активно',
                              const Color(0xFF9D4EDD),
                            ),
                            _buildStatCube(
                              Icons.inventory,
                              '${_inventory.length}',
                              'Предметов',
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
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.warning_amber_rounded,
                                      color: Colors.amberAccent,
                                      size: 22,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Проверка пояса',
                                      style: TextStyle(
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
                                    label: const Text(
                                      'Открыть',
                                      style: TextStyle(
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
                          const Text(
                            'ОСОБЫЕ',
                            style: TextStyle(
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
                          const Text(
                            'Ежедневные',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...dailyActive.map((t) => _buildTaskCard(t)),
                          const SizedBox(height: 20),
                        ],
                        if (active.isNotEmpty) ...[
                          const Text(
                            'В процессе',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...active.map((t) => _buildTaskCard(t)),
                          const SizedBox(height: 20),
                        ],
                        if (planned.isNotEmpty) ...[
                          const Text(
                            'Запланировано',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...planned.map((t) => _buildTaskCard(t)),
                          const SizedBox(height: 20),
                        ],
                        if (doneToday.isNotEmpty) ...[
                          const Text(
                            'Выполнено',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...doneToday.map((t) => _buildTaskCard(t)),
                          const SizedBox(height: 20),
                        ],
                        if (failedToday.isNotEmpty) ...[
                          const Text(
                            'Провалено',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...failedToday.map((t) => _buildTaskCard(t)),
                        ],
                        if (_tasks.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(
                              child: Text(
                                'Пусто. Нажми на кубик, чтобы сгенерировать задание.',
                                style: TextStyle(color: Colors.grey),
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
    final memberIds = hypno.hypnoMemberIds;
    final members = <TaskItem>[];
    for (final id in memberIds) {
      for (final t in _tasks) {
        if (t.id == id) {
          members.add(t);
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
                  ? 'Идёт погружение — нажми, чтобы открыть'
                  : 'Нажми, чтобы настроить и начать',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 10),
            if (members.isEmpty && !belt)
              const Text(
                'Пока пусто — добавь таски перед стартом',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              )
            else ...[
              const Text(
                'В гипнозе:',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFFE0C3FC),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              if (belt)
                const Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline,
                          size: 14, color: Color(0xFFC77DFF)),
                      SizedBox(width: 6),
                      Text(
                        'Пояс верности',
                        style: TextStyle(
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
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Text(
                        'Требуется фото-отчёт',
                        style: TextStyle(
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
                          '${task.effectiveBpm}/мин',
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