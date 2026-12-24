import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/strings_extra.dart';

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

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('app_lang');
    if (saved != null && languageNames.containsKey(saved)) {
      _lang = saved;
    }
    notifyListeners();
  }

  Future<void> setLang(String lang) async {
    if (!languageNames.containsKey(lang)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_lang', lang);
    _lang = lang;
    notifyListeners();
  }

  String t(String key) {
    if (_lang == 'ru') return _ru[key] ?? key;
    final dict = _strings[_lang];
    if (dict != null) {
      final v = dict[key];
      if (v != null) return v;
    }
    final en = _strings['en'];
    if (en != null) {
      final v = en[key];
      if (v != null) return v;
    }
    return _ru[key] ?? key;
  }

  String tf(String key, Map<String, String> params) {
    var s = t(key);
    params.forEach((k, v) {
      s = s.replaceAll('{$k}', v);
    });
    return s;
  }

  static final Map<String, Map<String, String>> _strings = {
    'en': {
      'Сегодня': 'Today',
      'Дневник': 'Diary',
      'Гардероб': 'Wardrobe',
      'Награды': 'Rewards',
      'Настройки': 'Settings',
      'Свободное время': 'Free time',
      'На работе': 'At work',
      'Баллы': 'Points',
      'Стрик': 'Streak',
      'Активно': 'Active',
      'Предметов': 'Items',
      'Проверка пояса': 'Belt check',
      'Подтверди, что пояс на тебе': 'Confirm the belt is on you',
      'Открыть': 'Open',
      'ОСОБЫЕ': 'SPECIAL',
      'Ежедневные': 'Daily',
      'В процессе': 'In progress',
      'Запланировано': 'Planned',
      'Выполнено': 'Done',
      'Провалено': 'Failed',
      'Пусто. Нажми на кубик, чтобы сгенерировать задание.':
          'Empty. Tap the dice to generate a task.',
      'Требуется фото-отчёт': 'Photo report required',
      'Начать': 'Start',
      'Стоп': 'Stop',
      'Отмена': 'Cancel',
      'Сохранить': 'Save',
      'Удалить': 'Delete',
      'Добавить': 'Add',
      'Назад': 'Back',
      'Да': 'Yes',
      'Нет': 'No',
      'Закрыть': 'Close',
      'Язык': 'Language',
      'Гипноз': 'Hypnosis',
      'Погружение': 'Induction',
      'Телефон': 'Phone',
      'VR-очки': 'VR headset',
      'В гипнозе': 'In hypnosis',
      'В гипнозе:': 'In hypnosis:',
      'Пояс верности': 'Chastity belt',
      'Наручники': 'Handcuffs',
      'Сейчас: до {time}': 'Now: until {time}',
      'Сегодня: {time}': 'Today: {time}',
      'Завтра: {time}': 'Tomorrow: {time}',
      '{date}: {time}': '{date}: {time}',
      'Выходной': 'Day off',
      'Лечь: {time}': 'Bed: {time}',
      'Встать: {time}': 'Wake: {time}',
      'Профиль': 'Profile',
      'Сова': 'Owl',
      'Жаворонок': 'Lark',
      'Случайные напоминания': 'Random reminders',
      'Разные фразы в течение дня': 'Random phrases during the day',
      'Напоминаний в день': 'Reminders per day',
      'Начало смены': 'Shift start',
      'Конец смены': 'Shift end',
      'Применить': 'Apply',
      'Идёт погружение — нажми, чтобы открыть':
          'Induction in progress — tap to open',
      'Нажми, чтобы настроить и начать': 'Tap to configure and start',
      'Пока пусто — добавь таски перед стартом':
          'Nothing yet — add tasks before starting',
      'Гипноз завершён! +{reward} ⭐': 'Hypnosis complete! +{reward} ⭐',
      'Гипноз прерван. Штраф: −{penalty} ⭐':
          'Hypnosis interrupted. Penalty: −{penalty} ⭐',
      'Пропущена проверка пояса: +24 ч носки': 'Missed belt check: +24h wear',
      'Пропущена проверка пояса: −100 ⭐': 'Missed belt check: −100 ⭐',
      'Нет доступных заданий (все слоты заняты или категории отключены)':
          'No available tasks (all slots busy or categories disabled)',
      'Дневной лимит баллов достигнут ({earned}/{limit}). Продолжишь завтра.':
          'Daily points limit reached ({earned}/{limit}). Continue tomorrow.',
      'Задание продлено': 'Task extended',
      'Комбо собрано: {title}': 'Combo assembled: {title}',
      'Итоги ночи: провалено {failed}, зачтено автоматически {autoDone}':
          'Night summary: failed {failed}, auto-completed {autoDone}',
      ...extraEn,
    },
    'uk': {
      'Сегодня': 'Сьогодні',
      'Дневник': 'Щоденник',
      'Гардероб': 'Гардероб',
      'Награды': 'Нагороди',
      'Настройки': 'Налаштування',
      'Свободное время': 'Вільний час',
      'На работе': 'На роботі',
      'Баллы': 'Бали',
      'Стрик': 'Стрік',
      'Активно': 'Активно',
      'Предметов': 'Предметів',
      'Проверка пояса': 'Перевірка пояса',
      'Открыть': 'Відкрити',
      'ОСОБЫЕ': 'ОСОБЛИВІ',
      'Ежедневные': 'Щоденні',
      'В процессе': 'В процесі',
      'Запланировано': 'Заплановано',
      'Выполнено': 'Виконано',
      'Провалено': 'Провалено',
      'Начать': 'Почати',
      'Стоп': 'Стоп',
      'Отмена': 'Скасувати',
      'Сохранить': 'Зберегти',
      'Удалить': 'Видалити',
      'Добавить': 'Додати',
      'Назад': 'Назад',
      'Да': 'Так',
      'Нет': 'Ні',
      'Закрыть': 'Закрити',
      'Язык': 'Мова',
      'Сейчас: до {time}': 'Зараз: до {time}',
      'Сегодня: {time}': 'Сьогодні: {time}',
      'Завтра: {time}': 'Завтра: {time}',
      'Выходной': 'Вихідний',
      'Лечь: {time}': 'Лягти: {time}',
      'Встать: {time}': 'Встати: {time}',
      'Профиль': 'Профіль',
      'Сова': 'Сова',
      'Жаворонок': 'Жайворонок',
      'Случайные напоминания': 'Випадкові нагадування',
      'Напоминаний в день': 'Нагадувань на день',
      'Начало смены': 'Початок зміни',
      'Конец смены': 'Кінець зміни',
      'Применить': 'Застосувати',
      'Наручники': 'Наручники',
      ...extraUk,
    },
    'de': {
      'Сегодня': 'Heute',
      'Дневник': 'Tagebuch',
      'Гардероб': 'Garderobe',
      'Награды': 'Belohnungen',
      'Настройки': 'Einstellungen',
      'Свободное время': 'Freizeit',
      'На работе': 'Bei der Arbeit',
      'Баллы': 'Punkte',
      'Стрик': 'Streak',
      'Активно': 'Aktiv',
      'Предметов': 'Gegenstände',
      'Проверка пояса': 'Gürtelprüfung',
      'Открыть': 'Öffnen',
      'ОСОБЫЕ': 'BESONDERE',
      'Ежедневные': 'Täglich',
      'В процессе': 'In Bearbeitung',
      'Запланировано': 'Geplant',
      'Выполнено': 'Erledigt',
      'Провалено': 'Fehlgeschlagen',
      'Начать': 'Starten',
      'Стоп': 'Stopp',
      'Отмена': 'Abbrechen',
      'Сохранить': 'Speichern',
      'Удалить': 'Löschen',
      'Добавить': 'Hinzufügen',
      'Назад': 'Zurück',
      'Да': 'Ja',
      'Нет': 'Nein',
      'Закрыть': 'Schließen',
      'Язык': 'Sprache',
      'Сейчас: до {time}': 'Jetzt: bis {time}',
      'Сегодня: {time}': 'Heute: {time}',
      'Завтра: {time}': 'Morgen: {time}',
      'Выходной': 'Frei',
      'Лечь: {time}': 'Bett: {time}',
      'Встать: {time}': 'Aufstehen: {time}',
      'Профиль': 'Profil',
      'Сова': 'Eule',
      'Жаворонок': 'Lerche',
      'Случайные напоминания': 'Zufällige Erinnerungen',
      'Напоминаний в день': 'Erinnerungen pro Tag',
      'Начало смены': 'Schichtbeginn',
      'Конец смены': 'Schichtende',
      'Применить': 'Anwenden',
      'Наручники': 'Handschellen',
      ...extraDe,
    },
  };

  static const Map<String, String> _ru = {
    'tab_today': 'Сегодня',
    'tab_diary': 'Дневник',
    'tab_inventory': 'Гардероб',
    'tab_rewards': 'Награды',
    'tab_settings': 'Настройки',
  };
}
