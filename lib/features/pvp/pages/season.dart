import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/core/widgets/info_card.dart';
import 'package:guildwars2_companion/features/pvp/models/season.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/cached_image.dart';
import 'package:guildwars2_companion/core/widgets/header.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/pvp/widgets/pvp_season_rank.dart';
import 'package:guildwars2_companion/features/pvp/widgets/season_unavailable.dart';
import 'package:guildwars2_companion/features/pvp/bloc/pvp_bloc.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:intl/intl.dart';

PvpSeasonRank? seasonRankForStanding(PvpStanding standing) {
  final ranks = standing.season?.ranks;
  final rating = standing.current.rating;
  if (ranks == null || ranks.isEmpty || rating == null) return null;
  // The API tier ratings are inclusive upper bounds.
  return ranks.firstWhere(
    (rank) => rank.tiers.any((tier) => rating <= tier.rating),
    orElse: () => ranks.last,
  );
}

class SeasonPage extends StatelessWidget {
  final PvpStanding standing;

  SeasonPage({required this.standing});

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.blueGrey,
      child: BlocBuilder<PvpBloc, PvpState>(
        builder: (context, state) {
          if (state is ErrorPvpState) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: 'Ranked season',
                color: Colors.blueGrey,
              ),
              body: Center(
                child: CompanionError(
                  title: 'PvP Seasons',
                  onTryAgain: () => context.read<PvpBloc>().add(LoadPvpEvent()),
                ),
              ),
            );
          }
          if (state is! LoadedPvpState) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: 'Ranked season',
                color: Colors.blueGrey,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }
          if (state.pvpStandings == null) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: 'Ranked season',
                color: Colors.blueGrey,
              ),
              body: Center(
                child: CompanionError(
                  title: 'PvP Seasons',
                  onTryAgain: () => context.read<PvpBloc>().add(LoadPvpEvent()),
                ),
              ),
            );
          }
          final current = state.pvpStandings!
              .where((entry) => entry.seasonId == standing.seasonId)
              .firstOrNull;
          if (current == null || current.season == null) {
            return Scaffold(
              appBar: CompanionAppBar(
                title: 'Ranked season',
                color: Colors.blueGrey,
              ),
              body: Center(
                child: current == null
                    ? const Text('This season standing is no longer available.')
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Season ${current.seasonId}'),
                          if (current.current.rating != null)
                            Text('Rating: ${current.current.rating}'),
                          Text('Total points: ${current.current.totalPoints}'),
                          const PvpSeasonUnavailable(),
                        ],
                      ),
              ),
            );
          }
          return _SeasonContent(
            standing: current,
            season: current.season!,
            rank: seasonRankForStanding(current),
          );
        },
      ),
    );
  }
}

class _SeasonContent extends StatelessWidget {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final PvpStanding standing;
  final PvpSeason season;
  final PvpSeasonRank? rank;

  _SeasonContent({required this.standing, required this.season, this.rank});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          CompanionHeader(
            color: Colors.blueGrey,
            includeBack: true,
            child: Column(
              children: <Widget>[
                if (rank != null)
                  Hero(
                    tag: standing.seasonId,
                    child: PvpSeasonRankBadge(rank: rank!, standing: standing),
                  ),
                Padding(
                  padding: EdgeInsets.only(bottom: 4.0),
                  child: Text(
                    season.name,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                ),
                Text(
                  _dateFormat.format(DateTime.parse(season.start)) +
                      (' - ' + _dateFormat.format(DateTime.parse(season.end))),
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: CompanionListView(
              children: <Widget>[
                CompanionInfoCard(
                  title: 'Rewards',
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(top: 8.0),
                    child: Wrap(
                      alignment: WrapAlignment.spaceEvenly,
                      crossAxisAlignment: WrapCrossAlignment.end,
                      runSpacing: 16.0,
                      children: season.divisions
                          .map(
                            (d) => Container(
                              width: 110,
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Padding(
                                    padding: EdgeInsets.only(bottom: 4.0),
                                    child: Text(
                                      d.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  ConstrainedBox(
                                    constraints: new BoxConstraints(
                                      minHeight: 38.0,
                                      maxWidth: 80.0,
                                    ),
                                    child: Wrap(
                                      alignment: WrapAlignment.center,
                                      runSpacing: 2.0,
                                      children: d.tiers
                                          .map(
                                            (t) => Container(
                                              height: 18.0,
                                              width: 18.0,
                                              margin: EdgeInsets.symmetric(
                                                horizontal: 2.0,
                                              ),
                                              child:
                                                  standing.current.division >
                                                          season.divisions
                                                              .indexOf(d) ||
                                                      (standing
                                                                  .current
                                                                  .division ==
                                                              season.divisions
                                                                  .indexOf(d) &&
                                                          standing
                                                                  .current
                                                                  .tier >=
                                                              d.tiers.indexOf(
                                                                t,
                                                              ))
                                                  ? FaIcon(
                                                      FontAwesomeIcons.check,
                                                      size: 10,
                                                      color: Colors.white,
                                                    )
                                                  : null,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(9.0),
                                                color: Colors.black,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                  CompanionCachedImage(
                                    height: 72.0,
                                    imageUrl: d.smallIcon,
                                    color: Colors.black,
                                    iconSize: 28,
                                    fit: null,
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
