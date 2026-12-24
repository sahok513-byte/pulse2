import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'app_locale.dart';
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pulse.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path,
        version: 13, onCreate: _createDB, onUpgrade: _onUpgrade);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL, category TEXT NOT NULL, subtype TEXT DEFAULT 'other',
        zone TEXT NOT NULL, slot TEXT DEFAULT 'worn',
        is_18plus INTEGER DEFAULT 0, photo_path TEXT, attrs_json TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL, subtitle TEXT NOT NULL, zone TEXT NOT NULL,
        slot TEXT DEFAULT 'habit', status TEXT NOT NULL,
        reward INTEGER NOT NULL, penalty INTEGER NOT NULL,
        intensity INTEGER DEFAULT 1, item_id INTEGER,
        duration_sec INTEGER, started_at INTEGER,
        paused_total_sec INTEGER DEFAULT 0, paused_at INTEGER,
        bpm INTEGER, finisher_text TEXT,
        kind TEXT DEFAULT 'normal', hint TEXT,
        category TEXT DEFAULT '', created_at INTEGER,
        last_check_at INTEGER, last_check_photo TEXT,
        check_interval_sec INTEGER, missed_checks INTEGER DEFAULT 0,
        check_condition TEXT, check_deadline INTEGER,
        check_rerolls_left INTEGER DEFAULT 3,
        combo_key TEXT, combo_members TEXT, slot_cost INTEGER DEFAULT 1,
        hypno_members TEXT, hypno_duration_sec INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE schedule (
        date TEXT PRIMARY KEY,
        shift_start TEXT, shift_end TEXT, is_day_off INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE points_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_id INTEGER NOT NULL, delta INTEGER NOT NULL,
        reason TEXT NOT NULL, timestamp INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE diary_notes (
        date TEXT PRIMARY KEY, text TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE achievements (
        key TEXT PRIMARY KEY, unlocked_at INTEGER NOT NULL
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE items ADD COLUMN subtype TEXT DEFAULT "other"');
      await db.execute('ALTER TABLE items ADD COLUMN slot TEXT DEFAULT "worn"');
      await db.execute('ALTER TABLE items ADD COLUMN attrs_json TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE tasks ADD COLUMN slot TEXT DEFAULT "habit"');
      await db.execute('ALTER TABLE tasks ADD COLUMN intensity INTEGER DEFAULT 1');
      await db.execute('ALTER TABLE tasks ADD COLUMN item_id INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN duration_sec INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN started_at INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN paused_total_sec INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE tasks ADD COLUMN bpm INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN finisher_text TEXT');
      await db.execute('''CREATE TABLE schedule (
        date TEXT PRIMARY KEY, shift_start TEXT, shift_end TEXT, is_day_off INTEGER DEFAULT 0
      )''');
      await db.execute('''CREATE TABLE points_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT, task_id INTEGER NOT NULL,
        delta INTEGER NOT NULL, reason TEXT NOT NULL, timestamp INTEGER NOT NULL
      )''');
    }
    if (oldVersion < 4) {
      await db.execute('CREATE TABLE diary_notes (date TEXT PRIMARY KEY, text TEXT)');
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE tasks ADD COLUMN paused_at INTEGER');
    }
    if (oldVersion < 6) {
      await db.execute("ALTER TABLE tasks ADD COLUMN kind TEXT DEFAULT 'normal'");
      await db.execute('ALTER TABLE tasks ADD COLUMN hint TEXT');
    }
    if (oldVersion < 7) {
      await db.execute("ALTER TABLE tasks ADD COLUMN category TEXT DEFAULT ''");
    }
    if (oldVersion < 8) {
      await db.execute('ALTER TABLE tasks ADD COLUMN created_at INTEGER');
      await db.execute('UPDATE tasks SET created_at = started_at WHERE created_at IS NULL AND started_at IS NOT NULL');
      await db.execute('CREATE TABLE achievements (key TEXT PRIMARY KEY, unlocked_at INTEGER NOT NULL)');
    }
    if (oldVersion < 9) {
      await db.execute('ALTER TABLE tasks ADD COLUMN last_check_at INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN last_check_photo TEXT');
      await db.execute('ALTER TABLE tasks ADD COLUMN check_interval_sec INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN missed_checks INTEGER DEFAULT 0');
    }
    if (oldVersion < 10) {
      await db.execute('ALTER TABLE tasks ADD COLUMN check_condition TEXT');
      await db.execute('ALTER TABLE tasks ADD COLUMN check_deadline INTEGER');
      await db.execute('ALTER TABLE tasks ADD COLUMN check_rerolls_left INTEGER DEFAULT 3');
    }
    if (oldVersion < 11) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN check_condition TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN check_deadline INTEGER');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN check_rerolls_left INTEGER DEFAULT 3');
      } catch (_) {}
    }
    if (oldVersion < 12) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN combo_key TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN combo_members TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN slot_cost INTEGER DEFAULT 1');
      } catch (_) {}
    }
    if (oldVersion < 13) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN hypno_members TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN hypno_duration_sec INTEGER');
      } catch (_) {}
    }
  }

  Future<List<InventoryItem>> getItems() async {
    final db = await database;
    final maps = await db.query('items');
    return maps.map((m) => InventoryItem.fromMap(m)).toList();
  }

  Future<int> addItem(InventoryItem item) async {
    final db = await database;
    return await db.insert('items', item.toMap());
  }

  Future<int> updateItem(int id, InventoryItem item) async {
    final db = await database;
    final data = item.toMap();
    data.remove('id');
    return await db.update('items', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteItem(int id) async {
    final db = await database;
    return await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TaskItem>> getTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'status DESC, id DESC');
    return maps.map((m) => TaskItem.fromMap(m)).toList();
  }

  Future<int> addTask(TaskItem task) async {
    final db = await database;
    final m = task.toMap();
    if (m['created_at'] == null) {
      m['created_at'] = DateTime.now().millisecondsSinceEpoch;
    }
    return await db.insert('tasks', m);
  }

  Future<int> updateTask(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('tasks', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTaskStatus(int id, String status) async {
    return updateTask(id, {'status': status});
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> extendTask(int id, int addSec, int addReward) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE tasks SET duration_sec = COALESCE(duration_sec, 0) + ?, '
          'reward = reward + ?, penalty = penalty + ? WHERE id = ?',
      [addSec, addReward, addReward, id],
    );
    final rows = await db.query('tasks', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isNotEmpty) {
      final m = rows.first;
      final totalSec = (m['duration_sec'] as int?) ?? 0;
      final category = (m['category'] ?? '').toString();
      final title = (m['title'] ?? '').toString().toLowerCase();
      final slot = (m['slot'] ?? '').toString();
      final isBelt = category == 'chastity' ||
          title.contains('пояс') ||
          slot == 'background';
      String sub;
      if (isBelt) {
        final days = (totalSec / 86400).ceil();
        sub = AppLocale.instance.tf('Носить {n} д', {'n': '$days'});
      } else {
        final days = (totalSec / 86400).ceil();
        final hours = (totalSec / 3600).round();
        sub = days >= 2
            ? AppLocale.instance.tf('Носить {n} д', {'n': '$days'})
            : AppLocale.instance.tf('Носить {n} ч', {'n': '$hours'});
      }
      await db.update('tasks', {'subtitle': sub}, where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<Map<String, int>> failOverdue(int startOfTodayMs, int nowMs) async {
    final db = await database;
    int failed = 0;
    int autoDone = 0;

    final planned = await db.query('tasks',
        where: "status = 'planned' AND created_at IS NOT NULL AND created_at < ?",
        whereArgs: [startOfTodayMs]);
    for (final m in planned) {
      await db.update('tasks', {'status': 'stopped'},
          where: 'id = ?', whereArgs: [m['id']]);
      await db.insert('points_log', {
        'task_id': m['id'],
        'delta': -(m['penalty'] as int),
        'reason': 'auto_fail',
        'timestamp': nowMs,
      });
      failed++;
    }

    final active = await db.query('tasks', where: "status IN ('active','paused')");
    for (final m in active) {
      final dur = m['duration_sec'] as int?;
      final started = m['started_at'] as int?;
      if (dur == null || dur == 0 || started == null) continue;
      int elapsed;
      final pausedAt = m['paused_at'] as int?;
      if (m['status'] == 'paused' && pausedAt != null) {
        elapsed = ((pausedAt - started) / 1000).round() -
            (m['paused_total_sec'] as int? ?? 0);
      } else {
        elapsed = ((nowMs - started) / 1000).round() -
            (m['paused_total_sec'] as int? ?? 0);
      }
      if (elapsed >= dur) {
        await db.update('tasks', {'status': 'done'},
            where: 'id = ?', whereArgs: [m['id']]);
        if ((m['kind'] ?? '') == 'hypno') {
          final ms = (m['hypno_members'] ?? '') as String;
          if (ms.isNotEmpty) {
            final ids = ms
                .split(',')
                .map((e) => int.tryParse(e.trim()))
                .whereType<int>()
                .toList();
            for (final id in ids) {
              await db.update('tasks', {'status': 'done'},
                  where: 'id = ?', whereArgs: [id]);
            }
          }
        }
        await db.insert('points_log', {
          'task_id': m['id'],
          'delta': m['reward'] as int,
          'reason': 'auto_done',
          'timestamp': nowMs,
        });
        autoDone++;
      }
    }
    return {'failed': failed, 'autoDone': autoDone};
  }

  Future<List<ScheduleShift>> getSchedule() async {
    final db = await database;
    final maps = await db.query('schedule', orderBy: 'date ASC');
    return maps.map((m) => ScheduleShift.fromMap(m)).toList();
  }

  Future<int> saveShift(ScheduleShift shift) async {
    final db = await database;
    return await db.insert('schedule', shift.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteShift(String date) async {
    final db = await database;
    return await db.delete('schedule', where: 'date = ?', whereArgs: [date]);
  }

  Future<int> clearMonthShifts(String monthPrefix) async {
    final db = await database;
    return await db.delete('schedule',
        where: 'date LIKE ?', whereArgs: ['$monthPrefix%']);
  }

  Future<int> deleteShiftsBatch(List<String> dates) async {
    if (dates.isEmpty) return 0;
    final db = await database;
    final placeholders = dates.map((_) => '?').join(',');
    return await db.delete('schedule',
        where: 'date IN ($placeholders)', whereArgs: dates);
  }

  Future<int> getPoints() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COALESCE(SUM(delta), 0) as total FROM points_log');
    return (result.first['total'] as int? ?? 0);
  }

  Future<int> addPointsLog(PointsLog log) async {
    final db = await database;
    return await db.insert('points_log', log.toMap());
  }

  Future<List<PointsLog>> getPointsLog() async {
    final db = await database;
    final maps = await db.query('points_log', orderBy: 'timestamp ASC');
    return maps.map((m) => PointsLog.fromMap(m)).toList();
  }

  Future<DiaryNote?> getDiaryNote(String date) async {
    final db = await database;
    final maps = await db.query('diary_notes', where: 'date = ?', whereArgs: [date]);
    if (maps.isNotEmpty) return DiaryNote.fromMap(maps.first);
    return null;
  }

  Future<void> saveDiaryNote(DiaryNote note) async {
    final db = await database;
    await db.insert('diary_notes', note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<DiaryNote>> getDiaryNotes() async {
    final db = await database;
    final maps = await db.query('diary_notes');
    return maps.map((m) => DiaryNote.fromMap(m)).toList();
  }

  Future<int> getPointsForDate(String dateStr, {bool excludeDaily = false}) async {
    final db = await database;
    final start = DateTime.parse(dateStr).millisecondsSinceEpoch;
    final end =
        DateTime.parse(dateStr).add(const Duration(days: 1)).millisecondsSinceEpoch;
    final where = excludeDaily
        ? 'timestamp >= ? AND timestamp < ? AND reason != ?'
        : 'timestamp >= ? AND timestamp < ?';
    final args = excludeDaily ? [start, end, 'daily'] : [start, end];
    final result = await db.rawQuery(
        'SELECT COALESCE(SUM(delta), 0) as total FROM points_log WHERE $where',
        args);
    return (result.first['total'] as int? ?? 0);
  }

  Future<List<Achievement>> getAchievements() async {
    final db = await database;
    final maps = await db.query('achievements');
    return maps.map((m) => Achievement.fromMap(m)).toList();
  }

  Future<bool> unlockAchievement(String key) async {
    final db = await database;
    final existing = await db.query('achievements',
        where: 'key = ?', whereArgs: [key], limit: 1);
    if (existing.isNotEmpty) return false;
    await db.insert('achievements',
        {'key': key, 'unlocked_at': DateTime.now().millisecondsSinceEpoch});
    return true;
  }
}
