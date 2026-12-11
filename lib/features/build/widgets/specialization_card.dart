import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/widgets/skill_trait_box.dart';

class BuildSpecializationCard extends StatelessWidget {
  final Build characterBuild;

  BuildSpecializationCard({required this.characterBuild});

  @override
  Widget build(BuildContext context) {
    return CompanionInfoCard(
      title: 'Specializations',
      child: Column(
        children: Iterable.generate(
          (characterBuild.specializations ?? []).length,
          (index) => _SpecializationRow(
            buildSpecialization: characterBuild.specializations![index],
            index: index,
          ),
        ).toList(),
      ),
    );
  }
}

class _SpecializationRow extends StatelessWidget {
  final BuildSpecialization buildSpecialization;
  final int index;

  _SpecializationRow({required this.buildSpecialization, required this.index});

  @override
  Widget build(BuildContext context) {
    final specialization = buildSpecialization.specializationDetails;
    if (specialization == null) {
      return Text(
        buildSpecialization.id == null
            ? 'No specialization selected'
            : 'Specialization unavailable',
      );
    }

    return Container(
      width: double.infinity,
      child: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(4.0),
            child: Text(
              specialization.name,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Container(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  child: CompanionCachedImage(
                    imageUrl: specialization.icon,
                    height: 48,
                    width: 48,
                    color: Colors.white,
                    iconSize: 28,
                    fit: BoxFit.cover,
                  ),
                ),
                BuildSkillTraitBox(
                  hero: 'spec_${index}_minor_0',
                  skillTrait: specialization.minorTraitDetails[0],
                  unavailableLabel: 'Minor trait unavailable',
                  size: 32.0,
                  horizontalMargin: 4.0,
                  skillTraitType: 'Minor trait',
                ),
                _TraitColumn(
                  specialization: specialization,
                  specializationIndex: index,
                  traitIndex: 0,
                  activatedTraitId: buildSpecialization.traits.length > 0
                      ? buildSpecialization.traits[0]
                      : null,
                ),
                BuildSkillTraitBox(
                  hero: 'spec_${index}_minor_1',
                  skillTrait: specialization.minorTraitDetails[1],
                  unavailableLabel: 'Minor trait unavailable',
                  size: 32.0,
                  horizontalMargin: 4.0,
                  skillTraitType: 'Minor trait',
                ),
                _TraitColumn(
                  specialization: specialization,
                  specializationIndex: index,
                  traitIndex: 3,
                  activatedTraitId: buildSpecialization.traits.length > 1
                      ? buildSpecialization.traits[1]
                      : null,
                ),
                BuildSkillTraitBox(
                  hero: 'spec_${index}_minor_2',
                  skillTrait: specialization.minorTraitDetails[2],
                  unavailableLabel: 'Minor trait unavailable',
                  size: 32.0,
                  horizontalMargin: 4.0,
                  skillTraitType: 'Minor trait',
                ),
                _TraitColumn(
                  specialization: specialization,
                  specializationIndex: index,
                  traitIndex: 6,
                  activatedTraitId: buildSpecialization.traits.length > 2
                      ? buildSpecialization.traits[2]
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TraitColumn extends StatelessWidget {
  final Specialization specialization;
  final int specializationIndex;
  final int traitIndex;
  final int? activatedTraitId;

  _TraitColumn({
    required this.specialization,
    required this.specializationIndex,
    required this.traitIndex,
    required this.activatedTraitId,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: Iterable.generate(3, (index) {
        SkillTrait? major =
            specialization.majorTraitDetails[traitIndex + index];

        return BuildSkillTraitBox(
          hero: 'spec_${specializationIndex}_major_${traitIndex}_$index',
          skillTrait: major,
          unavailableLabel: 'Major trait unavailable',
          greyedOut:
              specialization.majorTraits[traitIndex + index] !=
              activatedTraitId,
          size: 38.0,
          horizontalMargin: 4.0,
          skillTraitType: 'Major trait',
        );
      }).toList(),
    );
  }
}
