import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'icons/icons_gallery_screen.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';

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

  Widget _presetCard(
      String key, String title, String subtitle, int slots) {
    final selected = _taskPreset == key;
    final t = AppLocale.instance.t;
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
              '${t('Слотов')}: $slots',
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

  Widget _iconsEntry() {
    final t = AppLocale.instance.t;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const IconsGalleryScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFFC77DFF), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                t('Иконки'),
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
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
        title: Row(
          children: [
            getSettingsIcon('tasks', size: 24),
            const SizedBox(width: 8),
            Text(t('Задания')),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsSectionTitle(t('Пресеты')),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.25,
            children: [
              _presetCard('novice', t('Новичок'), t('Одежда, обувь, дом'), 3),
              _presetCard('standard', t('Стандарт'), t('+ Бельё, костюмы, пробка'), 5),
              _presetCard('brave', t('Смелый'), t('+ 18+, прогулки, уборка'), 7),
              _presetCard('max', t('Максимум'), t('Всё, включая актив'), 10),
            ],
          ),
          const SizedBox(height: 8),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(top: 8),
            title: Text(
              t('Тонкая настройка категорий') +
                  '\n(${t('включено')}: $enabledCount ${t('из')} ${_categories.length})',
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
                  final title = t(c['title'] as String);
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
          settingsSectionTitle(t('Лимиты')),
          SettingsSlider(
            title: t('Одновременные задания'),
            valueLabel: '${t('Максимум')}: $_maxTasks',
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
          SettingsSlider(
            title: t('Дневной лимит баллов'),
            valueLabel: '${t('Максимум')}: $_dailyLimit',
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
          settingsSectionTitle(t('Внешний вид')),
          _iconsEntry(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
