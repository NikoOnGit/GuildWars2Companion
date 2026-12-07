import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/world_boss/models/world_boss.dart';
import 'package:guildwars2_companion/features/world_boss/services/world_boss.dart';

class WorldBossRepository {
  final WorldBossService worldBossService;

  WorldBossRepository({required this.worldBossService});

  Future<List<WorldBoss>> getWorldBosses(bool includeProgress) async {
    List<WorldBoss> worldBosses = await worldBossService.getWorldBosses();

    final completedWorldBosses = includeProgress
        ? await worldBossService.getCompletedWorldBosses()
        : <String>[];

    worldBosses.forEach((worldBoss) {
      worldBoss.completed = completedWorldBosses.contains(worldBoss.id);
    });

    return worldBosses;
  }

  Future<List<MetaEventSequence>> getWorldBossSequences() =>
      worldBossService.getWorldBossSequences();
}
