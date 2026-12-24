import 'top_toast.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'database.dart';
import 'models.dart';
import 'app_locale.dart';
import 'services.dart';
import 'icons/pulse_icons.dart';
import 'toys_screen.dart';
import 'wardrobe_catalog.dart';
import 'wardrobe_catalog_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<InventoryItem> _items = [];
  bool _isLoading = true;
  final ImagePicker _picker = ImagePicker();

  static const List<String> _materialOptions = [
    'Силикон', 'ТПР (киберскин)', 'ПВХ', 'Металл (сталь)', 'Стекло', 'ABS-пластик',
  ];

  static const Set<String> _toySubtypes = {
    'plug', 'dildo', 'vibrator', 'beads', 'chastity', 'rope',
    'tail_plug', 'vibrating_plug', 'inflatable_plug', 'jewel_plug',
    'kegel_balls', 'anal_douche', 'prostate_massager', 'gag',
    'masturbator', 'strapon', 'paddle', 'spreader_bar', 'pump',
  };
  static const Set<String> _denSubtypes = {'stockings', 'tights'};
  static const Set<String> _sizedSubtypes = {
    'stockings', 'tights', 'kneesocks', 'garter_belt',
    'skirt', 'pants', 'jeans', 'shorts', 'leggings', 'capri',
    'dress', 'sarafan', 'jumpsuit', 'tutu',
    'blouse', 'top', 'sweater', 'bodysuit', 'turtleneck', 'oversized_shirt', 'tunic',
    'jacket', 'coat', 'cardigan', 'trench', 'puffer', 'fur_coat',
    'heels', 'boots', 'sneakers', 'sandals', 'home_shoes',
    'ballerinas', 'booties', 'slippers', 'gloves',
    'panties_thong', 'panties_tanga', 'panties_brazilian', 'panties_shorts',
    'bra_bralette', 'bra_pushup', 'bra_balconette', 'bra_sport', 'lingerie_set',
    'nightgown', 'pajamas', 'robe', 'swimsuit',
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
    {'key': 'lingerie', 'name': 'Бельё', 'icon': 'panties_thong'},
    {'key': 'home_sleep', 'name': 'Дом и сон', 'icon': 'nightgown'},
    {'key': 'accessory', 'name': 'Аксессуары', 'icon': 'glasses'},
  ];

  static List<Map<String, String>> _subtypesFor(String category) {
    switch (category) {
      case 'toy':
        return [
          {'value': 'plug', 'label': 'Пробка'},
          {'value': 'tail_plug', 'label': 'Пробка с хвостом'},
          {'value': 'vibrating_plug', 'label': 'Вибропробка'},
          {'value': 'inflatable_plug', 'label': 'Инфляционная'},
          {'value': 'jewel_plug', 'label': 'Ювелирная'},
          {'value': 'dildo', 'label': 'Дилдо'},
          {'value': 'vibrator', 'label': 'Вибратор'},
          {'value': 'beads', 'label': 'Бусы'},
          {'value': 'kegel_balls', 'label': 'Шарики Кегеля'},
          {'value': 'anal_douche', 'label': 'Анальный душ'},
          {'value': 'prostate_massager', 'label': 'Стимулятор простаты'},
          {'value': 'gag', 'label': 'Кляп'},
          {'value': 'masturbator', 'label': 'Мастурбатор'},
          {'value': 'strapon', 'label': 'Страпон'},
          {'value': 'paddle', 'label': 'Лопатка'},
          {'value': 'spreader_bar', 'label': 'Спредер-бар'},
          {'value': 'pump', 'label': 'Помпа'},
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
          {'value': 'turtleneck', 'label': 'Водолазка'},
          {'value': 'oversized_shirt', 'label': 'Рубашка оверсайз'},
          {'value': 'tunic', 'label': 'Туника'},
        ];
      case 'clothing_bottom':
        return [
          {'value': 'skirt', 'label': 'Юбка'},
          {'value': 'pants', 'label': 'Брюки'},
          {'value': 'jeans', 'label': 'Джинсы'},
          {'value': 'shorts', 'label': 'Шорты'},
          {'value': 'leggings', 'label': 'Лосины'},
          {'value': 'capri', 'label': 'Капри'},
          {'value': 'dress', 'label': 'Платье'},
          {'value': 'sarafan', 'label': 'Сарафан'},
          {'value': 'jumpsuit', 'label': 'Комбинезон'},
          {'value': 'tutu', 'label': 'Пачка'},
        ];
      case 'clothing_outer':
        return [
          {'value': 'jacket', 'label': 'Куртка'},
          {'value': 'coat', 'label': 'Пальто'},
          {'value': 'cardigan', 'label': 'Кардиган'},
          {'value': 'trench', 'label': 'Тренч'},
          {'value': 'puffer', 'label': 'Пуховик'},
          {'value': 'fur_coat', 'label': 'Шуба/Дублёнка'},
        ];
      case 'footwear':
        return [
          {'value': 'heels', 'label': 'Каблуки'},
          {'value': 'boots', 'label': 'Сапоги'},
          {'value': 'sneakers', 'label': 'Кроссовки'},
          {'value': 'sandals', 'label': 'Сандалии'},
          {'value': 'home_shoes', 'label': 'Домашняя'},
          {'value': 'ballerinas', 'label': 'Балетки'},
          {'value': 'booties', 'label': 'Ботильоны'},
          {'value': 'slippers', 'label': 'Шлёпанцы'},
        ];
      case 'lingerie':
        return [
          {'value': 'panties_thong', 'label': 'Стринги'},
          {'value': 'panties_tanga', 'label': 'Танга'},
          {'value': 'panties_brazilian', 'label': 'Бразилиана'},
          {'value': 'panties_shorts', 'label': 'Шортики'},
          {'value': 'bra_bralette', 'label': 'Бралетт'},
          {'value': 'bra_pushup', 'label': 'Пуш-ап'},
          {'value': 'bra_balconette', 'label': 'Балконет'},
          {'value': 'bra_sport', 'label': 'Спорт-бра'},
          {'value': 'stockings', 'label': 'Чулки'},
          {'value': 'tights', 'label': 'Колготки'},
          {'value': 'kneesocks', 'label': 'Гольфы'},
          {'value': 'garter_belt', 'label': 'Гартер-пояс'},
          {'value': 'lingerie_set', 'label': 'Комплект'},
        ];
      case 'home_sleep':
        return [
          {'value': 'nightgown', 'label': 'Ночная сорочка'},
          {'value': 'pajamas', 'label': 'Пижама'},
          {'value': 'robe', 'label': 'Халат'},
          {'value': 'swimsuit', 'label': 'Купальник'},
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
      case 'tail_plug':
      case 'vibrating_plug':
      case 'inflatable_plug':
      case 'jewel_plug':
      case 'kegel_balls':
        return {'zone': 'anal', 'slot': 'worn'};
      case 'dildo':
      case 'rope':
      case 'prostate_massager':
        return {'zone': 'anal', 'slot': 'active'};
      case 'vibrator':
      case 'paddle':
      case 'spreader_bar':
      case 'pump':
        return {'zone': 'active', 'slot': 'active'};
      case 'anal_douche':
        return {'zone': 'practice', 'slot': 'habit'};
      case 'chastity':
        return {'zone': 'wearing', 'slot': 'background'};
      case 'gag':
        return {'zone': 'oral', 'slot': 'worn'};
      case 'masturbator':
        return {'zone': 'oral', 'slot': 'active'};
      case 'strapon':
        return {'zone': 'wearing', 'slot': 'worn'};
      case 'nipple_clamps':
      case 'breast_forms':
      case 'collar':
      case 'blindfold':
      case 'cuffs':
        return {'zone': 'wearing', 'slot': 'worn'};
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

  void _showAddSheet([InventoryItem? editingItem]) {
    final t = AppLocale.instance.t;
    final nameController =
        TextEditingController(text: editingItem?.name ?? '');
    String? selectedCategory = editingItem?.category;
    String? selectedSubtype = editingItem?.subtype;
    String? selectedPhotoPath = editingItem?.photoPath;
    final diameterCtrl = TextEditingController(
        text: editingItem?.attrs['diameter_cm']?.toString() ?? '');
    final lengthCtrl = TextEditingController(
        text: editingItem?.attrs['length_cm']?.toString() ?? '');
    final denCtrl = TextEditingController(
        text: editingItem?.attrs['den']?.toString() ?? '');
    final sectionsCtrl = TextEditingController(
        text: editingItem?.attrs['sections']?.toString() ?? '');
    final sizeCtrl = TextEditingController(
        text: editingItem?.attrs['size']?.toString() ?? '');
    final tailCtrl = TextEditingController(
        text: editingItem?.attrs['tail']?.toString() ?? '');
    final pumpsCtrl = TextEditingController(
        text: editingItem?.attrs['pumps']?.toString() ?? '');
    String? selectedMaterial = editingItem?.attrs['material']?.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          void resetAttrs() {
            diameterCtrl.clear();
            lengthCtrl.clear();
            denCtrl.clear();
            sectionsCtrl.clear();
            sizeCtrl.clear();
            tailCtrl.clear();
            pumpsCtrl.clear();
            selectedMaterial = null;
          }

          Widget numberField({
            required String label,
            String? hint,
            required TextEditingController controller,
            bool isInt = false,
            String? example,
          }) {
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    onChanged: (_) => setSheetState(() {}),
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: !isInt),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(isInt ? '[0-9]' : '[0-9.,]')),
                    ],
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: example != null
                          ? t(example)
                          : t(isInt ? 'Например: 4' : 'Например: 3.5'),
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFF16161A),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF9D4EDD)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(t(label),
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  if (hint != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(t(hint),
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white38)),
                    ),
                ],
              ),
            );
          }

          Widget textField({
            required String label,
            String? hint,
            required TextEditingController controller,
            String? example,
          }) {
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    onChanged: (_) => setSheetState(() {}),
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: example != null ? t(example) : t('Например: M'),
                      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFF16161A),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                        BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF9D4EDD)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(t(label),
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  if (hint != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(t(hint),
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white38)),
                    ),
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
                      leading: const Icon(Icons.camera_alt,
                          color: Color(0xFF9D4EDD)),
                      title: Text(t('Сделать фото')),
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                    ListTile(
                      leading: const Icon(Icons.photo_library,
                          color: Color(0xFF9D4EDD)),
                      title: Text(t('Выбрать из галереи')),
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ],
                ),
              ),
            );
            if (source == null) return;
            final XFile? photo =
            await _picker.pickImage(source: source, imageQuality: 50);
            if (photo != null) {
              final saved = await _persistPhoto(photo.path);
              setSheetState(() => selectedPhotoPath = saved ?? photo.path);
            }
          }

          final canSave =
              selectedSubtype != null && nameController.text.trim().isNotEmpty;

          return Container(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88),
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
                  Text(
                      editingItem == null
                          ? t('Новый предмет')
                          : t('Редактировать предмет'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  Text(t('Категория'),
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey)),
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
                                ? const Color(0xFF9D4EDD)
                                .withValues(alpha: 0.25)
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
                              PulseIcon(
                                WardrobeCatalog.iconForCategory(cat['key']!),
                                size: 32,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                t(cat['name']!),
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
                          Text(t('Что добавить?'),
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                            _subtypesFor(selectedCategory!).map((sub) {
                              final selected =
                                  selectedSubtype == sub['value'];
                              return GestureDetector(
                                onTap: () => setSheetState(() {
                                  selectedSubtype = sub['value'];
                                  resetAttrs();
                                }),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF9D4EDD)
                                        .withValues(alpha: 0.3)
                                        : const Color(0xFF16161A),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: selected
                                          ? const Color(0xFF9D4EDD)
                                          : Colors.white
                                          .withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (selected) ...[
                                        const Icon(Icons.check,
                                            size: 16,
                                            color: Color(0xFFC77DFF)),
                                        const SizedBox(width: 6),
                                      ],
                                      Text(
                                        t(sub['label']!),
                                        style: TextStyle(
                                          color: selected
                                              ? Colors.white
                                              : Colors.grey,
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
                                  color: Colors.white
                                      .withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                      color: const Color(0xFF9D4EDD)
                                          .withValues(alpha: 0.3)),
                                ),
                                child: selectedPhotoPath != null
                                    ? ClipRRect(
                                  borderRadius:
                                  BorderRadius.circular(15),
                                  child: Image.file(
                                      File(selectedPhotoPath!),
                                      fit: BoxFit.cover),
                                )
                                    : Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.add_a_photo,
                                        color: Color(0xFF9D4EDD),
                                        size: 30),
                                    const SizedBox(height: 5),
                                    Text(t('Добавить\nфото'),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.grey)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: Text(t('Фото предмета — необязательно'),
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          ),
                          const SizedBox(height: 16),

                          TextField(
                            controller: nameController,
                            onChanged: (_) => setSheetState(() {}),
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: t('Например: Чёрные чулки 40 ден'),
                              hintStyle: const TextStyle(
                                  color: Colors.grey, fontSize: 14),
                              filled: true,
                              fillColor: const Color(0xFF16161A),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.white
                                        .withValues(alpha: 0.08)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.white
                                        .withValues(alpha: 0.08)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: Color(0xFF9D4EDD)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(t('Название — так вещь появится в гардеробе'),
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.grey)),

                          if (_toySubtypes.contains(selectedSubtype)) ...[
                            numberField(
                              label:
                              'Диаметр, см — ширина в самом широком месте',
                              hint:
                              'Знаешь только обхват? Раздели его на 3,14 — это и есть диаметр. Пример: обхват 15,7 см → 5 см',
                              controller: diameterCtrl,
                              example: 'Например: 3.5',
                            ),
                            numberField(
                              label: 'Длина, см',
                              controller: lengthCtrl,
                              example: 'Например: 15',
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  DropdownButtonFormField<String>(
                                    key: ValueKey(
                                        'material_$selectedMaterial'),
                                    initialValue: selectedMaterial,
                                    dropdownColor:
                                    const Color(0xFF16161A),
                                    hint: Text(t('Выберите'),
                                        style: const TextStyle(
                                            color: Colors.grey)),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor:
                                      const Color(0xFF16161A),
                                      contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Colors.white
                                                .withValues(
                                                alpha: 0.08)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Colors.white
                                                .withValues(
                                                alpha: 0.08)),
                                      ),
                                    ),
                                    items: _materialOptions
                                        .map((o) => DropdownMenuItem(
                                        value: o, child: Text(t(o))))
                                        .toList(),
                                    onChanged: (v) => setSheetState(
                                            () => selectedMaterial = v),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(t('Материал'),
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey)),
                                ],
                              ),
                            ),
                          ],
                          if (selectedSubtype == 'tail_plug')
                            textField(
                              label: 'Хвост — лисий, кошачий, кроличий…',
                              controller: tailCtrl,
                              example: 'Например: лисий',
                            ),
                          if (selectedSubtype == 'inflatable_plug')
                            numberField(
                              label: 'Максимальная накачка, груш',
                              controller: pumpsCtrl,
                              isInt: true,
                              example: 'Например: 3',
                            ),
                          if (selectedSubtype == 'beads')
                            numberField(
                              label: 'Количество секций',
                              controller: sectionsCtrl,
                              isInt: true,
                              example: 'Например: 4',
                            ),
                          if (_denSubtypes.contains(selectedSubtype))
                            numberField(
                              label: 'Плотность, ден',
                              controller: denCtrl,
                              isInt: true,
                              example: 'Например: 40',
                            ),
                          if (_sizedSubtypes.contains(selectedSubtype))
                            textField(
                              label: 'Размер — любой: XS, M, 46, 10XL…',
                              controller: sizeCtrl,
                              example: 'Например: M',
                            ),

                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: Icon(editingItem == null ? Icons.add : Icons.save),
                              label: Text(
                                  editingItem == null
                                      ? t('Добавить')
                                      : t('Сохранить'),
                                  style: const TextStyle(fontSize: 16)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                const Color(0xFF9D4EDD),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.white
                                    .withValues(alpha: 0.08),
                                disabledForegroundColor: Colors.grey,
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(12)),
                              ),
                              onPressed: canSave
                                  ? () async {
                                final zoneSlot =
                                _zoneSlotFor(selectedSubtype!);
                                final attrs = <String, dynamic>{};

                                String? normDouble(String raw) {
                                  final s =
                                  raw.trim().replaceAll(',', '.');
                                  if (s.isEmpty) return null;
                                  final v = double.tryParse(s);
                                  return (v == null || v <= 0) ? null : s;
                                }

                                String? normInt(String raw) {
                                  final s =
                                  raw.trim().replaceAll(',', '.');
                                  if (s.isEmpty) return null;
                                  final v = int.tryParse(s);
                                  return (v == null || v <= 0)
                                      ? null
                                      : v.toString();
                                }

                                final d = normDouble(diameterCtrl.text);
                                if (d != null) attrs['diameter_cm'] = d;
                                final l = normDouble(lengthCtrl.text);
                                if (l != null) attrs['length_cm'] = l;
                                final den = normInt(denCtrl.text);
                                if (den != null) attrs['den'] = den;
                                final sec = normInt(sectionsCtrl.text);
                                if (sec != null) attrs['sections'] = sec;
                                final pumps = normInt(pumpsCtrl.text);
                                if (pumps != null) attrs['pumps'] = pumps;
                                final size = sizeCtrl.text.trim();
                                if (size.isNotEmpty) attrs['size'] = size;
                                final tail = tailCtrl.text.trim();
                                if (tail.isNotEmpty) attrs['tail'] = tail;
                                if (selectedMaterial != null) {
                                  attrs['material'] = selectedMaterial!;
                                }

                                final updatedItem = InventoryItem(
                                  id: editingItem?.id,
                                  name: nameController.text.trim(),
                                  category: selectedCategory!,
                                  subtype: selectedSubtype!,
                                  zone: zoneSlot['zone']!,
                                  slot: zoneSlot['slot']!,
                                  is18Plus: selectedCategory == 'toy' ||
                                      selectedCategory == 'bdsm',
                                  photoPath: selectedPhotoPath,
                                  attrs: attrs,
                                );
                                if (editingItem == null) {
                                  await DatabaseHelper.instance.addItem(updatedItem);
                                } else {
                                  await DatabaseHelper.instance.updateItem(
                                      editingItem.id!, updatedItem);
                                }
                                await checkAchievements();
                                showTopToast(
                                  context,
                                  editingItem == null
                                      ? t('Предмет добавлен в гардероб')
                                      : t('Предмет сохранён'),
                                  icon: Icons.checkroom,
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
    final removed = _items.firstWhere(
      (item) => item.id == id,
      orElse: () => InventoryItem(name: '', category: '', zone: ''),
    );
    await DatabaseHelper.instance.deleteItem(id);
    await _loadItems();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocale.instance.t('Предмет удалён')),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: AppLocale.instance.t('Отменить'),
          onPressed: () async {
            final db = await DatabaseHelper.instance.database;
            final map = removed.toMap();
            map['id'] = removed.id;
            await db.insert(
              'items',
              map,
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
            await _loadItems();
          },
        ),
      ),
    );
  }

  Widget _catalogCard(
    String title,
    String subtitle,
    String icon,
    Widget screen,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF16161A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF9D4EDD).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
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
                    const Color(0xFF9D4EDD).withValues(alpha: 0.4),
                    const Color(0xFF16161A),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF9D4EDD).withValues(alpha: 0.4),
                ),
              ),
              child: Center(child: PulseIcon(icon, size: 30)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _inventoryIcon(InventoryItem item) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF9D4EDD).withValues(alpha: 0.4),
            const Color(0xFF16161A),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF9D4EDD).withValues(alpha: 0.4),
        ),
      ),
      child: Center(
        child: PulseIcon(WardrobeCatalog.iconForItem(item), size: 36),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocale.instance.t;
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
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Column(
              children: [
                _catalogCard(
                  t('Каталог вещей'),
                  t('Одежда, бельё, костюмы и аксессуары'),
                  PulseIcons.dress,
                  const WardrobeCatalogScreen(),
                ),
                const SizedBox(height: 8),
                _catalogCard(
                  t('Игрушки 18+'),
                  t('Каталог с фильтрами, поиском и избранным'),
                  PulseIcons.vibrator,
                  const ToysScreen(),
                ),
              ],
            ),
          ),
          Expanded(
            child: _items.isEmpty
          ? Center(
        child: Text(
          AppLocale.instance
              .t('Твой инвентарь пуст.\nДобавь вещи, чтобы получать задания.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final hasPhoto = item.photoPath != null &&
              File(item.photoPath!).existsSync();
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
            child: GestureDetector(
              onTap: () => _showAddSheet(item),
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
                        image:
                        FileImage(File(item.photoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                      : _inventoryIcon(item),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${item.subtype} · ${item.zone} · ${item.slot}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (item.attrs.isNotEmpty)
                          Text(
                            item.attrs.entries
                                .map((e) =>
                            '${e.key}: ${e.value}')
                                .join(', '),
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (item.is18Plus)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.redAccent
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        '18+',
                        style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                ],
              ),
            ),
            ),
          );
        },
      ),
          ),
        ],
      ),
    );
  }
}
