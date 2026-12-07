import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_progress.dart';

void main() {
  test('mastery data starts without account progress and round trips', () {
    final mastery = Mastery.fromJson({
      'id': 1,
      'name': 'Exalted Lore',
      'requirement': 'Unlock the track',
      'order': 2,
      'background': 'https://example.invalid/background.png',
      'region': 'Maguuma',
      'levels': [
        {
          'name': 'Exalted Markings',
          'description': 'Description',
          'instruction': 'Instruction',
          'icon': 'https://example.invalid/icon.png',
          'point_cost': 1,
          'exp_cost': 508000,
        },
      ],
    });

    expect(mastery.level, isNull);
    expect(mastery.levels.single.done, isFalse);
    final copy = Mastery.fromJson(mastery.toJson());
    expect(copy.levels.single.pointCost, 1);
    expect(copy.levels.single.expCost, 508000);
    expect(MasteryProgress.fromJson({'id': 1, 'level': 0}).level, 0);
  });
}
