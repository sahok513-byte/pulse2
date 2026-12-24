import 'package:flutter/material.dart';
import 'app_locale.dart';
import 'belt_settings_screen.dart';
import 'icons/pulse_icons.dart';
import 'hypno_settings_screen.dart';
import 'notifications_settings_screen.dart';
import 'privacy_settings_screen.dart';
import 'schedule_settings_screen.dart';
import 'settings_icons.dart';
import 'stats_screen.dart';
import 'tasks_settings_screen.dart';
import 'toys_screen.dart';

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
          Text(
            t('Язык'),
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _langChip('ru', t('Русский'))),
              const SizedBox(width: 8),
              Expanded(child: _langChip('uk', t('Українська'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _langChip('en', t('English'))),
              const SizedBox(width: 8),
              Expanded(child: _langChip('de', t('Deutsch'))),
            ],
          ),
          const SizedBox(height: 20),
          _hubCard(
            iconKey: 'stats',
            title: t('Статистика'),
            subtitle: t('Баллы, стрик, достижения и графики'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const StatsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'privacy',
            title: t('Приватность'),
            subtitle: t('Иконка приложения и PIN-код'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacySettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'schedule',
            title: t('График и работа'),
            subtitle: t('Рабочее время, смены, сон'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ScheduleSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'tasks',
            title: t('Задания'),
            subtitle: t('Пресеты, категории, лимиты'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TasksSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'hypno',
            title: t('Гипноз'),
            subtitle: t('Длительность, музыка, голос, слова'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HypnoSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'belt',
            title: t('Пояс верности'),
            subtitle: t('Проверки и челлендж-отчёты'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BeltSettingsScreen()),
            ),
          ),
          _hubCard(
            iconKey: '',
            leading: const PulseIcon(PulseIcons.vibrator, size: 40),
            title: t('Игрушки 18+'),
            subtitle: t('Каталог, фильтры и избранное'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ToysScreen()),
            ),
          ),
          _hubCard(
            iconKey: 'notifications',
            title: t('Уведомления'),
            subtitle: t('Профиль, случайные пинки, напоминание'),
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
    Widget? leading,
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
            leading ?? getSettingsIcon(iconKey, size: 44),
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
