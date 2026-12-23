import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_icon_service.dart';
import 'app_locale.dart';
import 'challeng_engine.dart';
import 'database.dart';
import 'hypno_words_screen.dart';
import 'pin_lock.dart';
import 'reports_history_screen.dart';
import 'schedule_screen.dart';
import 'services.dart';
import 'settings_icons.dart';
import 'stats_screen.dart';
import 'top_toast.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    AppLocale.instance.addListener(_onLocale);
  }

  void _onLocale() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppLocale.instance.removeListener(_onLocale);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          Text(
            t('Настройки'),
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _sectionTitle(t('Язык')),
          Row(
            children: [
              Expanded(child: _langChip('ru', 'Русский')),
              const SizedBox(width: 8),
              Expanded(child: _langChip('uk', 'Українська')),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _langChip('en', 'English')),
              const SizedBox(width: 8),
              Expanded(child: _langChip('de', 'Deutsch')),
            ],
          ),
          const SizedBox(height: 20),
          _hubCard(
            iconKey: 'stats',
            title: 'Статистика',
            subtitle: 'Баллы, стрик, достижения и графики',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'privacy',
            title: 'Приватность',
            subtitle: 'Иконка приложения и PIN-код',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacySettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'schedule',
            title: 'График и работа',
            subtitle: 'Рабочее время, смены, сон',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScheduleSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'tasks',
            title: 'Задания',
            subtitle: 'Пресеты, категории, лимиты',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TasksSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'hypno',
            title: 'Гипноз',
            subtitle: 'Длительность, музыка, голос, слова',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HypnoSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'belt',
            title: 'Пояс верности',
            subtitle: 'Проверки и челлендж-отчёты',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BeltSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'notifications',
            title: 'Уведомления',
            subtitle: 'Профиль, случайные пинки, напоминание',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const NotificationsSettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langChip(String code, String label) {
    final selected = AppLocale.instance.lang == code;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => AppLocale.instance.setLang(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF5B2E7F) : const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: selected ? Colors.white : Colors.grey,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _hubCard({
    required String iconKey,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF9D4EDD).withOpacity(0.25)),
        ),
        child: Row(
          children: [
            getSettingsIcon(iconKey, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

Widget _sectionTitle(String title) => Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFFC77DFF),
          fontWeight: FontWeight.bold,
        ),
      ),
    );

