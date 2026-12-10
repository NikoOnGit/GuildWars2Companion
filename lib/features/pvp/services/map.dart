import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/pvp/models/map.dart';

class PvpMapCatalog {
  final List<GameMap> maps;
  final bool incomplete;

  PvpMapCatalog({required this.maps, this.incomplete = false});
}

class MapService {
  Dio dio;

  MapService({required this.dio});

  Future<PvpMapCatalog> getMaps(List<int> mapIds) async {
    if (mapIds.isEmpty) return PvpMapCatalog(maps: []);
    List<String> mapIdsList = Urls.divideIdLists(mapIds);
    List<GameMap> maps = [];
    var incomplete = false;
    final seen = <int>{};
    final duplicates = <int>{};
    for (var mapIds in mapIdsList) {
      final requested = mapIds.split(',').map(int.parse).toSet();
      Response response;
      try {
        response = await dio.get(Urls.mapsUrl + mapIds);
      } on DioException catch (error) {
        if (error.type == DioExceptionType.cancel ||
            error.type == DioExceptionType.unknown) {
          rethrow;
        }
        debugPrint('PvP map metadata unavailable: ${error.type.name}');
        incomplete = true;
        final status = error.response?.statusCode;
        if (status == null || status == 401 || status == 403 || status == 429) {
          break;
        }
        continue;
      }

      if (response.statusCode == 200 || response.statusCode == 206) {
        if (response.statusCode == 206) incomplete = true;
        final responseMaps = response.data;
        if (responseMaps is! List) {
          debugPrint('Invalid PvP map metadata collection');
          incomplete = true;
          continue;
        }
        for (final entry in responseMaps) {
          try {
            final map = GameMap.fromJson(entry as Map<String, dynamic>);
            if (!requested.contains(map.id)) {
              incomplete = true;
              debugPrint('Unexpected PvP map metadata: ${map.id}');
              continue;
            }
            if (!seen.add(map.id)) {
              duplicates.add(map.id);
              incomplete = true;
              debugPrint('Duplicate PvP map metadata: ${map.id}');
            } else {
              maps.add(map);
            }
          } on TypeError catch (error) {
            debugPrint('Invalid PvP map metadata: $error');
            incomplete = true;
          } on FormatException catch (error) {
            debugPrint('Invalid PvP map metadata: ${error.message}');
            incomplete = true;
          }
        }
        continue;
      }

      debugPrint('PvP map metadata unavailable: HTTP ${response.statusCode}');
      incomplete = true;
      if (response.statusCode == null ||
          response.statusCode == 401 ||
          response.statusCode == 403 ||
          response.statusCode == 429) {
        break;
      }
    }
    maps.removeWhere((map) => duplicates.contains(map.id));
    return PvpMapCatalog(maps: maps, incomplete: incomplete);
  }
}
