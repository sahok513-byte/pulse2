import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'database.dart';
import 'hypno_engine.dart';
import 'hypno_phrases.dart';
import 'models.dart';
import 'services.dart';
import 'top_toast.dart';

class HypnoScreen extends StatefulWidget {
  final TaskItem task;
  const HypnoScreen({super.key, required this.task});

  @override
  State<HypnoScreen> createState() => _HypnoScreenState();
}

class _HypnoScreenState extends State<HypnoScreen>
    with TickerProviderStateMixin {
  late TaskItem _task;
  List<TaskItem> _allTasks = [];
  bool _isLoading = true;
  bool _busy = false;

  bool _vr = false;
  int _totalSec = 0;
  int _elapsedSec = 0;
  Timer? _ticker;
  bool _isPulse = false;
  int _tickCount = 0;
  bool _completing = false;

  late AnimationController _loopController;

  bool _wordsEnabled = true;
  String _wordsCustom = '';
  bool _wordsHasCustom = false;
  HypnoPhraseDeck? _phraseDeck;
  final List<_HypnoWord> _words = [];
  final math.Random _rng = math.Random();

  AudioPlayer? _musicPlayer;
  FlutterTts? _tts;
  bool _audioStarted = false;
  bool _musicEnabled = true;
  double _musicVolume = 0.5;
  bool _voiceEnabled = true;
  double _voiceRate = 0.9;
  double _voicePitch = 0.9;
  bool _speaking = false;

  bool get _isActive => _task.status == 'active';
  bool get _isPlanned => _task.status == 'planned';

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _loopController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
    _loadWords();
    _reload();
  }

  Future<void> _loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('hypno_enabled') ?? true;
    final level = HypnoEngine.normalizeLevel(
      prefs.getString('hypno_phrases_level'),
    );
    final fetishIds =
        (prefs.getStringList('hypno_fetishes') ?? const <String>[]).toSet();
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
        custom = '';
      }
    }
    if (!mounted) return;
    setState(() {
      _wordsEnabled = enabled;
      _wordsCustom = custom;
      _wordsHasCustom = hasKey;
      _phraseDeck = HypnoEngine.phraseDeck(
        level: level,
        fetishIds: fetishIds,
      );
    });
  }

  List<String> _customWordList() {
    return _wordsCustom
        .split(RegExp(r'[\n|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String? _nextPhrase() {
    if (_wordsHasCustom) {
      final customWords = _customWordList();
      if (customWords.isEmpty) return null;
      return customWords[_rng.nextInt(customWords.length)];
    }
    final key = _phraseDeck?.next();
    if (key == null) return null;
    return HypnoEngine.localizedPhrase(key);
  }

  Future<void> _startAudio() async {
    if (_audioStarted) return;
    _audioStarted = true;
    final prefs = await SharedPreferences.getInstance();
    _musicEnabled = prefs.getBool('hypno_music_enabled') ?? true;
    _musicVolume = prefs.getDouble('hypno_music_volume') ?? 0.5;
    _voiceEnabled = prefs.getBool('hypno_voice_enabled') ?? true;
    _voiceRate = prefs.getDouble('hypno_voice_rate') ?? 0.9;
    _voicePitch = prefs.getDouble('hypno_voice_pitch') ?? 0.9;

    if (_musicEnabled && _musicVolume > 0) {
      try {
        _musicPlayer = AudioPlayer();
        await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
        await _musicPlayer!.setVolume(_musicVolume);
        await _musicPlayer!.play(AssetSource('audio/music/hypno_bg.mp3'));
      } catch (_) {
        try {
          await _musicPlayer?.dispose();
        } catch (_) {}
        _musicPlayer = null;
      }
    }

    if (_voiceEnabled) {
      try {
        _tts = FlutterTts();
        final lang = AppLocale.instance.lang;
        final ttsLang = lang == 'uk'
            ? 'uk-UA'
            : lang == 'en'
                ? 'en-US'
                : lang == 'de'
                    ? 'de-DE'
                    : 'ru-RU';
        try {
          await _tts!.setLanguage(ttsLang);
        } catch (_) {
          try {
            await _tts!.setLanguage(lang);
          } catch (_) {}
        }
        await _tts!.setSpeechRate(_voiceRate);
        await _tts!.setPitch(_voicePitch);
        await _tts!.setVolume(1.0);
      } catch (_) {
        _tts = null;
      }
    }
  }

  Future<void> _stopAudio() async {
    if (!_audioStarted) return;
    _audioStarted = false;
    try {
      await _musicPlayer?.stop();
    } catch (_) {}
    try {
      await _musicPlayer?.dispose();
    } catch (_) {}
    _musicPlayer = null;
    try {
      await _tts?.stop();
    } catch (_) {}
    _tts = null;
    _speaking = false;
  }

  Future<void> _speakWord(String text) async {
    if (_tts == null || !_voiceEnabled) return;
    if (_speaking) return;
    _speaking = true;
    try {
      await _tts!.speak(text);
    } catch (_) {
    } finally {
      Future.delayed(const Duration(milliseconds: 800), () {
        _speaking = false;
      });
    }
  }

  Future<void> _reload() async {
    final prefs = await SharedPreferences.getInstance();
    final all = await DatabaseHelper.instance.getTasks();
    TaskItem? mine;
    for (final t in all) {
      if (t.id == _task.id) mine = t;
    }
    if (mine == null) {
      if (mounted) Navigator.pop(context);
      return;
    }
    final durFromSettings =
        (prefs.getInt('hypno_duration_min') ?? HypnoEngine.defaultDurationMin) *
            60;
    final total = mine.hypnoDurationSec ?? mine.durationSec ?? durFromSettings;
    int elapsed = 0;
    if (mine.status == 'active' && mine.startedAt != null) {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      elapsed = ((nowMs - mine.startedAt!) / 1000).round() -
          (mine.pausedTotalSec ?? 0);
      if (elapsed < 0) elapsed = 0;
    }
    if (!mounted) return;
    setState(() {
      _allTasks = all;
      _task = mine!;
      _totalSec = total;
      _elapsedSec = elapsed;
      _isLoading = false;
    });
    if (_task.status == 'active') {
      _startTicker();
      _applyOrientation();
      _enterImmersive();
      _startAudio();
      if (_elapsedSec >= _totalSec && !_completing) {
        Future.microtask(() => _complete());
      }
    }
  }

  List<TaskItem> get _candidates {
    final res = <TaskItem>[];
    for (final t in _allTasks) {
      if (t.id == null) continue;
      if (t.isHypno) continue;
      if (t.isBeltOrBg) continue;
      if (t.kind == 'daily') continue;
      if (t.status == 'active' ||
          t.status == 'paused' ||
          t.status == 'planned') {
        res.add(t);
      }
    }
    return res;
  }

  TaskItem? get _belt {
    for (final t in _allTasks) {
      if (t.isBeltOrBg &&
          (t.status == 'active' || t.status == 'paused')) {
        return t;
      }
    }
    return null;
  }

  List<TaskItem> _membersFrom(List<int> ids) {
    final res = <TaskItem>[];
    for (final id in ids) {
      for (final t in _allTasks) {
        if (t.id == id) {
          res.add(t);
          break;
        }
      }
    }
    return res;
  }

  Future<void> _toggleMember(TaskItem t) async {
    if (t.id == null || t.isBeltOrBg) return;
    if (!_isPlanned) return;
    final ids = _task.hypnoMemberIds.toList();
    if (ids.contains(t.id)) {
      ids.remove(t.id);
    } else {
      ids.add(t.id!);
    }
    final idsStr = ids.isEmpty ? null : ids.join(',');
    await DatabaseHelper.instance.updateTask(_task.id!, {
      'hypno_members': idsStr,
    });
    await _reload();
  }

  Future<void> _start() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final members = _membersFrom(_task.hypnoMemberIds);
      final H = _totalSec > 0 ? _totalSec : HypnoEngine.defaultDurationSec();
      final reward = HypnoEngine.calculateReward(members, H);
      final penalty = HypnoEngine.calculatePenalty(members, H);
      final now = DateTime.now().millisecondsSinceEpoch;
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'status': 'active',
        'started_at': now,
        'paused_total_sec': 0,
        'duration_sec': H,
        'hypno_duration_sec': H,
        'reward': reward,
        'penalty': penalty,
      });
      for (final m in members) {
        if (m.id != null) {
          await DatabaseHelper.instance.updateTask(m.id!, {
            'status': 'in_hypno',
          });
        }
      }
      await _reload();
      await _applyOrientation();
      await _enterImmersive();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _complete() async {
    if (_completing) return;
    if (_task.id == null) return;
    _completing = true;
    _ticker?.cancel();
    try {
      final members = _membersFrom(_task.hypnoMemberIds);
      final H = _totalSec;
      final reward = HypnoEngine.calculateReward(members, H);
      final penalty = HypnoEngine.calculatePenalty(members, H);
      await DatabaseHelper.instance.updateTask(_task.id!, {
        'status': 'done',
        'reward': reward,
        'penalty': penalty,
      });
      for (final m in members) {
        if (m.id != null) {
          await DatabaseHelper.instance.updateTask(m.id!, {'status': 'done'});
        }
      }
      await DatabaseHelper.instance.addPointsLog(PointsLog(
        taskId: _task.id!,
        delta: reward,
        reason: 'hypno',
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ));
      await updateStreak();
      final prefs = await SharedPreferences.getInstance();
      final level = HypnoEngine.normalizeLevel(
        prefs.getString('hypno_phrases_level'),
      );
      final levels =
          (prefs.getStringList('hypno_done_levels') ?? const <String>[]).toSet()
            ..add(level);
      await prefs.setStringList('hypno_done_levels', levels.toList());
      final chosen = (prefs.getStringList('hypno_fetishes') ?? const <String>[])
          .where(HypnoPhrases.isValidId);
      final used = (prefs.getStringList('hypno_done_fetishes') ??
              const <String>[])
          .where(HypnoPhrases.isValidId)
          .toSet()
        ..addAll(chosen);
      await prefs.setStringList('hypno_done_fetishes', used.toList());
      await prefs.setInt(
        'hypno_done_sessions',
        (prefs.getInt('hypno_done_sessions') ?? 0) + 1,
      );
      await prefs.setInt(
        'hypno_done_minutes',
        (prefs.getInt('hypno_done_minutes') ?? 0) + (H / 60).round(),
      );
      await checkAchievements();
      await _stopAudio();
      await _exitImmersive();
      if (mounted) {
        showTopToast(
          context,
          AppLocale.instance.tf('Гипноз завершён! +{reward} ⭐',
              {'reward': '$reward'}),
          icon: Icons.auto_awesome,
        );
        Navigator.pop(context);
      }
    } finally {
      _completing = false;
    }
  }

  Future<void> _stop() async {
    if (_task.id == null) return;
    _ticker?.cancel();
    final members = _membersFrom(_task.hypnoMemberIds);
    final H = _totalSec;
    final penalty = HypnoEngine.calculatePenalty(members, H);
    await DatabaseHelper.instance.updateTask(_task.id!, {
      'status': 'stopped',
      'penalty': penalty,
    });
    for (final m in members) {
      if (m.id != null) {
        await DatabaseHelper.instance.updateTask(m.id!, {'status': 'stopped'});
      }
    }
    await DatabaseHelper.instance.addPointsLog(PointsLog(
      taskId: _task.id!,
      delta: -penalty,
      reason: 'hypno_stop',
      timestamp: DateTime.now().millisecondsSinceEpoch,
    ));
    await _stopAudio();
    await _exitImmersive();
    if (mounted) {
      showTopToast(
        context,
        AppLocale.instance.tf('Гипноз прерван. Штраф: −{penalty} ⭐',
            {'penalty': '$penalty'}),
        icon: Icons.stop_circle_outlined,
      );
      Navigator.pop(context);
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final started = _task.startedAt;
      if (started == null) return;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final e =
          ((nowMs - started) / 1000).round() - (_task.pausedTotalSec ?? 0);
      final clamped = e < 0 ? 0 : e;
      setState(() {
        _elapsedSec = clamped;
        _isPulse = !_isPulse;
        _tickCount++;
      });
      if (_tickCount % 2 == 0) _spawnWord();
      if (clamped >= _totalSec && !_completing) {
        _complete();
      }
    });
  }

  void _spawnWord() {
    if (!_wordsEnabled) return;
    if (_words.length >= 4) return;
    final text = _nextPhrase();
    if (text == null || text.isEmpty) return;
    final angle = _rng.nextDouble() * math.pi * 2;
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    );
    final anim = CurvedAnimation(parent: controller, curve: Curves.easeInOut);
    final w = _HypnoWord(
      text: text,
      angle: angle,
      controller: controller,
      animation: anim,
    );
    _words.add(w);
    controller.forward().whenComplete(() {
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() => _words.remove(w));
      controller.dispose();
    });
    _speakWord(text);
  }

  Future<void> _enterImmersive() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  Future<void> _exitImmersive() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  Future<void> _applyOrientation() async {
    if (_vr) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  Future<void> _toggleMode() async {
    setState(() => _vr = !_vr);
    if (_isActive) {
      await _applyOrientation();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _loopController.dispose();
    _stopAudio();
    for (final w in List<_HypnoWord>.from(_words)) {
      try {
        w.controller.dispose();
      } catch (_) {}
    }
    _words.clear();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  String _fmtCountdown(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_isPlanned) return _buildPreStart();
    if (_isActive) return _buildSession();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          AppLocale.instance.t('Гипноз завершён'),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }

  Widget _buildPreStart() {
    final belt = _belt;
    final candidates = _candidates;
    final selectedIds = _task.hypnoMemberIds.toSet();
    final durText = _totalSec > 0
        ? HypnoEngine.formatDuration(_totalSec)
        : HypnoEngine.formatDuration(HypnoEngine.defaultDurationSec());

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppLocale.instance.t('Гипноз')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1226),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFC77DFF), width: 1.4),
            ),
            child: Row(
              children: [
                const Icon(Icons.blur_on, color: Color(0xFFC77DFF), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocale.instance.t('Погружение'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppLocale.instance
                            .tf('Длительность: {dur}', {'dur': durText}),
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppLocale.instance.t('Режим'),
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _modeButton(AppLocale.instance.t('Телефон'), !_vr, () {
                  setState(() => _vr = false);
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _modeButton(
                    AppLocale.instance.t('VR-очки'), _vr, () {
                  setState(() => _vr = true);
                }),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            AppLocale.instance.t('В гипнозе'),
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocale.instance.t(
                'Пояс верности — всегда в фокусе, его не убрать. Остальные — по желанию.'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 6),
          if (belt != null)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF2A1A3A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF9D4EDD)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline,
                      color: Color(0xFFC77DFF), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      belt.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    AppLocale.instance.t('в фокусе'),
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFFC77DFF)),
                  ),
                ],
              ),
            ),
          ...candidates.map((t) {
            final checked = selectedIds.contains(t.id);
            final isAtmos = HypnoEngine.isAtmosphere(t);
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: checked,
              onChanged: (_) => _toggleMember(t),
              activeColor: const Color(0xFF9D4EDD),
              title: Text(
                t.title,
                style: const TextStyle(fontSize: 14),
              ),
              subtitle: Text(
                isAtmos
                    ? AppLocale.instance.t('Атмосфера · 0 к награде')
                    : '${t.subtitle} · ×${HypnoEngine.percentKept(t, _totalSec).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            );
          }),
          if (candidates.isEmpty && belt == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                AppLocale.instance.t('Нет доступных тасков для погружения'),
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            AppLocale.instance.t(
                'Атмосферные таски (одежда, макияж и т.п.) попадают в сцену, но дают 0 к награде и штрафу.'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9D4EDD),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _busy ? null : _start,
              child: Text(
                AppLocale.instance.t('▶ Начать гипноз'),
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeButton(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF5B2E7F)
              : const Color(0xFF222228),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              color: selected ? Colors.white : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSession() {
    final remaining = (_totalSec - _elapsedSec).clamp(0, _totalSec);

    if (_vr) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Row(
          children: [
            Expanded(
              child: _buildStage(compact: true, onExit: _toggleMode),
            ),
            Expanded(
              child: _buildStage(compact: true, onExit: _toggleMode),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Expanded(child: _buildStage(compact: false)),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: Color(0xFF0F0F13),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocale.instance.tf('Осталось: {time}',
                            {'time': _fmtCountdown(remaining)}),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC77DFF),
                        ),
                      ),
                    ),
                    Text(
                      _task.title,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _membersSummary(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _toggleMode,
                        icon: const Icon(Icons.vrpano, size: 18),
                        label: const Text('VR'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFC77DFF),
                          side: const BorderSide(color: Color(0xFF9D4EDD)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _stop,
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: Text(AppLocale.instance.t('Стоп')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _membersSummary() {
    final members = _membersFrom(_task.hypnoMemberIds);
    final belt = _belt;
    if (members.isEmpty && belt == null) {
      return Text(
        AppLocale.instance.t('Погружение идёт — слушай ритм'),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      );
    }
    final parts = <String>[];
    if (belt != null) parts.add(AppLocale.instance.t('Пояс'));
    parts.addAll(members.map((m) => m.title));
    return Text(
      AppLocale.instance.tf('В гипнозе: {list}', {'list': parts.join(' · ')}),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 12, color: Color(0xFFE0C3FC)),
    );
  }

  Widget _buildStage({required bool compact, VoidCallback? onExit}) {
    final remaining = (_totalSec - _elapsedSec).clamp(0, _totalSec);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDist =
            math.max(constraints.maxWidth, constraints.maxHeight) * 0.42;
        final fontSize = compact ? 15.0 : 20.0;
        return Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _loopController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _HypnoPainter(
                      progress: _loopController.value,
                      pulse: _isPulse,
                    ),
                  );
                },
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
                        final radius = maxDist * (1.0 - t);
                        final angle = w.angle + t * math.pi * 0.8;
                        final dx = math.cos(angle) * radius;
                        final dy = math.sin(angle) * radius;
                        final opacity = t < 0.2
                            ? t / 0.2
                            : (t > 0.8 ? (1.0 - t) / 0.2 : 1.0);
                        final scale = 1.0 - 0.35 * t;
                        return Align(
                          alignment: Alignment.center,
                          child: Transform.translate(
                            offset: Offset(dx, dy),
                            child: Transform.scale(
                              scale: scale,
                              child: Opacity(
                                opacity: opacity.clamp(0.0, 1.0),
                                child: Text(
                                  w.text,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: const Color(0xFFE0C3FC),
                                    fontSize: fontSize,
                                    fontWeight: FontWeight.w600,
                                    shadows: const [
                                      Shadow(
                                        color: Color(0xFF9D4EDD),
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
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
              top: compact ? 16 : 28,
              left: compact ? 16 : 24,
              child: Text(
                _fmtCountdown(remaining),
                style: TextStyle(
                  fontSize: compact ? 18 : 22,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (compact && onExit != null)
              Positioned(
                top: 10,
                right: 10,
                child: Opacity(
                  opacity: 0.28,
                  child: IconButton(
                    icon: const Icon(Icons.smartphone, color: Colors.white),
                    onPressed: onExit,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HypnoWord {
  final String text;
  final double angle;
  final AnimationController controller;
  final Animation<double> animation;

  _HypnoWord({
    required this.text,
    required this.angle,
    required this.controller,
    required this.animation,
  });
}

class _HypnoPainter extends CustomPainter {
  final double progress;
  final bool pulse;

  _HypnoPainter({required this.progress, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR =
        math.sqrt(size.width * size.width + size.height * size.height) / 2;

    final bgPaint = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFF2A0F3A), Color(0xFF000000)],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawRect(Offset.zero & size, bgPaint);

    for (int i = 0; i < 5; i++) {
      final phase = (progress + i / 5.0) % 1.0;
      final radius = maxR * phase;
      final opacity = (1.0 - phase) * 0.45;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 + 6 * (1 - phase)
        ..color = const Color(0xFF9D4EDD).withValues(alpha: opacity);
      canvas.drawCircle(center, radius, ringPaint);
    }

    const arms = 3;
    final spiralPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = pulse ? 6 : 4
      ..color =
          const Color(0xFFC77DFF).withValues(alpha: pulse ? 0.65 : 0.4);

    final rotation = progress * 2 * math.pi;
    for (int a = 0; a < arms; a++) {
      final startAngle = rotation + a * (2 * math.pi / arms);
      final path = Path();
      const turns = 2.5;
      const steps = 140;
      for (int s = 0; s <= steps; s++) {
        final t = s / steps;
        final theta = startAngle + t * turns * 2 * math.pi;
        final r = maxR * 0.85 * t;
        final x = center.dx + r * math.cos(theta);
        final y = center.dy + r * math.sin(theta);
        if (s == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, spiralPaint);
    }

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF9D4EDD).withValues(alpha: pulse ? 0.85 : 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: maxR * 0.28));
    canvas.drawCircle(center, maxR * 0.28, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _HypnoPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pulse != pulse;
}
