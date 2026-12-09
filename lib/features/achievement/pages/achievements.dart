import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/widgets/achievement_button.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';

class AchievementsPage extends StatelessWidget {
  final AchievementCategory achievementCategory;

  AchievementsPage(this.achievementCategory);

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.blueGrey,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: achievementCategory.name,
          color: Colors.blueGrey,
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
              final _achievementCategory = _getAchievementsCategory(state);
              if (_achievementCategory == null) {
                if (state.groupsUnavailable || state.categoriesUnavailable) {
                  return Center(
                    child: AchievementUnavailableCard(
                      message: state.categoriesUnavailable
                          ? 'Achievement categories are unavailable.'
                          : 'Achievement groups are unavailable.',
                    ),
                  );
                }
                return Center(
                  child: CompanionError(
                    title: 'the achievement category',
                    onTryAgain: () =>
                        BlocProvider.of<AchievementBloc>(context).add(
                          LoadAchievementsEvent(
                            includeProgress: state.includesProgress,
                          ),
                        ),
                  ),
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
                    if (state.achievementProgressUnavailable)
                      const AchievementUnavailableCard(
                        message: 'Achievement progress is unavailable.',
                      ),
                    ..._achievementCategory.achievementsInfo.map(
                      (a) => AchievementButton(
                        achievement: a,
                        categoryIcon: _achievementCategory.icon,
                        includeProgression: state.includesProgress,
                      ),
                    ),
                    if (_achievementCategory
                        .unavailableAchievementIds
                        .isNotEmpty)
                      AchievementUnavailableCard(
                        message:
                            'Some achievements in this category are unavailable.',
                      ),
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

  AchievementCategory? _getAchievementsCategory(LoadedAchievementsState state) {
    for (final group in state.achievementGroups) {
      for (final category in group.categoriesInfo) {
        if (category.id == achievementCategory.id) {
          return category;
        }
      }
    }
    return null;
  }
}
