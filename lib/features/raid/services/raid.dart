import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/raid/models/raid.dart';

class RaidService {
  List<Raid> _raids;
  Dio dio;

  RaidService({
    required this.dio,
  });

  Future<List<String>> getCompletedRaids() async {
    final response = await dio.get(Urls.completedRaidsUrl);

    if (response.statusCode == 200) {
      List raids = response.data;
      return raids.map((a) => a.toString()).toList();
    }

    throw Exception();
  }

  Future<List<Raid>> getRaids() async {
    return _raids;
  }
}