class _SettingsSlider extends StatelessWidget {
  final String title;
  final String valueLabel;
  final IconData icon;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  const _SettingsSlider({
    required this.title,
    required this.valueLabel,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 15)),
              ),
              Text(
                valueLabel,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFFC77DFF),
                  fontWeight: FontWeight.w600,
                ),
              ),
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

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isLoading = true;
  String _appIconKey = 'pulse';
  String? _pin;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _appIconKey = prefs.getString('app_icon_key') ?? 'pulse';
      final pin = prefs.getString('app_pin');
      _pin = (pin != null && pin.isNotEmpty) ? pin : null;
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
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

  Future<void> _setPin() async {
    final result = await showPinSetup(context);
    if (result == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pin', result);
    if (!mounted) return;
    setState(() => _pin = result);
    showTopToast(context, 'PIN установлен', icon: Icons.lock_outline);
  }

  Future<void> _removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_pin');
    await prefs.remove('pin_fail_count');
    await prefs.remove('pin_lock_until');
    if (!mounted) return;
    setState(() => _pin = null);
    showTopToast(context, 'PIN удалён', icon: Icons.lock_open);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Приватность')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('Иконка приложения'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('app_icon', size: 44),
            title: const Text('Иконка приложения'),
            subtitle: Text(
              _appIconLabel(),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _showIconPicker,
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('PIN-код'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('pin', size: 44),
            title: const Text('PIN-код'),
            subtitle: Text(
              _pin != null ? 'Включён' : 'Выключен',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: Switch(
              value: _pin != null,
              activeColor: const Color(0xFF9D4EDD),
              onChanged: (v) async {
                if (v) {
                  await _setPin();
                } else {
                  await _removePin();
                }
              },
            ),
          ),
          if (_pin != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: _setPin,
                icon: const Icon(Icons.password, size: 18),
                label: const Text('Сменить PIN'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFC77DFF),
                  side: const BorderSide(color: Color(0xFF9D4EDD)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'При 5 неудачных попытках ввод блокируется на минуту, при 8 — на две, при 10 — на пять.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class ScheduleSettingsScreen extends StatefulWidget {
  const ScheduleSettingsScreen({super.key});

  @override
  State<ScheduleSettingsScreen> createState() =>
      _ScheduleSettingsScreenState();
}

class _ScheduleSettingsScreenState extends State<ScheduleSettingsScreen> {
  bool _isLoading = true;
  bool _workMode = true;
  String _workModeType = 'base';
  int _sleepHours = 8;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _workMode = prefs.getBool('work_mode') ?? true;
      _workModeType = prefs.getString('work_mode_type') ?? 'base';
      _sleepHours = prefs.getInt('sleep_hours') ?? 8;
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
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
              subtitle: const Text(
                'Только фон (пояс). Остальное — дома',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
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
              subtitle: const Text(
                'Одежда, практика, пробка на ношение',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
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
              subtitle: const Text(
                'Всё, кроме активных игрушек',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('График и работа')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: getSettingsIcon('work', size: 44),
            title: const Text('Учитывать рабочее время'),
            subtitle: const Text(
              'Не выдавать тяжёлые задания на работе',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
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
            subtitle: const Text(
              'Настроить дни и часы работы',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleScreen()),
              );
            },
          ),
          _SettingsSlider(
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
        ],
      ),
    );
  }
}

class TasksSettingsScreen extends StatefulWidget {
  const TasksSettingsScreen({super.key});

  @override
  State<TasksSettingsScreen> createState() => _TasksSettingsScreenState();
}

class _TasksSettingsScreenState extends State<TasksSettingsScreen> {
  bool _isLoading = true;
  String _taskPreset = 'max';
  int _maxTasks = 5;
  int _dailyLimit = 100;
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
    {'key': 'cuffs', 'title': 'Наручники'},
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
      _disabled = (prefs.getStringList('disabled_task_types') ?? []).toSet();
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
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
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: selected ? const Color(0xFFC77DFF) : Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Text(
              'Слотов: $slots',
              style: TextStyle(
                fontSize: 12,
                color: selected ? const Color(0xFFC77DFF) : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    final enabledCount = _categories.length - _disabled.length;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Задания')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('Пресеты'),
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
          const SizedBox(height: 8),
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
          _sectionTitle('Лимиты'),
          _SettingsSlider(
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
          _SettingsSlider(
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
        ],
      ),
    );
  }
}

class HypnoSettingsScreen extends StatefulWidget {
  const HypnoSettingsScreen({super.key});

  @override
  State<HypnoSettingsScreen> createState() => _HypnoSettingsScreenState();
}

class _HypnoSettingsScreenState extends State<HypnoSettingsScreen> {
  bool _isLoading = true;
  int _hypnoDurationMin = 60;
  bool _hypnoMusicEnabled = true;
  double _hypnoMusicVolume = 0.5;
  bool _hypnoVoiceEnabled = true;
  double _hypnoVoiceRate = 0.9;
  double _hypnoVoicePitch = 0.9;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _hypnoDurationMin = prefs.getInt('hypno_duration_min') ?? 60;
      _hypnoMusicEnabled = prefs.getBool('hypno_music_enabled') ?? true;
      _hypnoMusicVolume = prefs.getDouble('hypno_music_volume') ?? 0.5;
      _hypnoVoiceEnabled = prefs.getBool('hypno_voice_enabled') ?? true;
      _hypnoVoiceRate = prefs.getDouble('hypno_voice_rate') ?? 0.9;
      _hypnoVoicePitch = prefs.getDouble('hypno_voice_pitch') ?? 0.9;
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
    if (value is double) await prefs.setDouble(key, value);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Гипноз')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('Погружение'),
          _SettingsSlider(
            title: 'Длительность гипноза',
            valueLabel: '$_hypnoDurationMin мин',
            icon: Icons.blur_on,
            value: _hypnoDurationMin.toDouble(),
            min: 30,
            max: 180,
            divisions: 15,
            onChanged: (v) {
              setState(() => _hypnoDurationMin = v.round());
              _save('hypno_duration_min', v.round());
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Музыка'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Фоновая музыка'),
            subtitle: const Text(
              'assets/audio/music/hypno_bg.mp3',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _hypnoMusicEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _hypnoMusicEnabled = v);
              _save('hypno_music_enabled', v);
            },
          ),
          _SettingsSlider(
            title: 'Громкость музыки',
            valueLabel: '${(_hypnoMusicVolume * 100).round()}%',
            icon: Icons.music_note,
            value: _hypnoMusicVolume,
            min: 0,
            max: 1,
            divisions: 20,
            onChanged: (v) {
              setState(() => _hypnoMusicVolume = v);
              _save('hypno_music_volume', v);
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Голос'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Голос (TTS)'),
            subtitle: const Text(
              'Читает гипно-слова вслух',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _hypnoVoiceEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _hypnoVoiceEnabled = v);
              _save('hypno_voice_enabled', v);
            },
          ),
          _SettingsSlider(
            title: 'Скорость голоса',
            valueLabel: _hypnoVoiceRate.toStringAsFixed(2),
            icon: Icons.speed,
            value: _hypnoVoiceRate,
            min: 0.5,
            max: 1.5,
            divisions: 20,
            onChanged: (v) {
              setState(() => _hypnoVoiceRate = v);
              _save('hypno_voice_rate', v);
            },
          ),
          _SettingsSlider(
            title: 'Тон голоса',
            valueLabel: _hypnoVoicePitch.toStringAsFixed(2),
            icon: Icons.graphic_eq,
            value: _hypnoVoicePitch,
            min: 0.5,
            max: 1.5,
            divisions: 20,
            onChanged: (v) {
              setState(() => _hypnoVoicePitch = v);
              _save('hypno_voice_pitch', v);
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Гипно-слова'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('hypno_words', size: 44),
            title: const Text('Гипно-слова'),
            subtitle: const Text(
              'Фразы во время погружения',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HypnoWordsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class BeltSettingsScreen extends StatefulWidget {
  const BeltSettingsScreen({super.key});

  @override
  State<BeltSettingsScreen> createState() => _BeltSettingsScreenState();
}

class _BeltSettingsScreenState extends State<BeltSettingsScreen> {
  bool _isLoading = true;
  int _checkIntervalMin = 1440;
  bool _challengBody = true;
  bool _challengFace = false;
  Set<String> _disabledPlaces = ChallengEngine.defaultDisabledPlaces();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final placesList = prefs.getStringList('challeng_disabled_places');
    setState(() {
      _checkIntervalMin = prefs.getInt('check_interval_min') ?? 1440;
      _challengBody = prefs.getBool('challeng_body_inscription') ?? true;
      _challengFace = prefs.getBool('challeng_face') ?? false;
      _disabledPlaces = placesList != null
          ? placesList.toSet()
          : ChallengEngine.defaultDisabledPlaces();
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
  }

  Future<void> _togglePlace(String key) async {
    setState(() {
      if (_disabledPlaces.contains(key)) {
        _disabledPlaces.remove(key);
      } else {
        _disabledPlaces.add(key);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'challeng_disabled_places', _disabledPlaces.toList());
  }

  String _intervalLabel(int min) {
    if (min >= 1440) return '24 ч';
    if (min >= 60) return '${(min / 60).round()} ч';
    return '$min мин';
  }

  Widget _placeChip(String key, String title, bool enabled, bool extreme) {
    final activeColor =
        extreme ? const Color(0xFF7A2E2E) : const Color(0xFF5B2E7F);
    final borderColor = extreme
        ? Colors.redAccent.withValues(alpha: 0.7)
        : const Color(0xFF9D4EDD);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _togglePlace(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: enabled ? activeColor : const Color(0xFF222228),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: enabled ? borderColor : Colors.white12),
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
                fontWeight: enabled ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    final totalPlaces =
        ChallengEngine.basePlaces.length + ChallengEngine.extremePlaces.length;
    final enabledPlacesCount = totalPlaces - _disabledPlaces.length;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Пояс верности')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _sectionTitle('Интервал проверки'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 18, color: Colors.grey),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Интервал проверки',
                        style: TextStyle(fontSize: 15),
                      ),
                    ),
                    Text(
                      _intervalLabel(_checkIntervalMin),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFFC77DFF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _checkIntervalMin.clamp(1, 1440).toDouble(),
                  min: 1,
                  max: 1440,
                  divisions: 1439,
                  activeColor: const Color(0xFF9D4EDD),
                  inactiveColor: Colors.white12,
                  onChanged: (v) {
                    setState(() => _checkIntervalMin = v.round());
                    _save('check_interval_min', v.round());
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [1, 10, 60, 1440]
                      .map((m) => ChoiceChip(
                            label: Text(_intervalLabel(m)),
                            selected: _checkIntervalMin == m,
                            selectedColor: const Color(0xFF5B2E7F),
                            onSelected: (_) {
                              setState(() => _checkIntervalMin = m);
                              _save('check_interval_min', m);
                            },
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('belt', size: 44),
            title: const Text('История отчётов'),
            subtitle: const Text(
              'Фото-подтверждения и пропущенные проверки',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const ReportsHistoryScreen()),
              );
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Челлендж-отчёты'),
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined,
                    size: 18, color: Color(0xFFC77DFF)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Фото хранятся только на устройстве. Оценивай риски и не делай фото в опасных местах.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Надписи на теле'),
            subtitle: const Text(
              'Разрешить условия с надписью на теле (недоступно для экстремальных мест)',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _challengBody,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _challengBody = v);
              _save('challeng_body_inscription', v);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Открытое лицо'),
            subtitle: const Text(
              'Разрешить условия с фото без маскировки лица',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _challengFace,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _challengFace = v);
              _save('challeng_face', v);
            },
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(top: 8),
            title: Text(
              'Места для отчётов\n(включено: $enabledPlacesCount из $totalPlaces)',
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
              const Padding(
                padding: EdgeInsets.only(bottom: 8),
                child: Text(
                  'Базовые места',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChallengEngine.basePlaces.entries.map((entry) {
                  final enabled = !_disabledPlaces.contains(entry.key);
                  return _placeChip(entry.key, entry.value, enabled, false);
                }).toList(),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 14, bottom: 8),
                child: Text(
                  'Экстремальные места (по умолчанию выкл)',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChallengEngine.extremePlaces.entries.map((entry) {
                  final enabled = !_disabledPlaces.contains(entry.key);
                  return _placeChip(entry.key, entry.value, enabled, true);
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  bool _isLoading = true;
  bool _notifEnabled = true;
  int _notifHour = 21;
  bool _safetyCheckbox = true;
  String _notificationProfile = 'lark';
  bool _randomPingsEnabled = true;
  int _randomPingsPerDay = 4;
  int _activeStart = 8;
  int _activeEnd = 23;
  int _quietStart = 0;
  int _quietEnd = 7;
  bool _notifPermitted = true;
  int _scheduledPings = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final permitted = await isNotificationPermissionGranted();
    final pings = await countScheduledPings();
    if (!mounted) return;
    setState(() {
      _notifEnabled = prefs.getBool('notif_enabled') ?? true;
      _notifHour = prefs.getInt('notif_hour') ?? 21;
      _safetyCheckbox = prefs.getBool('safety_checkbox') ?? true;
      _notificationProfile = prefs.getString('notification_profile') ?? 'lark';
      _randomPingsEnabled = prefs.getBool('random_pings_enabled') ?? true;
      _randomPingsPerDay = prefs.getInt('random_pings_per_day') ?? 4;
      _activeStart = prefs.getInt('active_hours_start') ?? 8;
      _activeEnd = prefs.getInt('active_hours_end') ?? 23;
      _quietStart = prefs.getInt('quiet_hours_start') ?? 0;
      _quietEnd = prefs.getInt('quiet_hours_end') ?? 7;
      _notifPermitted = permitted;
      _scheduledPings = pings;
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
    if (value is int) await prefs.setInt(key, value);
  }

  Future<void> _refreshNotifStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final permitted = await isNotificationPermissionGranted();
    final pings = await countScheduledPings();
    if (!mounted) return;
    setState(() {
      _activeStart = prefs.getInt('active_hours_start') ?? 8;
      _activeEnd = prefs.getInt('active_hours_end') ?? 23;
      _quietStart = prefs.getInt('quiet_hours_start') ?? 0;
      _quietEnd = prefs.getInt('quiet_hours_end') ?? 7;
      _notifPermitted = permitted;
      _scheduledPings = pings;
    });
  }

  Future<void> _setNotificationProfile(String profile) async {
    setState(() => _notificationProfile = profile);
    await _save('notification_profile', profile);
    await applyNotificationProfile();
    final prefs = await SharedPreferences.getInstance();
    await scheduleDailyReminder(prefs.getInt('notif_hour') ?? 21);
    await scheduleRandomPings();
    await _refreshNotifStatus();
    if (!mounted) return;
    final label = profile == 'owl' ? 'Сова' : 'Жаворонок';
    showTopToast(
      context,
      _notifPermitted
          ? '$label · запланировано: $_scheduledPings'
          : '$label сохранён, но уведомления запрещены',
      icon: Icons.notifications_active,
    );
  }

  Future<void> _updateRandomPings() async {
    await _save('random_pings_enabled', _randomPingsEnabled);
    await _save('random_pings_per_day', _randomPingsPerDay);
    await scheduleRandomPings();
    await _refreshNotifStatus();
  }

  String _fmtHour(int h) => '${h.toString().padLeft(2, '0')}:00';

  Widget _profileChip(String key, String label, IconData icon) {
    final selected = _notificationProfile == key;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _setNotificationProfile(key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF5B2E7F) : const Color(0xFF222228),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16, color: selected ? Colors.white : Colors.grey),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: selected ? Colors.white : Colors.grey,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final t = AppLocale.instance.t;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Уведомления')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (!_notifPermitted)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2A1414),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.6)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      color: Colors.redAccent, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Уведомления запрещены в системе — напоминания не придут',
                      style: TextStyle(fontSize: 12, color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
          _sectionTitle('Профиль'),
          Row(
            children: [
              _profileChip('owl', 'Сова', Icons.nights_stay_outlined),
              const SizedBox(width: 10),
              _profileChip('lark', 'Жаворонок', Icons.wb_sunny_outlined),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Активные часы: ${_fmtHour(_activeStart)}–${_fmtHour(_activeEnd)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  'Тихие часы: ${_fmtHour(_quietStart)}–${_fmtHour(_quietEnd)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  'Запланировано пинков: $_scheduledPings',
                  style: TextStyle(
                    fontSize: 12,
                    color: _scheduledPings > 0
                        ? const Color(0xFFC77DFF)
                        : Colors.orangeAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Случайные напоминания'),
            subtitle: const Text(
              'Разные фразы в течение дня',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _randomPingsEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _randomPingsEnabled = v);
              _updateRandomPings();
            },
          ),
          _SettingsSlider(
            title: 'Напоминаний в день',
            valueLabel: '$_randomPingsPerDay',
            icon: Icons.notifications_active_outlined,
            value: _randomPingsPerDay.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: (v) {
              setState(() => _randomPingsPerDay = v.round());
              _updateRandomPings();
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Безопасность'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Чекбокс безопасности'),
            subtitle: const Text(
              'Подтверждение перед стартом задания',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _safetyCheckbox,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _safetyCheckbox = v);
              _save('safety_checkbox', v);
            },
          ),
          const Divider(color: Colors.white10),
          _sectionTitle('Вечернее напоминание'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Вечернее напоминание'),
            subtitle: Text(
              'Каждый день в $_notifHour:00',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _notifEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) async {
              setState(() => _notifEnabled = v);
              await _save('notif_enabled', v);
              if (v) {
                await scheduleDailyReminder(_notifHour);
                await scheduleRandomPings();
                await _refreshNotifStatus();
              }
            },
          ),
          _SettingsSlider(
            title: 'Час напоминания',
            valueLabel: '$_notifHour:00',
            icon: Icons.notifications_outlined,
            value: _notifHour.toDouble(),
            min: 18,
            max: 23,
            divisions: 5,
            onChanged: (v) async {
              setState(() => _notifHour = v.round());
              await _save('notif_hour', v.round());
              if (_notifEnabled) {
                await scheduleDailyReminder(_notifHour);
              }
            },
          ),
        ],
      ),
    );
  }
}