import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:guildwars2_companion/core/utils/guild_wars.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_category.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_data.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_progress.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';
import 'package:guildwars2_companion/features/character/models/title.dart';
import 'package:guildwars2_companion/features/item/models/item.dart';
import 'package:guildwars2_companion/features/item/models/mini.dart';
import 'package:guildwars2_companion/features/achievement/services/achievement.dart';
import 'package:guildwars2_companion/features/character/services/character.dart';
import 'package:guildwars2_companion/features/item/models/skin.dart';
import 'package:guildwars2_companion/features/item/services/item.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_data.dart';
import 'package:guildwars2_companion/features/mastery/models/mastery_progress.dart';

class AchievementRepository {
  final AchievementService achievementService;
  final CharacterService characterService;
  final ItemService itemService;

  AchievementRepository({
    required this.achievementService,
    required this.characterService,
    required this.itemService,
  });

  Future<AchievementData> getAchievements(bool includeProgress) async {
    await achievementService.loadCachedData();

    List networkResults = await Future.wait([
      _getCatalog('groups', achievementService.getAchievementGroups),
      _getCatalog('categories', achievementService.getAchievementCategories),
      _getDailies(),
      _getDailies(tomorrow: true),
      _getFractalDailies(),
      if (includeProgress) _getAchievementProgress(),
    ]);

    final groupsCatalog =
        networkResults[0] as AchievementCatalog<AchievementGroup>?;
    final categoriesCatalog =
        networkResults[1] as AchievementCatalog<AchievementCategory>?;
    final achievementGroups = groupsCatalog?.entries ?? <AchievementGroup>[];
    final achievementCategories =
        categoriesCatalog?.entries ?? <AchievementCategory>[];
    final groupsUnavailable = groupsCatalog == null;
    final categoriesUnavailable = categoriesCatalog == null;
    final incompleteCatalog =
        (groupsCatalog?.incomplete ?? false) ||
        (categoriesCatalog?.incomplete ?? false);
    DailyGroup? dailies = networkResults[2];
    DailyGroup? dailiesTomorrow = networkResults[3];
    FractalDailies? fractalDailies = networkResults[4];
    final progress = includeProgress
        ? networkResults[5] as List<AchievementProgress>?
        : null;
    final progressUnavailable = includeProgress && progress == null;

    List<int> achievementIds = [];
    achievementCategories.forEach((c) => achievementIds.addAll(c.achievements));
    for (final group in [dailies, dailiesTomorrow].whereType<DailyGroup>()) {
      for (final daily in [
        ...group.pve,
        ...group.pvp,
        ...group.wvw,
        ...group.fractals,
      ]) {
        achievementIds.add(daily.id);
      }
    }
    for (final daily in [
      ...?fractalDailies?.today,
      ...?fractalDailies?.tomorrow,
    ]) {
      achievementIds.add(daily.id);
    }

    List<Achievement> achievements = await achievementService.getAchievements(
      achievementIds.toSet().toList(),
    );

    int achievementPoints = 0;

    final progressById = {
      for (final entry in progress ?? <AchievementProgress>[]) entry.id: entry,
    };
    final achievementsById = {
      for (final entry in achievements) entry.id: entry,
    };
    final definitionsIncomplete = achievementIds.any(
      (id) => !achievementsById.containsKey(id),
    );

    achievements.forEach((a) {
      a.progress = progressById[a.id];

      processAchievementPoints(a);

      achievementPoints += a.progress?.points ?? 0;
    });

    achievementCategories.forEach((c) {
      c.achievementsInfo = [];
      c.regions = [];
      c.unavailableAchievementIds = [];
      c.completedAchievements = includeProgress && !progressUnavailable
          ? 0
          : null;
      c.achievements.forEach((i) {
        final achievement = achievementsById[i];
        if (achievement == null) {
          c.unavailableAchievementIds.add(i);
          debugPrint('Achievement $i in category ${c.id} was not returned');
          return;
        }

        c.achievementsInfo.add(achievement);
        achievement.categoryName = c.name;

        if (!progressUnavailable &&
            (achievement.progress?.done != true) &&
            achievement.rewards.any((r) => r.type == 'Mastery')) {
          c.regions.addAll(
            achievement.rewards
                .where((r) => r.type == 'Mastery')
                .map((r) => r.region)
                .whereType<String>(),
          );
        }

        if (c.completedAchievements != null &&
            achievement.progress?.done == true) {
          c.completedAchievements = c.completedAchievements! + 1;
        }
      });
      c.achievementsInfo.sort(
        (a, b) => -_getProgressionRate(
          a,
          a.progress,
        ).compareTo(_getProgressionRate(b, b.progress)),
      );
      if (c.unavailableAchievementIds.isNotEmpty) {
        c.completedAchievements = null;
      }
      c.regions = c.regions.toSet().toList();
    });

    for (final group in [dailies, dailiesTomorrow].whereType<DailyGroup>()) {
      for (final daily in [
        ...group.pve,
        ...group.pvp,
        ...group.wvw,
        ...group.fractals,
      ]) {
        daily.achievementInfo = achievementsById[daily.id];
      }
    }
    for (final daily in [
      ...?fractalDailies?.today,
      ...?fractalDailies?.tomorrow,
    ]) {
      daily.achievementInfo = achievementsById[daily.id];
    }

    final categoriesById = {
      for (final entry in achievementCategories) entry.id: entry,
    };
    achievementGroups.forEach((g) {
      g.categoriesInfo = [];
      g.regions = [];
      g.unavailableCategoryIds = [];

      g.categories.forEach((c) {
        final category = categoriesById[c];
        if (category == null) {
          g.unavailableCategoryIds.add(c);
          debugPrint(
            'Achievement category $c in group ${g.id} was not returned',
          );
          return;
        }

        g.categoriesInfo.add(category);
        g.regions.addAll(category.regions);
      });

      g.regions = g.regions.toSet().toList();
      g.categoriesInfo.sort((a, b) => a.order.compareTo(b.order));
    });
    achievementGroups.sort((a, b) => a.order.compareTo(b.order));

    List<Achievement> favoriteAchievements = await getFavoriteAchievements(
      achievements,
    );

    return AchievementData(
      achievementGroups: achievementGroups,
      achievementPoints:
          progressUnavailable ||
              definitionsIncomplete ||
              groupsUnavailable ||
              categoriesUnavailable ||
              incompleteCatalog ||
              achievementCategories.any(
                (c) => c.unavailableAchievementIds.isNotEmpty,
              ) ||
              achievementGroups.any((g) => g.unavailableCategoryIds.isNotEmpty)
          ? null
          : achievementPoints,
      achievements: achievements,
      favoriteAchievements: favoriteAchievements,
      incompleteCatalog: incompleteCatalog,
      progressUnavailable: progressUnavailable,
      groupsUnavailable: groupsUnavailable,
      categoriesUnavailable: categoriesUnavailable,
      definitionsIncomplete: definitionsIncomplete,
      dailies: dailies,
      dailiesTomorrow: dailiesTomorrow,
      fractalDailies: fractalDailies,
    );
  }

