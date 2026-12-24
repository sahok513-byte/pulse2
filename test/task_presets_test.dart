import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/task_presets.dart';

void main() {
  group('task categories and groups', () {
    test('every category is in exactly one group', () {
      final seen = <String>[];
      for (final group in taskCategoryGroups) {
        for (final key in group.keys) {
          expect(seen.contains(key), isFalse, reason: key);
          seen.add(key);
        }
      }
      expect(seen.toSet(), taskCategoryTitles.keys.toSet());
      expect(seen.length, taskCategoryTitles.length);
    });

    test('normalizes legacy disabled keys', () {
      final normalized = normalizeDisabledTaskTypes([
        'cleaning',
        'care',
        'dildo',
        'heels',
      ]);
      expect(
        normalized,
        {'clean_home', 'skincare', 'dildo_anal', 'dildo_oral', 'heels'},
      );
    });
  });

  group('task presets', () {
    test('presets grow from novice to max', () {
      final slots = taskPresetSlots.keys.toList();
      expect(slots, ['novice', 'standard', 'brave', 'max']);
      final counts = slots.map((p) => taskPresetEnabled[p]!.length).toList();
      for (var i = 1; i < counts.length; i++) {
        expect(counts[i], greaterThan(counts[i - 1]));
      }
      expect(taskPresetEnabled['max'], taskAllCategories.toSet());
      expect(disabledForPreset('max'), isEmpty);
    });

    test('every preset only contains known categories', () {
      for (final entry in taskPresetEnabled.entries) {
        for (final key in entry.value) {
          expect(taskCategoryTitles.containsKey(key), isTrue, reason: key);
        }
      }
    });

    test('novice has no 18+ toys or belt', () {
      final novice = taskPresetEnabled['novice']!;
      expect(novice.contains('vibrator'), isFalse);
      expect(novice.contains('chastity'), isFalse);
      expect(novice.contains('plug'), isFalse);
      expect(novice.contains('skirt'), isTrue);
      expect(novice.contains('water'), isTrue);
    });

    test('standard adds lingerie, costumes, belt and light toys', () {
      final standard = taskPresetEnabled['standard']!;
      expect(standard.contains('lingerie_set'), isTrue);
      expect(standard.contains('costume_maid'), isTrue);
      expect(standard.contains('chastity'), isTrue);
      expect(standard.contains('plug'), isTrue);
      expect(standard.contains('vibrator'), isFalse);
      expect(standard.contains('paddle'), isFalse);
    });

    test('brave excludes active toys only', () {
      final brave = taskPresetEnabled['brave']!;
      expect(brave.contains('vibrator'), isFalse);
      expect(brave.contains('paddle'), isFalse);
      expect(brave.contains('dildo_anal'), isFalse);
      expect(brave.contains('walk_plug'), isTrue);
      expect(brave.contains('hypno'), isTrue);
      expect(brave.contains('gag'), isTrue);
    });

    test('disabledForPreset is the exact inverse of the preset', () {
      for (final preset in taskPresetSlots.keys) {
        final disabled = disabledForPreset(preset);
        final enabled = taskPresetEnabled[preset]!;
        expect(disabled.intersection(enabled), isEmpty);
        expect(disabled.length + enabled.length, taskAllCategories.length);
      }
    });

    test('effectivePreset detects matching and custom sets', () {
      expect(effectivePreset('max', {}), 'max');
      expect(effectivePreset('novice', disabledForPreset('novice')), 'novice');
      expect(effectivePreset('novice', {'skirt'}), 'custom');
      expect(effectivePreset('custom', {'skirt'}), 'custom');
      expect(effectivePreset('unknown', {}), 'custom');
    });
  });
}
