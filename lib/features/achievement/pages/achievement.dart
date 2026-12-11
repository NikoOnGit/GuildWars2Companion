import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/widgets/bits_card.dart';
import 'package:guildwars2_companion/features/achievement/widgets/prerequisites_card.dart';
import 'package:guildwars2_companion/features/achievement/widgets/rewards_card.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';

class AchievementPage extends StatelessWidget {
  final Achievement achievement;
  final String? categoryIcon;
  final String? hero;
  final bool includeProgression;

  AchievementPage({
    required this.achievement,
    this.categoryIcon,
    this.hero,
    this.includeProgression = true,
  });

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.blueGrey,
      child: Scaffold(
        body: BlocConsumer<AchievementBloc, AchievementState>(
          listenWhen: (previous, current) =>
              current is LoadedAchievementsState &&
              current.achievementStatus == ProgressionDataStatus.available &&
              (previous is LoadingAchievementsState ||
                  (previous is LoadedAchievementsState &&
                      previous.achievementStatus !=
                          ProgressionDataStatus.available)),
          listener: (context, state) {
            if (state is LoadedAchievementsState &&
                state.achievements.any(
                  (entry) => entry.id == achievement.id && !entry.loaded,
                )) {
              BlocProvider.of<AchievementBloc>(
                context,
              ).add(LoadAchievementDetailsEvent(achievementId: achievement.id));
            }
          },
          builder: (context, state) {
            if (state is ErrorAchievementsState) {
              return _AchievementPageLayout(
                achievement: achievement,
                categoryIcon: categoryIcon,
                hero: hero,
                includeProgression: includeProgression,
                child: Center(
                  child: CompanionError(
                    title: 'the achievement',
                    onTryAgain: () =>
                        BlocProvider.of<AchievementBloc>(context).add(
                          LoadAchievementsEvent(
                            includeProgress: state.includesProgress,
                          ),
                        ),
                  ),
                ),
              );
            }

            if (state is LoadedAchievementsState &&
                state.achievementStatus != ProgressionDataStatus.available) {
              return _AchievementPageLayout(
                achievement: achievement,
                categoryIcon: categoryIcon,
                hero: hero,
                includeProgression: false,
                child: Center(
                  child:
                      state.achievementStatus == ProgressionDataStatus.loading
                      ? const CircularProgressIndicator()
                      : const ProgressionUnavailable(masteries: false),
                ),
              );
            }

            if (state is LoadedAchievementsState &&
                (state.categoriesUnavailable || state.definitionsIncomplete) &&
                !state.achievements.any(
                  (entry) => entry.id == achievement.id,
                )) {
              return _AchievementPageLayout(
                achievement: achievement,
                categoryIcon: categoryIcon,
                hero: hero,
                includeProgression: false,
                child: Center(
                  child: AchievementUnavailableCard(
                    message: state.categoriesUnavailable
                        ? 'This achievement is unavailable because achievement categories could not be loaded.'
                        : 'This achievement definition is unavailable.',
                  ),
                ),
              );
            }

            if (state is LoadedAchievementsState && state.hasError) {
              return _AchievementPageLayout(
                achievement: achievement,
                categoryIcon: categoryIcon,
                hero: hero,
                includeProgression:
                    includeProgression && !state.achievementProgressUnavailable,
                child: Center(
                  child: CompanionError(
                    title: 'the achievement',
                    onTryAgain: () =>
                        BlocProvider.of<AchievementBloc>(context).add(
                          state.retryEvent ??
                              LoadAchievementDetailsEvent(
                                achievementId: achievement.id,
                              ),
                        ),
                  ),
                ),
              );
            }

            if (state is LoadedAchievementsState) {
              final _achievement = state.achievements
                  .where((a) => a.id == achievement.id)
                  .firstOrNull;

              if (_achievement == null) {
                return _AchievementPageLayout(
                  achievement: achievement,
                  categoryIcon: categoryIcon,
                  hero: hero,
                  includeProgression: false,
                  child: const Center(
                    child: Text('This achievement is no longer available.'),
                  ),
                );
              }

              if (_achievement.loaded) {
                if (state.includesProgress &&
                    includeProgression &&
                    !state.achievementProgressUnavailable) {
                  return _AchievementPageLayout(
                    achievement: _achievement,
                    categoryIcon: categoryIcon,
                    hero: hero,
                    includeProgression: true,
                    displayFavorite: true,
                    child: RefreshIndicator(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      color: Theme.of(context).cardColor,
                      onRefresh: () async {
                        BlocProvider.of<AchievementBloc>(context).add(
                          RefreshAchievementProgressEvent(
                            achievementId: achievement.id,
                          ),
                        );
                        await Future.delayed(
                          Duration(milliseconds: 200),
                          () {},
                        );
                      },
                      child: _AchievementPageContent(
                        achievement: _achievement,
                        includeProgression: state.includesProgress,
                      ),
                    ),
                  );
                }

                return _AchievementPageLayout(
                  achievement: _achievement,
                  categoryIcon: categoryIcon,
                  hero: hero,
                  includeProgression: false,
                  displayFavorite: true,
                  child: _AchievementPageContent(
                    achievement: _achievement,
                    includeProgression: false,
                    progressUnavailable:
                        includeProgression &&
                        state.achievementProgressUnavailable,
                  ),
                );
              }
            }

            return _AchievementPageLayout(
              achievement: achievement,
              categoryIcon: categoryIcon,
              hero: hero,
              includeProgression: false,
              child: Center(child: CircularProgressIndicator()),
            );
          },
        ),
      ),
    );
  }
}

class _AchievementPageLayout extends StatelessWidget {
  final Achievement achievement;
  final String? categoryIcon;
  final String? hero;
  final Widget child;
  final bool displayFavorite;
  final bool includeProgression;

