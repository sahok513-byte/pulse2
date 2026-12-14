import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_icon_service.dart';
import 'pin_lock.dart';
import 'services.dart';
import 'schedule_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  bool _isDisguised = false;
  bool _hasPin = false;
  bool _isWorkModeEnabled = true;
  String _workMode = 'base';
  int _maxConcurrentTasks = 5;
  bool _showSafetyCheckbox = true;
  bool _dailyEnabled = true;
  int _dailyPointLimit = 100;
  int _sleepHours = 8;
  int _prepMinutes = 60;
  bool _notifEnabled = true;
  int _notifHour = 21;
  String _activePreset = 'custom';

  static const List<String> _allCats = [
    'water', 'posture', 'voice', 'skincare',
    'skirt', 'pants', 'jeans', 'shorts', 'leggings', 'capri',
    'dress', 'sarafan', 'jumpsuit', 'tutu',
    'blouse', 'top', 'sweater', 'bodysuit', 'turtleneck', 'oversized_shirt', 'tunic',
    'jacket', 'coat', 'cardigan', 'trench', 'puffer', 'fur_coat',
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes', 'ballerinas', 'booties', 'slippers',
    'stockings', 'tights', 'kneesocks', 'garter_belt',
    'panties_thong', 'panties_tanga', 'panties_brazilian', 'panties_shorts',
    'bra_bralette', 'bra_pushup', 'bra_balconette', 'bra_sport', 'lingerie_set',
    'nightgown', 'pajamas', 'robe', 'swimsuit',
    'glasses', 'bag', 'jewelry', 'hat', 'scarf', 'gloves', 'makeup',
    'costume_maid', 'costume_catgirl', 'costume_nurse',
    'costume_student', 'costume_bunny', 'costume_secretary',
    'plug', 'beads', 'kegel_balls', 'anal_douche', 'jewel_plug',
    'collar', 'chastity', 'clean_home',
    'nipple_clamps', 'breast_forms', 'blindfold', 'cuffs',
    'vibrator', 'tail_plug', 'vibrating_plug', 'gag',
    'walk_plug', 'walk_heels', 'walk_skirt', 'walk_costume', 'walk_lingerie',
    'walk_collar', 'walk_breast_forms',
    'dildo_anal', 'dildo_oral', 'masturbator', 'strapon', 'prostate_massager',
    'inflatable_plug', 'restraint', 'spreader_bar', 'paddle', 'pump',
  ];

  static const Set<String> _presetNovice = {
    'water', 'posture', 'voice', 'skincare',
    'skirt', 'pants', 'jeans', 'shorts', 'leggings', 'capri',
    'dress', 'sarafan', 'jumpsuit', 'tutu',
    'blouse', 'top', 'sweater', 'bodysuit', 'turtleneck', 'oversized_shirt', 'tunic',
    'jacket', 'coat', 'cardigan', 'trench', 'puffer', 'fur_coat',
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes', 'ballerinas', 'booties', 'slippers',
    'nightgown', 'pajamas', 'robe',
    'glasses', 'bag', 'jewelry', 'hat', 'scarf', 'gloves', 'makeup',
  };
  static const Set<String> _presetStandard = {
    ..._presetNovice,
    'stockings', 'tights', 'kneesocks', 'garter_belt',
    'panties_thong', 'panties_tanga', 'panties_brazilian', 'panties_shorts',
    'bra_bralette', 'bra_pushup', 'bra_balconette', 'bra_sport', 'lingerie_set',
    'swimsuit',
    'costume_maid', 'costume_catgirl', 'costume_nurse',
    'costume_student', 'costume_bunny', 'costume_secretary',
    'plug', 'beads', 'kegel_balls', 'anal_douche', 'jewel_plug',
    'collar', 'chastity', 'clean_home',
  };
  static const Set<String> _presetBrave = {
    ..._presetStandard,
    'nipple_clamps', 'breast_forms', 'blindfold', 'cuffs',
    'vibrator', 'tail_plug', 'vibrating_plug', 'gag',
    'walk_plug', 'walk_heels', 'walk_skirt', 'walk_costume', 'walk_lingerie',
    'walk_collar', 'walk_breast_forms',
    'dildo_anal', 'dildo_oral', 'masturbator', 'strapon', 'prostate_massager',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    bool disguised = false;
    try {
      disguised = await AppIconService.isDisguised();
    } catch (_) {}
    final pin = prefs.getString('app_pin');
    if (!mounted) return;
    setState(() {
      _isDisguised = disguised;
      _hasPin = pin != null && pin.isNotEmpty;
      _isWorkModeEnabled = prefs.getBool('work_mode') ?? true;
      _workMode = prefs.getString('work_mode_type') ?? 'base';
      _maxConcurrentTasks = prefs.getInt('max_tasks') ?? 5;
      _showSafetyCheckbox = prefs.getBool('safety_checkbox') ?? true;
      _dailyEnabled = prefs.getBool('daily_enabled') ?? true;
      _dailyPointLimit = prefs.getInt('daily_limit') ?? 100;
      _sleepHours = prefs.getInt('sleep_hours') ?? 8;
      _prepMinutes = prefs.getInt('prep_minutes') ?? 60;
      _notifEnabled = prefs.getBool('notif_enabled') ?? true;
      _notifHour = prefs.getInt('notif_hour') ?? 21;
      _activePreset = prefs.getString('active_preset') ?? 'custom';
      _isLoading = false;
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
  }

  Future<void> _applyPreset(String presetId) async {
    final Set<String> enabled;
    int slots;
    switch (presetId) {
      case 'novice':
        enabled = _presetNovice;
        slots = 3;
        break;
      case 'standard':
        enabled = _presetStandard;
        slots = 5;
        break;
      case 'brave':
        enabled = _presetBrave;
        slots = 7;
        break;
      case 'max':
        enabled = _allCats.toSet();
        slots = 10;
        break;
      default:
        return;
    }
    final disabled = <String, bool>{};
    for (final c in _allCats) {
      if (!enabled.contains(c)) disabled[c] = true;
    }
    setState(() {
      _maxConcurrentTasks = slots;
      _activePreset = presetId;
    });
    await _saveSetting('disabled_categories', disabled.keys.join(','));
    await _saveSetting('max_tasks', slots);
    await _saveSetting('active_preset', presetId);
  }

  Future<void> _managePin() async {
    final prefs = await SharedPreferences.getInstance();
    if (_hasPin) {
      final action = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: const Color(0xFF16161A),
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Color(0xFF9D4EDD)),
              title: const Text('Изменить PIN'),
              onTap: () => Navigator.pop(context, 'change'),
            ),
            ListTile(
              leading: const Icon(Icons.lock_open, color: Colors.redAccent),
              title: const Text('Убрать PIN'),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      );
      if (action == 'remove') {
        await prefs.remove('app_pin');
        if (mounted) setState(() => _hasPin = false);
      } else if (action == 'change') {
        final p = await showPinSetup(context);
        if (p != null) {
          await prefs.setString('app_pin', p);
          if (mounted) setState(() => _hasPin = true);
        }
      }
    } else {
      final p = await showPinSetup(context);
      if (p != null) {
        await prefs.setString('app_pin', p);
        if (mounted) setState(() => _hasPin = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Настройки',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          _buildSectionTitle('Приватность'),
          SwitchListTile(
            title: const Text('Скрытая иконка «Заметки»'),
            subtitle: const Text(
                'Иконка и имя на рабочем столе сменятся за несколько секунд'),
            value: _isDisguised,
            activeThumbColor: const Color(0xFF9D4EDD),
            onChanged: (val) async {
              setState(() => _isDisguised = val);
              try {
                await AppIconService.setDisguised(val);
              } catch (_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Не удалось сменить иконку')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: Colors.grey),
            title: const Text('PIN-код'),
            subtitle: Text(_hasPin ? 'Задан — вход по коду' : 'Не задан'),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _managePin,
          ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('Уведомления'),
          SwitchListTile(
            title: const Text('Вечернее напоминание'),
            subtitle: Text(
                _notifEnabled ? 'Пуш в $_notifHour:00 — проверить задания' : 'Выключено'),
            value: _notifEnabled,
            activeThumbColor: const Color(0xFF9D4EDD),
            onChanged: (val) async {
              setState(() => _notifEnabled = val);
              await _saveSetting('notif_enabled', val);
              if (val) {
                await scheduleDailyReminder(_notifHour);
              } else {
                await cancelNotifications();
              }
            },
          ),
          if (_notifEnabled)
            ListTile(
              leading: const Icon(Icons.schedule, color: Colors.grey),
              title: const Text('Час напоминания'),
              subtitle: Text('$_notifHour:00'),
              trailing: SizedBox(
                width: 120,
                child: Slider(
                  value: _notifHour.toDouble(),
                  min: 18,
                  max: 23,
                  divisions: 5,
                  activeColor: const Color(0xFF9D4EDD),
                  onChanged: (val) {
                    setState(() => _notifHour = val.toInt());
                  },
                  onChangeEnd: (val) async {
                    await _saveSetting('notif_hour', val.toInt());
                    await scheduleDailyReminder(val.toInt());
                  },
                ),
              ),
            ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('График и работа'),
          SwitchListTile(
            title: const Text('Учитывать рабочее время'),
            subtitle: const Text('Не выдавать тяжёлые задания на работе'),
            value: _isWorkModeEnabled,
            activeThumbColor: const Color(0xFF9D4EDD),
            onChanged: (val) {
              setState(() => _isWorkModeEnabled = val);
              _saveSetting('work_mode', val);
            },
          ),
          ListTile(
            leading: const Icon(Icons.work, color: Colors.grey),
            title: const Text('Режим на работе'),
            subtitle: Text(
              _workMode == 'min' ? 'Минимум' : _workMode == 'base' ? 'Базовый' : 'Полный',
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: const Color(0xFF16161A),
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      title: const Text('Минимум'),
                      subtitle: const Text('Только пояс верности'),
                      onTap: () {
                        setState(() => _workMode = 'min');
                        _saveSetting('work_mode_type', 'min');
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      title: const Text('Базовый'),
                      subtitle: const Text('Бельё, колготки, пробка'),
                      onTap: () {
                        setState(() => _workMode = 'base');
                        _saveSetting('work_mode_type', 'base');
                        Navigator.pop(context);
                      },
                    ),
                    ListTile(
                      title: const Text('Полный'),
                      subtitle: const Text('Всё, включая актив и орал'),
                      onTap: () {
                        setState(() => _workMode = 'full');
                        _saveSetting('work_mode_type', 'full');
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month, color: Colors.grey),
            title: const Text('Мой график смен'),
            subtitle: const Text('Настроить дни и часы работы'),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ScheduleScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.bedtime, color: Colors.grey),
            title: const Text('Часов сна'),
            subtitle: Text('$_sleepHours ч'),
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: _sleepHours.toDouble(),
                min: 4,
                max: 10,
                divisions: 6,
                activeColor: const Color(0xFF9D4EDD),
                onChanged: (val) {
                  setState(() => _sleepHours = val.toInt());
                  _saveSetting('sleep_hours', val.toInt());
                },
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.directions_walk, color: Colors.grey),
            title: const Text('Время на сборы'),
            subtitle: Text('$_prepMinutes мин'),
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: _prepMinutes.toDouble(),
                min: 15,
                max: 120,
                divisions: 7,
                activeColor: const Color(0xFF9D4EDD),
                onChanged: (val) {
                  setState(() => _prepMinutes = val.toInt());
                  _saveSetting('prep_minutes', val.toInt());
                },
              ),
            ),
          ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('Пресет заданий'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.3,
            children: [
              _buildPresetCard('novice', 'Новичок', 'Одежда, обувь, дом', 3),
              _buildPresetCard('standard', 'Стандарт', '+ Бельё, костюмы, пробка', 5),
              _buildPresetCard('brave', 'Смелый', '+ 18+, прогулки, дилдо', 7),
              _buildPresetCard('max', 'Максимум', 'Всё, включая актив', 10),
            ],
          ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('Баллы и задания'),
          SwitchListTile(
            title: const Text('Ежедневные задания'),
            subtitle: const Text('Вода, осанка, голос, уход — каждый день'),
            value: _dailyEnabled,
            activeThumbColor: const Color(0xFF9D4EDD),
            onChanged: (val) {
              setState(() => _dailyEnabled = val);
              _saveSetting('daily_enabled', val);
            },
          ),
          ListTile(
            leading: const Icon(Icons.layers, color: Colors.grey),
            title: const Text('Одновременные задания'),
            subtitle: Text('Максимум: $_maxConcurrentTasks'),
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: _maxConcurrentTasks.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                activeColor: const Color(0xFF9D4EDD),
                onChanged: (val) {
                  setState(() => _maxConcurrentTasks = val.toInt());
                  _saveSetting('max_tasks', val.toInt());
                  _saveSetting('active_preset', 'custom');
                },
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.star, color: Colors.grey),
            title: const Text('Дневной лимит баллов'),
            subtitle: Text('Максимум: $_dailyPointLimit'),
            trailing: SizedBox(
              width: 120,
              child: Slider(
                value: _dailyPointLimit.toDouble(),
                min: 50,
                max: 500,
                divisions: 9,
                activeColor: const Color(0xFF9D4EDD),
                onChanged: (val) {
                  setState(() => _dailyPointLimit = val.toInt());
                  _saveSetting('daily_limit', val.toInt());
                },
              ),
            ),
          ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('Безопасность'),
          SwitchListTile(
            title: const Text('Чекбокс безопасности'),
            subtitle: const Text('Подтверждение перед стартом задания'),
            value: _showSafetyCheckbox,
            activeThumbColor: const Color(0xFF9D4EDD),
            onChanged: (val) {
              setState(() => _showSafetyCheckbox = val);
              _saveSetting('safety_checkbox', val);
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildPresetCard(String id, String name, String desc, int slots) {
    final active = _activePreset == id;
    return GestureDetector(
      onTap: () => _applyPreset(id),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? const Color(0xFF9D4EDD)
                : Colors.white.withValues(alpha: 0.1),
            width: active ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: active ? const Color(0xFFC77DFF) : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(desc,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const Spacer(),
            Text('Слотов: $slots',
                style: const TextStyle(
                    fontSize: 11, color: Color(0xFF9D4EDD))),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 15, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF9D4EDD),
            fontWeight: FontWeight.bold),
      ),
    );
  }
}