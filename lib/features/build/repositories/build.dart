import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';

class BuildRepository {
  final BuildService buildService;

  BuildRepository({required this.buildService});

  Future<List<Build>> getBuildStorage() async {
    final builds = await buildService.getBuildStorage();
    await fillBuildInformation(builds);

    return builds;
  }

  Future<void> fillBuildInformation(
    List<Build> builds, {
    List<Specialization>? fetchedSpecializations,
  }) async {
    if (builds.isEmpty) return;
    final hasSpecializations = builds.any(
      (build) => (build.specializations ?? []).any((entry) => entry.id != null),
    );
    final specializations = hasSpecializations
        ? fetchedSpecializations ?? await buildService.getSpecializations()
        : <Specialization>[];

    List<int> traitIds = [];
    List<int> skillIds = [];
    final buildSpecializations = <(BuildSpecialization, Specialization)>[];

    builds.forEach((build) {
      (build.specializations ?? []).forEach((specialization) {
        final id = specialization.id;
        if (id == null) {
          specialization.specializationDetails = null;
          return;
        }
        final details = _requireSpecialization(specializations, id);
        specialization.specializationDetails = null;
        for (final trait in specialization.traits.whereType<int>()) {
          if (!details.majorTraits.contains(trait)) {
            throw StateError(
              'Selected trait $trait does not belong to specialization $id.',
            );
          }
        }
        buildSpecializations.add((specialization, details));

        traitIds.addAll(details.minorTraits);
        traitIds.addAll(details.majorTraits);
      });

      <BuildSkillset?>[
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>().forEach((skills) {
        if (skills.heal != null) skillIds.add(skills.heal!);
        if (skills.elite != null) skillIds.add(skills.elite!);
        skillIds.addAll(skills.utilities.whereType<int>());
      });
    });

    traitIds = traitIds.toSet().toList();
    skillIds = skillIds.toSet().toList();

    List skillTraitNetworkResults = await Future.wait([
      traitIds.isEmpty
          ? Future.value(<SkillTrait>[])
          : buildService.getTraits(traitIds),
      skillIds.isEmpty
          ? Future.value(<SkillTrait>[])
          : buildService.getSkills(skillIds),
    ]);

    List<SkillTrait> traits = skillTraitNetworkResults[0];
    List<SkillTrait> skills = skillTraitNetworkResults[1];

    for (final (buildSpecialization, specialization) in buildSpecializations) {
      specialization.minorTraitDetails = specialization.minorTraits
          .map((id) => _requireSkillTrait(traits, id))
          .toList();

      specialization.majorTraitDetails = specialization.majorTraits
          .map((id) => _requireSkillTrait(traits, id))
          .toList();
      buildSpecialization.specializationDetails = specialization;
    }

    builds.forEach((build) {
      <BuildSkillset?>[
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>().forEach((selectedSkills) {
        final heal = selectedSkills.heal;
        final elite = selectedSkills.elite;
        selectedSkills.healDetails = heal == null
            ? null
            : _requireSkillTrait(skills, heal);
        selectedSkills.eliteDetails = elite == null
            ? null
            : _requireSkillTrait(skills, elite);

        selectedSkills.utilityDetails = selectedSkills.utilities
            .map((id) => id == null ? null : _requireSkillTrait(skills, id))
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
