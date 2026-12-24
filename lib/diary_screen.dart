import 'top_toast.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_locale.dart';
import 'services.dart';
import 'database.dart';
import 'models.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = true;
  bool _isEditable = false;
  int _dailyPoints = 0;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadNote() async {
    setState(() => _isLoading = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final now = DateTime.now();
    _isEditable = _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;

    final note = await DatabaseHelper.instance.getDiaryNote(dateStr);
    final points = await DatabaseHelper.instance.getPointsForDate(dateStr);

    if (mounted) {
      setState(() {
        _textController.text = note?.text ?? '';
        _dailyPoints = points;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveNote() async {
    if (!_isEditable) return;
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    await DatabaseHelper.instance.saveDiaryNote(DiaryNote(
      date: dateStr,
      text: _textController.text,
    ));
    await checkAchievements();

    if (mounted) {
      showTopToast(
        context,
        AppLocale.instance.t('Заметка сохранена!'),
        icon: Icons.book_outlined,
      );
      FocusScope.of(context).unfocus();
    }
  }

  void _changeDay(int days) {
    final newDate = _selectedDate.add(Duration(days: days));
    final now = DateTime.now();

    if (newDate.isAfter(DateTime(now.year, now.month, now.day))) return;

    setState(() {
      _selectedDate = newDate;
    });
    _loadNote();
  }

  void _goToToday() {
    setState(() {
      _selectedDate = DateTime.now();
    });
    _loadNote();
  }

  @override
  Widget build(BuildContext context) {
    final isToday = _isEditable;
    final dateFormat =
        DateFormat('d MMMM yyyy', AppLocale.instance.lang);
    final now = DateTime.now();
    final canGoForward = !(_selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppLocale.instance.t('Дневник'),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          if (!isToday)
            TextButton.icon(
              onPressed: _goToToday,
              icon: const Icon(Icons.today, color: Color(0xFFC77DFF), size: 18),
              label: Text(AppLocale.instance.t('Сегодня'),
                  style: const TextStyle(color: Color(0xFFC77DFF))),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            color: const Color(0xFF16161A),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                  onPressed: () => _changeDay(-1),
                ),
                Text(
                  isToday
                      ? AppLocale.instance.t('Сегодня')
                      : dateFormat.format(_selectedDate),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isToday ? const Color(0xFF9D4EDD) : Colors.white,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right,
                    color: canGoForward ? Colors.white : Colors.white24,
                  ),
                  onPressed: canGoForward ? () => _changeDay(1) : null,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.star, color: Color(0xFFC77DFF)),
                const SizedBox(width: 8),
                Text(
                  AppLocale.instance.tf(
                      'Баллов за день: {n}', {'n': '$_dailyPoints'}),
                  style: const TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF16161A),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isToday ? const Color(0xFF9D4EDD).withValues(alpha: 0.3) : Colors.transparent,
                  ),
                ),
                child: TextField(
                  controller: _textController,
                  readOnly: !isToday,
                  maxLines: null,
                  expands: true,
                  style: TextStyle(
                    color: isToday ? Colors.white : Colors.grey,
                    fontSize: 16,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: isToday
                        ? AppLocale.instance
                            .t('Как прошёл день? Запиши свои мысли...')
                        : AppLocale.instance.t('Заметок за этот день нет.'),
                    hintStyle: const TextStyle(color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          if (isToday)
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9D4EDD),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: const Icon(Icons.save),
                  label: Text(AppLocale.instance.t('Сохранить заметку'),
                      style: const TextStyle(fontSize: 16)),
                  onPressed: _saveNote,
                ),
              ),
            ),
          if (!isToday)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, color: Colors.grey, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppLocale.instance
                          .t('Редактирование доступно только в текущий день'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
