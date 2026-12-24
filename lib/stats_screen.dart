import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database.dart';
import 'app_locale.dart';

const Map<String, Map<String, String>> achievementMeta = {
  'first_task': {
    'title': 'Первый шаг',
    'desc': 'Выполнить первое задание',
    'section': 'general',
  },
  'daily_7': {
    'title': 'Неделя дисциплины',
    'desc': 'Стрик 7 дней',
    'section': 'general',
  },
  'daily_30': {
    'title': 'Месяц силы',
    'desc': 'Стрик 30 дней',
    'section': 'general',
  },
  'walk_first': {
    'title': 'Выход в свет',
    'desc': 'Первая прогулка в образе',
    'section': 'general',
  },
  'chastity_done': {
    'title': 'Верность',
    'desc': 'Завершить пояс верности',
    'section': 'belt',
  },
  'clean_10': {
    'title': 'Идеальный дом',
    'desc': 'Выполнить 10 уборок',
    'section': 'general',
  },
  'voice_50': {
    'title': 'Голос',
    'desc': '50 выполненных заданий голоса',
    'section': 'general',
  },
  'points_1000': {
    'title': 'Тысяча',
    'desc': '1000 баллов за всё время',
    'section': 'general',
  },
  'first_combo': {
    'title': 'Первое комбо',
    'desc': 'Собрать и выполнить первое комбо',
    'section': 'combo',
  },
  'combo_5': {
    'title': 'Мастер комбо',
    'desc': 'Выполнить 5 комбо',
    'section': 'combo',
  },
  'combo_big': {
    'title': 'Большая компания',
    'desc': 'Комбо из 4 и более предметов',
    'section': 'combo',
  },
  'belt_check': {
    'title': 'Под контролем',
    'desc': 'Подтвердить ношение пояса фото',
    'section': 'belt',
  },
  'first_report': {
    'title': 'Фото-отчёт',
    'desc': 'Первый челлендж-отчёт по поясу',
    'section': 'challenge',
  },
  'challenger_10': {
    'title': 'Челленджер',
    'desc': '10 челлендж-отчётов',
    'section': 'challenge',
  },
  'extreme_report': {
    'title': 'Экстремал',
    'desc': 'Отчёт в экстремальном месте',
    'section': 'challenge',
  },
  'body_inscription': {
    'title': 'Художник',
    'desc': 'Надпись на теле в отчёте',
    'section': 'challenge',
  },
  'no_rerolls_5': {
    'title': 'Без реролов',
    'desc': '5 отчётов подряд без реролов',
    'section': 'challenge',
  },
  'speedrunner': {
    'title': 'Скорострел',
    'desc': 'Успеть за 5 минут до дедлайна',
    'section': 'challenge',
  },
};

const Map<String, String> achievementSections = {
  'general': 'Общие',
  'combo': 'Комбо',
  'belt': 'Пояс верности',
  'challenge': 'Челленджи',
};

