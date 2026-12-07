import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';

void main() {
  test('build JSON keeps absent specializations and skill sets optional', () {
    final build = Build.fromJson({
      'name': 'Test build',
      'profession': 'Guardian',
    });

    expect(build.specializations, isNull);
    expect(build.skills, isNull);
    expect(build.aquaticSkills, isNull);

    final json = build.toJson();
    expect(json.containsKey('specializations'), isFalse);
    expect(json.containsKey('skills'), isFalse);
    expect(json.containsKey('aquatic_skills'), isFalse);
  });

  test('skill and trait JSON defaults absent fact lists to empty', () {
    final skill = SkillTrait.fromJson({
      'id': 42,
      'name': 'Test skill',
    });

    expect(skill.facts, isEmpty);
    expect(skill.traitedFacts, isEmpty);
    expect(skill.toDb()['id'], 42);
  });
}
