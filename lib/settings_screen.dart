import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_icon_service.dart';
import 'schedule_screen.dart';
import 'stats_screen.dart';
import 'services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  String _taskPreset = 'max';
  int _maxTasks = 5;
  int _dailyLimit = 100;
  bool _workMode = true;
  String _workModeType = 'base';
  bool _safetyCheckbox = true;
  String _appIconKey = 'pulse';
  bool _notifEnabled = true;
  int _notifHour = 21;
  int _sleepHours = 8;
  String _notificationProfile = 'lark';
  int _activeHoursStart = 12;
  int _activeHoursEnd = 3;
  int _quietHoursStart = 4;
  int _quietHoursEnd = 11;
  bool _randomPingsEnabled = true;
  int _randomPingsPerDay = 2;
  bool _hypnoEnabled = false;
  String _hypnoCategory = 'general';
  final TextEditingController _hypnoCustomController = TextEditingController();
  int _checkIntervalHours = 24;
  Set<String> _disabled = {};

  static const List<Map<String, dynamic>> _categories = [
    {'key': 'water', 'title': 'Вода'},
    {'key': 'posture', 'title': 'Осанка'},
    {'key': 'voice', 'title': 'Голос'},
    {'key': 'skincare', 'title': 'Уход за кожей'},
    {'key': 'clean_home', 'title': 'Уборка'},
    {'key': 'skirt', 'title': 'Юбка'},
    {'key': 'pants', 'title': 'Брюки'},
    {'key': 'jeans', 'title': 'Джинсы'},
    {'key': 'shorts', 'title': 'Шорты'},
    {'key': 'leggings', 'title': 'Лосины'},
    {'key': 'capri', 'title': 'Капри'},
    {'key': 'dress', 'title': 'Платье'},
    {'key': 'sarafan', 'title': 'Сарафан'},
    {'key': 'jumpsuit', 'title': 'Комбинезон'},
    {'key': 'tutu', 'title': 'Пачка'},
    {'key': 'blouse', 'title': 'Блузка/Рубашка'},
    {'key': 'top', 'title': 'Топ/Майка'},
    {'key': 'sweater', 'title': 'Свитер/Кофта'},
    {'key': 'bodysuit', 'title': 'Боди'},
    {'key': 'turtleneck', 'title': 'Водолазка'},
    {'key': 'oversized_shirt', 'title': 'Рубашка оверсайз'},
    {'key': 'tunic', 'title': 'Туника'},
    {'key': 'jacket', 'title': 'Куртка/Пиджак'},
    {'key': 'coat', 'title': 'Пальто/Плащ'},
    {'key': 'cardigan', 'title': 'Кардиган/Ветровка'},
    {'key': 'trench', 'title': 'Тренч'},
    {'key': 'puffer', 'title': 'Пуховик'},
    {'key': 'fur_coat', 'title': 'Шуба/Дублёнка'},
    {'key': 'panties_thong', 'title': 'Стринги'},
    {'key': 'panties_tanga', 'title': 'Танга'},
    {'key': 'panties_brazilian', 'title': 'Бразилиана'},
    {'key': 'panties_shorts', 'title': 'Шортики'},
    {'key': 'bra_bralette', 'title': 'Бралетт'},
    {'key': 'bra_pushup', 'title': 'Пуш-ап'},
    {'key': 'bra_balconette', 'title': 'Балконет'},
    {'key': 'bra_sport', 'title': 'Спортивный бюстгальтер'},
    {'key': 'stockings', 'title': 'Чулки'},
    {'key': 'tights', 'title': 'Колготки'},
    {'key': 'kneesocks', 'title': 'Гольфы'},
    {'key': 'garter_belt', 'title': 'Гартер-пояс'},
    {'key': 'lingerie_set', 'title': 'Комплект белья'},
    {'key': 'nightgown', 'title': 'Ночная сорочка'},
    {'key': 'pajamas', 'title': 'Пижама'},
    {'key': 'robe', 'title': 'Халат'},
    {'key': 'swimsuit', 'title': 'Купальник'},
    {'key': 'heels', 'title': 'Каблуки'},
    {'key': 'boots', 'title': 'Ботинки/Сапоги'},
    {'key': 'sneakers', 'title': 'Кроссовки'},
    {'key': 'sandals', 'title': 'Сандалии'},
    {'key': 'ballerinas', 'title': 'Балетки'},
    {'key': 'booties', 'title': 'Ботильоны'},
    {'key': 'home_shoes', 'title': 'Домашняя обувь'},
    {'key': 'slippers', 'title': 'Шлёпанцы'},
    {'key': 'makeup', 'title': 'Макияж'},
    {'key': 'glasses', 'title': 'Очки'},
    {'key': 'bag', 'title': 'Сумка/Рюкзак'},
    {'key': 'jewelry', 'title': 'Украшения'},
    {'key': 'hat', 'title': 'Головной убор'},
    {'key': 'scarf', 'title': 'Шарф/Платок'},
    {'key': 'gloves', 'title': 'Перчатки'},
    {'key': 'costume_maid', 'title': 'Костюм горничной'},
    {'key': 'costume_catgirl', 'title': 'Костюм кошкодевочки'},
    {'key': 'costume_nurse', 'title': 'Костюм медсестры'},
    {'key': 'costume_student', 'title': 'Костюм студентки'},
    {'key': 'costume_bunny', 'title': 'Костюм зайки'},
    {'key': 'costume_secretary', 'title': 'Костюм секретарши'},
    {'key': 'plug', 'title': 'Пробки'},
    {'key': 'tail_plug', 'title': 'Пробка с хвостом'},
    {'key': 'vibrating_plug', 'title': 'Вибропробка'},
    {'key': 'inflatable_plug', 'title': 'Инфляционная пробка'},
    {'key': 'jewel_plug', 'title': 'Ювелирная пробка'},
    {'key': 'beads', 'title': 'Бусы'},
    {'key': 'kegel_balls', 'title': 'Шарики Кегеля'},
    {'key': 'anal_douche', 'title': 'Подготовка (душ)'},
    {'key': 'dildo_anal', 'title': 'Дилдо (анал)'},
    {'key': 'dildo_oral', 'title': 'Дилдо (орал)'},
    {'key': 'prostate_massager', 'title': 'Стимулятор простаты'},
    {'key': 'gag', 'title': 'Кляп'},
    {'key': 'masturbator', 'title': 'Мастурбатор'},
    {'key': 'strapon', 'title': 'Страпон'},
    {'key': 'vibrator', 'title': 'Вибратор'},
    {'key': 'chastity', 'title': 'Пояс верности'},
    {'key': 'restraint', 'title': 'Фиксация'},
    {'key': 'spreader_bar', 'title': 'Спредер-бар'},
    {'key': 'paddle', 'title': 'Лопатка'},
    {'key': 'pump', 'title': 'Помпа'},
    {'key': 'nipple_clamps', 'title': 'Зажимы'},
    {'key': 'breast_forms', 'title': 'Накладная грудь'},
    {'key': 'collar', 'title': 'Ошейник'},
    {'key': 'blindfold', 'title': 'Повязка на глаза'},
    {'key': 'cuffs', 'title': 'Манжеты'},
    {'key': 'walk_plug', 'title': 'Прогулка с пробкой'},
    {'key': 'walk_heels', 'title': 'Прогулка на каблуках'},
    {'key': 'walk_skirt', 'title': 'Прогулка в юбке'},
    {'key': 'walk_costume', 'title': 'Прогулка в костюме'},
    {'key': 'walk_lingerie', 'title': 'Прогулка в белье'},
    {'key': 'walk_collar', 'title': 'Прогулка с ошейником'},
    {'key': 'walk_breast_forms', 'title': 'Прогулка с формами'},
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _taskPreset = prefs.getString('task_preset') ?? 'max';
      _maxTasks = prefs.getInt('max_tasks') ?? 5;
      _dailyLimit = prefs.getInt('daily_limit') ?? 100;
      _workMode = prefs.getBool('work_mode') ?? true;
      _workModeType = prefs.getString('work_mode_type') ?? 'base';
      _safetyCheckbox = prefs.getBool('safety_checkbox') ?? true;
      _appIconKey = prefs.getString('app_icon_key') ?? 'pulse';
      _notifEnabled = prefs.getBool('notif_enabled') ?? true;
      _notifHour = prefs.getInt('notif_hour') ?? 21;
      _sleepHours = prefs.getInt('sleep_hours') ?? 8;
      _notificationProfile =
          prefs.getString('notification_profile') ?? 'lark';
      _activeHoursStart = prefs.getInt('active_hours_start') ?? 12;
      _activeHoursEnd = prefs.getInt('active_hours_end') ?? 3;
      _quietHoursStart = prefs.getInt('quiet_hours_start') ?? 4;
      _quietHoursEnd = prefs.getInt('quiet_hours_end') ?? 11;
      _randomPingsEnabled =
          prefs.getBool('random_pings_enabled') ?? true;
      _randomPingsPerDay =
          prefs.getInt('random_pings_per_day') ?? 2;
      _hypnoEnabled = prefs.getBool('hypno_enabled') ?? false;
      _hypnoCategory =
          prefs.getString('hypno_category') ?? 'general';
      _hypnoCustomController.text =
          prefs.getString('hypno_custom') ?? '';
      _checkIntervalHours =
          prefs.getInt('check_interval_hours') ?? 24;
      _disabled = (prefs.getStringList('disabled_task_types') ?? []).toSet();
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
  }

  Future<void> _toggleCategory(String key) async {
    setState(() {
      if (_disabled.contains(key)) {
        _disabled.remove(key);
      } else {
        _disabled.add(key);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('disabled_task_types', _disabled.toList());
  }

  Future<void> _selectPreset(String preset, int slots) async {
    setState(() {
      _taskPreset = preset;
      _maxTasks = slots;
    });
    await _save('task_preset', preset);
    await _save('max_tasks', slots);
  }

  String _appIconLabel() {
    switch (_appIconKey) {
      case 'notes':
        return 'Заметки';
      case 'calendar':
        return 'Календарь';
      case 'utilities':
        return 'Утилиты';
      default:
        return 'Pulse';
    }
  }

  Future<void> _showIconPicker() async {
    const keys = ['pulse', 'notes', 'calendar', 'utilities'];
    const labels = {
      'pulse': 'Pulse (базовая)',
      'notes': 'Заметки (скрытная)',
      'calendar': 'Календарь (нейтральная)',
      'utilities': 'Утилиты (нейтральная)',
    };

    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF16161A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: keys
              .map((k) => ListTile(
            title: Text(labels[k]!),
            trailing: _appIconKey == k
                ? const Icon(Icons.check, color: Color(0xFFC77DFF))
                : null,
            onTap: () => Navigator.pop(ctx, k),
          ))
              .toList(),
        ),
      ),
    );

    if (picked == null || picked == _appIconKey) return;

    setState(() => _appIconKey = picked);
    await _save('app_icon_key', picked);
    try {
      await AppIconService.setAlias(picked);
    } catch (_) {}
  }

  @override
  void dispose() {
    _hypnoCustomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    final enabledCount = _categories.length - _disabled.length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          const Text('Настройки',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          // Статистика
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatsScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16161A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF9D4EDD).withOpacity(0.5),
                ),
              ),
              child: const Row(
                children: [
                  Icon(Icons.bar_chart, color: Color(0xFFC77DFF)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Статистика',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('Баллы, стрик, достижения и графики',
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          _sectionTitle('Приватность'),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.apps, color: Colors.grey),
            title: const Text('Иконка приложения'),
            subtitle: Text(_appIconLabel(),
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _showIconPicker,
          ),

          const Divider(color: Colors.white10),

          _sectionTitle('График и работа'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Учитывать рабочее время'),
            subtitle: const Text('Не выдавать тяжёлые задания на работе',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            value: _workMode,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _workMode = v);
              _save('work_mode', v);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.work_outline, color: Colors.grey),
            title: const Text('Режим на работе'),
            subtitle: Text(
              _workModeType == 'min'
                  ? 'Минимум'
                  : _workModeType == 'full'
                  ? 'Полный'
                  : 'Базовый',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _chooseWorkMode,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_month, color: Colors.grey),
            title: const Text('Мой график смен'),
            subtitle: const Text('Настроить дни и часы работы',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleScreen()),
              );
            },
          ),
          _sliderTile(
            title: 'Часов сна',
            valueLabel: '$_sleepHours ч',
            icon: Icons.bedtime_outlined,
            value: _sleepHours.toDouble(),
            min: 4,
            max: 12,
            divisions: 8,
            onChanged: (v) {
              setState(() => _sleepHours = v.round());
              _save('sleep_hours', v.round());
            },
          ),

          const Divider(color: Colors.white10),

          _sectionTitle('Пресет заданий'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _presetCard('novice', 'Новичок', 'Одежда, обувь, дом', 3),
              _presetCard('standard', 'Стандарт', '+ Бельё, костюмы, пробка', 5),
              _presetCard('brave', 'Смелый', '+ 18+, прогулки, уборка', 7),
              _presetCard('max', 'Максимум', 'Всё, включая актив', 10),
            ],
          ),

          const SizedBox(height: 16),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(top: 8),
            title: Text(
              'Тонкая настройка категорий\n(включено: $enabledCount из ${_categories.length})',
              style: const TextStyle(
                color: Color(0xFFC77DFF),
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            iconColor: const Color(0xFFC77DFF),
            collapsedIconColor: Colors.grey,
            shape: const Border(),
            collapsedShape: const Border(),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((c) {
                  final key = c['key'] as String;
                  final title = c['title'] as String;
                  final enabled = !_disabled.contains(key);
                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _toggleCategory(key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: enabled
                            ? const Color(0xFF5B2E7F)
                            : const Color(0xFF222228),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: enabled
                              ? const Color(0xFF9D4EDD)
                              : Colors.white12,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            enabled ? Icons.check : Icons.circle_outlined,
                            size: 15,
                            color: enabled ? Colors.white : Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 13,
                              color: enabled ? Colors.white : Colors.grey,
                              fontWeight: enabled
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),

          const Divider(color: Colors.white10),
          _sectionTitle('Баллы и задания'),

          _sliderTile(
            title: 'Одновременные задания',
            valueLabel: 'Максимум: $_maxTasks',
            icon: Icons.layers,
            value: _maxTasks.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (v) {
              setState(() => _maxTasks = v.round());
              _save('max_tasks', v.round());
            },
          ),
          _sliderTile(
            title: 'Дневной лимит баллов',
            valueLabel: 'Максимум: $_dailyLimit',
            icon: Icons.star,
            value: _dailyLimit.toDouble(),
            min: 50,
            max: 500,
            divisions: 18,
            onChanged: (v) {
              setState(() => _dailyLimit = v.round());
              _save('daily_limit', v.round());
            },
          ),

          const Divider(color: Colors.white10),
          _sectionTitle('Безопасность и уведомления'),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Чекбокс безопасности'),
            subtitle: const Text('Подтверждение перед стартом задания',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            value: _safetyCheckbox,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _safetyCheckbox = v);
              _save('safety_checkbox', v);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Вечернее напоминание'),
            subtitle: Text('Каждый день в $_notifHour:00',
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
            value: _notifEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _notifEnabled = v);
              _save('notif_enabled', v);
            },
          ),
          _sliderTile(
            title: 'Час напоминания',
            valueLabel: '$_notifHour:00',
            icon: Icons.notifications_outlined,
            value: _notifHour.toDouble(),
            min: 18,
            max: 23,
            divisions: 5,
            onChanged: (v) {
              setState(() => _notifHour = v.round());
              _save('notif_hour', v.round());
            },
          ),
          _sectionTitle('Профиль уведомлений'),
          DropdownButton<String>(
            value: _notificationProfile,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'lark', child: Text('Жаворонок')),
              DropdownMenuItem(value: 'owl', child: Text('Сова')),
              DropdownMenuItem(value: 'custom', child: Text('Свой')),
            ],
            onChanged: (value) async {
              if (value == null) return;
              setState(() => _notificationProfile = value);
              await _save('notification_profile', value);
              await applyNotificationProfile();
              if (value == 'lark' || value == 'owl') {
                final prefs = await SharedPreferences.getInstance();
                setState(() {
                  _activeHoursStart =
                      prefs.getInt('active_hours_start') ?? _activeHoursStart;
                  _activeHoursEnd =
                      prefs.getInt('active_hours_end') ?? _activeHoursEnd;
                  _quietHoursStart =
                      prefs.getInt('quiet_hours_start') ?? _quietHoursStart;
                  _quietHoursEnd =
                      prefs.getInt('quiet_hours_end') ?? _quietHoursEnd;
                });
              }
            },
          ),
          _sectionTitle('Активные часы'),
          _sliderTile(
            title: 'Начало',
            valueLabel: '$_activeHoursStart:00',
            icon: Icons.wb_sunny_outlined,
            value: _activeHoursStart.toDouble(),
            min: 0,
            max: 23,
            divisions: 23,
            onChanged: (v) {
              final value = v.round();
              setState(() => _activeHoursStart = value);
              _save('active_hours_start', value);
            },
          ),
          _sliderTile(
            title: 'Конец',
            valueLabel: '$_activeHoursEnd:00',
            icon: Icons.nights_stay_outlined,
            value: _activeHoursEnd.toDouble(),
            min: 0,
            max: 23,
            divisions: 23,
            onChanged: (v) {
              final value = v.round();
              setState(() => _activeHoursEnd = value);
              _save('active_hours_end', value);
            },
          ),
          _sectionTitle('Тихие часы'),
          _sliderTile(
            title: 'Начало',
            valueLabel: '$_quietHoursStart:00',
            icon: Icons.bedtime_outlined,
            value: _quietHoursStart.toDouble(),
            min: 0,
            max: 23,
            divisions: 23,
            onChanged: (v) {
              final value = v.round();
              setState(() => _quietHoursStart = value);
              _save('quiet_hours_start', value);
            },
          ),
          _sliderTile(
            title: 'Конец',
            valueLabel: '$_quietHoursEnd:00',
            icon: Icons.wb_twilight,
            value: _quietHoursEnd.toDouble(),
            min: 0,
            max: 23,
            divisions: 23,
            onChanged: (v) {
              final value = v.round();
              setState(() => _quietHoursEnd = value);
              _save('quiet_hours_end', value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Случайные пинки'),
            value: _randomPingsEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _randomPingsEnabled = v);
              _save('random_pings_enabled', v);
            },
          ),
          _sliderTile(
            title: 'В день',
            valueLabel: '$_randomPingsPerDay',
            icon: Icons.campaign_outlined,
            value: _randomPingsPerDay.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) {
              final value = v.round();
              setState(() => _randomPingsPerDay = value);
              _save('random_pings_per_day', value);
            },
          ),
          _sectionTitle('Гипно-слова'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Показывать фразы'),
            value: _hypnoEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _hypnoEnabled = v);
              _save('hypno_enabled', v);
            },
          ),
          DropdownButton<String>(
            value: _hypnoCategory,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'general', child: Text('Общие')),
              DropdownMenuItem(value: 'toy', child: Text('Toy')),
              DropdownMenuItem(value: 'oral', child: Text('Орал')),
              DropdownMenuItem(value: 'chastity', child: Text('Пояс верности')),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() => _hypnoCategory = value);
              _save('hypno_category', value);
            },
          ),
          TextField(
            controller: _hypnoCustomController,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Свои фразы',
              hintText: 'Каждая фраза с новой строки',
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () =>
                _save('hypno_custom', _hypnoCustomController.text),
            child: const Text('Сохранить'),
          ),
          _sectionTitle('Пояс'),
          _sliderTile(
            title: 'Интервал фото-проверки',
            valueLabel: '$_checkIntervalHours ч',
            icon: Icons.photo_camera_outlined,
            value: _checkIntervalHours.toDouble(),
            min: 6,
            max: 48,
            divisions: 42,
            onChanged: (v) {
              final value = v.round();
              setState(() => _checkIntervalHours = value);
              _save('check_interval_hours', value);
            },
          ),
        ],
      ),
    );
  }

  void _chooseWorkMode() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Минимум'),
              subtitle: const Text('Только фон (пояс). Остальное — дома',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              trailing: _workModeType == 'min'
                  ? const Icon(Icons.check, color: Color(0xFFC77DFF))
                  : null,
              onTap: () {
                setState(() => _workModeType = 'min');
                _save('work_mode_type', 'min');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Базовый'),
              subtitle: const Text('Одежда, практика, пробка на ношение',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              trailing: _workModeType == 'base'
                  ? const Icon(Icons.check, color: Color(0xFFC77DFF))
                  : null,
              onTap: () {
                setState(() => _workModeType = 'base');
                _save('work_mode_type', 'base');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Полный'),
              subtitle: const Text('Всё, кроме активных игрушек',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              trailing: _workModeType == 'full'
                  ? const Icon(Icons.check, color: Color(0xFFC77DFF))
                  : null,
              onTap: () {
                setState(() => _workModeType = 'full');
                _save('work_mode_type', 'full');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 10),
    child: Text(title,
        style: const TextStyle(
            fontSize: 16,
            color: Color(0xFFC77DFF),
            fontWeight: FontWeight.bold)),
  );

  Widget _presetCard(String key, String title, String subtitle, int slots) {
    final selected = _taskPreset == key;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _selectPreset(key, slots),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF9D4EDD)
                : Colors.white.withOpacity(0.08),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: selected ? const Color(0xFFC77DFF) : Colors.white,
                    )),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
            Text('Слотов: $slots',
                style: TextStyle(
                  fontSize: 12,
                  color: selected
                      ? const Color(0xFFC77DFF)
                      : Colors.grey[500],
                )),
          ],
        ),
      ),
    );
  }

  Widget _sliderTile({
    required String title,
    required String valueLabel,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: const TextStyle(fontSize: 15))),
              Text(valueLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFC77DFF),
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF9D4EDD),
              thumbColor: const Color(0xFFC77DFF),
              inactiveTrackColor: Colors.white12,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}