import 'package:guildwars2_companion/core/utils/optional_progress.dart';
import 'package:guildwars2_companion/features/raid/models/raid.dart';
import 'package:guildwars2_companion/features/raid/services/raid.dart';

class RaidRepository {
  final RaidService raidService;

  RaidRepository({required this.raidService});

  Future<List<Raid>> getRaids(
    bool includeProgress, {
    void Function()? onProgressUnavailable,
  }) async {
    List<Raid> raids = await raidService.getRaids();

    if (includeProgress) {
      final completedCheckpoints = await loadOptionalProgress(
        'Raid',
        raidService.getCompletedRaids,
        onProgressUnavailable,
      );
      if (completedCheckpoints == null) return raids;
      raids.forEach((d) {
        d.checkpoints.forEach(
          (c) => c.completed = completedCheckpoints.contains(c.id),
        );
      });
    }

    return raids;
  }
}
