import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/pvp/models/game.dart';
import 'package:guildwars2_companion/features/pvp/models/rank.dart';
import 'package:guildwars2_companion/features/pvp/models/season.dart';
import 'package:guildwars2_companion/features/pvp/models/standing.dart';
import 'package:guildwars2_companion/features/pvp/models/stats.dart';

class PvpSeasonCatalog {
  final List<PvpSeason> seasons;
  final bool incomplete;

  PvpSeasonCatalog({required this.seasons, this.incomplete = false});
}

class PvpService {
  Dio dio;

  PvpService({required this.dio});

  Future<PvpStats> getStats() async {
    final response = await dio.get(Urls.pvpStatsUrl);

    if (response.statusCode == 200) {
      return PvpStats.fromJson(response.data);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<PvpRank>> getRanks() async {
    final response = await dio.get(Urls.pvpRanksUrl);

    if (response.statusCode == 200) {
      List ranks = response.data;
      return ranks.map((a) => PvpRank.fromJson(a)).toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<PvpStanding>> getStandings() async {
    final response = await dio.get(Urls.pvpStandingsUrl);

    if (response.statusCode == 200) {
      List standings = response.data;
      return standings.map((a) => PvpStanding.fromJson(a)).toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<PvpGame>> getGames() async {
    final response = await dio.get(Urls.pvpGamesUrl);

    if (response.statusCode == 200) {
      List games = response.data;
      return games.map((a) {
        final game = PvpGame.fromJson(a);
        DateTime.parse(game.started);
        return game;
      }).toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<PvpSeasonCatalog> getSeasons(List<String> seasonIds) async {
    if (seasonIds.isEmpty) return PvpSeasonCatalog(seasons: []);
    Response response;
    try {
      response = await dio.get(
        Urls.pvpSeasonsUrl + Urls.combineStringIds(seasonIds),
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('PvP season metadata unavailable: ${error.type.name}');
      return PvpSeasonCatalog(seasons: [], incomplete: true);
    }
    if (response.statusCode != 200 && response.statusCode != 206) {
      debugPrint(
        'PvP season metadata unavailable: HTTP ${response.statusCode}',
      );
      return PvpSeasonCatalog(seasons: [], incomplete: true);
    }
    if (response.data is! List) {
      debugPrint('Invalid PvP season metadata collection');
      return PvpSeasonCatalog(seasons: [], incomplete: true);
    }
    var incomplete = response.statusCode == 206;
    final requested = seasonIds.toSet();
    final seen = <String>{};
    final duplicates = <String>{};
    final seasons = <PvpSeason>[];
    for (final entry in response.data as List) {
      try {
        final season = PvpSeason.fromJson(entry as Map<String, dynamic>);
        DateTime.parse(season.start);
        DateTime.parse(season.end);
        for (final division in season.divisions) {
          division.flags.toList();
        }
        if (!requested.contains(season.id)) {
          incomplete = true;
          debugPrint('Unexpected PvP season metadata: ${season.id}');
        } else if (!seen.add(season.id)) {
          incomplete = true;
          duplicates.add(season.id);
          debugPrint('Duplicate PvP season metadata: ${season.id}');
        } else {
          seasons.add(season);
        }
      } on TypeError catch (error) {
        incomplete = true;
        debugPrint('Invalid PvP season metadata: $error');
      } on FormatException catch (error) {
        incomplete = true;
        debugPrint('Invalid PvP season metadata: ${error.message}');
      }
    }
    seasons.removeWhere((season) => duplicates.contains(season.id));
    return PvpSeasonCatalog(seasons: seasons, incomplete: incomplete);
  }
}
