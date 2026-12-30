import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/content_elevation.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/core/widgets/info_row.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/mastery/widgets/progress_unavailable.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class MasteryLevelPage extends StatelessWidget {
  final Mastery mastery;
  final MasteryLevel level;

  MasteryLevelPage(this.mastery, this.level);

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: GuildWarsUtil.regionColor(mastery.region),
      child: BlocBuilder<AchievementBloc, AchievementState>(
        builder: (context, state) {
          if (state is ErrorAchievementsState ||
              (state is LoadedAchievementsState &&
                  state.masteryStatus == ProgressionDataStatus.unavailable)) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: mastery.name,
                color: GuildWarsUtil.regionColor(mastery.region),
              ),
              body: const Center(
                child: ProgressionUnavailable(masteries: true),
              ),
            );
          }
          if (state is! LoadedAchievementsState ||
              state.masteryStatus == ProgressionDataStatus.loading) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: mastery.name,
                color: GuildWarsUtil.regionColor(mastery.region),
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          final current = state.masteries
              .where((entry) => entry.id == mastery.id)
              .firstOrNull;
          final index = mastery.levels.indexOf(level);
          if (current == null ||
              index < 0 ||
              index >= current.levels.length ||
              current.levels[index].name != level.name) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: mastery.name,
                color: GuildWarsUtil.regionColor(mastery.region),
              ),
              body: Center(
                child: Text(
                  AppLocalizations.of(context)!.masteryLevelNoLongerAvailable,
                ),
              ),
            );
          }
          return Scaffold(
            body: _MasteryLevelContent(
              mastery: current,
              level: current.levels[index],
              progressUnavailable: state.masteryProgressUnavailable,
            ),
          );
        },
      ),
    );
  }
}

class _MasteryLevelContent extends StatelessWidget {
  final Mastery mastery;
  final MasteryLevel level;
  final bool progressUnavailable;

  const _MasteryLevelContent({
    required this.mastery,
    required this.level,
    required this.progressUnavailable,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Column(
      children: <Widget>[
        CompanionHeader(
          includeBack: true,
          color: GuildWarsUtil.regionColor(mastery.region),
          child: Column(
            children: <Widget>[
              CompanionContentElevation(
                radius: BorderRadius.circular(7.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.0),
                  ),
                  child: Hero(
                    tag: level.name,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6.0),
                      child: CompanionCachedImage(
                        height: 60.0,
                        imageUrl: level.icon,
                        color: Colors.white,
                        iconSize: 28,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),
              ),
              if (level.done)
                Padding(
                  padding: EdgeInsets.only(top: 4.0),
                  child: Text(
                    strings.completed,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(top: 4.0),
                child: Text(
                  level.name,
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: 4.0),
                child: Text(
                  mastery.name,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: CompanionListView(
            children: <Widget>[
              if (progressUnavailable) const MasteryProgressUnavailable(),
              if (level.description.isNotEmpty)
                CompanionInfoCard(
                  title: strings.description,
                  text: level.description,
                ),
              if (level.instruction.isNotEmpty)
                CompanionInfoCard(
                  title: strings.instructions,
                  text: level.instruction,
                ),
              CompanionInfoCard(
                title: strings.instructions,
                child: Column(
                  children: [
                    CompanionInfoRow(
                      header: strings.region,
                      text: GuildWarsUtil.masteryName(mastery.region),
                    ),
                    CompanionInfoRow(
                      header: strings.masteryPoints,
                      text: level.pointCost.toString(),
                    ),
                    CompanionInfoRow(
                      header: strings.experience,
                      text: GuildWarsUtil.intToString(level.expCost),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
