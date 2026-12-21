import 'dart:async';
import 'top_toast.dart';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database.dart';
import 'models.dart';
import 'services.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskItem task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late TaskItem _task;
  Timer? _timer;
  int _elapsedSec = 0;
  bool _isPaused = false;
  bool _safetyChecked = false;
  bool _showSafetyCheckbox = true;
  int _totalPoints = 0;
  InventoryItem? _linkedItem;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _loadData();
    _restoreProgress();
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
        if (!_showSafetyCheckbox) {
          _safetyChecked = true;
        }
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) setState(() => _elapsedSec++);
    });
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
      missedChecks: _task.missedChecks,
    );
  }

  void _startTask() async {
    final startedAt = DateTime.now().millisecondsSinceEpoch;
    final prefs = await SharedPreferences.getInstance();
    final isBelt = _task.category == 'chastity' ||
        _task.title.toLowerCase().contains('пояс') ||
        _task.slot == 'background';
    final intervalHours = prefs.getInt('check_interval_hours') ?? 24;
    final checkIntervalSec = isBelt ? intervalHours * 3600 : _task.checkIntervalSec;
    final checkData = isBelt
        ? {
            'status': 'active',
            'started_at': startedAt,
            'paused_total_sec': 0,
            'paused_at': null,
            'check_interval_sec': checkIntervalSec,
            'last_check_at': startedAt,
          }
        : {
            'status': 'active',
            'started_at': startedAt,
            'paused_total_sec': 0,
            'paused_at': null,
          };
    await DatabaseHelper.instance.updateTask(_task.id!, {
      ...checkData,
    });
    setState(() {
      _task = _copyTask(
        status: 'active',
        startedAt: startedAt,
        pausedTotalSec: 0,
        pausedAt: null,
        lastCheckAt: isBelt ? startedAt : _task.lastCheckAt,
        checkIntervalSec: isBelt ? checkIntervalSec : _task.checkIntervalSec,
      );
      _elapsedSec = 0;
      _isPaused = false;
    });
    _startTimer();
    if (_task.bpm != null) {
      if (!mounted) return;
      final remaining = _task.remaining.inSeconds > 0
          ? _task.remaining.inSeconds
          : (_task.durationSec ?? 60);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PacerScreen(
            bpm: _task.bpm!,
            durationSec: remaining,
            isTest: false,
          ),
        ),
      );
    }
  }

  void _pauseTask() async {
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
      setState(() {
        _task = _copyTask(
          status: 'active',
          pausedTotalSec: newPausedTotal,
          pausedAt: null,
        );
        _isPaused = false;
      });
      _startTimer();
    } else {
      _timer?.cancel();
      final pausedAt = DateTime.now().millisecondsSinceEpoch;
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'status': 'paused',
        'paused_at': pausedAt,
      });
      setState(() {
        _task = _copyTask(status: 'paused', pausedAt: pausedAt);
        _isPaused = true;
      });
    }
  }

  Future<void> _confirmPhotoCheck() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera);
    if (photo == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await DatabaseHelper.instance.updateTask(_task.id!, {
      'last_check_at': now,
      'last_check_photo': photo.path,
    });
    if (!mounted) return;
    setState(() {
      _task = _copyTask(
        lastCheckAt: now,
        lastCheckPhoto: photo.path,
      );
    });
    showTopToast(
      context,
      'Фото-подтверждение сохранено',
      icon: Icons.photo_camera,
    );
  }

  Future<String> _applyMissedCheckPenalty() async {
    final isBelt = _task.category == 'chastity' ||
        _task.title.toLowerCase().contains('пояс') ||
        _task.slot == 'background';
    if (!isBelt) return '';
    final lastCheck = _task.lastCheckAt ?? _task.startedAt;
    if (lastCheck == null) return '';
    final missedMs =
        DateTime.now().millisecondsSinceEpoch - lastCheck;
    if (missedMs <= const Duration(hours: 24).inMilliseconds) return '';

    final random = Random();
    if (random.nextBool()) {
      final addSec = 24 * 3600;
      final addReward = (_task.reward * 0.5).round();
      await DatabaseHelper.instance.extendTask(_task.id!, addSec, addReward);
      return 'Наказание: срок +24 ч';
    }

    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: _task.id!,
      delta: -100,
      reason: 'check_missed',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    return 'Наказание: -100 баллов';
  }

  void _stopTask() async {
    _timer?.cancel();
    final missedResult = await _applyMissedCheckPenalty();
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
        'Задание остановлено. Штраф: −$penalty ⭐${missedResult.isNotEmpty ? '\n$missedResult' : ''}',
        icon: Icons.stop_circle_outlined,
      );
      Navigator.pop(context);
    }
  }

  void _completeTask() async {
    _timer?.cancel();
    final missedResult = await _applyMissedCheckPenalty();
    await DatabaseHelper.instance.updateTaskStatus(_task.id!, 'done');
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: _task.id!,
      delta: _task.reward,
      reason: _task.kind == 'daily' ? 'daily' : 'done',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    await updateStreak();
    if (mounted) {
      showTopToast(
        context,
        'Задание выполнено! +${_task.reward} ⭐${missedResult.isNotEmpty ? '\n$missedResult' : ''}',
        icon: Icons.check_circle_outline,
      );
      Navigator.pop(context);
    }
  }

  String _formatDuration(int sec) {
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    final s = sec % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phraseHideTimer?.cancel();
    _hypnoController?.dispose();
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
        ? '✓ Выполнено'
        : '⏳ ${_formatDuration(remaining)}';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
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
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF9D4EDD).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Ежедневное занятие',
                  style: TextStyle(
                      color: Color(0xFFC77DFF),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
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

            Text(_task.subtitle,
                style: const TextStyle(color: Colors.grey, fontSize: 16)),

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
                            height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                  color: const Color(0xFF16161A),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(
                children: [
                  Text(_formatDuration(_elapsedSec),
                      style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          letterSpacing: 2)),
                  if (totalDuration > 0) ...[
                    const SizedBox(height: 10),
                    Text('Осталось: ${_formatDuration(remaining)}',
                        style: const TextStyle(color: Colors.grey)),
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
                  ],
                  if (_task.bpm != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Ритм: ${_task.bpm}/мин',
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
                _buildPointsBox('Выполнение', '+${_task.reward}', Colors.greenAccent),
                _buildPointsBox('Провал', '−${_task.penalty}', Colors.redAccent),
                _buildPointsBox('Баланс', '$_totalPoints', const Color(0xFFC77DFF)),
              ],
            ),
            const SizedBox(height: 20),
            if (_task.finisherText != null)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                    color: const Color(0xFF9D4EDD).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFFC77DFF)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(_task.finisherText!,
                            style: const TextStyle(
                                color: Color(0xFFC77DFF)))),
                  ],
                ),
              ),
            if (_task.status == 'active' && _task.checkOverdue)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Требуется фото-подтверждение',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _confirmPhotoCheck,
                        icon: const Icon(Icons.photo_camera),
                        label: const Text('Подтвердить'),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (_task.status == 'planned') ...[
              if (_task.bpm != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.timer),
                    label: const Text('Тест ритма (60 сек, бесплатно)'),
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
                            bpm: _task.bpm!,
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
                  title: const Text(
                      'Я останавливаюсь немедленно при боли или дискомфорте'),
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
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _safetyChecked ? _startTask : null,
                  child:
                  const Text('▶ Начать задание', style: TextStyle(fontSize: 18)),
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
                          padding: const EdgeInsets.symmetric(vertical: 15)),
                      onPressed: _pauseTask,
                      child: Text(_isPaused ? '▶ Продолжить' : '⏸ Пауза'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                          _canComplete ? Colors.green : Colors.grey,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15)),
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
                      padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: _stopTask,
                  child: const Text('⏹ Стоп (штраф)'),
                ),
              ),
            ] else if (_task.status == 'paused') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9D4EDD),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: _pauseTask,
                  child: const Text('▶ Продолжить', style: TextStyle(fontSize: 18)),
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
                          padding: const EdgeInsets.symmetric(vertical: 15)),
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
                          padding: const EdgeInsets.symmetric(vertical: 15)),
                      onPressed: _stopTask,
                      child: const Text('⏹ Стоп'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            if (!_canComplete && totalDuration > 0 && _task.status != 'planned')
              const Center(
                child: Text(
                  'Досрочное завершение отключено: дождись таймера, поставь на паузу или останови со штрафом',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
            if (_task.bpm != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.flash_on),
                  label: Text('Открыть ритмовод (${_task.bpm}/мин)'),
                  style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF9D4EDD)),
                      foregroundColor: const Color(0xFFC77DFF),
                      padding: const EdgeInsets.symmetric(vertical: 15)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PacerScreen(
                          bpm: _task.bpm!,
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
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 5),
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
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

class _PacerScreenState extends State<PacerScreen>
    with TickerProviderStateMixin {
  Timer? _timer;
  Timer? _phraseHideTimer;
  AnimationController? _hypnoController;
  int _elapsedSec = 0;
  bool _isPulse = false;
  int _tickCount = 0;
  bool _hypnoEnabled = false;
  String _hypnoCategory = 'general';
  String _hypnoCustom = '';
  String _currentPhrase = '';
  int _nextPhraseTick = 4;
  String _lastPhrase = '';
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _hypnoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _loadHypno();
    final intervalMs = (60000 / widget.bpm).round();
    _timer = Timer.periodic(Duration(milliseconds: intervalMs), (t) {
      if (!mounted) return;
      setState(() {
        _isPulse = !_isPulse;
        _tickCount++;
        _elapsedSec = ((_tickCount * intervalMs) / 1000).floor();
        if (_hypnoEnabled && _tickCount >= _nextPhraseTick) {
          _showHypnoPhrase();
          _nextPhraseTick = _tickCount + 4 + _random.nextInt(5);
        }
      });
    });
  }

  Future<void> _loadHypno() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _hypnoEnabled = prefs.getBool('hypno_enabled') ?? false;
      _hypnoCategory = prefs.getString('hypno_category') ?? 'general';
      _hypnoCustom = prefs.getString('hypno_custom') ?? '';
    });
  }

  void _showHypnoPhrase() {
    final custom = _hypnoCustom
        .split(RegExp(r'[\n|]'))
        .map((phrase) => phrase.trim())
        .where((phrase) => phrase.isNotEmpty)
        .toList();
    var phrases = custom;
    if (phrases.isEmpty) {
      switch (_hypnoCategory) {
        case 'toy':
        case 'oral':
          phrases = _hypnoCategory == 'toy'
              ? const [
                  'дыши в такт',
                  'ещё немного',
                  'ты справляешься',
                  'не сбивайся с ритма',
                  'слушай пульс',
                  'твой темп',
                  'продолжай',
                  'ты в ритме',
                  'глубже в ритм',
                  'держи темп',
                  'расслабься',
                  'дыши',
                ]
              : const [
                  'дыши в такт',
                  'ещё немного',
                  'ты справляешься',
                  'не сбивайся с ритма',
                  'слушай пульс',
                  'твой темп',
                  'продолжай',
                  'ты в ритме',
                  'дыши носом',
                  'не спеши',
                  'глубже',
                  'ровнее',
                ];
          break;
        case 'chastity':
          phrases = const [
            'дыши в такт',
            'ещё немного',
            'ты справляешься',
            'слушай пульс',
            'твой темп',
            'продолжай',
            'ты в ритме',
            'терпи',
            'потерпи ещё',
            'осталось немного',
          ];
          break;
        default:
          phrases = const [
            'дыши в такт',
            'ещё немного',
            'ты справляешься',
            'не сбивайся с ритма',
            'слушай пульс',
            'твой темп',
            'продолжай',
            'ты в ритме',
          ];
      }
    }
    if (phrases.isEmpty) return;
    String phrase;
    do {
      phrase = phrases[_random.nextInt(phrases.length)];
    } while (phrases.length > 1 && phrase == _lastPhrase);
    _lastPhrase = phrase;
    _currentPhrase = phrase;
    _hypnoController?.forward(from: 0);
    _phraseHideTimer?.cancel();
    _phraseHideTimer = Timer(Duration(milliseconds: 1500 + _random.nextInt(501)), () {
      if (!mounted) return;
      _hypnoController?.reverse();
      Future.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _currentPhrase = '');
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = (widget.durationSec - _elapsedSec).clamp(0, widget.durationSec);
    final animDuration =
    Duration(milliseconds: (60000 / widget.bpm).round() ~/ 2);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_currentPhrase.isNotEmpty && _hypnoController != null)
            IgnorePointer(
              child: Center(
                child: FadeTransition(
                  opacity: _hypnoController!,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      _currentPhrase,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
                    )
                  ]),
            ),
          ),
          Positioned(
            top: 60,
            left: 30,
            child: Text('${remaining}с',
                style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
          ),
          Positioned(
            top: 60,
            right: 30,
            child: Text('${widget.bpm}/мин',
                style: const TextStyle(fontSize: 18, color: Colors.white70)),
          ),
          if (widget.isTest)
            const Positioned(
              top: 100,
              left: 30,
              child: Text(
                'ТЕСТ · ничего не засчитывается',
                style: TextStyle(fontSize: 13, color: Color(0xFFC77DFF)),
              ),
            ),
          Positioned(
            bottom: 100,
            left: 30,
            child: Text('Тактов: $_tickCount',
                style: const TextStyle(fontSize: 16, color: Colors.white70)),
          ),
          Positioned(
            bottom: 50,
            right: 30,
            child: widget.isTest
                ? TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Пропустить',
                style: TextStyle(color: Color(0xFFC77DFF), fontSize: 16),
              ),
            )
                : IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}