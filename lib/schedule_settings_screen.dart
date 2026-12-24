import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'schedule_screen.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';

class ScheduleSettingsScreen extends StatefulWidget {
  const ScheduleSettingsScreen({super.key});

  @override
  State<ScheduleSettingsScreen> createState() => _ScheduleSettingsScreenState();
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
    final t = AppLocale.instance.t;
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
              title: Text(t('Минимум')),
              subtitle: Text(
                t('Только фон (пояс). Остальное — дома'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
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
              title: Text(t('Базовый')),
              subtitle: Text(
                t('Одежда, практика, пробка на ношение'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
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
              title: Text(t('Полный')),
              subtitle: Text(
                t('Всё, кроме активных игрушек'),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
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
        title: Row(
          children: [
            getSettingsIcon('schedule', size: 24),
            const SizedBox(width: 8),
            Text(t('График и работа')),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: getSettingsIcon('work', size: 44),
            title: Text(t('Учитывать рабочее время')),
            subtitle: Text(
              t('Не выдавать тяжёлые задания на работе'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
            title: Text(t('Режим на работе')),
            subtitle: Text(
              _workModeType == 'min'
                  ? t('Минимум')
                  : _workModeType == 'full'
                      ? t('Полный')
                      : t('Базовый'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _chooseWorkMode,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_month, color: Colors.grey),
            title: Text(t('Мой график смен')),
            subtitle: Text(
              t('Настроить дни и часы работы'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScheduleScreen()),
              );
            },
          ),
          SettingsSlider(
            title: t('Часов сна'),
            valueLabel: t('{n} ч').replaceAll('{n}', '$_sleepHours'),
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
