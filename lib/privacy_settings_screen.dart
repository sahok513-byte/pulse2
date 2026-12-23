import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_icon_service.dart';
import 'pin_lock.dart';
import 'settings_icons.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isLoading = true;
  bool _pinEnabled = false;
  String _appIconKey = 'pulse';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _pinEnabled = (prefs.getString('app_pin') ?? '').isNotEmpty;
      _appIconKey = prefs.getString('app_icon_key') ?? 'pulse';
      _isLoading = false;
    });
  }

  Future<void> _togglePin(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value) {
      final pin = await showPinSetup(context);
      if (pin != null && pin.isNotEmpty) {
        await prefs.setString('app_pin', pin);
        if (mounted) setState(() => _pinEnabled = true);
      }
    } else {
      await prefs.remove('app_pin');
      await prefs.remove('pin_fail_count');
      await prefs.remove('pin_lock_until');
      if (mounted) setState(() => _pinEnabled = false);
    }
  }

  Future<void> _changePin() async {
    final pin = await showPinSetup(context);
    if (pin != null && pin.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_pin', pin);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN-код обновлён')),
        );
      }
    }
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
              .map(
                (k) => ListTile(
                  title: Text(labels[k]!),
                  trailing: _appIconKey == k
                      ? const Icon(Icons.check, color: Color(0xFFC77DFF))
                      : null,
                  onTap: () => Navigator.pop(ctx, k),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (picked == null || picked == _appIconKey) return;
    setState(() => _appIconKey = picked);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_icon_key', picked);
    try {
      await AppIconService.setAlias(picked);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F0F13),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Приватность'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _tileShell(
            iconKey: 'app_icon',
            title: 'Иконка приложения',
            subtitle: _appIconLabel(),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: _showIconPicker,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: getSettingsIcon('pin', size: 46),
            title: const Text('PIN-код'),
            subtitle: const Text(
              'Запрашивать 4 цифры при запуске',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _pinEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: _togglePin,
          ),
          if (_pinEnabled)
            Padding(
              padding: const EdgeInsets.only(left: 60, top: 4),
              child: TextButton(
                onPressed: _changePin,
                child: const Text(
                  'Сменить PIN-код',
                  style: TextStyle(color: Color(0xFFC77DFF)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tileShell({
    required String iconKey,
    required String title,
    required String subtitle,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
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
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}