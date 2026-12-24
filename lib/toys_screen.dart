import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';
import 'database.dart';
import 'icons/pulse_icons.dart';
import 'models.dart';
import 'services.dart';
import 'top_toast.dart';
import 'toys_catalog.dart';

class ToysScreen extends StatefulWidget {
  const ToysScreen({super.key});

  @override
  State<ToysScreen> createState() => _ToysScreenState();
}

class _ToysScreenState extends State<ToysScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  SharedPreferences? _prefs;
  bool _loading = true;
  String _search = '';
  String? _type;
  String? _level;
  String? _fetish;
  String? _material;
  String? _size;
  bool _onlyOwned = false;
  bool _onlyFav = false;
  RangeValues _price = RangeValues(
    ToysCatalog.minPrice.toDouble(),
    ToysCatalog.maxPrice.toDouble(),
  );
  String _sort = 'popular';
  Set<String> _favorites = {};
  Set<String> _ownedIds = {};

  static const List<Map<String, String>> _sortOptions = [
    {'value': 'popular', 'label': 'По популярности'},
    {'value': 'name', 'label': 'По названию'},
    {'value': 'price_asc', 'label': 'Сначала дешевле'},
    {'value': 'price_desc', 'label': 'Сначала дороже'},
    {'value': 'level', 'label': 'По уровню'},
  ];

  @override
  void initState() {
    super.initState();
    AppLocale.instance.addListener(_onLocale);
    _load();
  }

  @override
  void dispose() {
    AppLocale.instance.removeListener(_onLocale);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onLocale() {
    if (mounted) setState(() {});
  }

  String? _savedString(String key) {
    final value = _prefs?.getString(key);
    if (value == null || value.isEmpty) return null;
    if (key == 'toys_filter_type' && !ToysCatalog.types.contains(value)) {
      return null;
    }
    if (key == 'toys_filter_level' && !ToysCatalog.levels.contains(value)) {
      return null;
    }
    if (key == 'toys_filter_fetish' && !ToysCatalog.fetishes.contains(value)) {
      return null;
    }
    if (key == 'toys_filter_material' &&
        !ToysCatalog.materials.contains(value)) {
      return null;
    }
    if (key == 'toys_filter_size' && !ToysCatalog.sizes.contains(value)) {
      return null;
    }
    return value;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final items = await DatabaseHelper.instance.getItems();
    if (!mounted) return;
    final minPrice =
        (prefs.getInt('toys_price_min') ?? ToysCatalog.minPrice).toDouble();
    final maxPrice =
        (prefs.getInt('toys_price_max') ?? ToysCatalog.maxPrice).toDouble();
    setState(() {
      _prefs = prefs;
      _search = prefs.getString('toys_search') ?? '';
      _searchCtrl.text = _search;
      _type = _savedString('toys_filter_type');
      _level = _savedString('toys_filter_level');
      _fetish = _savedString('toys_filter_fetish');
      _material = _savedString('toys_filter_material');
      _size = _savedString('toys_filter_size');
      _onlyOwned = prefs.getBool('toys_filter_owned') ?? false;
      _onlyFav = prefs.getBool('toys_filter_fav') ?? false;
      _price = RangeValues(
        minPrice.clamp(ToysCatalog.minPrice.toDouble(),
            ToysCatalog.maxPrice.toDouble()),
        maxPrice.clamp(ToysCatalog.minPrice.toDouble(),
            ToysCatalog.maxPrice.toDouble()),
      );
      final sort = prefs.getString('toys_sort');
      _sort = _sortOptions.any((o) => o['value'] == sort)
          ? sort!
          : 'popular';
      _favorites = (prefs.getStringList('toys_favorites') ?? []).toSet();
      _ownedIds = {};
      for (final item in items) {
        final toyId = item.attrs['toy_id'];
        if (toyId != null) {
          _ownedIds.add(toyId.toString());
          continue;
        }
        for (final toy in ToysCatalog.items) {
          if (toy.nameKey == item.name ||
              AppLocale.instance.t(toy.nameKey) == item.name) {
            _ownedIds.add(toy.id);
            break;
          }
        }
      }
      _loading = false;
    });
  }

  void _saveFilters() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setString('toys_search', _search);
    prefs.setString('toys_filter_type', _type ?? '');
    prefs.setString('toys_filter_level', _level ?? '');
    prefs.setString('toys_filter_fetish', _fetish ?? '');
    prefs.setString('toys_filter_material', _material ?? '');
    prefs.setString('toys_filter_size', _size ?? '');
    prefs.setBool('toys_filter_owned', _onlyOwned);
    prefs.setBool('toys_filter_fav', _onlyFav);
    prefs.setInt('toys_price_min', _price.start.round());
    prefs.setInt('toys_price_max', _price.end.round());
    prefs.setString('toys_sort', _sort);
  }

  void _resetFilters() {
    setState(() {
      _search = '';
      _searchCtrl.clear();
      _type = null;
      _level = null;
      _fetish = null;
      _material = null;
      _size = null;
      _onlyOwned = false;
      _onlyFav = false;
      _price = RangeValues(
        ToysCatalog.minPrice.toDouble(),
        ToysCatalog.maxPrice.toDouble(),
      );
      _sort = 'popular';
    });
    _saveFilters();
  }

  int get _activeFilterCount {
    var count = 0;
    if (_type != null) count++;
    if (_level != null) count++;
    if (_fetish != null) count++;
    if (_material != null) count++;
    if (_size != null) count++;
    if (_onlyOwned) count++;
    if (_onlyFav) count++;
    if (_price.start.round() != ToysCatalog.minPrice ||
        _price.end.round() != ToysCatalog.maxPrice) {
      count++;
    }
    return count;
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (_favorites.contains(id)) {
        _favorites.remove(id);
      } else {
        _favorites.add(id);
      }
    });
    await _prefs?.setStringList('toys_favorites', _favorites.toList());
  }

  Future<void> _addToInventory(ToyCatalogItem toy) async {
    if (_ownedIds.contains(toy.id)) return;
    final t = AppLocale.instance.t;
    await DatabaseHelper.instance.addItem(
      InventoryItem(
        name: t(toy.nameKey),
        category: 'toy',
        subtype: toy.subtype,
        zone: 'wearing',
        slot: 'worn',
        is18Plus: true,
        attrs: {
          'toy_id': toy.id,
          'icon': toy.icon,
          'material': toy.materialKey,
          'size': toy.sizeKey,
          'level': toy.levelKey,
          'price': toy.price,
        },
      ),
    );
    await checkAchievements();
    if (!mounted) return;
    setState(() => _ownedIds.add(toy.id));
    showTopToast(context, t('Предмет добавлен в гардероб'));
  }

  List<ToyCatalogItem> get _filtered {
    final t = AppLocale.instance.t;
    final query = _search.trim().toLowerCase();
    final list = ToysCatalog.items.where((toy) {
      if (query.isNotEmpty) {
        final localized = t(toy.nameKey).toLowerCase();
        if (!localized.contains(query) &&
            !toy.nameKey.toLowerCase().contains(query)) {
          return false;
        }
      }
      if (_type != null && toy.typeKey != _type) return false;
      if (_level != null && toy.levelKey != _level) return false;
      if (_fetish != null && toy.fetishKey != _fetish) return false;
      if (_material != null && toy.materialKey != _material) return false;
      if (_size != null && toy.sizeKey != _size) return false;
      if (toy.price < _price.start || toy.price > _price.end) return false;
      if (_onlyOwned && !_ownedIds.contains(toy.id)) return false;
      if (_onlyFav && !_favorites.contains(toy.id)) return false;
      return true;
    }).toList();
    switch (_sort) {
      case 'name':
        list.sort((a, b) => t(a.nameKey).compareTo(t(b.nameKey)));
        break;
      case 'price_asc':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'level':
        list.sort((a, b) => ToysCatalog.levels
            .indexOf(a.levelKey)
            .compareTo(ToysCatalog.levels.indexOf(b.levelKey)));
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
    final items = _filtered;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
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
                          t('Игрушки 18+'),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${items.length} / ${ToysCatalog.items.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (value) {
                      setState(() => _search = value);
                      _saveFilters();
                    },
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: t('Поиск по названию'),
                      hintStyle: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Color(0xFFC77DFF),
                      ),
                      suffixIcon: _search.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(
                                Icons.close,
                                color: Colors.grey,
                                size: 18,
                              ),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _search = '');
                                _saveFilters();
                              },
                            ),
                      filled: true,
                      fillColor: const Color(0xFF16161A),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFF9D4EDD)),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _openFilters,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: _activeFilterCount > 0
                                ? const Color(0xFF9D4EDD)
                                    .withValues(alpha: 0.28)
                                : const Color(0xFF16161A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _activeFilterCount > 0
                                  ? const Color(0xFF9D4EDD)
                                  : Colors.white12,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.tune,
                                size: 17,
                                color: Color(0xFFC77DFF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _activeFilterCount > 0
                                    ? '${t('Фильтры')} · $_activeFilterCount'
                                    : t('Фильтры'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16161A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _sort,
                              isExpanded: true,
                              dropdownColor: const Color(0xFF16161A),
                              icon: const Icon(
                                Icons.expand_more,
                                color: Colors.grey,
                                size: 18,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                              ),
                              items: _sortOptions
                                  .map(
                                    (o) => DropdownMenuItem<String>(
                                      value: o['value'],
                                      child: Text(
                                        t(o['label']!),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() => _sort = value);
                                _saveFilters();
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() => _onlyFav = !_onlyFav);
                          _saveFilters();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: _onlyFav
                                ? const Color(0xFF9D4EDD).withValues(alpha: 0.28)
                                : const Color(0xFF16161A),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _onlyFav
                                  ? const Color(0xFF9D4EDD)
                                  : Colors.white12,
                            ),
                          ),
                          child: Icon(
                            _onlyFav ? Icons.star : Icons.star_border,
                            size: 19,
                            color: _onlyFav
                                ? const Color(0xFFC77DFF)
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_activeFilterCount > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (_type != null)
                            _activeChip(
                              t(_type!),
                              () {
                                setState(() => _type = null);
                                _saveFilters();
                              },
                              icon: ToysCatalog.iconForType(_type!),
                            ),
                          if (_level != null)
                            _activeChip(t(_level!), () {
                              setState(() => _level = null);
                              _saveFilters();
                            }),
                          if (_fetish != null)
                            _activeChip(t(_fetish!), () {
                              setState(() => _fetish = null);
                              _saveFilters();
                            }),
                          if (_material != null)
                            _activeChip(t(_material!), () {
                              setState(() => _material = null);
                              _saveFilters();
                            }),
                          if (_size != null)
                            _activeChip(t(_size!), () {
                              setState(() => _size = null);
                              _saveFilters();
                            }),
                          if (_onlyOwned)
                            _activeChip(t('Есть у меня'), () {
                              setState(() => _onlyOwned = false);
                              _saveFilters();
                            }),
                          if (_onlyFav)
                            _activeChip(t('Избранное'), () {
                              setState(() => _onlyFav = false);
                              _saveFilters();
                            }),
                          if (_price.start.round() != ToysCatalog.minPrice ||
                              _price.end.round() != ToysCatalog.maxPrice)
                            _activeChip(
                              _priceLabel(_price.start, _price.end),
                              () {
                                setState(() => _price = RangeValues(
                                      ToysCatalog.minPrice.toDouble(),
                                      ToysCatalog.maxPrice.toDouble(),
                                    ));
                                _saveFilters();
                              },
                            ),
                          GestureDetector(
                            onTap: _resetFilters,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: Text(
                                t('Сбросить'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFC77DFF),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(30),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const PulseIcon(
                                  PulseIcons.vibrator,
                                  size: 64,
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  t('Ничего не найдено'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  t('Измени фильтры или сбрось их'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: _resetFilters,
                                  child: Text(t('Сбросить фильтры')),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                          itemCount: items.length,
                          itemBuilder: (context, index) =>
                              _toyCard(items[index], t),
                        ),
                ),
              ],
            ),
    );
  }

  String _fmtPrice(double value) => '${value.round()} ₽';

  String _priceLabel(double from, double to) =>
      '${_fmtPrice(from)} – ${_fmtPrice(to)}';

  Widget _activeChip(String label, VoidCallback onTap, {String? icon}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF9D4EDD).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF9D4EDD).withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              PulseIcon(icon, size: 15, color: const Color(0xFFC77DFF)),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.white),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.close, size: 13, color: Color(0xFFC77DFF)),
          ],
        ),
      ),
    );
  }

  Widget _toyCard(ToyCatalogItem toy, String Function(String) t) {
    final owned = _ownedIds.contains(toy.id);
    final fav = _favorites.contains(toy.id);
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
            child: PulseIcon(toy.icon, size: 78),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(toy.nameKey),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _tag(
                      t(toy.typeKey),
                      icon: ToysCatalog.iconForType(toy.typeKey),
                    ),
                    _tag(t(toy.levelKey)),
                    _tag(t(toy.fetishKey)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${t(toy.materialKey)} · ${t(toy.sizeKey)}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(top: 92),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => _toggleFavorite(toy.id),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      fav ? Icons.star : Icons.star_border,
                      size: 22,
                      color: fav ? const Color(0xFFC77DFF) : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${toy.price} ₽',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFC77DFF),
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: owned ? null : () => _addToInventory(toy),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: owned
                          ? Colors.white.withValues(alpha: 0.05)
                          : const Color(0xFF9D4EDD).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: owned
                            ? Colors.white12
                            : const Color(0xFF9D4EDD),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          owned ? Icons.check : Icons.add,
                          size: 15,
                          color: owned
                              ? Colors.grey
                              : const Color(0xFFC77DFF),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          owned ? t('Уже в гардеробе') : t('В гардероб'),
                          style: TextStyle(
                            fontSize: 11,
                            color: owned ? Colors.grey : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, {String? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF9D4EDD).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PulseIcon(icon, size: 13, color: const Color(0xFFC77DFF)),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFFC77DFF)),
          ),
        ],
      ),
    );
  }

  void _openFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final t = AppLocale.instance.t;
          void apply(VoidCallback change) {
            setState(change);
            setSheetState(() {});
            _saveFilters();
          }

          Widget group(
            String title,
            List<String> options,
            String? current,
            void Function(String?) onSelect, {
            String Function(String)? iconFor,
          }) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Text(
                    t(title),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC77DFF),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _choiceChip(t('Все'), current == null, () {
                      apply(() => onSelect(null));
                    }),
                    for (final option in options)
                      _choiceChip(
                        t(option),
                        current == option,
                        () {
                          apply(
                            () => onSelect(current == option ? null : option),
                          );
                        },
                        icon: iconFor?.call(option),
                      ),
                  ],
                ),
              ],
            );
          }

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.88,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E24),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t('Фильтры'),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          _resetFilters();
                          setSheetState(() {});
                        },
                        child: Text(t('Сбросить фильтры')),
                      ),
                    ],
                  ),
                  group('Тип', ToysCatalog.types, _type, (v) => _type = v,
                      iconFor: ToysCatalog.iconForType),
                  group('Уровень', ToysCatalog.levels, _level,
                      (v) => _level = v),
                  group('Фетиш', ToysCatalog.fetishes, _fetish,
                      (v) => _fetish = v),
                  group('Материал', ToysCatalog.materials, _material,
                      (v) => _material = v),
                  group('Размер', ToysCatalog.sizes, _size, (v) => _size = v),
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 4),
                    child: Text(
                      t('Цена'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC77DFF),
                      ),
                    ),
                  ),
                  Text(
                    _priceLabel(_price.start, _price.end),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  RangeSlider(
                    values: _price,
                    min: ToysCatalog.minPrice.toDouble(),
                    max: ToysCatalog.maxPrice.toDouble(),
                    divisions: 70,
                    activeColor: const Color(0xFF9D4EDD),
                    inactiveColor: Colors.white12,
                    labels: RangeLabels(
                      _fmtPrice(_price.start),
                      _fmtPrice(_price.end),
                    ),
                    onChanged: (values) {
                      setState(() => _price = values);
                      setSheetState(() {});
                    },
                    onChangeEnd: (_) => _saveFilters(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t('Дополнительно'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFC77DFF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _choiceChip(t('Есть у меня'), _onlyOwned, () {
                        apply(() => _onlyOwned = !_onlyOwned);
                      }),
                      _choiceChip(t('Избранное'), _onlyFav, () {
                        apply(() => _onlyFav = !_onlyFav);
                      }),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9D4EDD),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        '${t('Показать')} · ${_filtered.length}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _choiceChip(
    String label,
    bool selected,
    VoidCallback onTap, {
    String? icon,
  }) {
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
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              PulseIcon(
                icon,
                size: 16,
                color: selected ? const Color(0xFFC77DFF) : Colors.grey,
                glow: selected,
              ),
              const SizedBox(width: 6),
            ],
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
}
