import 'package:guildwars2_companion/core/utils/optional_progress.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/world_boss/models/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/services/world_boss.dart';

class WorldBossRepository {
  final WorldBossService worldBossService;

  WorldBossRepository({required this.worldBossService});

  Future<List<WorldBoss>> getWorldBosses(
    bool includeProgress, {
    void Function()? onProgressUnavailable,
  }) async {
    List<WorldBoss> worldBosses = await worldBossService.getWorldBosses();

    final completedWorldBosses = includeProgress
        ? await loadOptionalProgress(
            'World boss',
            worldBossService.getCompletedWorldBosses,
            onProgressUnavailable,
          )
        : <String>[];

    worldBosses.forEach((worldBoss) {
      worldBoss.completed =
          completedWorldBosses?.contains(worldBoss.id) ?? false;
    });

    return worldBosses;
  }

  Future<List<MetaEventSequence>> getWorldBossSequences() =>
      worldBossService.getWorldBossSequences();
}
