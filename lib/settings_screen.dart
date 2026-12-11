import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_icon_service.dart';
import 'schedule_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  bool _isDisguised = false;
  bool _isWorkModeEnabled = true;
  String _workMode = 'base';
  int _maxConcurrentTasks = 5;
  bool _showSafetyCheckbox = true;
  int _dailyPointLimit = 100;
  int _sleepHours = 8;
  int _prepMinutes = 60;
  Map<String, bool> _disabledCategories = {};
  String _activePreset = 'custom';

  final List<Map<String, String>> _categories = [
    {'key': 'water', 'name': 'Вода'},
    {'key': 'posture', 'name': 'Осанка'},
    {'key': 'voice', 'name': 'Голос'},
    {'key': 'skincare', 'name': 'Уход за кожей'},
    {'key': 'skirt', 'name': 'Юбка'},
    {'key': 'pants', 'name': 'Брюки'},
    {'key': 'shorts', 'name': 'Шорты'},
    {'key': 'leggings', 'name': 'Лосины'},
    {'key': 'dress', 'name': 'Платье'},
    {'key': 'stockings', 'name': 'Чулки'},
    {'key': 'tights', 'name': 'Колготки'},
    {'key': 'lingerie', 'name': 'Нижнее бельё'},
    {'key': 'blouse', 'name': 'Блузка/Рубашка'},
    {'key': 'top', 'name': 'Топ/Майка'},
    {'key': 'sweater', 'name': 'Свитер/Кофта'},
    {'key': 'bodysuit', 'name': 'Боди'},
    {'key': 'jacket', 'name': 'Куртка/Пиджак'},
    {'key': 'coat', 'name': 'Пальто/Плащ'},
    {'key': 'cardigan', 'name': 'Кардиган/Ветровка'},
    {'key': 'heels', 'name': 'Каблуки/Туфли'},
    {'key': 'boots', 'name': 'Ботинки/Сапоги'},
    {'key': 'sneakers', 'name': 'Кроссовки'},
    {'key': 'sandals', 'name': 'Сандалии'},
    {'key': 'home_shoes', 'name': 'Домашняя обувь'},
    {'key': 'glasses', 'name': 'Очки'},
    {'key': 'bag', 'name': 'Сумка/Рюкзак'},
    {'key': 'jewelry', 'name': 'Украшения'},
    {'key': 'hat', 'name': 'Головной убор'},
    {'key': 'scarf', 'name': 'Шарф/Платок'},
    {'key': 'gloves', 'name': 'Перчатки'},
    {'key': 'makeup', 'name': 'Макияж'},
    {'key': 'costume_maid', 'name': 'Горничная'},
    {'key': 'costume_catgirl', 'name': 'Кошкодевочка'},
    {'key': 'costume_nurse', 'name': 'Медсестра'},
    {'key': 'costume_student', 'name': 'Студентка'},
    {'key': 'costume_bunny', 'name': 'Зайка'},
    {'key': 'costume_secretary', 'name': 'Секретарша'},
    {'key': 'plug', 'name': 'Пробки'},
    {'key': 'beads', 'name': 'Бусы'},
    {'key': 'dildo_anal', 'name': 'Дилдо (анал)'},
    {'key': 'dildo_oral', 'name': 'Дилдо (орал)'},
    {'key': 'vibrator', 'name': 'Вибраторы'},
    {'key': 'chastity', 'name': 'Пояса верности'},
    {'key': 'restraint', 'name': 'Фиксация'},
    {'key': 'nipple_clamps', 'name': 'Зажимы для сосков'},
    {'key': 'breast_forms', 'name': 'Накладная грудь'},
    {'key': 'collar', 'name': 'Ошейник'},
    {'key': 'blindfold', 'name': 'Повязка на глаза'},
    {'key': 'cuffs', 'name': 'Манжеты'},
    {'key': 'walk_plug', 'name': 'Прогулка: пробка'},
    {'key': 'walk_heels', 'name': 'Прогулка: каблуки'},
    {'key': 'walk_skirt', 'name': 'Прогулка: юбка'},
    {'key': 'walk_costume', 'name': 'Прогулка: костюм'},
    {'key': 'walk_lingerie', 'name': 'Прогулка: бельё'},
    {'key': 'walk_collar', 'name': 'Прогулка: ошейник'},
    {'key': 'walk_breast_forms', 'name': 'Прогулка: грудь'},
    {'key': 'clean_home', 'name': 'Уборка'},
  ];

  static const Set<String> _presetNovice = {
    'water', 'posture', 'voice', 'skincare',
    'skirt', 'pants', 'shorts', 'leggings', 'dress', 'stockings', 'tights', 'lingerie',
    'blouse', 'top', 'sweater', 'bodysuit', 'jacket', 'coat', 'cardigan',
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes',
    'glasses', 'bag', 'jewelry', 'hat', 'scarf', 'gloves', 'makeup',
  };
  static const Set<String> _presetStandard = {
    ..._presetNovice, 'plug', 'beads', 'collar', 'chastity',
    'costume_maid', 'costume_catgirl', 'costume_nurse', 'costume_student',
    'costume_bunny', 'costume_secretary',
  };
  static const Set<String> _presetBrave = {
    ..._presetStandard,
    'nipple_clamps', 'breast_forms', 'blindfold', 'cuffs', 'vibrator', 'restraint',
    'walk_plug', 'walk_heels', 'walk_skirt', 'walk_costume', 'walk_lingerie',
    'walk_collar', 'walk_breast_forms', 'clean_home',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final disabledStr = prefs.getString('disabled_categories') ?? '';
    final disabled = <String, bool>{};
    if (disabledStr.isNotEmpty) {
      for (final k in disabledStr.split(',')) {
        if (k.isNotEmpty) disabled[k] = true;
      }
    }
    bool disguised = false;
    try {
      disguised = await AppIconService.isDisguised();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _isDisguised = disguised;
      _isWorkModeEnabled = prefs.getBool('work_mode') ?? true;
      _workMode = prefs.getString('work_mode_type') ?? 'base';
      _maxConcurrentTasks = prefs.getInt('max_tasks') ?? 5;
      _showSafetyCheckbox = prefs.getBool('safety_checkbox') ?? true;
      _dailyPointLimit = prefs.getInt('daily_limit') ?? 100;
      _sleepHours = prefs.getInt('sleep_hours') ?? 8;
      _prepMinutes = prefs.getInt('prep_minutes') ?? 60;
      _disabledCategories = disabled;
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
        enabled = _categories.map((c) => c['key']!).toSet();
        slots = 10;
        break;
      default:
        return;
    }
    final disabled = <String, bool>{};
    for (final c in _categories) {
      if (!enabled.contains(c['key'])) disabled[c['key']!] = true;
    }
    setState(() {
      _disabledCategories = disabled;
      _maxConcurrentTasks = slots;
      _activePreset = presetId;
    });
    await _saveSetting('disabled_categories', disabled.keys.join(','));
    await _saveSetting('max_tasks', slots);
    await _saveSetting('active_preset', presetId);
  }

  Future<void> _toggleCategory(String key) async {
    setState(() {
      if (_disabledCategories[key] == true) {
        _disabledCategories.remove(key);
      } else {
        _disabledCategories[key] = true;
      }
      _activePreset = 'custom';
    });
    await _saveSetting('disabled_categories', _disabledCategories.keys.join(','));
    await _saveSetting('active_preset', 'custom');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final enabledCount =
        _categories.where((c) => _disabledCategories[c['key']] != true).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Настройки', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          _buildSectionTitle('Приватность'),
          SwitchListTile(
            title: const Text('Скрытая иконка «Заметки»'),
            subtitle: const Text('Иконка и имя на рабочем столе сменятся за несколько секунд'),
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
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen()));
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
              _buildPresetCard('novice', 'Новичок', 'Практики, одежда, обувь', 3),
              _buildPresetCard('standard', 'Стандарт', '+ Пробка, костюмы, пояс', 5),
              _buildPresetCard('brave', 'Смелый', '+ 18+, прогулки, уборка', 7),
              _buildPresetCard('max', 'Максимум', 'Всё, включая актив', 10),
            ],
          ),
          const SizedBox(height: 10),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'Тонкая настройка категорий (включено: $enabledCount из ${_categories.length})',
              style: const TextStyle(fontSize: 14, color: Color(0xFF9D4EDD), fontWeight: FontWeight.bold),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  children: _categories.map((cat) {
                    final enabled = _disabledCategories[cat['key']] != true;
                    return Padding(
                      padding: const EdgeInsets.all(4),
                      child: FilterChip(
                        label: Text(
                          cat['name']!,
                          style: TextStyle(fontSize: 12, color: enabled ? Colors.white : Colors.grey),
                        ),
                        selected: enabled,
                        selectedColor: const Color(0xFF9D4EDD).withValues(alpha: 0.4),
                        checkmarkColor: Colors.white,
                        backgroundColor: const Color(0xFF16161A),
                        onSelected: (_) => _toggleCategory(cat['key']!),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white10),

          _buildSectionTitle('Баллы и задания'),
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
            color: active ? const Color(0xFF9D4EDD) : Colors.white.withValues(alpha: 0.1),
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
            Text(desc, style: const TextStyle(fontSize: 11, color: Colors.grey)),
            const Spacer(),
            Text('Слотов: $slots', style: const TextStyle(fontSize: 11, color: Color(0xFF9D4EDD))),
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
        style: const TextStyle(fontSize: 14, color: Color(0xFF9D4EDD), fontWeight: FontWeight.bold),
      ),
    );
  }
}