part of 'achievement_bloc.dart';

@immutable
abstract class AchievementState {}

class LoadingAchievementsState extends AchievementState {}

enum ProgressionDataStatus { loading, available, unavailable }

class LoadedAchievementsState extends AchievementState {
  final List<AchievementGroup> achievementGroups;
  final DailyGroup? dailies;
  final DailyGroup? dailiesTomorrow;
  final FractalDailies? fractalDailies;
  final List<Achievement> achievements;
  final List<Achievement> favoriteAchievements;
  final List<Mastery> masteries;
  final bool includesProgress;
  final int? achievementPoints;
  final int? masteryLevel;
  final bool hasError;
  final AchievementEvent? retryEvent;
  final ProgressionDataStatus achievementStatus;
  final ProgressionDataStatus masteryStatus;
  final bool incompleteCatalog;
  final bool achievementProgressUnavailable;
  final bool groupsUnavailable;
  final bool categoriesUnavailable;
  final bool definitionsIncomplete;
  final bool masteryProgressUnavailable;

  LoadedAchievementsState({
    required this.achievementGroups,
    required this.dailies,
    required this.dailiesTomorrow,
    required this.fractalDailies,
    required this.achievements,
    required this.favoriteAchievements,
    required this.masteries,
    required this.includesProgress,
    required this.achievementPoints,
    required this.masteryLevel,
    this.hasError = false,
    this.retryEvent,
    this.achievementStatus = ProgressionDataStatus.available,
    this.masteryStatus = ProgressionDataStatus.available,
    this.incompleteCatalog = false,
    this.achievementProgressUnavailable = false,
    this.groupsUnavailable = false,
    this.categoriesUnavailable = false,
    this.definitionsIncomplete = false,
    this.masteryProgressUnavailable = false,
  });
}

class ErrorAchievementsState extends AchievementState {
  final bool includesProgress;

  ErrorAchievementsState(this.includesProgress);
}
