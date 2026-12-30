import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/expandable_card.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/widgets/achievement_category_button.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/mastery/widgets/icon.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class AchievementCategoriesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.orange,
      child: Scaffold(
        appBar: CompanionAppBar(
          title: AppLocalizations.of(context)!.achievements,
          color: Colors.orange,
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
                    if (state.groupsUnavailable)
                      const AchievementUnavailableCard(
                        message: 'Achievement groups are unavailable.',
                      ),
                    if (state.categoriesUnavailable)
                      const AchievementUnavailableCard(
                        message: 'Achievement categories are unavailable.',
                      ),
                    if (state.achievementProgressUnavailable)
                      const AchievementUnavailableCard(
                        message: 'Achievement progress is unavailable.',
                      ),
                    if (state.incompleteCatalog)
                      const AchievementUnavailableCard(
                        message:
                            'Some achievement groups or categories are unavailable.',
                      ),
                    ...state.achievementGroups
                        .where(
                          (g) =>
                              g.unavailableCategoryIds.isNotEmpty ||
                              g.categoriesInfo.any(
                                (c) =>
                                    c.achievementsInfo.isNotEmpty ||
                                    c.unavailableAchievementIds.isNotEmpty,
                              ),
                        )
                        .map((g) => _AchievementGroupCard(group: g))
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

class _AchievementGroupCard extends StatelessWidget {
  final AchievementGroup group;

  _AchievementGroupCard({required this.group});

  @override
  Widget build(BuildContext context) {
    List<AchievementCategory> categories = group.categoriesInfo
        .where(
          (c) =>
              c.achievementsInfo.isNotEmpty ||
              c.unavailableAchievementIds.isNotEmpty,
        )
        .toList();

    return CompanionExpandableCard(
      title: group.name,
      foreground: Colors.white,
      background: Theme.of(context).brightness == Brightness.light
          ? Colors.blueGrey
          : Colors.white30,
      child: Padding(
        padding: EdgeInsets.only(bottom: 4.0),
        child: Column(
          children: [
            ...categories.map((c) => AchievementCategoryButton(category: c)),
            if (group.unavailableCategoryIds.isNotEmpty)
              AchievementUnavailableCard(
                message: 'Some categories in this group are unavailable.',
              ),
          ],
        ),
      ),
      trailing: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.0),
        child: Row(
          children: group.regions
              .map((r) => MasteryIcon(region: r, size: 24.0))
              .toList(),
        ),
      ),
    );
  }
}
