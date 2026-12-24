import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'hypno_words_screen.dart';
import 'settings_icons.dart';
import 'settings_widgets.dart';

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
        title: Row(
          children: [
            getSettingsIcon('hypno', size: 24),
            const SizedBox(width: 8),
            Text(t('Гипноз')),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          settingsSectionTitle(t('Погружение')),
          SettingsSlider(
            title: t('Длительность гипноза'),
            valueLabel: '$_hypnoDurationMin ${t('мин')}',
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
          settingsSectionTitle(t('Музыка')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('Фоновая музыка')),
            subtitle: Text(
              'assets/audio/music/hypno_bg.mp3',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _hypnoMusicEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _hypnoMusicEnabled = v);
              _save('hypno_music_enabled', v);
            },
          ),
          SettingsSlider(
            title: t('Громкость музыки'),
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
          settingsSectionTitle(t('Голос')),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t('Голос (TTS)')),
            subtitle: Text(
              t('Читает гипно-слова вслух'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _hypnoVoiceEnabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) {
              setState(() => _hypnoVoiceEnabled = v);
              _save('hypno_voice_enabled', v);
            },
          ),
          SettingsSlider(
            title: t('Скорость голоса'),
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
          SettingsSlider(
            title: t('Тон голоса'),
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
          settingsSectionTitle(t('Гипно-слова')),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: getSettingsIcon('hypno_words', size: 44),
            title: Text(t('Гипно-слова')),
            subtitle: Text(
              t('Фразы во время погружения'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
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
