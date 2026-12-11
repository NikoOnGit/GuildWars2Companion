import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/dungeon/models/dungeon.dart';

class DungeonService {
  List<dynamic>? _dungeonData;
  Dio dio;

  DungeonService({required this.dio});

  Future<List<String>> getCompletedDungeons() async {
    final response = await dio.get(Urls.completedDungeonsUrl);

    if (response.statusCode == 200) {
      return List<String>.from(response.data as List);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<Dungeon>> getDungeons() async {
    final data = _dungeonData ??=
        await Assets.loadDataAsset(Assets.dungeons) as List;
    return data.map((d) => Dungeon.fromJson(d)).toList();
  }
}
