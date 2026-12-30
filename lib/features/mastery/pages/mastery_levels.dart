import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/utils/guild_wars_icons.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/achievement/widgets/progression_unavailable.dart';
import 'package:guildwars2_companion/features/mastery/widgets/progress_unavailable.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

import 'mastery_level.dart';

class MasteryLevelsPage extends StatelessWidget {
  final Mastery mastery;

  MasteryLevelsPage(this.mastery);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return CompanionAccent(
      lightColor: GuildWarsUtil.regionColor(mastery.region),
      child: Scaffold(
        appBar: CompanionAppBar(
          title: mastery.name,
          color: GuildWarsUtil.regionColor(mastery.region),
        ),
        body: BlocBuilder<AchievementBloc, AchievementState>(
          builder: (context, state) {
            if (state is ErrorAchievementsState) {
              return Center(
                child: CompanionError(
                  title: 'the masteries',
                  localizedMessage: strings.errorLoadingMasteries,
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
              if (state.masteryStatus == ProgressionDataStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.masteryStatus == ProgressionDataStatus.unavailable) {
                return const Center(
                  child: ProgressionUnavailable(masteries: true),
                );
              }
              final _mastery = state.masteries
                  .where((m) => m.id == mastery.id)
                  .firstOrNull;
              if (_mastery == null) {
                return Center(child: Text(strings.masteryNoLongerAvailable));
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
                    ..._mastery.levels.map(
                      (l) => CompanionButton(
                        title: l.name,
                        height: 64.0,
                        color: GuildWarsUtil.regionColor(_mastery.region),
                        hero: l.name,
                        leading: Stack(
                          children: <Widget>[
                            CompanionCachedImage(
                              imageUrl: l.icon,
                              color: Colors.white,
                              iconSize: 28,
                              fit: BoxFit.fill,
                            ),
                            if (l.done)
                              Container(
                                width: double.infinity,
                                height: double.infinity,
                                color: Colors.white60,
                                alignment: Alignment.center,
                                child: FaIcon(
                                  FontAwesomeIcons.check,
                                  color: Colors.black87,
                                  size: 28.0,
                                ),
                              ),
                          ],
                        ),
                        trailing: Padding(
                          padding: EdgeInsets.only(top: 2.0),
                          child: Row(
                            children: <Widget>[
                              Text(
                                l.pointCost.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18.0,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 4.0),
                                child: Icon(
                                  GuildWarsIcons.mastery,
                                  size: 18.0,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => MasteryLevelPage(_mastery, l),
                          ),
                        ),
                      ),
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
}
