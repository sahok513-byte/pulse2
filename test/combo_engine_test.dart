import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/combo_engine.dart';
import 'package:pulse/models.dart';

TaskItem _task({
  required int id,
  required String category,
  String status = 'planned',
  String? comboKey,
  int reward = 10,
  int penalty = 10,
  int? durationSec = 60,
  int? bpm,
  String slot = 'outfit',
  String zone = 'wearing',
}) {
  return TaskItem(
    id: id,
    title: category,
    subtitle: '',
    zone: zone,
    slot: slot,
    status: status,
    reward: reward,
    penalty: penalty,
    durationSec: durationSec,
    bpm: bpm,
    category: category,
    comboKey: comboKey,
  );
}

ComboActionResult? _resolve(
  String category, {
  int durationSec = 60,
  int reward = 15,
  int penalty = 15,
  int? bpm,
  List<TaskItem> activeTasks = const [],
}) {
  return ComboEngine.resolve(
    candidateCategory: category,
    candidateDurationSec: durationSec,
    candidateReward: reward,
    candidatePenalty: penalty,
    candidateBpm: bpm,
    activeTasks: activeTasks,
  );
}

void main() {
  group('ComboEngine.formatDuration', () {
    test('handles zero, seconds, and the minute boundary', () {
      expect(ComboEngine.formatDuration(0), '0 с');
      expect(ComboEngine.formatDuration(59), '59 с');
      expect(ComboEngine.formatDuration(60), '1 мин');
      expect(ComboEngine.formatDuration(90), '2 мин');
      expect(ComboEngine.formatDuration(3599), '60 мин');
    });

    test('handles hours and days', () {
      expect(ComboEngine.formatDuration(3600), '1 ч');
      expect(ComboEngine.formatDuration(5400), '2 ч');
      expect(ComboEngine.formatDuration(86399), '24 ч');
      expect(ComboEngine.formatDuration(86400), '1 д');
      expect(ComboEngine.formatDuration(90000), '2 д');
    });
  });

  group('ComboEngine.isValidRule', () {
    test('allows at most one anal and one oral member', () {
      expect(ComboEngine.isValidRule(['skirt', 'blouse']), isTrue);
      expect(ComboEngine.isValidRule(['plug', 'gag']), isTrue);
      expect(ComboEngine.isValidRule(['plug', 'beads']), isFalse);
      expect(ComboEngine.isValidRule(['gag', 'dildo_oral']), isFalse);
    });

    test('rejects combinations with two members in the same zone', () {
      expect(ComboEngine.isValidRule(['dildo_anal', 'tail_plug']), isFalse);
      expect(ComboEngine.isValidRule(['masturbator', 'gag']), isFalse);
    });
  });

  group('ComboEngine.resolve', () {
    test('returns null for an empty inventory of active tasks', () {
      expect(_resolve('skirt'), isNull);
      expect(_resolve('unknown_category'), isNull);
    });

    test('returns null when a required member is missing or not active', () {
      expect(
        _resolve(
          'skirt',
          activeTasks: [
            _task(id: 1, category: 'blouse'),
            _task(id: 2, category: 'kneesocks', status: 'done'),
          ],
        ),
        isNull,
      );
    });

    test('creates a combo and applies the 1.25 bonus for three members', () {
      final result = _resolve(
        'skirt',
        durationSec: 60,
        reward: 15,
        penalty: 15,
        activeTasks: [
          _task(
            id: 1,
            category: 'blouse',
            durationSec: 120,
            reward: 20,
            penalty: 20,
          ),
          _task(
            id: 2,
            category: 'kneesocks',
            durationSec: 60,
            reward: 10,
            penalty: 10,
          ),
        ],
      );

      expect(result, isNotNull);
      expect(result!.key, 'schoolgirl');
      expect(result.title, 'Школьница');
      expect(result.members, ['skirt', 'blouse', 'kneesocks']);
      expect(result.slotCost, 3);
      expect(result.durationSec, 240);
      expect(result.reward, 56);
      expect(result.penalty, 56);
      expect(result.bpm, isNull);
      expect(result.mergeTaskId, 1);
      expect(result.isExtend, isFalse);
      expect(result.idsToDelete, [2]);
      expect(result.message, 'Комбо: Школьница');
    });

    test('applies the 1.5 bonus for four or more members', () {
      final result = _resolve(
        'blouse',
        durationSec: 60,
        reward: 10,
        penalty: 10,
        activeTasks: [
          _task(id: 1, category: 'pants', reward: 10, penalty: 10),
          _task(id: 2, category: 'heels', reward: 10, penalty: 10),
          _task(id: 3, category: 'glasses', reward: 10, penalty: 10),
        ],
      );

      expect(result, isNotNull);
      expect(result!.key, 'office');
      expect(result.slotCost, 4);
      expect(result.reward, 60);
      expect(result.penalty, 60);
      expect(result.idsToDelete, [2, 3]);
    });

    test('extends an existing active combo instead of creating a new one', () {
      final combo = _task(
        id: 7,
        category: 'skirt',
        status: 'active',
        comboKey: 'schoolgirl',
        durationSec: 100,
        reward: 50,
        penalty: 40,
      );

      final result = _resolve(
        'skirt',
        durationSec: 60,
        reward: 15,
        penalty: 15,
        bpm: 30,
        activeTasks: [combo],
      );

      expect(result, isNotNull);
      expect(result!.key, 'schoolgirl');
      expect(result.isExtend, isTrue);
      expect(result.mergeTaskId, 7);
      expect(result.durationSec, 160);
      expect(result.reward, 65);
      expect(result.penalty, 55);
      expect(result.bpm, 30);
      expect(result.idsToDelete, isEmpty);
      expect(result.message, 'Комбо продлено: Школьница');
    });
  });
}
