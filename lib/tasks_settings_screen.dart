import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'icons/icons_gallery_screen.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';
import 'task_presets.dart';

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = prefs.getString('task_preset') ?? 'max';
    final disabled = normalizeDisabledTaskTypes(
      prefs.getStringList('disabled_task_types') ?? const [],
    );
    setState(() {
      _maxTasks = prefs.getInt('max_tasks') ?? 5;
      _dailyLimit = prefs.getInt('daily_limit') ?? 100;
      _disabled = disabled;
      _taskPreset = effectivePreset(saved, disabled);
      _isLoading = false;
    });
  }

  Future<void> _save(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is int) await prefs.setInt(key, value);
  }

  Future<void> _persistDisabled() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _disabled.toList()..sort();
    await prefs.setStringList('disabled_task_types', list);
    await prefs.setString('task_preset', _taskPreset);
  }

  Future<void> _toggleCategory(String key) async {
    setState(() {
      if (_disabled.contains(key)) {
        _disabled.remove(key);
      } else {
        _disabled.add(key);
      }
      _taskPreset = 'custom';
    });
    await _persistDisabled();
  }

  Future<void> _toggleGroup(TaskCategoryGroup group, bool enable) async {
    setState(() {
      if (enable) {
        _disabled.removeAll(group.keys);
      } else {
        _disabled.addAll(group.keys);
      }
      _taskPreset = 'custom';
    });
    await _persistDisabled();
  }

  Future<void> _selectPreset(String preset, int slots) async {
    final disabled = disabledForPreset(preset);
    setState(() {
      _taskPreset = preset;
      _maxTasks = slots;
      _disabled = disabled;
    });
    await _save('task_preset', preset);
    await _save('max_tasks', slots);
    await _persistDisabled();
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

  Widget _customPresetBadge() {
    final t = AppLocale.instance.t;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          const Icon(Icons.tune, color: Color(0xFFC77DFF), size: 18),
          const SizedBox(width: 8),
          Text(
            t('Свой набор'),
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _groupTile(TaskCategoryGroup group) {
    final t = AppLocale.instance.t;
    final enabledCount =
        group.keys.where((k) => !_disabled.contains(k)).length;
    final total = group.keys.length;
    final allEnabled = enabledCount == total;
    final anyEnabled = enabledCount > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ExpansionTile(
          key: PageStorageKey<String>('task_group_${group.key}'),
          tilePadding: const EdgeInsets.only(left: 8, right: 8),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          shape: const Border(),
          collapsedShape: const Border(),
          iconColor: const Color(0xFFC77DFF),
          collapsedIconColor: Colors.grey,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(
            t(group.title),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: anyEnabled ? Colors.white : Colors.grey,
            ),
          ),
          subtitle: Text(
            '${t('включено')}: $enabledCount ${t('из')} $total',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          trailing: Switch(
            value: allEnabled,
            activeThumbColor: const Color(0xFFC77DFF),
            activeTrackColor: const Color(0xFF9D4EDD),
            onChanged: (v) => _toggleGroup(group, v),
          ),
          children: group.keys.map((key) {
            final title = taskCategoryTitles[key] ?? key;
            final enabled = !_disabled.contains(key);
            return CheckboxListTile(
              dense: true,
              visualDensity: VisualDensity.compact,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              checkboxShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              activeColor: const Color(0xFF9D4EDD),
              checkColor: Colors.white,
              side: const BorderSide(color: Colors.grey),
              value: enabled,
              title: Text(
                t(title),
                style: TextStyle(
                  fontSize: 13,
                  color: enabled ? Colors.white : Colors.grey,
                ),
              ),
              onChanged: (_) => _toggleCategory(key),
            );
          }).toList(),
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
    final enabledCount = taskAllCategories
        .where((k) => !_disabled.contains(k))
        .length;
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
              _presetCard(
                'novice',
                t('Новичок'),
                t(taskPresetSubtitles['novice']!),
                taskPresetSlots['novice']!,
              ),
              _presetCard(
                'standard',
                t('Стандарт'),
                t(taskPresetSubtitles['standard']!),
                taskPresetSlots['standard']!,
              ),
              _presetCard(
                'brave',
                t('Смелый'),
                t(taskPresetSubtitles['brave']!),
                taskPresetSlots['brave']!,
              ),
              _presetCard(
                'max',
                t('Максимум'),
                t(taskPresetSubtitles['max']!),
                taskPresetSlots['max']!,
              ),
            ],
          ),
          if (_taskPreset == 'custom') _customPresetBadge(),
          const SizedBox(height: 8),
          settingsSectionTitle(t('Тонкая настройка категорий')),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${t('включено')}: $enabledCount ${t('из')} ${taskAllCategories.length}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),
          ...taskCategoryGroups.map(_groupTile),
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
