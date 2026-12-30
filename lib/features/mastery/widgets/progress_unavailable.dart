import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';
import 'package:guildwars2_companion/l10n/app_localizations.dart';

class MasteryProgressUnavailable extends StatelessWidget {
  const MasteryProgressUnavailable({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(AppLocalizations.of(context)!.masteryProgressUnavailable),
            TextButton(
              onPressed: () =>
                  context.read<AchievementBloc>().add(RetryMasteriesEvent()),
              child: Text(AppLocalizations.of(context)!.retryMasteries),
            ),
          ],
        ),
      ),
    );
  }
}
