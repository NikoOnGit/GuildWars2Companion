import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';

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
                  ? 'Masteries are unavailable.'
                  : 'Achievements are unavailable.',
            ),
            TextButton(
              onPressed: () => context.read<AchievementBloc>().add(
                masteries ? RetryMasteriesEvent() : RetryAchievementsEvent(),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
