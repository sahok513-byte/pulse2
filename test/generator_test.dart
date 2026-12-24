import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/generator.dart';
import 'package:pulse/models.dart';

InventoryItem _item(int id, String subtype, [String zone = 'wearing']) {
  return InventoryItem(
    id: id,
    name: subtype,
    category: subtype,
    subtype: subtype,
    zone: zone,
  );
}

List<InventoryItem> _richInventory() {
  var id = 1;
  final items = <InventoryItem>[
    _item(id++, 'skirt'),
    _item(id++, 'blouse'),
    _item(id++, 'heels'),
    _item(id++, 'dress'),
    _item(id++, 'top'),
    _item(id++, 'pants'),
    _item(id++, 'coat'),
    _item(id++, 'jacket'),
    _item(id++, 'sneakers'),
    _item(id++, 'boots'),
    _item(id++, 'bra_bralette'),
    _item(id++, 'panties_thong'),
    _item(id++, 'lingerie_set'),
    _item(id++, 'stockings'),
    _item(id++, 'kneesocks'),
    _item(id++, 'garter_belt'),
    _item(id++, 'nightgown'),
    _item(id++, 'robe'),
    _item(id++, 'glasses'),
    _item(id++, 'bag'),
    _item(id++, 'jewelry'),
    _item(id++, 'hat'),
    _item(id++, 'scarf'),
    _item(id++, 'gloves'),
    _item(id++, 'makeup'),
    _item(id++, 'collar'),
    _item(id++, 'blindfold'),
    _item(id++, 'cuffs'),
    _item(id++, 'nipple_clamps'),
    _item(id++, 'breast_forms'),
    _item(id++, 'plug', 'anal'),
    _item(id++, 'plug', 'anal'),
    _item(id++, 'plug', 'anal'),
    _item(id++, 'vibrator', 'active'),
    _item(id++, 'vibrator', 'active'),
    _item(id++, 'vibrator', 'active'),
    _item(id++, 'dildo', 'anal'),
    _item(id++, 'dildo', 'oral'),
    _item(id++, 'gag', 'oral'),
    _item(id++, 'gag', 'oral'),
    _item(id++, 'paddle', 'active'),
    _item(id++, 'paddle', 'active'),
    _item(id++, 'pump', 'active'),
    _item(id++, 'pump', 'active'),
    _item(id++, 'rope', 'active'),
    _item(id++, 'rope', 'active'),
    _item(id++, 'spreader_bar', 'active'),
    _item(id++, 'spreader_bar', 'active'),
    _item(id++, 'tail_plug', 'anal'),
    _item(id++, 'tail_plug', 'anal'),
    _item(id++, 'vibrating_plug', 'anal'),
    _item(id++, 'vibrating_plug', 'anal'),
    _item(id++, 'inflatable_plug', 'anal'),
    _item(id++, 'inflatable_plug', 'anal'),
    _item(id++, 'jewel_plug', 'anal'),
    _item(id++, 'jewel_plug', 'anal'),
    _item(id++, 'kegel_balls', 'anal'),
    _item(id++, 'kegel_balls', 'anal'),
    _item(id++, 'beads', 'anal'),
    _item(id++, 'beads', 'anal'),
    _item(id++, 'anal_douche', 'practice'),
    _item(id++, 'anal_douche', 'practice'),
    _item(id++, 'prostate_massager', 'anal'),
    _item(id++, 'prostate_massager', 'anal'),
    _item(id++, 'masturbator', 'oral'),
    _item(id++, 'masturbator', 'oral'),
    _item(id++, 'strapon'),
    _item(id++, 'strapon'),
    _item(id++, 'chastity'),
  ];
  return items;
}

TaskItem _withId(TaskItem task, int id) {
  return TaskItem.fromMap({...task.toMap(), 'id': id});
}

int _slotCount(List<TaskItem> tasks) {
  return tasks.where((t) => t.slot != 'background' && t.kind != 'daily').length;
}

