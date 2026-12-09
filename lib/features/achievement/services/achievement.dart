import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/urls.dart';
import 'package:guildwars2_companion/features/achievement/database_configurations/achievement.dart';
import 'package:guildwars2_companion/core/services/cache.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AchievementCatalog<T> {
  final List<T> entries;
  final bool incomplete;

  AchievementCatalog({required this.entries, this.incomplete = false});
}

class AchievementService {
  final Dio dio;
  late final CacheService<Achievement> _cacheService;

  AchievementService({required this.dio}) {
    this._cacheService = CacheService<Achievement>(
      databaseConfiguration: AchievementConfiguration(),
      fromJson: (json) => Achievement.fromJson(json),
      fromMap: (map) => Achievement.fromDb(map),
      toMap: (achievement) => achievement.toDb(),
      idOf: (achievement) => achievement.id,
      url: Urls.achievementsUrl,
      dio: dio,
      onInvalidEntry: (error, stackTrace) {
        debugPrint('Achievement definition unavailable: $error');
      },
    );
  }

  Future<void> loadCachedData() => _cacheService.load();

  Future<void> clearCache() => _cacheService.clear();

  Future<int> getCachedAchievementsCount() => _cacheService.count();

  Future<List<Achievement>> getAchievements(List<int> achievementIds) async {
    final definitions = await _cacheService.getData(achievementIds);
    return definitions
        .map((definition) => Achievement.fromJson(definition.toJson()))
        .toList();
  }

  Future<List<AchievementProgress>> getAchievementProgress() async {
    final response = await dio.get(Urls.achievementProgressUrl);

    if (response.statusCode == 200) {
      final progress = response.data;
      if (progress is! List) {
        throw const FormatException('Invalid achievement progress collection');
      }
      return progress
          .map((a) => AchievementProgress.fromJson(a as Map<String, dynamic>))
          .toList();
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<AchievementCatalog<AchievementCategory>>
  getAchievementCategories() async {
    final response = await dio.get(Urls.achievementCategoriesUrl);

    if (response.statusCode == 200 || response.statusCode == 206) {
      return _parseCatalog(
        response.data,
        'achievement category',
        AchievementCategory.fromJson,
        incomplete: response.statusCode == 206,
      );
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<AchievementCatalog<AchievementGroup>> getAchievementGroups() async {
    final response = await dio.get(Urls.achievementGroupsUrl);

    if (response.statusCode == 200 || response.statusCode == 206) {
      return _parseCatalog(
        response.data,
        'achievement group',
        AchievementGroup.fromJson,
        incomplete: response.statusCode == 206,
      );
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  AchievementCatalog<T> _parseCatalog<T>(
    dynamic data,
    String description,
    T Function(Map<String, dynamic>) parse, {
    bool incomplete = false,
  }) {
    if (data is! List) {
      throw FormatException('Invalid $description collection');
    }
    if (incomplete) debugPrint('Partial $description collection returned');
    final entries = <T>[];
    for (final entry in data) {
      try {
        entries.add(parse(entry as Map<String, dynamic>));
      } on TypeError catch (error) {
        incomplete = true;
        debugPrint('Invalid $description: $error');
      } on FormatException catch (error) {
        incomplete = true;
        debugPrint('Invalid $description: $error');
      }
    }
    return AchievementCatalog(entries: entries, incomplete: incomplete);
  }

  Future<DailyGroup> getDailies({bool tomorrow = false}) async {
    final response = await dio.get(
      tomorrow ? Urls.dailiesTomorrowUrl : Urls.dailiesUrl,
    );

    if (response.statusCode == 200) {
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid legacy daily response');
      }
      return DailyGroup.fromJson(data);
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<FractalDailies> getFractalDailies() async {
    final response = await dio.get(
      '/achievements/categories/88',
      options: Options(
        headers: {'X-Schema-Version': '2022-03-23T19:00:00.000Z'},
      ),
    );
    if (response.statusCode != 200) {
      throw DioException.badResponse(
        statusCode: response.statusCode ?? 0,
        requestOptions: response.requestOptions,
        response: response,
      );
    }
    if (response.data is! Map<String, dynamic>) {
      throw const FormatException('Invalid fractal category response');
    }
    return FractalDailies.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<Mastery>> getMasteries() async {
    final response = await dio.get(Urls.masteriesUrl);

    if (response.statusCode == 200) {
      List masteries = response.data;
      return masteries.map((a) => Mastery.fromJson(a)).toList();
    }

    throw Exception();
  }

  Future<List<MasteryProgress>?> getMasteryProgress() async {
    final response = await dio.get(Urls.masteryProgressUrl);

    if (response.statusCode == 200) {
      final masteries = response.data;
      if (masteries is! List) {
        throw const FormatException('Invalid mastery progress collection');
      }
      return masteries
          .map((a) => MasteryProgress.fromJson(a as Map<String, dynamic>))
          .toList();
    }

    if (response.statusCode == 400 &&
        response.data is Map &&
        response.data['text'] == 'endpoint broken') {
      debugPrint('Mastery progress unavailable: endpoint broken');
      return null;
    }

    throw DioException.badResponse(
      statusCode: response.statusCode ?? 0,
      requestOptions: response.requestOptions,
      response: response,
    );
  }

  Future<void> _setFavoriteAchievements(List<int> ids) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setStringList(
      'favorite_achievements',
      ids.map((i) => i.toString()).toList(),
    );
    if (!saved) {
      throw StateError('Could not save favorite achievements');
    }
  }

  Future<List<int>> getFavoriteAchievements() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList('favorite_achievements') ?? [])
        .map((i) => int.parse(i))
        .toList();
  }

  Future<void> setFavoriteAchievement(int id) async {
    List<int> favoriteAchievementIds = await getFavoriteAchievements();
    if (!favoriteAchievementIds.contains(id)) {
      favoriteAchievementIds.add(id);
    }
    await _setFavoriteAchievements(favoriteAchievementIds);
  }

  Future<void> removeFavoriteAchievement(int id) async {
    List<int> favoriteAchievementIds = await getFavoriteAchievements();
    favoriteAchievementIds.removeWhere((favoriteId) => favoriteId == id);
    await _setFavoriteAchievements(favoriteAchievementIds);
  }
}
