import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/meta_event/models/meta_event.dart';
import 'package:guildwars2_companion/features/world_boss/models/world_boss.dart';

class WorldBossService {
  List<dynamic>? _worldBossData;
  List<dynamic>? _worldBossSequenceData;
  Dio dio;

  WorldBossService({required this.dio});

  Future<List<String>> getCompletedWorldBosses() async {
    final response = await dio.get(Urls.completedWorldBossesUrl);

    if (response.statusCode == 200) {
      return List<String>.from(response.data as List);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<WorldBoss>> getWorldBosses() async {
    final data = _worldBossData ??=
        await Assets.loadDataAsset(Assets.worldBosses) as List;
    return data.map((w) => WorldBoss.fromJson(w)).toList();
  }

  Future<List<MetaEventSequence>> getWorldBossSequences() async {
    final data = _worldBossSequenceData ??=
        await Assets.loadDataAsset(Assets.eventTimersWorldBosses) as List;
    return data.map((m) => MetaEventSequence.fromJson(m)).toList();
  }
}
