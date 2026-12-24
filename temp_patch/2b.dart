
const Set<String> _activeToyKeys = {
  'dildo_anal',
  'dildo_oral',
  'prostate_massager',
  'masturbator',
  'strapon',
  'vibrator',
  'restraint',
  'spreader_bar',
  'paddle',
  'pump',
};

const Set<String> _lightToyKeys = {
  'plug',
  'tail_plug',
  'jewel_plug',
  'beads',
  'kegel_balls',
  'anal_douche',
};

Set<String> _groupKeys(String key) {
  return taskCategoryGroups.firstWhere((g) => g.key == key).keys.toSet();
}

Map<String, Set<String>> _buildPresetEnabled() {
  final all = taskAllCategories.toSet();
  final novice = <String>{
    ..._groupKeys('health'),
    ..._groupKeys('home'),
    ..._groupKeys('sleep'),
    ..._groupKeys('clothes'),
    ..._groupKeys('shoes'),
  };
  final standard = <String>{
    ...novice,
    ..._groupKeys('lingerie'),
    ..._groupKeys('costumes'),
    ..._groupKeys('devices'),
    ..._lightToyKeys,
  };
  final brave = <String>{...all}..removeAll(_activeToyKeys);
  return {
    'novice': novice,
    'standard': standard,
    'brave': brave,
    'max': all,
  };
}

final Map<String, Set<String>> taskPresetEnabled = _buildPresetEnabled();

Set<String> disabledForPreset(String preset) {
  final enabled = taskPresetEnabled[preset] ?? taskPresetEnabled['max']!;
  return taskAllCategories.where((k) => !enabled.contains(k)).toSet();
}

String effectivePreset(String saved, Set<String> disabled) {
  if (!taskPresetSlots.containsKey(saved)) return 'custom';
  final expected = disabledForPreset(saved);
  if (expected.length == disabled.length && expected.containsAll(disabled)) {
    return saved;
  }
  return 'custom';
}

Set<String> normalizeDisabledTaskTypes(Iterable<String> raw) {
  final result = raw.toSet();
  if (result.remove('cleaning')) result.add('clean_home');
  if (result.remove('care')) result.add('skincare');
  if (result.remove('dildo')) {
    result.add('dildo_anal');
    result.add('dildo_oral');
  }
  return result;
}
