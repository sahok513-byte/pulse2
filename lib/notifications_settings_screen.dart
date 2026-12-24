import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'services.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';
import 'top_toast.dart';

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
    final t = AppLocale.instance.t;
    setState(() => _notificationProfile = profile);
    await _save('notification_profile', profile);
    await applyNotificationProfile();
    final prefs = await SharedPreferences.getInstance();
    await scheduleDailyReminder(prefs.getInt('notif_hour') ?? 21);
    await scheduleRandomPings();
    await _refreshNotifStatus();
    if (!mounted) return;
    final label = profile == 'owl' ? t('Сова') : t('Жаворонок');
    showTopToast(
      context,
      _notifPermitted
          ? '$label · ${t('запланировано')}: $_scheduledPings'
          : '$label ${t('сохранён, но уведомления запрещены')}',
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
        title: Row(
          children: [
            getSettingsIcon('notifications', size: 24),
            const SizedBox(width: 8),
            Text(t('Уведомления')),
          ],
        ),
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
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Colors.redAccent, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t('Уведомления запрещены в системе — напоминания не придут'),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
            ),
          settingsSectionTitle(t('Профиль')),
          Row(
            children: [
              _profileChip('owl', t('Сова'), Icons.nights_stay_outlined),
              const SizedBox(width: 10),
              _profileChip('lark', t('Жаворонок'), Icons.wb_sunny_outlined),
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
                  '${t('Активные часы')}: ${_fmtHour(_activeStart)}–${_fmtHour(_activeEnd)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '${t('Тихие часы')}: ${_fmtHour(_quietStart)}–${_fmtHour(_quietEnd)}',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  '${t('Запланировано пинков')}: $_scheduledPings',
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
            title: Text(t('Случайные напоминания')),
            subtitle: Text(
              t('Разные фразы в течение дня'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _randomPingsEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _randomPingsEnabled = v);
              _updateRandomPings();
            },
          ),
          SettingsSlider(
            title: t('Напоминаний в день'),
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
          settingsSectionTitle(t('Безопасность')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('Чекбокс безопасности')),
            subtitle: Text(
              t('Подтверждение перед стартом задания'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _safetyCheckbox,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _safetyCheckbox = v);
              _save('safety_checkbox', v);
            },
          ),
          const Divider(color: Colors.white10),
          settingsSectionTitle(t('Вечернее напоминание')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('Вечернее напоминание')),
            subtitle: Text(
              '${t('Каждый день в')} $_notifHour:00',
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
          SettingsSlider(
            title: t('Час напоминания'),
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
