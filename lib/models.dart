import 'dart:convert';
import 'app_locale.dart';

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
  final int? createdAt;
  final int? lastCheckAt;
  final String? lastCheckPhoto;
  final int? checkIntervalSec;
  final int? missedChecks;
  final String? checkCondition;
  final int? checkDeadline;
  final int? checkRerollsLeft;
  final String? comboKey;
  final String? comboMembers;
  final int slotCost;
  final String? hypnoMembers;
  final int? hypnoDurationSec;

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
    this.lastCheckAt,
    this.lastCheckPhoto,
    this.checkIntervalSec,
    this.missedChecks = 0,
    this.checkCondition,
    this.checkDeadline,
    this.checkRerollsLeft = 3,
    this.comboKey,
    this.comboMembers,
    this.slotCost = 1,
    this.hypnoMembers,
    this.hypnoDurationSec,
  });

  static const Set<String> _rhythmic = {
    'dildo_anal',
    'dildo_oral',
    'vibrator',
    'vibrating_plug',
    'prostate_massager',
    'masturbator',
  };

  bool get isDone => status == 'done';
  bool get isFailed => status == 'stopped';
  bool get isActive =>
      status == 'active' ||
      status == 'paused' ||
      status == 'planned' ||
      status == 'in_hypno';
  bool get isTimed =>
      durationSec != null && durationSec! > 0 && startedAt != null;
  bool get isBeltOrBg => category == 'chastity' || slot == 'background';
  bool get needsCheck => isActive && isBeltOrBg;
  bool get isCombo => comboKey != null && comboKey!.isNotEmpty;
  bool get isHypno => kind == 'hypno' || category == 'hypno';

  List<int> get hypnoMemberIds {
    if (hypnoMembers == null || hypnoMembers!.isEmpty) return const [];
    return hypnoMembers!
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toList();
  }

  Map<String, dynamic>? get checkConditionData {
    final raw = checkCondition;
    if (raw == null || raw.isEmpty) return null;
    if (!raw.trimLeft().startsWith('{')) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  bool get isChallengCondition => checkConditionData != null;

  String get checkConditionText {
    final d = checkConditionData;
    if (d == null) {
      return (checkCondition != null && checkCondition!.isNotEmpty)
          ? checkCondition!
          : AppLocale.instance.t('Подтверди, что пояс на тебе');
    }
    final parts = <String>[];
    final placeTitle = d['place_title'];
    if (placeTitle != null && placeTitle.toString().isNotEmpty) {
      parts.add(placeTitle.toString());
    }
    final items = d['items'];
    if (items is List && items.isNotEmpty) {
      final names = items
          .map((e) => (e is Map ? e['name']?.toString() ?? '' : ''))
          .where((e) => e.isNotEmpty)
          .toList();
      if (names.isNotEmpty) parts.add(names.join(', '));
    }
    final insTitle = d['inscription_title'];
    if (insTitle != null && insTitle.toString().isNotEmpty) {
      final on = d['inscription_on_title'];
      final suffix = (on != null && on.toString().isNotEmpty) ? ' $on' : '';
      parts.add(AppLocale.instance
              .tf('Надпись «{title}»', {'title': insTitle}) +
          suffix);
    }
    final actionTitle = d['action_title'];
    if (actionTitle != null && actionTitle.toString().isNotEmpty) {
      parts.add(actionTitle.toString());
    }
    return parts.isEmpty
        ? AppLocale.instance.t('Подтверди, что пояс на тебе')
        : parts.join(' · ');
  }

  bool get beltCheckDue {
    if (!isBeltOrBg || status != 'active') return false;
    if (checkCondition != null && checkCondition!.isNotEmpty) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    final interval = checkIntervalSec;
    if (interval == null || interval <= 0) return false;
    final base = lastCheckAt ?? startedAt;
    if (base == null) return false;
    return now > base + interval * 1000;
  }

  bool get checkOverdue {
    if (!isBeltOrBg || status != 'active') return false;
    if (checkCondition == null || checkCondition!.isEmpty) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (checkDeadline == null) return false;
    return now > checkDeadline!;
  }

  int? get effectiveBpm {
    if (isBeltOrBg) return null;
    if (kind == 'combo' && bpm != null && bpm! > 0) {
      return bpm! > 120 ? 120 : bpm!;
    }
    if (!_rhythmic.contains(category)) return null;
    if (bpm == null || bpm! <= 0) return null;
    final scaled = (bpm! * 1.5).round();
    return scaled > 120 ? 120 : scaled;
  }

  Duration get elapsed {
    if (!isTimed) return Duration.zero;
    final now = DateTime.now().millisecondsSinceEpoch;
    final endCalc = (status == 'paused' && pausedAt != null) ? pausedAt! : now;
    final ms = (endCalc - startedAt!) - ((pausedTotalSec ?? 0) * 1000);
    return Duration(milliseconds: ms < 0 ? 0 : ms);
  }

  Duration get remaining {
    if (!isTimed) return Duration.zero;
    final total = Duration(seconds: durationSec!);
    final left = total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'zone': zone,
        'slot': slot,
        'status': status,
        'reward': reward,
        'penalty': penalty,
        'intensity': intensity,
        'item_id': itemId,
        'duration_sec': durationSec,
        'started_at': startedAt,
        'paused_total_sec': pausedTotalSec,
        'paused_at': pausedAt,
        'bpm': bpm,
        'finisher_text': finisherText,
        'kind': kind,
        'hint': hint,
        'category': category,
        'created_at': createdAt,
        'last_check_at': lastCheckAt,
        'last_check_photo': lastCheckPhoto,
        'check_interval_sec': checkIntervalSec,
        'missed_checks': missedChecks,
        'check_condition': checkCondition,
        'check_deadline': checkDeadline,
        'check_rerolls_left': checkRerollsLeft,
        'combo_key': comboKey,
        'combo_members': comboMembers,
        'slot_cost': slotCost,
        'hypno_members': hypnoMembers,
        'hypno_duration_sec': hypnoDurationSec,
      };

  factory TaskItem.fromMap(Map<String, dynamic> m) => TaskItem(
        id: m['id'],
        title: m['title'],
        subtitle: m['subtitle'],
        zone: m['zone'],
        slot: m['slot'] ?? 'habit',
        status: m['status'],
        reward: m['reward'],
        penalty: m['penalty'],
        intensity: m['intensity'] ?? 1,
        itemId: m['item_id'],
        durationSec: m['duration_sec'],
        startedAt: m['started_at'],
        pausedTotalSec: m['paused_total_sec'] ?? 0,
        pausedAt: m['paused_at'],
        bpm: m['bpm'],
        finisherText: m['finisher_text'],
        kind: m['kind'] ?? 'normal',
        hint: m['hint'],
        category: m['category'] ?? '',
        createdAt: m['created_at'],
        lastCheckAt: m['last_check_at'],
        lastCheckPhoto: m['last_check_photo'],
        checkIntervalSec: m['check_interval_sec'],
        missedChecks: m['missed_checks'] ?? 0,
        checkCondition: m['check_condition'],
        checkDeadline: m['check_deadline'],
        checkRerollsLeft: m['check_rerolls_left'] ?? 3,
        comboKey: m['combo_key'],
        comboMembers: m['combo_members'],
        slotCost: m['slot_cost'] ?? 1,
        hypnoMembers: m['hypno_members'],
        hypnoDurationSec: m['hypno_duration_sec'],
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
    this.id,
    required this.name,
    required this.category,
    this.subtype = 'other',
    required this.zone,
    this.slot = 'worn',
    this.is18Plus = false,
    this.photoPath,
    this.attrs = const {},
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'subtype': subtype,
        'zone': zone,
        'slot': slot,
        'is_18plus': is18Plus ? 1 : 0,
        'photo_path': photoPath,
        'attrs_json': _encodeAttrs(),
      };

  String _encodeAttrs() {
    try {
      return attrs.entries.map((e) => '${e.key}:${e.value}').join(',');
    } catch (_) {
      return '';
    }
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
      id: m['id'],
      name: m['name'],
      category: m['category'],
      subtype: m['subtype'] ?? 'other',
      zone: m['zone'],
      slot: m['slot'] ?? 'worn',
      is18Plus: m['is_18plus'] == 1,
      photoPath: m['photo_path'],
      attrs: a,
    );
  }
}

