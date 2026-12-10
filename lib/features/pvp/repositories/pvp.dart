import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/pvp/models/data.dart';
import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/rank.dart';
import 'package:guildwars2_companion/features/pvp/models/season.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';
import 'package:guildwars2_companion/features/pvp/services/map.dart';
import 'package:guildwars2_companion/features/pvp/services/pvp.dart';

class PvpRepository {
  final MapService mapService;
  final PvpService pvpService;

  PvpRepository({required this.mapService, required this.pvpService});

  Future<PvpData> getPvpData() async {
    List networkResults = await Future.wait([
      pvpService.getStats(),
      pvpService.getRanks(),
      pvpService.getStandings(),
      pvpService.getGames(),
    ]);

    PvpStats stats = networkResults[0];
    List<PvpRank> ranks = networkResults[1];
    List<PvpStanding> standings = networkResults[2];
    List<PvpGame> games = networkResults[3];

    List<int> mapIds = [];
    List<String> seasonIds = [];

    games.forEach((g) => mapIds.add(g.mapId));
    standings.forEach((s) => seasonIds.add(s.seasonId));

    final metadata = await Future.wait([
      if (mapIds.isEmpty)
        Future.value(PvpMapCatalog(maps: []))
      else
        mapService.getMaps(mapIds.toSet().toList()),
      if (seasonIds.isEmpty)
        Future.value(<PvpSeason>[])
      else
        pvpService.getSeasons(seasonIds.toSet().toList()),
    ]);
    final mapCatalog = metadata[0] as PvpMapCatalog;
    final seasons = metadata[1] as List<PvpSeason>;

    stats.rank = ranks.firstWhere(
      (r) => r.levels.any(
        (l) => l.minRank <= stats.pvpRank && l.maxRank >= stats.pvpRank,
      ),
      orElse: () => throw StateError('Missing PvP rank ${stats.pvpRank}'),
    );
    if (stats.pvpRank < 80) {
      final levels = ranks.expand((rank) => rank.levels).toList()
        ..sort((a, b) => a.minRank.compareTo(b.minRank));
      var progress = stats.pvpRankPoints;
      var nextRank = 1;
      for (final level in levels) {
        for (var rank = level.minRank; rank <= level.maxRank; rank++) {
          if (rank != nextRank || level.points <= 0) {
            throw StateError(
              'Invalid PvP rank level metadata for rank $nextRank',
            );
          }
          nextRank++;
          if (rank == stats.pvpRank) {
            if (progress >= 0 && progress < level.points) {
              stats.pvpRankProgressPoints = progress;
              stats.pvpRankPointsNeeded = level.points;
            } else {
              debugPrint(
                'PvP rank progress unavailable: inconsistent API points',
              );
            }
            break;
          }
          progress -= level.points;
        }
        if (nextRank > stats.pvpRank) break;
      }
    }

    standings.forEach((standing) {
      standing.season = seasons.firstWhere(
        (s) => s.id == standing.seasonId,
        orElse: () =>
            throw StateError('Missing PvP season ${standing.seasonId}'),
      );
    });
    standings.sort((a, b) => -a.season.start.compareTo(b.season.start));

    final mapsById = {for (final map in mapCatalog.maps) map.id: map};
    for (final game in games) {
      game.map = mapsById[game.mapId];
      if (game.map == null)
        debugPrint('PvP map ${game.mapId} was not returned');
    }
    games.sort((a, b) => -a.started.compareTo(b.started));

    return PvpData(
      pvpStats: stats,
      pvpGames: games,
      pvpStandings: standings,
      mapMetadataIncomplete:
          mapCatalog.incomplete || games.any((game) => game.map == null),
    );
  }
}
