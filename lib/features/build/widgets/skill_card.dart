import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/widgets/skill_trait_box.dart';

class BuildSkillCard extends StatelessWidget {
  final Build characterBuild;

  BuildSkillCard({required this.characterBuild});

  @override
  Widget build(BuildContext context) {
    return CompanionInfoCard(
      title: 'Skills',
      child: Column(
        children: [
          if (characterBuild.skills != null)
            _SkillRow(
              skills: characterBuild.skills!,
              type: _SkillRowType.GROUND,
            ),
          if (characterBuild.aquaticSkills != null)
            _SkillRow(
              skills: characterBuild.aquaticSkills!,
              type: _SkillRowType.WATER,
            ),
        ],
      ),
    );
  }
}

enum _SkillRowType { GROUND, WATER }

class _SkillRow extends StatelessWidget {
  final BuildSkillset skills;
  final _SkillRowType type;

  _SkillRow({required this.skills, required this.type});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        FaIcon(
          type == _SkillRowType.GROUND
              ? FontAwesomeIcons.mountain
              : FontAwesomeIcons.water,
          color: Theme.of(context).brightness == Brightness.light
              ? Colors.black
              : Colors.white,
        ),
        Container(width: 8.0),
        BuildSkillTraitBox(
          hero: '${type}_heal',
          skillTrait: skills.healDetails,
          unavailableLabel: skills.heal == null
              ? 'No skill selected'
              : 'Skill unavailable',
        ),
        ...Iterable.generate(
          skills.utilities.length,
          (index) => BuildSkillTraitBox(
            hero: '${type}_util_$index',
            skillTrait: skills.utilityDetails[index],
            unavailableLabel: skills.utilities[index] == null
                ? 'No skill selected'
                : 'Skill unavailable',
            horizontalMargin: 2.0,
          ),
        ).toList(),
        BuildSkillTraitBox(
          hero: '${type}_elite',
          skillTrait: skills.eliteDetails,
          unavailableLabel: skills.elite == null
              ? 'No skill selected'
              : 'Skill unavailable',
        ),
      ],
    );
  }
}