  Future<AchievementCatalog<T>?> _getCatalog<T>(
    String name,
    Future<AchievementCatalog<T>> Function() load,
  ) async {
    try {
      return await load();
    } on DioException catch (error) {
      debugPrint('Achievement $name unavailable: ${error.type.name}');
    } on FormatException catch (error) {
      debugPrint('Invalid achievement $name: ${error.message}');
    } on TypeError catch (error) {
      debugPrint('Invalid achievement $name: $error');
    }
    return null;
  }

  Future<List<AchievementProgress>?> _getAchievementProgress() async {
    try {
      return await achievementService.getAchievementProgress();
    } on DioException catch (error) {
      debugPrint('Achievement progress unavailable: ${error.type.name}');
    } on FormatException catch (error) {
      debugPrint('Invalid achievement progress: ${error.message}');
    } on TypeError catch (error) {
      debugPrint('Invalid achievement progress: $error');
    }
    return null;
  }

  Future<List<MasteryProgress>?> _getMasteryProgress() async {
    try {
      return await achievementService.getMasteryProgress();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel ||
          error.type == DioExceptionType.unknown) {
        rethrow;
      }
      debugPrint('Mastery progress unavailable: ${error.type.name}');
    } on FormatException catch (error) {
      debugPrint('Invalid mastery progress: ${error.message}');
    } on TypeError catch (error) {
      debugPrint('Invalid mastery progress: $error');
    }
    return null;
  }

  Future<DailyGroup?> _getDailies({bool tomorrow = false}) async {
    try {
      return await achievementService.getDailies(tomorrow: tomorrow);
    } on DioException catch (error) {
      debugPrint('Legacy dailies unavailable: ${error.type.name}');
      return null;
    } on FormatException catch (error) {
      debugPrint('Invalid legacy dailies response: ${error.message}');
      return null;
    }
  }

  Future<FractalDailies?> _getFractalDailies() async {
    try {
      return await achievementService.getFractalDailies();
    } on DioException catch (error) {
      debugPrint('Fractal dailies unavailable: $error');
      return null;
    } on FormatException catch (error) {
      debugPrint('Invalid fractal dailies response: $error');
      return null;
    }
  }

  Future<List<Achievement>> getFavoriteAchievements(
    List<Achievement> achievements,
  ) async {
    List<int> favoriteAchievementsIds = await achievementService
        .getFavoriteAchievements();
    achievements.forEach(
      (a) => a.favorite = favoriteAchievementsIds.contains(a.id),
    );
    return achievements.where((a) => a.favorite).toList();
  }

  Future<void> setFavoriteAchievement(int id) =>
      achievementService.setFavoriteAchievement(id);
  Future<void> removeFavoriteAchievement(int id) =>
      achievementService.removeFavoriteAchievement(id);

  Future<void> updateAchievementProgress(Achievement achievement) async {
    List<AchievementProgress> progress = await achievementService
        .getAchievementProgress();

    achievement.progress = progress
        .where((p) => p.id == achievement.id)
        .firstOrNull;

    processAchievementPoints(achievement);

    achievement.loading = false;

    return;
  }

  void processAchievementPoints(Achievement achievement) {
    achievement.updatePoints();
  }

  Future<MasteryData> getMasteries(bool includeProgress) async {
    List networkResults = await Future.wait([
      achievementService.getMasteries(),
      if (includeProgress) _getMasteryProgress(),
    ]);

    List<Mastery> masteries = networkResults[0];

    int? masteryLevel;

    List<MasteryProgress>? masteryProgress = includeProgress
        ? networkResults[1]
        : null;
    if (masteryProgress != null) {
      final byId = {for (final mastery in masteries) mastery.id: mastery};
      final seen = <int>{};
      for (final progress in masteryProgress) {
        final mastery = byId[progress.id];
        final level = progress.level;
        if (mastery == null ||
            !seen.add(progress.id) ||
            (level != null && (level < 0 || level >= mastery.levels.length))) {
          debugPrint('Invalid mastery progress for track ${progress.id}');
          masteryProgress = null;
          break;
        }
      }
    }

    if (masteryProgress != null) {
      final validProgress = masteryProgress;
      masteryLevel = 0;

      masteries.forEach((mastery) {
        final progress = validProgress
            .where((m) => m.id == mastery.id)
            .firstOrNull;
        final level = progress?.level;
        mastery.level = level == null ? 0 : level + 1;
        mastery.levels
            .where((l) => mastery.levels.indexOf(l) < mastery.level!)
            .forEach((l) {
              l.done = true;
              masteryLevel = masteryLevel! + l.pointCost;
            });
      });
    }

    masteries.sort((a, b) {
      final region = GuildWarsUtil.masteryRegionOrder(
        a.region,
      ).compareTo(GuildWarsUtil.masteryRegionOrder(b.region));
      if (region != 0) return region;
      final name = a.region.compareTo(b.region);
      if (name != 0) return name;
      final order = a.order.compareTo(b.order);
      return order != 0 ? order : a.id.compareTo(b.id);
    });

    return MasteryData(
      masteries: masteries,
      masteryLevel: masteryLevel,
      progressUnavailable: includeProgress && masteryProgress == null,
    );
  }

  Future<void> loadAchievementDetails(
    Achievement achievement,
    List<Achievement> achievements,
  ) async {
    achievement.prerequisitesInfo = [];
    achievement.prerequisites.forEach((id) {
      final prerequisite = achievements.where((a) => a.id == id).firstOrNull;
      if (prerequisite == null) {
        throw StateError('Prerequisite achievement $id was not returned');
      }
      achievement.prerequisitesInfo.add(prerequisite);
    });

    List<int> itemIds = [];
    List<int> skinIds = [];
    List<int> miniIds = [];

    achievement.bits.forEach((bit) {
      switch (bit.type) {
        case 'Item':
          itemIds.add(_requiredReferenceId(bit.id, 'Item'));
          break;
        case 'Skin':
          skinIds.add(_requiredReferenceId(bit.id, 'Skin'));
          break;
        case 'Minipet':
          miniIds.add(_requiredReferenceId(bit.id, 'Minipet'));
          break;
      }
    });

    achievement.rewards.forEach((reward) {
      if (reward.type == 'Item') {
        itemIds.add(_requiredReferenceId(reward.id, reward.type));
      }
    });

    var itemDetailsIncomplete = false;
    List<Item> items = itemIds.isEmpty
        ? []
        : await itemService.getAvailableItems(
            itemIds.toSet().toList(),
            onFailure: (error, stackTrace) {
              itemDetailsIncomplete = true;
              debugPrint(
                'Achievement item metadata unavailable: ${error.runtimeType}',
              );
            },
          );
    if (itemIds.any((id) => !items.any((item) => item.id == id))) {
      itemDetailsIncomplete = true;
      debugPrint('Some achievement item metadata was not returned');
    }
    var skinDetailsIncomplete = false;
    List<Skin> skins = skinIds.isEmpty
        ? []
        : await itemService.getAvailableSkins(
            skinIds.toSet().toList(),
            onFailure: (error, stackTrace) {
              skinDetailsIncomplete = true;
              debugPrint(
                'Achievement skin metadata unavailable: ${error.runtimeType}',
              );
            },
          );
    if (skinIds.any((id) => !skins.any((skin) => skin.id == id))) {
      skinDetailsIncomplete = true;
      debugPrint('Some achievement skin metadata was not returned');
    }
    var miniDetailsIncomplete = false;
    List<Mini> minis = miniIds.isEmpty
        ? []
        : await itemService.getAvailableMinis(
            miniIds.toSet().toList(),
            onFailure: (error, stackTrace) {
              miniDetailsIncomplete = true;
              debugPrint(
                'Achievement mini metadata unavailable: ${error.runtimeType}',
              );
            },
          );
    if (miniIds.any((id) => !minis.any((mini) => mini.id == id))) {
      miniDetailsIncomplete = true;
      debugPrint('Some achievement mini metadata was not returned');
    }
    final titleRewards = achievement.rewards
        .where((reward) => reward.type == 'Title')
        .toList();
    var titleDetailsIncomplete = false;
    final titlesById = <int, AccountTitle>{};
    final duplicateTitleIds = <int>{};
    if (titleRewards.isNotEmpty) {
      try {
        final titles = await characterService.getTitles(
          forceRefresh: achievement.titleDetailsIncomplete,
        );
        for (final title in titles) {
          if (titlesById.containsKey(title.id)) {
            duplicateTitleIds.add(title.id);
          } else {
            titlesById[title.id] = title;
          }
        }
        for (final id in duplicateTitleIds) {
          titlesById.remove(id);
        }
      } on DioException catch (error) {
        if (error.type == DioExceptionType.cancel ||
            error.type == DioExceptionType.unknown) {
          rethrow;
        }
        debugPrint(
          'Achievement title metadata unavailable: ${error.type.name}',
        );
        titleDetailsIncomplete = true;
      } on TypeError catch (error) {
        debugPrint('Invalid achievement title metadata: $error');
        titleDetailsIncomplete = true;
      } on FormatException catch (error) {
        debugPrint('Invalid achievement title metadata: ${error.message}');
        titleDetailsIncomplete = true;
      }
      if (titleRewards.any(
        (reward) =>
            reward.id == null ||
            titlesById[reward.id]?.name.trim().isEmpty != false,
      )) {
        debugPrint('Some achievement title metadata was not returned');
        titleDetailsIncomplete = true;
      }
    }

    achievement.bits.forEach((bit) {
      switch (bit.type) {
        case 'Item':
          bit.item = items.where((i) => i.id == bit.id).firstOrNull;
          break;
        case 'Skin':
          bit.skin = skins.where((i) => i.id == bit.id).firstOrNull;
          break;
        case 'Minipet':
          bit.mini = minis.where((i) => i.id == bit.id).firstOrNull;
          break;
      }
    });

    achievement.rewards.forEach((reward) {
      switch (reward.type) {
        case 'Item':
          reward.item = items.where((i) => i.id == reward.id).firstOrNull;
          break;
        case 'Title':
          final title = titlesById[reward.id];
          reward.title = title == null || title.name.trim().isEmpty
              ? null
              : title;
          break;
      }
    });

    achievement.itemDetailsIncomplete = itemDetailsIncomplete;
    achievement.skinDetailsIncomplete = skinDetailsIncomplete;
    achievement.miniDetailsIncomplete = miniDetailsIncomplete;
    achievement.titleDetailsIncomplete = titleDetailsIncomplete;
    achievement.loading = false;
    achievement.loaded = true;

    return;
  }

  Future<void> clearCache() {
    return achievementService.clearCache();
  }

  Future<int> getCachedAchievementsCount() {
    return achievementService.getCachedAchievementsCount();
  }

  int _requiredReferenceId(int? id, String type) {
    if (id == null) {
      throw FormatException('Missing ID for achievement $type');
    }
    return id;
  }

  int _getProgressionRate(
    Achievement achievement,
    AchievementProgress? progress,
  ) {
    if (progress == null || achievement.maxPoints == 0) {
      return 0;
    }
    if (progress.done) {
      return -1;
    }

    return ((progress.points / achievement.maxPoints) * 100).round();
  }
}
