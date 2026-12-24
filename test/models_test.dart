import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/models.dart';

void main() {
  const checkConditionJson =
      '{"place":"home","place_title":"Дома",'
      '"items":[{"id":1,"name":"Платье","subtype":"dress","zone":"wearing"}],'
      '"inscription_title":"PULSE","inscription_on_title":"на бумаге",'
      '"action_title":"Фото"}';

  group('TaskItem map roundtrip', () {
    test(
      'keeps all fields, nullable values, and the JSON condition string',
      () {
        final task = TaskItem(
          id: 7,
          title: 'Задание',
          subtitle: 'Подзаголовок',
          zone: 'wearing',
          slot: 'outfit',
          status: 'active',
          reward: 30,
          penalty: 15,
          intensity: 2,
          itemId: 3,
          durationSec: 600,
          startedAt: 1000,
          pausedTotalSec: 45,
          pausedAt: 2000,
          bpm: 80,
          finisherText: 'Финиш',
          kind: 'combo',
          hint: 'Подсказка',
          category: 'skirt',
          createdAt: 3000,
          lastCheckAt: 4000,
          lastCheckPhoto: '/photo.jpg',
          checkIntervalSec: 900,
          missedChecks: 2,
          checkCondition: checkConditionJson,
          checkDeadline: 5000,
          checkRerollsLeft: 1,
          comboKey: 'schoolgirl',
          comboMembers: 'skirt,blouse',
          slotCost: 3,
          hypnoMembers: '1, 2',
          hypnoDurationSec: 3600,
        );

        final copy = TaskItem.fromMap(task.toMap());

        expect(copy.toMap(), equals(task.toMap()));
        expect(copy.id, 7);
        expect(copy.itemId, 3);
        expect(copy.checkCondition, checkConditionJson);
        expect(copy.checkConditionData, isNotNull);
        expect(copy.checkConditionData!['place_title'], 'Дома');
        expect(copy.isChallengCondition, isTrue);
        expect(
          copy.checkConditionText,
          'Дома · Платье · Надпись «PULSE» на бумаге · Фото',
        );
        expect(copy.hypnoMemberIds, [1, 2]);
        expect(copy.isTimed, isTrue);
        expect(copy.isCombo, isTrue);
      },
    );

    test('preserves null optional fields in toMap and fromMap', () {
      final task = TaskItem(
        title: 'Минимум',
        subtitle: '',
        zone: 'practice',
        status: 'planned',
        reward: 1,
        penalty: 1,
      );

      final map = task.toMap();
      for (final key in [
        'id',
        'item_id',
        'duration_sec',
        'started_at',
        'paused_at',
        'bpm',
        'finisher_text',
        'hint',
        'created_at',
        'last_check_at',
        'last_check_photo',
        'check_interval_sec',
        'check_condition',
        'check_deadline',
        'combo_key',
        'combo_members',
        'hypno_members',
        'hypno_duration_sec',
      ]) {
        expect(map[key], isNull, reason: key);
      }

      final copy = TaskItem.fromMap(map);
      expect(copy.toMap(), equals(map));
      expect(copy.checkConditionData, isNull);
      expect(copy.isChallengCondition, isFalse);
      expect(copy.checkConditionText, 'Подтверди, что пояс на тебе');
      expect(copy.hypnoMemberIds, isEmpty);
    });

    test('applies defaults for omitted map values', () {
      final task = TaskItem.fromMap({
        'title': 'Без необязательных полей',
        'subtitle': '',
        'zone': 'practice',
        'status': 'planned',
        'reward': 10,
        'penalty': 10,
      });

      expect(task.slot, 'habit');
      expect(task.intensity, 1);
      expect(task.pausedTotalSec, 0);
      expect(task.kind, 'normal');
      expect(task.category, '');
      expect(task.missedChecks, 0);
      expect(task.checkRerollsLeft, 3);
      expect(task.slotCost, 1);
      expect(task.isDone, isFalse);
      expect(task.isActive, isTrue);
    });
  });

  group('InventoryItem map roundtrip', () {
    test('keeps attrs, flags, and nullable photo path', () {
      final item = InventoryItem(
        id: 11,
        name: 'Пробка',
        category: 'toys',
        subtype: 'plug',
        zone: 'anal',
        slot: 'worn',
        is18Plus: true,
        photoPath: '/secret/photo.jpg',
        attrs: const {'diameter_cm': '3.5', 'color': 'black'},
      );

      final map = item.toMap();
      final copy = InventoryItem.fromMap(map);

      expect(map['is_18plus'], 1);
      expect(map['attrs_json'], 'diameter_cm:3.5,color:black');
      expect(copy.toMap(), equals(map));
      expect(copy.is18Plus, isTrue);
      expect(copy.photoPath, '/secret/photo.jpg');
      expect(copy.attrs, {'diameter_cm': '3.5', 'color': 'black'});
    });

    test('preserves null photo path and false 18+ flag', () {
      final item = InventoryItem(
        name: 'Юбка',
        category: 'clothes',
        zone: 'wearing',
      );

      final map = item.toMap();
      expect(map['id'], isNull);
      expect(map['photo_path'], isNull);
      expect(map['is_18plus'], 0);
      expect(map['attrs_json'], '');

      final copy = InventoryItem.fromMap(map);
      expect(copy.toMap(), equals(map));
      expect(copy.id, isNull);
      expect(copy.photoPath, isNull);
      expect(copy.is18Plus, isFalse);
      expect(copy.attrs, isEmpty);
    });

    test('applies defaults for missing subtype, slot, and attrs', () {
      final copy = InventoryItem.fromMap({
        'name': 'Вещь',
        'category': 'clothes',
        'zone': 'wearing',
      });

      expect(copy.subtype, 'other');
      expect(copy.slot, 'worn');
      expect(copy.is18Plus, isFalse);
      expect(copy.attrs, isEmpty);
    });
  });

  group('ScheduleShift map roundtrip', () {
    test('keeps working shift times', () {
      final shift = ScheduleShift(
        date: '2026-12-24',
        shiftStart: '09:00',
        shiftEnd: '18:00',
      );

      final copy = ScheduleShift.fromMap(shift.toMap());
      expect(copy.toMap(), equals(shift.toMap()));
      expect(copy.date, '2026-12-24');
      expect(copy.shiftStart, '09:00');
      expect(copy.shiftEnd, '18:00');
      expect(copy.isDayOff, isFalse);
    });

    test('keeps a day off with null times', () {
      final shift = ScheduleShift(date: '2026-12-25', isDayOff: true);

      final map = shift.toMap();
      expect(map['shift_start'], isNull);
      expect(map['shift_end'], isNull);
      expect(map['is_day_off'], 1);

      final copy = ScheduleShift.fromMap(map);
      expect(copy.toMap(), equals(map));
      expect(copy.isDayOff, isTrue);
      expect(copy.shiftStart, isNull);
      expect(copy.shiftEnd, isNull);
    });
  });

  group('PointsLog map roundtrip', () {
    test('keeps all fields including id, reason, and negative delta', () {
      final log = PointsLog(
        id: 5,
        taskId: 42,
        delta: -15,
        reason: 'Ошибка',
        timestamp: 1700000000000,
      );

      final copy = PointsLog.fromMap(log.toMap());
      expect(copy.toMap(), equals(log.toMap()));
      expect(copy.id, 5);
      expect(copy.taskId, 42);
      expect(copy.delta, -15);
      expect(copy.reason, 'Ошибка');
      expect(copy.timestamp, 1700000000000);
    });

    test('preserves a null id', () {
      final log = PointsLog(
        taskId: 1,
        delta: 20,
        reason: 'Выполнено',
        timestamp: 123,
      );

      final map = log.toMap();
      expect(map['id'], isNull);
      final copy = PointsLog.fromMap(map);
      expect(copy.toMap(), equals(map));
      expect(copy.id, isNull);
    });
  });
}