class ScheduleShift {
  final String date;
  final String? shiftStart;
  final String? shiftEnd;
  final bool isDayOff;

  ScheduleShift({
    required this.date,
    this.shiftStart,
    this.shiftEnd,
    this.isDayOff = false,
  });

  Map<String, dynamic> toMap() => {
        'date': date,
        'shift_start': shiftStart,
        'shift_end': shiftEnd,
        'is_day_off': isDayOff ? 1 : 0,
      };

  factory ScheduleShift.fromMap(Map<String, dynamic> m) => ScheduleShift(
        date: m['date'],
        shiftStart: m['shift_start'],
        shiftEnd: m['shift_end'],
        isDayOff: m['is_day_off'] == 1,
      );
}

class PointsLog {
  final int? id;
  final int taskId;
  final int delta;
  final String reason;
  final int timestamp;

  PointsLog({
    this.id,
    required this.taskId,
    required this.delta,
    required this.reason,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'task_id': taskId,
        'delta': delta,
        'reason': reason,
        'timestamp': timestamp,
      };

  factory PointsLog.fromMap(Map<String, dynamic> m) => PointsLog(
        id: m['id'],
        taskId: m['task_id'],
        delta: m['delta'],
        reason: m['reason'],
        timestamp: m['timestamp'],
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
        key: m['key'],
        unlockedAt: m['unlocked_at'],
      );
}
