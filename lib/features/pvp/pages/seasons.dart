import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/features/pvp/bloc/pvp_bloc.dart';
import 'package:guildwars2_companion/core/widgets/accent.dart';
import 'package:guildwars2_companion/core/widgets/appbar.dart';
import 'package:guildwars2_companion/core/widgets/button.dart';
import 'package:guildwars2_companion/features/error/widgets/error.dart';
import 'package:guildwars2_companion/core/widgets/list_view.dart';
import 'package:guildwars2_companion/features/pvp/widgets/pvp_season_rank.dart';
import 'package:guildwars2_companion/features/pvp/widgets/season_unavailable.dart';
import 'package:intl/intl.dart';

import 'season.dart';

class SeasonsPage extends StatelessWidget {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  @override
  Widget build(BuildContext context) {
    return CompanionAccent(
      lightColor: Colors.orange,
      child: Scaffold(
        appBar: CompanionAppBar(color: Colors.orange, title: 'Ranked seasons'),
        body: BlocBuilder<PvpBloc, PvpState>(
          builder: (context, state) {
            if (state is ErrorPvpState) {
              return Center(
                child: CompanionError(
                  title: 'PvP Seasons',
                  onTryAgain: () =>
                      BlocProvider.of<PvpBloc>(context).add(LoadPvpEvent()),
                ),
              );
            }

            if (state is LoadedPvpState && state.pvpStandings == null) {
              return Center(
                child: CompanionError(
                  title: 'PvP Seasons',
                  onTryAgain: () => context.read<PvpBloc>().add(LoadPvpEvent()),
                ),
              );
            }

            if (state is LoadedPvpState && state.pvpStandings!.isEmpty) {
              return Center(
                child: Text(
                  'No ranked seasons with participation found',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
              );
            }

            if (state is LoadedPvpState) {
              return CompanionListView(
                children: [
                  if (state.seasonMetadataIncomplete)
                    const PvpSeasonUnavailable(),
                  ...state.pvpStandings!.map((s) {
                    final season = s.season;
                    final rank = seasonRankForStanding(s);
                    return CompanionButton(
                      hero: s.seasonId,
                      leading: rank == null
                          ? null
                          : PvpSeasonRankBadge(rank: rank, standing: s),
                      subtitles: season == null
                          ? [
                              if (s.current.rating != null)
                                'Rating: ${s.current.rating}',
                            ]
                          : [
                              _dateFormat.format(DateTime.parse(season.start)) +
                                  (' - ' +
                                      _dateFormat.format(
                                        DateTime.parse(season.end),
                                      )),
                            ],
                      color: Colors.blueGrey,
                      title:
                          season?.name ??
                          'Season ${s.seasonId} (details unavailable)',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => SeasonPage(standing: s),
                        ),
                      ),
                    );
                  }),
                ],
              );
            }

            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
