import 'package:dio/dio.dart';
import 'package:guildwars2_companion/core/utils/assets.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/raid/models/raid.dart';

class RaidService {
  List<dynamic>? _raidData;
  Dio dio;

  RaidService({required this.dio});

  Future<List<String>> getCompletedRaids() async {
    final response = await dio.get(Urls.completedRaidsUrl);

    if (response.statusCode == 200) {
      return List<String>.from(response.data as List);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<List<Raid>> getRaids() async {
    final data = _raidData ??= await Assets.loadDataAsset(Assets.raids) as List;
    return data.map((r) => Raid.fromJson(r)).toList();
  }
}
