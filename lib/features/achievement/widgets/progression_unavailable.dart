import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class ProgressionUnavailable extends StatelessWidget {
  final bool masteries;

  const ProgressionUnavailable({required this.masteries, super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              masteries
                  ? AppLocalizations.of(context)!.masteriesUnavailable
                  : AppLocalizations.of(context)!.achievementsUnavailable,
            ),
            TextButton(
              onPressed: () => context.read<AchievementBloc>().add(
                masteries ? RetryMasteriesEvent() : RetryAchievementsEvent(),
              ),
              child: Text(AppLocalizations.of(context)!.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
