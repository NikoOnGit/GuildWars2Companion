import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/features/achievement/bloc/achievement_bloc.dart';

class MasteryProgressUnavailable extends StatelessWidget {
  const MasteryProgressUnavailable({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const Text('Mastery progress is unavailable.'),
            TextButton(
              onPressed: () =>
                  context.read<AchievementBloc>().add(RetryMasteriesEvent()),
              child: const Text('Retry loading masteries'),
            ),
          ],
        ),
      ),
    );
  }
}
