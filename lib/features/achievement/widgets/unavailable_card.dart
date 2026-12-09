import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';

class AchievementUnavailableCard extends StatelessWidget {
  final String message;
  final bool includeProgress;

  const AchievementUnavailableCard({
    required this.message,
    required this.includeProgress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.read<AchievementBloc>().add(
                LoadAchievementsEvent(includeProgress: includeProgress),
              ),
              child: const Text('Retry loading achievements'),
            ),
          ],
        ),
      ),
    );
  }
}
