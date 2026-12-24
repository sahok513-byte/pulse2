import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'challeng_engine.dart';
import 'reports_history_screen.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';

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
    if (min >= 1440) return AppLocale.instance.tf('{n} ч', {'n': '24'});
    if (min >= 60) {
      return AppLocale.instance.tf('{n} ч', {'n': '${(min / 60).round()}'});
    }
    return AppLocale.instance.tf('{n} мин', {'n': '$min'});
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
        title: Row(
          children: [
            getSettingsIcon('belt', size: 24),
            const SizedBox(width: 8),
            Text(t('Пояс верности')),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsSectionTitle(t('Интервал проверки')),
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
                    Expanded(
                      child: Text(
                        t('Интервал проверки'),
                        style: const TextStyle(fontSize: 15),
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
            title: Text(t('История отчётов')),
            subtitle: Text(
              t('Фото-подтверждения и пропущенные проверки'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
          settingsSectionTitle(t('Челлендж-отчёты')),
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined,
                    size: 18, color: Color(0xFFC77DFF)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t('Фото хранятся только на устройстве. Оценивай риски и не делай фото в опасных местах.'),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('Надписи на теле')),
            subtitle: Text(
              t('Разрешить условия с надписью на теле (недоступно для экстремальных мест)'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
            title: Text(t('Открытое лицо')),
            subtitle: Text(
              t('Разрешить условия с фото без маскировки лица'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
              '${t('Места для отчётов')}\n(${t('включено')}: $enabledPlacesCount ${t('из')} $totalPlaces)',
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
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  t('Базовые места'),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChallengEngine.basePlaces.entries.map((entry) {
                  final enabled = !_disabledPlaces.contains(entry.key);
                  return _placeChip(entry.key, t(entry.value), enabled, false);
                }).toList(),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 8),
                child: Text(
                  t('Экстремальные места (по умолчанию выкл)'),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ChallengEngine.extremePlaces.entries.map((entry) {
                  final enabled = !_disabledPlaces.contains(entry.key);
                  return _placeChip(entry.key, t(entry.value), enabled, true);
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
