import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'app_locale.dart';
import 'package:path_provider/path_provider.dart';
import 'database.dart';
import 'models.dart';

class _ReportEntry {
  final String path;
  final int taskId;
  final int timestamp;
  const _ReportEntry({
    required this.path,
    required this.taskId,
    required this.timestamp,
  });
}

class ReportsHistoryScreen extends StatefulWidget {
  const ReportsHistoryScreen({super.key});

  @override
  State<ReportsHistoryScreen> createState() => _ReportsHistoryScreenState();
}

class _ReportsHistoryScreenState extends State<ReportsHistoryScreen> {
  bool _isLoading = true;
  List<_ReportEntry> _entries = [];
  Map<int, TaskItem> _tasksById = {};
  int _missedCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dir = await getApplicationDocumentsDirectory();
    final checksDir = Directory('${dir.path}/checks');
    final entries = <_ReportEntry>[];
    if (await checksDir.exists()) {
      final re = RegExp(r'^check_(\d+)_(\d+)\.jpg$');
      await for (final e in checksDir.list()) {
        if (e is File) {
          final name =
              e.uri.pathSegments.isNotEmpty ? e.uri.pathSegments.last : '';
          final m = re.firstMatch(name);
          if (m != null) {
            entries.add(_ReportEntry(
              path: e.path,
              taskId: int.parse(m.group(1)!),
              timestamp: int.parse(m.group(2)!),
            ));
          }
        }
      }
    }
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final tasks = await DatabaseHelper.instance.getTasks();
    final byId = <int, TaskItem>{};
    for (final t in tasks) {
      if (t.id != null) byId[t.id!] = t;
    }

    final log = await DatabaseHelper.instance.getPointsLog();
    final missed = log.where((l) => l.reason == 'check_missed').length;

    if (!mounted) return;
    setState(() {
      _entries = entries;
      _tasksById = byId;
      _missedCount = missed;
      _isLoading = false;
    });
  }

  void _openPhoto(_ReportEntry entry) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InteractiveViewer(
                maxScale: 4,
                child: Image.file(File(entry.path)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                DateFormat('dd.MM.yyyy HH:mm').format(
                  DateTime.fromMillisecondsSinceEpoch(entry.timestamp),
                ),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('История отчётов', style: TextStyle(fontSize: 18)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_library_outlined,
                            color: Colors.grey.withValues(alpha: 0.5),
                            size: 56),
                        const SizedBox(height: 12),
                        Text(
                          AppLocale.instance.t('Отчётов пока нет'),
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppLocale.instance.t(
                              'Сделай фото-подтверждение активного пояса — снимок появится здесь'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (_missedCount > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A1414),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.redAccent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: Colors.redAccent),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                AppLocale.instance.tf(
                                    'Пропущено проверок: {n}',
                                    {'n': '$_missedCount'}),
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: _entries.length,
                      itemBuilder: (context, index) {
                        final e = _entries[index];
                        final task = _tasksById[e.taskId];
                        final dt =
                            DateTime.fromMillisecondsSinceEpoch(e.timestamp);
                        return GestureDetector(
                          onTap: () => _openPhoto(e),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF16161A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white10),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Image.file(
                                    File(e.path),
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        task?.title ??
                                            AppLocale.instance.tf(
                                                'Пояс #{id}',
                                                {'id': '${e.taskId}'}),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        DateFormat('dd.MM HH:mm').format(dt),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
    );
  }
}
