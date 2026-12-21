Future<void> _load() async {
  final prefs = await SharedPreferences.getInstance();
  if (!mounted) return;

  String raw = '';
  try {
    final v = prefs.get('hypno_custom');
    if (v is List) {
      raw = v.map((e) => e.toString()).join('\n');
    } else if (v is String) {
      raw = v;
    }
  } catch (_) {
    raw = '';
  }

  setState(() {
    _enabled = prefs.getBool('hypno_enabled') ?? false;
    _category = prefs.getString('hypno_category') ?? 'general';
    final custom = raw
        .split(RegExp(r'[\n|]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    _words = custom.isNotEmpty
        ? custom
        : List<String>.from(_defaults[_category] ?? _defaults['general']!);
  });
}