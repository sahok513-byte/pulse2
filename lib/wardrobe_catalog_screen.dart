import 'package:flutter/material.dart';
import 'app_locale.dart';
import 'database.dart';
import 'icons/pulse_icons.dart';
import 'models.dart';
import 'services.dart';
import 'task_presets.dart';
import 'top_toast.dart';
import 'wardrobe_catalog.dart';

class WardrobeCatalogScreen extends StatefulWidget {
  const WardrobeCatalogScreen({super.key});

  @override
  State<WardrobeCatalogScreen> createState() => _WardrobeCatalogScreenState();
}

class _WardrobeCatalogScreenState extends State<WardrobeCatalogScreen> {
  final Set<String> _ownedIds = {};
  bool _loading = true;
  String? _category;

  @override
  void initState() {
    super.initState();
    AppLocale.instance.addListener(_onLocale);
    _loadOwned();
  }

  @override
  void dispose() {
    AppLocale.instance.removeListener(_onLocale);
    super.dispose();
  }

  void _onLocale() {
    if (mounted) setState(() {});
  }

  Future<void> _loadOwned() async {
    final items = await DatabaseHelper.instance.getItems();
    if (!mounted) return;
    setState(() {
      for (final item in items) {
        final id = item.attrs['catalog_id'];
        if (id != null) _ownedIds.add(id.toString());
      }
      _loading = false;
    });
  }

  Future<void> _addItem(WardrobeCatalogItem item) async {
    if (_ownedIds.contains(item.id)) return;
    final t = AppLocale.instance.t;
    await DatabaseHelper.instance.addItem(
      InventoryItem(
        name: t(item.nameKey),
        category: item.categoryKey,
        subtype: item.subtype,
        zone: item.zone,
        slot: item.slot,
        is18Plus: item.is18Plus,
        attrs: {'catalog_id': item.id, 'icon': item.icon},
      ),
    );
    await checkAchievements();
    if (!mounted) return;
    setState(() => _ownedIds.add(item.id));
    showTopToast(context, t('Предмет добавлен в гардероб'));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    final categories = _category == null
        ? WardrobeCatalog.shelfCategories
        : <String>[_category!];
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 20, 4),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    t('Каталог вещей'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  AppLocale.instance.tf('В каталоге: {n}', {
                    'n': '${WardrobeCatalog.items.length}',
                  }),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              children: [
                _categoryChip(t, null, PulseIcons.dress),
                for (final category in WardrobeCatalog.shelfCategories)
                  _categoryChip(
                    t,
                    category,
                    WardrobeCatalog.iconForCategory(category),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                    children: [
                      for (final category in categories) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 8),
                          child: Row(
                            children: [
                              PulseIcon(
                                WardrobeCatalog.iconForCategory(category),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  t(WardrobeCatalog.categoryLabel(category)),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Color(0xFFC77DFF),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (final item in WardrobeCatalog.items)
                          if (item.categoryKey == category)
                            _itemCard(item, t),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(
    String Function(String) t,
    String? category,
    String icon,
  ) {
    final selected = _category == category;
    final label = category == null
        ? t('Все')
        : t(WardrobeCatalog.categoryLabel(category));
    return GestureDetector(
      onTap: () => setState(() => _category = category),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF9D4EDD).withValues(alpha: 0.3)
              : const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF9D4EDD) : Colors.white12,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulseIcon(
              icon,
              size: 18,
              color: selected ? const Color(0xFFC77DFF) : Colors.grey,
              glow: selected,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : Colors.grey,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(WardrobeCatalogItem item, String Function(String) t) {
    final owned = _ownedIds.contains(item.id);
    final tasks = item.taskCategories
        .map((key) => t(taskCategoryTitles[key] ?? key))
        .toSet()
        .join(', ');
    final fetish = item.fetishes.map(t).join(', ');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF16161A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF9D4EDD).withValues(alpha: 0.25),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -4,
            right: -2,
            child: PulseIcon(item.icon, size: 78),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: owned ? null : () => _addItem(item),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: owned
                      ? Colors.white.withValues(alpha: 0.05)
                      : const Color(0xFF9D4EDD).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: owned
                        ? Colors.white12
                        : const Color(0xFF9D4EDD),
                  ),
                ),
                child: Icon(
                  owned ? Icons.check : Icons.add,
                  size: 20,
                  color: owned ? Colors.grey : const Color(0xFFC77DFF),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 78),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(item.nameKey),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item.is18Plus)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '18+',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    PulseIcon(
                      WardrobeCatalog.iconForCategory(item.categoryKey),
                      size: 16,
                      color: Colors.grey,
                      glow: false,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        t(WardrobeCatalog.categoryLabel(item.categoryKey)),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${t('Задания')}: $tasks',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFC77DFF),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t('Фетиши')}: $fetish',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
