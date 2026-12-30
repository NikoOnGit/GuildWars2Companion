import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/features/account/models/account.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class AchievementInfoBox extends StatelessWidget {
  // To get the daily and monthy achievement points
  final Account account;

  AchievementInfoBox({required this.account});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<AchievementBloc, AchievementState>(
      builder: (context, state) {
        if (state is LoadedAchievementsState) {
          if (state.achievementStatus == ProgressionDataStatus.loading) {
            return CompanionInfoBox(header: strings.achievements);
          }
          return CompanionInfoBox(
            header: strings.achievements,
            text: state.achievementPoints == null
                ? '?'
                : GuildWarsUtil.intToString(
                    state.achievementPoints! +
                        account.dailyAp +
                        account.monthlyAp,
                  ),
            loading: false,
          );
        }

        if (state is ErrorAchievementsState) {
          return CompanionInfoBox(header: strings.achievements, loading: false);
        }

        return CompanionInfoBox(header: strings.achievements);
      },
    );
  }
}