List<TaskItem> _fill({
  required String level,
  required int maxConcurrent,
  Map<String, bool> disabled = const {},
  List<InventoryItem>? inventory,
}) {
  final generator = TaskGenerator();
  final active = <TaskItem>[];
  final items = inventory ?? _richInventory();

  for (
    var attempt = 0;
    attempt < 300 && _slotCount(active) < maxConcurrent;
    attempt++
  ) {
    final result = generator.generateTask(
      activeTasks: active,
      inventory: items,
      isWorkMode: false,
      workMode: 'full',
      maxConcurrent: maxConcurrent,
      disabledCategories: disabled,
      level: level,
    );
    if (result == null) break;
    if (result.newTask != null) {
      active.add(_withId(result.newTask!, 1000 + active.length));
    }
  }
  return active;
}

void main() {
  group('TaskGenerator presets and slots', () {
    test('presets give different task counts', () {
      const presets = {'novice': 3, 'standard': 5, 'brave': 7, 'max': 10};
      final counts = <String, int>{};

      for (final entry in presets.entries) {
        final tasks = _fill(
          level: entry.key,
          maxConcurrent: entry.value,
        );
        counts[entry.key] = _slotCount(tasks);
      }

      expect(counts['novice'], 3);
      expect(counts['standard'], 5);
      expect(counts['brave'], 7);
      expect(counts['max'], 10);
      expect(counts.values.toSet().length, presets.length);
    });

    test('returns null when no slots are available', () {
      final generator = TaskGenerator();
      final result = generator.generateTask(
        activeTasks: const [],
        inventory: _richInventory(),
        isWorkMode: false,
        workMode: 'full',
        maxConcurrent: 0,
        disabledCategories: const {},
      );
      expect(result, isNull);
    });
  });

  group('TaskGenerator disabled categories and empty inventory', () {
    test('does not issue a category disabled by its own key', () {
      final generator = TaskGenerator();
      final result = generator.generateTask(
        activeTasks: const [],
        inventory: [_item(1, 'heels')],
        isWorkMode: false,
        workMode: 'full',
        maxConcurrent: 5,
        disabledCategories: const {'heels': true, 'cleaning': true},
      );

      expect(result, isNull);
    });

    test(
      'does not issue dildo tasks when the shared dildo key is disabled',
      () {
        final generator = TaskGenerator();
        final result = generator.generateTask(
          activeTasks: const [],
          inventory: [_item(1, 'dildo', 'anal')],
          isWorkMode: false,
          workMode: 'full',
          maxConcurrent: 5,
          disabledCategories: const {'dildo': true, 'cleaning': true},
        );

        expect(result, isNull);
      },
    );

    test('disabled categories never appear in a generated set', () {
      final tasks = _fill(
        level: 'max',
        maxConcurrent: 30,
        disabled: const {
          'heels': true,
          'dress': true,
          'dildo': true,
          'cleaning': true,
        },
      );

      expect(tasks, isNotEmpty);
      for (final task in tasks) {
        expect(
          task.category,
          isNot(
            anyOf('heels', 'dress', 'dildo_anal', 'dildo_oral', 'clean_home'),
          ),
          reason: task.category,
        );
      }
    });

    test(
      'returns null for empty inventory when item-free categories are off',
      () {
        final generator = TaskGenerator();
        final result = generator.generateTask(
          activeTasks: const [],
          inventory: const [],
          isWorkMode: false,
          workMode: 'full',
          maxConcurrent: 5,
          disabledCategories: const {'cleaning': true},
        );

        expect(result, isNull);
      },
    );
  });

  group('TaskGenerator.generateDailyTasks', () {
    test('returns daily tasks and skips disabled ones', () {
      final generator = TaskGenerator();

      final all = generator.generateDailyTasks(
        level: 'novice',
        disabledCategories: const {},
      );
      expect(all.map((t) => t.category).toList(), [
        'water',
        'posture',
        'voice',
        'skincare',
      ]);
      final noviceVoice = all.firstWhere((t) => t.category == 'voice');
      expect(noviceVoice.subtitle, 'Произнеси вслух');
      expect(noviceVoice.hint, isNotNull);

      final brave = generator.generateDailyTasks(
        level: 'brave',
        disabledCategories: const {},
      );
      final braveVoice = brave.firstWhere((t) => t.category == 'voice');
      expect(braveVoice.subtitle, 'Озвучь диалог по ролям');

      final filtered = generator.generateDailyTasks(
        level: 'standard',
        disabledCategories: const {'water': true, 'voice': true},
      );
      expect(filtered.map((t) => t.category).toList(), ['posture', 'skincare']);
    });
  });
}
