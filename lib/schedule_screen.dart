import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_widget/home_widget.dart';
import 'app_locale.dart';
import 'database.dart';
import 'models.dart';
import 'services.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<ScheduleShift> _shifts = [];
  DateTime _currentMonth = DateTime.now();
  bool _isLoading = true;
  bool _selectionMode = false;
  final Set<String> _selectedDates = {};

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    final shifts = await DatabaseHelper.instance.getSchedule();
    if (!mounted) return;
    setState(() {
      _shifts = shifts;
      _isLoading = false;
    });
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int _toMin(String s) {
    final p = s.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  ScheduleShift? _shiftOf(String dateStr) {
    for (final s in _shifts) {
      if (s.date == dateStr) return s;
    }
    return null;
  }

  Future<void> _updateWidgetData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final shifts = await DatabaseHelper.instance.getSchedule();
      final now = DateTime.now();
      final tomorrow = now.add(const Duration(days: 1));
      final tomorrowStr = DateFormat('yyyy-MM-dd').format(tomorrow);
      final t = shifts.firstWhere(
            (s) => s.date == tomorrowStr,
        orElse: () => ScheduleShift(date: tomorrowStr, isDayOff: true),
      );

      String nextShift = AppLocale.instance.t('Выходной');
      String sleepTime = '—';
      if (!t.isDayOff && t.shiftStart != null) {
        nextShift = '${t.shiftStart!.substring(0, 5)}';
        final sleepHours = prefs.getInt('sleep_hours') ?? 8;
        final prepMin = prefs.getInt('prep_minutes') ?? 60;
        final p = t.shiftStart!.split(':');
        final startMin = int.parse(p[0]) * 60 + int.parse(p[1]);
        var wake = startMin - prepMin;
        if (wake < 0) wake += 1440;
        var sleep = ((wake - sleepHours * 60) % 1440 + 1440) % 1440;
        sleepTime =
            '${(sleep ~/ 60).toString().padLeft(2, '0')}:${(sleep % 60).toString().padLeft(2, '0')}';
      }

      await HomeWidget.saveWidgetData<String>('next_shift', nextShift);
      await HomeWidget.saveWidgetData<String>('sleep_time', sleepTime);
      await HomeWidget.updateWidget(androidName: 'PulseWidget');
    } catch (_) {}
  }

  Future<void> _saveShift(
      String date, String? start, String? end, bool isDayOff) async {
    await DatabaseHelper.instance.saveShift(ScheduleShift(
      date: date,
      shiftStart: start,
      shiftEnd: end,
      isDayOff: isDayOff,
    ));
    await checkAchievements();
    await _loadSchedule();
    await _updateWidgetData();
  }

  void _showShiftDialog(String date) {
    final existing = _shifts.firstWhere(
      (s) => s.date == date,
      orElse: () => ScheduleShift(date: date),
    );
    final startCtrl =
        TextEditingController(text: existing.shiftStart ?? '09:00');
    final endCtrl = TextEditingController(text: existing.shiftEnd ?? '18:00');
    bool isDayOff = existing.isDayOff;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF16161A),
          title:
              Text(DateFormat('d MMMM', AppLocale.instance.lang)
                  .format(DateTime.parse(date))),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SwitchListTile(
                title: Text(AppLocale.instance.t('Выходной')),
                value: isDayOff,
                activeThumbColor: const Color(0xFF9D4EDD),
                onChanged: (v) => setState(() => isDayOff = v),
              ),
              if (!isDayOff) ...[
                TextField(
                  controller: startCtrl,
                  decoration: InputDecoration(
                      labelText: AppLocale.instance.t('Начало смены'),
                      labelStyle: const TextStyle(color: Colors.grey)),
                  onTap: () async {
                    final t = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 9, minute: 0));
                    if (t != null) {
                      startCtrl.text =
                          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: endCtrl,
                  decoration: InputDecoration(
                      labelText: AppLocale.instance.t('Конец смены'),
                      labelStyle: const TextStyle(color: Colors.grey)),
                  onTap: () async {
                    final t = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 18, minute: 0));
                    if (t != null) {
                      endCtrl.text =
                          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                    }
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await DatabaseHelper.instance.deleteShift(date);
                await _loadSchedule();
                await _updateWidgetData();
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(AppLocale.instance.t('Удалить'),
                  style: const TextStyle(color: Colors.redAccent)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9D4EDD),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                _saveShift(
                  date,
                  isDayOff ? null : startCtrl.text,
                  isDayOff ? null : endCtrl.text,
                  isDayOff,
                );
                Navigator.pop(context);
              },
              child: Text(AppLocale.instance.t('Сохранить')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyPatternWithDialog(String pattern) async {
    final startCtrl = TextEditingController(text: '09:00');
    final endCtrl = TextEditingController(text: '18:00');
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16161A),
        title: Text(AppLocale.instance.tf('Шаблон: {n}', {'n': pattern})),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: startCtrl,
              decoration: const InputDecoration(
                  labelText: 'Начало смены',
                  labelStyle: TextStyle(color: Colors.grey)),
              onTap: () async {
                final t = await showTimePicker(
                    context: ctx,
                    initialTime: const TimeOfDay(hour: 9, minute: 0));
                if (t != null) {
                  startCtrl.text =
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: endCtrl,
              decoration: const InputDecoration(
                  labelText: 'Конец смены',
                  labelStyle: TextStyle(color: Colors.grey)),
              onTap: () async {
                final t = await showTimePicker(
                    context: ctx,
                    initialTime: const TimeOfDay(hour: 18, minute: 0));
                if (t != null) {
                  endCtrl.text =
                      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocale.instance.t('Отмена'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9D4EDD),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(
                ctx, {'start': startCtrl.text, 'end': endCtrl.text}),
            child: Text(AppLocale.instance.t('Применить')),
          ),
        ],
      ),
    );
    if (result == null) return;
    await _applyPattern(pattern,
        start: result['start']!, end: result['end']!);
  }

  Future<void> _applyPattern(String pattern,
      {String start = '09:00', String end = '18:00'}) async {
    final startM = _currentMonth;
    final endM = DateTime(startM.year, startM.month + 1, 0);
    List<int> workDays;
    switch (pattern) {
      case '5/2':
        workDays = [1, 1, 1, 1, 1, 0, 0];
        break;
      case '2/2':
        workDays = [1, 1, 0, 0];
        break;
      case '3/1':
        workDays = [1, 1, 1, 0];
        break;
      case '3/3':
        workDays = [1, 1, 1, 0, 0, 0];
        break;
      default:
        workDays = [1, 1, 1, 1, 1, 0, 0];
    }
    int dayCounter = 0;
    for (int d = 1; d <= endM.day; d++) {
      final date = DateTime(startM.year, startM.month, d);
      bool isWork;
      if (pattern == '5/2') {
        isWork = date.weekday <= 5;
      } else {
        isWork = workDays[dayCounter % workDays.length] == 1;
        dayCounter++;
      }
      final dateStr = _fmtDate(date);
      await _saveShift(dateStr, isWork ? start : null, isWork ? end : null, !isWork);
    }
    await _loadSchedule();
    await _updateWidgetData();
  }

  void _selectAllDays() {
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    for (int d = 1; d <= daysInMonth; d++) {
      _selectedDates.add(_fmtDate(DateTime(
          _currentMonth.year, _currentMonth.month, d)));
    }
  }

  Future<void> _deleteSelected() async {
    if (_selectedDates.isEmpty) return;
    await DatabaseHelper.instance.deleteShiftsBatch(_selectedDates.toList());
    if (!mounted) return;
    setState(() {
      _selectionMode = false;
      _selectedDates.clear();
    });
    await _loadSchedule();
    await _updateWidgetData();
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedDates.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final firstWeekday = firstDay.weekday;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          DateFormat('MMMM yyyy', AppLocale.instance.lang)
              .format(_currentMonth),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_selectionMode)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              tooltip: AppLocale.instance.t('Очистить месяц'),
              onPressed: () async {
                final monthStr = DateFormat('yyyy-MM').format(_currentMonth);
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: const Color(0xFF16161A),
                    title: Text(AppLocale.instance.t('Очистить месяц?')),
                    content: Text(AppLocale.instance
                        .t('Все смены за этот месяц будут удалены.')),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(AppLocale.instance.t('Отмена'))),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(AppLocale.instance.t('Удалить')),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await DatabaseHelper.instance.clearMonthShifts(monthStr);
                  await _loadSchedule();
                  await _updateWidgetData();
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() {
              _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month - 1);
            }),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() {
              _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month + 1);
            }),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_selectionMode)
                  Container(
                    margin: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16161A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF9D4EDD).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocale.instance.tf(
                                'Выбрано: {n}', {'n': '${_selectedDates.length}'}),
                            style: const TextStyle(
                              color: Color(0xFFC77DFF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              setState(() => _selectAllDays()),
                          child: Text(AppLocale.instance.t('Выбрать все')),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.redAccent),
                          tooltip: AppLocale.instance.t('Удалить выбранные'),
                          onPressed:
                              _selectedDates.isEmpty ? null : _deleteSelected,
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: AppLocale.instance.t('Отмена'),
                          onPressed: _exitSelectionMode,
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    children: [
                      Text(AppLocale.instance.t('Шаблон:'),
                          style: const TextStyle(color: Colors.grey)),
                      const SizedBox(width: 10),
                      ...['5/2', '2/2', '3/1', '3/3'].map((p) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              label: Text(p),
                              backgroundColor: const Color(0xFF16161A),
                              labelStyle: const TextStyle(color: Colors.white),
                              onPressed: () => _applyPatternWithDialog(p),
                            ),
                          )),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      AppLocale.instance.t('Пн'),
                      AppLocale.instance.t('Вт'),
                      AppLocale.instance.t('Ср'),
                      AppLocale.instance.t('Чт'),
                      AppLocale.instance.t('Пт'),
                      AppLocale.instance.t('Сб'),
                      AppLocale.instance.t('Вс'),
                    ]
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(d,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: firstWeekday - 1 + lastDay.day,
                    itemBuilder: (context, index) {
                      if (index < firstWeekday - 1) return const SizedBox.shrink();
                      final day = index - (firstWeekday - 1) + 1;
                      final date = DateTime(
                          _currentMonth.year, _currentMonth.month, day);
                      final dateStr = _fmtDate(date);
                      final shift = _shiftOf(dateStr) ??
                          ScheduleShift(date: dateStr);
                      final isToday = date.day == DateTime.now().day &&
                          date.month == DateTime.now().month &&
                          date.year == DateTime.now().year;

                      final prevDate = date.subtract(const Duration(days: 1));
                      final prevShift = _shiftOf(_fmtDate(prevDate));
                      final hasNightContinuation = prevShift != null &&
                          !prevShift.isDayOff &&
                          prevShift.shiftStart != null &&
                          prevShift.shiftEnd != null &&
                          _toMin(prevShift.shiftEnd!) <
                              _toMin(prevShift.shiftStart!);

                      return GestureDetector(
                        onLongPress: () {
                          setState(() {
                            _selectionMode = true;
                            _selectedDates.add(dateStr);
                          });
                        },
                        onTap: () {
                          if (_selectionMode) {
                            setState(() {
                              if (_selectedDates.contains(dateStr)) {
                                _selectedDates.remove(dateStr);
                              } else {
                                _selectedDates.add(dateStr);
                              }
                            });
                          } else {
                            _showShiftDialog(dateStr);
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: shift.isDayOff
                                ? const Color(0xFF16161A)
                                : shift.shiftStart != null
                                    ? const Color(0xFF9D4EDD)
                                        .withValues(alpha: 0.3)
                                    : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                            border: isToday
                                ? Border.all(
                                    color: const Color(0xFFC77DFF), width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_selectionMode)
                                Checkbox(
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  value: _selectedDates.contains(dateStr),
                                  onChanged: (value) {
                                    setState(() {
                                      if (value == true) {
                                        _selectedDates.add(dateStr);
                                      } else {
                                        _selectedDates.remove(dateStr);
                                      }
                                    });
                                  },
                                ),
                              Text(
                                '$day',
                                style: TextStyle(
                                  color: shift.isDayOff
                                      ? Colors.grey
                                      : Colors.white,
                                  fontWeight: isToday
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              if (shift.shiftStart != null)
                                Text(
                                  shift.shiftStart!.substring(0, 5),
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 9),
                                ),
                              if (hasNightContinuation)
                                Text(
                                  AppLocale.instance.tf('до {time}', {
                                    'time':
                                        prevShift.shiftEnd!.substring(0, 5)
                                  }),
                                  style: const TextStyle(
                                      color: Color(0xFFC77DFF), fontSize: 8),
                                ),
                            ],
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
