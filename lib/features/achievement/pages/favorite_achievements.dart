import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/widgets/achievement_button.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class FavoriteAchievementsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.blue,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: AppLocalizations.of(context)!.favoriteAchievements,
          color: Colors.blue,
        ),
        body: BlocBuilder<AchievementBloc, AchievementState>(
          builder: (context, state) {
            if (state is ErrorAchievementsState) {
              return Center(
                child: CompanionError(
                  title: 'the achievements',
                  onTryAgain: () =>
                      BlocProvider.of<AchievementBloc>(context).add(
                        LoadAchievementsEvent(
                          includeProgress: state.includesProgress,
                        ),
                      ),
                ),
              );
            }

            if (state is LoadedAchievementsState) {
              if (state.achievementStatus == ProgressionDataStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.achievementStatus ==
                  ProgressionDataStatus.unavailable) {
                return const Center(
                  child: ProgressionUnavailable(masteries: false),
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
                    if (state.categoriesUnavailable)
                      const AchievementUnavailableCard(
                        message:
                            'Some favorites may be unavailable because achievement categories could not be loaded.',
                      ),
                    if (state.definitionsIncomplete)
                      const AchievementUnavailableCard(
                        message:
                            'Some favorites may be unavailable because achievement definitions could not be loaded.',
                      ),
                    if (state.achievementProgressUnavailable)
                      const AchievementUnavailableCard(
                        message: 'Achievement progress is unavailable.',
                      ),
                    ...state.favoriteAchievements
                        .map(
                          (a) => AchievementButton(
                            achievement: a,
                            includeProgression: state.includesProgress,
                          ),
                        )
                        .toList(),
                  ],
                ),
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
