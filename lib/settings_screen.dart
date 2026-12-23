import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'belt_settings_screen.dart';
import 'hypno_settings_screen.dart';
import 'notifications_settings_screen.dart';
import 'privacy_settings_screen.dart';
import 'schedule_settings_screen.dart';
import 'settings_icons.dart';
import 'stats_screen.dart';
import 'tasks_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  String _lang = 'ru';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _lang = prefs.getString('app_lang') ?? 'ru';
      _isLoading = false;
    });
  }

  Future<void> _setLang(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', code);
    setState(() => _lang = code);
    AppLocale.instance.setLocale(code);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          const Text(
            'Настройки',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          _sectionTitle('Общее'),
          _langPicker(),
          const SizedBox(height: 12),
          _tile(
            iconKey: 'stats',
            title: 'Статистика',
            subtitle: 'Баллы, стрик, достижения и графики',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatsScreen()),
              );
            },
          ),

          const SizedBox(height: 20),
          _sectionTitle('Разделы'),
          _tile(
            iconKey: 'privacy',
            title: 'Приватность',
            subtitle: 'PIN-код, иконка приложения',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacySettingsScreen(),
                ),
              );
            },
          ),
          _tile(
            iconKey: 'schedule',
            title: 'График и работа',
            subtitle: 'Смены, рабочее время, сон',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScheduleSettingsScreen(),
                ),
              );
            },
          ),
          _tile(
            iconKey: 'tasks',
            title: 'Задания',
            subtitle: 'Пресеты, категории, лимиты',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TasksSettingsScreen(),
                ),
              );
            },
          ),
          _tile(
            iconKey: 'hypno',
            title: 'Гипноз',
            subtitle: 'Длительность, музыка, голос, слова',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HypnoSettingsScreen(),
                ),
              );
            },
          ),
          _tile(
            iconKey: 'belt',
            title: 'Пояс верности',
            subtitle: 'Проверки, отчёты, челленджи',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const BeltSettingsScreen(),
                ),
              );
            },
          ),
          _tile(
            iconKey: 'notifications',
            title: 'Уведомления',
            subtitle: 'Профиль, пинки, напоминания',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationsSettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          color: Color(0xFFC77DFF),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _langPicker() {
    const langs = [
      {'code': 'ru', 'label': 'Русский'},
      {'code': 'uk', 'label': 'Українська'},
      {'code': 'en', 'label': 'English'},
      {'code': 'de', 'label': 'Deutsch'},
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: langs.map((l) {
        final selected = _lang == l['code'];
        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _setLang(l['code']!),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFF5B2E7F)
                  : const Color(0xFF222228),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
              ),
            ),
            child: Text(
              l['label']!,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _tile({
    required String iconKey,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF16161A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
          ),
          child: Row(
            children: [
              getSettingsIcon(iconKey, size: 46),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}