import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/widgets/icon.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/mastery/widgets/progress_unavailable.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

import 'mastery_levels.dart';

class MasteriesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: CompanionAppBar(title: strings.masteries, color: Colors.red),
      body: BlocBuilder<AchievementBloc, AchievementState>(
        builder: (context, state) {
          if (state is ErrorAchievementsState) {
            return Center(
              child: CompanionError(
                title: 'the masteries',
                localizedMessage: strings.errorLoadingMasteries,
                onTryAgain: () => BlocProvider.of<AchievementBloc>(context).add(
                  LoadAchievementsEvent(
                    includeProgress: state.includesProgress,
                  ),
                ),
              ),
            );
          }

          if (state is LoadedAchievementsState) {
            if (state.masteryStatus == ProgressionDataStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.masteryStatus == ProgressionDataStatus.unavailable) {
              return const Center(
                child: ProgressionUnavailable(masteries: true),
              );
            }
            return RefreshIndicator(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              color: Theme.of(context).cardColor,
              onRefresh: () async {
                BlocProvider.of<AchievementBloc>(context).add(
                  LoadAchievementsEvent(
                    includeProgress: state.includesProgress,
                  ),
                );
                await Future.delayed(Duration(milliseconds: 200), () {});
              },
              child: CompanionListView(
                children: [
                  if (state.masteryProgressUnavailable)
                    const MasteryProgressUnavailable(),
                  ...state.masteries.map(
                    (mastery) => _MasteryButton(mastery: mastery),
                  ),
                ],
              ),
            );
          }

          return Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

class _MasteryButton extends StatelessWidget {
  final Mastery mastery;

  _MasteryButton({required this.mastery});

  @override
  Widget build(BuildContext context) {
    return CompanionButton(
      title: mastery.name,
      color: GuildWarsUtil.regionColor(mastery.region),
      height: 64.0,
      leading: mastery.levels.isNotEmpty && mastery.level != null
          ? Column(
              children: <Widget>[
                Expanded(
                  child: Center(
                    child: Theme.of(context).brightness == Brightness.light
                        ? Icon(
                            GuildWarsIcons.mastery,
                            size: 28.0,
                            color: Colors.white,
                          )
                        : MasteryIcon(region: mastery.region, size: 28.0),
                  ),
                ),
                FittedBox(
                  child: Text(
                    '${mastery.level} / ${mastery.levels.length}',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                LinearProgressIndicator(
                  value: mastery.level! / mastery.levels.length,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                ),
              ],
            )
          : (Theme.of(context).brightness == Brightness.light
                ? Icon(GuildWarsIcons.mastery, size: 32.0, color: Colors.white)
                : MasteryIcon(region: mastery.region, size: 32.0)),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => MasteryLevelsPage(mastery)),
      ),
    );
  }
}
