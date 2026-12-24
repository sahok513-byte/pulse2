import 'package:flutter/material.dart';
import 'achievements.dart' as ach;
import 'app_locale.dart';
import 'database.dart';
import 'icons/pulse_icons.dart';
import 'services.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  bool _isLoading = true;
  ach.AchievementStats _stats = const ach.AchievementStats();
  Set<String> _unlocked = {};
  String _rarity = 'all';
  String _status = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await checkAchievements();
    final stats = await ach.collectAchievementStats();
    final unlocked = await DatabaseHelper.instance.getAchievements();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _unlocked = unlocked.map((a) => a.key).toSet();
      _isLoading = false;
    });
  }

  List<ach.AchievementDef> get _filtered {
    return ach.achievementDefs.where((def) {
      if (_rarity != 'all' && def.rarity != _rarity) return false;
      final unlocked = _unlocked.contains(def.id);
      final hiddenLocked = def.hidden && !unlocked;
      if (_status == 'unlocked' && !unlocked) return false;
      if (_status == 'progress' && (unlocked || hiddenLocked)) return false;
      if (_status == 'hidden' && !hiddenLocked) return false;
      return true;
    }).toList();
  }

  Color _rarityColor(String rarity) {
    switch (rarity) {
      case 'epic':
        return const Color(0xFFC77DFF);
      case 'rare':
        return const Color(0xFF4FC3F7);
      default:
        return const Color(0xFF9AA0A6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    final total = ach.achievementDefs.length;
    final done = _unlocked.length;
    final items = _filtered;
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(t('Достижения')),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16161A),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF9D4EDD).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const PulseIcon(PulseIcons.candle, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              AppLocale.instance.tf(
                                'Получено: {done} из {total}',
                                {'done': '$done', 'total': '$total'},
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${total == 0 ? 0 : (done * 100 / total).round()}%',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFFC77DFF),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : done / total,
                          minHeight: 8,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF9D4EDD),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(t('Все'), _rarity == 'all', () {
                      setState(() => _rarity = 'all');
                    }),
                    for (final rarity in ach.achievementRarities)
                      _chip(t(ach.rarityLabelKey(rarity)), _rarity == rarity,
                          () {
                        setState(() => _rarity = rarity);
                      }),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(t('Все'), _status == 'all', () {
                      setState(() => _status = 'all');
                    }),
                    _chip(t('Получена'), _status == 'unlocked', () {
                      setState(() => _status = 'unlocked');
                    }),
                    _chip(t('В процессе'), _status == 'progress', () {
                      setState(() => _status = 'progress');
                    }),
                    _chip(t('Скрытая'), _status == 'hidden', () {
                      setState(() => _status = 'hidden');
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        t('Ничего не найдено'),
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  for (final section in ach.achievementSections.entries) ...[
                    if (items.any((d) => d.section == section.key))
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 8),
                        child: Text(
                          t(section.value),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC77DFF),
                          ),
                        ),
                      ),
                    for (final def in items)
                      if (def.section == section.key) _card(def, t),
                  ],
              ],
            ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF9D4EDD).withValues(alpha: 0.3)
              : const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : Colors.grey,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _card(ach.AchievementDef def, String Function(String) t) {
    final unlocked = _unlocked.contains(def.id);
    final hiddenLocked = def.hidden && !unlocked;
    final progress = def.progress(_stats);
    final rarityColor = _rarityColor(def.rarity);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? rarityColor.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.08),
          width: unlocked ? 1.6 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  (unlocked ? rarityColor : const Color(0xFF5A5A66))
                      .withValues(alpha: 0.4),
                  const Color(0xFF16161A),
                ],
              ),
              border: Border.all(
                color: (unlocked ? rarityColor : Colors.white24)
                    .withValues(alpha: 0.5),
              ),
            ),
            child: Center(
              child: PulseIcon(
                hiddenLocked ? PulseIcons.lock : def.icon,
                size: 28,
                color: unlocked ? null : Colors.grey,
                glow: unlocked,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hiddenLocked ? '???' : t(def.titleKey),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: unlocked ? Colors.white : Colors.grey,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: rarityColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        t(ach.rarityLabelKey(def.rarity)),
                        style: TextStyle(
                          fontSize: 10,
                          color: rarityColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  hiddenLocked ? '???' : t(def.descKey),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                if (!hiddenLocked) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: def.target == 0
                                ? 0
                                : (progress / def.target).clamp(0.0, 1.0),
                            minHeight: 5,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.08),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              unlocked
                                  ? rarityColor
                                  : const Color(0xFF9D4EDD),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$progress/${def.target}',
                        style: TextStyle(
                          fontSize: 10,
                          color: unlocked ? rarityColor : Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (unlocked) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.check_circle,
                            size: 15, color: rarityColor),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
