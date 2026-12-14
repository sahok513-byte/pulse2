class TaskItem {
  final int? id;
  final String title;
  final String subtitle;
  final String zone;
  final String slot;
  final String status;
  final int reward;
  final int penalty;
  final int intensity;
  final int? itemId;
  final int? durationSec;
  final int? startedAt;
  final int? pausedTotalSec;
  final int? pausedAt;
  final int? bpm;
  final String? finisherText;
  final String kind;
  final String? hint;
  final String category;
  final int? createdAt; // мс — для автопровала в конце дня

  TaskItem({
    this.id,
    required this.title,
    required this.subtitle,
    required this.zone,
    this.slot = 'habit',
    required this.status,
    required this.reward,
    required this.penalty,
    this.intensity = 1,
    this.itemId,
    this.durationSec,
    this.startedAt,
    this.pausedTotalSec = 0,
    this.pausedAt,
    this.bpm,
    this.finisherText,
    this.kind = 'normal',
    this.hint,
    this.category = '',
    this.createdAt,
  });

  // Удобные проверки статуса
  bool get isDone => status == 'done';
  bool get isActive => status == 'active' || status == 'paused' || status == 'planned';
  bool get isTimed => durationSec != null && durationSec! > 0 && startedAt != null;

  // Расчет прошедшего времени
  Duration get elapsed {
    if (!isTimed) return Duration.zero;
    final now = DateTime.now().millisecondsSinceEpoch;
    final endCalc = (status == 'paused' && pausedAt != null) ? pausedAt! : now;
    final ms = (endCalc - startedAt!) - ((pausedTotalSec ?? 0) * 1000);
    return Duration(milliseconds: ms < 0 ? 0 : ms);
  }

  // Расчет оставшегося времени
  Duration get remaining {
    if (!isTimed) return Duration.zero;
    final total = Duration(seconds: durationSec!);
    final left = total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  // Прогресс от 0.0 до 1.0
  double get progress {
    if (!isTimed) return 0.0;
    return (elapsed.inSeconds / durationSec!).clamp(0.0, 1.0);
  }

  TaskItem copyWith({
    int? id,
    String? title,
    String? subtitle,
    String? zone,
    String? slot,
    String? status,
    int? reward,
    int? penalty,
    int? intensity,
    int? itemId,
    int? durationSec,
    int? startedAt,
    int? pausedTotalSec,
    int? pausedAt,
    int? bpm,
    String? finisherText,
    String? kind,
    String? hint,
    String? category,
    int? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      zone: zone ?? this.zone,
      slot: slot ?? this.slot,
      status: status ?? this.status,
      reward: reward ?? this.reward,
      penalty: penalty ?? this.penalty,
      intensity: intensity ?? this.intensity,
      itemId: itemId ?? this.itemId,
      durationSec: durationSec ?? this.durationSec,
      startedAt: startedAt ?? this.startedAt,
      pausedTotalSec: pausedTotalSec ?? this.pausedTotalSec,
      pausedAt: pausedAt ?? this.pausedAt,
      bpm: bpm ?? this.bpm,
      finisherText: finisherText ?? this.finisherText,
      kind: kind ?? this.kind,
      hint: hint ?? this.hint,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'title': title, 'subtitle': subtitle, 'zone': zone,
    'slot': slot, 'status': status, 'reward': reward, 'penalty': penalty,
    'intensity': intensity, 'item_id': itemId, 'duration_sec': durationSec,
    'started_at': startedAt, 'paused_total_sec': pausedTotalSec,
    'paused_at': pausedAt,
    'bpm': bpm, 'finisher_text': finisherText,
    'kind': kind, 'hint': hint, 'category': category, 'created_at': createdAt,
  };

  factory TaskItem.fromMap(Map<String, dynamic> m) => TaskItem(
    id: m['id'], title: m['title'], subtitle: m['subtitle'],
    zone: m['zone'], slot: m['slot'] ?? 'habit', status: m['status'],
    reward: m['reward'], penalty: m['penalty'],
    intensity: m['intensity'] ?? 1, itemId: m['item_id'],
    durationSec: m['duration_sec'], startedAt: m['started_at'],
    pausedTotalSec: m['paused_total_sec'] ?? 0,
    pausedAt: m['paused_at'],
    bpm: m['bpm'], finisherText: m['finisher_text'],
    kind: m['kind'] ?? 'normal', hint: m['hint'],
    category: m['category'] ?? '',
    createdAt: m['created_at'],
  );
}

class InventoryItem {
  final int? id;
  final String name;
  final String category;
  final String subtype;
  final String zone;
  final String slot;
  final bool is18Plus;
  final String? photoPath;
  final Map<String, dynamic> attrs;

  InventoryItem({
    this.id, required this.name, required this.category,
    this.subtype = 'other', required this.zone, this.slot = 'worn',
    this.is18Plus = false, this.photoPath, this.attrs = const {},
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'category': category, 'subtype': subtype,
    'zone': zone, 'slot': slot, 'is_18plus': is18Plus ? 1 : 0,
    'photo_path': photoPath, 'attrs_json': _encodeAttrs(),
  };

  String _encodeAttrs() {
    try {
      return attrs.entries.map((e) => '${e.key}:${e.value}').join(',');
    } catch (_) { return ''; }
  }

  factory InventoryItem.fromMap(Map<String, dynamic> m) {
    Map<String, dynamic> a = {};
    final raw = m['attrs_json'] as String? ?? '';
    if (raw.isNotEmpty) {
      for (final p in raw.split(',')) {
        final kv = p.split(':');
        if (kv.length == 2) a[kv[0]] = kv[1];
      }
    }
    return InventoryItem(
      id: m['id'], name: m['name'], category: m['category'],
      subtype: m['subtype'] ?? 'other', zone: m['zone'],
      slot: m['slot'] ?? 'worn', is18Plus: m['is_18plus'] == 1,
      photoPath: m['photo_path'], attrs: a,
    );
  }
}

class ScheduleShift {
  final String date;
  final String? shiftStart;
  final String? shiftEnd;
  final bool isDayOff;

  ScheduleShift({
    required this.date, this.shiftStart, this.shiftEnd, this.isDayOff = false,
  });

  Map<String, dynamic> toMap() => {
    'date': date, 'shift_start': shiftStart, 'shift_end': shiftEnd,
    'is_day_off': isDayOff ? 1 : 0,
  };

  factory ScheduleShift.fromMap(Map<String, dynamic> m) => ScheduleShift(
    date: m['date'], shiftStart: m['shift_start'],
    shiftEnd: m['shift_end'], isDayOff: m['is_day_off'] == 1,
  );
}

class PointsLog {
  final int? id;
  final int taskId;
  final int delta;
  final String reason;
  final int timestamp;

  PointsLog({this.id, required this.taskId, required this.delta,
    required this.reason, required this.timestamp});

  Map<String, dynamic> toMap() => {
    'id': id, 'task_id': taskId, 'delta': delta,
    'reason': reason, 'timestamp': timestamp,
  };

  factory PointsLog.fromMap(Map<String, dynamic> m) => PointsLog(
    id: m['id'], taskId: m['task_id'], delta: m['delta'],
    reason: m['reason'], timestamp: m['timestamp'],
  );
}

class DiaryNote {
  final String date;
  final String text;

  DiaryNote({required this.date, required this.text});

  Map<String, dynamic> toMap() => {'date': date, 'text': text};

  factory DiaryNote.fromMap(Map<String, dynamic> m) => DiaryNote(
    date: m['date'],
    text: m['text'] ?? '',
  );
}

class Achievement {
  final String key;
  final int unlockedAt;

  Achievement({required this.key, required this.unlockedAt});

  Map<String, dynamic> toMap() => {'key': key, 'unlocked_at': unlockedAt};

  factory Achievement.fromMap(Map<String, dynamic> m) => Achievement(
    key: m['key'], unlockedAt: m['unlocked_at'],
  );
}