const Map<String, String> categoryNames = {
  'water': 'Вода', 'posture': 'Осанка', 'voice': 'Голос', 'skincare': 'Уход за кожей',
  'skirt': 'Юбки', 'pants': 'Брюки', 'jeans': 'Джинсы', 'shorts': 'Шорты',
  'leggings': 'Лосины', 'capri': 'Капри', 'dress': 'Платья', 'sarafan': 'Сарафан',
  'jumpsuit': 'Комбинезон', 'tutu': 'Пачка',
  'blouse': 'Блузки', 'top': 'Топы', 'sweater': 'Свитеры', 'bodysuit': 'Боди',
  'turtleneck': 'Водолазки', 'oversized_shirt': 'Рубашки оверсайз', 'tunic': 'Туники',
  'jacket': 'Куртки', 'coat': 'Пальто', 'cardigan': 'Кардиганы',
  'trench': 'Тренч', 'puffer': 'Пуховики', 'fur_coat': 'Шубы',
  'heels': 'Каблуки', 'boots': 'Сапоги', 'sneakers': 'Кроссовки', 'sandals': 'Сандалии',
  'home_shoes': 'Домашняя обувь', 'ballerinas': 'Балетки', 'booties': 'Ботильоны',
  'slippers': 'Шлёпанцы',
  'stockings': 'Чулки', 'tights': 'Колготки', 'kneesocks': 'Гольфы',
  'garter_belt': 'Гартер-пояс', 'lingerie_set': 'Комплекты белья',
  'panties_thong': 'Стринги', 'panties_tanga': 'Танга',
  'panties_brazilian': 'Бразилиана', 'panties_shorts': 'Шортики',
  'bra_bralette': 'Бралетты', 'bra_pushup': 'Пуш-ап',
  'bra_balconette': 'Балконет', 'bra_sport': 'Спорт-бра',
  'nightgown': 'Ночные сорочки', 'pajamas': 'Пижамы', 'robe': 'Халаты',
  'swimsuit': 'Купальники',
  'glasses': 'Очки', 'bag': 'Сумки', 'jewelry': 'Украшения', 'hat': 'Головные уборы',
  'scarf': 'Шарфы', 'gloves': 'Перчатки', 'makeup': 'Макияж',
  'plug': 'Пробки', 'tail_plug': 'Пробки с хвостом', 'vibrating_plug': 'Вибропробки',
  'inflatable_plug': 'Инфляционные', 'jewel_plug': 'Ювелирные',
  'beads': 'Бусы', 'kegel_balls': 'Шарики Кегеля', 'anal_douche': 'Подготовка',
  'dildo_anal': 'Дилдо (анал)', 'dildo_oral': 'Дилдо (орал)',
  'prostate_massager': 'Стимулятор', 'gag': 'Кляпы', 'masturbator': 'Мастурбатор',
  'strapon': 'Страпон', 'vibrator': 'Вибраторы', 'chastity': 'Пояса верности',
  'restraint': 'Фиксация', 'spreader_bar': 'Спредер', 'paddle': 'Лопатка',
  'pump': 'Помпа',
  'nipple_clamps': 'Зажимы', 'breast_forms': 'Накладная грудь',
  'collar': 'Ошейники', 'blindfold': 'Повязки', 'cuffs': 'Манжеты',
  'costume_maid': 'Горничная', 'costume_catgirl': 'Кошкодевочка',
  'costume_nurse': 'Медсестра', 'costume_student': 'Студентка',
  'costume_bunny': 'Зайка', 'costume_secretary': 'Секретарша',
  'walk_plug': 'Прогулка: пробка', 'walk_heels': 'Прогулка: каблуки',
  'walk_skirt': 'Прогулка: юбка', 'walk_costume': 'Прогулка: костюм',
  'walk_lingerie': 'Прогулка: бельё', 'walk_collar': 'Прогулка: ошейник',
  'walk_breast_forms': 'Прогулка: грудь',
  'clean_home': 'Уборка',
};

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isLoading = true;
  int _points = 0;
  int _streak = 0;
  int _doneCount = 0;
  int _stoppedCount = 0;
  List<int> _last14 = [];
  List<String> _dayLabels = [];
  List<MapEntry<String, int>> _topCats = [];
  Set<String> _unlocked = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final db = DatabaseHelper.instance;
    final points = await db.getPoints();
    final tasks = await db.getTasks();
    final log = await db.getPointsLog();
    final achievements = await db.getAchievements();

    final done = tasks.where((t) => t.status == 'done').toList();
    final stopped = tasks.where((t) => t.status == 'stopped').toList();

    final byDay = <String, int>{};
    for (final e in log) {
      final d = DateFormat('yyyy-MM-dd')
          .format(DateTime.fromMillisecondsSinceEpoch(e.timestamp));
      byDay[d] = (byDay[d] ?? 0) + e.delta;
    }
    final days = List.generate(
        14, (i) => DateTime.now().subtract(Duration(days: 13 - i)));
    final sums = days
        .map((d) => byDay[DateFormat('yyyy-MM-dd').format(d)] ?? 0)
        .toList();
    final labels = days.map((d) => '${d.day}').toList();

    final counts = <String, int>{};
    for (final t in done) {
      if (t.category.isEmpty) continue;
      counts[t.category] = (counts[t.category] ?? 0) + 1;
    }
    final top = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (!mounted) return;
    setState(() {
      _points = points;
      _streak = prefs.getInt('streak_count') ?? 0;
      _doneCount = done.length;
      _stoppedCount = stopped.length;
      _last14 = sums;
      _dayLabels = labels;
      _topCats = top.take(5).toList();
      _unlocked = achievements.map((a) => a.key).toSet();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(AppLocale.instance.t('Статистика'),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                        child: _summaryCard(
                            Icons.star, '$_points', 'Баллов всего')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _summaryCard(Icons.local_fire_department,
                            '$_streak', 'Дней стрика')),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                        child: _summaryCard(
                            Icons.check_circle, '$_doneCount', 'Выполнено')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _summaryCard(
                            Icons.cancel, '$_stoppedCount', 'Провалено')),
                  ],
                ),
                const SizedBox(height: 25),
                Text(AppLocale.instance.t('Баллы за 14 дней'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16161A),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < _last14.length; i++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 6 +
                                        (_last14[i].abs() / (_maxAbs() / 90.0))
                                            .clamp(0, 90),
                                    decoration: BoxDecoration(
                                      color: _last14[i] >= 0
                                          ? Colors.greenAccent.withValues(alpha: 0.7)
                                          : Colors.redAccent.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _dayLabels[i],
                                    style: const TextStyle(
                                        fontSize: 9, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Text(AppLocale.instance.t('Любимые категории'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (_topCats.isEmpty)
                  Text(AppLocale.instance.t('Пока пусто — выполни несколько заданий'),
                      style: const TextStyle(color: Colors.grey))
                else
                  ..._topCats.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppLocale.instance
                                      .t(categoryNames[e.key] ?? e.key),
                                  style: const TextStyle(fontSize: 14),
                                ),
                                Text('${e.value}',
                                    style: const TextStyle(
                                        color: Color(0xFFC77DFF),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: e.value / _topCats.first.value,
                                minHeight: 6,
                                backgroundColor: Colors.white.withValues(alpha: 0.08),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFF9D4EDD)),
                              ),
                            ),
                          ],
                        ),
                      )),
                const SizedBox(height: 25),
                Text(AppLocale.instance.t('Достижения'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ..._buildAchievementSections(),
                const SizedBox(height: 40),
              ],
            ),
    );
  }

  List<Widget> _buildAchievementSections() {
    final widgets = <Widget>[];
    for (final sectionEntry in achievementSections.entries) {
      final sectionKey = sectionEntry.key;
      final sectionTitle = AppLocale.instance.t(sectionEntry.value);
      final items = achievementMeta.entries
          .where((e) => (e.value['section'] ?? 'general') == sectionKey)
          .toList();
      if (items.isEmpty) continue;

      widgets.add(Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Text(
          sectionTitle,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFFC77DFF),
          ),
        ),
      ));

      widgets.add(GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.7,
        children: items.map((e) {
          final unlocked = _unlocked.contains(e.key);
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF16161A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: unlocked
                    ? const Color(0xFF9D4EDD)
                    : Colors.white.withValues(alpha: 0.06),
                width: unlocked ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      unlocked ? Icons.emoji_events : Icons.lock_outline,
                      color: unlocked ? const Color(0xFFC77DFF) : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        AppLocale.instance.t(e.value['title']!),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: unlocked ? Colors.white : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  AppLocale.instance.t(e.value['desc']!),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          );
        }).toList(),
      ));

      widgets.add(const SizedBox(height: 12));
    }
    return widgets;
  }

  int _maxAbs() {
    int m = 1;
    for (final v in _last14) {
      if (v.abs() > m) m = v.abs();
    }
    return m;
  }

  Widget _summaryCard(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFC77DFF), size: 24),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(AppLocale.instance.t(label),
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
