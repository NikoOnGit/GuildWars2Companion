import 'package:guildwars2_companion/features/achievement/models/achievement.dart';
import 'package:guildwars2_companion/features/achievement/models/achievement_group.dart';
import 'package:guildwars2_companion/features/achievement/models/daily.dart';

class AchievementData {
  final List<AchievementGroup> achievementGroups;
  final DailyGroup? dailies;
  final DailyGroup? dailiesTomorrow;
  final FractalDailies? fractalDailies;
  final List<Achievement> achievements;
  final List<Achievement> favoriteAchievements;
  final int? achievementPoints;
  final bool incompleteCatalog;
  final bool progressUnavailable;
  final bool groupsUnavailable;
  final bool categoriesUnavailable;
  final bool definitionsIncomplete;

  AchievementData({
    required this.achievementGroups,
    required this.dailies,
    required this.dailiesTomorrow,
    required this.fractalDailies,
    required this.achievements,
    required this.favoriteAchievements,
    required this.achievementPoints,
    this.incompleteCatalog = false,
    this.progressUnavailable = false,
    this.groupsUnavailable = false,
    this.categoriesUnavailable = false,
    this.definitionsIncomplete = false,
  });
}
