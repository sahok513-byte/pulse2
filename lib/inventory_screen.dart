import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'database.dart';
import 'models.dart';
import 'custom_icons.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<InventoryItem> _items = [];
  bool _isLoading = true;
  final ImagePicker _picker = ImagePicker();

  static const List<String> _denOptions = ['8', '15', '20', '30', '40', '60', '80', '100'];
  static const List<String> _clothingSizes = ['XS (1)', 'S (2)', 'M (3)', 'L (4)', 'XL (5)'];
  static const List<String> _diameterOptions = ['2', '2.5', '3', '3.5', '4', '4.5', '5'];
  static const List<String> _lengthOptions = ['7', '9', '11', '13', '15', '17', '19'];
  static const List<String> _materialOptions = [
    'Силикон', 'ТПР (киберскин)', 'ПВХ', 'Металл (сталь)', 'Стекло', 'ABS-пластик',
  ];
  static const List<String> _sectionOptions = ['2', '3', '4', '5', '6', '7', '8', '9', '10'];

  static const Set<String> _toySubtypes = {'plug', 'dildo', 'vibrator', 'beads', 'chastity', 'rope'};
  static const Set<String> _denSubtypes = {'stockings', 'tights'};
  static const Set<String> _sizedSubtypes = {
    'stockings', 'tights', 'skirt', 'pants', 'shorts', 'leggings', 'dress', 'lingerie',
    'blouse', 'top', 'sweater', 'bodysuit', 'jacket', 'coat', 'cardigan',
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes', 'gloves',
    'costume_maid', 'costume_catgirl', 'costume_nurse', 'costume_student',
    'costume_bunny', 'costume_secretary',
  };

  static const List<Map<String, String>> _menuCategories = [
    {'key': 'toy', 'name': 'Игрушки 18+', 'icon': 'plug'},
    {'key': 'bdsm', 'name': 'Аксессуары 18+', 'icon': 'nipple_clamps'},
    {'key': 'costume', 'name': 'Костюмы', 'icon': 'costume_maid'},
    {'key': 'clothing_top', 'name': 'Одежда: верх', 'icon': 'blouse'},
    {'key': 'clothing_bottom', 'name': 'Одежда: низ', 'icon': 'skirt'},
    {'key': 'clothing_outer', 'name': 'Верхняя одежда', 'icon': 'jacket'},
    {'key': 'footwear', 'name': 'Обувь', 'icon': 'heels'},
    {'key': 'accessory', 'name': 'Аксессуары', 'icon': 'glasses'},
    {'key': 'practice', 'name': 'Практика', 'icon': 'water'},
  ];

  static List<Map<String, String>> _subtypesFor(String category) {
    switch (category) {
      case 'toy':
        return [
          {'value': 'plug', 'label': 'Пробка'},
          {'value': 'dildo', 'label': 'Дилдо'},
          {'value': 'vibrator', 'label': 'Вибратор'},
          {'value': 'beads', 'label': 'Бусы'},
          {'value': 'chastity', 'label': 'Пояс верности'},
          {'value': 'rope', 'label': 'Фиксация'},
        ];
      case 'bdsm':
        return [
          {'value': 'nipple_clamps', 'label': 'Зажимы'},
          {'value': 'breast_forms', 'label': 'Накладная грудь'},
          {'value': 'collar', 'label': 'Ошейник'},
          {'value': 'blindfold', 'label': 'Повязка'},
          {'value': 'cuffs', 'label': 'Манжеты'},
        ];
      case 'costume':
        return [
          {'value': 'costume_maid', 'label': 'Горничная'},
          {'value': 'costume_catgirl', 'label': 'Кошкодевочка'},
          {'value': 'costume_nurse', 'label': 'Медсестра'},
          {'value': 'costume_student', 'label': 'Студентка'},
          {'value': 'costume_bunny', 'label': 'Зайка'},
          {'value': 'costume_secretary', 'label': 'Секретарша'},
        ];
      case 'clothing_top':
        return [
          {'value': 'blouse', 'label': 'Блузка'},
          {'value': 'top', 'label': 'Топ'},
          {'value': 'sweater', 'label': 'Свитер'},
          {'value': 'bodysuit', 'label': 'Боди'},
        ];
      case 'clothing_bottom':
        return [
          {'value': 'skirt', 'label': 'Юбка'},
          {'value': 'pants', 'label': 'Брюки'},
          {'value': 'shorts', 'label': 'Шорты'},
          {'value': 'leggings', 'label': 'Лосины'},
          {'value': 'dress', 'label': 'Платье'},
          {'value': 'stockings', 'label': 'Чулки'},
          {'value': 'tights', 'label': 'Колготки'},
          {'value': 'lingerie', 'label': 'Бельё'},
        ];
      case 'clothing_outer':
        return [
          {'value': 'jacket', 'label': 'Куртка'},
          {'value': 'coat', 'label': 'Пальто'},
          {'value': 'cardigan', 'label': 'Кардиган'},
        ];
      case 'footwear':
        return [
          {'value': 'heels', 'label': 'Каблуки'},
          {'value': 'boots', 'label': 'Сапоги'},
          {'value': 'sneakers', 'label': 'Кроссовки'},
          {'value': 'sandals', 'label': 'Сандалии'},
          {'value': 'home_shoes', 'label': 'Домашняя'},
        ];
      case 'accessory':
        return [
          {'value': 'glasses', 'label': 'Очки'},
          {'value': 'bag', 'label': 'Сумка'},
          {'value': 'jewelry', 'label': 'Украшения'},
          {'value': 'hat', 'label': 'Головной убор'},
          {'value': 'scarf', 'label': 'Шарф'},
          {'value': 'gloves', 'label': 'Перчатки'},
          {'value': 'makeup', 'label': 'Макияж'},
        ];
      case 'practice':
        return [
          {'value': 'water', 'label': 'Вода'},
        ];
      default:
        return [
          {'value': 'other', 'label': 'Другое'},
        ];
    }
  }

  static Map<String, String> _zoneSlotFor(String subtype) {
    switch (subtype) {
      case 'plug':
      case 'beads':
        return {'zone': 'anal', 'slot': 'worn'};
      case 'dildo':
      case 'rope':
        return {'zone': 'anal', 'slot': 'active'};
      case 'vibrator':
        return {'zone': 'active', 'slot': 'active'};
      case 'chastity':
        return {'zone': 'wearing', 'slot': 'background'};
      case 'nipple_clamps':
      case 'breast_forms':
      case 'collar':
      case 'blindfold':
      case 'cuffs':
        return {'zone': 'wearing', 'slot': 'worn'};
      case 'water':
        return {'zone': 'practice', 'slot': 'habit'};
      default:
        return {'zone': 'wearing', 'slot': 'outfit'};
    }
  }

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final items = await DatabaseHelper.instance.getItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _isLoading = false;
    });
  }

  Future<String?> _persistPhoto(String tmpPath) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${dir.path}/photos');
      if (!await photosDir.exists()) {
        await photosDir.create(recursive: true);
      }
      final fileName = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final newPath = '${photosDir.path}/$fileName';
      await File(tmpPath).copy(newPath);
      return newPath;
    } catch (_) {
      return null;
    }
  }

  void _showAddSheet() {
    final nameController = TextEditingController();
    String? selectedCategory;
    String? selectedSubtype;
    String? selectedPhotoPath;
    String? selectedDen;
    String? selectedSize;
    String? selectedDiameter;
    String? selectedLength;
    String? selectedMaterial;
    String? selectedSections;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          void resetAttrs() {
            selectedDen = null;
            selectedSize = null;
            selectedDiameter = null;
            selectedLength = null;
            selectedMaterial = null;
            selectedSections = null;
          }

          Widget attrField(String label, List<String> options, String? current, void Function(String?) onPick) {
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('${label}_$current'),
                    initialValue: current,
                    dropdownColor: const Color(0xFF16161A),
                    hint: const Text('Выберите', style: TextStyle(color: Colors.grey)),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: const Color(0xFF16161A),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                    ),
                    items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                    onChanged: onPick,
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            );
          }

          Future<void> pickPhoto() async {
            final source = await showModalBottomSheet<ImageSource>(
              context: context,
              backgroundColor: const Color(0xFF16161A),
              builder: (ctx) => SafeArea(
                child: Wrap(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.camera_alt, color: Color(0xFF9D4EDD)),
                      title: const Text('Сделать фото'),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo_library, color: Color(0xFF9D4EDD)),
                      title: const Text('Выбрать из галереи'),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ],
                ),
              ),
            );
            if (source == null) return;
            final XFile? photo = await _picker.pickImage(source: source, imageQuality: 50);
            if (photo != null) {
              final saved = await _persistPhoto(photo.path);
              setSheetState(() => selectedPhotoPath = saved ?? photo.path);
            }
          }

          final canSave = selectedSubtype != null && nameController.text.trim().isNotEmpty;

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E24),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Новый предмет', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  const Text('Категория', style: TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: _menuCategories.map((cat) {
                      final selected = selectedCategory == cat['key'];
                      return GestureDetector(
                        onTap: () => setSheetState(() {
                          selectedCategory = cat['key'];
                          selectedSubtype = null;
                          resetAttrs();
                        }),
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF9D4EDD).withValues(alpha: 0.25)
                                : const Color(0xFF16161A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFF9D4EDD)
                                  : Colors.white.withValues(alpha: 0.08),
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              getIconForSubtype(cat['icon']!),
                              const SizedBox(height: 8),
                              Text(
                                cat['name']!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selected ? Colors.white : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: selectedCategory == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Что добавить?', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _subtypesFor(selectedCategory!).map((sub) {
                              final selected = selectedSubtype == sub['value'];
                              return GestureDetector(
                                onTap: () => setSheetState(() {
                                  selectedSubtype = sub['value'];
                                  resetAttrs();
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF9D4EDD).withValues(alpha: 0.3)
                                        : const Color(0xFF16161A),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFF9D4EDD)
                                          : Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (selected) ...[
                                        const Icon(Icons.check, size: 16, color: Color(0xFFC77DFF)),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        sub['label']!,
                                        style: TextStyle(
                                          color: selected ? Colors.white : Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: selectedSubtype == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: GestureDetector(
                              onTap: pickPhoto,
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: const Color(0xFF9D4EDD).withValues(alpha: 0.3)),
                                ),
                                child: selectedPhotoPath != null
                                    ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.file(File(selectedPhotoPath!), fit: BoxFit.cover),
                                )
                                    : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, color: Color(0xFF9D4EDD), size: 30),
                                    SizedBox(height: 5),
                                    Text('Добавить\nфото', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Center(
                            child: Text('Фото предмета — необязательно',
                                style: TextStyle(fontSize: 11, color: Colors.grey)),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: nameController,
                            onChanged: (_) => setSheetState(() {}),
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: 'Например: Чёрные чулки 40 ден',
                              hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                              filled: true,
                              fillColor: const Color(0xFF16161A),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF9D4EDD)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text('Название — так вещь появится в гардеробе',
                              style: TextStyle(fontSize: 11, color: Colors.grey)),

                          if (_toySubtypes.contains(selectedSubtype)) ...[
                            attrField('Диаметр, см', _diameterOptions, selectedDiameter,
                                    (v) => setSheetState(() => selectedDiameter = v)),
                            attrField('Длина, см', _lengthOptions, selectedLength,
                                    (v) => setSheetState(() => selectedLength = v)),
                            attrField('Материал', _materialOptions, selectedMaterial,
                                    (v) => setSheetState(() => selectedMaterial = v)),
                          ],
                          if (selectedSubtype == 'beads')
                            attrField('Количество секций', _sectionOptions, selectedSections,
                                    (v) => setSheetState(() => selectedSections = v)),
                          if (_denSubtypes.contains(selectedSubtype))
                            attrField('Плотность, ден', _denOptions, selectedDen,
                                    (v) => setSheetState(() => selectedDen = v)),
                          if (_sizedSubtypes.contains(selectedSubtype))
                            attrField('Размер', _clothingSizes, selectedSize,
                                    (v) => setSheetState(() => selectedSize = v)),

                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.add),
                              label: const Text('Добавить', style: TextStyle(fontSize: 16)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF9D4EDD),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
                                disabledForegroundColor: Colors.grey,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: canSave
                                  ? () async {
                                final zoneSlot = _zoneSlotFor(selectedSubtype!);
                                final attrs = <String, dynamic>{};
                                if (selectedDen != null) attrs['den'] = selectedDen!;
                                if (selectedSize != null) attrs['size'] = selectedSize!;
                                if (selectedDiameter != null) attrs['diameter_cm'] = selectedDiameter!;
                                if (selectedLength != null) attrs['length_cm'] = selectedLength!;
                                if (selectedMaterial != null) attrs['material'] = selectedMaterial!;
                                if (selectedSections != null) attrs['sections'] = selectedSections!;
                                await DatabaseHelper.instance.addItem(InventoryItem(
                                  name: nameController.text.trim(),
                                  category: selectedCategory!,
                                  subtype: selectedSubtype!,
                                  zone: zoneSlot['zone']!,
                                  slot: zoneSlot['slot']!,
                                  is18Plus: selectedCategory == 'toy' || selectedCategory == 'bdsm',
                                  photoPath: selectedPhotoPath,
                                  attrs: attrs,
                                ));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Предмет добавлен в гардероб')),
                                );
                                Navigator.pop(context);
                                _loadItems();
                              }
                                  : null,
                            ),
                          ),
                        ],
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

  void _deleteItem(int id) async {
    for (final item in _items) {
      if (item.id == id && item.photoPath != null) {
        try {
          final f = File(item.photoPath!);
          if (await f.exists()) await f.delete();
        } catch (_) {}
      }
    }
    await DatabaseHelper.instance.deleteItem(id);
    _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        backgroundColor: const Color(0xFF9D4EDD),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? const Center(
        child: Text(
          'Твой инвентарь пуст.\nДобавь вещи, чтобы получать задания.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final hasPhoto = item.photoPath != null && File(item.photoPath!).existsSync();
          return Dismissible(
            key: Key(item.id.toString()),
            background: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.centerRight,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _deleteItem(item.id!),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16161A),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  hasPhoto
                      ? Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: FileImage(File(item.photoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                      : getIconForSubtype(item.subtype),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.subtype} · ${item.zone} · ${item.slot}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.attrs.isNotEmpty)
                          Text(
                            item.attrs.entries.map((e) => '${e.key}: ${e.value}').join(', '),
                            style: const TextStyle(color: Colors.grey, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (item.is18Plus)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        '18+',
                        style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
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
}