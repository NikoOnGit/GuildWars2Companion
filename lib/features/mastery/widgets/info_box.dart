import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/core/widgets/info_box.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class MasteryInfoBox extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<AchievementBloc, AchievementState>(
      builder: (context, state) {
        if (state is LoadedAchievementsState) {
          if (state.masteryStatus == ProgressionDataStatus.loading) {
            return CompanionInfoBox(header: strings.masteryLevel);
          }
          return CompanionInfoBox(
            header: strings.masteryLevel,
            text: state.masteryLevel == null
                ? '?'
                : GuildWarsUtil.intToString(state.masteryLevel!),
            loading: false,
          );
        }

        if (state is ErrorAchievementsState) {
          return CompanionInfoBox(header: strings.masteryLevel, loading: false);
        }

        return CompanionInfoBox(header: strings.masteryLevel);
      },
    );
  }
}
