import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/strings_en.dart';
import 'l10n/strings_uk.dart';
import 'l10n/strings_de.dart';

class AppLocale extends ChangeNotifier {
  static final AppLocale instance = AppLocale._();
  AppLocale._();

  static const List<Locale> supportedLocales = [
    Locale('ru'),
    Locale('uk'),
    Locale('en'),
    Locale('de'),
  ];

  static const Map<String, String> languageNames = {
    'ru': 'Русский',
    'uk': 'Українська',
    'en': 'English',
    'de': 'Deutsch',
  };

  String _lang = 'ru';

  String get lang => _lang;
  Locale get locale => Locale(_lang);

  static const Map<String, Map<String, String>> _strings = {
    'en': stringsEn,
    'uk': stringsUk,
    'de': stringsDe,
  };

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_lang');
    if (saved != null && languageNames.containsKey(saved)) {
      _lang = saved;
    }
    notifyListeners();
  }

  Future<void> setLang(String lang) async {
    if (!languageNames.containsKey(lang) || _lang == lang) return;
    _lang = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', lang);
    notifyListeners();
  }

  String t(String key) {
    if (_lang == 'ru') return key;
    final dict = _strings[_lang];
    if (dict != null) {
      final v = dict[key];
      if (v != null) return v;
    }
    return key;
  }

  String tf(String key, Map<String, String> params) {
    var s = t(key);
    params.forEach((k, v) {
      s = s.replaceAll('{$k}', v);
    });
    return s;
  }
}