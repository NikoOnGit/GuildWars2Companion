import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';

class BuildRepository {
  final BuildService buildService;

  BuildRepository({required this.buildService});

  Future<List<Build>> getBuildStorage() async {
    List networkResults = await Future.wait([
      buildService.getSpecializations(),
      buildService.getBuildStorage(),
    ]);

    List<Specialization> specializations = networkResults[0];
    List<Build> builds = networkResults[1];

    await fillBuildInformation(builds, fetchedSpecializations: specializations);

    return builds;
  }

  Future<void> fillBuildInformation(
    List<Build> builds, {
    List<Specialization>? fetchedSpecializations,
  }) async {
    final specializations =
        fetchedSpecializations ?? await buildService.getSpecializations();

    List<int> traitIds = [];
    List<int> skillIds = [];
    final buildSpecializations = <BuildSpecialization>[];

    builds.forEach((build) {
      (build.specializations ?? []).forEach((specialization) {
        specialization.specializationDetails = _requireSpecialization(
          specializations,
          specialization.id,
        );
        buildSpecializations.add(specialization);

        traitIds.addAll(specialization.specializationDetails.minorTraits);
        traitIds.addAll(specialization.specializationDetails.majorTraits);
      });

      <BuildSkillset?>[
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>().forEach((skills) {
        skillIds.add(skills.heal);

        skillIds.add(skills.elite);

        skillIds.addAll(skills.utilities);
      });
    });

    traitIds = traitIds.toSet().toList();
    skillIds = skillIds.toSet().toList();

    List skillTraitNetworkResults = await Future.wait([
      buildService.getTraits(traitIds),
      buildService.getSkills(skillIds),
    ]);

    List<SkillTrait> traits = skillTraitNetworkResults[0];
    List<SkillTrait> skills = skillTraitNetworkResults[1];

    buildSpecializations.forEach((buildSpecialization) {
      final specialization = buildSpecialization.specializationDetails;
      specialization.minorTraitDetails = specialization.minorTraits
          .map((id) => _requireSkillTrait(traits, id))
          .toList();

      specialization.majorTraitDetails = specialization.majorTraits
          .map((id) => _requireSkillTrait(traits, id))
          .toList();
    });

    builds.forEach((build) {
      <BuildSkillset?>[
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>().forEach((selectedSkills) {
        selectedSkills.healDetails = _requireSkillTrait(
          skills,
          selectedSkills.heal,
        );
        selectedSkills.eliteDetails = _requireSkillTrait(
          skills,
          selectedSkills.elite,
        );

        selectedSkills.utilityDetails = selectedSkills.utilities
            .map((id) => _requireSkillTrait(skills, id))
            .toList();
      });
    });
  }

  SkillTrait _requireSkillTrait(List<SkillTrait> skills, int id) {
    for (final skill in skills) {
      if (skill.id == id) {
        return skill;
      }
    }

    throw StateError('GW2 API did not return skill or trait $id.');
  }

  Specialization _requireSpecialization(
    List<Specialization> specializations,
    int id,
  ) {
    for (final specialization in specializations) {
      if (specialization.id == id) {
        return specialization;
      }
    }

    throw StateError('GW2 API did not return specialization $id.');
  }

  Future<int> getCachedSkillsCount() => buildService.getCachedSkillsCount();

  Future<int> getCachedTraitsCount() => buildService.getCachedTraitsCount();

  Future<void> clearCache() => buildService.clearCache();
}
