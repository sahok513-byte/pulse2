import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_icon_service.dart';
import 'app_locale.dart';
import 'pin_lock.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';
import 'top_toast.dart';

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
        return AppLocale.instance.t('Заметки');
      case 'calendar':
        return AppLocale.instance.t('Календарь');
      case 'utilities':
        return AppLocale.instance.t('Утилиты');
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
                    title: Text(AppLocale.instance.t(labels[k]!)),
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
    showTopToast(context, AppLocale.instance.t('PIN установлен'),
        icon: Icons.lock_outline);
  }

  Future<void> _removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_pin');
    await prefs.remove('pin_fail_count');
    await prefs.remove('pin_lock_until');
    if (!mounted) return;
    setState(() => _pin = null);
    showTopToast(context, AppLocale.instance.t('PIN удалён'),
        icon: Icons.lock_open);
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
            getSettingsIcon('privacy', size: 24),
            const SizedBox(width: 8),
            Text(t('Приватность')),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsSectionTitle(t('Иконка приложения')),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('app_icon', size: 44),
            title: Text(t('Иконка приложения')),
            subtitle: Text(
              t(_appIconLabel()),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _showIconPicker,
          ),
          const Divider(color: Colors.white10),
          settingsSectionTitle(t('PIN-код')),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('pin', size: 44),
            title: Text(t('PIN-код')),
            subtitle: Text(
              _pin != null ? t('Включён') : t('Выключен'),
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
                label: Text(t('Сменить PIN')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFC77DFF),
                  side: const BorderSide(color: Color(0xFF9D4EDD)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            t('При 5 неудачных попытках ввод блокируется на минуту, при 8 — на две, при 10 — на пять.'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
