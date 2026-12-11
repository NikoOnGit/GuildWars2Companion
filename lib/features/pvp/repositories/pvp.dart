import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/features/pvp/models/data.dart';
import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/rank.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';
import 'package:guildwars2_companion/features/pvp/services/map.dart';
import 'package:guildwars2_companion/features/pvp/services/pvp.dart';

class PvpRepository {
  final MapService mapService;
  final PvpService pvpService;

  PvpRepository({required this.mapService, required this.pvpService});

  Future<PvpData> getPvpData() async {
    final networkResults = await Future.wait<Object?>([
      _loadSection('statistics', pvpService.getStats),
      _loadSection('rank metadata', pvpService.getRanks),
      _loadSection('standings', pvpService.getStandings),
      _loadSection('game history', pvpService.getGames),
    ]);

    final stats = networkResults[0] as PvpStats?;
    final ranks = networkResults[1] as List<PvpRank>?;
    final standings = networkResults[2] as List<PvpStanding>?;
    final games = networkResults[3] as List<PvpGame>?;

    final mapIds = games?.map((game) => game.mapId).toSet().toList() ?? <int>[];
    final seasonIds =
        standings?.map((standing) => standing.seasonId).toSet().toList() ??
        <String>[];

    final metadata = await Future.wait([
      if (mapIds.isEmpty)
        Future.value(PvpMapCatalog(maps: []))
      else
        mapService.getMaps(mapIds),
      if (seasonIds.isEmpty)
        Future.value(PvpSeasonCatalog(seasons: []))
      else
        pvpService.getSeasons(seasonIds),
    ]);
    final mapCatalog = metadata[0] as PvpMapCatalog;
    final seasonCatalog = metadata[1] as PvpSeasonCatalog;

    final rankMetadataIncomplete =
        stats != null && (ranks == null || !_applyRanks(stats, ranks));

    final seasonsById = {
      for (final season in seasonCatalog.seasons) season.id: season,
    };
    for (final standing in standings ?? <PvpStanding>[]) {
      standing.season = seasonsById[standing.seasonId];
      if (standing.season == null) {
        debugPrint('PvP season ${standing.seasonId} was not returned');
      }
    }
    standings?.sort((a, b) {
      final aStart = a.season?.start;
      final bStart = b.season?.start;
      if (aStart == null && bStart != null) return 1;
      if (aStart != null && bStart == null) return -1;
      final order = bStart == null ? 0 : bStart.compareTo(aStart!);
      return order != 0 ? order : a.seasonId.compareTo(b.seasonId);
    });

    final mapsById = {for (final map in mapCatalog.maps) map.id: map};
    for (final game in games ?? <PvpGame>[]) {
      game.map = mapsById[game.mapId];
      if (game.map == null)
        debugPrint('PvP map ${game.mapId} was not returned');
    }
    games?.sort((a, b) => -a.started.compareTo(b.started));

    return PvpData(
      pvpStats: stats,
      pvpGames: games,
      pvpStandings: standings,
      rankMetadataIncomplete: rankMetadataIncomplete,
      mapMetadataIncomplete:
          mapCatalog.incomplete ||
          (games?.any((game) => game.map == null) ?? false),
      seasonMetadataIncomplete:
          seasonCatalog.incomplete ||
          (standings?.any((standing) => standing.season == null) ?? false),
    );
  }

  Future<T?> _loadSection<T>(String name, Future<T> Function() load) async {
    try {
      return await load();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('PvP $name unavailable: ${error.type.name}');
    } on TypeError catch (error) {
      debugPrint('Invalid PvP $name response: $error');
    } on FormatException catch (error) {
      debugPrint('Invalid PvP $name response: ${error.message}');
    }
    return null;
  }

  bool _applyRanks(PvpStats stats, List<PvpRank> ranks) {
    if (stats.pvpRank < 1 ||
        ranks.any(
          (rank) =>
              rank.levels.isEmpty ||
              rank.minRank > rank.maxRank ||
              rank.levels.any(
                (level) =>
                    level.minRank < rank.minRank ||
                    level.maxRank > rank.maxRank ||
                    level.minRank > level.maxRank ||
                    level.points <= 0,
              ),
        )) {
      debugPrint('Invalid PvP rank metadata');
      return false;
    }
    final matching = ranks
        .where(
          (rank) => rank.levels.any(
            (level) =>
                level.minRank <= stats.pvpRank &&
                level.maxRank >= stats.pvpRank,
          ),
        )
        .toList();
    if (matching.length != 1 ||
        matching.single.levels
                .where(
                  (level) =>
                      level.minRank <= stats.pvpRank &&
                      level.maxRank >= stats.pvpRank,
                )
                .length !=
            1) {
      debugPrint('Missing or ambiguous PvP rank ${stats.pvpRank}');
      return false;
    }
    stats.rank = matching.single;
    if (stats.pvpRank >= 80) return true;

    final levels = ranks.expand((rank) => rank.levels).toList()
      ..sort((a, b) => a.minRank.compareTo(b.minRank));
    var progress = stats.pvpRankPoints;
    var nextRank = 1;
    for (final level in levels) {
      if (level.minRank != nextRank ||
          level.maxRank < level.minRank ||
          level.points <= 0) {
        debugPrint('Invalid PvP rank level metadata for rank $nextRank');
        return false;
      }
      if (stats.pvpRank <= level.maxRank) {
        progress -= (stats.pvpRank - level.minRank) * level.points;
        if (progress >= 0 && progress < level.points) {
          stats.pvpRankProgressPoints = progress;
          stats.pvpRankPointsNeeded = level.points;
        } else {
          debugPrint('PvP rank progress unavailable: inconsistent API points');
        }
        return true;
      }
      progress -= (level.maxRank - level.minRank + 1) * level.points;
      nextRank = level.maxRank + 1;
    }
    debugPrint('Missing PvP rank level metadata for rank ${stats.pvpRank}');
    return false;
  }
}
