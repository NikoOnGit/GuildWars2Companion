import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/achievement/pages/achievement_categories.dart';
import 'package:guildwars2_companion/features/achievement/pages/daily_categories.dart';
import 'package:guildwars2_companion/features/achievement/pages/favorite_achievements.dart';
import 'package:guildwars2_companion/features/mastery/pages/masteries.dart';
import 'package:guildwars2_companion/features/account/bloc/account_bloc.dart';
import 'package:guildwars2_companion/features/wizards_vault/pages/wizards_vault.dart';
import 'package:guildwars2_companion/features/wizards_vault/services/wizards_vault.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/achievement/widgets/unavailable_card.dart';
import 'package:guildwars2_companion/features/mastery/widgets/progress_unavailable.dart';

class ProgressionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.orange,
      child: Scaffold(
        appBar: CompanionAppBar(title: 'Progression', color: Colors.orange),
        body: Column(
          children: [
            _WizardsVaultButton(),
            Expanded(
              child: BlocBuilder<AchievementBloc, AchievementState>(
                builder: (context, state) {
                  if (state is ErrorAchievementsState) {
                    return Center(
                      child: CompanionError(
                        title: 'the progression',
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
                    return RefreshIndicator(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      color: Theme.of(context).cardColor,
                      onRefresh: () async {
                        BlocProvider.of<AchievementBloc>(context).add(
                          LoadAchievementsEvent(
                            includeProgress: state.includesProgress,
                          ),
                        );
                        await Future.delayed(Duration(milliseconds: 200));
                      },
                      child: _ProgressionButtonList(state: state),
                    );
                  }

                  return Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WizardsVaultButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CompanionButton(
      color: Colors.indigo,
      title: "Wizard's Vault",
      leading: Icon(GuildWarsIcons.daily, size: 42, color: Colors.white),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => BlocBuilder<AccountBloc, AccountState>(
            builder: (context, state) => WizardsVaultPage(
              key: ObjectKey(state),
              service: RepositoryProvider.of<WizardsVaultService>(context),
              permissions: state is AuthenticatedState
                  ? state.tokenInfo.permissions
                  : const [],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressionButtonList extends StatelessWidget {
  final LoadedAchievementsState state;

  const _ProgressionButtonList({required this.state});

  @override
  Widget build(BuildContext context) {
    return CompanionListView(
      children: <Widget>[
        CompanionButton(
          color: Colors.orange,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AchievementCategoriesPage(),
            ),
          ),
          title: 'Achievements',
          leading: Icon(
            GuildWarsIcons.achievement,
            size: 42.0,
            color: Colors.white,
          ),
        ),
        if (state.achievementStatus == ProgressionDataStatus.unavailable)
          const ProgressionUnavailable(masteries: false),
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
        CompanionButton(
          color: Colors.blue,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => FavoriteAchievementsPage()),
          ),
          title: 'Favorite achievements',
          leading: Icon(Icons.star, size: 42.0, color: Colors.white),
        ),
        CompanionButton(
          color: Colors.indigo,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => DailyCategoriesPage()),
          ),
          title: 'Daily achievements',
          leading: Icon(GuildWarsIcons.daily, size: 42.0, color: Colors.white),
        ),
        CompanionButton(
          color: Colors.red,
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => MasteriesPage())),
          title: 'Masteries',
          leading: Icon(
            GuildWarsIcons.mastery,
            size: 42.0,
            color: Colors.white,
          ),
        ),
        if (state.masteryStatus == ProgressionDataStatus.unavailable)
          const ProgressionUnavailable(masteries: true),
        if (state.masteryProgressUnavailable)
          const MasteryProgressUnavailable(),
      ],
    );
  }
}
