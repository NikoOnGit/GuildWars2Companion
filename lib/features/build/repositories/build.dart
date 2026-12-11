import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';

class _IncompleteBuildMetadata extends StateError {
  _IncompleteBuildMetadata(super.message);
}

class BuildRepository {
  final BuildService buildService;

  BuildRepository({required this.buildService});

  Future<List<Build>> getBuildStorage() async {
    final builds = await buildService.getBuildStorage();
    try {
      await fillBuildInformation(builds);
      for (final build in builds) {
        build.metadataIncomplete = false;
      }
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown)
        rethrow;
      _markStorageMetadataIncomplete(builds, error);
    } on TypeError catch (error) {
      _markStorageMetadataIncomplete(builds, error);
    } on FormatException catch (error) {
      _markStorageMetadataIncomplete(builds, error);
    } on _IncompleteBuildMetadata catch (error) {
      _markStorageMetadataIncomplete(builds, error);
    }

    return builds;
  }

  void _markStorageMetadataIncomplete(List<Build> builds, Object error) {
    debugPrint('Build storage metadata unavailable: ${error.runtimeType}');
    buildService.invalidateSpecializations();
    for (final build in builds) {
      build.metadataIncomplete = true;
    }
  }

  Future<void> fillAvailableBuildInformation(List<Build> builds) async {
    if (builds.isEmpty) return;
    for (final build in builds) {
      build.metadataIncomplete = false;
      for (final spec in build.specializations ?? <BuildSpecialization>[]) {
        spec.specializationDetails = null;
      }
      for (final skills in [
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>()) {
        skills.healDetails = null;
        skills.eliteDetails = null;
        skills.utilityDetails = List.filled(skills.utilities.length, null);
      }
    }

    final specializationIds = builds
        .expand((build) => build.specializations ?? <BuildSpecialization>[])
        .map((spec) => spec.id)
        .whereType<int>()
        .toSet();
    List<Specialization> specializations = [];
    if (specializationIds.isNotEmpty) {
      try {
        specializations = await buildService.getSpecializations();
      } on DioException catch (error) {
        if (error.type == DioExceptionType.cancel ||
            error.type == DioExceptionType.unknown)
          rethrow;
        debugPrint('Character specializations unavailable: ${error.type.name}');
      } on TypeError catch (error) {
        debugPrint('Invalid character specializations: $error');
      } on FormatException catch (error) {
        debugPrint('Invalid character specializations: ${error.message}');
      }
    }
    final specsById = {for (final spec in specializations) spec.id: spec};
    final traitIds = <int>{};
    final skillIds = <int>{};
    for (final build in builds) {
      for (final entry in build.specializations ?? <BuildSpecialization>[]) {
        final spec = specsById[entry.id];
        if (entry.id == null) continue;
        if (spec == null ||
            spec.minorTraits.length != 3 ||
            spec.majorTraits.length != 9 ||
            entry.traits.whereType<int>().any(
              (id) => !spec.majorTraits.contains(id),
            )) {
          build.metadataIncomplete = true;
          buildService.invalidateSpecializations();
          debugPrint(
            'Character specialization ${entry.id} is unavailable or incomplete',
          );
          continue;
        }
        traitIds.addAll(spec.minorTraits);
        traitIds.addAll(spec.majorTraits);
      }
      for (final skills in [
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>()) {
        if (skills.heal != null) skillIds.add(skills.heal!);
        if (skills.elite != null) skillIds.add(skills.elite!);
        skillIds.addAll(skills.utilities.whereType<int>());
      }
    }
    void onFailure(Object error, StackTrace stackTrace) {
      debugPrint('Character build metadata unavailable: ${error.runtimeType}');
    }

    final results = await Future.wait([
      buildService.getAvailableTraits(traitIds.toList(), onFailure: onFailure),
      buildService.getAvailableSkills(skillIds.toList(), onFailure: onFailure),
    ]);
    final traits = {for (final entry in results[0]) entry.id: entry};
    final skills = {for (final entry in results[1]) entry.id: entry};
    for (final build in builds) {
      for (final entry in build.specializations ?? <BuildSpecialization>[]) {
        if (entry.id == null) continue;
        final spec = specsById[entry.id];
        if (spec == null ||
            spec.minorTraits.length != 3 ||
            spec.majorTraits.length != 9 ||
            entry.traits.whereType<int>().any(
              (id) => !spec.majorTraits.contains(id),
            )) {
          build.metadataIncomplete = true;
          continue;
        }
        if ([
          ...spec.minorTraits,
          ...spec.majorTraits,
        ].any((id) => !traits.containsKey(id))) {
          build.metadataIncomplete = true;
        }
        spec.minorTraitDetails = spec.minorTraits
            .map((id) => traits[id])
            .toList();
        spec.majorTraitDetails = spec.majorTraits
            .map((id) => traits[id])
            .toList();
        entry.specializationDetails = spec;
      }
      for (final selected in [
        build.skills,
        build.aquaticSkills,
      ].whereType<BuildSkillset>()) {
        selected.healDetails = skills[selected.heal];
        selected.eliteDetails = skills[selected.elite];
        selected.utilityDetails = selected.utilities
            .map((id) => skills[id])
            .toList();
        if ((selected.heal != null && selected.healDetails == null) ||
            (selected.elite != null && selected.eliteDetails == null) ||
            selected.utilities.whereType<int>().any(
              (id) => !skills.containsKey(id),
            )) {
          build.metadataIncomplete = true;
        }
      }
      if (build.metadataIncomplete) {
        debugPrint('Character build ${build.name} has missing metadata');
      }
    }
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
            throw _IncompleteBuildMetadata(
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

    throw _IncompleteBuildMetadata(
      'GW2 API did not return skill or trait $id.',
    );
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

    throw _IncompleteBuildMetadata(
      'GW2 API did not return specialization $id.',
    );
  }

  Future<int> getCachedSkillsCount() => buildService.getCachedSkillsCount();

  Future<int> getCachedTraitsCount() => buildService.getCachedTraitsCount();

  Future<void> clearCache() => buildService.clearCache();
}
