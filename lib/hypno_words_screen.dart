import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_locale.dart';

class HypnoWordsScreen extends StatefulWidget {
  const HypnoWordsScreen({super.key});

  @override
  State<HypnoWordsScreen> createState() => _HypnoWordsScreenState();
}

class _HypnoWordsScreenState extends State<HypnoWordsScreen> {
  bool _enabled = false;
  String _category = 'general';
  List<String> _words = [];
  bool _hasCustom = false;

  static const Map<String, String> _categories = {
    'general': 'Общие',
    'toy': 'Игрушки',
    'oral': 'Орал',
    'chastity': 'Пояс',
  };

  static const Map<String, List<String>> _defaults = {
    'general': [
      'дыши в такт',
      'ещё немного',
      'ты справляешься',
      'не сбивайся с ритма',
      'слушай пульс',
      'твой темп',
      'продолжай',
      'ты в ритме',
    ],
    'toy': [
      'глубже в ритм',
      'держи темп',
      'расслабься',
      'дыши',
      'ещё',
      'не останавливайся',
      'слушай пульс',
    ],
    'oral': [
      'дыши носом',
      'не спеши',
      'глубже',
      'ровнее',
      'в такт',
      'держи ритм',
      'продолжай',
    ],
    'chastity': [
      'терпи',
      'потерпи ещё',
      'ты справляешься',
      'осталось немного',
      'держится',
      'молодец',
      'в замке',
    ],
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<String> _parseWords(String raw) {
    return raw
        .split(RegExp(r'[\n|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    final hasKey = prefs.containsKey('hypno_custom');
    String raw = '';
    if (hasKey) {
      try {
        final v = prefs.get('hypno_custom');
        if (v is List) {
          raw = v.map((e) => e.toString()).join('\n');
        } else if (v is String) {
          raw = v;
        }
      } catch (_) {
        try {
          raw = prefs.getString('hypno_custom') ?? '';
        } catch (_) {
          raw = '';
        }
      }
    }

    final custom = _parseWords(raw);
    setState(() {
      _enabled = prefs.getBool('hypno_enabled') ?? false;
      _category = prefs.getString('hypno_category') ?? 'general';
      _hasCustom = hasKey;
      _words = hasKey
          ? custom
          : List<String>.from(_defaults[_category] ?? _defaults['general']!);
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hypno_enabled', _enabled);
    await prefs.setString('hypno_category', _category);
    if (_hasCustom) {
      await prefs.setString('hypno_custom', _words.join('\n'));
    } else {
      await prefs.remove('hypno_custom');
    }
  }

  Future<void> _deleteWord(int index) async {
    setState(() {
      _words.removeAt(index);
      _hasCustom = true;
    });
    await _save();
  }

  Future<void> _addWords() async {
    final ctrl = TextEditingController();
    final added = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF16161A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocale.instance.t('Добавить слова'),
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocale.instance.t('Каждое слово — с новой строки'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              maxLines: 5,
              minLines: 3,
              decoration: InputDecoration(
                hintText: AppLocale.instance.t('дыши в такт\nещё немного'),
                filled: true,
                fillColor: const Color(0xFF0F0F13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey,
                      side: const BorderSide(color: Colors.white12),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(AppLocale.instance.t('Отмена')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final list = _parseWords(ctrl.text);
                      Navigator.pop(ctx, list);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9D4EDD),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(AppLocale.instance.t('Добавить')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (added == null || added.isEmpty) return;
    setState(() {
      _hasCustom = true;
      for (final w in added) {
        if (!_words.contains(w)) _words.add(w);
      }
    });
    await _save();
  }

  Future<void> _selectCategory(String cat) async {
    setState(() {
      _category = cat;
      if (!_hasCustom) {
        _words = List<String>.from(_defaults[cat] ?? _defaults['general']!);
      }
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(AppLocale.instance.t('Гипно-слова')),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addWords,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addWords,
        backgroundColor: const Color(0xFF222228),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppLocale.instance.t('Включить гипно-слова')),
            subtitle: Text(
              AppLocale.instance.t('Показывать фразы во время ритма'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            value: _enabled,
            activeColor: const Color(0xFF9D4EDD),
            onChanged: (v) async {
              setState(() => _enabled = v);
              await _save();
            },
          ),
          const SizedBox(height: 10),
          Text(
            AppLocale.instance.t('Категория по умолчанию'),
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories.entries.map((e) {
              final selected = _category == e.key;
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _selectCategory(e.key),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF5B2E7F)
                        : const Color(0xFF222228),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF9D4EDD)
                          : Colors.white12,
                    ),
                  ),
                  child: Text(
                    AppLocale.instance.t(e.value),
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.grey,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text(
            AppLocale.instance.t('Твои слова'),
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFC77DFF),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocale.instance
                .t('Нажми на слово или крестик, чтобы удалить. Плюс — добавить.'),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          if (_words.isEmpty)
            Text(
              AppLocale.instance.t('Список пуст. Добавь слова через «+».'),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(_words.length, (i) {
                final w = _words[i];
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5B2E7F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF9D4EDD)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 15, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        AppLocale.instance.t(w),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => _deleteWord(i),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}
