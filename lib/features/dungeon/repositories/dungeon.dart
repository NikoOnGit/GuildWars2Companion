import 'package:guildwars2_companion/core/utils/optional_progress.dart';
import 'package:guildwars2_companion/features/dungeon/models/dungeon.dart';
import 'package:guildwars2_companion/features/dungeon/services/dungeon.dart';

class DungeonRepository {
  final DungeonService dungeonService;

  DungeonRepository({required this.dungeonService});

  Future<List<Dungeon>> getDungeons(
    bool includeProgress, {
    void Function()? onProgressUnavailable,
  }) async {
    List<Dungeon> dungeons = await dungeonService.getDungeons();

    if (includeProgress) {
      final completedDungeons = await loadOptionalProgress(
        'Dungeon',
        dungeonService.getCompletedDungeons,
        onProgressUnavailable,
      );
      if (completedDungeons == null) return dungeons;
      dungeons.forEach((d) {
        d.paths.forEach((p) => p.completed = completedDungeons.contains(p.id));
      });
    }

    return dungeons;
  }
}