  _AchievementPageLayout({
    required this.achievement,
    required this.categoryIcon,
    required this.hero,
    required this.child,
    this.displayFavorite = false,
    this.includeProgression = true,
  });

  @override
  Widget build(BuildContext context) {
    final progress = includeProgression ? achievement.progress : null;
    final categoryIcon = this.categoryIcon;
    Widget image =
        achievement.icon == null &&
            categoryIcon != null &&
            categoryIcon.contains('assets')
        ? Image.asset(categoryIcon, height: 42.0)
        : CompanionCachedImage(
            height: 42.0,
            imageUrl: achievement.icon ?? categoryIcon,
            color: Colors.white,
            iconSize: 28,
            fit: BoxFit.fill,
          );
    if (hero != null) {
      image = Hero(tag: hero!, child: image);
    }
    return Column(
      children: <Widget>[
        CompanionHeader(
          isFavorite: displayFavorite ? achievement.favorite : null,
          onFavoriteToggle: () {
            BlocProvider.of<AchievementBloc>(context).add(
              ChangeFavoriteAchievementEvent(
                addAchievementId: !achievement.favorite ? achievement.id : null,
                removeAchievementId: achievement.favorite
                    ? achievement.id
                    : null,
              ),
            );
          },
          includeBack: true,
          wikiName: achievement.name,
          color: Colors.blueGrey,
          child: Column(
            children: <Widget>[
              image,
              if (progress != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '${progress.points} / ${achievement.maxPoints}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                    ),
                    Container(width: 4.0),
                    Image.asset(Assets.progressionAp, height: 16.0),
                  ],
                ),
              if (progress != null && achievement.maxPoints > 0)
                Builder(
                  builder: (context) {
                    double ratio = progress.points / achievement.maxPoints;

                    return Padding(
                      padding: EdgeInsets.only(top: 4.0),
                      child: Column(
                        children: <Widget>[
                          Text(
                            '${(ratio * 100).round()}%',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: Colors.white),
                          ),
                          Container(
                            margin: EdgeInsets.all(4.0),
                            width: 128.0,
                            height: 8.0,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4.0),
                              child: LinearProgressIndicator(
                                value: ratio,
                                color: Colors.white,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              Padding(
                padding: EdgeInsets.only(top: 4.0),
                child: Text(
                  achievement.name,
                  style: Theme.of(context).textTheme.displayLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              if (achievement.categoryName != null)
                Padding(
                  padding: EdgeInsets.only(top: 4.0),
                  child: Text(
                    achievement.categoryName!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _AchievementPageContent extends StatelessWidget {
  final Achievement achievement;
  final bool includeProgression;
  final bool progressUnavailable;

  _AchievementPageContent({
    required this.achievement,
    required this.includeProgression,
    this.progressUnavailable = false,
  });

  @override
  Widget build(BuildContext context) {
    final description = achievement.description;
    final lockedText = achievement.lockedText;
    final requirement = achievement.requirement;
    return CompanionListView(
      children: <Widget>[
        if (progressUnavailable)
          const AchievementUnavailableCard(
            message: 'Achievement progress is unavailable.',
          ),
        if (achievement.itemDetailsIncomplete)
          Card(
            child: Column(
              children: [
                const Text(
                  'Some achievement item details are unavailable.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => context.read<AchievementBloc>().add(
                    LoadAchievementDetailsEvent(achievementId: achievement.id),
                  ),
                  child: const Text('Retry item details'),
                ),
              ],
            ),
          ),
        if (achievement.titleDetailsIncomplete)
          Card(
            child: Column(
              children: [
                const Text(
                  'Some achievement title details are unavailable.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => context.read<AchievementBloc>().add(
                    LoadAchievementDetailsEvent(achievementId: achievement.id),
                  ),
                  child: const Text('Retry title details'),
                ),
              ],
            ),
          ),
        if (achievement.skinDetailsIncomplete)
          Card(
            child: Column(
              children: [
                const Text(
                  'Some achievement skin details are unavailable.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => context.read<AchievementBloc>().add(
                    LoadAchievementDetailsEvent(achievementId: achievement.id),
                  ),
                  child: const Text('Retry skin details'),
                ),
              ],
            ),
          ),
        if (achievement.miniDetailsIncomplete)
          Card(
            child: Column(
              children: [
                const Text(
                  'Some achievement mini details are unavailable.',
                  textAlign: TextAlign.center,
                ),
                TextButton(
                  onPressed: () => context.read<AchievementBloc>().add(
                    LoadAchievementDetailsEvent(achievementId: achievement.id),
                  ),
                  child: const Text('Retry mini details'),
                ),
              ],
            ),
          ),
        if (description != null && description.isNotEmpty)
          CompanionInfoCard(
            title: 'Description',
            text: GuildWarsUtil.removeOnlyHtml(description),
          ),
        if (lockedText != null && lockedText.isNotEmpty)
          CompanionInfoCard(
            title: 'Locked description',
            text: GuildWarsUtil.removeOnlyHtml(lockedText),
          ),
        if (requirement != null && requirement.isNotEmpty)
          CompanionInfoCard(
            title: 'Requirement',
            text: GuildWarsUtil.removeOnlyHtml(requirement),
          ),
        if (achievement.rewards.isNotEmpty)
          AchievementRewardsCard(achievement: achievement),
        if (achievement.prerequisitesInfo.isNotEmpty)
          AchievementPrerequisitesCard(
            achievement: achievement,
            includeProgression: includeProgression,
          ),
        if (achievement.bits.isNotEmpty)
          AchievementBitsCard(
            achievement: achievement,
            includeProgression: includeProgression,
          ),
      ],
    );
  }
}
