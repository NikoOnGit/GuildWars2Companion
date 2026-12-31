import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/legendary_armory/models/legendary_armory.dart';

class LegendaryArmoryRepository {
  final Dio dio;
  final ItemService itemService;

  LegendaryArmoryRepository({required this.dio, required this.itemService});

  Future<LegendaryArmory> getArmory() async {
    final responses = await Future.wait([
      _getList(Urls.legendaryArmoryUrl),
      _getList(Urls.accountLegendaryArmoryUrl),
    ]);
    final maxCounts = _readCounts(responses[0], 'max_count');
    final unlocked = _readCounts(responses[1], 'count');

    final items = await itemService.getAvailableItems(
      maxCounts.keys.toList(),
      onFailure: (error, stackTrace) =>
          debugPrint('Legendary item details: ${error.runtimeType}'),
    );
    final itemsById = {for (final item in items) item.id: item};

    return LegendaryArmory([
      for (final MapEntry(key: id, value: maxCount) in maxCounts.entries)
        LegendaryEntry(
          id: id,
          maxCount: maxCount,
          count: unlocked[id] ?? 0,
          item: itemsById[id],
        ),
    ]);
  }

  Future<List<dynamic>> _getList(String url) async {
    final response = await dio.get(url);
    if (response.statusCode != 200) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 0,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Invalid legendary armory collection');
    }
    return data;
  }

  Map<int, int> _readCounts(List<dynamic> values, String field) {
    final counts = <int, int>{};
    for (final value in values) {
      if (value is! Map || value['id'] is! int || value[field] is! int) {
        throw const FormatException('Invalid legendary armory entry');
      }
      counts[value['id'] as int] = value[field] as int;
    }
    return counts;
  }
}
