import 'top_toast.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database.dart';
import 'models.dart';
import 'generator.dart';
import 'combo_engine.dart';
import 'app_locale.dart';
import 'services.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _points = 0;
  int _freedomUntil = 0;
  bool _isLoading = true;
  final TaskGenerator _generator = TaskGenerator();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await checkAchievements();
    final prefs = await SharedPreferences.getInstance();
    final pts = await DatabaseHelper.instance.getPoints();
    if (!mounted) return;
    setState(() {
      _points = pts;
      _freedomUntil = prefs.getInt('freedom_until') ?? 0;
      _isLoading = false;
    });
  }

  bool get _freedomActive =>
      _freedomUntil > DateTime.now().millisecondsSinceEpoch;

  String _freedomLeft() {
    final left = _freedomUntil - DateTime.now().millisecondsSinceEpoch;
    if (left <= 0) return AppLocale.instance.tf('{n} мин', {'n': '0'});
    final h = left ~/ 3600000;
    final m = (left % 3600000) ~/ 60000;
    return AppLocale.instance.tf('{h} ч {m} мин', {'h': '$h', 'm': '$m'});
  }

  Future<bool> _confirm(String title, int price) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF16161A),
            title: Text(title),
            content: Text(AppLocale.instance
                .tf('Списать {n} баллов?', {'n': '$price'})),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(AppLocale.instance.t('Отмена'),
                    style: const TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9D4EDD),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppLocale.instance.t('Купить')),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _snack(String text) {
    showTopToast(context, text, icon: Icons.card_giftcard);
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int _toMin(String s) {
    final p = s.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  Future<bool> _isAtWorkNow(SharedPreferences prefs) async {
    if (!(prefs.getBool('work_mode') ?? true)) return false;
    final now = DateTime.now();
    final shifts = await DatabaseHelper.instance.getSchedule();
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
      if (eMin >= sMin) {
        if (i == 0 && nMin >= sMin && nMin <= eMin) return true;
      } else {
        if (i == 0 && nMin >= sMin) return true;
        if (i == 1 && nMin <= eMin) return true;
      }
    }
    return false;
  }

  Future<void> _buyReroll() async {
    final tasks = await DatabaseHelper.instance.getTasks();
    final planned =
        tasks.where((t) => t.status == 'planned' && t.kind != 'daily').toList();
    if (planned.isEmpty) {
      _snack(AppLocale.instance.t('Нет запланированных заданий для переброса'));
      return;
    }
    final target = planned.first;

    final prefs = await SharedPreferences.getInstance();
    final inventory = await DatabaseHelper.instance.getItems();
    final disabledStr = prefs.getString('disabled_categories') ?? '';
    final disabled = <String, bool>{};
    if (disabledStr.isNotEmpty) {
      for (final k in disabledStr.split(',')) {
        if (k.isNotEmpty) disabled[k] = true;
      }
    }
    final atWork = await _isAtWorkNow(prefs);
    final activeForGen = tasks.where((t) => t.id != target.id).toList();
    final forceRare = prefs.getBool('force_rare') ?? false;

    final result = _generator.generateTask(
      activeTasks: activeForGen,
      inventory: inventory,
      isWorkMode: atWork,
      workMode: prefs.getString('work_mode_type') ?? 'base',
      maxConcurrent: prefs.getInt('max_tasks') ?? 5,
      disabledCategories: disabled,
      forceRare: forceRare,
      level: prefs.getString('active_preset') ?? 'custom',
    );
    if (result == null) {
      _snack(AppLocale.instance
          .t('Перебросить не получилось: нет доступных заданий'));
      return;
    }
    if (_points < 30) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '30', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Переброс задания'), 30)) return;

    if (forceRare) {
      await prefs.setBool('force_rare', false);
    }

    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -30,
      reason: 'spend_reroll',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));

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
      if (target.id != null) {
        await DatabaseHelper.instance.deleteTask(target.id!);
      }
      _snack(AppLocale.instance
          .tf('Переброс собрал комбо: {title}', {'title': combo.title}));
    } else if (result.extendTaskId != null) {
      await DatabaseHelper.instance
          .extendTask(result.extendTaskId!, result.addSec, result.addReward);
      _snack(AppLocale.instance.tf(
          'Переброс превратился в продление: {message}',
          {'message': result.message ?? ''}));
    } else if (result.newTask != null) {
      final m = result.newTask!.toMap();
      m.remove('id');
      await DatabaseHelper.instance.updateTask(target.id!, m);
      _snack(AppLocale.instance.t('Задание заменено'));
    }
    _load();
  }

  Future<void> _buySkip() async {
    final tasks = await DatabaseHelper.instance.getTasks();
    final planned =
        tasks.where((t) => t.status == 'planned' && t.kind != 'daily').toList();
    if (planned.isEmpty) {
      _snack(AppLocale.instance.t('Нет запланированных заданий'));
      return;
    }
    final target = planned.first;
    if (_points < 50) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '50', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Отмена без штрафа'), 50)) {
      return;
    }

    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: target.id ?? 0,
      delta: -50,
      reason: 'spend_skip',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    await DatabaseHelper.instance.updateTaskStatus(target.id!, 'stopped');
    _snack(AppLocale.instance.t('Задание отменено без штрафа'));
    _load();
  }

  Future<void> _buyRare() async {
    if (_points < 100) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '100', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Редкое задание'), 100)) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('force_rare', true);
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -100,
      reason: 'spend_rare',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance
        .t('Следующее сгенерированное задание будет редким'));
    _load();
  }

  Future<void> _buyFreezeStreak() async {
    if (_points < 50) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '50', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Заморозка стрика'), 50)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('freeze_streak', true);
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -50,
      reason: 'spend_freeze_streak',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance.t('Заморозка стрика активирована'));
    _load();
  }

  Future<void> _buyDailySkip() async {
    if (_points < 40) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '40', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Пропуск ежедневки'), 40)) return;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = _fmtDate(now);
    await prefs.setString('daily_skip', today);
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -40,
      reason: 'spend_daily_skip',
      timestamp: now.millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance.t('Ежедневные задания пропущены на сегодня'));
    _load();
  }

  Future<void> _buyRefundPenalty() async {
    if (_points < 60) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '60', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Снятие штрафа'), 60)) return;
    final logs = await DatabaseHelper.instance.getPointsLog();
    PointsLog? negative;
    for (final log in logs.reversed) {
      if (log.delta < 0) {
        negative = log;
        break;
      }
    }
    if (negative != null) {
      await DatabaseHelper.instance.addPointsLog(PointsLog(
        taskId: negative.taskId,
        delta: -negative.delta,
        reason: 'refund',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ));
    }
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -60,
      reason: 'spend_refund',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    _snack(negative == null
        ? AppLocale.instance.t('Отрицательных записей нет')
        : AppLocale.instance.t('Штраф снят'));
    _load();
  }

  Future<void> _buyExtraSlot() async {
    if (_points < 75) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '75', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Дополнительный слот'), 75)) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final base = prefs.getInt('base_max_tasks') ?? prefs.getInt('max_tasks') ?? 5;
    await prefs.setInt('base_max_tasks', base);
    await prefs.setInt('extra_slot_until', midnight.millisecondsSinceEpoch);
    await prefs.setInt('max_tasks', base + 1);
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -75,
      reason: 'spend_extra_slot',
      timestamp: now.millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance.t('Дополнительный слот активен до полуночи'));
    _load();
  }

  Future<void> _buyFreedom(int hours, int price, String label) async {
    if (_freedomActive) {
      _snack(AppLocale.instance.tf('Свобода уже активна (осталось {time})',
          {'time': _freedomLeft()}));
      return;
    }
    if (_points < price) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '$price', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(label, price)) return;

    final prefs = await SharedPreferences.getInstance();
    final until = DateTime.now()
        .add(Duration(hours: hours))
        .millisecondsSinceEpoch;
    await prefs.setInt('freedom_until', until);
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: 0,
      delta: -price,
      reason: 'spend_freedom',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance.tf('{label} активировано', {'label': label}));
    _load();
  }

  Future<void> _buyCheckReroll() async {
    final tasks = await DatabaseHelper.instance.getTasks();
    TaskItem? belt;
    for (final t in tasks) {
      if (t.isBeltOrBg && (t.status == 'active' || t.status == 'paused')) {
        belt = t;
        break;
      }
    }
    if (belt == null || belt.id == null) {
      _snack(AppLocale.instance.t('Активный пояс не найден'));
      return;
    }
    if ((belt.checkRerollsLeft ?? 0) >= 3) {
      _snack(AppLocale.instance.t('У пояса уже максимум рероллов'));
      return;
    }
    if (_points < 40) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '40', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Сброс реролов проверки'), 40)) {
      return;
    }

    await DatabaseHelper.instance.updateTask(belt.id!, {
      'check_rerolls_left': 3,
    });
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: belt.id!,
      delta: -40,
      reason: 'spend_check_reroll',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    _snack(AppLocale.instance.t('Рероллы проверки восстановлены (3)'));
    _load();
  }

  Future<void> _buyCheckDelay() async {
    final tasks = await DatabaseHelper.instance.getTasks();
    TaskItem? belt;
    for (final t in tasks) {
      if (t.isBeltOrBg && (t.status == 'active' || t.status == 'paused')) {
        belt = t;
        break;
      }
    }
    if (belt == null || belt.id == null) {
      _snack(AppLocale.instance.t('Активный пояс не найден'));
      return;
    }
    if (_points < 60) {
      _snack(AppLocale.instance.tf(
          'Не хватает баллов: нужно {price}, есть {points}',
          {'price': '60', 'points': '$_points'}));
      return;
    }
    if (!await _confirm(AppLocale.instance.t('Отсрочка проверки пояса'), 60)) {
      return;
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final base = belt.checkDeadline ?? nowMs;
    final newDeadline = base + 12 * 3600 * 1000;
    await DatabaseHelper.instance.updateTask(belt.id!, {
      'check_deadline': newDeadline,
    });
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: belt.id!,
      delta: -60,
      reason: 'spend_check_delay',
      timestamp: nowMs,
    ));
    _snack(AppLocale.instance.t('Дедлайн фото-отчёта сдвинут на 12 часов'));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(AppLocale.instance.t('Награды'),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16161A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Color(0xFFC77DFF), size: 32),
                      const SizedBox(width: 12),
                      Text('$_points',
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Text(AppLocale.instance.t('баллов'),
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                ),
                if (_freedomActive)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9D4EDD).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.beach_access, color: Color(0xFFC77DFF)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            AppLocale.instance.tf(
                                'Свобода ещё {time} — новые задания не выдаются',
                                {'time': _freedomLeft()}),
                            style: const TextStyle(color: Color(0xFFC77DFF)),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),
                _buildRewardCard(Icons.casino, 'Переброс задания',
                    'Заменить последнее запланированное задание новым', 30, _buyReroll),
                _buildRewardCard(Icons.block, 'Отмена без штрафа',
                    'Убрать запланированное задание, штраф не списывается', 50, _buySkip),
                _buildRewardCard(Icons.auto_awesome, 'Редкое задание',
                    'Следующее задание будет редким (×1.5 баллов)', 100, _buyRare),
                _buildRewardCard(Icons.nights_stay, 'Вечер свободы',
                    '12 часов без новых заданий', 150,
                    () =>
                        _buyFreedom(12, 150, AppLocale.instance.t('Вечер свободы'))),
                _buildRewardCard(Icons.beach_access, 'День свободы',
                    '24 часа без новых заданий', 400,
                    () => _buyFreedom(24, 400, AppLocale.instance.t('День свободы'))),
                _buildRewardCard(Icons.ac_unit, 'Заморозка стрика',
                    'Защищает стрик от сброса', 50, _buyFreezeStreak),
                _buildRewardCard(Icons.skip_next, 'Пропуск ежедневки',
                    'Ежедневные задания на сегодня не генерируются', 40,
                    _buyDailySkip),
                _buildRewardCard(Icons.money_off, 'Снятие штрафа',
                    'Возвращает последнюю отрицательную запись', 60,
                    _buyRefundPenalty),
                _buildRewardCard(Icons.refresh, 'Сброс реролов проверки',
                    'Восстановить 3 реролла условия для активного пояса', 40,
                    _buyCheckReroll),
                _buildRewardCard(Icons.schedule, 'Отсрочка проверки пояса',
                    'Сдвинуть дедлайн фото-отчёта на 12 часов', 60,
                    _buyCheckDelay),
                _buildRewardCard(Icons.add_box, 'Дополнительный слот',
                    'Добавляет слот до полуночи', 75, _buyExtraSlot),
                const SizedBox(height: 40),
              ],
            ),
    );
  }

  Widget _buildRewardCard(IconData icon, String title, String desc,
      int price, Future<void> Function() onTap) {
    final affordable = _points >= price;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: affordable
                ? const Color(0xFF9D4EDD).withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: affordable ? const Color(0xFFC77DFF) : Colors.grey,
                size: 28),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocale.instance.t(title),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(AppLocale.instance.t(desc),
                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: affordable
                    ? const Color(0xFF9D4EDD).withValues(alpha: 0.3)
                    : Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.star,
                      size: 14,
                      color: affordable ? const Color(0xFFC77DFF) : Colors.grey),
                  const SizedBox(width: 4),
                  Text('$price',
                      style: TextStyle(
                        color: affordable ? const Color(0xFFC77DFF) : Colors.grey,
                        fontWeight: FontWeight.bold,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
