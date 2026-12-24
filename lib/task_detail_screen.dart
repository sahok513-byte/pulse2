import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'challeng_engine.dart';
import 'app_locale.dart';
import 'database.dart';
import 'duration_format.dart';
import 'models.dart';
import 'services.dart';
import 'top_toast.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskItem task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TaskItem _task;
  Timer? _timer;
  Timer? _pacerTimer;
  int _elapsedSec = 0;
  bool _isPaused = false;
  bool _safetyChecked = false;
  bool _showSafetyCheckbox = true;
  int _totalPoints = 0;
  InventoryItem? _linkedItem;
  bool _pacerFlash = false;
  int _pacerTicks = 0;
  bool _picking = false;
  bool _beltBusy = false;
  final math.Random _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _loadData();
    _restoreProgress();
    Future.microtask(_tickBeltCheck);
  }

  String _fmtCountdown(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _restoreProgress() {
    if (_task.startedAt == null) return;
    if (_task.status != 'active' && _task.status != 'paused') return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    int elapsed;
    if (_task.status == 'paused' && _task.pausedAt != null) {
      elapsed = ((_task.pausedAt! - _task.startedAt!) / 1000).round() -
          (_task.pausedTotalSec ?? 0);
    } else {
      elapsed = ((nowMs - _task.startedAt!) / 1000).round() -
          (_task.pausedTotalSec ?? 0);
    }
    _elapsedSec = elapsed < 0 ? 0 : elapsed;
    _isPaused = _task.status == 'paused';
    if (_task.status == 'active') {
      _startTimer();
      _startPacer();
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final pts = await DatabaseHelper.instance.getPoints();
    InventoryItem? item;
    if (_task.itemId != null) {
      final inventory = await DatabaseHelper.instance.getItems();
      try {
        item = inventory.firstWhere((i) => i.id == _task.itemId);
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        _totalPoints = pts;
        _linkedItem = item;
        _showSafetyCheckbox = prefs.getBool('safety_checkbox') ?? true;
        if (!_showSafetyCheckbox) _safetyChecked = true;
      });
    }
    Future.microtask(_tickBeltCheck);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) {
        setState(() => _elapsedSec++);
        _tickBeltCheck();
      }
    });
  }

  void _startPacer() {
    _pacerTimer?.cancel();
    final bpm = _task.effectiveBpm;
    if (bpm == null) return;
    if (_task.status != 'active' || _isPaused) return;
    final intervalMs = (60000 / bpm).round();
    _pacerTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      if (_task.status != 'active' || _isPaused) return;
      setState(() {
        _pacerFlash = !_pacerFlash;
        _pacerTicks++;
      });
    });
  }

  void _stopPacer() {
    _pacerTimer?.cancel();
    _pacerTimer = null;
    _pacerFlash = false;
  }

  void _openPacer() {
    final bpm = _task.effectiveBpm;
    if (bpm == null) return;
    if (!mounted) return;
    final sec = _task.remaining.inSeconds;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PacerScreen(
          bpm: bpm,
          durationSec: sec > 0 ? sec : 60,
          isTest: false,
        ),
      ),
    );
  }

  bool get _canComplete {
    final d = _task.durationSec;
    if (d == null || d == 0) return true;
    return _elapsedSec >= d;
  }

  TaskItem _copyTask({
    String? status,
    int? startedAt,
    int? pausedTotalSec,
    int? pausedAt,
    int? lastCheckAt,
    String? lastCheckPhoto,
    int? checkIntervalSec,
    int? missedChecks,
    String? checkCondition,
    bool clearCheckCondition = false,
    int? checkDeadline,
    bool clearCheckDeadline = false,
    int? checkRerollsLeft,
  }) {
    return TaskItem(
      id: _task.id,
      title: _task.title,
      subtitle: _task.subtitle,
      zone: _task.zone,
      slot: _task.slot,
      status: status ?? _task.status,
      reward: _task.reward,
      penalty: _task.penalty,
      intensity: _task.intensity,
      itemId: _task.itemId,
      durationSec: _task.durationSec,
      startedAt: startedAt ?? _task.startedAt,
      pausedTotalSec: pausedTotalSec ?? _task.pausedTotalSec,
      pausedAt: pausedAt,
      bpm: _task.bpm,
      finisherText: _task.finisherText,
      kind: _task.kind,
      hint: _task.hint,
      category: _task.category,
      createdAt: _task.createdAt,
      lastCheckAt: lastCheckAt ?? _task.lastCheckAt,
      lastCheckPhoto: lastCheckPhoto ?? _task.lastCheckPhoto,
      checkIntervalSec: checkIntervalSec ?? _task.checkIntervalSec,
      missedChecks: missedChecks ?? _task.missedChecks,
      checkCondition: clearCheckCondition
          ? null
          : (checkCondition ?? _task.checkCondition),
      checkDeadline: clearCheckDeadline
          ? null
          : (checkDeadline ?? _task.checkDeadline),
      checkRerollsLeft: checkRerollsLeft ?? _task.checkRerollsLeft,
      comboKey: _task.comboKey,
      comboMembers: _task.comboMembers,
      slotCost: _task.slotCost,
    );
  }

  Future<void> _generateCondition() async {
    if (_beltBusy) return;
    if (!_task.isBeltOrBg || _task.status != 'active' || _task.id == null) {
      return;
    }
    if (!_task.beltCheckDue) return;
    _beltBusy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final disabledList = prefs.getStringList('challeng_disabled_places');
      final disabledPlaces = disabledList != null
          ? disabledList.toSet()
          : ChallengEngine.defaultDisabledPlaces();
      final allowBody = prefs.getBool('challeng_body_inscription') ?? true;
      final allowFace = prefs.getBool('challeng_face') ?? false;
      final inventory = await DatabaseHelper.instance.getItems();
      final cond = ChallengEngine.generate(
        disabledPlaces: disabledPlaces,
        allowBodyInscription: allowBody,
        allowFace: allowFace,
        inventory: inventory,
      );
      if (cond == null) return;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final deadline = ChallengEngine.initialDeadline(nowMs);
      final json = cond.toJson();
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'check_condition': json,
        'check_deadline': deadline,
        'check_rerolls_left': ChallengEngine.maxRerolls,
      });
      if (mounted) {
        setState(() {
          _task = _copyTask(
            checkCondition: json,
            checkDeadline: deadline,
            checkRerollsLeft: ChallengEngine.maxRerolls,
          );
        });
        await scheduleBeltCheckReminder(_task);
        showTopToast(
          context,
          AppLocale.instance
              .tf('Новый отчёт: {text}', {'text': cond.toText()}),
          icon: Icons.camera_alt_outlined,
        );
      }
    } finally {
      _beltBusy = false;
    }
  }

  Future<void> _resolveOverdueCheck() async {
    if (_beltBusy) return;
    if (!_task.isBeltOrBg || _task.status != 'active' || _task.id == null) {
      return;
    }
    if (!_task.checkOverdue) return;
    _beltBusy = true;
    try {
      if (_rng.nextBool()) {
        await DatabaseHelper.instance.extendTask(_task.id!, 86400, 0);
        if (mounted) {
          showTopToast(
            context,
            AppLocale.instance.t('Пропущена проверка пояса: +24 ч носки'),
            icon: Icons.warning_amber,
          );
        }
      } else {
        await DatabaseHelper.instance.addPointsLog(PointsLog(
          taskId: _task.id!,
          delta: -100,
          reason: 'check_missed',
          timestamp: DateTime.now().millisecondsSinceEpoch,
        ));
        if (mounted) {
          showTopToast(
            context,
            AppLocale.instance.t('Пропущена проверка пояса: −100 ⭐'),
            icon: Icons.warning_amber,
          );
        }
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final newMissed = (_task.missedChecks ?? 0) + 1;
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'check_condition': null,
        'check_deadline': null,
        'check_rerolls_left': ChallengEngine.maxRerolls,
        'last_check_at': nowMs,
        'missed_checks': newMissed,
      });
      if (mounted) {
        setState(() {
          _task = _copyTask(
            clearCheckCondition: true,
            clearCheckDeadline: true,
            checkRerollsLeft: ChallengEngine.maxRerolls,
            lastCheckAt: nowMs,
            missedChecks: newMissed,
          );
        });
        await scheduleBeltCheckReminder(_task);
      }
    } finally {
      _beltBusy = false;
    }
  }

  Future<void> _tickBeltCheck() async {
    if (!_task.isBeltOrBg || _task.status != 'active' || _task.id == null) {
      return;
    }
    if (_beltBusy) return;
    if (_task.beltCheckDue) {
      await _generateCondition();
    } else if (_task.checkOverdue) {
      await _resolveOverdueCheck();
    }
  }

  Future<void> _startTask() async {
    final prefs = await SharedPreferences.getInstance();
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    final intervalMin = prefs.getInt('check_interval_min') ?? 1440;
    final intervalSec = intervalMin * 60;
    Map<String, dynamic> upd = {
      'status': 'active',
      'started_at': startedAt,
      'paused_total_sec': 0,
      'paused_at': null,
    };
    if (_task.isBeltOrBg) {
      upd['check_interval_sec'] = intervalSec;
      upd['last_check_at'] = startedAt;
      upd['check_deadline'] = null;
      upd['check_condition'] = null;
      upd['check_rerolls_left'] = ChallengEngine.maxRerolls;
    }
    await DatabaseHelper.instance.updateTask(_task.id!, upd);
    setState(() {
      _task = _copyTask(
        status: 'active',
        startedAt: startedAt,
        pausedTotalSec: 0,
        pausedAt: null,
        lastCheckAt: _task.isBeltOrBg ? startedAt : _task.lastCheckAt,
        checkIntervalSec:
            _task.isBeltOrBg ? intervalSec : _task.checkIntervalSec,
        clearCheckCondition: _task.isBeltOrBg,
        clearCheckDeadline: _task.isBeltOrBg,
        checkRerollsLeft: _task.isBeltOrBg
            ? ChallengEngine.maxRerolls
            : _task.checkRerollsLeft,
      );
      _elapsedSec = 0;
      _isPaused = false;
      _pacerTicks = 0;
      _pacerFlash = false;
    });
    if (_task.isBeltOrBg) {
      await scheduleBeltCheckReminder(_task);
    }
    _startTimer();
    _startPacer();
    Future.microtask(_tickBeltCheck);
    if (mounted) _openPacer();
  }

  Future<void> _pauseTask() async {
    if (_isPaused) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final pauseStart = _task.pausedAt ?? nowMs;
      final newPausedTotal = (_task.pausedTotalSec ?? 0) +
          ((nowMs - pauseStart) / 1000).round();
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'status': 'active',
        'paused_total_sec': newPausedTotal,
        'paused_at': null,
      });
      if (mounted) {
        setState(() {
          _task = _copyTask(
            status: 'active',
            pausedTotalSec: newPausedTotal,
            pausedAt: null,
          );
          _isPaused = false;
        });
        _startTimer();
        _startPacer();
        _openPacer();
      }
    } else {
      _timer?.cancel();
      _stopPacer();
      final pausedAt = DateTime.now().millisecondsSinceEpoch;
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'status': 'paused',
        'paused_at': pausedAt,
      });
      if (mounted) {
        setState(() {
          _task = _copyTask(status: 'paused', pausedAt: pausedAt);
          _isPaused = true;
        });
      }
    }
  }

  void _stopTask() async {
    _timer?.cancel();
    _stopPacer();
    await _resolveOverdueCheck();
    if (_task.isBeltOrBg && _task.id != null) {
      await cancelBeltCheckReminder(_task.id!);
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'check_condition': null,
        'check_deadline': null,
      });
    }
    final progress = _task.durationSec != null && _task.durationSec! > 0
        ? (_elapsedSec / _task.durationSec!).clamp(0.0, 1.0)
        : 0.0;
    final penalty = (_task.penalty * (1 - progress)).round();
    await DatabaseHelper.instance.updateTaskStatus(_task.id!, 'stopped');
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: _task.id!,
      delta: -penalty,
      reason: 'stopped',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    if (mounted) {
      showTopToast(
        context,
        AppLocale.instance.tf('Задание остановлено. Штраф: −{penalty} ⭐',
            {'penalty': '$penalty'}),
        icon: Icons.stop_circle_outlined,
      );
      Navigator.pop(context);
    }
  }

  void _completeTask() async {
    _timer?.cancel();
    _stopPacer();
    await _resolveOverdueCheck();

    final allTasks = await DatabaseHelper.instance.getTasks();
    final bool beltActive = _task.isBeltOrBg ||
        allTasks.any((t) =>
            t.isBeltOrBg &&
            (t.status == 'active' || t.status == 'paused') &&
            t.id != _task.id);

    int finalReward = _task.reward;
    int bonus = 0;
    if (beltActive) {
      bonus = (finalReward * 0.25).round();
      finalReward += bonus;
    }

    await DatabaseHelper.instance.updateTaskStatus(_task.id!, 'done');
    if (_task.isBeltOrBg && _task.id != null) {
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'check_condition': null,
        'check_deadline': null,
      });
      await cancelBeltCheckReminder(_task.id!);
    }
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: _task.id!,
      delta: finalReward,
      reason: _task.kind == 'daily' ? 'daily' : 'done',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    await updateStreak();
    await checkAchievements();

    if (mounted) {
      showTopToast(
        context,
        bonus > 0
            ? AppLocale.instance.tf(
                'Задание выполнено! +{reward} ⭐ (+{bonus} за пояс)',
                {'reward': '$finalReward', 'bonus': '$bonus'})
            : AppLocale.instance.tf(
                'Задание выполнено! +{reward} ⭐',
                {'reward': '$finalReward'}),
        icon: Icons.check_circle_outline,
      );
      Navigator.pop(context);
    }
  }

  Future<void> _pickCheckPhoto() async {
    if (_picking || _task.id == null) return;
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (picked == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final checksDir = Directory('${dir.path}/checks');
      if (!await checksDir.exists()) {
        await checksDir.create(recursive: true);
      }
      final savedPath =
          '${checksDir.path}/check_${_task.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(picked.path).copy(savedPath);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final wasChallenge = _task.isChallengCondition;
      if (wasChallenge) {
        final condData = _task.checkConditionData;
        final extreme = condData?['extreme'] == true;
        final on = condData?['inscription_on']?.toString();
        final bodyInscription = on == 'body' || on == 'ass';
        final rerollsLeft = _task.checkRerollsLeft ?? ChallengEngine.maxRerolls;
        final rerollsUsed = ChallengEngine.maxRerolls - rerollsLeft;
        final deadline = _task.checkDeadline;
        final isSpeed = deadline != null &&
            (deadline - nowMs) > 0 &&
            (deadline - nowMs) <= 5 * 60 * 1000;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('challeng_reports_count',
            (prefs.getInt('challeng_reports_count') ?? 0) + 1);
        if (extreme) {
          await prefs.setInt('challeng_extreme_count',
              (prefs.getInt('challeng_extreme_count') ?? 0) + 1);
        }
        if (bodyInscription) {
          await prefs.setInt('challeng_body_count',
              (prefs.getInt('challeng_body_count') ?? 0) + 1);
        }
        if (rerollsUsed == 0) {
          await prefs.setInt('challeng_no_reroll_count',
              (prefs.getInt('challeng_no_reroll_count') ?? 0) + 1);
        }
        if (isSpeed) {
          await prefs.setInt('challeng_speed_count',
              (prefs.getInt('challeng_speed_count') ?? 0) + 1);
        }
      }
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'last_check_at': nowMs,
        'last_check_photo': savedPath,
        'check_condition': null,
        'check_deadline': null,
        'check_rerolls_left': ChallengEngine.maxRerolls,
        'missed_checks': 0,
      });
      if (wasChallenge) {
        await DatabaseHelper.instance.addPointsLog(PointsLog(
          taskId: _task.id!,
          delta: 25,
          reason: 'challeng_report',
          timestamp: nowMs,
        ));
      }
      if (mounted) {
        setState(() {
          _task = _copyTask(
            lastCheckAt: nowMs,
            lastCheckPhoto: savedPath,
            clearCheckCondition: true,
            clearCheckDeadline: true,
            checkRerollsLeft: ChallengEngine.maxRerolls,
            missedChecks: 0,
          );
        });
        await scheduleBeltCheckReminder(_task);
        await DatabaseHelper.instance.unlockAchievement('belt_check');
        await checkAchievements();
        showTopToast(
          context,
          wasChallenge
              ? AppLocale.instance.t('Отчёт принят! +25 ⭐')
              : AppLocale.instance.t('Отчёт принят'),
          icon: Icons.check_circle_outline,
        );
      }
    } catch (_) {
      if (mounted) {
        showTopToast(
          context,
          AppLocale.instance.t('Не удалось сделать фото'),
          icon: Icons.error_outline,
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _rerollCheck() async {
    if (_task.id == null) return;
    final left = _task.checkRerollsLeft ?? 0;
    if (left <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final disabledList = prefs.getStringList('challeng_disabled_places');
    final disabledPlaces = disabledList != null
        ? disabledList.toSet()
        : ChallengEngine.defaultDisabledPlaces();
    final allowBody = prefs.getBool('challeng_body_inscription') ?? true;
    final allowFace = prefs.getBool('challeng_face') ?? false;
    final inventory = await DatabaseHelper.instance.getItems();
    final cond = ChallengEngine.generate(
      disabledPlaces: disabledPlaces,
      allowBodyInscription: allowBody,
      allowFace: allowFace,
      inventory: inventory,
    );
    if (cond == null) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final currentDeadline =
        _task.checkDeadline ?? ChallengEngine.initialDeadline(nowMs);
    final newDeadline = ChallengEngine.rerollDeadline(currentDeadline, nowMs);
    final newLeft = left - 1;
    final json = cond.toJson();
    await DatabaseHelper.instance.updateTask(_task.id!, {
      'check_condition': json,
      'check_deadline': newDeadline,
      'check_rerolls_left': newLeft,
    });
    if (mounted) {
      setState(() {
        _task = _copyTask(
          checkCondition: json,
          checkDeadline: newDeadline,
          checkRerollsLeft: newLeft,
        );
      });
      await scheduleBeltCheckReminder(_task);
      showTopToast(
        context,
        AppLocale.instance
            .tf('Новое условие: {text}', {'text': cond.toText()}),
        icon: Icons.casino,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pacerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalDuration = _task.durationSec ?? 0;
    final progress = totalDuration > 0
        ? (_elapsedSec / totalDuration).clamp(0.0, 1.0)
        : 0.0;
    final remaining = totalDuration > 0
        ? (totalDuration - _elapsedSec).clamp(0, totalDuration)
        : 0;
    final completeLabel = _canComplete
        ? AppLocale.instance.t('✓ Выполнено')
        : '⏳ ${formatDurationRu(Duration(seconds: remaining), compact: true)}';
    final effectiveBpm = _task.effectiveBpm;
    final bool pacerActive =
        effectiveBpm != null && _task.status == 'active' && !_isPaused;
    final Color bgColor = (pacerActive && _pacerFlash)
        ? const Color(0xFF7B2CBF)
        : const Color(0xFF0F0F13);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(_task.title, style: const TextStyle(fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_task.kind == 'daily')
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF9D4EDD).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocale.instance.t('Ежедневное занятие'),
                  style: const TextStyle(
                    color: Color(0xFFC77DFF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (_task.isCombo)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFC77DFF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppLocale.instance.tf(
                      'Комбо: {key} · слотов: {n}', {
                    'key': '${_task.comboKey}',
                    'n': '${_task.slotCost}',
                  }),
                  style: const TextStyle(
                    color: Color(0xFFE0C3FC),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (_linkedItem != null &&
                _linkedItem!.photoPath != null &&
                File(_linkedItem!.photoPath!).existsSync())
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.file(
                    File(_linkedItem!.photoPath!),
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            Text(
              _task.subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 16),
            ),
            if (_task.hint != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF9D4EDD).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb,
                        color: Color(0xFFC77DFF), size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _task.hint!,
                        style: const TextStyle(
                          color: Color(0xFFE0C3FC),
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_task.isBeltOrBg &&
                _task.status == 'active' &&
                _task.checkCondition != null &&
                _task.checkCondition!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Builder(builder: (context) {
                final overdue = _task.checkOverdue;
                final deadline = _task.checkDeadline;
                final nowMs = DateTime.now().millisecondsSinceEpoch;
                int? remainingSec;
                if (deadline != null) {
                  final diff = deadline - nowMs;
                  remainingSec = diff > 0 ? (diff / 1000).ceil() : 0;
                }
                final condData = _task.checkConditionData;
                final extreme =
                    condData != null && condData['extreme'] == true;
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: overdue
                        ? const Color(0xFF2A1414)
                        : const Color(0xFF16161A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: overdue
                          ? Colors.redAccent.withValues(alpha: 0.7)
                          : const Color(0xFF9D4EDD).withValues(alpha: 0.7),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            overdue
                                ? Icons.warning_amber_rounded
                                : Icons.camera_alt_outlined,
                            color: overdue
                                ? Colors.redAccent
                                : const Color(0xFFC77DFF),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              overdue
                                  ? AppLocale.instance
                                      .t('Требуется фото-подтверждение')
                                  : AppLocale.instance.t('Фото-отчёт по поясу'),
                              style: TextStyle(
                                color: overdue
                                    ? Colors.redAccent
                                    : const Color(0xFFC77DFF),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (remainingSec != null && !overdue)
                            Text(
                              _fmtCountdown(remainingSec),
                              style: const TextStyle(
                                color: Color(0xFFC77DFF),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ChallengEngine.describe(_task.checkCondition),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                      if (extreme)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppLocale.instance
                                .t('⚠ Экстремальное место — оцени риски'),
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      if (deadline != null && overdue)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppLocale.instance.tf('Дедлайн прошёл: {time}', {
                              'time': DateFormat('HH:mm dd.MM').format(
                                  DateTime.fromMillisecondsSinceEpoch(deadline)),
                            }),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _picking ? null : _pickCheckPhoto,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: Text(AppLocale.instance.t('Подтвердить фото')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9D4EDD),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: (_task.checkRerollsLeft ?? 0) > 0
                            ? _rerollCheck
                            : null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC77DFF),
                          side: const BorderSide(color: Color(0xFF9D4EDD)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          AppLocale.instance.tf('Другое условие ({n})',
                              {'n': '${_task.checkRerollsLeft ?? 0}'}),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: const Color(0xFF16161A),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatDurationRu(Duration(seconds: _elapsedSec)),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  if (totalDuration > 0) ...[
                    const SizedBox(height: 10),
                    Text(
                      AppLocale.instance.tf('Осталось: {time}', {
                        'time': formatDurationRu(Duration(seconds: remaining)),
                      }),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 15),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF9D4EDD)),
                      ),
                    ),
                    if (_task.isTimed) ...[
                      const SizedBox(height: 10),
                      Text(
                        AppLocale.instance.tf('Планово до: {time}', {
                          'time': DateFormat('dd.MM.yyyy HH:mm').format(
                              DateTime.fromMillisecondsSinceEpoch(_task
                                      .startedAt! +
                                  (_task.durationSec! +
                                          (_task.pausedTotalSec ?? 0)) *
                                      1000)),
                        }),
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ],
                  if (effectiveBpm != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      AppLocale.instance.tf(
                          'Ритм: {bpm}/мин · Тактов: {ticks}',
                          {'bpm': '$effectiveBpm', 'ticks': '$_pacerTicks'}),
                      style: const TextStyle(
                        color: Color(0xFFC77DFF),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPointsBox(AppLocale.instance.t('Выполнение'),
                    '+${_task.reward}', Colors.greenAccent),
                _buildPointsBox(AppLocale.instance.t('Провал'),
                    '−${_task.penalty}', Colors.redAccent),
                _buildPointsBox(AppLocale.instance.t('Баланс'), '$_totalPoints',
                    const Color(0xFFC77DFF)),
              ],
            ),
            const SizedBox(height: 20),
            if (_task.finisherText != null)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF9D4EDD).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFFC77DFF)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _task.finisherText!,
                        style: const TextStyle(color: Color(0xFFC77DFF)),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (_task.status == 'planned') ...[
              if (effectiveBpm != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.timer),
                    label: Text(AppLocale.instance
                        .t('Тест ритма (60 сек, бесплатно)')),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF9D4EDD)),
                      foregroundColor: const Color(0xFFC77DFF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PacerScreen(
                            bpm: effectiveBpm,
                            durationSec: 60,
                            isTest: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_showSafetyCheckbox)
                CheckboxListTile(
                  title: Text(
                    AppLocale.instance
                        .t('Я останавливаюсь немедленно при боли или дискомфорте'),
                  ),
                  value: _safetyChecked,
                  activeColor: const Color(0xFF9D4EDD),
                  onChanged: (v) => setState(() => _safetyChecked = v!),
                ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _safetyChecked
                        ? const Color(0xFF9D4EDD)
                        : Colors.grey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _safetyChecked ? _startTask : null,
                  child: Text(
                    AppLocale.instance.t('▶ Начать задание'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ] else if (_task.status == 'active') ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9D4EDD),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _pauseTask,
                      child: Text(_isPaused
                          ? AppLocale.instance.t('▶ Продолжить')
                          : AppLocale.instance.t('⏸ Пауза')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _canComplete ? Colors.green : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _canComplete ? _completeTask : null,
                      child: Text(completeLabel),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _stopTask,
                  child: Text(AppLocale.instance.t('⏹ Стоп (штраф)')),
                ),
              ),
            ] else if (_task.status == 'paused') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9D4EDD),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _pauseTask,
                  child: Text(
                    AppLocale.instance.t('▶ Продолжить'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _canComplete ? Colors.green : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _canComplete ? _completeTask : null,
                      child: Text(completeLabel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: _stopTask,
                      child: Text(AppLocale.instance.t('⏹ Стоп')),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (!_canComplete && totalDuration > 0 && _task.status != 'planned')
              Center(
                child: Text(
                  AppLocale.instance.t(
                      'Досрочное завершение отключено: дождись таймера, поставь на паузу или останови со штрафом'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            if (effectiveBpm != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.flash_on),
                  label: Text(AppLocale.instance.tf(
                      'Открыть ритмовод ({bpm}/мин)',
                      {'bpm': '$effectiveBpm'})),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF9D4EDD)),
                    foregroundColor: const Color(0xFFC77DFF),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PacerScreen(
                          bpm: effectiveBpm,
                          durationSec: totalDuration > 0 ? remaining : 60,
                          isTest: false,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPointsBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 11),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _PacerWord {
  final String text;
  final double angle;
  final AnimationController controller;
  final Animation<double> animation;

  _PacerWord({
    required this.text,
    required this.angle,
    required this.controller,
    required this.animation,
  });
}

class PacerScreen extends StatefulWidget {
  final int bpm;
  final int durationSec;
  final bool isTest;

  const PacerScreen({
    super.key,
    required this.bpm,
    required this.durationSec,
    this.isTest = false,
  });

  @override
  State<PacerScreen> createState() => _PacerScreenState();
}

class _PacerScreenState extends State<PacerScreen> with TickerProviderStateMixin {
  Timer? _timer;
  int _elapsedSec = 0;
  bool _isPulse = false;
  int _tickCount = 0;

  bool _hypnoEnabled = false;
  String _hypnoCategory = 'general';
  String _hypnoCustom = '';
  bool _hypnoHasCustom = false;
  final List<_PacerWord> _words = [];
  final math.Random _rng = math.Random();

  static const Map<String, List<String>> _defaultWords = {
    'general': [
      'дыши в такт',
      'ещё немного',
      'ты справляешься',
      'не сбивайся с ритма',
      'слушай пульс',
      'твой темп',
      'продолжай',
      'ты в ритме',
    ],
    'toy': [
      'глубже в ритм',
      'держи темп',
      'расслабься',
      'дыши',
      'ещё',
      'не останавливайся',
      'слушай пульс',
    ],
    'oral': [
      'дыши носом',
      'не спеши',
      'глубже',
      'ровнее',
      'в такт',
      'держи ритм',
      'продолжай',
    ],
    'chastity': [
      'терпи',
      'потерпи ещё',
      'ты справляешься',
      'осталось немного',
      'держится',
      'молодец',
      'в замке',
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadHypno();
    final intervalMs = (60000 / widget.bpm).round();
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      setState(() {
        _isPulse = !_isPulse;
        _tickCount++;
        _elapsedSec = ((_tickCount * intervalMs) / 1000).floor();
      });
      if (_tickCount % 2 == 0) _spawnWord();
    });
  }

  Future<void> _loadHypno() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('hypno_enabled') ?? false;
    final cat = prefs.getString('hypno_category') ?? 'general';
    final hasKey = prefs.containsKey('hypno_custom');

    String custom = '';
    if (hasKey) {
      try {
        final v = prefs.get('hypno_custom');
        if (v is List) {
          custom = v.map((e) => e.toString()).join('\n');
        } else if (v is String) {
          custom = v;
        }
      } catch (_) {
        try {
          custom = prefs.getString('hypno_custom') ?? '';
        } catch (_) {
          custom = '';
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _hypnoEnabled = enabled;
      _hypnoCategory = cat;
      _hypnoCustom = custom;
      _hypnoHasCustom = hasKey;
    });
  }

  List<String> _activeWordList() {
    final customWords = _hypnoCustom
        .split(RegExp(r'[\n|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (_hypnoHasCustom) return customWords;
    return _defaultWords[_hypnoCategory] ?? _defaultWords['general']!;
  }

  void _spawnWord() {
    if (!_hypnoEnabled) return;
    if (_words.length >= 3) return;
    final list = _activeWordList();
    if (list.isEmpty) return;
    final text = AppLocale.instance.t(list[_rng.nextInt(list.length)]);
    final angle = _rng.nextDouble() * math.pi * 2;
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    final anim = CurvedAnimation(parent: controller, curve: Curves.easeOut);
    final word = _PacerWord(
      text: text,
      angle: angle,
      controller: controller,
      animation: anim,
    );
    _words.add(word);
    controller.forward().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _words.remove(word);
      });
      controller.dispose();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final w in List<_PacerWord>.from(_words)) {
      try {
        w.controller.dispose();
      } catch (_) {}
    }
    _words.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining =
        (widget.durationSec - _elapsedSec).clamp(0, widget.durationSec);
    final animDuration =
        Duration(milliseconds: (60000 / widget.bpm).round() ~/ 2);

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxDist =
              math.max(constraints.maxWidth, constraints.maxHeight) * 0.62;
          return Stack(
            children: [
              Center(
                child: AnimatedContainer(
                  duration: animDuration,
                  width: _isPulse ? 140 : 90,
                  height: _isPulse ? 140 : 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF9D4EDD),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF9D4EDD)
                            .withValues(alpha: _isPulse ? 0.8 : 0.2),
                        blurRadius: _isPulse ? 50 : 10,
                        spreadRadius: _isPulse ? 15 : 0,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: Stack(
                    children: _words.map((w) {
                      return AnimatedBuilder(
                        animation: w.animation,
                        builder: (context, child) {
                          final t = w.animation.value;
                          final dist = maxDist * t;
                          final dx = math.cos(w.angle) * dist;
                          final dy = math.sin(w.angle) * dist;
                          final opacity =
                              t < 0.15 ? t / 0.15 : (1.0 - (t - 0.15) / 0.85);
                          return Align(
                            alignment: Alignment.center,
                            child: Transform.translate(
                              offset: Offset(dx, dy),
                              child: Opacity(
                                opacity: opacity.clamp(0.0, 1.0),
                                child: Text(
                                  w.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFE0C3FC),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    shadows: [
                                      Shadow(
                                        color: Color(0xFF9D4EDD),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        child: Text(w.text),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Positioned(
                top: 60,
                left: 30,
                child: Text(
                  AppLocale.instance.tf('{n}с', {'n': '$remaining'}),
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Positioned(
                top: 60,
                right: 30,
                child: Text(
                  AppLocale.instance.tf('{n}/мин', {'n': '${widget.bpm}'}),
                  style: const TextStyle(fontSize: 18, color: Colors.white70),
                ),
              ),
              if (widget.isTest)
                Positioned(
                  top: 100,
                  left: 30,
                  child: Text(
                    AppLocale.instance.t('ТЕСТ · ничего не засчитывается'),
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFFC77DFF)),
                  ),
                ),
              Positioned(
                bottom: 100,
                left: 30,
                child: Text(
                  AppLocale.instance.tf('Тактов: {n}', {'n': '$_tickCount'}),
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ),
              Positioned(
                bottom: 50,
                right: 30,
                child: widget.isTest
                    ? TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          AppLocale.instance.t('Пропустить'),
                          style: const TextStyle(
                            color: Color(0xFFC77DFF),
                            fontSize: 16,
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.close,
                            color: Colors.white, size: 32),
                        onPressed: () => Navigator.pop(context),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
