import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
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
    return await openDatabase(path, version: 7, onCreate: _createDB, onUpgrade: _onUpgrade);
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
        category TEXT DEFAULT ''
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

    await db.insert('items', {'name': 'Пробка S', 'category': 'toy', 'subtype': 'plug', 'zone': 'anal', 'slot': 'worn', 'is_18plus': 1, 'attrs_json': 'size_cm:3.5,wear_max_h:4'});
    await db.insert('items', {'name': 'Вода 2л', 'category': 'practice', 'subtype': 'water', 'zone': 'practice', 'slot': 'habit', 'is_18plus': 0});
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
      await db.execute('''
        CREATE TABLE diary_notes (
          date TEXT PRIMARY KEY, text TEXT
        )
      ''');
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
    return await db.insert('tasks', task.toMap());
  }

  Future<int> updateTask(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('tasks', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateTaskStatus(int id, String status) async {
    return updateTask(id, {'status': status});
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
    return await db.delete('schedule', where: 'date LIKE ?', whereArgs: ['$monthPrefix%']);
  }

  Future<int> getPoints() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COALESCE(SUM(delta), 0) as total FROM points_log');
    return (result.first['total'] as int? ?? 0);
  }

  Future<int> addPointsLog(PointsLog log) async {
    final db = await database;
    return await db.insert('points_log', log.toMap());
  }

  Future<DiaryNote?> getDiaryNote(String date) async {
    final db = await database;
    final maps = await db.query('diary_notes', where: 'date = ?', whereArgs: [date]);
    if (maps.isNotEmpty) return DiaryNote.fromMap(maps.first);
    return null;
  }

  Future<void> saveDiaryNote(DiaryNote note) async {
    final db = await database;
    await db.insert('diary_notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> getPointsForDate(String dateStr, {bool excludeDaily = false}) async {
    final db = await database;
    final start = DateTime.parse(dateStr).millisecondsSinceEpoch;
    final end = DateTime.parse(dateStr).add(const Duration(days: 1)).millisecondsSinceEpoch;
    final where = excludeDaily
        ? 'timestamp >= ? AND timestamp < ? AND reason != ?'
        : 'timestamp >= ? AND timestamp < ?';
    final args = excludeDaily ? [start, end, 'daily'] : [start, end];
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(delta), 0) as total FROM points_log WHERE $where',
      args,
    );
    return (result.first['total'] as int? ?? 0);
  }
}